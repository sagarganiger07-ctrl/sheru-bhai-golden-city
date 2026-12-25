"""Sheru Bhai, sculpted to the four-direction reference and textured from it."""
import sys,os,math; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
import cv2
from scipy.spatial import cKDTree
from PIL import Image
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','models'); REF='/home/user/sheru_refs/sheru_turn.webp'; TMP=sys.argv[1] if len(sys.argv)>1 else '.'
K=338.; PAN=[(10,331,160,704),(342,667,163,692),(678,1003,160,702),(1014,1334,160,702)]   # x0,x1,centre,ground line
W_='ffffff'; A=1024*2
J=dict(hips=(0,.0,.92),spine=(0,0,1.02),head=(0,.02,1.5),armL=(.235,.06,1.41),foreL=(.292,.085,1.14),armR=(-.235,.06,1.41),foreR=(-.292,.085,1.14),legL=(.115,0,.86),shinL=(.155,.02,.45),legR=(-.115,0,.86),shinR=(-.155,.02,.45),tail=(0,.17,.82))
PAR=dict(spine='hips',head='spine',armL='spine',foreL='armL',armR='spine',foreR='armR',legL='hips',shinL='legL',legR='hips',shinR='legR',tail='hips')
def torso():
    s=Sculpt(); b='spine'
    s.ell((0,.01,1.27),(.215,.195,.2),W_,b,.06); s.ell((0,.03,1.36),(.24,.16,.13),W_,b,.06); s.cone((.17,.05,1.44),(-.17,.05,1.44),.075,.075,W_,b,.06)
    s.ell((0,.0,1.08),(.205,.19,.2),W_,b,.06); s.cone((0,.02,1.4),(0,.02,1.55),.12,.1,W_,b,.05)
    # jacket skirt: elliptical tube with a clean hem at .79
    s.custom(lambda P:np.maximum((np.hypot(P[:,0]/.212,(P[:,1]-.005)/.198)-1)*.2+(P[:,2]-1.)*.02,np.maximum(.79+.03*np.clip(-P[:,1]*5,-1,1)*(np.abs(P[:,0])<.045)-P[:,2],P[:,2]-1.08)),(-.24,-.23,.78),(.24,.24,1.1),W_,'hips',.03)
    s.ell((0,.0,.86),(.17,.15,.12),W_,'hips',.004)
    # lapels, buttons, pocket square and flaps raised a little from the cloth
    for m in(1,-1): s.path([(m*.075,-.13,1.45),(m*.1,-.176,1.32),(m*.035,-.198,1.16),(m*.008,-.2,1.12)],.016,.008,W_,b,.02)
    s.ell((-.004,-.2,1.13),(.011,.008,.011),W_,b,.003); s.ell((.02,-.197,1.01),(.011,.008,.011),W_,'hips',.003); s.ell((.178,-.128,1.375),(.034,.016,.02),W_,b,.01)
    return s,['hips','spine'],.0105,9000
def arm(m):
    s=Sculpt(); A_,F='armL' if m>0 else 'armR','foreL' if m>0 else 'foreR'
    s.ell((m*.232,.06,1.4),(.085,.095,.085),W_,A_,.05); s.cone((m*.238,.06,1.38),(m*.29,.085,1.15),.082,.069,W_,A_,.04)
    s.cone((m*.29,.085,1.15),(m*.292,.03,.905),.068,.056,W_,F,.03); s.torus((m*.292,.026,.895),.047,.011,W_,F,.006)
    s.cone((m*.29,.02,.91),(m*.28,.005,.84),.042,.044,W_,F,.02); s.ell((m*.275,-.003,.8),(.036,.056,.055),W_,F,.02)
    for i in range(4): s.cone((m*(.277),-.04+i*.026,.78),(m*.264,-.043+i*.024,.715),.0185,.0155,W_,F,.008)
    s.cone((m*.257,-.05,.83),(m*.24,-.07,.765),.019,.015,W_,F,.01)
    return s,[A_,F],.0085,3400
