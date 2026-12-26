import sys,os,math,json; sys.path.insert(0,os.path.dirname(__file__))
from sdf import *
import mathutils
OUT=os.path.join(os.path.dirname(__file__),'..','models')
B=['hips','spine','head','armL','foreL','armR','foreR','legL','shinL','legR','shinR','tail']
J=dict(hips=(0,0,.98),spine=(0,0,1.08),head=(0,0,1.56),armL=(.235,0,1.47),foreL=(.315,0,1.2),armR=(-.235,0,1.47),foreR=(-.315,0,1.2),legL=(.1,0,.94),shinL=(.115,0,.5),legR=(-.1,0,.94),shinR=(-.115,0,.5),tail=(0,.12,.98))
PAR=dict(spine='hips',head='spine',armL='spine',foreL='armL',armR='spine',foreR='armR',legL='hips',shinL='legL',legR='hips',shinR='legR',tail='hips')
GOLD='e8b02c'; BLK='141416'
def body(s,*,top='f1ede4',legs=None,skin='e9dcc8',shoe='f7f5f0',style='suit',shirt='ffffff',bulk=1.,belly=0,gold=True,trim=None,tail=None,neck=None,short=False):
    legs=legs or top; b=bulk; trim=trim or GOLD; neck=neck or skin; lap=top
    if style=='suit': shirt='e2dacb'; lap='ffffff'
    # legs
    for m,L,S in((1,'legL','shinL'),(-1,'legR','shinR')):
        if style!='saree':
            c2=skin if short else legs
            s.cone((m*.1*b,0,.92),(m*.115*b,-.005,.5),.105*b,.078*b,legs,L,.03)
            s.cone((m*.115*b,-.005,.5),(m*.12*b,.01,.13),.076*b,.07*b,c2,S,.02)
            if not short: s.torus((m*.12*b,.01,.115),.062*b,.017,legs,S,.012)
        s.ell((m*.122*b,-.045,.05),(.058,.135,.055),shoe,S,.02); s.box((m*.122*b,-.045,.016),(.058,.135,.016),trim if gold else 'e8e8e8',S,.004,.012)
    if style=='saree':
        s.cone((0,0,.95),(0,.0,.5),.17*b,.2*b,top,'hips',.03); s.cone((0,0,.5),(0,0,.1),.2*b,.25*b,top,'hips',.03)
        s.box((0,0,-.5),(.6,.6,.5),top,'hips',.004,.001,op='s')
        s.torus((0,0,.1),.235*b,.022,GOLD,'hips',.01); s.torus((0,0,.2),.232*b,.01,GOLD,'hips',.006)
        for i in range(9):
            a=-1.2+i*.3; s.cone((math.sin(a)*.17*b,-math.cos(a)*.16*b,.9),(math.sin(a)*.24*b,-math.cos(a)*.24*b,.12),.012,.02,top,'hips',.02)
        s.path([(-.17,-.1,.86),(-.02,-.185,1.08),(.12,-.17,1.3),(.2,-.04,1.52),(.17,.12,1.4),(.12,.17,1.1),(.1,.2,.8)],.055,.065,top,'spine',.04)
        s.path([(-.19,-.14,.82),(-.05,-.23,1.03),(.1,-.215,1.25),(.2,-.08,1.52)],.014,.014,GOLD,'spine',.008)
    # torso
    s.ell((0,0,.97),(.165*b,.12*b,.13),legs if style!='saree' else top,'hips',.04)
    s.ell((0,.0,1.3),(.215*b,.135*b,.24),top if style!='suit' else shirt,'spine',.06)
    s.ell((0,-.01,1.1),(.165*b,.115*b,.16),top if style!='suit' else shirt,'spine',.06)
    if belly: s.ell((0,-.07,1.12),(.18*b+belly*.3,.13+belly,.19),top,'spine',.06)
    s.cone((0,.01,1.42),(0,-.01,1.6),.085,.075,neck,'spine',.03)
    s.cone((.17*b,.005,1.45),(-.17*b,.005,1.45),.08,.08,top,'spine',.06)
    if style=='suit':
        # open jacket shell, lapels, tails, waistcoat buttons
        for m in(1,-1):
            s.ell((m*.12*b,.012,1.3),(.135*b,.142*b,.23),top,'spine',.02)
            s.ell((m*.135*b,.02,1.02),(.1*b,.145*b,.2),top,'hips',.03)
            s.ell((m*.088*b,-.138*b,1.37),(.042,.014,.13),lap,'spine',.006,rot=(-6,0,0)); s.ell((m*.1*b,-.125*b,1.45),(.05,.016,.04),lap,'spine',.006)
            s.path([(m*.045,-.128*b,1.44),(m*.05,-.15*b,1.3),(m*.085,-.15*b,1.12),(m*.13*b,-.125*b,.86)],.008,.008,lap,'spine',.004)
            s.box((m*.14*b,-.135*b,1.02),(.05,.012,.012),top,'hips',.004,.006,(0,0,m*18))
            s.path([(m*.05,-.07,1.565),(m*.075,-.12,1.5),(m*.04,-.145,1.43)],.018,.01,'ffffff','spine',.004)
        for i in range(4): s.ell((0,-.137*b-(.004 if i in(1,2) else 0),1.34-i*.075),(.011,.008,.011),trim,'spine',.002)
        s.box((.125*b,-.152*b,1.385),(.034,.008,.016),GOLD,'spine',.003,.004,(0,0,20)); s.cone((.115*b,-.15*b,1.4),(.11*b,-.145*b,1.43),.013,.004,GOLD,'spine',.004); s.cone((.137*b,-.148*b,1.4),(.145*b,-.14*b,1.435),.013,.004,GOLD,'spine',.004)
        s.torus((0,0,1.0),.15*b,.017,'fbfaf6','hips',.004,sy=.76); s.ell((0,-.12*b,1.0),(.035,.012,.026),GOLD,'hips',.003)
        s.path([(.0,-.15*b,1.2),(.05,-.157*b,1.17),(.1,-.15*b,1.21)],.006,.006,GOLD,'spine',.002)
    if style in('hoodie','jacket','shirt','police'):
        if style=='hoodie':
            s.torus((0,.03,1.525),.105,.04,top,'spine',.02,(18,0,0)); s.box((0,-.13*b-belly,1.1),(.11,.02,.05),top,'spine',.015,.02)
            for m in(1,-1): s.cone((m*.035,-.115,1.5),(m*.04,-.145*b,1.36),.007,.007,'f4f4f4','spine',.002)
            # little crown badge
            for dx,h in((-.02,.02),(0,.028),(.02,.02)): s.cone((.09+dx,-.136*b,1.33),(.09+dx,-.134*b,1.33+h),.008,.003,'ffffff','spine',.002)
            s.box((.09,-.136*b,1.322),(.028,.008,.007),'ffffff','spine',.002,.003)
        else:
            for m in(1,-1): s.path([(m*.02,.08,1.56),(m*.085,.0,1.55),(m*.05,-.105,1.5)],.02,.016,top,'spine',.006)
            s.box((0,-.132*b,1.27),(.008,.012,.2),shirt if style!='police' else top,'spine',.003,.006)
            for i in range(4): s.ell((0,-.143*b,1.42-i*.08),(.009,.007,.009),'f0f0f0' if style!='police' else 'c9ced6','spine',.002)
        s.torus((0,0,1.02),.158*b,.02,'2a1d14' if style!='police' else '0c0d10','hips',.005,sy=.78)
        s.box((0,-.13*b,1.02),(.026,.012,.02),GOLD if style!='police' else 'd8dce2','hips',.003,.005)
        if style=='police':
            s.ell((.1,-.135*b,1.36),(.024,.012,.03),'f2c230','spine',.003)
            for m in(1,-1): s.box((m*.1,-.128*b,1.33 if m<0 else 1.27),(.04,.012,.032),'16234a','spine',.004,.006); s.box((m*.2*b,0,1.535),(.05,.04,.008),'f2c230','spine',.004,.004); s.box((m*.16*b,-.03,1.0),(.03,.045,.045),'0c0d10','hips',.004,.01)
    # arms
    for m,A,F in((1,'armL','foreL'),(-1,'armR','foreR')):
        x=.235*b
        s.ell((m*x,0,1.435),(.088*b,.09*b,.085*b),top,A,.05); s.cone((m*(x+.005),0,1.42),(m*(x+.08),0,1.2),.074*b,.06*b,top,A,.03)
        half=short or style=='saree'
        s.cone((m*(x+.08),0,1.2),(m*(x+.11),-.03,.985),.06*b if not half else .05*b,.047*b if not half else .04,top if not half else skin,F,.02)
        if half: s.torus((m*(x+.065),0,1.24),.055*b,.015,GOLD if style=='saree' else top,A,.008)
        else: s.torus((m*(x+.112),-.032,.975),.042,.012,'ffffff' if style=='suit' else top,F,.006)
        hx=m*(x+.115)
        s.ell((hx,-.045,.9),(.038,.05,.055),skin,F,.015)
        for i in range(4): s.cone((hx+m*.012,-.082+i*.024,.875),(hx+m*.0,-.085+i*.024,.825),.0155,.013,skin,F,.007)
        s.cone((hx-m*.01,-.085,.91),(hx-m*.02,-.115,.868),.016,.013,skin,F,.008)
    if gold:
        x=.235*b+.113
        s.torus((x,-.035,.955),.046,.012,GOLD,'foreL',.003); s.ell((x+.045,-.045,.955),(.014,.026,.026),GOLD,'foreL',.003); s.ell((x+.055,-.045,.955),(.007,.018,.018),'1c1c22','foreL',.002)
        n=22
        for i in range(n):
            a=math.pi*(i/(n-1))*1.0; w=.1; s.ell((math.cos(a)*w,-.075-math.sin(a)*.085*b-belly*.4,1.515-math.sin(a)*.125),(.0145,.0145,.0145),GOLD,'spine',.004)
    if tail:
        c,t,l=tail; s.path([(0,.12,.98),(0,.27,.82),(0,.36,.6),(0,.42,.42),(0,.5,.3)],.03*l,.018*l,c,'tail',.02)
        if t: s.cone((0,.5,.31),(0,.62,.17),.05,.012,t,'tail',.02)
