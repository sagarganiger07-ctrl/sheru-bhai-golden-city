import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
from characters import cat,mane,GOLD
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','models')
smax=lambda a,b,k:np.maximum(a,b)+np.maximum(k-np.abs(a-b),0)**2/(4*k)
MATS=dict(paint=dict(rough=.25,metal=.2),glass=dict(col=(.05,.07,.1),rough=.05),gold=dict(col=(.95,.68,.2),rough=.25,metal=.9),dark=dict(col=(.05,.05,.06),rough=.6),chrome=dict(col=(.85,.86,.9),rough=.15,metal=.9),light=dict(col=(1,.97,.85),emit=(1,.97,.85)),tail=dict(col=(.9,.06,.05),emit=(.9,.06,.05)),blue=dict(col=(.1,.2,1),emit=(.1,.2,1)),seat=dict(col=(.45,.25,.14),rough=.7),white=dict(col=(.95,.94,.92),rough=.5),wood=dict(col=(.36,.2,.1),rough=.6))
def M(n): return mat(n,**MATS[n])
class Rig:
    """one sculpt per material, then a single multi-material mesh"""
    def __init__(r): r.l={}; r.vox={}
    def __getitem__(r,m):
        if m not in r.l: r.l[m]=Sculpt()
        return r.l[m]
    def make(r,name,vox=.03,tris=dict(),dflt=900):
        os_=[]
        for m,s in r.l.items():
            P,F=s.mesh(r.vox.get(m,vox)); o=obj(name+m,P,F,None,M(m),tris.get(m,dflt)); flip(o); os_.append(o)
        return join(os_,name)
def join(os_,name):
    for o in bpy.context.selected_objects:o.select_set(False)
    for o in os_:o.select_set(True)
    bpy.context.view_layer.objects.active=os_[0]
    if len(os_)>1: bpy.ops.object.join()
    os_[0].name=name; os_[0].data.name=name; return os_[0]
def lion_badge(s,c,r,k='y'):
    """little golden lion face, flat against the surface facing -Y (or up)"""
    q=Sculpt(); q.off=V(0,0,0); q.sc=1; cat(q,GOLD,GOLD); mane(q,GOLD,GOLD,.12,2,13,3,.05)
    f0=[(p[0],p[5],p[6]) for p in q.p]; c=V(*c); sc=r/.29
    def f(P):
        Q=(P-c)/sc
        if k=='z': Q=np.c_[Q[:,0],-Q[:,2],Q[:,1]*-1]  # face up
        if k=='x': Q=np.c_[Q[:,1],-Q[:,0],Q[:,2]]
        if k=='-x': Q=np.c_[-Q[:,1],Q[:,0],Q[:,2]]
        d=np.full(len(P),9.)
        for g,_,_ in f0: d=np.minimum(d,g(Q))
        return d*sc
    s.custom(f,c-r*1.3,c+r*1.3,GOLD)
def slab(prof,wid,L,z0,taper,tum,zm,k=.09,off=0.):
    ts=np.array([p[0] for p in prof]); zs=np.array([p[1] for p in prof]); wt=np.array([p[0] for p in wid]); ww=np.array([p[1] for p in wid])
    def f(P):
        t=np.clip(P[:,1]/L+.5,0,1); top=np.interp(t,ts,zs); w=np.interp(t,wt,ww)-tum*np.abs(P[:,2]-zm)**1.6
        d=smax(np.abs(P[:,0])-w,P[:,2]-top,k); d=smax(d,z0-P[:,2],k*.6); return smax(d,np.abs(P[:,1])-L/2+taper*(P[:,2]-zm)**2,k)-off
    return f
