"""Hollow buildings and furnished rooms. Shells (b0-b4, t0-t5, house...) are always in the city;
in_* are the furnished insides, which the game places in the buildings nearest to Sheru."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import world as X
from world import *
PAL.update(sofa=((.8,.74,.64),.8),linen=((.9,.89,.86),.9),teal=((.08,.3,.3),.8),navy=((.08,.12,.26),.8),plant=((.12,.32,.1),.9),screen=((.3,.6,.95),.4),parquet=((.5,.3,.16),.4),tile=((.8,.78,.74),.2),plaster=((.88,.84,.77),.9),sage=((.55,.62,.5),.9),brick=((.5,.24,.16),.9),clear=((.6,.7,.8),.1),carpet=((.45,.08,.1),1),steel=((.6,.62,.65),.3))
HB=4.6
class R(W):
    def __init__(w): super().__init__(); w.seats=[]; w.lifts=[]
    def grid(w,m,o,u,v,nu,nv,du,dv,skip=None):
        """flat sheet from o along u and v with extra corners, so soft corner shadows can be stored in it"""
        b=w.bm(m); o,u,v=V(*o),V(*u),V(*v); us=np.linspace(0,du,nu+1) if np.isscalar(nu) else np.array(nu); vs=np.linspace(0,dv,nv+1) if np.isscalar(nv) else np.array(nv); g={}
        def p(i,j):
            if (i,j) not in g: g[i,j]=b.verts.new(tuple(o+u*us[i]+v*vs[j]))
            return g[i,j]
        for i in range(len(us)-1):
            for j in range(len(vs)-1):
                a,c=(us[i]+us[i+1])/2,(vs[j]+vs[j+1])/2
                if skip and any(q[0]<a<q[1] and q[2]<c<q[3] for q in skip): continue
                b.faces.new((p(i,j),p(i+1,j),p(i+1,j+1),p(i,j+1)))
    def ticks(w,a,b,st,cuts):
        s=set(np.round(np.linspace(a,b,max(2,int((b-a)/st)+1)),3)); c=[x for x in cuts if a<x<b]; s={x for x in s if all(abs(x-q)>.18 for q in c) or x in(a,b)}|{round(q,3) for q in c}; return np.array(sorted(s))
    def floor(w,x0,x1,y0,y1,z,m,skip=(),st=.8):
        w.grid(m,(0,0,z),(1,0,0),(0,1,0),w.ticks(x0,x1,st,[q for s in skip for q in s[:2]]),w.ticks(y0,y1,st,[q for s in skip for q in s[2:]]),0,0,skip)
    def ceil(w,x0,x1,y0,y1,z,m,skip=(),st=1.1):
        w.grid(m,(0,0,z),(0,1,0),(1,0,0),w.ticks(y0,y1,st,[q for s in skip for q in s[2:]]),w.ticks(x0,x1,st,[q for s in skip for q in s[:2]]),0,0,[(s[2],s[3],s[0],s[1]) for s in skip])
    def line(w,ax,at,a,b,z0,z1,face,m,holes=(),st=.8):
        """inner wall sheet. ax='x': runs along x at y=at. face=+1/-1: side it looks to"""
        hs=[(h[0]-h[1]/2,h[0]+h[1]/2,h[2],h[3]) for h in holes]; T=w.ticks(a,b,st,[q for h in hs for q in h[:2]]); Z=w.ticks(z0,z1,st,[q for h in hs for q in h[2:]])
        if ax=='x':
            if face<0: w.grid(m,(0,at,0),(1,0,0),(0,0,1),T,Z,0,0,hs)
            else: w.grid(m,(0,at,0),(0,0,1),(1,0,0),Z,T,0,0,[(h[2],h[3],h[0],h[1]) for h in hs])
        else:
            if face>0: w.grid(m,(at,0,0),(0,1,0),(0,0,1),T,Z,0,0,hs)
            else: w.grid(m,(at,0,0),(0,0,1),(0,1,0),Z,T,0,0,[(h[2],h[3],h[0],h[1]) for h in hs])
    def wall(w,ax,at,a,b,z0,z1,t,m,holes=(),frame='gold',glass=True,col=True):
        """real wall with real holes: (centre,width,bottom,top); a hole that starts at the floor is a doorway"""
        def bx(p,q,r,s,mt=m,th=t,c=False):
            if q-p<.01 or s-r<.01: return
            ce=((p+q)/2,at,(r+s)/2) if ax=='x' else (at,(p+q)/2,(r+s)/2); sz=(q-p,th,s-r) if ax=='x' else (th,q-p,s-r); w.box(ce,sz,mt,c)
        def cb(p,q,r,s): 
            if q-p>.01: w.col.append([(p+q)/2 if ax=='x' else at,(r+s)/2,-(at if ax=='x' else (p+q)/2),q-p if ax=='x' else t,s-r,t if ax=='x' else q-p,0])
        hs=sorted(holes); e=a
        for h in hs:
            l,r=h[0]-h[1]/2,h[0]+h[1]/2; bx(e,l,z0,z1); bx(l,r,z0,h[2]); bx(l,r,h[3],z1); e=r
            if frame:
                for q in(l,r): bx(q-.06,q+.06,h[2],h[3],frame,t+.12)
                bx(l-.06,r+.06,h[3]-.06,h[3]+.06,frame,t+.12)
                if h[2]>z0+.05: bx(l-.12,r+.12,h[2]-.08,h[2]+.02,'marble',t+.3)
            if h[2]>z0+.05 and glass:
                bx(l,r,h[2],h[3],'clear',.03)
                if h[1]>1.5: bx(h[0]-.03,h[0]+.03,h[2],h[3],frame or 'dark',.07)
        bx(e,b,z0,z1)
        if col:
            e=a
            for h in [h for h in hs if h[2]<=z0+.05]: cb(e,h[0]-h[1]/2,z0,z1); cb(h[0]-h[1]/2,h[0]+h[1]/2,h[3],z1); e=h[0]+h[1]/2
            cb(e,b,z0,z1)
    def solid(w,c,s,rz=0,tilt=0): w.col.append([c[0],c[2],-c[1],s[0],s[2],s[1],rz]+([tilt] if tilt else []))
    def stairs(w,x,y0,y1,z0,z1,wd,m='wood',ax='y'):
        """steps from y0 (low) to y1 (high), with a smooth slope to walk on"""
        n=int(round((z1-z0)/.19)); d=(y1-y0)/n; s=1 if y1>y0 else -1
        for i in range(n):
            c=y0+d*(i+.5); z=z0+(z1-z0)*(i+1)/n; p=(x,c,z-.1) if ax=='y' else (c,x,z-.1); sz=(wd,abs(d)+.03,.2) if ax=='y' else (abs(d)+.03,wd,.2); w.box(p,sz,m)
            if i%2==0:
                for sd in(1,-1): q=(x+sd*(wd/2-.05),c,z+.45) if ax=='y' else (c,x+sd*(wd/2-.05),z+.45); w.cyl((q[0],q[1],z),(q[0],q[1],z+.9),.02,.02,'gold',5)
        for sd in(1,-1):
            o=sd*(wd/2-.05); A=(x+o,y0,z0+1) if ax=='y' else (y0,x+o,z0+1); B=(x+o,y1,z1+1) if ax=='y' else (y1,x+o,z1+1); w.cyl(A,B,.04,.04,'gold',6)
        L=math.hypot(y1-y0,z1-z0); a=math.degrees(math.atan2(z1-z0,abs(y1-y0))); mid=((y0+y1)/2,(z0+z1)/2-.12/math.cos(math.radians(a))); 
        # slope box: long side runs along the stairs
        if ax=='y': w.col.append([x,mid[1],-mid[0],wd,.24,L+.1,0,a*s])
        else: w.col.append([mid[0],mid[1],-x,wd,.24,L+.1,90,-a*s])
    # ---- furniture; f = turn in degrees, 0 looks to -y (the street)
    def at(w,x,y,f):
        a=math.radians(f); return lambda p,q,z:(x+p*math.cos(a)-q*math.sin(a),y+p*math.sin(a)+q*math.cos(a),z)
    def sofa(w,x,y,f=0,n=3,m='sofa',z=0,seat=True):
        P=w.at(x,y,f); L=.8*n+.5; w.box(P(0,0,z+.21),(L,.95,.30),m,False,.07,f); w.box(P(0,.4,z+.56),(L,.26,.76),m,False,.09,f)
        for s in(1,-1): w.box(P(s*(L/2-.12),0,z+.42),(.26,.98,.5),m,False,.08,f)
        for i in range(n): c=(i-(n-1)/2)*.8; w.box(P(c,-.08,z+.42),(.77,.74,.18),m,False,.06,f); w.box(P(c+.05,.2,z+.68),(.46,.16,.4),['gold','navy','red'][i%3] if m!='red' else 'gold',False,.06,f)
        w.solid(P(0,.05,z+.35),(L,.95,.7),f)
        if seat: q=P(0,-.05,z+.51); w.seats.append([q[0],q[2],-q[1],f])
    def table(w,x,y,sx,sy,h=.75,m='wood',z=0,f=0,leg='gold',col=True):
        P=w.at(x,y,f); w.box(P(0,0,z+h),(sx,sy,.07),m,False,.02,f); [w.cyl(P(a*(sx/2-.1),b*(sy/2-.1),z),P(a*(sx/2-.1),b*(sy/2-.1),z+h),.035,.035,leg,6) for a in(1,-1) for b in(1,-1)]
        if col: w.solid(P(0,0,z+h/2),(sx,sy,h),f)
    def chair(w,x,y,f=0,m='red',z=0):
        P=w.at(x,y,f); w.box(P(0,0,z+.46),(.48,.48,.1),m,False,.03,f); w.box(P(0,.22,z+.85),(.46,.07,.72),m,False,.03,f); [w.cyl(P(a*.19,b*.19,z),P(a*.19,b*.19,z+.44),.022,.022,'gold',5) for a in(1,-1) for b in(1,-1)]
    def plant(w,x,y,s=1.,z=0):
        w.cyl((x,y,z),(x,y,z+.45*s),.17*s,.24*s,'marble',12); r=np.random.RandomState(int(abs(x*7+y*13)*10)%999); b=w.bm('plant')
        for i in range(13):
            a=i*2.4; L=(.6+.5*r.rand())*s; e=.5+.9*r.rand(); c=V(x,y,z+.42*s); d=V(math.cos(a),math.sin(a),0); sd=V(-math.sin(a),math.cos(a),0)*.09*s; m1=c+d*L*.45+V(0,0,L*e*.8); t=c+d*L*.95+V(0,0,L*e*.75); q=[b.verts.new(tuple(k)) for k in(c,m1-sd,t,m1+sd)]; b.faces.new(q); b.faces.new([b.verts.new(tuple(k)) for k in(c,m1+sd,t,m1-sd)])
        w.solid((x,y,z+.4),(.4,.4,.8))
    def lamp(w,x,y,z=0,h=1.55): w.cyl((x,y,z),(x,y,z+.03),.16,.16,'gold',12); w.cyl((x,y,z),(x,y,z+h),.018,.018,'gold',6); w.cyl((x,y,z+h-.05),(x,y,z+h+.28),.23,.15,'glow',14)
    def pend(w,x,y,z,top,r=.2): w.cyl((x,y,z),(x,y,top),.012,.012,'gold',5); w.ball((x,y,z),r,'glow',10)
    def art(w,x,y,z,f,sx=1.4,sy=.95,i=0):
        P=w.at(x,y,f); w.box(P(0,0,z),(sx+.12,.05,sy+.12),'gold',False,.015,f); cs=[('navy','gold','red'),('teal','sofa','gold'),('red','gold','linen'),('sage','navy','gold')][i%4]; w.box(P(0,-.03,z),(sx,.03,sy),cs[0],False,0,f); w.box(P(-.2*sx,-.05,z-.12*sy),(sx*.42,.02,sy*.6),cs[1],False,0,f); w.box(P(.22*sx,-.05,z+.12*sy),(sx*.3,.02,sy*.45),cs[2],False,0,f)
    def tv(w,x,y,f=180,z=0,s=1.):
        P=w.at(x,y,f); w.box(P(0,0,z+.28),(2.2*s,.45,.45),'wood',False,.02,f); w.box(P(0,.02,z+1.25*s),(1.9*s,.07,1.1*s),'dark',False,.02,f); w.box(P(0,-.03,z+1.25*s),(1.8*s,.02,1.*s),'screen',False,0,f); w.solid(P(0,0,z+.5),(2.2*s,.5,1.),f)
    def shelf(w,x,y,f=0,L=2.,h=2.2,z=0,kind='book'):
        P=w.at(x,y,f); w.box(P(0,.17,z+h/2),(L,.04,h),'wood',False,0,f); [w.box(P(s*L/2,0,z+h/2),(.05,.38,h),'wood',False,0,f) for s in(1,-1)]; n=int(h/.42); r=np.random.RandomState(int(abs(x*31+y*17+L)*7)%997)
        for i in range(n+1):
            zz=z+i*(h/n); w.box(P(0,0,zz+.02),(L,.38,.04),'wood',False,0,f)
            if i==n: break
            p=-L/2+.08
            while p<L/2-.16:
                wd=.05+.05*r.rand() if kind=='book' else .14+.1*r.rand(); hh=.2+.12*r.rand(); m=['red','navy','teal','gold','cream','green','blue','linen'][r.randint(8)]
                if r.rand()<.88: w.box(P(p+wd/2,-.03,zz+.04+hh/2),(wd*.92,.24,hh),m,False,0,f)
                p+=wd+(.01 if kind=='book' else .04)
        w.solid(P(0,0,z+h/2),(L,.4,h),f)
    def bed(w,x,y,f=0,m='navy',z=0,wd=2.):
        P=w.at(x,y,f); w.box(P(0,0,z+.22),(wd,2.2,.3),'wood',False,.03,f); w.box(P(0,0,z+.48),(wd-.08,2.12,.26),'linen',False,.08,f); w.box(P(0,-.38,z+.56),(wd+.04,1.4,.2),m,False,.07,f); w.box(P(0,1.12,z+.75),(wd+.3,.14,1.3),'gold' if m=='red' else 'wood',False,.05,f)
        for s in(1,-1): w.box(P(s*wd*.24,.78,z+.7),(wd*.42,.42,.18),'linen',False,.08,f); w.box(P(s*(wd/2+.42),.85,z+.27),(.5,.45,.5),'wood',False,.02,f); w.cyl(P(s*(wd/2+.42),.85,z+.52),P(s*(wd/2+.42),.85,z+.7),.03,.03,'gold',6); w.cyl(P(s*(wd/2+.42),.85,z+.68),P(s*(wd/2+.42),.85,z+.92),.15,.1,'glow',12)
        w.solid(P(0,0,z+.35),(wd,2.2,.7),f)
    def rug(w,x,y,sx,sy,m='carpet',z=0): w.box((x,y,z+.035),(sx+.16,sy+.16,.015),'gold'); w.box((x,y,z+.045),(sx,sy,.02),m)
    def kitchen(w,x0,x1,y,f=0,z=0):
        """counter along a back wall, looking to -y"""
        L=x1-x0; c=(x0+x1)/2; P=w.at(c,y,f); w.box(P(0,0,z+.45),(L,.6,.86),'linen',False,.015,f); w.box(P(0,-.02,z+.91),(L+.04,.66,.06),'marble',False,.01,f); w.box(P(0,.12,z+1.95),(L,.36,.7),'linen',False,.015,f); w.box(P(0,.28,z+1.28),(L,.03,.68),'tile',False,0,f)
        n=int(L/.6)
        for i in range(n): q=-L/2+(i+.5)*L/n; w.box(P(q,-.31,z+.46),(L/n-.05,.02,.76),'plaster',False,0,f); w.box(P(q+.18,-.33,z+.72),(.03,.03,.16),'gold',False,0,f); w.box(P(q,-.07,z+1.95),(L/n-.05,.02,.62),'plaster',False,0,f)
        w.box(P(L*.22,-.02,z+.95),(.62,.5,.02),'dark',False,0,f); w.box(P(-L*.2,0,z+.945),(.6,.4,.02),'steel',False,0,f); w.cyl(P(-L*.2,.18,z+.94),P(-L*.2,.18,z+1.25),.02,.02,'gold',6); w.cyl(P(-L*.2,.18,z+1.24),P(-L*.2,0,z+1.2),.018,.018,'gold',6); w.box(P(L/2+.45,-.02,z+1.),(.85,.7,2.),'steel',False,.03,f); w.box(P(L/2+.12,-.39,z+1.2),(.03,.04,.6),'gold',False,0,f); w.solid(P(.4,0,z+1.),(L+.9,.66,2.),f)
    def lift(w,x,y,f=0,z=0):
        P=w.at(x,y,f); w.box(P(0,0,z+1.35),(2.3,.16,2.7),'marble',False,0,f); [w.box(P(s*.45,-.09,z+1.18),(.86,.04,2.3),'gold',False,.01,f) for s in(1,-1)]; w.box(P(0,-.1,z+2.5),(.7,.05,.2),'dark',False,0,f); w.box(P(0,-.13,z+2.5),(.5,.02,.1),'glow',False,0,f); w.box(P(1.35,-.03,z+1.2),(.16,.06,.3),'gold',False,0,f); w.cyl(P(1.35,-.05,z+1.24),P(1.35,-.08,z+1.24),.04,.04,'glow',10); q=P(0,-.8,z); w.lifts.append([q[0],q[2],-q[1]])
    def save(w,n): 
        c,s,l=w.col,w.seats,w.lifts; w.out(n); p=os.path.join(OUT,'w_'+n+'.json'); json.dump(dict(cols=c,seats=s,lifts=l) if n[:3]=='in_' else c,open(p,'w'))
DW=2.2; DH=2.75
FOOT=dict(b0=(18.8,18.8),b1=(19.6,19.6),b2=(19.4,19.4),b3=(22.6,18.6),b4=(22.6,17.2))
def holes_front(wd): q=wd/2; c=(q+1.6)/2; return [(0,DW,0,DH),(-c,q-3.2,.55,2.9),(c,q-3.2,.55,2.9)]
def base(n):
    wd,dp=FOOT[n]; w=R(); x,y=wd/2,dp/2; H=HB
    w.wall('x',-y+.15,-x,x,0,3.15,.3,'marble' if n in('b0','b2') else 'stone',holes_front(wd)); w.box((0,-y+.15,3.72),(wd,.3,1.15),'shop'); w.box((0,-y-.35,3.05),(wd+.2,1.2,.1),'gold' if n in('b0','b1') else 'red')
    w.wall('x',y-.15,-x,x,0,4.3,.3,'shop'); [w.wall('y',s*(x-.15),-y+.3,y-.3,0,4.3,.3,'shop') for s in(1,-1)]
    w.box((0,0,H-.15),(wd+.5,dp+.5,.3),'marble',True); w.box((0,0,H+.03),(wd+.6,dp+.6,.12),'gold'); w.floor(-x+.3,x-.3,-y+.3,y-.3,.04,'floor',st=9); w.box((0,-y,.02),(DW,.6,.05),'gold')
    w.line('x',-y+.31,-x+.3,x-.3,0,4.3,1,'plaster',holes_front(wd),st=9); w.line('x',y-.31,-x+.3,x-.3,0,4.3,-1,'plaster',st=9); w.line('y',-x+.31,-y+.3,y-.3,0,4.3,1,'plaster',st=9); w.line('y',x-.31,-y+.3,y-.3,0,4.3,-1,'plaster',st=9)
    w.save(n)
def room(w,wd,dp,H,fl,wl,holes=(),t=.3,z=0,ce='linen'):
    x,y=wd/2-t-.02,dp/2-t-.02; w.floor(-x,x,-y,y,z+.05,fl); w.ceil(-x,x,-y,y,z+H,ce); w.line('x',-y,-x,x,z,z+H,1,wl,holes); w.line('x',y,-x,x,z,z+H,-1,wl); w.line('y',-x,-y,y,z,z+H,1,wl); w.line('y',x,-y,y,z,z+H,-1,wl)
    for s in(1,-1): w.box((0,s*(y-.02),z+.1),(2*x,.03,.16),'gold') if s>0 else None; w.box((s*(x-.02),0,z+.1),(.03,2*y,.16),'gold'); w.box((s*(x-.03),0,z+H-.08),(.06,2*y,.14),'gold')
    return x,y
def in_shop(n,wd,dp):
    w=R(); x,y=room(w,wd,dp,4.28,'tile','sage' if n=='b3' else 'plaster',holes_front(wd)); w.lift(-x+2.2,y-.1)
    for i in range(3):
        for s in(1,-1): w.shelf(s*(x*.52),-y*.35+i*2.7,0,x*.62,1.5,kind='box'); w.shelf(s*(x*.52),-y*.35+i*2.7+.42,180,x*.62,1.5,kind='box')
    w.shelf(x-3.4,y-.25,0,5.,2.6,kind='box'); w.box((3.6,-y+2.3,.5),(3.2,.8,1.),'wood',False,.03); w.box((3.6,-y+2.3,1.03),(3.3,.9,.06),'marble'); w.box((4.4,-y+2.3,1.25),(.45,.35,.36),'dark',False,.03); w.box((4.4,-y+2.1,1.28),(.36,.02,.24),'screen'); w.solid((3.6,-y+2.3,.5),(3.2,.8,1.)); w.rug(0,0,1.8,dp-5); [w.pend(px,py,3.2,4.28,.17) for px in(-x*.5,0,x*.5) for py in(-y*.45,y*.3)]; w.plant(-2.2,-y+.9,1.3); w.plant(-x+.8,-y+.9,1.5); w.sofa(-x+2.6,-y+2.,180,2,'teal'); w.art(x-.05,-y+4,2.2,90,1.6,1.1,1); w.save('in_'+n)
def in_cafe(n,wd,dp):
    w=R(); x,y=room(w,wd,dp,4.28,'parquet','brick',holes_front(wd)); w.lift(-x+2.2,y-.1); w.box((3,y-2.4,.55),(8,.8,1.1),'wood',False,.03); w.box((3,y-2.4,1.13),(8.2,1.,.07),'marble',False,.02); w.solid((3,y-2.4,.55),(8,.8,1.1)); w.shelf(3,y-.25,0,7.4,2.6,kind='box'); w.box((5.4,y-2.4,1.42),(.8,.5,.5),'steel',False,.05); w.ball((5.4,y-2.4,1.75),.16,'gold',10)
    for i in range(6): w.cyl((.2+i*1.1,y-3.35,0),(.2+i*1.1,y-3.35,.72),.03,.03,'gold',6); w.cyl((.2+i*1.1,y-3.35,.7),(.2+i*1.1,y-3.35,.8),.22,.22,'red',14); w.pend(.2+i*1.1,y-2.4,2.6,4.28,.13)
    for i in range(3):
        for s in(1,-1): px,py=s*(3.2+i%2*1.2+(i==2)*1.),-y+2.2+i*2.6; w.cyl((px,py,0),(px,py,.74),.05,.05,'gold',8); w.cyl((px,py,.74),(px,py,.79),.55,.55,'marble',20); w.solid((px,py,.4),(.8,.8,.8)); w.chair(px,py+.85,0,'teal'); w.chair(px,py-.85,180,'teal'); w.cyl((px+.15,py,.79),(px+.15,py,.9),.04,.05,'linen',8); w.pend(px,py,2.5,4.28,.16); w.seats.append([px,.51,-(py+.8),0])
    w.sofa(-x+.75,-1,90,3,'red'); w.sofa(x-.75,-1.5,-90,3,'red'); [w.art(s*(x-.05),2.6,2.2,s*90,1.5,1.,i) for i,s in enumerate((1,-1))]; w.plant(-1.9,-y+.8,1.3); w.plant(1.9,-y+.8,1.3); w.save('in_'+n)
def in_lobby(n,wd,dp):
    w=R(); x,y=room(w,wd,dp,4.28,'tile','plaster',holes_front(wd)); w.lift(-x+2.2,y-.1); w.lift(-x+5.4,y-.1); w.rug(0,-1.5,3,dp-7); w.box((4,y-2.2,.55),(4.6,.9,1.1),'wood',False,.05); w.box((4,y-2.2,1.13),(4.8,1.1,.07),'marble',False,.02); w.solid((4,y-2.2,.55),(4.6,.9,1.1)); w.sculpt(place_s(emblem(.8),(4,y-.45,2.7)),.05,1800,'gold'); w.box((4.8,y-2.2,1.4),(.5,.05,.34),'dark'); [w.col_column(s*x*.48,q,.05,3.9,.24) for s in(1,-1) for q in(-y*.45,y*.25)]
    for s in(1,-1): w.sofa(s*(x-.9),-y*.35,-s*90,3,'sofa' if s>0 else 'navy'); w.table(s*(x-2.5),-y*.35,.8,1.4,.42,'marble'); w.plant(s*(x-.8),-y+.9,1.6); w.plant(s*(x-.8),y*.12,1.5); w.art(s*(x-.05),-y*.35,2.35,s*90,2.4,1.4,1+(s>0))
    for r,z,k in((1.3,3.3,16),(.8,3.6,10)): [w.ball((math.cos(a)*r,-1.5+math.sin(a)*r,z),.09,'glow',6) for a in np.linspace(0,6.283,k,endpoint=False)]; w.cyl((0,-1.5,z-.05),(0,-1.5,z),r,r,'gold',24)
    w.cyl((0,-1.5,3.3),(0,-1.5,4.28),.04,.04,'gold',6); w.save('in_'+n)
def in_flat():
    """apartment high in a tower, 12 x 12, glass front"""
    w=R(); F=12.; H=3.2; W1=[(-3,4.6,.35,2.8),(3,4.6,.35,2.8)]; W2=[(0,3.2,.8,2.7)]; x=y=5.8
    w.wall('x',-5.9,-6,6,0,H,.2,'plaster',W1); w.wall('y',5.9,-5.8,5.8,0,H,.2,'plaster',W2); w.wall('y',-5.9,-5.8,5.8,0,H,.2,'plaster',W2); w.wall('x',5.9,-6,6,0,H,.2,'plaster'); w.solid((0,0,-.15),(12,12,.3)); w.solid((0,0,H+.1),(12,12,.2))
    w.floor(-x,x,-y,y,.02,'parquet'); w.ceil(-x,x,-y,y,H-.01,'linen'); w.line('x',-y+.01,-x,x,0,H,1,'plaster',W1); w.line('x',y-.01,-x,x,0,H,-1,'sage'); w.line('y',-x+.01,-y,y,0,H,1,'plaster',W2); w.line('y',x-.01,-y,y,0,H,-1,'plaster',W2)
    w.wall('y',1.4,1.,5.8,0,H,.14,'plaster',[(2.,1.1,0,2.3)],glass=False); w.wall('x',1.,1.4,3.2,0,H,.14,'plaster'); w.wall('x',1.,4.6,5.8,0,H,.14,'plaster'); w.bed(4.,4.4,0,'red'); w.lift(-4.2,5.7); w.kitchen(-2.6,.2,5.35); w.table(-1.2,3.1,1.8,.8,.9,'marble'); [w.cyl((-1.8+i*.6,2.45,0),(-1.8+i*.6,2.45,.65),.16,.16,'red',10) for i in range(3)]
    w.rug(-2.4,-2.8,4,3,'navy'); w.sofa(-2.4,-1.2,0,3); w.sofa(-5.1,-3,90,2); w.table(-2.4,-2.9,1.4,.8,.4,'marble'); w.tv(5.4,-3,90); w.sofa(2.6,-3,-90,2,'teal'); w.plant(5.2,-5.2,1.4); w.plant(-5.3,-5.3,1.4); w.lamp(-4.3,-.6); w.shelf(5.5,-.2,90,1.6); w.art(-.6,.0,1,0) if 0 else None; w.art(3.8,.9,1.9,0,1.4,.9,2) if 0 else None; w.pend(-1.2,3.1,2.1,H,.14); w.pend(-2.4,-2.8,2.5,H,.22); w.pend(4,3.6,2.6,H,.18); w.save('in_flat')
HW=[(0,1.9,0,2.5),(-6,3.2,.8,2.6),(6,3.2,.8,2.6)]; HU=[(-6,2.4,.7,2.4),(0,2.0,.7,2.4),(6,2.4,.7,2.4)]; HS=[(-3,2.6,.9,2.6),(2.5,2.,.9,2.6)]
Z2=3.5
def house():
    w=R(); up=lambda h:[(a,b,c+Z2,d+Z2) for a,b,c,d in h]
    w.wall('x',-7.85,-10,10,0,3.3,.3,'cream',HW); w.wall('x',7.85,-10,10,0,3.3,.3,'cream'); [w.wall('y',s*9.85,-7.7,7.7,0,3.3,.3,'cream',HS) for s in(1,-1)]
    w.wall('x',-7.85,-10,10,Z2,Z2+3,.3,'wall_' if 0 else 'cream',up(HU)); w.wall('x',7.85,-10,10,Z2,Z2+3,.3,'cream',up([(-6,2,.9,2.4)])); [w.wall('y',s*9.85,-7.7,7.7,Z2,Z2+3,.3,'cream',up(HS)) for s in(1,-1)]
    for a in((-10,10,-8,5.9),(-10,-2.6,5.9,8),(4.2,10,5.9,8)): w.box(((a[0]+a[1])/2,(a[2]+a[3])/2,3.4),(a[1]-a[0],a[3]-a[2],.2),'marble',True)
    w.box((0,-8.02,3.4),(20.3,.2,.3),'gold'); w.solid((0,0,6.6),(20,16,.2)); b=w.bm('roof'); e=11; f=9.1
    A=[(-e,-f,6.35),(e,-f,6.35),(e,f,6.35),(-e,f,6.35),(-6,0,10),(6,0,10)]; vs=[b.verts.new(p) for p in A]; [b.faces.new([vs[i] for i in q]) for q in((0,1,5,4),(1,2,5),(2,3,4,5),(3,0,4),(3,2,1,0))]; w.solid((0,0,7.6),(16,11,2.)); w.box((0,0,6.4),(22.2,18.4,.14),'marble'); w.box((-6,3,9.4),(1.1,1.1,2.4),'brick')
    w.floor(-9.7,9.7,-7.7,7.7,.04,'parquet',st=9); w.box((0,-8.9,3.),(4.4,2.2,.16),'roof'); [w.cyl((s*1.9,-9.7,0),(s*1.9,-9.7,3),.11,.11,'marble',10,True) for s in(1,-1)]; w.box((0,-8.8,.03),(4.2,1.8,.06),'stone'); [w.box((s*6,-8.25,.5),(3.4,.4,.35),'wood') for s in(1,-1)]; [w.ball((s*6+q*.35,-8.25,.75),.2,'plant' if q%2 else 'flower',7) for s in(1,-1) for q in range(-4,5)]; w.save('house')
def in_house():
    w=R(); x,y=9.68,7.68; up=lambda h:[(a,b,c+Z2,d+Z2) for a,b,c,d in h]; st=(-2.6,4.2,5.9,7.7)
    w.floor(-x,1.5,-y,y,.05,'parquet'); w.floor(1.5,x,-y,y,.05,'tile'); w.ceil(-x,x,-y,y,3.29,'linen',[st]); w.line('x',-y,-x,x,0,3.3,1,'plaster',HW); w.line('x',y,-x,x,0,6.4,-1,'sage',up([(-6,2,.9,2.4)])); w.line('y',-x,-y,y,0,3.3,1,'plaster',HS); w.line('y',x,-y,y,0,3.3,-1,'plaster',HS)
    w.wall('y',1.6,-1.2,5.6,0,3.3,.16,'plaster',[(.4,1.6,0,2.4)],glass=False); w.stairs(6.8,-2.4,4.,0,Z2,1.5,ax='x')
    w.rug(-5.6,-2.6,5,3.6); w.sofa(-5.6,-.4,0,3); w.sofa(-2.4,-2.8,-90,2,'teal'); w.table(-5.6,-2.7,1.8,.9,.42,'marble'); w.tv(-5.6,-6.9,180,0,1.) if 0 else w.tv(-9.2,-2.8,-90,0,1.1); w.shelf(-9.4,.6,-90,1.8) if 0 else None; w.shelf(-6.4,7.4,0,3.4); w.plant(-9.,-7.,1.5); w.plant(-3.2,7.1,1.2); w.lamp(-8.4,-.3); w.lamp(-3.,-.6); w.art(1.5,3.,1.9,90,1.8,1.1,0); w.table(-6.3,3.8,2.6,1.1,.76); [w.chair(-6.3+i*.8,3.8+s*.85,0 if s>0 else 180) for i in(-1,0,1) for s in(1,-1)]; w.pend(-6.3,3.8,2.2,3.29,.2); w.pend(-5.6,-2.6,2.5,3.29,.25)
    w.kitchen(4.8,8.6,5.3) if 0 else w.kitchen(3.2,7.8,-7.25,180) if 0 else None
    w.kitchen(4.4,8.6,5.35) ; w.box((6.4,5.72,1.6),(9.6 if 0 else 6.5,.12,3.2),'plaster'); w.table(6,1.4,2.6,1.1,.92,'marble'); [w.cyl((5.2+i*.8,.5,0),(5.2+i*.8,.5,.66),.17,.17,'red',10) for i in range(3)]; [w.pend(5.3+i*.8,1.4,2.2,3.29,.12) for i in range(3)]; w.table(6,-4.2,1.6,1.6,.74); [w.chair(6+a,-4.2+b,f,'navy') for a,b,f in((0,1.2,0),(0,-1.2,180),(1.2,0,-90),(-1.2,0,90))]; w.pend(6,-4.2,2.2,3.29,.24); w.plant(9.1,-7.1,1.5); w.art(9.6,-.4,1.9,90,1.3,1.,1)
    z=Z2; w.floor(-x,x,-y,y,z+.02,'parquet',[st]); w.ceil(-x,x,-y,y,z+2.98,'linen'); w.line('x',-y,-x,x,z,z+3,1,'plaster',up(HU)); w.line('y',-x,-y,y,z,z+3,1,'sage',up(HS)); w.line('y',x,-y,y,z,z+3,-1,'plaster',up(HS))
    w.wall('y',1.,-7.7,3.6,z,z+3,.16,'plaster',[(2.2,1.2,z,z+2.3)],glass=False); w.wall('x',3.6,-9.7,9.7,z,z+3,.16,'plaster',[(-1.6,1.3,z,z+2.3),(3.2,1.3,z,z+2.3)],glass=False); w.solid((.8,5.95,z+.5),(6.8,.08,1.)); [w.cyl((-2.6+i*.55,5.95,z),(-2.6+i*.55,5.95,z+.95),.025,.025,'gold',6) for i in range(13)]; w.box((.8,5.95,z+.97),(6.8,.07,.07),'wood')
    w.bed(-5.6,2.2,0,'navy',z,2.2); w.rug(-5.6,-.6,4.4,3,'carpet',z); w.shelf(-1.,-7.3,180,2.6,2.3,z) if 0 else None; w.box((-9.2,-4.6,z+1.1),(.7,2.8,2.2),'wood',False,.03); [w.box((-8.83,-4.6+q*.7,z+1.1),(.03,.62,2.),'plaster') for q in(-1.4,-.7+.35,.7-.35,1.4)] if 0 else None; w.solid((-9.2,-4.6,z+1.1),(.7,2.8,2.2)); w.sofa(-3.4,-6.2,180,2,'teal',z); w.tv(-.0+.6,-1.4,90,z,.8); w.plant(-9.1,-7.1,1.2,z); w.pend(-5.6,-1.5,z+2.3,z+2.98,.24)
    w.bed(5.,2.2,0,'teal',z,1.6); w.rug(5,-1.6,4,3,'navy',z); w.table(8.9,-1,.7,2.,.76,'wood',z); w.chair(8.1,-1,-90,'red',z); w.box((9.05,-1,z+1.1),(.05,.8,.5),'dark'); w.box((9.01,-1,z+1.1),(.02,.74,.44),'screen'); w.shelf(9.4,-4.8,90,2.4,2.2,z); w.box((3.,-6.6,z+.3),(1.9,.9,.58),'linen',False,.1); w.box((3.,-6.6,z+.56),(1.6,.62,.04),'steel'); w.solid((3.,-6.6,z+.3),(1.9,.9,.6)); w.pend(5,-2,z+2.3,z+2.98,.22); w.art(-6,3.7,z+1.7,180,1.3,.9,3); w.lamp(-9.2,6.9,z); w.sofa(7.4,7.1,0,3,'sofa',z); w.save('in_house')
def police():
    w=R(); H=4.4; ho=[(0,3.2,0,3.2),(-10,2.6,1.6,3.6),(-6,2.6,1.6,3.6),(6,2.6,1.6,3.6),(10,2.6,1.6,3.6)]; w.wall('x',-6.85,-13,13,0,H,.3,'cream',ho,'blue'); w.wall('x',6.85,-13,13,0,H,.3,'cream'); [w.wall('y',s*12.85,-6.7,6.7,0,H,.3,'cream') for s in(1,-1)]; w.box((0,0,(H+9)/2),(26,14,9-H),'cream',True); [w.box((x,-7.05,6.6),(2.6,.2,2),'glassw') for x in(-10,-6,6,10)]
    w.floor(-12.7,12.7,-6.7,6.7,.04,'floor',st=9); w.box((0,0,9.2),(27,15,.5),'blue'); w.box((0,-8.5,4.5),(9,3,.4),'blue'); [w.col_column(x,-9.6,0,4.3,.25) for x in(-4,4)]; w.text('JUNGLE POLICE',(0,-7.3,7.2),1.5,'gold',.12); w.text('SAFETY FOR ALL ANIMALS',(0,-10.05,4.5),.36,'white',.03); w.cyl((0,-7.2,10),(0,-7.6,10),1.2,1.2,'gold',6); w.cyl((10,3,9),(10,3,17),.12,.06,'dark',6); w.save('police')
def in_police():
    w=R(); ho=[(0,3.2,0,3.2)]+[(x,2.6,1.6,3.6) for x in(-10,-6,6,10)]; x,y=room(w,26,14,4.38,'tile','plaster',ho); w.box((0,2.4,.6),(6,1,1.2),'navy',False,.04); w.box((0,2.4,1.24),(6.3,1.2,.08),'wood'); w.solid((0,2.4,.6),(6,1,1.2)); w.text('JUNGLE POLICE',(0,y-.05,3.),.7,'gold',.04); w.cyl((0,y-.02,2.),(0,y-.1,2.),.55,.55,'gold',6)
    for i in range(2):
        a=5.2+i*3.9; b=a+3.7
        for q in(a,b):
            [w.cyl((q,1.6+k*.28,0),(q,1.6+k*.28,3.),.03,.03,'steel',5) for k in range(18)]; w.solid((q,4,1.5),(.08,5,3.))
        [w.cyl((a+k*.28,1.6,0),(a+k*.28,1.6,3.),.03,.03,'steel',5) for k in range(14) if not 5<k<10]; w.solid((a+.7,1.6,1.5),(1.5,.08,3.)); w.solid((b-.45,1.6,1.5),(.9,.08,3.)); w.box(((a+b)/2,1.6,3.),(3.7,.1,.1),'steel'); w.box(((a+b)/2,5.9,.4),(2.4,.9,.14),'wood'); w.box(((a+b)/2,5.9,.52),(2.3,.85,.12),'linen',False,.04); w.solid(((a+b)/2,5.9,.3),(2.4,.9,.6))
    for i in range(2):
        for j in range(2): px,py=-10.4+i*3.6,-2.6+j*4.2; w.table(px,py,1.9,.9,.76); w.box((px,py+.1,1.15),(.7,.05,.45),'dark'); w.box((px,py+.13,1.15),(.64,.02,.4),'screen'); w.chair(px,py+1.,0,'navy'); w.seats.append([px,.51,-(py+.95),0])
    w.sofa(-3.5,-5.6,180,3,'navy'); w.sofa(3.9,-5.6,180,3,'navy'); w.plant(-12,-6,1.5); w.plant(12,-6,1.5); w.shelf(-9,6.4,0,4,2.3); [w.box((q,0,4.3),(2.4,.4,.08),'glow') for q in(-9,-3,3,9)]; w.art(-12.6,-3,2.2,-90,2,1.2,0); w.save('in_police')
def hangout():
    w=R(); H=4.4; ho=[(0,2.4,0,2.9),(-6,2.8,1.4,3.6),(6,2.8,1.4,3.6)]; w.wall('x',.15,-9,9,0,H,.3,'brick',ho); w.wall('x',7.85,-9,9,0,H,.3,'brick'); [w.wall('y',s*8.85,.3,7.7,0,H,.3,'brick') for s in(1,-1)]; w.box((0,4,5.2),(18,8,1.6),'brick',True); w.floor(-8.7,8.7,.3,7.7,.04,'parquet',st=9)
    w.box((0,4,6.3),(19.5,9.5,.6),'roof'); [w.cyl((x,-4,0),(x,-4,7.4),.2,.2,'wood',8,True) for x in(-5,5)]; w.box((0,-4,6.2),(11,.4,2.6),'wood'); w.text('JUNGLE GANG',(0,-4.25,6.55),1.35,'gold',.06); w.text('DIFFERENT SPECIES, SAME ATTITUDE',(0,-4.25,5.4),.38,'white',.03); w.save('hangout')
def in_hangout():
    w=R(); ho=[(0,2.4,0,2.9),(-6,2.8,1.4,3.6),(6,2.8,1.4,3.6)]; o=w.box; w.floor(-8.68,8.68,.32,7.68,.05,'parquet'); w.ceil(-8.68,8.68,.32,7.68,4.38,'navy'); w.line('x',.32,-8.68,8.68,0,4.4,1,'brick',ho); w.line('x',7.68,-8.68,8.68,0,4.4,-1,'brick'); w.line('y',-8.68,.32,7.68,0,4.4,1,'brick'); w.line('y',8.68,.32,7.68,0,4.4,-1,'brick')
    w.box((5.2,6.,.55),(5.6,.7,1.1),'wood',False,.04); w.box((5.2,6.,1.13),(5.8,.9,.07),'gold',False,.02); w.solid((5.2,6.,.55),(5.6,.7,1.1)); w.shelf(5.2,7.45,0,5.4,2.6,kind='box'); [w.cyl((3+i*1.05,5.2,0),(3+i*1.05,5.2,.75),.18,.2,'red',12) for i in range(5)]; w.box((-4.6,3.9,.75),(2.7,1.45,.16),'green'); w.box((-4.6,3.9,.72),(2.95,1.7,.18),'wood',False,.04); [w.cyl((-4.6+a*1.25,3.9+b*.6,0),(-4.6+a*1.25,3.9+b*.6,.65),.08,.06,'wood',8) for a in(1,-1) for b in(1,-1)]; w.solid((-4.6,3.9,.4),(2.95,1.7,.85)); [w.ball((-4.6+.35*math.cos(i*2.4)*(i%3),3.9+.2*math.sin(i*2.4)*(i%3),.88),.045,['red','gold','navy','linen'][i%4],8) for i in range(9)]; w.box((-4.6,3.9,3.),(1.9,.4,.2),'gold'); w.box((-4.6,3.9,2.88),(1.8,.36,.05),'glow'); w.sofa(-8.,4.6,90,3,'red'); w.sofa(-4.8,7.1,0,4,'red'); w.table(-6.7,6.,.8,.8,.42,'marble'); w.art(0,7.6,2.3,0,2,1.3,2); [w.pend(3+i*1.05,6,2.5,4.38,.12) for i in range(5)]; w.plant(1.9,.9,1.3); w.lamp(-8.2,1.2); w.save('in_hangout')
def terminal():
    w=R(); H=10; bays=[(-27+i*6,4.9,1.1,8.6) for i in range(10)]; bays[4]=(-3,4.2,0,3.4); bays[5]=(3,4.2,0,3.4); w.wall('x',-7.85,-30,30,0,H,.3,'marble',bays); w.wall('x',7.85,-30,30,0,H,.3,'marble',[(-27+i*6,4.9,1.1,8.6) for i in range(10)]); [w.wall('y',s*29.85,-7.7,7.7,0,H,.3,'marble',[(0,9,1.1,8.6)]) for s in(1,-1)]; w.floor(-29.7,29.7,-7.7,7.7,.04,'floor',st=20); w.solid((0,-1,10.4),(64,21,.8))
    w.box((0,-1,10.4),(64,21,.8),'marble'); w.box((0,-11.4,10.4),(64,.2,.4),'gold'); w.text('SHERU INTERNATIONAL AIRPORT',(0,-11.6,11.9),2,'gold',.12); w.cyl((38,2,0),(38,2,24),2.2,1.8,'marble',16,True); w.cyl((38,2,24),(38,2,28),3,4.2,'glassw',16); w.cyl((38,2,28),(38,2,28.6),4.6,4.2,'gold',16); w.save('terminal')
def in_terminal():
    w=R(); w.floor(-29.6,29.6,-7.6,7.6,.05,'tile',st=1.6); w.ceil(-29.6,29.6,-7.6,7.6,9.9,'linen',st=2.5); w.rug(0,-2.5,56,1.6)
    for i in range(6): px=-25+i*4.2 if i<3 else 13.+(i-3)*4.2; w.box((px,4.6,.55),(3.2,.8,1.1),'navy',False,.04); w.box((px,4.6,1.13),(3.4,1.,.07),'marble'); w.solid((px,4.6,.55),(3.2,.8,1.1)); w.box((px,6.9,3.),(3.2,.12,1.),'dark'); w.box((px,6.82,3.),(3.,.03,.8),'screen')
    w.box((0,7.4,4.6),(9,.2,3.2),'dark',False,.05); [w.box((0,7.28,5.7-i*.42),(8.4,.03,.2),'glow' if i%3 else 'screen') for i in range(7)]; w.sculpt(place_s(lion_statue(),(0,3.4,.9)),.06,3200,'gold'); w.box((0,3.4,.45),(3.2,4,.9),'marble',True,.05)
    for i in range(6):
        px=-24+i*4. if i<3 else 16+(i-3)*4.
        for j in range(4): w.chair(px-1.2+j*.62,-5.2,180,'navy'); w.chair(px-1.2+j*.62,-4.2,0,'navy')
        w.solid((px-.3,-4.7,.4),(2.6,1.6,.8)); w.seats.append([px-.3,.51,4.2,0])
    [w.plant(s*q,-6.7,1.9) for s in(1,-1) for q in(6.5,12,29)]; [w.box((q,0,9.75),(5,.8,.1),'glow') for q in(-24,-12,0,12,24)]; [w.col_column(s*q,1.2,.05,9.4,.4) for s in(1,-1) for q in(9,20)]; w.save('in_terminal')
# upper part of each tower, from its own floor up; the ground floor is a separate, never stretched piece
def towers():
    def t(n,f): w=R(); f(w); w.save('t%d'%n)
    def a(w): w.box((0,0,18),(18,18,36),'wall',True); w.box((0,0,36.3),(19,19,.6),'gold'); w.box((0,0,40.5),(12,12,8),'wall',True); w.box((0,0,44.7),(12.8,12.8,.5),'gold'); w.cyl((0,0,45),(0,0,55),.35,.05,'gold',8)
    def b(w): w.cyl((0,0,0),(0,0,50),9.5,9.5,'wall',36); w.col.append([0,25,0,17,50,17,0]); [w.cyl((0,0,z),(0,0,z+.5),9.9,9.9,'gold',36) for z in(13.4,26.4,39.4,50)]; w.ball((0,0,50.4),8,'gold',22,(1,1,.55)); w.col.append([0,52,0,11,4,11,0])
    def c(w):
        for i in range(11): w.box((0,0,2.5+i*5),(18.6-i*.75,18.6-i*.75,5),'wall',False,0,i*4.); w.box((0,0,5+i*5),(19.1-i*.75,19.1-i*.75,.3),'gold',False,0,i*4.)
        w.col.append([0,27.5,0,16,55,16,0]); w.cyl((0,0,55),(0,0,67),.5,.05,'gold',8)
    def d(w):
        w.box((0,0,10),(22,18,20),'wall',True); w.box((0,0,20.2),(22.8,18.8,.5),'marble')
        for z in np.arange(3.1,20,3.4): w.box((0,-9.6,z),(20,1.4,.18),'marble'); w.box((0,-10.26,z+.95),(20,.05,.06),'gold'); w.box((0,-10.26,z+.5),(20,.03,.8),'glassw')
        w.box((-5,3,21.5),(4,4,2.4),'cream')
    def e(w):
        for m in(1,-1): w.box((m*6,0,22+m*5),(9.5,16,44+m*10),'wall',True); w.box((m*6,0,44.2+m*10),(10,16.6,.5),'gold')
        w.box((0,0,26),(5,9,3.4),'glassw')
    for i,q in enumerate((a,b,c,d,e)): t(i,q)
def boat():
    w=R(); b=w.bm('linen'); n=14; L=7.; g=[]
    for i in range(n+1):
        t=i/n; y=-L/2+L*t; wd=1.25*min(1,(t*3.2)**.6) if t<.35 else 1.25-.12*(t-.35); g.append([b.verts.new((s*wd*k,y,z+(.35*(1-t)**2 if z>.2 else 0))) for s,k,z in((-1,1,.75),(-1,.72,.05),(0,0,-.25),(1,.72,.05),(1,1,.75))])
    for i in range(n): [b.faces.new((g[i][k],g[i][k+1],g[i+1][k+1],g[i+1][k])) for k in range(4)]
    b.faces.new(g[n]); w.box((0,.6,.6),(2.1,5.4,.08),'parquet'); w.box((0,.4,1.35),(1.5,1.9,.9),'clear'); w.box((0,.4,1.85),(1.8,2.3,.1),'linen',False,.04); [w.cyl((s*.8,q,.6),(s*.8,q,1.85),.03,.03,'gold',6) for s in(1,-1) for q in(-.6,1.4)]; w.box((0,2.6,.85),(1.7,.6,.4),'red',False,.08); [w.cyl((s*1.12,-1.8,1.),(s*1.12,3.2,.95),.025,.025,'gold',6) for s in(1,-1)]; w.save('boat')
def rail(): w=R(); [w.cyl((x,0,0),(x,0,1.),.05,.04,'dark',6) for x in(-5,-2.5,0,2.5)]; [w.cyl((-5,0,z),(5,0,z),.03,.03,'gold' if z>.9 else 'dark',6) for z in(.35,.68,1.)]; [w.ball((x,0,1.06),.09,'gold',8) for x in(-5,0)]; w.save('rail')
def phone(): w=R(); w.box((0,0,0),(.085,.012,.17),'dark',False,.004); w.box((0,-.0065,0),(.077,.002,.155),'screen'); w.box((0,.0065,.0),(.08,.003,.165),'gold'); w.box((-.02,.0095,.055),(.03,.004,.03),'dark'); w.save('phone')
def wing(m):
    """rooms of one side of the mansion; m=1 is +x"""
    w=R(); s_=lambda a,b:tuple(sorted((m*a,m*b))); F=[(m*(14.2+i*4.9),2.3) for i in range(4)]; G=[(-7+i*4.6,2.3) for i in range(5)]; st=(*s_(11.72,13.75),5,13.5)
    for z,z1,c,fl,wl in((.6,5.05,2.9,'tile' if m<0 else 'parquet','plaster' if m<0 else 'navy'),(5.35,9.75,7.5,'parquet','sage' if m<0 else 'plaster')):
        up=z>3; xa,xb=s_(11.47 if not up else 11.72,31.18); w.floor(xa,xb,-9.68,13.68,z+.05,fl,[st] if up else (),st=1.); w.ceil(xa,xb,-9.68,13.68,z1-.01,'linen',() if up else [st]); w.line('x',-9.68,xa,xb,z,z1,1,wl,[(x,q,c-1.45,c+1.45) for x,q in F],st=1.); w.line('x',13.68,xa,xb,z,z1,-1,wl,st=1.); w.line('y',m*31.18,-9.68,13.68,z,z1,-m,wl,[(y,q,c-1.45,c+1.45) for y,q in G],st=1.); w.line('y',m*(11.47 if not up else 11.72),-9.68,13.68,z,z1,m,wl,() if up else [(3,2.6,.6,3.5)],st=1.)
    w.stairs(m*12.75,12.1,5.2,.6,5.35,1.7); Z=5.35; w.solid((m*13.8,9.2,Z+.5),(.08,8.4,1.)); [w.cyl((m*13.8,5.1+i*.6,Z),(m*13.8,5.1+i*.6,Z+.95),.025,.025,'gold',6) for i in range(15)]; w.box((m*13.8,9.3,Z+.97),(.07,8.6,.07),'wood'); z=.6
    def chand(x,y,zz,top):
        w.cyl((x,y,zz),(x,y,top),.03,.03,'gold',6)
        for r,dz,k in((1.,0,14),(.6,.3,9)): w.cyl((x,y,zz+dz-.04),(x,y,zz+dz),r,r,'gold',20); [w.ball((x+math.cos(a)*r,y+math.sin(a)*r,zz+dz+.08),.08,'glow',6) for a in np.linspace(0,6.283,k,endpoint=False)]
    if m<0:
        w.rug(-21.5,-3.5,9.5,4.6,'carpet',z+.02); w.table(-21.5,-3.5,7.2,1.7,.76,'wood',z); chand(-21.5,-3.5,z+2.9,5.05)
        for i in range(6):
            for s in(1,-1): w.chair(-24.5+i*1.2,-3.5+s*1.3,0 if s>0 else 180,'red',z); w.cyl((-24.5+i*1.2,-3.5+s*.55,z+.8),(-24.5+i*1.2,-3.5+s*.55,z+.82),.16,.16,'linen',12); w.cyl((-24.3+i*1.2,-3.5+s*.42,z+.8),(-24.3+i*1.2,-3.5+s*.42,z+.98),.035,.045,'gold',7)
        [w.cyl((-21.5+k,-3.5,z+.8),(-21.5+k,-3.5,z+1.15),.03,.02,'gold',6) for k in(-1.5,0,1.5)]; w.seats.append([-21.5,z+.51,4.75,180]); w.kitchen(-27.5,-18,13.3,0,z); w.table(-22,9.8,5.4,1.4,.95,'marble',z); [w.cyl((-24+i*1.0,8.7,z),(-24+i*1.0,8.7,z+.68),.18,.2,'red',12) for i in range(5)]; [w.pend(-23.7+i*1.1,9.8,z+2.5,5.05,.15) for i in range(4)]; w.sofa(-29.8,4,90,4,'sofa',z); w.table(-28.2,4,.9,1.8,.42,'marble',z); w.shelf(-15.6,13.2,0,3,2.6,z,'box'); [w.plant(-a,b,1.7,z) for a,b in((30.2,-8.8),(12.4,-8.8),(30.2,12.6))]; w.art(-11.55,-4.5,z+2.4,90,2.6,1.6,0); w.art(-11.55,8.6,z+2.4,90,2,1.3,2) if 0 else None
        w.wall('x',4.6,-31.2,-13.9,Z,9.75,.16,'plaster',[(-16,1.6,Z,Z+2.5)],glass=False); w.bed(-22.5,3,0,'red',Z,3.); w.rug(-22.5,-1.2,7,4,'carpet',Z+.02); chand(-22.5,-2,Z+3.1,9.75); w.sofa(-22.5,-6.8,180,4,'sofa',Z); w.table(-22.5,-5.2,1.8,.9,.42,'marble',Z); w.shelf(-14.2,-9.2,180,3.4,2.5,Z,'box') if 0 else None; w.sofa(-29.9,-3,90,3,'sofa',Z); w.tv(-12.3,-3,-90,Z,1.3) if 0 else w.tv(-12.3,-3,90+180,Z,1.3); [w.plant(-a,b,1.5,Z) for a,b in((30.2,-8.8),(12.6,-8.8),(27,3.6))]; w.box((-27.8,9.4,Z+.35),(2.6,4.4,.7),'linen',False,.2); w.box((-27.8,9.4,Z+.72),(2.0,3.7,.03),'steel'); w.solid((-27.8,9.4,Z+.35),(2.6,4.4,.7)); w.box((-19.5,13.2,Z+.45),(5,.7,.9),'marble',False,.03); w.box((-19.5,13.6,Z+2.),(4.6,.05,1.6),'glassw'); w.box((-19.5,13.58,Z+2.),(4.8,.04,1.8),'gold'); w.solid((-19.5,13.2,Z+.45),(5,.7,.9)); [w.shelf(-14.6-k*3.1,5.0,180,2.8,2.4,Z,'box') for k in(1.6,2.6)]; w.pend(-22,9.4,Z+3.,9.75,.3); w.art(-26.8,4.5,Z+2.7,0,2,1.2,3) if 0 else None
    else:
        w.box((21.5,-9.6,z+2.2),(7.6,.12,3.7),'dark'); w.box((21.5,-9.52,z+2.2),(7.2,.04,3.3),'screen'); w.solid((21.5,-9.5,z+2),(7.6,.3,3.8))
        for r in range(3): w.box((21.5,-3.6+r*1.9,z+.08+r*.0),(9,1.6,.1),'carpet'); [w.sofa(21.5+k*3.3,-3.6+r*1.9,0,3,'red',z,seat=(r==0 and k==0)) for k in(-1,1)] if r else w.sofa(21.5,-3.6,0,5,'red',z)
        w.box((21.5,9.2,z+.8),(3.2,1.7,.16),'green'); w.box((21.5,9.2,z+.76),(3.5,2.,.2),'wood',False,.05); [w.cyl((21.5+a*1.5,9.2+b*.75,z),(21.5+a*1.5,9.2+b*.75,z+.7),.1,.07,'wood',8) for a in(1,-1) for b in(1,-1)]; w.solid((21.5,9.2,z+.45),(3.5,2.,.9)); [w.ball((21.5+.4*math.cos(i*2.4)*(i%3),9.2+.25*math.sin(i*2.4)*(i%3),z+.93),.05,['red','gold','navy','linen'][i%4],8) for i in range(10)]; w.box((21.5,9.2,z+3.),(2.4,.45,.22),'gold'); w.box((21.5,9.2,z+2.87),(2.3,.4,.05),'glow')
        w.box((28.6,10.5,z+.55),(.9,5,1.1),'wood',False,.05); w.box((28.6,10.5,z+1.13),(1.1,5.2,.07),'gold'); w.solid((28.6,10.5,z+.55),(.9,5,1.1)); w.shelf(30.9,10.5,90,5,2.8,z,'box'); [w.cyl((27.6,8.6+i*.95,z),(27.6,8.6+i*.95,z+.75),.18,.2,'red',12) for i in range(5)]
        for i in range(4): q=15.6+i*3.; w.cyl((q,12.9,z),(q,12.9,z+1.1),.3,.24,'marble',14); w.sculpt(place_s(emblem(.3),(q,12.9,z+1.45)),.03,500,'gold'); w.solid((q,12.9,z+.6),(.6,.6,1.2))
        [w.plant(a,b,1.7,z) for a,b in((30.2,-8.8),(12.4,-8.8),(30.3,4))]; w.wall('x',4.6,13.9,31.2,Z,9.75,.16,'plaster',[(16,1.6,Z,Z+2.5)],glass=False)
        w.table(22,-2.4,3.6,1.5,.8,'wood',Z); w.chair(22,-1.1,0,'red',Z); w.seats.append([22,Z+.51,1.1,0]); w.box((22,-2.2,Z+1.2),(1.2,.06,.7),'dark'); w.box((22,-2.16,Z+1.2),(1.12,.02,.62),'screen'); w.chair(20.8,-4.1,180,'navy',Z); w.chair(23.2,-4.1,180,'navy',Z); w.rug(22,-2.4,7,5.5,'navy',Z+.02); [w.shelf(16.4+i*3.6,4.1,0,3.2,3.,Z) for i in(1,2,3)]; w.sofa(29.9,-3,-90,3,'sofa',Z); w.sculpt(place_s(lion_statue(),(14.6,-7.6,Z+.5)),.07,2200,'gold'); w.box((14.6,-7.6,Z+.25),(2,2.8,.5),'marble'); w.solid((14.6,-7.6,Z+1.5),(1.8,2.6,3.)); chand(22,-3,Z+3.1,9.75)
        w.bed(20,12.3,0,'teal',Z,1.8); w.bed(26,12.3,0,'navy',Z,1.8); w.rug(23,8.6,7,3.2,'teal',Z+.02); w.shelf(30.8,8,90,3,2.2,Z,'box'); w.tv(23,5.2,180,Z,1.); [w.ball((21+k*.8,8+(k%2)*.7,Z+.22),.18,['red','gold','navy','plant'][k%4],10) for k in range(5)]; w.pend(23,9,Z+3.,9.75,.32); [w.plant(a,b,1.4,Z) for a,b in((30.3,-8.8),(30.3,5.4))]
    w.save('in_wingl' if m<0 else 'in_wingr')
def mansion(): X.W=R; X.mansion()
AL=dict(mansion=mansion,in_wingl=lambda:wing(-1),in_wingr=lambda:wing(1),towers=towers,house=house,in_house=in_house,in_flat=in_flat,police=police,in_police=in_police,hangout=hangout,in_hangout=in_hangout,terminal=terminal,in_terminal=in_terminal,boat=boat,rail=rail,phone=phone,**{k:(lambda k=k:base(k)) for k in FOOT},in_b0=lambda:in_lobby('b0',*FOOT['b0']),in_b1=lambda:in_cafe('b1',*FOOT['b1']),in_b2=lambda:in_lobby('b2',*FOOT['b2']),in_b3=lambda:in_shop('b3',*FOOT['b3']),in_b4=lambda:in_cafe('b4',*FOOT['b4']))
if __name__=='__main__':
    for n in sys.argv[1:] or AL: AL[n]()