def head_at(s,sc,z=1.72,y=-.02): s.off=V(0,y,z); s.sc=sc
def shades(s,y,z=.03,w=.062,gold=True,x=.066,side=.15):
    for m in(1,-1):
        s.ell((m*x,y,z),(w,.02,w*.8),BLK,k=.002,rot=(0,m*8,-m*14)); s.cone((m*(x+w*.8),y+.01,z+.02),(m*side,y+.15,z+.03),.007,.007,GOLD if gold else BLK,k=.002)
    s.cone((-.03,y-.012,z+.018),(.03,y-.012,z+.018),.007,.007,GOLD if gold else BLK,k=.002); s.cone((-.11,y-.002,z+.042),(.11,y-.002,z+.042),.005,.005,GOLD if gold else BLK,k=.002)
def eyes(s,y,z=.03,x=.066,iris='d99a1e',r=.026,brow=None,lid=None):
    for m in(1,-1):
        s.ell((m*x,y,z),(r*1.15,r*.8,r),'fdfdf8',k=.004); s.ell((m*(x-.002),y-r*.55,z),(r*.62,r*.4,r*.68),iris,k=.001); s.ell((m*(x-.002),y-r*.85,z),(r*.33,r*.25,r*.38),'0a0a0a',k=.001)
        s.path([(m*(x-r*1.3),y-.006,z+r*.55),(m*x,y-r*.55,z+r*1.05),(m*(x+r*1.4),y+.012,z+r*.7)],.007,.007,lid or '2a2320',k=.003)
        if brow: s.path([(m*(x-.03),y-.012,z+.052),(m*(x+.035),y,z+.062)],.012,.008,brow,k=.006)
def ears(s,kind,c,inner='d9a59a',x=.12,z=.12,y=.02,L=.1):
    if kind=='round': s.ell((x,y,z),(.052,.028,.055),c,k=.02,mir=True); s.ell((x*1.02,y-.022,z),(.032,.014,.035),inner,k=.006,mir=True)
    if kind=='point': s.cone((x*.8,y,z*.85),(x*1.05,y,z+L),.05,.009,c,k=.02,mir=True); s.cone((x*.82,y-.03,z*.95),(x*1.03,y-.012,z+L*.7),.026,.005,inner,k=.004,mir=True)
    if kind=='side': s.ell((x+.06,y,z-.03),(.085,.022,.038),c,k=.02,rot=(0,-20,0),mir=True); s.ell((x+.065,y-.018,z-.032),(.06,.01,.022),inner,k=.004,rot=(0,-20,0),mir=True)
    if kind=='long': s.ell((x*.55,y,z+L*.9),(.035,.02,L),c,k=.015,rot=(0,12,0),mir=True); s.ell((x*.56,y-.016,z+L*.92),(.02,.01,L*.8),inner,k=.004,rot=(0,12,0),mir=True)
def nose_mouth(s,y,z,w=.03,c='6b4038',mz=.045,mw=.05,smile=.012,mc='2b1614'):
    s.ell((0,y,z),(w,.02,w*.62),c,k=.004); s.cone((0,y+.002,z-.015),(0,y+.008,z-mz),.004,.004,mc,k=.001)
    s.path([(-mw,y+.045,z-mz+smile),(-mw*.5,y+.012,z-mz-.004),(0,y+.006,z-mz+.004),(mw*.5,y+.012,z-mz-.004),(mw,y+.045,z-mz+smile)],.0055,.0055,mc,k=.001)