# driver: side (right-hand drive), hip height, y, size. The game's Vehicle.SEAT table holds the same numbers
SEAT=dict(royal=(-.4,.68,0,1),super=(-.36,.29,0,.85),hyper=(-.36,.33,-.05,.88),coupe=(-.36,.38,0,.92),boxy=(-.42,.98,-.25,1),police=(-.42,.98,-.25,1),legend=(-.4,.87,-.05,1),sedan=(-.37,.45,.05,.96),classic=(-.3,.69,.5,1))
def car(name,L,W,wr,wf,wb,z0,prof,wid,cab,cw,grille,feat=(),tum=.25,lights='bar',wheel='alloy',k=.1,taper=.35,hood_badge=None):
    reset(); r=Rig(); zt=max(p[1] for p in prof); H=max(p[1] for p in cab); lo=(-W/2-.2,-L/2-.2,0); hi=(W/2+.2,L/2+.2,H+.2)
    b=slab(prof,[(t,w*W/2) for t,w in wid],L,z0,taper,tum,z0+.32,k); pa=r['paint']; pa.custom(b,lo,hi,'ffffff',k=.02)
    yf=-L/2+wf*L; yb=-L/2+wb*L
    c0,c1=cab[0][0],cab[-1][0]
    def cabf(off=0): 
        g=slab(cab,[(0,cw*W/2),(1,cw*W/2)],L,z0+.3,0,.18 if 'box' not in feat else .06,zt,.12 if 'box' not in feat else .07,off)
        return lambda P:np.maximum(g(P),np.maximum(-L/2+c0*L-P[:,1],P[:,1]-(-L/2+c1*L)))
    r['glass'].custom(cabf(),lo,hi,'111111'); g=cabf(.014)
    ct=np.array([p[0] for p in cab]); cz=np.array([p[1] for p in cab])
    if 'open' not in feat:
        roof=lambda P:np.maximum(g(P),np.maximum(np.interp(np.clip(P[:,1]/L+.5,0,1),ct,cz)-.045-P[:,2]+.0*P[:,0],H*.9-P[:,2]))
        pa.custom(roof,lo,hi,'ffffff',k=.004)
        mid=-L/2+(c0+(c1-c0)*.52)*L
        pil=lambda P:np.maximum(np.maximum(g(P),np.minimum(np.abs(P[:,1]-mid)-.045,np.abs(P[:,1]-(-L/2+(c1-(c1-c0)*(.12 if 'box' in feat else .2))*L))-.06)),cw*W/2-.24-np.abs(P[:,0])); pa.custom(pil,lo,hi,'ffffff',k=.004)
        if 'box' in feat: 
            for m in(1,-1): pa.box((m*(cw*W/2-.05),-L/2+c0*L+.03,(zt+H)/2-.05),(.04,.045,(H-zt)/2-.05),'ffffff',k=.01,r=.02)
    for y in(yf,yb):
        for m in(1,-1): pa.custom(lambda P,y=y,m=m:np.maximum(np.hypot(P[:,1]-y,P[:,2]-wr)-wr*1.16,W/2-.36-P[:,0]*m),(-W/2-.3 if m<0 else W/2-.4,y-wr*1.3,0),(W/2+.3 if m>0 else -W/2+.4,y+wr*1.3,wr*2.3),'ffffff',k=.02,op='s')
    d=r['dark']; d.box((0,0,z0+.12),(W/2-.33,L/2-.28,.1),'111111',r=.05)
    for m in(1,-1): d.box((m*(W/2-.08),(yf+yb)/2,z0+.03),(.06,(yb-yf)/2-wr*1.25,.05),'111111',r=.03)
    # cabin: dark floor just above the deck, two seats and a steering wheel, seen through the glass
    pt=np.array([p[0] for p in prof]); pz=np.array([p[1] for p in prof]); gi=cabf(-.05); sx,sh,sy,ss=SEAT[name]
    d.custom(lambda P:np.maximum(gi(P),P[:,2]-np.interp(P[:,1]/L+.5,pt,pz)-.022),lo,hi,'111111')
    for m in(1,-1): r['seat'].box((m*abs(sx),sy+.3*ss,sh+.36*ss),(.2*ss,.05,.34*ss),'6b3b20',r=.05,rot=(-10,0,0)); r['seat'].box((m*abs(sx),sy+.36*ss,sh+.74*ss),(.11*ss,.035,.07*ss),'6b3b20',r=.03)
    d.torus((sx,sy-.42*ss,sh+.36*ss),.155*ss,.017,'111111',rot=(68,0,0)); d.cone((sx,sy-.42*ss,sh+.36*ss),(sx,sy-.62*ss,sh+.26*ss),.03,.03,'111111')
    # front & rear furniture
    zf=prof[0][1]; fy=-L/2; gm,gw,gh,gz=grille
    front=lambda x,z:brent(b,x,z,-1,L); rear=lambda x,z:brent(b,x,z,1,L)
    d.box((0,front(0,gz)+.03,gz),(gw+.03,.06,gh+.03),'111111',r=.03)
    gg=r[gm]
    n=int(gw/.035)
    if gm=='gold' or gm=='chrome':
        for i in range(-n,n+1): x=i*.035*1.0; gg.box((x,front(x,gz)-.01,gz),(.009,.03,gh),GOLD,r=.004)
        gg.box((0,front(0,gz)+.0,gz+gh+.02),(gw+.05,.06,.028),GOLD,r=.02); [gg.box((m*(gw+.03),front(gw,gz)+.01,gz),(.024,.05,gh+.03),GOLD,r=.02) for m in(1,-1)]
    li=r['light']; lz=gz+gh*.45 if lights!='low' else gz+.18; lx=min(W/2-.3,W/2*wid[0][1]-.12)
    for m in(1,-1):
        if lights=='round': y=front(lx,lz); li.ell((m*lx,y-.005,lz),(.115,.05,.115),'ffffff'); r['gold'].torus((m*lx,y-.02,lz),.13,.018,GOLD,rot=(90,0,0))
        elif lights=='slim': li.box((m*(lx-.02),front(lx,lz)+.005,lz),(.2,.05,.028),'ffffff',r=.02,rot=(0,m*8,m*22)); li.box((m*(lx+.05),front(lx+.05,lz-.07)+.0,lz-.07),(.05,.05,.03),'ffffff',r=.02)
        else: li.box((m*(lx-.02),front(lx,lz)+.01,lz),(.17,.05,.055),'ffffff',r=.03,rot=(0,0,m*14))
        rz=prof[-1][1]-.17; r['tail'].box((m*(W/2-.3),rear(W/2-.3,rz)-.01,rz),(.2 if lights!='box' else .06,.04,.03 if lights=='slim' else .055),'ff0000',r=.02,rot=(0,0,-m*12))
        r['gold'].box((m*(W/2-.02),(yf+yb)/2-.1,z0+.42),(.02,.09,.012),GOLD,r=.008); 
        pa.ell((m*(cw*W/2+.05),-L/2+(c0+.13)*L,zt+.05),(.15,.06,.07),'ffffff',k=.01); 
        for yy in(rear(.4,z0+.14),): r['chrome'].cone((m*(W/2-.45),yy-.05,z0+.12),(m*(W/2-.45),yy+.03,z0+.12),.05,.05,'cccccc')
    d.box((0,rear(0,z0+.2)-.03,z0+.17),(W/2-.28,.05,.08),'111111',r=.03); r['white'].box((0,rear(0,z0+.42)+.005,z0+.42),(.24,.012,.06),'ffffff',r=.005)
    r['gold'].box((0,front(0,z0+.1)-.005,z0+.1),(W/2-.35,.03,.018),GOLD,r=.01)
    # golden lion on nose, doors
    hb=hood_badge or gz+gh+.09
    s=r['gold']; lion_badge(s,(0,front(0,hb)-.0,hb),.085)
    for m in(1,-1):
        dz=z0+.62*(zt-z0); lion_badge(s,(m*(brentx(b,(yf+yb)/2,dz,W)+.0),(yf+yb)/2+.25,dz),.12,'x' if m>0 else '-x')
    if 'spoiler' in feat:
        for m in(1,-1): d.box((m*.55,L/2-.3,zt+.07),(.03,.08,.12),'111111',r=.02)
        pa.box((0,L/2-.27,zt+.2),(W/2-.12,.15,.022),'ffffff',r=.02,rot=(8,0,0))
    if 'vents' in feat:
        for m in(1,-1): d.box((m*(W/2-.06),yb-wr*1.75,z0+.42),(.05,.17,.1),'111111',r=.04,rot=(0,0,m*-10)); d.box((m*.5,front(.5,gz)+.03,gz),(.2,.06,gh),'111111',r=.03)
    if 'spare' in feat: d.cone((0,L/2+.02,1.05),(0,L/2+.14,1.05),.33,.33,'111111',k=.02); lion_badge(s,(0,L/2+.17,1.05),.01)
    if 'rack' in feat:
        for m in(1,-1): r['chrome'].cone((m*(cw*W/2-.16),-L/2+(c0+.16)*L,H+.05),(m*(cw*W/2-.16),-L/2+(c1-.1)*L,H+.05),.022,.022,'cccccc')
    if 'fender' in feat:
        for m in(1,-1):
            for y,q in((yf,1),(yb,1)): pa.custom(lambda P,y=y,m=m:np.maximum(np.maximum(np.hypot(P[:,1]-y,P[:,2]-wr)-wr*1.42,wr*1.14-np.hypot(P[:,1]-y,P[:,2]-wr)),np.maximum(np.abs(P[:,0]-m*(W/2-.1))-.17,wr*.75-P[:,2])),(m*(W/2-.1)-.2,y-1,.1),(m*(W/2-.1)+.2,y+1,1.2),'ffffff',k=.06)
            pa.box((m*(W/2-.08),(yf+yb)/2,z0+.05),(.13,(yb-yf)/2-.4,.03),'ffffff',k=.05,r=.03)
    if 'police' in feat:
        d.box((0,-.15,H+.04),(.55,.12,.03),'111111',r=.02); r['tail'].box((-.32,-.15,H+.1),(.2,.1,.05),'ff0000',r=.03); r['blue'].box((.32,-.15,H+.1),(.2,.1,.05),'0000ff',r=.03)
        for m in(1,-1): r['white'].custom(lambda P:np.maximum(b(P)-.012,np.maximum(np.abs(P[:,1]-(yf+yb)/2)-.75,np.abs(P[:,2]-z0-.42)-.13)),lo,hi,'ffffff')
    if 'orn' in feat: s.cone((0,-L/2+.16,zf+.02),(0,-L/2+.14,zf+.13),.02,.03,GOLD); 
    r.vox.update(paint=.032,glass=.045,gold=.0135,light=.018,tail=.018,chrome=.02,dark=.022,seat=.025,white=.02,blue=.02)
    r.make('body',tris=dict(paint=5200,glass=900,gold=3000,dark=1900,seat=400),dflt=500)
    wheels([(m*(W/2-.16),y,wr) for y in(yf,yb) for m in(1,-1)],wr,wheel); export(os.path.join(OUT,'v_'+name+'.glb')); info(name)