def legs():
    s=Sculpt()
    for m,L,H in((1,'legL','shinL'),(-1,'legR','shinR')):
        s.cone((m*.108,.0,.86),(m*.155,.035,.45),.112,.077,W_,L,.03); s.cone((m*.155,.035,.45),(m*.182,.062,.13),.075,.069,W_,H,.03); s.cone((m*.182,.06,.15),(m*.184,.058,.095),.069,.071,W_,H,.01)
        t=m*.3; f=lambda u,v:(m*.186+math.sin(t)*u+math.cos(t)*v,.075-math.cos(t)*u+math.sin(t)*v)
        a,c,d=f(0,0),f(.1,0),f(.19,0)
        s.ell((*a,.055),(.043,.05,.055),W_,H,.02); s.cone((*f(.03,0),.065),(*d,.04),.05,.036,W_,H,.02); s.box((*c,.012),(.047,.142,.011),W_,H,.004,.008,(0,0,math.degrees(t)))
    return s,['legL','shinL','legR','shinR'],.0105,4200
def tail():
    s=Sculpt(); p=[(0,.17,.84),(-.008,.2,.68),(-.035,.215,.55),(-.085,.25,.44),(-.17,.31,.365),(-.24,.36,.34)]
    s.path(p,.027,.015,W_,'tail',.02); s.cone(p[-1],(-.315,.41,.315),.028,.047,W_,'tail',.03); s.cone((-.315,.41,.315),(-.4,.46,.275),.047,.008,W_,'tail',.02)
    return s,['tail'],.009,1300
def head():
    s=Sculpt(); r=np.random.RandomState(4); b='head'
    s.ell((0,-.03,1.75),(.1,.125,.12),W_,b,.04); s.ell((0,-.125,1.685),(.066,.1,.05),W_,b,.035); s.ell((0,-.13,1.72),(.036,.09,.036),W_,b,.03)      # skull, muzzle, bridge
    s.ell((.03,-.185,1.665),(.036,.045,.032),W_,b,.015,mir=True); s.ell((0,-.222,1.69),(.024,.016,.016),W_,b,.008); s.ell((0,-.14,1.612),(.045,.075,.026),W_,b,.012); s.ell((0,-.165,1.585),(.032,.036,.036),W_,b,.02)
    s.ell((.07,-.07,1.68),(.05,.07,.06),W_,b,.03,mir=True)
    for m in(1,-1):
        s.ell((m*.05,-.15,1.738),(.036,.011,.031),W_,b,.002,(0,m*6,-m*16)); s.cone((m*.085,-.14,1.755),(m*.12,.0,1.76),.004,.004,W_,b,.002)
    s.cone((-.025,-.157,1.755),(.025,-.157,1.755),.004,.004,W_,b,.002)
    s.ell((.128,.005,1.79),(.034,.024,.038),W_,b,.012,mir=True)
    # mane volume, then locks
    s.ell((0,.005,1.785),(.112,.115,.115),W_,b,.05); s.ell((0,.025,1.68),(.155,.135,.16),W_,b,.05); s.ell((0,.055,1.56),(.182,.125,.14),W_,b,.05); s.ell((0,-.055,1.52),(.115,.105,.13),W_,b,.05); s.ell((0,.1,1.49),(.14,.075,.11),W_,b,.04)
    for i in range(260):
        a=r.uniform(-2.55,2.55); z=r.uniform(1.44,1.9); ca,sa=math.sin(a),math.cos(a)      # a=0 is the back
        w=float(np.interp(z,[1.4,1.5,1.6,1.7,1.8,1.92],[.14,.178,.182,.158,.122,.04])); d=float(np.interp(z,[1.4,1.5,1.6,1.7,1.8,1.92],[.13,.155,.15,.14,.118,.04])); cy=.03; dd=d if sa>0 else min(d,.11)
        if sa<-.35 and z>1.56 or z>1.835: continue
        x,y=ca*w,cy+sa*dd; L=min(r.uniform(.07,.13),max(.02,(z-(1.4 if sa>.2 else 1.47))/1.25)); o=r.uniform(1.0,1.055)
        s.cone((x*.93,y*.93,z),(x*o,cy+sa*dd*o,z-L*.55),.019,.017,W_,b,.012); s.cone((x*o,cy+sa*dd*o,z-L*.55),(x*(o+.02)+r.uniform(-.01,.01),cy+sa*dd*(o+.01),z-L*1.25),.017,.003,W_,b,.008)
    # crown: short locks lying on the skull, combed from the forehead to the back
    for i in range(90):
        u=r.uniform(-.09,.09); k=math.sqrt(1-(u/.118)**2); t0=math.radians(r.uniform(35,150)); q=lambda t,o:(u*(1+.12*(o-1)),.005-math.cos(t)*.118*k*o,1.785+math.sin(t)*.116*k*o)
        s.cone(q(t0,.96),q(t0+.32,1.02),.016,.013,W_,b,.01); s.cone(q(t0+.32,1.02),q(t0+.62,1.07),.013,.003,W_,b,.007)
    return s,['spine','head'],.0078,15000