def cat(s,c,c2,nose='7a4a42',earc=None,inner='d8aaa0',mw=1.):
    s.ell((0,.02,.02),(.145,.155,.145),c,k=.03); s.ell((0,-.075,.055),(.085,.07,.08),c,k=.04)
    s.cone((0,-.1,.03),(0,-.185,-.012),.05,.042,c,k=.035)
    s.ell((.036*mw,-.165,-.045),(.05,.05,.04),c2,k=.02,mir=True); s.ell((0,-.14,-.09),(.05,.055,.032),c2,k=.02)
    s.ell((.1,-.04,-.03),(.06,.07,.07),c,k=.03,mir=True)
    nose_mouth(s,-.212,-.012,.03,nose); ears(s,'round',earc or c,inner)
    for m in(1,-1):
        for i in range(3): s.ell((m*(.045+i*.012),-.21+i*.008,-.04-.008*(i%2)),(.004,.004,.004),'4a3a34',k=.001)
def mane(s,c,c2,L=.2,layers=4,n=17,seed=3,thick=.05,down=.5,back=.1):
    """locks that leave the face ring, sweep back and fall under their own weight"""
    r=np.random.RandomState(seed); A=np.array(hexc(c)); Z=np.array(hexc(c2))
    for l in range(layers):
        for i in range(n):
            a=2*math.pi*(i+.5*(l%2)+r.uniform(-.25,.25))/n; ca,sa=math.sin(a),math.cos(a)
            y0=-.055+l*.05; R=.12+.01*l; ln=L*r.uniform(.85,1.2)*(1+.45*max(0,-sa)); g=ln*(.55+.35*abs(ca))
            pts=[(ca*R,y0+.02,sa*R+.01),(ca*(R+ln*.42),y0+.03+back*.3,sa*(R+ln*.36)+.02),(ca*(R+ln*.62),y0+.06+back*.8,sa*(R+ln*.5)-g*.32),(ca*(R+ln*.58),y0+.09+back*1.2,sa*(R+ln*.42)-g*.85)]
            k=r.uniform(0,1); rad=[thick,thick*1.02,thick*.72,thick*.16]
            for q in range(3): s.cone(pts[q],pts[q+1],rad[q],rad[q+1],tuple(A*(1-k*(.4+.3*q))+Z*k*(.4+.3*q)),k=.01)
    m2=tuple(A*.7+Z*.3); s.ell((0,.13,.01),(.185,.2,.215),m2,k=.03)
    # back of the mane: overlapping locks combed down from the crown
    for row in range(6):
        for i in range(13):
            a=(i-6+.5*(row%2)+r.uniform(-.3,.3))*.27; z0=.21-row*.062+r.uniform(-.02,.02); R=.17+.02*min(row,3); px=math.sin(a)*R; py=.12+math.cos(a)*R*1.02; ln=L*r.uniform(1.1,1.7)+.05; k=r.uniform(0,.6); px+=r.uniform(-.015,.015); th=thick*.78
            col=tuple(A*(1-k*.6)+Z*k*.6); col2=tuple(A*(1-k)+Z*k)
            s.cone((px*.8,py*.88,z0),(px*1.12,py*1.1+.01,z0-ln*.45),th*.9,th,col,k=.006); s.cone((px*1.12,py*1.1+.01,z0-ln*.45),(px*1.1,py*1.08,z0-ln*1.05),th,th*.12,col2,k=.006)
    for w in range(2):
        for i in range(7):
            x=(i-3)*.026; s.path([(x,-.115+.03*w,-.09),(x*1.4,-.135+abs(x)*.7+.03*w,-.16-.02*w),(x*1.25,-.12+abs(x)*.6+.03*w,-.23-.02*(3-abs(i-3))-.05*w)],.03,.006,c if (i+w)%2 else c2,k=.008)
def hat(s,z=.16,y=0,c='17244a',w=1.):
    s.cone((0,y+.02,z-.01),(0,y+.02,z+.02),.115*w,.12*w,'0e1630',k=.004); s.ell((0,y+.015,z+.055),(.165*w,.17*w,.04),c,k=.01)
    s.ell((0,y-.12*w,z-.005),(.1*w,.075*w,.012),'08080c',k=.004,rot=(-14,0,0)); s.ell((0,y-.135*w,z+.045),(.026,.014,.03),'f2c230',k=.003)
def cap(s,z=.15,y=0,c='c22a22',w=1.):
    s.ell((0,y+.02,z),(.13*w,.14*w,.075),c,k=.01); s.ell((0,y-.13*w,z-.015),(.085*w,.08*w,.012),c,k=.006)
def snout(s,c,c2,L=.17,w0=.085,w1=.055,dz=-.05,skull=(.125,.14,.135),nose='2a2220',nw=.028,smile=.012,muz=None):
    s.ell((0,.02,.03),skull,c,k=.03); s.cone((0,-.06,.0),(0,-.06-L,dz),w0,w1,muz or c,k=.04)
    s.cone((0,-.05,-.045),(0,-.05-L*.95,dz-.03),w0*.8,w1*.75,c2,k=.02)
    nose_mouth(s,-.06-L-w1*.85,dz+.014,nw,nose,mz=w1*.95,mw=w1*1.1,smile=smile)
def horns(s,pts,r0,r1,c='d8c8a0'): s.path(pts,r0,r1,c,k=.004,mir=True)
# ---------- tints ----------
def near(C,h,t=.22): return np.linalg.norm(C-np.array(hexc(h)),axis=1)<t
def stripes(h,dark='15110f',f=52,skin=None):
    def g(P,C):
        m=near(C,h); v=np.sin(P[:,2]*f+np.abs(P[:,0])*26+np.sin(P[:,1]*30)*1.2)>.45; C=C.copy(); C[m&v]=hexc(dark); return C
    return g
def spots(h,dark='241a12',d=.034,seed=1,ring=True,inv=False):
    def g(P,C):
        m=near(C,h); cell=np.floor(P/d); best=np.full(len(P),9.)
        for i in(-1,0,1):
            for j in(-1,0,1):
                for k in(-1,0,1):
                    q=cell+V(i,j,k); rnd=np.modf(np.abs(np.sin(q@V(127.1,311.7,74.7)+seed)*43758.5))[0]; r2=np.modf(rnd*91.7)[0]; r3=np.modf(rnd*57.3)[0]
                    best=np.minimum(best,np.linalg.norm(P/d-q-np.c_[rnd,r2,r3],axis=1))
        C=C.copy(); C[m&(best>.55 if inv else best<.42)]=hexc(dark); return C
    return g
# ---------- heads ----------
def H_sheru(s,glasses=True,L=.23,sc=1.14):
    head_at(s,sc,1.755); mane(s,'faf3e6','c9b79c',L*.92,6,21,3,.043); cat(s,'f6efe4','fffaf2','8a5a52',inner='dcb9ae')
    eyes(s,-.115,.045,.062)
    if glasses: shades(s,-.142,.043,.06)
def H_cub(s):
    head_at(s,1.35,1.7); mane(s,'fdf6ea','dfcbb0',.12,4,14,5,.05); cat(s,'fbf2e4','fffaf4','b06a60',inner='e8b8ac'); ears(s,'round','fbf2e4','e8b8ac',.15,.15); eyes(s,-.112,.04,.066,'7a4a1e',.036)
