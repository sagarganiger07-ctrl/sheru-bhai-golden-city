import sys,os,json; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
from characters import cat,mane,eyes,GOLD
import bmesh
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','models')
PAL=dict(rock1=((.56,.52,.46),.95),rock2=((.66,.62,.54),.95),rock3=((.42,.40,.36),.95),saffron=((.95,.45,.08),.8),light=((1,.96,.85),.6),sand=((.86,.74,.52),.95),straw=((.70,.52,.25),.95),grass_=((.22,.38,.11),.95),shop=((.14,.14,.15),.6),marble=((.93,.9,.84),.25),cream=((.87,.79,.65),.7),gold=((.95,.68,.2),.25),glassw=((.12,.16,.22),.08),roof=((.5,.24,.15),.8),dark=((.09,.09,.11),.5),red=((.55,.06,.08),.8),wood=((.36,.21,.11),.7),stone=((.55,.52,.48),.9),white=((.95,.95,.95),.5),glow=((1,.86,.55),.5),leaf=((.13,.34,.1),.9),trunk=((.4,.3,.2),.95),blue=((.1,.2,.5),.5),flower=((.85,.15,.4),.8),wall=((.9,.84,.74),.75),floor=((.82,.78,.72),.15),green=((.1,.3,.16),.7),water=((.15,.5,.6),.05))
def M(n):
    c,r=PAL[n]; return mat(n,c,r,.9 if n=='gold' else 0,emit=c if n=='glow' else None)