def brent(b,x,z,sg,L):
    ys=np.linspace(0,sg*(L/2+.1),260); d=b(np.c_[np.full(260,x),ys,np.full(260,z)]); i=np.nonzero(d<0)[0]; return ys[i[-1]] if len(i) else sg*L/2
def brentx(b,y,z,W):
    xs=np.linspace(0,W/2+.1,200); d=b(np.c_[xs,np.full(200,y),np.full(200,z)]); i=np.nonzero(d<0)[0]; return xs[i[-1]] if len(i) else W/2
def wheels(pos,wr,kind,w=.12,names=None):
    r=Rig(); X=(0,90,0); d=r['dark']; t=.33 if kind!='off' else .4
    if kind=='bike': t=.2; w=.06
    if kind=='slim': t=.22; w=.09
    ri=wr*(1-t)
    d.custom(lambda P:np.maximum(np.maximum(np.hypot(P[:,1],P[:,2])-wr,ri-np.hypot(P[:,1],P[:,2])),np.abs(P[:,0])-w)-0.0,(-w,-wr,-wr),(w,wr,wr),'111111')
    g=r['gold']; g.custom(lambda P:np.maximum(np.maximum(np.hypot(P[:,1],P[:,2])-ri-.012,ri*.86-np.hypot(P[:,1],P[:,2])),np.abs(P[:,0])-w*1.02),(-w-.02,-wr,-wr),(w+.02,wr,wr),GOLD)
    n=dict(alloy=10,off=6,slim=18,bike=12)[kind]
    for i in range(n):
        a=2*math.pi*i/n
        for m in((1,-1) if kind!='bike' else (0,)): g.cone((m*w*.8,math.cos(a)*.04,math.sin(a)*.04),(m*w*.7,math.cos(a)*ri*.92,math.sin(a)*ri*.92),.02 if kind in('alloy','off') else .008,.016 if kind in('alloy','off') else .007,GOLD,k=.008)
    g.cone((-w*.95,0,0),(w*.95,0,0),.06,.06,GOLD,k=.01)
    r.vox.update(dark=.03,gold=.012 if kind in('bike','slim') else .016); o=r.make('wheel',tris=dict(dark=260,gold=900))
    for i,p in enumerate(pos):
        q=o if i==0 else o.copy()
        if i: bpy.context.collection.objects.link(q)
        q.name='wheel%d'%i; q.location=p