def H_lioness(s,old=False):
    head_at(s,1.08,1.72); c='e6cba4' if not old else 'c9a87c'; cat(s,c,'fbf0de','8a4f45'); eyes(s,-.112,.045,.06,'8a5a1e',.027)
    s.ell((0,-.14,.105),(.009,.006,.012),'b0201c',k=.002)
    if old:
        h='a7a4a4'
        for i in range(9): a=-1.35+i*.3375; s.path([(math.sin(a)*.05,-.09,.14),(math.sin(a)*.13,.0,.165-abs(a)*.03),(math.sin(a)*.09,.13,.13)],.035,.03,h,k=.008)
        s.ell((0,.15,.17),(.09,.08,.08),h,k=.015); s.ell((0,.06,.0),(.14,.13,.15),h,k=.02)
        for i in range(5): s.ell((.12-.012*i,.09+.03*i,.12+.02*i),(.024,.018,.024),'fffdf4',k=.004)
        for m in(1,-1): s.torus((m*.062,-.155,.035),.04,.004,GOLD,rot=(90,0,0),k=.001); s.cone((m*.1,-.15,.04),(m*.15,.0,.05),.004,.004,GOLD,k=.001)
        s.cone((-.02,-.16,.04),(.02,-.16,.04),.004,.004,GOLD,k=.001)
    else:
        cl='f0d9a8'
        s.custom(lambda P:np.maximum(np.abs(np.linalg.norm((P-V(0,.03,1.76))/V(.215,.225,.25),axis=1)-1)*.21-.014,np.maximum(-(P[:,1]+.055-(1.76-P[:,2])*.05),1.42-P[:,2])),(-.3,-.12,1.4),(.3,.35,2.1),cl,k=.01)
        s.torus((0,-.055,.03),.19,.012,GOLD,rot=(84,0,0),k=.004,sy=1.12)
        s.ell((0,-.12,.135),(.016,.01,.022),'c02828',k=.003)
    s.ell((.135,-.03,-.06),(.02,.014,.036),GOLD,k=.003,mir=True); s.ell((.135,-.03,-.1),(.014,.014,.014),'c02828',k=.003,mir=True)
def H_goldlion(s): head_at(s,1.12,1.74); mane(s,'c9701c','7e3a10',.2,4,17,7); cat(s,'e09a48','fbe6c8'); eyes(s,-.11); shades(s,-.142,.043,.06,False)
def H_tiger(s): head_at(s,1.14,1.72); cat(s,'ec8426','fff4e4','8a4a42'); s.ell((.13,.0,-.04),(.06,.08,.09),'fff4e4',k=.02,mir=True); shades(s,-.142,.043,.06,False)
def H_leopard(s): head_at(s,1.08,1.72); cat(s,'e8b45c','fff0d6'); shades(s,-.142,.043,.06,False)
def H_panther(s): head_at(s,1.08,1.72); cat(s,'2b2a33','3b3a46','15141a',inner='55454c'); eyes(s,-.112,.045,.06,'f2d21e',.027,lid='0d0d10')
def H_elephant(s):
    head_at(s,1.2,1.74); g='8f8b8c'; s.ell((0,.02,.03),(.17,.17,.17),g,k=.04); s.ell((.055,-.02,.12),(.09,.1,.07),g,k=.04,mir=True)
    s.path([(0,-.12,.0),(0,-.21,-.06),(0,-.25,-.17),(0,-.24,-.28),(0,-.26,-.36),(0,-.31,-.4)],.075,.032,g,k=.03)
    for i in range(7): s.torus((0,-.235-.004*i,-.1-.035*i),.05-.0035*i,.006,'7d797b',k=.006)
    s.ell((.25,.06,.02),(.16,.03,.19),g,k=.03,rot=(0,-12,-22),mir=True); s.ell((.25,.035,.02),(.12,.014,.145),'b49a98',k=.01,rot=(0,-12,-22),mir=True)
    horns(s,[(.07,-.15,-.08),(.095,-.23,-.13),(.1,-.32,-.11)],.024,.008,'f7efdc'); s.ell((0,-.12,-.12),(.055,.06,.04),g,k=.02); shades(s,-.155,.05,.058,False,.075,.17)
def H_bear(s): head_at(s,1.16,1.72); snout(s,'70401f','a5703f',.09,.085,.06,-.03,(.16,.155,.15),nw=.034); ears(s,'round','70401f','a5703f',.125,.135); s.ell((.1,-.0,-.05),(.09,.09,.09),'70401f',k=.03,mir=True); shades(s,-.128,.045,.06,False)
def H_zebra(s): head_at(s,1.08,1.76); snout(s,'f6f4ee','2a2628',.2,.09,.066,-.1,nose='1a1718',muz='f6f4ee'); s.ell((0,-.25,-.1),(.066,.05,.055),'2a2628',k=.01); ears(s,'point','f6f4ee','3a3336',.1,.13,.02,.1); [s.cone((0,-.04+i*.045,.15-.012*i*i*.3),(0,-.05+i*.055,.25-.012*i*i*.5),.026,.012,'1a1718',k=.01) for i in range(6)]; shades(s,-.125,.05,.056,False)
def H_donkey(s): head_at(s,1.08,1.76); snout(s,'8a6a50','efe6d8',.2,.088,.07,-.1,nose='4a3a34',muz='8a6a50'); s.ell((0,-.24,-.095),(.075,.06,.062),'efe6d8',k=.015); ears(s,'long','8a6a50','d8a898',.13,.14,.02,.14); s.cone((0,-.03,.15),(0,-.07,.22),.035,.01,'3a2a20',k=.01); s.box((0,-.285,-.135),(.035,.014,.012),'fdfdf4',k=.002,r=.004); shades(s,-.125,.05,.056,False)
def H_giraffe(s): s.cone((0,.0,1.5),(0,.0,2.12),.085,.07,'eab765','head',.03); head_at(s,.98,2.2); snout(s,'eab765','f8e6c0',.17,.082,.058,-.07,nose='6b4a30'); ears(s,'side','eab765',x=.09,z=.12); horns(s,[(.045,.0,.14),(.05,.01,.22)],.014,.014,'eab765'); s.ell((.05,.01,.23),(.024,.024,.024),'5a3418',k=.006,mir=True); shades(s,-.12,.05,.056,False); cap(s,.13,.01,'c22a22',.8)
def H_rhino(s): head_at(s,1.18,1.73); g='8b8a90'; snout(s,g,g,.18,.105,.082,-.06,(.15,.16,.145),nose='6a686e',nw=.02); s.cone((0,-.24,.02),(0,-.31,.17),.045,.006,'cfc6b4',k=.012); s.cone((0,-.16,.04),(0,-.18,.12),.03,.006,'cfc6b4',k=.012); ears(s,'point',g,'b39a98',.11,.12,.05,.06); shades(s,-.14,.055,.056,False,.07)
def H_wolf(s): head_at(s,1.1,1.72); snout(s,'6f7178','e6e4e0',.15,.075,.044,-.04,(.125,.135,.13)); ears(s,'point','6f7178','3a3a40',.1,.11,.02,.11); [s.cone((m*.1,.02,-.01-.035*i),(m*(.2-.01*i),.05,-.04-.05*i),.05,.006,'8d8f96' if i%2 else 'c9c8c6',k=.012) for m in(1,-1) for i in range(5)]; shades(s,-.118,.045,.056,False)
def H_fox(s): head_at(s,1.06,1.72); snout(s,'e2661c','fff6ea',.15,.072,.036,-.045,(.12,.13,.125)); ears(s,'point','e2661c','2a1a14',.1,.11,.02,.13); [s.cone((m*.09,.0,-.03),(m*.19,.03,-.08-.02*i),.05,.006,'fff6ea',k=.012) for m in(1,-1) for i in range(2)]; shades(s,-.115,.045,.056,False)
def H_croc(s):
    head_at(s,1.15,1.7); g='5f7f3c'; s.ell((0,.03,.02),(.13,.16,.11),g,k=.03); s.cone((0,-.05,.01),(0,-.42,-.01),.09,.055,g,k=.03); s.cone((0,-.03,-.06),(0,-.4,-.105),.075,.045,'dcd9a0',k=.012); s.cone((0,-.1,-.045),(0,-.4,-.058),.05,.032,'a83a34',k=.004)
    for m in(1,-1):
        for i in range(8): s.cone((m*(.075-.004*i),-.12-.038*i,-.035),(m*(.078-.004*i),-.12-.038*i,-.072),.011,.002,'fffdf0',k=.002)
    s.ell((.06,-.03,.1),(.045,.05,.04),g,k=.02,mir=True); s.ell((.025,-.43,.03),(.02,.022,.016),'48632c',k=.01,mir=True)
    for i in range(6): s.cone((0,.02+.03*i,.12-.02*i),(0,.04+.03*i,.17-.02*i),.025,.004,'48632c',k=.01)
    shades(s,-.1,.09,.052,False,.062)