def lookup(i,p):
    """reference pixel for 3D points in view i (0 front,1 back,2 his left,3 his right)"""
    x0,_,c,g=PAN[i]; h={0:p[:,0],1:-p[:,0],2:p[:,1],3:-p[:,1]}[i]; d=p@DIR[i]; return x0+c+h*K*(1+d/4.6), 10+g-p[:,2]*K+d*K*.27*(1-p[:,2]/1.25)
def samp(im,x,y):
    n=len(x); r=-n%2048; f=lambda a:np.pad(a,(0,r)).astype(np.float32).reshape(-1,2048)-.5
    return cv2.remap(im.astype(np.float32),f(x),f(y),cv2.INTER_CUBIC).reshape(-1,3)[:n]
DIR=[V(0,-1,0),V(0,1,0),V(1,0,0),V(-1,0,0)]
def build():
    reset(); m=mat('sherutex',rough=.8); parts=[]; tag=[]
    for n,(s,bones,vox,tris) in dict(torso=torso(),armL=arm(1),armR=arm(-1),legs=legs(),tail=tail(),head=head()).items():
        Pn,F=s.mesh(vox); o=obj(n,Pn,F,None,m,tris); flip(o); me=o.data; q=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',q); q=q.reshape(-1,3); _,W=s.attrs(q,bones,wsoft=.05)
        W=dict(zip(bones,W.T))
        if n=='torso':
            t=np.clip((.97-q[:,2])/.2,0,1)*.6; sx=np.clip(q[:,0]/.1*.5+.5,0,1); W={k:v*(1-t) for k,v in W.items()}; W['legL']=t*sx; W['legR']=t*(1-sx)
        if n=='head':
            t=np.clip((1.56-q[:,2])/.16,0,1)*.75; W=dict(head=1-t,spine=t)
        if n=='legs':
            t=np.clip((q[:,2]-.8)/.1,0,1)*.5; W={k:v*(1-t) for k,v in W.items()}; W['hips']=t
        for b,w in W.items():
            g=o.vertex_groups.new(name=b)
            for i in np.nonzero(w>.02)[0]: g.add([int(i)],float(w[i]),'REPLACE')
        a=me.attributes.new('part','INT','FACE'); a.data.foreach_set('value',np.full(len(me.polygons),['torso','armL','armR','legs','tail','head'].index(n),np.int32)); parts.append(o)
    for o in bpy.context.selected_objects:o.select_set(False)
    for o in parts:o.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]; bpy.ops.object.join(); o=parts[0]; o.name='sheru'; me=o.data
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(62),island_margin=.0025); bpy.ops.object.mode_set(mode='OBJECT')
    # ---- texel maps
    me.calc_loop_triangles(); nt=len(me.loop_triangles); g=lambda c,a,k,t=np.float32:(lambda z:(c.foreach_get(a,z),z)[1])(np.empty(len(c)*k,t))
    lt=g(me.loop_triangles,'loops',3,np.int32).reshape(-1,3); vt=g(me.loop_triangles,'vertices',3,np.int32).reshape(-1,3); pi=g(me.loop_triangles,'polygon_index',1,np.int32); uv=g(me.uv_layers.active.data,'uv',2).reshape(-1,2); co=g(me.vertices,'co',3).reshape(-1,3); no=g(me.vertex_normals,'vector',3).reshape(-1,3); pt=g(me.attributes['part'].data,'value',1,np.int32)[pi]
    T=np.full((A,A),-1,np.int32); U=uv*A; U[:,1]=A-U[:,1]
    for i in range(nt): cv2.fillConvexPoly(T,np.round(U[lt[i]]*16-8).astype(np.int32),i,lineType=8,shift=4)
    yy,xx=np.nonzero(T>=0); t=T[yy,xx]; a,b,c=(U[lt[t,k]] for k in range(3)); p=np.c_[xx+.5,yy+.5]; d=(b[:,0]-a[:,0])*(c[:,1]-a[:,1])-(c[:,0]-a[:,0])*(b[:,1]-a[:,1]); d[np.abs(d)<1e-9]=1e-9
    v=((p[:,0]-a[:,0])*(c[:,1]-a[:,1])-(c[:,0]-a[:,0])*(p[:,1]-a[:,1]))/d; w=((b[:,0]-a[:,0])*(p[:,1]-a[:,1])-(p[:,0]-a[:,0])*(b[:,1]-a[:,1]))/d; v=np.clip(v,0,1); w=np.clip(w,0,1-v); u=1-v-w
    X=co[vt[t,0]]*u[:,None]+co[vt[t,1]]*v[:,None]+co[vt[t,2]]*w[:,None]; N=no[vt[t,0]]*u[:,None]+no[vt[t,1]]*v[:,None]+no[vt[t,2]]*w[:,None]; N/=np.linalg.norm(N,axis=1)[:,None]+1e-9; part=pt[t]
    im=np.array(Image.open(REF).convert('RGB')); col=np.zeros((len(X),3)); ws=np.zeros(len(X)); dbg=[]
    for i in range(4):
        x0,x1,cx,gr=PAN[i]; px,py=lookup(i,X); h,wd=im.shape[:2]; ix=np.clip(px.astype(int),0,wd-1); iy=np.clip(py.astype(int),0,h-1)
        dep=X@DIR[i]; Z=np.full((h,wd),-9.); np.maximum.at(Z,(iy,ix),dep); Z=cv2.dilate(Z,np.ones((3,3))); vis=dep>Z[iy,ix]-.03
        # mask: grab-cut started from the projected sculpt
        sil=(Z[10:746,x0:x1]>-5).astype(np.uint8); e=cv2.erode(sil,np.ones((3,3)),iterations=7); D=cv2.dilate(sil,np.ones((3,3)),iterations=9); M=np.where(e>0,cv2.GC_FGD,np.where(sil>0,cv2.GC_PR_FGD,np.where(D>0,cv2.GC_PR_BGD,cv2.GC_BGD))).astype(np.uint8)
        crop=im[10:746,x0:x1].copy(); cv2.grabCut(crop[...,::-1].copy(),M,None,np.zeros((1,65)),np.zeros((1,65)),5,cv2.GC_INIT_WITH_MASK); fg=((M==1)|(M==3)).astype(np.uint8)
        sh=cv2.cvtColor(crop,cv2.COLOR_RGB2HSV)
        full=np.zeros((h,wd),np.uint8); full[10:746,x0:x1]=cv2.erode(fg&cv2.dilate(sil,np.ones((3,3)),iterations=3),np.ones((3,3)),iterations=3)
        vv=crop.copy(); ed=cv2.Canny(sil*255,50,100); vv[fg==0]//=3; vv[ed>0]=(255,0,0); dbg.append(cv2.copyMakeBorder(vv,0,0,0,330-vv.shape[1],cv2.BORDER_CONSTANT))
        XX,NN=X.copy(),N.copy(); ok=np.ones(len(X),bool)
        if i in(0,): 
            r=part==2; XX[r,0]*=-1                                   # his right hand is in the pocket: copy the left arm
        if i==1: ok&=~((part==1)|(part==2))|(X[:,2]>.93)              # palms seen from behind
        if i in(2,3): ok&=~((part==0)&(X[:,2]<1.46))&~((part==3)&(X[:,2]>.68))   # arm covers the flank
        px,py=lookup(i,XX)
        if i==0: py=py+(part==5)*(X[:,2]>1.5)*K*.034*np.clip(-X[:,1]/.2,0,1)
        s=samp(im,px,py); soft=np.clip(cv2.distanceTransform(full,cv2.DIST_L2,5)/9.,0,1); mk=samp(np.repeat(soft[...,None],3,2),px,py)[:,0].clip(0,1); lb=samp(np.repeat(cv2.GaussianBlur(im.astype(np.float32).mean(2),(0,0),2.2)[...,None],3,2),px,py)[:,0]
        lum=s.mean(1); ax=np.abs(X[:,0]); suit=((part==0)&(ax>.13))|((part==3)&(X[:,2]>.13))|(((part==1)|(part==2))&(X[:,2]>.93)); fur=((part==5)&(ax>.09)&(X[:,1]>-.05))|(part==4); up=lambda a,b:np.clip((lb-a)/(b-a),0,1)**2; mk=mk*np.where(suit,up(128,176),1)*np.where(fur,up(88,132),1)
        shoe=(part==3)&(X[:,2]<.13); sat=s.max(1)-s.min(1); mk=mk*np.where(shoe&(sat<38),up(140,185),1)
        if i==0: vis=vis|(part==2)
        f=np.clip(N@DIR[i],0,1); we=(f**5+2e-4*(f>.06))*(f>.13)*vis*ok*mk
        if i in(0,): we*=np.where((part==5)&(X[:,1]<-.08),2.5,1)
        col+=s*we[:,None]; ws+=we
    good=ws>4e-4; col[good]/=ws[good,None]
    ids=np.nonzero(good)[0][::7]
    for q in range(6):
        bad=np.nonzero(~good&(part==q))[0]; I=ids[part[ids]==q]
        if len(bad) and len(I): dd,j=cKDTree(X[I]).query(X[bad],k=12); wt=1/(dd+.002)**2; col[bad]=(col[I][j]*wt[...,None]).sum(1)/wt.sum(1)[:,None]
    print('texels',len(X),'filled from neighbours %.1f%%'%(100*(~good).mean()))
    mane=(part==5)&~good&(X[:,2]>1.42)      # strands where no photo reaches
    st=np.sin(X[:,0]*420+np.sin(X[:,2]*31)*2.2)*np.sin(X[:,1]*390+X[:,2]*17+np.sin(X[:,2]*23)*2); col[mane]*=(1+.11*st[mane])[:,None]
    for m_ in(1,-1):
        q=(X-V(m_*.05,-.15,1.738))@rotm(0,m_*6,-m_*16); l=(part==5)&(np.linalg.norm(q/V(.036,.011,.031),axis=1)<1.16); col[l]=V(16,15,17)+60*np.clip((q[l,2]+q[l,0]*.6-.012)*40,0,1)[:,None]*V(1,.95,.9)
        rim=(part==5)&(np.abs(np.linalg.norm(q[:,[0,2]]/V(.036,.031),axis=1)-1.0)<.09)&(np.abs(q[:,1])<.02)&(q[:,1]<.004); col[rim]=V(196,152,70)
    tex=np.zeros((A,A,3),np.float32); tex[yy,xx]=np.clip(col,0,255); have=(T>=0).astype(np.uint8)
    for _ in range(8):
        k=np.ones((3,3),np.float32); nb=cv2.filter2D(have.astype(np.float32),-1,k); av=cv2.filter2D(tex*have[...,None],-1,k)/np.maximum(nb,1)[...,None]; new=(have==0)&(nb>0); tex[new]=av[new]; have[new]=1
    tex[have==0]=(225,220,212); Image.fromarray(np.clip(tex,0,255).astype(np.uint8)).save(TMP+'/sheru_tex.png'); Image.fromarray(np.hstack(dbg)).save(TMP+'/sheru_fit.png')
    img=bpy.data.images.load(TMP+'/sheru_tex.png'); img.pack(); nt_=m.node_tree; n=nt_.nodes.new('ShaderNodeTexImage'); n.image=img; nt_.links.new(n.outputs[0],nt_.nodes['Principled BSDF'].inputs['Base Color'])
    me.attributes.remove(me.attributes['part'])
    # ---- rig
    ad=bpy.data.armatures.new('rig'); ar=bpy.data.objects.new('rig',ad); bpy.context.collection.objects.link(ar); bpy.context.view_layer.objects.active=ar; bpy.ops.object.mode_set(mode='EDIT')
    for b,q in J.items(): e=ad.edit_bones.new(b); e.head=q; e.tail=(q[0],q[1],q[2]+.1); e.roll=0
    for b,q in PAR.items(): ad.edit_bones[b].parent=ad.edit_bones[q]
    bpy.ops.object.mode_set(mode='OBJECT'); o.parent=ar; md=o.modifiers.new('a','ARMATURE'); md.object=ar
    for x in bpy.context.selected_objects:x.select_set(False)
    ar.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active=ar; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); ar.scale=(1.05,)*3; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    export(os.path.join(OUT,'sheru.glb'),export_image_format='JPEG',export_jpeg_quality=88); print(len(me.polygons),'tris',os.path.getsize(os.path.join(OUT,'sheru.glb'))//1024,'KB')
    cub(o,ar,me,img)
def cub(o,ar,me,img):
    """His son: the same sculpt and suit with a child's proportions."""
    k=1.05; sm=lambda a,b,x:(lambda q:q*q*(3-2*q))(np.clip((x-a)/(b-a),0,1))
    def D(p,head):
        p=p/k; z=p[:,2]; q=p.copy(); q[:,2]=np.where(z<.86,z*.8,.688+(z-.86)*.86); w=1+.02*sm(.3,.9,z); q[:,0]*=w*1.04; q[:,1]*=w*1.04
        nk=V(0,.02,.688+(1.47-.86)*.86); h=head*sm(1.4,1.62,z); g=nk+(p-V(0,.02,1.47))*V(1.42,1.36,1.34); return (q*(1-h)[:,None]+g*h[:,None])*.66
    co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); gi=o.vertex_groups['head'].index; hd=np.array([max([g.weight for g in v.groups if g.group==gi] or [0]) for v in me.vertices]); hd=np.clip(hd*1.4,0,1)
    me.vertices.foreach_set('co',D(co,hd).astype(np.float32).ravel()); me.update()
    bpy.context.view_layer.objects.active=ar; bpy.ops.object.mode_set(mode='EDIT')
    for b in ar.data.edit_bones: q=D(np.array([b.head[:]]),np.array([0.]))[0]; b.head=q; b.tail=(q[0],q[1],q[2]+.07); b.roll=0
    bpy.ops.object.mode_set(mode='OBJECT'); img.scale(1024,1024); img.pack()
    d=o.modifiers.new('d','DECIMATE'); d.ratio=.5; bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_move_to_index(modifier='d',index=0); bpy.ops.object.modifier_apply(modifier='d')
    export(os.path.join(OUT,'cub.glb'),export_image_format='JPEG',export_jpeg_quality=88); print('cub',len(o.data.polygons),'tris')
build()