class W:
    def __init__(w): reset(); w.b={}; w.col=[]
    def bm(w,m):
        if m not in w.b: w.b[m]=bmesh.new()
        return w.b[m]
    def box(w,c,s,m,col=False,bev=0,rz=0):
        """c = centre, s = full size"""
        b=w.bm(m); r=bmesh.ops.create_cube(b,size=1); vs=r['verts']; R=rotm(0,0,rz)
        if bev:
            for v in vs: v.co=[v.co[i]*s[i] for i in range(3)]
            es=list({e for v in vs for e in v.link_edges}); q=bmesh.ops.bevel(b,geom=es,offset=bev,segments=2,affect='EDGES'); vs=list({v for f in q['faces'] for v in f.verts}|{v for v in vs if v.is_valid})
            for v in vs: v.co=tuple(R@np.array(v.co)+V(*c))
        else:
            for v in vs: v.co=tuple(R@(np.array(v.co)*V(*s))+V(*c))
        if col: w.col.append([c[0],c[2],-c[1],s[0],s[2],s[1],rz])
        return w
    def cyl(w,a,b_,r0,r1,m,n=16,col=False):
        b=w.bm(m); a=V(*a); e=V(*b_); d=e-a; L=np.linalg.norm(d); z=d/L; x=np.cross(z,[0,0,1] if abs(z[2])<.9 else [1,0,0]); x/=np.linalg.norm(x); y=np.cross(z,x)
        A=[b.verts.new(a+(x*math.cos(t)+y*math.sin(t))*r0) for t in np.linspace(0,2*math.pi,n,endpoint=False)]; B=[b.verts.new(e+(x*math.cos(t)+y*math.sin(t))*r1) for t in np.linspace(0,2*math.pi,n,endpoint=False)]
        for i in range(n): b.faces.new((A[i],A[(i+1)%n],B[(i+1)%n],B[i])).smooth=True
        b.faces.new(A[::-1]); b.faces.new(B)
        if col: r=max(r0,r1)*1.8; w.col.append([a[0],(a[2]+e[2])/2,-a[1],r,L,r,0])
        return w
    def ball(w,c,r,m,seg=12,sq=(1,1,1)):
        b=w.bm(m); q=bmesh.ops.create_uvsphere(b,u_segments=seg,v_segments=seg//2+2,radius=r)
        for v in q['verts']: v.co=[v.co[i]*sq[i]+c[i] for i in range(3)]
        for f in {f for v in q['verts'] for f in v.link_faces}: f.smooth=True
        return w
    def text(w,s,c,size,m,depth=.12,rz=0,flat=False):
        cu=bpy.data.curves.new('t','FONT'); cu.body=s; cu.size=size; cu.extrude=depth; cu.bevel_depth=size*.012; cu.align_x='CENTER'; cu.align_y='CENTER'; cu.resolution_u=3; cu.offset=size*.012
        o=bpy.data.objects.new('t',cu); bpy.context.collection.objects.link(o); me=o.to_mesh(depsgraph=bpy.context.evaluated_depsgraph_get()) if False else None
        bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); R=rotm(0,0,rz)@rotm(0 if flat else 90,0,0); b=w.bm(m); n0=len(b.verts); b.from_mesh(me); b.verts.ensure_lookup_table()
        for v in b.verts[n0:]: v.co=tuple(R@np.array(v.co)+V(*c))
        bpy.data.objects.remove(o); return w
    def sculpt(w,s,vox,tris,m):
        P,F=s.mesh(vox); o=obj('s',P,F,None,None,tris); flip(o); b=w.bm(m); b.from_mesh(o.data); bpy.data.objects.remove(o); return w
    def col_column(w,x,y,z0,z1,r):
        w.cyl((x,y,z0),(x,y,z1),r,r*.86,'marble',18); w.box((x,y,z0+.25),(r*2.7,r*2.7,.5),'marble'); w.cyl((x,y,z0+.5),(x,y,z0+.75),r*1.25,r*1.1,'gold',18); w.cyl((x,y,z1-.7),(x,y,z1),r*.95,r*1.4,'gold',18); w.box((x,y,z1+.12),(r*3,r*3,.25),'marble'); w.col.append([x,(z0+z1)/2,-y,r*1.8,z1-z0,r*1.8,0])
    def out(w,name,smooth=()):
        os_=[]
        for m,b in w.b.items():
            bmesh.ops.triangulate(b,faces=b.faces); me=bpy.data.meshes.new(m); b.to_mesh(me); b.free(); me.materials.append(M(m)); o=bpy.data.objects.new(m,me); bpy.context.collection.objects.link(o); os_.append(o)
        for o in bpy.context.selected_objects:o.select_set(False)
        for o in os_:o.select_set(True)
        bpy.context.view_layer.objects.active=os_[0]
        if len(os_)>1: bpy.ops.object.join()
        os_[0].name=name; os_[0].data.name=name; export(os.path.join(OUT,'w_'+name+'.glb')); json.dump(w.col,open(os.path.join(OUT,'w_'+name+'.json'),'w')); print(name,len(os_[0].data.polygons),os.path.getsize(os.path.join(OUT,'w_'+name+'.glb'))//1024,'KB',flush=True)
def lion_statue():
    s=Sculpt(); s.off=V(0,-.55,2.35); s.sc=2.1; mane(s,GOLD,GOLD,.17,4,15,3,.05); cat(s,GOLD,GOLD); eyes(s,-.112,.045,.06); s.off=V(0,0,0); s.sc=1
    s.ell((0,.0,1.45),(.5,.55,.85),GOLD,k=.2); s.ell((0,.75,.65),(.55,.7,.62),GOLD,k=.3); s.ell((.42,.75,.45),(.26,.5,.45),GOLD,k=.1,mir=True)
    s.cone((.27,-.35,1.3),(.3,-.55,.15),.23,.17,GOLD,k=.12,mir=True); s.ell((.3,-.7,.12),(.2,.3,.13),GOLD,k=.06,mir=True); s.ell((.5,.35,.12),(.17,.32,.12),GOLD,k=.06,mir=True); s.path([(.3,1.4,.2),(.8,1.35,.12),(1.0,.8,.12),(.95,.3,.15)],.08,.07,GOLD,k=.05); s.ell((.94,.2,.17),(.14,.2,.13),GOLD,k=.05)
    return s
def emblem(r=1.):
    s=Sculpt(); s.sc=r/.36; mane(s,GOLD,GOLD,.17,3,16,3,.05); cat(s,GOLD,GOLD); eyes(s,-.112,.045,.06); return s
def mansion():
    w=W(); mb='marble'
    w.box((0,0,.3),(64,34,.6),mb,True); [w.box((0,-17-.5-i*.5,.5-i*.12),(22,.5,.12+.0),mb) for i in range(4)]; w.box((0,-18.2,.15),(22,2.6,.3),mb,True); w.box((0,-17.6,.3),(22,1.2,.6),mb,True)
    # great hall (open front) x -11..11, y -12..14
    H=12.
    w.box((0,1,.62),(22,26,.06),'floor'); w.box((0,-5.5,.67),(4,20,.04),'red')
    w.box((0,14.2,.6+H/2),(22.8,.5,H),'cream',True); 
    for m in(1,-1):
        w.wall('y',m*11.2,-12,14,.6,.6+H,.5,'cream',[(3,2.6,.6,3.5)])
        # wings, two floors, real windows and rooms inside
        F=[(m*(14.2+i*4.9),2.3) for i in range(4)]; G=[(-7+i*4.6,2.3) for i in range(5)]
        for z0,z1,c in((0.6,5.05,2.9),(5.35,9.8,7.5)):
            w.wall('x',-9.85,*sorted((m*11.5,m*31.5)),z0,z1,.3,'wall',[(x,q,c-1.45,c+1.45) for x,q in F]); w.wall('y',m*31.35,-9.7,13.7,z0,z1,.3,'wall',[(y,q,c-1.45,c+1.45) for y,q in G]); w.wall('x',13.85,*sorted((m*11.5,m*31.5)),z0,z1,.3,'wall')
        w.wall('y',m*11.6,-9.7,13.7,5.35,9.8,.2,'wall')
        for q in((13.75,31.5,-10,14),(11.5,13.75,-10,5),(11.5,13.75,13.5,14)): xa,xb=sorted((m*q[0],m*q[1])); w.box(((xa+xb)/2,(q[2]+q[3])/2,5.2),(xb-xa,q[3]-q[2],.3),'marble',True)
        w.box((m*21.5,2,10),(20.8,24.8,.5),mb,True); w.box((m*21.5,2,10.35),(20.4,24.4,.22),'gold'); w.box((m*21.5,-10.05,5.2),(20.5,.4,.3),mb); w.box((m*31.55,2,5.2),(.4,24.5,.3),mb); w.floor(*sorted((m*11.0,m*31.2)),-9.7,13.7,.63,'floor',st=20)
        for z in(2.9,7.5):
            for i in range(4): x=m*(14.2+i*4.9); w.box((x,13.95+.08,z),(2.3,.1,2.9),'glassw')
        for i in range(11): w.box((m*(12+i*1.95),-10.2,11),(.14,.14,1.1),mb)
        w.box((m*21.5,-10.2,11.6),(20.6,.35,.18),'gold')
        for y in(-6,0,6): w.col_column(m*8.6,y,.65,H,.42)
        # pool-side lamps, inside lions
    w.box((0,1,H+.9),(24,27.5,.7),mb); w.box((0,1,H+1.4),(23,26.5,.35),'gold')
    # portico
    for x in(-10,-5.6,5.6,10): w.col_column(x,-15.2,.6,H,.62)
    w.box((0,-14.3,H+.9),(24,5,1.2),mb); w.box((0,-16.85,H+.75),(24.2,.2,.25),'gold'); w.box((0,-16.85,H+1.4),(24.2,.2,.18),'gold')
    b=w.bm(mb); A=[b.verts.new(p) for p in((-12,-16.8,H+1.5),(12,-16.8,H+1.5),(0,-16.8,H+6.2))]; B=[b.verts.new(p) for p in((-12,-11.8,H+1.5),(12,-11.8,H+1.5),(0,-11.8,H+6.2))]; b.faces.new(A); b.faces.new(B[::-1]); [b.faces.new((A[i],B[i],B[(i+1)%3],A[(i+1)%3])) for i in range(3)]
    for m in(1,-1): w.cyl((m*12,-16.9,H+1.5),(0,-16.9,H+6.3),.16,.16,'gold',8)
    e=emblem(1.75); e2=e; o0=[p for p in e.p]; 
    def place(c): 
        s=Sculpt(); s.p=[(lambda P,g=p[0]:g(P-V(*c)),p[1]+V(*c),p[2]+V(*c),*p[3:]) for p in o0]; return s
    w.sculpt(place((0,-16.9,H+3.35)),.07,5000,'gold')
    w.text('SHERU BHAI',(0,-17.05,H+.95),1.25,'gold',.12)
    # flat roof + dome + helipad
    w.cyl((0,3,H+1.5),(0,3,H+3.4),5.2,5,mb,32); w.ball((0,3,H+3.3),4.9,'gold',28,(1,1,.85)); w.cyl((0,3,H+7),(0,3,H+9.5),.25,.03,'gold',8)
    w.cyl((21.5,3,10.4),(21.5,3,10.75),7.2,7.2,'dark',36); w.cyl((21.5,3,10.75),(21.5,3,10.78),6.6,6.6,'gold',36); w.cyl((21.5,3,10.76),(21.5,3,10.8),6.1,6.1,'dark',36); [w.box((21.5+q*1.3,3,10.82),(.6,4.4,.04),'white') for q in(1,-1)]; w.box((21.5,3,10.82),(2.4,.6,.04),'white'); w.col.append([21.5,10.5,-3,10,.55,10,0])
    # throne + grand stair wall + chandeliers + lions
    w.box((0,11,.95),(9,5.5,.6),mb,True); w.box((0,11.4,1.4),(6.5,4,.4),mb,True); w.box((0,12.4,1.81),(2.2,1.3,.42),'red',True,.1); w.box((0,13.1,3.7),(2.6,.4,4),'gold',False,.12); w.box((0,12.86,3.6),(1.9,.2,3.2),'red',False,.08); [w.box((q*1.25,12.4,2.05),(.36,1.5,.9),'gold',False,.08) for q in(1,-1)]
    w.sculpt(place_s(emblem(1.0),(0,13.0,6.5)),.05,3000,'gold'); w.sculpt(place_s(emblem(1.2),(0,13.8,9)),.06,2500,'gold') if 0 else None
    for y in(-6,3):
        w.cyl((0,y,9.6),(0,y,12.2),.05,.05,'gold',6)
        for R,z,n in((1.9,8.6,18),(1.35,9.1,14),(.8,9.6,9)):
            [w.ball((math.cos(a)*R,y+math.sin(a)*R,z),.13,'glow',6) for a in np.linspace(0,2*math.pi,n,endpoint=False)]; [w.cyl((math.cos(a)*R,y+math.sin(a)*R,z-.12),(math.cos(a)*R*.9,y+math.sin(a)*R*.9,z-.75),.05,.01,'white',5) for a in np.linspace(0,2*math.pi,n,endpoint=False)]; w.cyl((0,y,z-.04),(0,y,z+.04),R,R,'gold',24)
    for m in(1,-1):
        for z in(4,8.5): [w.box((m*10.9,y,z),(.1,2.2,3),'glow') for y in(-3,3,9) if not(y==3 and z==4)]
        w.box((m*7.5,-13,.9),(2,2.6,.6),mb,True)
        w.box((m*6,12.6,1.0),(2,2.6,.8),mb,True)
    ls=lion_statue(); 
    for c in((7.5,-13,1.2),(-7.5,-13,1.2),(6,12.6,1.4),(-6,12.6,1.4)): w.sculpt(place_s(ls,c),.055,3600,'gold')
    w.box((7.8,9,1.15),(2.6,1,1.0),'red',True,.15); w.box((-7.8,9,1.15),(2.6,1,1.0),'red',True,.15)
    w.out('mansion')
def place_s(s0,c):
    s=Sculpt(); s.p=[(lambda P,g=p[0]:g(P-V(*c)),p[1]+V(*c),p[2]+V(*c),*p[3:]) for p in s0.p]; return s
def gate():
    w=W()
    for m in(1,-1):
        w.box((m*7.5,0,4),(2.4,2.4,8),'marble',True); w.box((m*7.5,0,8.2),(3,3,.4),'gold'); w.box((m*7.5,0,.4),(2.8,2.8,.8),'marble'); w.sculpt(place_s(lion_statue(),(m*7.5,.2,8.4)),.06,3200,'gold')
        for i in range(14): x=m*(.35+i*.45); w.cyl((x,.0,.2),(x,0,4.4+1.6*math.cos(x/6.2*1.4)),.05,.05,'gold',6)
        # leaves stand open
    w.b.pop('gold') if 0 else None
    for i in range(24): a=math.pi*i/24; b_=math.pi*(i+1)/24; w.cyl((math.cos(a)*6.4,0,7+math.sin(a)*2.6),(math.cos(b_)*6.4,0,7+math.sin(b_)*2.6),.16,.16,'gold',8)
    w.sculpt(place_s(emblem(1.1),(0,-.1,9.9)),.055,3000,'gold'); w.box((0,0,8.05),(8.4,.12,1.5),'dark',False,.04); w.text("SHERU BHAI",(0,-.12,8.05),1.15,'gold',.06); w.text("SHERU BHAI",(0,.12,8.05),1.15,'gold',.06,rz=180); w.out('gate')
def gate_fix():  # gate with open leaves so that cars pass
    w=W()
    for m in(1,-1):
        w.box((m*7.5,0,4),(2.4,2.4,8),'marble',True); w.box((m*7.5,0,8.2),(3,3,.4),'gold'); w.box((m*7.5,0,.4),(2.8,2.8,.8),'marble'); w.sculpt(place_s(lion_statue(),(m*7.5,.2,8.4)),.06,3200,'gold')
        for i in range(13): y=.5+i*.46; w.cyl((m*6.2,y,.2),(m*6.2,y,4.3+1.5*math.cos(i/13*1.4)),.05,.05,'gold',6)
        for z in(.5,2.4,3.8): w.box((m*6.2,3.4,z),(.1,6,.12),'gold')
        w.sculpt(place_s(rot90(emblem(.7),m),(m*6.1,3.3,3.1)),.05,1500,'gold')
    for i in range(24): a=math.pi*i/24; b_=math.pi*(i+1)/24; w.cyl((math.cos(a)*6.4,0,7+math.sin(a)*2.6),(math.cos(b_)*6.4,0,7+math.sin(b_)*2.6),.16,.16,'gold',8)
    w.sculpt(place_s(emblem(1.1),(0,-.1,9.9)),.055,3000,'gold'); w.box((0,0,8.05),(8.4,.12,1.5),'dark',False,.04); w.text("SHERU BHAI",(0,-.12,8.05),1.15,'gold',.06); w.text("SHERU BHAI",(0,.12,8.05),1.15,'gold',.06,rz=180); w.out('gate')
def rot90(s0,m):
    s=Sculpt(); s.p=[]
    for p in s0.p:
        r=max(np.abs(p[1]).max(),np.abs(p[2]).max()); s.p.append((lambda P,g=p[0]:g(np.c_[-P[:,1]*m,P[:,0]*m,P[:,2]]),V(-r,-r,-r),V(r,r,r),*p[3:]))
    return s
def wall():
    w=W(); w.box((0,0,1.6),(10,.6,3.2),'cream',True); w.box((0,0,3.3),(10,.9,.25),'marble'); w.box((0,0,.2),(10,.8,.4),'stone'); [w.cyl((x,0,3.4),(x,0,4.3),.05,.02,'gold',5) for x in np.linspace(-4.6,4.6,14)]; w.box((5,0,1.9),(1,1,3.8),'marble'); w.ball((5,0,4.1),.38,'gold'); w.out('wall')
def fountain():
    w=W(); w.cyl((0,0,0),(0,0,.8),7,7,'marble',36,True); w.cyl((0,0,.6),(0,0,.86),6.4,6.4,'water',36); w.cyl((0,0,.5),(0,0,2.4),1.6,1.2,'marble',20); w.cyl((0,0,2.2),(0,0,2.8),1.5,3.2,'marble',28); w.cyl((0,0,2.7),(0,0,2.84),3,3,'water',28); w.sculpt(place_s(lion_statue(),(0,0,2.8)),.05,5200,'gold'); [w.ball((math.cos(a)*6.7,math.sin(a)*6.7,1.),.25,'gold',8) for a in np.linspace(0,6.28,12,endpoint=False)]; w.out('fountain')
def statue(): w=W(); w.box((0,0,1.),(3,4,2),'dark',True,.08); w.box((0,0,2.05),(3.2,4.2,.15),'gold'); w.sculpt(place_s(lion_statue(),(0,0,2.1)),.045,6000,'gold'); w.out('statue')
def palm():
    w=W(); r=np.random.RandomState(4); p=V(0,0,0); 
    for i in range(8): q=V(.09*i*i*.14,0,(i+1)*.95); w.cyl(p,q,.24-.012*i,.2-.012*i,'trunk',8); p=q
    b=w.bm('leaf')
    for i in range(15):
        a=i*2.4; e=.55-.09*(i%5); prev=None; L=3.6
        for j in range(7):
            t=j/6; c=p+V(math.cos(a),math.sin(a),0)*L*t*(.75+.1*(i%3))+V(0,0,e*L*t*1.5-2.9*t*t); sd=V(-math.sin(a),math.cos(a),0)*(.55*math.sin(min(1,t*1.15+.12)*math.pi)+.02); q=[b.verts.new(c+sd-V(0,0,.22*(t>0))),b.verts.new(c+V(0,0,.04)),b.verts.new(c-sd-V(0,0,.22*(t>0)))]
            if prev: b.faces.new((prev[0],q[0],q[1],prev[1])); b.faces.new((prev[1],q[1],q[2],prev[2]))
            prev=q
    [w.ball(tuple(p+V(math.cos(a)*.3,math.sin(a)*.3,-.25)),.17,'trunk',6) for a in(0,2,4)]; w.out('palm')
def tree():
    w=W(); w.cyl((0,0,0),(0,0,2.6),.26,.18,'trunk',8); s=Sculpt(); r=np.random.RandomState(1); [s.ell((r.uniform(-1.2,1.2),r.uniform(-1.2,1.2),r.uniform(2.9,5)),(r.uniform(.7,1.2),)*3,'224411',k=.2) for _ in range(16)]
    r2=np.random.RandomState(5); [s.ell((r2.uniform(-1.35,1.35),r2.uniform(-1.35,1.35),r2.uniform(2.6,5.4)),(.38,)*3,'224411',k=.12) for _ in range(46)]; w.sculpt(s,.17,1500,'leaf'); w.out('tree')
def bush(): w=W(); s=Sculpt(); r=np.random.RandomState(2); [s.ell((r.uniform(-.8,.8),r.uniform(-.4,.4),r.uniform(.2,.6)),(r.uniform(.25,.45),)*3,'224411',k=.1) for _ in range(16)]; w.sculpt(s,.09,500,'leaf'); [w.ball((r.uniform(-.9,.9),r.uniform(-.55,.55),r.uniform(.6,.95)),.07,'flower',5) for _ in range(16)]; w.out('bush')
def lamp(): w=W(); w.cyl((0,0,0),(0,0,.5),.2,.12,'dark',8); w.cyl((0,0,.5),(0,0,5.6),.07,.05,'dark',8); w.cyl((0,0,5.5),(0,-1.3,5.9),.045,.04,'dark',6); w.ball((0,-1.35,5.72),.24,'glow',10); w.cyl((0,-1.35,5.85),(0,-1.35,6.05),.28,.05,'gold',10); w.out('lamp')
def towers():
    def t(n,f): w=W(); f(w); w.out('t%d'%n)
    def a(w): w.box((0,0,20),(18,18,40),'wall',True); w.box((0,0,40.3),(19,19,.6),'gold'); w.box((0,0,45),(12,12,9),'wall'); w.box((0,0,49.7),(12.8,12.8,.5),'gold'); w.cyl((0,0,50),(0,0,60),.35,.05,'gold',8); w.box((0,0,2.2),(18.8,18.8,4.4),'shop'); w.box((0,0,4.6),(19.4,19.4,.4),'gold')
    def b(w):
        w.cyl((0,0,0),(0,0,54),9.5,9.5,'wall',28); w.col.append([0,27,0,17,54,17,0]); [w.cyl((0,0,z),(0,0,z+.5),9.9,9.9,'gold',28) for z in(4.5,18,31,44,54)]; w.ball((0,0,54.4),8,'gold',22,(1,1,.55))
    def c(w):
        for i in range(12): w.box((0,0,2.5+i*5),(19-i*.75,19-i*.75,5),'wall',i==0,0,i*4.); w.box((0,0,5+i*5),(19.5-i*.75,19.5-i*.75,.3),'gold',False,0,i*4.)
        w.col.append([0,30,0,17,60,17,0]); w.cyl((0,0,60),(0,0,72),.5,.05,'gold',8)
    def d(w): 
        w.box((0,0,12),(22,18,24),'wall',True); w.box((0,0,24.2),(22.8,18.8,.5),'marble'); w.box((0,0,2),(22.6,18.6,4),'shop'); w.box((0,0,4.2),(24,20.5,.35),'red')
        for z in range(7,24,4): w.box((0,-9.5,z-1.4),(20,1.4,.18),'marble'); w.box((0,-10.15,z-.8),(20,.06,1),'gold')
        w.box((-5,3,25.5),(4,4,2.4),'cream')
    def e(w): 
        for m in(1,-1): w.box((m*6,0,24+m*5),(9.5,16,48+m*10),'wall',True); w.box((m*6,0,48.2+m*10),(10,16.6,.5),'gold')
        w.box((0,0,30),(5,9,3.4),'glassw'); w.box((0,0,2.2),(22.5,17,4.4),'shop')
    def f(w): 
        w.box((0,0,5.5),(20,16,11),'cream',True); w.box((0,0,11.2),(21,17,.5),'roof'); w.box((0,-8.1,2.2),(17,.2,3),'glassw'); w.box((0,-9.2,4.2),(18,2.4,.2),'red'); [w.box((x,-8.1,8),(2,.2,2.4),'glassw') for x in(-7,-2.4,2.4,7)]; [w.box((x,-8.15,6.6),(2.5,.4,.2),'marble') for x in(-7,-2.4,2.4,7)]; [w.box((m*10.1,y,8),(.2,2,2.4),'glassw') for m in(1,-1) for y in(-4,0,4)]; w.box((0,8.1,8),(14,.2,2.4),'glassw')
    for i,q in enumerate((a,b,c,d,e,f)): t(i,q)
def police():
    w=W(); w.box((0,0,4.5),(26,14,9),'cream',True); w.box((0,0,9.2),(27,15,.5),'blue'); w.box((0,-7.05,2.2),(5,.2,4),'glassw'); [w.box((x,-7.05,z),(2.6,.2,2),'glassw') for x in(-10,-6,6,10) for z in(2.6,6.6)]; w.box((0,-8.5,4.5),(9,3,.4),'blue'); [w.col_column(x,-9.6,0,4.3,.25) for x in(-4,4)]; w.text('JUNGLE POLICE',(0,-7.3,7.2),1.5,'gold',.12); w.text('SAFETY FOR ALL ANIMALS',(0,-10.05,4.5),.36,'white',.03); w.cyl((0,-7.2,10),(0,-7.6,10),1.2,1.2,'gold',6); w.cyl((10,3,9),(10,3,17),.12,.06,'dark',6); w.out('police')
def auction():
    w=W(); w.box((0,8,5),(26,.6,10),'marble',True); [w.box((m*13,0,5),(.6,16,10),'marble',True) for m in(1,-1)]; w.box((0,0,10.2),(28,18,.6),'marble'); w.box((0,0,10.7),(27,17,.4),'gold'); w.box((0,0,.1),(26,16,.2),'floor'); [w.col_column(x,-7.6,.1,10,.5) for x in(-12,-6,6,12)]; w.text('GOLDEN AUCTION',(0,-9.1,10.25),1.3,'gold',.1); w.box((0,5,.7),(12,4,1.2),'red',True); w.box((0,3.6,1.9),(1.4,.9,1.4),'wood'); w.cyl((3.6,5.4,1.3),(3.6,5.4,1.9),1.3,1.3,'gold',24)
    for i in range(3):
        for j in range(5): x=(j-2)*2.2; w.box((x,-1-i*1.9,.55),(1.1,1,.7),'red',False,.08); w.box((x,-1.5-i*1.9,1.2),(1.1,.16,1.1),'red',False,.06)
    [w.ball((x,0,8.5),.35,'glow',10) for x in(-8,0,8)]; w.out('auction')
def chai():
    w=W(); w.box((0,.6,.55),(4.6,1.2,1.1),'wood',True); w.box((0,.6,1.13),(4.9,1.5,.08),'marble'); [w.cyl((x,y,0),(x,y,2.9),.06,.06,'wood',6) for x in(-2.3,2.3) for y in(-.2,2.4)]
    for i in range(8): w.box((-2.45+i*.7,.9,3.02),(.7,3.6,.08),'red' if i%2 else 'white')
    w.text('SHERU CHAI',(0,-.95,2.75),.62,'gold',.04); w.ball((1.2,.6,1.4),.26,'gold',12,(1,1,.85)); w.cyl((1.4,.6,1.4),(1.72,.6,1.58),.05,.03,'gold',6); [w.cyl((-1.6+i*.3,.5,1.17),(-1.6+i*.3,.5,1.34),.055,.075,'white',8) for i in range(6)]; [w.cyl((x,-2.2,0),(x,-2.2,.5),.3,.3,'wood',10) for x in(-1.6,0,1.6)]; w.out('chai')
def hangout():
    w=W(); w.box((0,4,3),(18,8,6),'cream',True); w.box((0,4,6.3),(19.5,9.5,.6),'roof'); w.box((0,-.05,1.7),(3,.2,3.2),'wood'); [w.box((x,-.05,2.6),(2.6,.2,1.8),'glassw') for x in(-6,6)]; [w.cyl((x,-4,0),(x,-4,7.4),.2,.2,'wood',8,True) for x in(-5,5)]; w.box((0,-4,6.2),(11,.4,2.6),'wood'); w.text('JUNGLE GANG',(0,-4.25,6.55),1.35,'gold',.06); w.text('DIFFERENT SPECIES, SAME ATTITUDE',(0,-4.25,5.4),.38,'white',.03)
    w.box((0,-2,.55),(1.6,1.2,1.0),'wood',True,.12); w.box((0,-1.45,1.35),(1.6,.3,1.9),'wood',False,.1); w.out('hangout')
def terminal():
    w=W(); w.box((0,0,5),(60,16,10),'glassw',True); [w.box((-30+i*6,-8.2,5),(.5,.5,10),'marble') for i in range(11)]; w.box((0,-1,10.4),(64,21,.8),'marble'); w.box((0,-11.4,10.4),(64,.2,.4),'gold'); w.text('SHERU INTERNATIONAL AIRPORT',(0,-11.6,11.9),2,'gold',.12); w.cyl((38,2,0),(38,2,24),2.2,1.8,'marble',16,True); w.cyl((38,2,24),(38,2,28),3,4.2,'glassw',16); w.cyl((38,2,28),(38,2,28.6),4.6,4.2,'gold',16); w.out('terminal')
def mound(rx,rz,top,seed):
    """an island that rises out of the water: sand at the edge, grass on top; it is also what Sheru stands on"""
    r=np.random.RandomState(seed); w=W(); N=40; ph=r.uniform(0,6,4); rings=(0,.22,.44,.62,.76,.87,.95,1.02,1.1); hs=(1.,.97,.86,.66,.45,.26,.1,-.12,-.42); g=[]
    for k,(q,h) in enumerate(zip(rings,hs)):
        row=[]
        for i in range(N):
            a=2*math.pi*i/N; e=1+.1*math.sin(2*a+ph[0])+.07*math.sin(3*a+ph[1])+.04*math.sin(5*a+ph[2]); row.append((math.cos(a)*rx*q*e,math.sin(a)*rz*q*e,h*top+(r.uniform(-.04,.04)*top if 0<k<6 else 0)))
        g.append(row)
    G=w.bm('grass_'); Q=w.bm('sand'); 
    for k in range(len(g)-1):
        b=G if k<4 else Q
        for i in range(N):
            j=(i+1)%N; f=[g[k][i],g[k][j],g[k+1][j],g[k+1][i]]; f=f[1:] if k==0 else f
            b.faces.new([b.verts.new(v) for v in (f if k else [g[0][0],g[1][i],g[1][j]][::1])][::(1 if k==0 else -1)]).smooth=True
    for b in (G,Q): bmesh.ops.remove_doubles(b,verts=b.verts,dist=.001)
    return w
def palm_at(w,x,y,z,k,seed,lean):
    r=np.random.RandomState(seed); p=V(x,y,z-.3); a0=r.uniform(0,6)
    for i in range(7): q=p+V(math.cos(a0)*lean*i*.06,math.sin(a0)*lean*i*.06,1.05*k); w.cyl(p,q,(.24-.014*i)*k,(.21-.014*i)*k,'trunk',7); p=q
    b=w.bm('leaf')
    for i in range(12):
        a=i*2.4+a0; e=.55-.09*(i%5); prev=None; L=3.5*k
        for j in range(6):
            t=j/5; c=p+V(math.cos(a),math.sin(a),0)*L*t*(.75+.1*(i%3))+V(0,0,(e*3.5*t*1.5-2.9*t*t)*k); sd=V(-math.sin(a),math.cos(a),0)*((.55*math.sin(min(1,t*1.15+.12)*math.pi)+.02)*k); q=[b.verts.new(c+sd-V(0,0,.22*(t>0))),b.verts.new(c+V(0,0,.04)),b.verts.new(c-sd-V(0,0,.22*(t>0)))]
            if prev: b.faces.new((prev[0],q[0],q[1],prev[1])); b.faces.new((prev[1],q[1],q[2],prev[2]))
            prev=q
    w.col.append([x,z+3,-y,.5,7,.5,0])
def isles():
    mound(30,24,2.6,3).out('isle')
    # what stands on it: palms, a beach hut with a table, rocks, a rowing boat pulled up on the sand
    w=W(); r=np.random.RandomState(12)
    for i,(x,y,k) in enumerate(((-11,6,1.15),(-6,11,1.),(9,9,1.25),(14,-2,1.05),(-15,-5,1.1),(3,13,.95),(16,5,.9))): palm_at(w,x,y,2.62*(1-.55*((x/30)**2+(y/24)**2)*2) if True else 0,k,i,.8+.5*(i%3))
    w.box((0,2,2.55),(7,5,.3),'wood',True); [w.cyl((x,y,2.4),(x,y,5.3),.1,.1,'wood',7) for x in(-3.2,3.2) for y in(-.2,4.2)]
    for i in range(6): z=5.2+i*.34; w.box((0,2,z),(8.4-i*1.35,6.4-i*1.05,.36),'straw')
    w.box((0,3.6,3.2),(4.4,.5,1.),'wood',True); w.box((0,3.6,3.74),(4.8,.8,.08),'marble'); [w.cyl((x,1.2,2.7),(x,1.2,3.2),.26,.26,'red',10) for x in(-1.6,0,1.6)]
    for i in range(14): a=r.uniform(0,6.28); q=r.uniform(.86,1.); k=r.uniform(.5,1.7); w.ball((math.cos(a)*30*q,math.sin(a)*24*q,.1),k,'stone',7,(1.2,1,.7))
    w.box((-7,-17.5,1.0),(1.5,4.6,.5),'red',True,.2,25); w.box((-7,-17.5,1.3),(1.1,3.8,.12),'wood',False,0,25); w.out('isletop')
    # a lighthouse on the rocks
    w=W(); w.cyl((0,0,1.6),(0,0,3.2),5.2,4.8,'stone',20,True)
    for i in range(7): z=3.2+i*2.7; w.cyl((0,0,z),(0,0,z+2.7),2.9-i*.18,2.9-(i+1)*.18,'white' if i%2==0 else 'red',24)
    w.col.append([0,12.6,0,4.4,19,4.4,0]); w.cyl((0,0,22.1),(0,0,22.5),2.7,2.7,'dark',24); w.cyl((0,0,22.5),(0,0,24.8),1.2,1.2,'light',14); [w.cyl((math.cos(a)*1.5,math.sin(a)*1.5,22.5),(math.cos(a)*1.5,math.sin(a)*1.5,24.8),.07,.07,'dark',5) for a in np.linspace(0,6.28,9)]; w.cyl((0,0,24.8),(0,0,26.4),2.1,.1,'red',20); w.ball((0,0,26.5),.25,'gold',8)
    for i in range(10): a=2*math.pi*i/10; w.cyl((math.cos(a)*2.55,math.sin(a)*2.55,22.5),(math.cos(a)*2.55,math.sin(a)*2.55,23.4),.05,.05,'white',5); c=2*math.pi*(i+1)/10; w.cyl((math.cos(a)*2.55,math.sin(a)*2.55,23.4),(math.cos(c)*2.55,math.sin(c)*2.55,23.4),.05,.05,'white',5)
    w.box((8.5,2,3.3),(5,6,3.4),'cream',True); w.box((8.5,2,5.2),(5.8,6.8,.5),'roof'); w.box((8.5,-1.03,3.),(1.2,.1,2.4),'wood')
    for i in range(16): a=r.uniform(0,6.28); q=r.uniform(.7,1.); w.ball((math.cos(a)*30*q,math.sin(a)*24*q,.5),r.uniform(.8,2.3),'stone',7,(1.2,1,.75))
    palm_at(w,-13,4,1.6,1.,9,1.); palm_at(w,-9,-9,1.5,.9,10,.7); w.out('light')
def rock(w,c,r,m,R,sq=(1.15,1,.75)):
    b=w.bm(m); q=bmesh.ops.create_icosphere(b,subdivisions=2,radius=1); d=R.normal(size=(4,3)); d/=np.linalg.norm(d,axis=1)[:,None]; h=R.uniform(.62,.9,4)
    for v in q['verts']:
        p=np.array(v.co)
        for i in range(4): t=p@d[i]; p=p-d[i]*max(0,t-h[i]) # flat, broken faces
        v.co=tuple(p*r*V(*sq)*(1+R.uniform(-.05,.05))+V(*c))
def setu():
    """one piece of the long stone bridge: rough slabs laid by hand, boulders along both sides, a lamp"""
    for n in(0,1):
        R=np.random.RandomState(20+n); w=W(); y=-12.3
        while y<12.2:
            d=min(R.uniform(2.1,3.1),12.4-y); x=-7.9
            while x<7.8:
                l=min(R.uniform(2.2,3.9),7.95-x); l=l if 7.95-x-l>1. else 7.95-x; z=R.uniform(-.035,.0); b=w.bm(('rock1','rock2','rock1','rock3')[R.randint(4)]); g=.07; T=[(x+g+R.uniform(0,.12),y+g+R.uniform(0,.12)),(x+l-g-R.uniform(0,.12),y+g+R.uniform(0,.12)),(x+l-g-R.uniform(0,.12),y+d-g-R.uniform(0,.12)),(x+g+R.uniform(0,.12),y+d-g-R.uniform(0,.12))]
                cx,cy=x+l/2,y+d/2; top=[b.verts.new((cx+(a-cx)*.95,cy+(c-cy)*.95,z)) for a,c in T]; mid=[b.verts.new((a,c,z-.09)) for a,c in T]; low=[b.verts.new((a,c,z-.5)) for a,c in T]; b.faces.new(top)
                for i in range(4): j=(i+1)%4; b.faces.new((mid[i],mid[j],top[j],top[i])); b.faces.new((low[i],low[j],mid[j],mid[i]))
                x+=l
            y+=d
        for m in(1,-1):
            y=-12
            while y<12: r=R.uniform(.75,1.5); rock(w,(m*(8.6+R.uniform(-.1,.5)),y,-.25+R.uniform(-.1,.25)),r,('rock1','rock3','rock2')[R.randint(3)],R); y+=r*1.5
            for _ in range(7): rock(w,(m*R.uniform(9.6,12.),R.uniform(-12,12),-1.+R.uniform(-.2,.3)),R.uniform(.7,1.6),('rock3','rock1')[R.randint(2)],R)
        m=1 if n else -1; w.cyl((m*8.3,0,.5),(m*8.3,0,2.4),.22,.16,'rock2',7); w.cyl((m*8.3,0,2.4),(m*8.3,0,2.75),.16,.46,'gold',12); w.ball((m*8.3,0,2.86),.2,'glow',8,(1,1,1.5)); w.out('setu%d'%n)
def arch():
    w=W(); R=np.random.RandomState(4)
    for m in(1,-1):
        for i in range(8): z=i*1.35; k=2.7-i*.07; w.box((m*9.6,0,z+.68),(k,k,1.3),('rock1','rock2','rock3')[i%3],False,.1)
        w.col.append([m*9.6,5.4,0,2.8,10.8,2.8,0]); w.box((m*9.6,0,11.),(3.4,3.4,.4),'gold',False,.08); lathe(w,(m*9.6,0,11.2),[(1.3,0),(1.6,.6),(1.3,1.3),(.5,1.9),(.12,2.4),(.05,3.)],'gold',16)
        w.cyl((m*9.6,0,13.8),(m*9.6,0,18),.07,.05,'wood',6); b=w.bm('saffron'); P=[b.verts.new(p) for p in((m*9.6,.02,17.9),(m*9.6,.02,15.6),(m*9.6-m*3.2,.3,16.9))]; b.faces.new(P); P=[b.verts.new(p) for p in((m*9.6,.0,17.9),(m*9.6-m*3.2,.28,16.9),(m*9.6,.0,15.6))]; b.faces.new(P)
        for y in(1,-1): rock(w,(m*12.4,y*2.4,.4),1.5,'rock1',R); rock(w,(m*7.9,y*2.3,.1),.8,'rock3',R)
    w.box((0,0,9.7),(16.8,2.,2.2),'rock2',False,.12); w.box((0,0,10.95),(17,2.4,.3),'gold'); w.col.append([0,9.8,0,17,2.4,2.4,0]); [w.box((0,m*1.03,9.7),(10.6,.12,1.9),'dark',False,.03) for m in(1,-1)]; w.text('RAM SETU',(0,-1.12,9.7),1.7,'gold',.1); w.text('RAM SETU',(0,1.12,9.7),1.7,'gold',.1,rz=180); w.out('arch')
def lathe(w,c,pr,m,n=20):
    b=w.bm(m); rows=[[b.verts.new((c[0]+math.cos(2*math.pi*i/n)*r,c[1]+math.sin(2*math.pi*i/n)*r,c[2]+z)) for i in range(n)] for r,z in pr]
    for k in range(len(rows)-1):
        for i in range(n): j=(i+1)%n; b.faces.new((rows[k][i],rows[k][j],rows[k+1][j],rows[k+1][i])).smooth=True
    b.faces.new(rows[-1])
ONION=((.86,0),(1.,.18),(1.07,.42),(1.02,.68),(.84,.94),(.55,1.18),(.27,1.38),(.1,1.6),(.045,1.95),(.02,2.3))
def palace():
    """the golden palace of the second island: an open hall of pillars under golden domes"""
    w=W(); H=1.2; w.box((0,0,H/2),(46,34,H),'marble',True); w.box((0,0,H-.05),(46.6,34.6,.16),'gold'); w.box((0,0,H+.02),(44,32,.06),'floor')
    for i in range(6): w.box((0,-17.3-i*.6-.3,(H-.2*i-.2)/2),(14,.62,H-.2*i-.2+.001),'marble')
    a=math.atan2(H,3.9); L=math.hypot(3.9,H); w.col.append([0,H/2-.15*math.cos(a),17.+1.95,14,.3,L,0,math.degrees(a)])
    for x in(-21,-14,-7,7,14,21): w.col_column(x,-15,H,9.6,.55)
    for x in(-21,21):
        for y in(-9,-3,3,9): w.col_column(x,y,H,9.6,.55)
    for x in(-10.5,10.5):
        for y in(-7,1,9): w.col_column(x,y,H,9.6,.5)
    w.box((0,15.6,5.5),(44,.6,8.6),'cream',True); [w.box((m*21.7,14,5.5),(.6,3.4,8.6),'cream',True) for m in(1,-1)]; [w.box((x,15.25,5.6),(3.4,.12,5.6),'red') for x in(-17,-10.5,10.5,17)]; [w.box((x,15.2,5.6),(3.9,.08,6.1),'gold') for x in(-17,-10.5,10.5,17)]
    w.box((0,0,10.3),(46,34,1.),'cream',True); w.box((0,0,9.9),(46.8,34.8,.3),'gold'); w.box((0,0,10.95),(47,35,.3),'gold'); [w.box((x,sy*17.,11.6),(1.1,.5,1.1),'gold',False,.12) for x in np.linspace(-22.4,22.4,17) for sy in(1,-1)]; [w.box((sx*23.,y,11.6),(.5,1.1,1.1),'gold',False,.12) for y in np.linspace(-15,15,12) for sx in(1,-1)]
    w.col+=[[0,11.6,17,46,1.2,.5,0],[0,11.6,-17,46,1.2,.5,0],[23,11.6,0,.5,1.2,34,0],[-23,11.6,0,.5,1.2,34,0]]
    w.box((0,1,14.),(26,18,6.2),'cream',True); w.box((0,1,17.3),(27.4,19.4,.5),'gold'); [w.box((x,1+sy*9.05,13.8),(1.9,.14,3.4),'glow') for x in(-9.6,-4.8,0,4.8,9.6) for sy in(1,-1)]; [w.box((sx*13.05,1+y,13.8),(.14,1.9,3.4),'glow') for y in(-5,0,5) for sx in(1,-1)]
    w.cyl((0,1,17.5),(0,1,20.4),7.4,7.2,'marble',32); [w.box((math.cos(q)*7.32,1+math.sin(q)*7.32,18.9),(1.2,1.2,1.7),'red',False,0,math.degrees(q)) for q in np.linspace(0,2*math.pi,12,endpoint=False)]; w.cyl((0,1,20.3),(0,1,20.8),7.8,7.8,'gold',32); lathe(w,(0,1,20.7),[(r*7.2,z*7.2) for r,z in ONION],'gold',36); w.col+=[[0,19.2,-1,12.4,3.6,12.4,0],[0,25,-1,11.4,8.6,11.4,0]]
    for sx in(1,-1):
        for sy in(1,-1):
            x,y=sx*19.6,sy*13.6; w.cyl((x,y,11),(x,y,17.6),2.5,2.4,'marble',20); w.cyl((x,y,17.5),(x,y,17.9),3.,3.,'gold',20); lathe(w,(x,y,17.8),[(r*2.5,z*2.5) for r,z in ONION],'gold',20); w.col+=[[x,14.4,-y,4.4,6.8,4.4,0],[x,19.6,-y,3.8,3.6,3.8,0]]
            for q in range(6): t=2*math.pi*q/6; w.box((x+math.cos(t)*2.42,y+math.sin(t)*2.42,14.6),(.9,.9,2.6),'glow',False,0,math.degrees(t))
    # the throne at the back, on three steps
    for i in range(3): w.box((0,11.2+i*.35,H+.15+i*.3),(9-i*1.4,6-i*.9,.3),'red' if i==2 else 'marble',True)
    w.box((0,12.,H+1.11),(2.6,1.6,.42),'gold',False,.1); w.box((0,11.85,H+1.36),(2.1,1.4,.12),'red',False,.05); w.box((0,12.9,H+2.7),(2.8,.4,3.4),'gold',True,.12); w.box((0,12.66,H+2.6),(2.,.1,2.4),'red',False,.04); [w.box((m*1.35,12,H+1.9),(.4,1.6,.5),'gold',False,.1) for m in(1,-1)]; w.sculpt(place_s(emblem(1.0),(0,12.7,H+4.7)),.05,2200,'gold')
    ls=lion_statue(); [w.sculpt(place_s(ls,(m*10.4,-20.2,1.0)),.055,2600,'gold') for m in(1,-1)]; [w.box((m*10.4,-20.2,.5),(3,4,1.),'dark',True,.08) for m in(1,-1)]
    for x in(-10,0,10): w.cyl((x,-1,8.),(x,-1,9.9),.05,.05,'gold',6); [w.ball((x+math.cos(q)*1.3,-1+math.sin(q)*1.3,8.),.16,'glow',6) for q in np.linspace(0,2*math.pi,12,endpoint=False)]; w.cyl((x,-1,7.86),(x,-1,7.96),1.34,1.34,'gold',20)
    w.box((0,-5,H+.07),(5,20,.05),'red'); [w.box((m*2.45,-5,H+.08),(.14,20,.05),'gold') for m in(1,-1)]
    for m in(1,-1):
        for y in(-9,-4,1): w.box((m*6.6,y,H+.28),(1.1,3,.56),'gold',False,.1); w.box((m*6.6,y,H+.6),(1.0,2.9,.2),'red',False,.07); w.box((m*7.2,y,H+.95),(.24,3,1.2),'gold',True,.08); w.col.append([m*6.6,H+.28,-y,1.1,.56,3,0])
    w.out('palace')
def bench():
    w=W(); [w.box((x,0,.24),(.14,.5,.46),'dark') for x in(-.8,.8)]; [w.box((0,y,.5),(2.1,.15,.06),'wood',False,.015) for y in(-.2,-.02,.16)]; [w.box((0,.3,z),(2.1,.05,.15),'wood',False,.015) for z in(.72,.92)]; [w.box((x,.28,.7),(.08,.08,.7),'dark') for x in(-.8,.8)]; w.col.append([0,.25,0,2.1,.5,.6,0]); w.col.append([0,.75,-.3,2.1,.6,.1,0]); w.out('bench')
def face(w,m,pts,ref,out=True):
    """a face that looks away from ref (or towards it)"""
    P=[V(*p) for p in pts]; n=np.cross(P[1]-P[0],P[2]-P[0]); c=sum(P)/len(P); d=n@(c-V(*ref))
    if (d<0)==out: pts=pts[::-1]
    q=[p for i,p in enumerate(pts) if np.linalg.norm(V(*p)-V(*pts[i-1]))>1e-4]
    if len(q)>2: b=w.bm(m); b.faces.new([b.verts.new(p) for p in q])
def hull(w,L,W,H,draft,deck,rise=.35,fine=.55,n=16,gun=.14,ms=('paint','dark','gold','wood'),lip=.0,flat=.0):
    S=[]
    for i in range(n+1):
        t=i/n; f=max(0,(t-fine)/(1-fine)); hb=W/2*(1-f**2.3)*(1-.08*max(0,1-t*4)); hb=max(hb,.03); y=L/2-L*t; z=H+rise*t**3*1.; k=-draft*(1-max(0,(t-.72)/.28)**2*.9); ch=.10*H+.55*f*H; yr=y-(.10*L*f if f>0 else 0)*.0
        rk=.09*L*f**2; S.append(dict(o=(hb,y,z),c=(hb*(.86-.30*f),y+rk*.8,ch),k=(0,y+rk*1.5,k),i=(max(hb-gun,.01),y+(.0 if t<1 else .1),z),d=(max(hb-gun*1.25,.01),y+(.0 if t<1 else .12),min(deck+flat*0,z-.02)),b=(hb+.03,y,z-.10),b2=(hb+.03,y,z-.22)))
    m1=lambda p:(-p[0],p[1],p[2])
    for s,e in zip(S,S[1:]):
        for g in(lambda p:p,m1):
            C=(0,(s['o'][1]+e['o'][1])/2,H*.5)
            for a,b_,mt in(('o','c',ms[0]),('c','k',ms[1])): face(w,mt,[g(s[a]),g(e[a]),g(e[b_]),g(s[b_])],C)
            face(w,ms[0],[g(s['o']),g(e['o']),g(e['i']),g(s['i'])],(0,C[1],-99)); face(w,ms[0],[g(s['i']),g(e['i']),g(e['d']),g(s['d'])],(0,C[1],s['d'][2]+.4),False)
            face(w,ms[2],[g(s['b']),g(e['b']),g(e['b2']),g(s['b2'])],C); face(w,ms[2],[g(s['b']),g(e['b']),g(e['o']),g(s['o'])],(0,C[1],-99))
        face(w,ms[3],[s['d'],e['d'],m1(e['d']),m1(s['d'])],(0,0,-99))
    s=S[0]; face(w,ms[0],[s['o'],s['c'],m1(s['c']),m1(s['o'])],(0,-99,0)); face(w,ms[1],[s['c'],s['k'],m1(s['c'])],(0,-99,0)); y=s['o'][1]; face(w,ms[0],[(s['i'][0],y-gun,s['i'][2]),(s['i'][0],y-gun,s['d'][2]),(-s['i'][0],y-gun,s['d'][2]),(-s['i'][0],y-gun,s['i'][2])],(0,99,0)); face(w,ms[0],[s['o'],(s['i'][0],y-gun,s['i'][2]),(-s['i'][0],y-gun,s['i'][2]),m1(s['o'])],(0,0,-99))
    return S
def ship():
    """a white river steamer with gold rails"""
    w=W(); hull(w,52,11.2,3.1,1.3,2.72,1.7,.6,20,.2,('white','dark','gold','wood'))
    for q,(z,L,wd) in enumerate(((2.75,30,8.6),(5.5,24,7.4),(8.2,12,5.6))):
        w.box((0,6-q*1.5,z+1.3),(wd,L,2.6),'white'); w.box((0,6-q*1.5,z+2.68),(wd+1.4,L+1.6,.18),'gold'); [w.box((m*(wd/2+.02),6-q*1.5-L/2+1.6+i*2.4,z+1.5),(.06,1.5,1.1),'glassw') for m in(1,-1) for i in range(int(L/2.4))]
    [w.cyl((0,y,10.8),(0,y+.6,15.4),1.15,1.,'red',16) for y in(8,3.4)]; [w.cyl((0,y+.45,14.3),(0,y+.6,15.5),1.08,1.06,'dark',16) for y in(8,3.4)]; w.cyl((0,-20,3.6),(0,-20,13),.14,.06,'gold',6)
    w.col+=[[0,1.2,0,10.4,4.6,40,0],[0,1.6,22,5.4,5,8,0],[0,6.9,-4.5,8.6,8.4,28,0]]; w.out('ship')
def hill():
    import random; r=np.random.RandomState(8); w=W(); b=w.bm('stone'); n=26; g={}
    pk=[(r.uniform(-.7,.7),r.uniform(-.6,.6),r.uniform(.4,1),r.uniform(.2,.4)) for _ in range(7)]
    for i in range(n+1):
        for j in range(n+1):
            x,y=i/n*2-1,j/n*2-1; e=max(0,1-max(abs(x),abs(y))**3); h=sum(H*math.exp(-((x-a)**2+(y-c)**2)/q**2) for a,c,H,q in pk); g[i,j]=b.verts.new((x*110+r.uniform(-2,2),y*70+r.uniform(-2,2),max(0,h*e*70*(1+r.uniform(-.09,.09)))-1))
    for i in range(n):
        for j in range(n): b.faces.new((g[i,j],g[i+1,j],g[i+1,j+1],g[i,j+1])).smooth=True
    w.out('hill')
def bridge():
    w=W(); L=74; [w.box((m*7.6,0,.9),(.5,L,1.5),'marble',True) for m in(1,-1)]; w.box((0,0,-.35),(15.6,L,.7),'stone'); 
    for m in(1,-1):
        w.box((m*7.6,0,1.72),(.7,L,.16),'gold')
        for y in(-22,22): w.box((m*8.4,y,9),(1.4,2,22),'marble',True); w.box((m*8.4,y,20.3),(1.9,2.5,.5),'gold'); w.ball((m*8.4,y,21.2),.8,'gold')
        for i in range(-9,10):
            y=i*3.6; z=3.2+15.5*(min(1,abs(y)/22) if abs(y)<22 else max(.0,1-(abs(y)-22)/15))**1.7; w.cyl((m*8.4,y,1.7),(m*8.4,y,z),.05,.05,'dark',5)
            y2=y+3.6; z2=3.2+15.5*(min(1,abs(y2)/22) if abs(y2)<22 else max(.0,1-(abs(y2)-22)/15))**1.7
            if i<9: w.cyl((m*8.4,y,z),(m*8.4,y2,z2),.16,.16,'gold',6)
    [w.box((0,y,19.4),(17,1,1.2),'marble') for y in(-22,22)]; [w.cyl((m*6,y,-8),(m*6,y,-.4),1.3,1.1,'stone',10) for m in(1,-1) for y in(-22,22)]; w.out('bridge')
def small():
    w=W(); w.cyl((0,-.06,0),(0,.06,0),.5,.5,'gold',24); w.sculpt(place_s(emblem(.36),(0,-.03,0)),.03,700,'gold'); w.out('coin')
    w=W(); R=6
    for i in range(36): a=2*math.pi*i/36; b_=2*math.pi*(i+1)/36; w.cyl((math.cos(a)*R,0,math.sin(a)*R),(math.cos(b_)*R,0,math.sin(b_)*R),.35,.35,'gold',8)
    w.sculpt(place_s(emblem(.9),(0,0,R+1)),.07,1200,'gold'); w.out('ring')
ALL=dict(mansion=mansion,gate=gate_fix,wall=wall,fountain=fountain,statue=statue,palm=palm,tree=tree,bush=bush,lamp=lamp,towers=towers,police=police,auction=auction,chai=chai,hangout=hangout,terminal=terminal,hill=hill,isles=isles,ship=ship,setu=setu,arch=arch,palace=palace,bench=bench,bridge=bridge,small=small)
if __name__=='__main__':
    for n in sys.argv[1:] or ALL: ALL[n]()