def H_hippo(s): head_at(s,1.2,1.71); g='8d6f7c'; s.ell((0,.03,.04),(.14,.15,.13),g,k=.04); s.ell((0,-.18,-.055),(.145,.13,.1),g,k=.05); s.ell((.045,-.275,.02),(.03,.03,.025),g,k=.012,mir=True); s.ell((.045,-.303,.022),(.012,.008,.01),'4a3440',k=.002,mir=True); s.path([(-.12,-.22,-.075),(-.06,-.3,-.09),(.06,-.3,-.09),(.12,-.22,-.075)],.006,.006,'4a3440',k=.002); ears(s,'round',g,'c9a0a8',.1,.16); shades(s,-.11,.075,.056,False)
def H_rabbit(s): head_at(s,1.1,1.7); snout(s,'faf7f4','ffffff',.06,.075,.05,-.04,(.12,.125,.125),nose='e08a90',nw=.02); ears(s,'long','faf7f4','f0b0b0',.12,.12,.02,.17); s.box((0,-.158,-.095),(.018,.008,.018),'ffffff',k=.002,r=.004); shades(s,-.118,.04,.054,False)
def H_cat(s): head_at(s,1.08,1.7); cat(s,'b8642c','f4d8b4'); ears(s,'point','b8642c','e8b0a0',.095,.11,.02,.09); shades(s,-.142,.043,.056,False)
def H_bull(s): head_at(s,1.15,1.73); snout(s,'9a5228','f0e2d0',.15,.1,.078,-.07,(.14,.15,.14),nose='6a3a30',nw=.036); s.box((0,-.09,.08),(.035,.09,.07),'f0e2d0',k=.02,r=.03); ears(s,'side','9a5228',x=.12,z=.09); horns(s,[(.1,.02,.13),(.2,.02,.15),(.26,.0,.25),(.24,-.02,.31)],.035,.006,'e8dcc0'); s.torus((0,-.285,-.085),.026,.006,GOLD,rot=(80,0,0),k=.001); shades(s,-.135,.05,.056,False)
def H_goat(s): head_at(s,1.04,1.74); snout(s,'efe4d4','fbf6ee',.15,.072,.046,-.065,(.11,.13,.125),nose='b08078'); ears(s,'side','efe4d4',x=.09,z=.08); horns(s,[(.05,.02,.13),(.07,.06,.24),(.09,.13,.31)],.026,.007,'a08a68'); s.cone((0,-.17,-.12),(0,-.17,-.25),.03,.004,'efe4d4',k=.01); shades(s,-.115,.05,.054,False)
def H_ram(s): head_at(s,1.08,1.72); snout(s,'f2ece2','fbf8f2',.13,.076,.05,-.055,(.12,.13,.125),nose='c09088'); a=[(.09+.0,.02,.12),(.18,.06,.16),(.25,.08,.08),(.24,.03,-.03),(.17,-.05,-.06),(.14,-.09,.0)]; horns(s,a,.05,.012,'b98a50'); r=np.random.RandomState(2); [s.ell(tuple(V(r.uniform(-.1,.1),r.uniform(-.02,.14),r.uniform(.08,.16))),(.045,)*3,'fffaf0',k=.01) for _ in range(16)]; shades(s,-.115,.045,.054,False)
def H_monkey(s): head_at(s,1.12,1.7); c='3a2318'; f='dca47c'; s.ell((0,.03,.04),(.14,.145,.145),c,k=.03); s.ell((.05,-.085,.04),(.065,.05,.065),f,k=.015,mir=True); s.ell((0,-.11,-.055),(.09,.075,.065),f,k=.03); s.ell((.16,.01,.02),(.055,.022,.065),f,k=.015,mir=True); nose_mouth(s,-.178,-.02,.02,'8a5a44',.05,.065,.022); s.box((0,-.178,-.07),(.04,.01,.01),'ffffff',k=.002,r=.004); s.cone((0,-.02,.17),(0,-.07,.24),.04,.006,c,k=.012); shades(s,-.142,.045,.056,False)
def H_peacock(s): head_at(s,1.,1.8); c='1a4fb8'; s.cone((0,.0,-.3),(0,.01,-.02),.075,.07,c,k=.03); s.ell((0,.0,.02),(.095,.105,.095),c,k=.03); s.cone((0,-.09,.005),(0,-.21,-.03),.036,.006,'e8c04a',k=.006); s.ell((.05,-.06,.03),(.045,.04,.03),'fbfbf6',k=.004,mir=True); shades(s,-.095,.035,.046,False,.05,.1); [ (s.cone((0,.02,.1),(math.sin(a)*.09,.05,.12+math.cos(a)*.12),.006,.005,'1a8a7a',k=.003),s.ell((math.sin(a)*.095,.05,.125+math.cos(a)*.13),(.018,.01,.022),'20a890',k=.003)) for a in(-.7,-.35,0,.35,.7)]
def H_rooster(s): head_at(s,1.04,1.74); c='e88a1c'; s.cone((0,.01,-.24),(0,.01,-.02),.12,.09,c,k=.03); s.ell((0,.0,.02),(.1,.11,.1),'f0a030',k=.03); s.cone((0,-.09,.0),(0,-.19,-.025),.038,.006,'f6cf4a',k=.006); [s.ell((0,-.07+.045*i,.13+(.02 if i in(1,2) else 0)),(.018,.03,.045),'d2201c',k=.01) for i in range(4)]; s.ell((.022,-.11,-.07),(.02,.018,.045),'d2201c',k=.008,mir=True); shades(s,-.1,.035,.048,False,.052,.1)
def H_deer(s): head_at(s,1.05,1.76); snout(s,'b57a44','f6e8d4',.15,.07,.042,-.06,(.115,.13,.125)); ears(s,'side','b57a44',x=.1,z=.11); horns(s,[(.05,.02,.13),(.11,.05,.24),(.17,.03,.36)],.016,.007,'8a6238'); horns(s,[(.11,.05,.24),(.08,-.03,.33)],.011,.005,'8a6238'); horns(s,[(.14,.04,.3),(.23,.0,.36)],.011,.005,'8a6238'); eyes(s,-.108,.045,.062,'3a2214',.026)
def H_snake(s,c='6f9c3c',c2='f0e2a0',hood=False,girl=False,mad=False):
    s.path([(0,.0,1.5),(0,.03,1.65),(0,.0,1.82)],.085,.075,c,'head',.03); s.path([(0,-.05,1.46),(0,-.035,1.63),(0,-.06,1.8)],.055,.05,c2,'head',.008)
    head_at(s,1.12,1.92); s.ell((0,.0,.01),(.115,.13,.085),c,k=.03); s.ell((0,-.12,-.02),(.095,.11,.05),c,k=.04); s.ell((0,-.11,-.045),(.085,.105,.032),c2,k=.01)
    s.path([(-.09,-.1,-.03),(-.055,-.2,-.035),(0,-.232,-.032),(.055,-.2,-.035),(.09,-.1,-.03)],.0055,.0055,'2a3a18',k=.001)
    s.cone((0,-.22,-.035),(0,-.29,-.05),.007,.006,'e03a4a',k=.001); s.cone((.0,-.29,-.05),(.018,-.325,-.05),.005,.003,'e03a4a',k=.001,mir=True); s.ell((.025,-.215,.012),(.006,.006,.005),'2a3a18',k=.001,mir=True)
    eyes(s,-.075,.075,.06,'d8b020',.042,lid='4a6a28')
    if hood: s.ell((0,.05,-.13),(.24,.03,.24),'4a3a24',k=.03); s.ell((0,.02,-.14),(.13,.02,.2),'dcc070',k=.01)
    if girl:
        s.ell((.0,.03,.1),(.13,.12,.06),'c83a6a',k=.01); s.ell((.07,.0,.16),(.05,.025,.035),'f05a8a',k=.006,mir=True); s.ell((0,.0,.155),(.02,.02,.02),GOLD,k=.004)