def info(n): print(n,os.path.getsize(os.path.join(OUT,'v_'+n+'.glb'))//1024,'KB',flush=True)
def wing(s,x0,x1,le0,te0,le1,te1,z0,z1,t0,t1,col='ffffff',k=.02,vert=False):
    def f(P):
        x,z=(P[:,2],P[:,0]) if vert else (np.abs(P[:,0]),P[:,2])
        u=np.clip((x-x0)/(x1-x0),0,1); le=le0+(le1-le0)*u; te=te0+(te1-te0)*u; c=(P[:,1]-le)/np.maximum(te-le,.01); th=(t0+(t1-t0)*u)*np.sqrt(np.clip(4*c*(1-c),0.02,1))
        return np.maximum(np.maximum(np.abs(z-(z0+(z1-z0)*u))-th,np.maximum(le-P[:,1],P[:,1]-te)),np.maximum(x0-x,x-x1))
    y0,y1=min(le0,le1),max(te0,te1)
    if vert: s.custom(f,(-.3,y0,x0),(.3,y1,x1),col,k=k)
    else: s.custom(f,(-x1,y0,min(z0,z1)-.3),(x1,y1,max(z0,z1)+.3),col,k=k)
def fus(s,pts,col='ffffff',sx=1.,k=.02,lo=None,hi=None):
    ys=np.array([p[0] for p in pts]);zs=np.array([p[1] for p in pts]);rs=np.array([p[2] for p in pts]); m=rs.max()*max(1,sx)+.1
    yy=np.linspace(ys[0],ys[-1],80)
    def f(P):
        y=np.clip(P[:,1],ys[0],ys[-1]); r=np.interp(y,ys,rs); z=np.interp(y,ys,zs); d=np.hypot(P[:,0]/sx,P[:,2]-z)-r
        return np.maximum(d*.85,np.maximum(ys[0]-P[:,1],P[:,1]-ys[-1]))
    s.custom(f,(-m,ys[0],zs.min()-m),(m,ys[-1],zs.max()+m),col,k=k)
def smooth(p,n=40):
    from scipy.interpolate import PchipInterpolator as I
    p=np.array(p); y=np.linspace(p[0,0],p[-1,0],n); return [(a,float(I(p[:,0],p[:,1])(a)),max(.01,float(I(p[:,0],p[:,2])(a)))) for a in y]
def cockpit(r,c,h,seat,z):
    """cuts the hull open under the glass and puts in a floor, a seat and a control wheel"""
    c=V(*c); h=V(*h); r['paint'].custom(lambda P:np.max(np.abs(P-c)-h,axis=1),tuple(c-h-.1),tuple(c+h+.1),'ffffff',k=.01,op='s'); x,sh,y=seat
    r['seat'].box((x,y+.3,sh+.42),(.19,.05,.4),'6b3b20',r=.05,rot=(-6,0,0)); r['dark'].torus((x,y-.42,sh+.36),.14,.018,'111111',rot=(68,0,0)); r['dark'].cone((x,y-.42,sh+.36),(x,y-.6,sh+.2),.03,.03,'111111')
def heli(name='heli'):
    reset(); r=Rig(); p=r['paint']; f=smooth([(-2.3,1.35,.05),(-2.1,1.38,.42),(-1.2,1.55,.85),(0,1.62,.95),(1.2,1.75,.8),(2.2,2.0,.35),(5.4,2.3,.14)]); fus(p,f,sx=1.02); cockpit(r,(0,-1.5,1.95),(1.2,.84,.62),(0,1.38,-1.0),1.3)
    fus(r['glass'],[(y,z+.03,q*1.012) for y,z,q in f if y<-.62],sx=1.02); [r['dark'].box((m*.9,.35,1.95),(.12,.55,.25),'111111',r=.1,rot=(0,m*22,0)) for m in(1,-1)]
    p.ell((0,.4,2.62),(.42,1.0,.3),'ffffff',k=.15); wing(p,2.2,3.5,4.9,5.6,5.4,6.0,0,0,.06,.03,vert=True); wing(p,0,1.1,4.3,4.8,4.5,4.8,2.2,2.2,.05,.03)
    g=r['gold']; g.cone((0,.4,2.7),(0,.4,3.2),.07,.07,GOLD)
    for m in(1,-1):
        g.path([(m*.95,-1.9,.32),(m*.95,-1.6,.1),(m*.95,1.6,.1)],.05,.05,GOLD)
        for y in(-.8,.8): g.path([(m*.6,y,.95),(m*.95,y,.1)],.04,.04,GOLD)
        lion_badge(g,(m*.93,1.0,1.55),.3,'x' if m>0 else '-x')
    r['light'].ell((0,-1.95,1.0),(.12,.12,.1),'ffffff'); r['tail'].ell((0,5.95,3.45),(.05,.05,.05),'ff0000')
    r.vox.update(paint=.06,glass=.05,gold=.028,light=.02,tail=.02); r.make('body',tris=dict(paint=3500,glass=1200,gold=2600))
    q=Rig(); d=q['dark']; [d.box((math.cos(a)*2.4,math.sin(a)*2.4,0),(2.3,.13,.02),'111111',r=.01,rot=(0,0,math.degrees(a))) for a in(0,math.pi/2,math.pi,3*math.pi/2)]; q['gold'].cone((0,0,-.08),(0,0,.1),.18,.1,GOLD); q.vox.update(dark=.04,gold=.03); o=q.make('rotor',dflt=300); o.location=(0,.4,3.22)
    q=Rig(); [q['dark'].box((0,math.cos(a)*.4,math.sin(a)*.4),(.012,.38,.06),'111111',r=.01,rot=(math.degrees(a),0,0)) for a in(0,math.pi/2)]; o=q.make('tailrotor',.025,dflt=200); o.location=(.13,5.45,2.75)
    export(os.path.join(OUT,'v_'+name+'.glb')); info(name)
def jet(name='jet'):
    reset(); r=Rig(); p=r['paint']; f=smooth([(-8,1.75,.05),(-7.6,1.78,.35),(-6.3,1.95,.8),(-4.5,2.1,1.0),(3,2.1,1.0),(6,2.4,.55),(8.2,2.7,.12)]); fus(p,f); cockpit(r,(0,-6.62,2.6),(1.2,.48,.62),(0,1.6,-6.35),1.98)
    fus(r['glass'],[(y,z+.05,q*1.01) for y,z,q in f if -7.0<y<-6.1]); 
    wing(p,.3,8,-1.6,2.2,2.6,3.6,1.45,1.95,.2,.05,k=.1); wing(p,2.6,5.2,4.8,7.6,7.4,8.8,0,0,.13,.06,vert=True,k=.05); wing(p,0,3,7.2,8.4,8.2,8.9,5.1,5.15,.08,.04)
    for m in(1,-1):
        wing(p,1.9,2.9,3.0,3.4,3.3,3.6,0,0,.01,.01,vert=True); p.cone((m*1.5,2.9,2.75),(m*1.5,5.2,2.75),.52,.36,'ffffff',k=.05); p.box((m*1.1,4.0,2.6),(.3,.6,.08),'ffffff',k=.1,r=.05); r['gold'].torus((m*1.5,2.45,2.75),.48,.07,GOLD,rot=(90,0,0)); r['dark'].cone((m*1.5,2.6,2.75),(m*1.5,2.7,2.75),.4,.4,'111111')
        for i in range(8): r['dark'].ell((m*.95,-4.2+i*.85,2.4),(.1,.17,.22),'111111')
        lion_badge(r['gold'],(m*.13,6.5,4.0),.6,'x' if m>0 else '-x')
    fus(r['gold'],[(y,z-.22,q*1.005) for y,z,q in f if -5<y<5]) if 0 else None
    for y,x in((-5.6,0),(1.6,1.2),(1.6,-1.2)): r['chrome'].cone((x,y,1.3),(x,y,.3),.07,.07,'cccccc'); r['dark'].cone((x-.12,y,.32),(x+.12,y,.32),.32,.32,'111111')
    r['light'].ell((0,-7.2,1.5),(.15,.12,.1),'ffffff'); r['tail'].ell((0,8.6,5.2),(.08,.08,.08),'ff0000')
    r.vox.update(paint=.09,glass=.06,gold=.045,dark=.05,chrome=.05,light=.04,tail=.03); r.make('body',tris=dict(paint=5000,glass=1500,gold=3500)); export(os.path.join(OUT,'v_'+name+'.glb')); info(name)
def fighter(name='fighter'):
    reset(); r=Rig(); p=r['paint']; f=smooth([(-7,1.7,.03),(-6,1.75,.25),(-4,1.9,.55),(-1,2.0,.8),(4,2.0,.8),(6.2,2.0,.62)]); fus(p,f,sx=1.25)
    cockpit(r,(0,-3.3,2.62),(.34,1.1,.32),(0,1.88,-3.2),2.3); r['glass'].ell((0,-3.3,2.42),(.42,1.3,.5),'111111'); wing(p,.5,5,-1.8,4.2,3.0,4.6,1.9,1.9,.14,.04,k=.1); wing(p,.4,2.8,4.6,6.4,6.2,7.2,1.95,1.95,.09,.04)
    for m in(1,-1):
        def g(P,m=m): Q=P.copy(); Q[:,0]=P[:,0]-m*(.75+.25*(P[:,2]-2.2)); return _v(Q)
        _s=Sculpt(); wing(_s,2.2,4.3,3.6,6.2,5.6,6.8,0,0,.17,.12,vert=True); _v=_s.p[0][0]; p.custom(g,(m*.75-.6,3.5,2.2),(m*.75+.9,6.9,4.3) if m>0 else (m*.75+.6,6.9,4.3),'ffffff',k=.05) if m>0 else p.custom(g,(m*.75-.9,3.5,2.2),(m*.75+.6,6.9,4.3),'ffffff',k=.05)
        p.box((m*1.0,-.6,1.75),(.35,1.1,.42),'ffffff',k=.15,r=.1); r['dark'].box((m*1.0,-1.66,1.75),(.28,.08,.33),'111111',r=.05); r['gold'].torus((m*.45,6.25,2.0),.38,.08,GOLD,rot=(90,0,0)); r['light'].cone((m*.45,6.2,2),(m*.45,6.28,2),.3,.3,'ffffff'); r['chrome'].cone((m*4.9,1.6,1.9),(m*4.9,4.4,1.9),.08,.06,'cccccc')
    lion_badge(r['gold'],(0,1.4,2.78),.6,'z')
    for y,x in((-3.6,0),(2,1.1),(2,-1.1)): r['chrome'].cone((x,y,1.4),(x,y,.3),.06,.06,'cccccc'); r['dark'].cone((x-.1,y,.3),(x+.1,y,.3),.3,.3,'111111')
    r['tail'].ell((0,6.6,2.4),(.05,.05,.05),'ff0000'); r.vox.update(paint=.075,glass=.05,gold=.04,dark=.045,chrome=.045,light=.035,tail=.02); r.make('body',tris=dict(paint=5000,gold=2500)); export(os.path.join(OUT,'v_'+name+'.glb')); info(name)
def prop(name='plane'):
    reset(); r=Rig(); p=r['paint']; f=smooth([(-3.2,1.35,.3),(-2.8,1.38,.55),(-1,1.5,.68),(.8,1.5,.62),(4.2,1.65,.16)]); fus(p,f)
    cockpit(r,(0,-.75,2.2),(.46,.65,.35),(0,1.38,-.75),1.85); r['glass'].ell((0,-.4,2.0),(.55,1.1,.5),'111111'); wing(p,0,5.4,-1.4,.3,-1.2,.1,2.45,2.6,.13,.08,k=.03); wing(p,1.7,3.0,3.4,4.4,4.0,4.6,0,0,.07,.04,vert=True); wing(p,0,1.7,3.5,4.4,3.8,4.5,1.75,1.75,.06,.03)
    for m in(1,-1): r['gold'].cone((m*.55,-.6,1.2),(m*2.6,-.6,2.45),.04,.04,GOLD); r['chrome'].cone((m*.4,-.9,1.1),(m*1.05,-.9,.35),.06,.06,'cccccc'); r['dark'].cone((m*1.0,-.9,.3),(m*1.2,-.9,.3),.3,.3,'111111'); lion_badge(r['gold'],(m*.55,1.2,1.5),.28,'x' if m>0 else '-x')
    r['dark'].cone((-.06,4.1,.9),(.06,4.1,.9),.14,.14,'111111'); r['chrome'].cone((0,4.1,1.5),(0,4.1,.9),.03,.03,'cccccc'); r['light'].ell((0,-3.1,1.0),(.09,.09,.09),'ffffff'); r['tail'].ell((0,4.6,2.95),(.05,.05,.05),'ff0000')
    r.vox.update(paint=.055,glass=.045,gold=.028,dark=.035,chrome=.03,light=.02,tail=.02); r.make('body',tris=dict(paint=3800,gold=2200))
    q=Rig(); q['dark'].box((0,0,0),(1.05,.025,.09),'111111',r=.02); q['gold'].ell((0,-.05,0),(.16,.25,.16),GOLD); o=q.make('prop',.03,dflt=300); o.location=(0,-3.32,1.36); export(os.path.join(OUT,'v_'+name+'.glb')); info(name)
def bike(name,sport):
    reset(); r=Rig(); p,g,d,c=r['paint'],r['gold'],r['dark'],r['chrome']; wr=.34; wb=.74
    if sport:
        p.ell((0,-.22,.86),(.19,.34,.17),'ffffff',k=.06); p.ell((0,-.62,.92),(.17,.28,.2),'ffffff',k=.1); p.box((0,-.42,.6),(.17,.3,.16),'ffffff',k=.08,r=.08); p.path([(0,.25,.84),(0,.75,1.0)],.12,.05,'ffffff',k=.06); r['seat'].ell((0,.22,.88),(.13,.27,.07),'111111')
        r['glass'].ell((0,-.68,1.08),(.13,.17,.15),'111111'); [r['light'].ell((m*.08,-.87,.93),(.05,.05,.028),'ffffff') for m in(1,-1)]; h=.98
        c.path([(.17,.1,.42),(.19,.5,.5),(.19,.78,.66)],.055,.06,'cccccc')
    else:
        p.ell((0,-.2,.88),(.17,.31,.15),'ffffff',k=.05); r['seat'].ell((0,.18,.86),(.16,.24,.07),'111111'); r['seat'].ell((0,.55,.92),(.14,.2,.07),'111111',k=.05); g.torus((0,-.72,.96),.105,.018,GOLD,rot=(90,0,0)); r['light'].ell((0,-.7,.96),(.1,.05,.1),'ffffff'); d.ell((0,-.64,.96),(.11,.1,.11),'111111'); h=1.06
        c.path([(.17,.0,.36),(.19,.4,.34),(.19,1.05,.36)],.045,.055,'cccccc')
        for y in(-wb,wb): p.custom(lambda P,y=y:np.maximum(np.maximum(np.abs(np.hypot(P[:,1]-y,P[:,2]-wr)-wr*1.15)-.014,np.abs(P[:,0])-.075),wr+.02-P[:,2]),(-.1,y-.5,.3),(.1,y+.5,.85),'ffffff')
        p.box((.13,.32,.62),(.035,.14,.11),'ffffff',r=.03); p.box((-.13,.32,.62),(.035,.14,.11),'ffffff',r=.03)
    d.box((0,-.02,.5),(.13,.2,.15),'111111',r=.05); [c.box((0,-.05,.55+i*.04),(.15,.13,.008),'cccccc',r=.004) for i in range(5)]; g.ell((.14,.05,.42),(.04,.11,.1),GOLD); g.ell((-.14,.05,.42),(.04,.11,.1),GOLD)
    d.path([(0,-.45,.85),(0,-.1,.35),(0,.25,.36),(0,.35,.75),(0,-.4,.82)],.03,.03,'111111'); d.path([(.08,.2,.42),(.08,wb,wr)],.025,.025,'111111',mir=True)
    for m in(1,-1): g.path([(m*.09,-wb,wr),(m*.09,-.5,h)],.026,.026,GOLD); c.path([(m*.05,-.5,h),(m*.3,-.45,h+.07),(m*.4,-.36,h+.05)],.016,.016,'cccccc'); d.cone((m*.3,-.44,h+.07),(m*.41,-.35,h+.05),.024,.024,'111111'); c.cone((m*.28,-.46,h+.07),(m*.33,-.52,h+.17),.008,.008,'cccccc'); c.ell((m*.33,-.52,h+.18),(.05,.015,.035),'cccccc'); lion_badge(g,(m*(.18 if sport else .165),-.2,.88),.075,'x' if m>0 else '-x')
    py,pz=(-.2,.285) if not sport else (.25,.37)
    for m in(1,-1): d.cone((m*.08,py,pz),(m*.29,py,pz),.02,.02,'111111')
    r['tail'].ell((0,.98 if not sport else .78,.8 if not sport else 1.0),(.05,.03,.03),'ff0000')
    r.vox.update(paint=.018,gold=.011,dark=.016,chrome=.011,glass=.018,light=.012,tail=.01,seat=.018); r.make('body',tris=dict(paint=2600,gold=2600,chrome=1500,dark=900)); wheels([(0,-wb,wr),(0,wb,wr)],wr,'bike'); export(os.path.join(OUT,'v_'+name+'.glb')); info(name)
def guns():
    def gun(name,parts,vox=.006):
        reset(); r=Rig()
        for p in parts: getattr(r[p[0]],p[1])(*p[2:-1],GOLD,**p[-1])
        r.make(name,vox,dflt=1100); export(os.path.join(OUT,'g_'+name+'.glb')); print(name)
    b,c='box','cone'
    gun('pistol',[('gold',b,(0,-.08,.03),(.016,.12,.022),dict(r=.006)),('dark',b,(0,.02,-.04),(.014,.026,.055),dict(r=.008,rot=(-12,0,0))),('dark',c,(0,-.2,.032),(0,-.23,.032),.009,.009,{})])
    gun('rifle',[('gold',b,(0,-.12,.03),(.02,.2,.032),dict(r=.008)),('wood',b,(0,-.38,.03),(.022,.1,.026),dict(r=.01)),('dark',c,(0,-.4,.04),(0,-.68,.04),.011,.011,{}),('gold',c,(0,-.66,.04),(0,-.7,.04),.018,.018,{}),('wood',b,(0,.2,.0),(.018,.14,.036),dict(r=.012,rot=(8,0,0))),('wood',b,(0,.05,-.05),(.015,.022,.05),dict(r=.008,rot=(-14,0,0))),('dark',b,(0,-.12,-.05),(.013,.032,.05),dict(r=.006)),('dark',b,(0,-.155,-.13),(.013,.03,.05),dict(r=.006,rot=(24,0,0))),('gold',c,(0,-.6,.05),(0,-.6,.09),.006,.006,{})])
    gun('shotgun',[('gold',b,(0,-.05,.03),(.02,.13,.03),dict(r=.008)),('dark',c,(0,-.1,.045),(0,-.66,.045),.016,.016,{}),('gold',c,(0,-.1,.012),(0,-.56,.012),.013,.013,{}),('wood',b,(0,-.36,.012),(.024,.09,.024),dict(r=.012)),('wood',b,(0,.2,-.02),(.018,.15,.034),dict(r=.014,rot=(12,0,0)))])
    gun('sniper',[('gold',b,(0,-.1,.02),(.02,.22,.03),dict(r=.008)),('dark',c,(0,-.3,.03),(0,-.95,.03),.012,.011,{}),('gold',b,(0,-.95,.03),(.018,.04,.016),dict(r=.005)),('dark',c,(0,-.2,.09),(0,.04,.09),.022,.022,{}),('gold',c,(0,-.24,.09),(0,-.2,.09),.03,.03,{}),('wood',b,(0,.24,-.01),(.018,.16,.045),dict(r=.014)),('dark',b,(0,.05,-.05),(.014,.022,.05),dict(r=.008,rot=(-14,0,0))),('dark',b,(0,-.12,-.04),(.012,.035,.03),dict(r=.006))])
    gun('rocket',[('gold',c,(0,.35,.06),(0,-.5,.06),.05,.05,{}),('dark',c,(0,-.5,.06),(0,-.56,.06),.066,.07,{}),('dark',c,(0,.35,.06),(0,.44,.06),.055,.075,{}),('tail',c,(0,-.54,.06),(0,-.72,.06),.05,.006,{}),('dark',b,(0,.0,-.04),(.014,.022,.06),dict(r=.008)),('dark',b,(0,-.2,-.04),(.014,.022,.06),dict(r=.008)),('gold',b,(.06,-.05,.1),(.012,.05,.03),dict(r=.006))],.01)
    gun('minigun',[('dark',b,(0,.0,.02),(.05,.16,.06),dict(r=.02)),('gold',c,(0,-.16,.02),(0,-.22,.02),.075,.075,{}),('gold',c,(0,-.6,.02),(0,-.63,.02),.07,.07,{})]+[('chrome',c,(math.cos(a)*.045,-.2,.02+math.sin(a)*.045),(math.cos(a)*.045,-.72,.02+math.sin(a)*.045),.013,.013,{}) for a in [i*math.pi/3 for i in range(6)]]+[('dark',b,(0,.1,-.08),(.016,.022,.06),dict(r=.008)),('gold',b,(.09,.0,-.02),(.04,.08,.07),dict(r=.02))],.009)
W1=[(0,.8),(.12,.96),(.3,1),(.7,1),(.9,.97),(1,.86)]; WB=[(0,.95),(.1,1),(.9,1),(1,.97)]
def r_royal(): car('royal',5.6,2.04,.39,.17,.8,.2,[(0,1.02),(.06,1.06),(.32,1.12),(.8,1.12),(.96,1.06),(1,.98)],[(0,.9),(.1,1),(.9,1),(1,.88)],[(.3,1.0),(.42,1.62),(.55,1.7),(.72,1.66),(.9,1.05)],.84,('gold',.33,.23,.72),('orn',),lights='bar',taper=.1,hood_badge=1.01)
def r_super(): car('super',4.6,2.08,.36,.17,.8,.13,[(0,.5),(.09,.78),(.17,.85),(.3,.86),(.6,.92),(.85,.98),(1,.9)],W1,[(.2,.62),(.4,1.1),(.52,1.17),(.68,1.12),(.9,.9)],.74,('dark',.25,.07,.33),('vents','spoiler'),lights='slim',taper=.5,k=.06,hood_badge=.5)
def r_hyper(): car('hyper',4.6,2.1,.37,.18,.79,.13,[(0,.62),(.09,.82),(.18,.88),(.3,.89),(.6,.95),(.85,1.0),(1,.86)],W1,[(.24,.7),(.42,1.17),(.55,1.24),(.72,1.16),(.95,.85)],.74,('gold',.17,.17,.45),('vents',),lights='slim',taper=.6,k=.16,hood_badge=.72)
def r_coupe(): car('coupe',4.5,1.92,.35,.18,.78,.14,[(0,.62),(.1,.78),(.27,.88),(.6,.95),(.85,.92),(1,.72)],W1,[(.24,.75),(.41,1.24),(.52,1.33),(.68,1.25),(.95,.82)],.78,('dark',.35,.06,.32),('spoiler',),lights='round',taper=.7,k=.18,hood_badge=.62)
def r_boxy(): car('boxy',4.7,1.98,.42,.17,.8,.34,[(0,1.16),(.05,1.2),(.3,1.24),(1,1.24)],WB,[(.29,1.2),(.33,1.98),(.6,2.02),(.96,2.02),(.985,1.95)],.92,('gold',.42,.12,.88),('box','spare','rack'),tum=.05,lights='round',wheel='off',taper=.02,k=.05,hood_badge=1.08)
def r_police(): car('police',4.7,1.98,.42,.17,.8,.34,[(0,1.16),(.05,1.2),(.3,1.24),(1,1.24)],WB,[(.29,1.2),(.33,1.98),(.6,2.02),(.96,2.02),(.985,1.95)],.92,('chrome',.42,.12,.88),('box','police'),tum=.05,lights='bar',wheel='off',taper=.02,k=.05,hood_badge=1.08)
def r_legend(): car('legend',4.85,1.95,.42,.17,.78,.32,[(0,1.05),(.08,1.15),(.3,1.24),(.95,1.24),(1,1.15)],[(0,.88),(.12,1),(.9,1),(1,.92)],[(.24,1.15),(.37,1.8),(.5,1.9),(.85,1.86),(.97,1.2)],.86,('chrome',.42,.13,.82),('rack',),lights='slim',wheel='off',taper=.15,k=.08,tum=.12,hood_badge=1.04)
def r_sedan(): car('sedan',4.85,1.92,.36,.17,.79,.17,[(0,.72),(.1,.84),(.3,.97),(.8,1.02),(1,.94)],W1,[(.26,.9),(.41,1.38),(.53,1.45),(.68,1.4),(.9,.98)],.8,('chrome',.3,.1,.58),(),lights='slim',taper=.4,k=.12,hood_badge=.75)
def r_classic(): car('classic',5.1,1.9,.4,.16,.8,.28,[(0,1.12),(.1,1.16),(.45,1.2),(.8,1.15),(1,.8)],[(0,.5),(.4,.66),(.6,.8),(.85,.78),(1,.6)],[(.44,1.1),(.5,1.66),(.62,1.72),(.78,1.66),(.92,1.05)],.72,('gold',.2,.27,.78),('fender','orn'),tum=.05,lights='round',wheel='slim',taper=.05,k=.09,hood_badge=1.02)
ALL=dict(royal=r_royal,super=r_super,hyper=r_hyper,coupe=r_coupe,boxy=r_boxy,police=r_police,legend=r_legend,sedan=r_sedan,classic=r_classic,heli=heli,jet=jet,fighter=fighter,plane=prop,sportbike=lambda:bike('sportbike',True),cruiser=lambda:bike('cruiser',False),guns=guns)
if __name__=='__main__':
    for n in sys.argv[1:] or ALL: ALL[n]()
