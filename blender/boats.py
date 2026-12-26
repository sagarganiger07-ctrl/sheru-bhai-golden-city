"""Sheru's boats. The bow points to -y, z=0 is the water line."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import world as X
from world import *
X.PAL.update(paint=((.95,.93,.88),.15),seat=((.62,.2,.1),.7),chrome=((.85,.87,.9),.12),glass=((.05,.07,.09),.05),tail=((1,.1,.06),.5))
def wheel_(w,c,r=.2,tilt=.5):
    """the steering wheel: gold rim, wooden spokes"""
    A=[V(c[0]+math.cos(a)*r,c[1]+math.sin(a)*r*math.sin(tilt)*-1*0+math.sin(a)*r*math.sin(tilt),c[2]+math.sin(a)*r*math.cos(tilt)) for a in np.linspace(0,2*math.pi,19)]
    for a,b in zip(A,A[1:]): w.cyl(a,b,.022,.022,'gold',6)
    for i in(0,3,6,9,12,15): w.cyl(c,A[i],.013,.013,'wood',5)
def seat_(w,x,y,z,s=1.):
    w.box((x,y,z+.22*s),(.6*s,.6*s,.44*s),'cream',False,.06); w.box((x,y,z+.47*s),(.56*s,.56*s,.1),'seat',False,.04); w.box((x,y+.3*s,z+.82*s),(.58*s,.16,.75*s),'seat',False,.06)
def rails(w,P,z0,z1):
    for a,b in zip(P,P[1:]):
        w.cyl((*a,z1),(*b,z1),.03,.03,'gold',6); w.cyl((*a,(z0+z1)/2),(*b,(z0+z1)/2),.015,.015,'gold',5)
    for a in P: w.cyl((*a,z0),(*a,z1),.026,.026,'gold',6)
def save(w,n): 
    w.out('tmpboat'); os.replace(os.path.join(OUT,'w_tmpboat.glb'),os.path.join(OUT,'v_%s.glb'%n)); os.remove(os.path.join(OUT,'w_tmpboat.json'))
def speedboat():
    w=W(); hull(w,7.8,2.5,.95,.5,.32,.4,.42)
    # long polished foredeck, screen, helm
    for i in range(7):
        a,b=-.55-i*.42,-.55-(i+1)*.42; q=lambda y:max(.03,1.22*(1-max(0,((3.9-y)/7.8-.42)/.58)**2.3)-.1); z=lambda y:1.0+.4*((3.9-y)/7.8)**3-.015
        P=[(q(a),a,z(a)),(q(b),b,z(b)),(0,b,z(b)+.07),(0,a,z(a)+.09)]; face(w,'wood',P,(0,a,-99)); face(w,'wood',[(-x,y,k) for x,y,k in P],(0,a,-99))
        if i<6: w.cyl((0,a,z(a)+.1),(0,b,z(b)+.08),.02,.02,'gold',5)
    w.box((0,-.5,.7),(2.02,.12,.68),'cream',False,.02); face(w,'glass',[(1.1,-.52,1.06),(-1.1,-.52,1.06),(-.95,-.16,1.55),(.95,-.16,1.55)],(0,9,0)); face(w,'glass',[(1.1,-.52,1.06),(-1.1,-.52,1.06),(-.95,-.16,1.55),(.95,-.16,1.55)],(0,9,0),False); w.cyl((-.95,-.16,1.55),(.95,-.16,1.55),.025,.025,'gold',6); [w.cyl((m*1.1,-.52,1.06),(m*.95,-.16,1.55),.022,.022,'gold',6) for m in(1,-1)]
    w.box((.5,-.36,.98),(.7,.24,.22),'dark',False,.05); wheel_(w,(.5,-.16,1.12)); w.cyl((.5,-.3,1.04),(.5,-.16,1.12),.03,.03,'gold',6)
    seat_(w,-.5,.72,.32,.95); w.box((0,2.3,.55),(2.1,.7,.45),'cream',False,.06); w.box((0,2.3,.8),(2.05,.66,.1),'seat',False,.04); w.box((0,2.68,1.),(2.1,.14,.5),'seat',False,.05)
    for m in(1,-1): w.box((m*.52,4.15,.62),(.42,.62,.75),'dark',False,.1); w.box((m*.52,4.15,1.02),(.44,.64,.05),'gold',False,.02); w.cyl((m*.52,4.2,.3),(m*.52,4.25,-.55),.09,.06,'chrome',8)
    w.sculpt(place_s(emblem(.17),(0,-3.72,1.28)),.022,700,'gold'); w.cyl((0,3.3,1.),(0,3.45,2.),.02,.015,'gold',6); face(w,'red',[(0,3.44,1.95),(0,3.42,1.6),(0,4.1,1.7)],(-1,0,0)); face(w,'red',[(0,3.44,1.95),(0,3.42,1.6),(0,4.1,1.7)],(1,0,0)); save(w,'speedboat')
def jetski():
    w=W(); hull(w,3.3,1.15,.42,.26,.34,.22,.35,14,.1,('paint','dark','gold','dark'))
    s=Sculpt(); s.ell((0,-.75,.55),(.34,.8,.3),'ffffff',k=.12); s.ell((0,-.35,.72),(.26,.42,.26),'ffffff',k=.12); w.sculpt(s,.035,2600,'paint')
    s=Sculpt(); s.ell((0,.55,.62),(.24,.72,.2),'ffffff',k=.1); s.ell((0,1.0,.74),(.21,.3,.16),'ffffff',k=.1); w.sculpt(s,.035,1400,'seat')
    w.cyl((0,-.45,.85),(0,-.32,1.08),.07,.06,'dark',10); w.cyl((-.36,-.24,1.1),(.36,-.24,1.1),.022,.022,'chrome',8); [w.cyl((m*.22,-.24,1.1),(m*.4,-.2,1.1),.032,.032,'dark',8) for m in(1,-1)]; w.box((0,-.52,1.02),(.42,.05,.2),'glass',False,.02); w.box((0,1.68,.3),(.5,.1,.2),'dark',False,.03); w.box((0,-1.1,.83),(.3,.05,.05),'light'); [w.box((m*.33,-.72,.6),(.03,.9,.05),'gold') for m in(1,-1)]
    save(w,'jetski')
def yacht():
    w=W(); L=27.; hull(w,L,6.6,2.3,1.1,1.9,1.1,.5,20,.16,('paint','dark','gold','wood'))
    [w.box((m*3.24,1.5+i*2.1,1.35),(.06,1.3,.42),'glassw',False,.02) for m in(1,-1) for i in range(-2,4)]
    def deck(y0,y1,wd,z,h,rk,m='white'): # a cabin with a raked front and a dark band of windows
        for a,b,mt,g in((0,.28,m,0),(.28,.78,'glassw',.0),(.78,1.,m,0)):
            q=[]
            for t in(a,b): k=rk*t; ins=.16*t; q.append([(wd/2-ins,y0+k,z+h*t),(-wd/2+ins,y0+k,z+h*t),(-wd/2+ins,y1-.2*t,z+h*t),(wd/2-ins,y1-.2*t,z+h*t)])
            C=(0,(y0+y1)/2,z+h/2)
            for i in range(4): j=(i+1)%4; face(w,mt,[q[0][i],q[0][j],q[1][j],q[1][i]],C)
        k=rk; w.box((0,(y0+k+y1+.8)/2,z+h+.06),(wd+.3,y1+.8-y0-k+.6,.14),m,False,.05); w.box((0,(y0+k+y1+.8)/2,z+h+.02),(wd+.36,y1+.8-y0-k+.66,.05),'gold')
    deck(-6.2,7.2,5.2,1.9,2.3,2.6); deck(-2.2,4.4,4.4,4.32,.95,.5)
    # the open bridge on top: helm, seats and a hard roof on gold posts
    z=5.42; w.box((0,-1.35,z+.42),(3.2,.55,.95),'white',False,.1); w.box((0,-1.12,z+.92),(3.,.45,.06),'dark',False,.02); w.box((-.7,-1.05,z+.97),(.7,.3,.03),'screen' if 'screen' in PAL else 'glassw'); wheel_(w,(0,-.9,z+1.08),.27); w.cyl((0,-1.2,z+.9),(0,-.9,z+1.08),.035,.035,'gold',6)
    face(w,'glass',[(1.7,-1.62,z+.85),(-1.7,-1.62,z+.85),(-1.5,-1.25,z+1.4),(1.5,-1.25,z+1.4)],(0,9,z)); face(w,'glass',[(1.7,-1.62,z+.85),(-1.7,-1.62,z+.85),(-1.5,-1.25,z+1.4),(1.5,-1.25,z+1.4)],(0,9,z),False)
    seat_(w,1.25,.75,z); seat_(w,-1.25,.75,z); w.box((0,3.6,z+.25),(3.6,.9,.5),'cream',False,.08); w.box((0,3.6,z+.54),(3.5,.85,.12),'seat',False,.05); w.box((0,4.1,z+.8),(3.6,.18,.7),'seat',False,.06)
    [w.cyl((m*1.85,y,z),(m*1.7,y+.25,z+2.75),.06,.06,'gold',8) for m in(1,-1) for y in(-1.3,3.9)]; w.box((0,1.5,z+2.82),(4.4,7.,.16),'white',False,.06); w.box((0,1.5,z+2.74),(4.46,7.06,.05),'gold'); w.cyl((0,2.4,z+2.9),(0,2.6,z+4.6),.09,.05,'white',8); w.ball((0,2.4,z+3.35),.42,'white',12,(1,1,.7)); w.ball((0,2.62,z+4.7),.09,'glow',8)
    rails(w,[(m*q(i),y) for m in(1,) for i,y in enumerate(())] if False else [(2.0,4.9),(2.,1.5)],z,z+.95); rails(w,[(-2.0,4.9),(-2.,1.5)],z,z+.95); rails(w,[(2.0,4.9),(-2.,4.9)],z,z+.95)
    hb=lambda y:3.3*(1-max(0,((13.5-y)/27-.5)/.5)**2.3)-.16; zt=lambda y:2.3+1.1*((13.5-y)/27)**3
    for m in(1,-1):
        P=[(m*hb(y),y) for y in(-3.,-5.5,-8,-10,-11.6,-12.6)]
        for a,b in zip(P,P[1:]): w.cyl((*a,zt(a[1])+.75),(*b,zt(b[1])+.75),.03,.03,'gold',6); w.cyl((*a,zt(a[1])),(*a,zt(a[1])+.75),.025,.025,'gold',6)
        for y in(9.,11.): w.box((m*1.5,y,2.12),(1.,1.9,.4),'cream',False,.08); w.box((m*1.5,y-.0,2.36),(.92,1.8,.12),'seat',False,.05)
    w.cyl((0,-8.6,1.86),(0,-8.6,1.915),1.9,1.9,'gold',28); w.cyl((0,-8.6,1.86),(0,-8.6,1.925),1.7,1.7,'dark',28); w.sculpt(place_s(emblem(.55),(0,-13.35,2.75)),.06,1200,'gold'); w.box((0,13.9,.35),(5.2,1.1,.2),'wood'); [w.box((m*3.33,8.8,1.62),(.03,3.2,.1),'gold') for m in(1,-1)]
    w.text('MAHARAJA',(0,13.53,1.55),.62,'gold',.03,rz=180); save(w,'yacht')
def steamer():
    X.W.out,keep=(lambda s,n:None),X.W.out; box=[]
    class K(X.W):
        def __init__(s): super().__init__(); box.append(s)
    X.W,o=K,X.W; ship(); X.W=o; X.W.out=keep; w=box[0]
    # the wheelhouse roof is an open bridge with a big wheel
    w.box((0,-5.2,9.55),(5.2,4.6,2.72),'white'); w.box((0,-5.2,10.94),(6.8,6.2,.16),'gold'); w.box((0,-7.52,9.75),(4.6,.06,1.2),'glassw'); [w.box((m*2.62,-5.2,9.75),(.06,3.6,1.2),'glassw') for m in(1,-1)]
    z=11.03; w.box((0,-6.6,z+.45),(3.,.6,.9),'wood',False,.05); w.box((0,-6.6,z+.93),(3.1,.7,.07),'gold',False,.02); wheel_(w,(0,-6.05,z+1.12),.42,.15); w.cyl((0,-6.4,z+1.),(0,-6.05,z+1.12),.05,.05,'gold',6)
    rails(w,[(-3.2,-2.3),(-3.2,-8.1),(3.2,-8.1),(3.2,-2.3)],z,z+1.); seat_(w,-2.,-4.,z); seat_(w,2.,-4.,z); w.text('SHERU MAHARANI',(0,26.04,1.75),.9,'gold',.05,rz=180); save(w,'steamer')
ALLB=dict(speedboat=speedboat,jetski=jetski,yacht=yacht,steamer=steamer)
if __name__=='__main__':
    for n in sys.argv[1:] or ALLB: ALLB[n]()