def H_panda(s): head_at(s,1.17,1.71); snout(s,'f6f3ec','fdfbf6',.08,.082,.058,-.035,(.155,.15,.15),nose='1c1a1c',nw=.03); ears(s,'round','1c1a1e','2c2a2e',.125,.135); s.ell((.062,-.115,.03),(.045,.03,.05),'1c1a1e',k=.012,rot=(0,0,0),mir=True); eyes(s,-.128,.036,.06,'5a3a1a',.024)
def H_gorilla(s):
    head_at(s,1.2,1.71); c='26262b'; f='4a4850'; s.ell((0,.04,.05),(.14,.15,.15),c,k=.03); s.ell((0,.06,.13),(.085,.1,.075),c,k=.05); s.ell((0,-.1,.075),(.115,.045,.03),f,k=.02); s.ell((0,-.115,-.06),(.1,.075,.07),f,k=.03); s.ell((.028,-.175,-.03),(.026,.02,.018),'333238',k=.01,mir=True); s.ell((.15,.02,.02),(.02,.03,.04),f,k=.01,mir=True)
    s.path([(-.055,-.168,-.085),(0,-.185,-.092),(.055,-.168,-.085)],.005,.005,'141216',k=.001); eyes(s,-.128,.035,.05,'a8642a',.021)
def H_camel(s): s.cone((0,.05,1.48),(0,.0,1.76),.092,.08,'c99a5e','head',.03); head_at(s,1.08,1.84); snout(s,'c99a5e','e6c896',.24,.076,.062,-.06,(.105,.13,.115),nose='6b4630'); ears(s,'side','c99a5e',x=.085,z=.1); s.ell((0,.02,.115),(.1,.11,.05),'8a5a2c',k=.03); s.ell((0,-.2,-.09),(.05,.06,.035),'e6c896',k=.02); eyes(s,-.09,.045,.08,'3a2212',.024)
def H_koala(s): head_at(s,1.12,1.69); snout(s,'9aa0a8','e6e6e6',.05,.075,.055,-.04,(.14,.14,.14),nose='26242a',nw=.02); s.ell((0,-.168,.0),(.03,.028,.05),'26242a',k=.006); ears(s,'round','9aa0a8','f0e6e6',.165,.09,.02,.13); s.ell((.17,.0,.09),(.06,.035,.065),'b4b9c0',k=.02,mir=True); eyes(s,-.122,.04,.068,'3a2414',.022)
def H_parrot(s):
    head_at(s,1.05,1.75); c='1f9a4a'; s.cone((0,.01,-.24),(0,.01,-.02),.12,.1,c,k=.03); s.ell((0,.0,.02),(.115,.125,.115),c,k=.03); s.ell((0,-.05,.085),(.085,.07,.045),'e8b820',k=.02); s.ell((.07,-.07,.02),(.045,.035,.045),'f6f2ea',k=.012,mir=True)
    s.path([(0,-.09,.04),(0,-.185,.03),(0,-.215,-.03),(0,-.19,-.075)],.048,.008,'d8342a',k=.01); s.cone((0,-.09,-.03),(0,-.15,-.055),.034,.012,'b02a22',k=.008); [s.cone((0,.03+i*.03,.12),(0,.1+i*.045,.25-i*.03),.024,.006,'e8b820' if i%2 else 'd8342a',k=.01) for i in range(3)]; eyes(s,-.098,.03,.075,'2a1a10',.02)
def H_buffalo(s): head_at(s,1.2,1.72); g='3a3230'; snout(s,g,'6a5c58',.16,.105,.085,-.075,(.15,.155,.15),nose='1a1718',nw=.034); ears(s,'side',g,x=.13,z=.06); s.ell((0,-.05,.13),(.13,.08,.05),'8a7a68',k=.03); horns(s,[(.09,-.02,.14),(.22,.02,.1),(.31,.03,.17),(.29,.03,.28)],.045,.01,'8a7a68'); shades(s,-.135,.045,.062,False)
def H_hyena(s): head_at(s,1.08,1.72); snout(s,'b08a5a','5a4636',.14,.08,.052,-.05,(.13,.135,.13)); ears(s,'round','8a6a44','4a382c',.115,.135); [s.cone((0,.0+i*.045,.13-i*.012),(0,.045+i*.055,.23-i*.03),.034,.008,'3a2c22',k=.015) for i in range(5)]; eyes(s,-.108,.045,.06,'c88a20',.024)
def H_tigress(s): head_at(s,1.08,1.72); cat(s,'ee9034','fff4e4','8a4a42'); s.ell((.13,.0,-.04),(.05,.07,.08),'fff4e4',k=.02,mir=True); eyes(s,-.112,.045,.06,'3a9a4a',.027); s.ell((0,-.138,.085),(.009,.006,.009),'c01a2a',k=.001); s.ell((.145,-.02,-.075),(.012,.012,.03),GOLD,k=.003,mir=True); s.ell((.1,.03,.13),(.05,.03,.045),'f6f2ea',k=.01)
def pol(h,z=.16,y=0,w=1.):
    def f(s): h(s); hat(s,z,y,w=w)
    return f
def capped(h,**k):
    def f(s): h(s); cap(s,**k)
    return f
N='1c2c5c'
P_=dict(top=N,legs='141f42',style='police',shoe='101014',gold=False)
S=1.0
CH={ # name:(head fn, body kwargs, scale, tint, tris)
'sheru':(H_sheru,dict(skin='f1e8db',style='suit',bulk=1.12,tail=('f1e8db','fbf5ea',1)),1.06,None,30000),
'cub':(H_cub,dict(skin='f8eede',style='suit',bulk=1.0,tail=('f8eede','fdf6ea',1)),.6,None,9000),
'lioness':(lambda s:H_lioness(s),dict(top='f3dcae',legs='f3dcae',skin='e6cba4',style='saree',shoe='e8b02c',bulk=.95),.98,None,10000),
'elder':(lambda s:H_lioness(s,True),dict(top='f4ecdc',legs='f4ecdc',skin='c9a87c',style='saree',shoe='e8b02c',bulk=1.05),.92,None,10000),
'goldlion':(H_goldlion,dict(top='1b1b1f',skin='dc9444',style='hoodie',tail=('dc9444','7e3a10',1),bulk=1.1),1,None,7000),
'tiger':(H_tiger,dict(top='b81f24',legs='26262b',skin='ec8426',style='hoodie',bulk=1.1,tail=('ec8426',None,1)),1,stripes('ec8426'),6000),
'leopard':(H_leopard,dict(top='4a78a8',legs='2a3a5a',skin='e8b45c',style='jacket',shirt='1a1a1e',tail=('e8b45c',None,1)),.98,spots('e8b45c'),6500),
'elephant':(H_elephant,dict(top='b8a480',legs='2c2c30',skin='8f8b8c',style='jacket',bulk=1.3,belly=.05,shirt='1a1a1e'),1.14,None,6500),
'bear':(H_bear,dict(top='1e6a48',legs='2a2a30',skin='70401f',style='hoodie',bulk=1.28,belly=.05),1.08,None,6000),
'zebra':(H_zebra,dict(top='1a1a1e',legs='26262b',skin='f6f4ee',style='jacket',shirt='f0f0f0'),1.02,stripes('f6f4ee',f=60),6500),
'donkey':(H_donkey,dict(top='c8a058',legs='3a4a6a',skin='8a6a50',style='shirt',shirt='1a1a1e'),1,None,6000),
'giraffe':(H_giraffe,dict(top='1f2026',legs='2a3a5a',skin='eab765',style='jacket',bulk=.95),1.1,spots('eab765','9a5a24',.07,inv=False),6500),
'rhino':(H_rhino,dict(top='eceae6',legs='3a5a86',skin='8b8a90',style='hoodie',bulk=1.25),1.04,None,6000),
'wolf':(H_wolf,dict(top='17171b',legs='33507a',skin='6f7178',style='jacket',shirt='f0f0f0',tail=('6f7178','c9c8c6',1.3)),1,None,6500),
'fox':(H_fox,dict(top='b02824',legs='24242a',skin='2a1a14',style='shirt',tail=('e2661c','fff6ea',1.7)),.92,None,6000),
'croc':(H_croc,dict(top='2a4434',legs='22282a',skin='5f7f3c',style='hoodie',bulk=1.15,tail=('5f7f3c','48632c',1.9)),1,None,6000),
'hippo':(H_hippo,dict(top='6a3a9a',legs='26262b',skin='8d6f7c',style='hoodie',bulk=1.3,belly=.06),1,None,6000),
'rabbit':(H_rabbit,dict(top='4a9ad8',legs='26262b',skin='faf7f4',style='hoodie',bulk=.92),.8,None,5500),
'cat':(H_cat,dict(top='6a4228',legs='26262b',skin='b8642c',style='hoodie',bulk=.95,tail=('b8642c',None,1.2)),.82,None,5500),
'bull':(H_bull,dict(top='efede8',legs='222226',skin='9a5228',style='shirt',bulk=1.22),1.05,None,6000),
'goat':(H_goat,dict(top='a02a28',legs='33507a',skin='efe4d4',style='shirt'),.96,None,6000),
'ram':(H_ram,dict(top='1c1c20',legs='26262b',skin='f2ece2',style='hoodie',bulk=1.08),.98,None,6000),
'monkey':(H_monkey,dict(top='e8a020',legs='2a4a7a',skin='3a2318',style='shirt',short=True,tail=('3a2318',None,1)),.78,None,6000),
'peacock':(H_peacock,dict(top='1a7a6a',legs='26262b',skin='1a4fb8',style='shirt',bulk=.95),.98,None,6000),
'rooster':(H_rooster,dict(top='2a8a8a',legs='26262b',skin='e88a1c',style='shirt',short=True),.94,None,6000),
'deer':(H_deer,dict(top='d87aa0',legs='e8e4dc',skin='b57a44',style='jacket',bulk=.95),.98,None,6000),
'snake_man':(lambda s:H_snake(s),dict(top='e0a030',legs='3a4a6a',skin='6f9c3c',style='shirt',bulk=.92,tail=('6f9c3c',None,1.8)),1,None,6000),
'snake_lady':(lambda s:H_snake(s,'84b04c','f6ebb4',girl=True),dict(top='d8447a',legs='d8447a',skin='84b04c',style='saree',shoe='e8b02c',bulk=.92),.96,None,7000),
'cobra':(lambda s:H_snake(s,'5a4a30','dcc070',hood=True),dict(top='17171b',legs='26262b',skin='5a4a30',style='hoodie',tail=('5a4a30',None,1.8)),1,None,6500),
'panda':(H_panda,dict(top='2a6a9a',legs='26262b',skin='1c1a1e',style='hoodie',bulk=1.22,belly=.05),1.02,None,6000),
'gorilla':(H_gorilla,dict(top='e8892a',legs='26262b',skin='26262b',style='shirt',short=True,bulk=1.36),1.08,None,6000),
'camel':(H_camel,dict(top='f4f0e4',legs='f4f0e4',skin='c99a5e',style='shirt',bulk=1.),1.08,None,6000),
'koala':(H_koala,dict(top='d8b02a',legs='3a4a6a',skin='9aa0a8',style='hoodie',bulk=.98),.8,None,5500),
'parrot':(H_parrot,dict(top='c8342a',legs='1a3a7a',skin='1f9a4a',style='shirt',short=True,bulk=.95,tail=('1f9a4a','d8342a',1.4)),.92,None,6000),
'buffalo':(H_buffalo,dict(top='5a2a7a',legs='1a1a1e',skin='3a3230',style='jacket',shirt='f0e8d8',bulk=1.3),1.08,None,6000),
'hyena':(H_hyena,dict(top='6a7a2a',legs='2a2a30',skin='b08a5a',style='jacket',shirt='1a1a1e',tail=('b08a5a','3a2c22',1)),.98,spots('b08a5a','5a4230',.05),6000),
'tigress':(H_tigress,dict(top='1a8a7a',legs='1a8a7a',skin='ee9034',style='saree',shoe='e8b02c',bulk=.94),.97,stripes('ee9034'),7000),
'guard_rhino':(H_rhino,dict(P_,top='17181c',legs='121317',skin='8b8a90',bulk=1.28),1.08,None,6000),
'guard_gorilla':(lambda s:(H_gorilla(s),shades(s,-.15,.04,.055,False)),dict(P_,top='17181c',legs='121317',skin='26262b',bulk=1.36),1.1,None,6000),
'pol_tiger':(pol(H_tiger,.155),dict(P_,skin='ec8426',bulk=1.12),1.02,stripes('ec8426'),6000),
'pol_rhino':(pol(H_rhino,.17,.03,1.05),dict(P_,skin='8b8a90',bulk=1.28),1.06,None,6000),
'pol_bear':(pol(H_bear,.165,.02,1.05),dict(P_,skin='70401f',bulk=1.28,belly=.04),1.08,None,6000),
'pol_elephant':(pol(H_elephant,.2,.02,1.1),dict(P_,skin='8f8b8c',bulk=1.3,belly=.05),1.14,None,6500),
'pol_wolf':(pol(H_wolf,.145),dict(P_,skin='6f7178'),1,None,6000),
'pol_panther':(pol(H_panther,.155),dict(P_,skin='2b2a33',bulk=1.1),1.02,None,6000),
'pol_bull':(pol(H_bull,.17,.02),dict(P_,skin='9a5228',bulk=1.2),1.04,None,6000),
'pol_snake':(pol(lambda s:H_snake(s,'5f8f3a','ead98a'),.13,.02,.95),dict(P_,skin='5f8f3a',tail=('5f8f3a',None,1.8)),1,None,6000),
}
def build(name):
    head,bk,sc,tint,tris=CH[name]; reset(); m=mat('skin',rough=.62,vc=True)
    parts=[]
    fine=name in('sheru','cub','lioness','elder')
    for which in('body','head'):
        s=Sculpt()
        if which=='body': body(s,**bk); vox=.0115 if fine else .015; t=int(tris*.45); bones=B
        else: head(s); vox=.0085 if fine else .0115; t=int(tris*.55); bones=['spine','head']
        suit=which=='body' and bk.get('style')=='suit'
        if suit: vox=.0145; t=None
        P,F=s.mesh(vox); o=obj(which,P,F,None,m,t)
        flip(o); me=o.data; n=len(me.vertices); P2=np.empty(n*3); me.vertices.foreach_get('co',P2); P2=P2.reshape(-1,3)
        No=np.empty(n*3); me.vertex_normals.foreach_get('vector',No); No=No.reshape(-1,3)
        C,W=s.attrs(P2,bones,soft=.0025,tint=tint)
        # fine fur / cloth variation so nothing looks like flat plastic
        nz=np.sin(P2[:,0]*171+np.sin(P2[:,2]*63)*2)*np.sin(P2[:,2]*97+P2[:,1]*143); C=np.clip(C*(1+nz[:,None]*(.045 if which=='head' else .02)),0,1)
        # ambient shading from the sculpt itself
        ao=np.ones(n)
        for h in(.025,.06,.12):
            Q=P2+No*h; d=np.full(n,9.)
            for p in s.p:
                if p[6]=='u': d=np.minimum(d,p[0](Q))
            ao*=1-.55*np.clip(1-d/h,0,1)
        ao=ao**.8; C=C*np.c_[.74+.26*ao,.68+.32*ao,.62+.38*ao]
        a=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.c_[lin(C),np.ones(n)].astype(np.float32).ravel()); me.color_attributes.active_color=a
        # rest position in the UVs so the game can draw fur strands and cloth on it
        li=np.empty(len(me.loops),np.int32); me.loops.foreach_get('vertex_index',li); skh=np.array(hexc(bk.get('skin','e9dcc8'))); fur=np.ones(n) if which=='head' else (np.linalg.norm(C/np.maximum(ao,.3)[:,None]-skh,axis=1)<(.03 if bk.get('style') in('suit','saree') else .16)).astype(float) if ao.ndim==1 else np.zeros(n)
        for nm,uv in(('a',np.c_[P2[:,0],P2[:,2]]),('b',np.c_[P2[:,1],fur])): l=me.uv_layers.new(name=nm); uv=uv.copy(); uv[:,1]=1-uv[:,1]; l.data.foreach_set('uv',uv[li].astype(np.float32).ravel())
        for j,b in enumerate(bones):
            g=o.vertex_groups.new(name=b)
            for i in np.nonzero(W[:,j]>.02)[0]: g.add([int(i)],float(W[i,j]),'REPLACE')
        parts.append(o)
    for o in bpy.context.selected_objects:o.select_set(False)
    for o in parts:o.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]; bpy.ops.object.join(); o=parts[0]; o.name=name
    ad=bpy.data.armatures.new('rig'); ar=bpy.data.objects.new('rig',ad); bpy.context.collection.objects.link(ar); bpy.context.view_layer.objects.active=ar
    bpy.ops.object.mode_set(mode='EDIT'); w=bk.get('bulk',1)
    for b in B:
        e=ad.edit_bones.new(b); p=list(J[b])
        if b[:3] in('arm','for'): p[0]=math.copysign(abs(p[0])-.235+.235*w,p[0])
        if b[:3] in('leg','shi'): p[0]*=w
        e.head=p; e.tail=(p[0],p[1],p[2]+.1); e.roll=0
    for b,p in PAR.items(): ad.edit_bones[b].parent=ad.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT')
    o.parent=ar; md=o.modifiers.new('a','ARMATURE'); md.object=ar
    ar.scale=(sc,)*3
    for x in bpy.context.selected_objects:x.select_set(False)
    ar.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active=ar; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    export(os.path.join(OUT,name+'.glb')); print(name,len(o.data.polygons),os.path.getsize(os.path.join(OUT,name+'.glb'))//1024,'KB',flush=True)
if __name__=='__main__':
    for n in (sys.argv[1:] or CH): build(n)
