"""Tiny sculpting kit: smooth-blended shapes -> Blender mesh with colour + bone weights.
Coordinates here are Blender's: X = character's left, -Y = forward, Z = up. Units: metres."""
import numpy as np, bpy, math
from skimage.measure import marching_cubes
V=lambda *a:np.array(a,float)
def hexc(h): return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))
def lin(c): c=np.asarray(c,float); return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def rotm(rx=0,ry=0,rz=0):
    rx,ry,rz=map(math.radians,(rx,ry,rz)); cx,sx,cy,sy,cz,sz=math.cos(rx),math.sin(rx),math.cos(ry),math.sin(ry),math.cos(rz),math.sin(rz)
    return np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])
class Sculpt:
    def __init__(s): s.p=[]; s.off=V(0,0,0); s.sc=1.0
    def _add(s,f,lo,hi,col,bone,k,op):
        s.p.append((f,np.minimum(lo,hi),np.maximum(lo,hi),hexc(col) if isinstance(col,str) else col,bone,k,op)); return s
    def T(s,c): return V(*c)*s.sc+s.off
    def ell(s,c,r,col,bone='head',k=.02,rot=(0,0,0),op='u',mir=False):
        if mir: s.ell((-c[0],c[1],c[2]),r,col,bone,k,(rot[0],-rot[1],-rot[2]),op)
        c=s.T(c); r=V(*r)*s.sc; R=rotm(*rot); m=max(r)
        def f(P):
            q=(P-c)@R; k0=np.linalg.norm(q/r,axis=1); k1=np.linalg.norm(q/(r*r),axis=1)+1e-9
            return k0*(k0-1)/k1
        return s._add(f,c-m,c+m,col,bone,k*s.sc,op)
    def cone(s,a,b,ra,rb,col,bone='head',k=.02,op='u',mir=False):
        if mir: s.cone((-a[0],a[1],a[2]),(-b[0],b[1],b[2]),ra,rb,col,bone,k,op)
        a=s.T(a); b=s.T(b); ra*=s.sc; rb*=s.sc; d=b-a; L=d@d+1e-12
        def f(P):
            t=np.clip(((P-a)@d)/L,0,1); return np.linalg.norm(P-a-t[:,None]*d,axis=1)-(ra+(rb-ra)*t)
        m=max(ra,rb); return s._add(f,np.minimum(a,b)-m,np.maximum(a,b)+m,col,bone,k*s.sc,op)
    def path(s,pts,r0,r1,col,bone='head',k=.02,mir=False):
        n=len(pts)-1
        for i in range(n):
            s.cone(pts[i],pts[i+1],r0+(r1-r0)*i/n,r0+(r1-r0)*(i+1)/n,col,bone,k,mir=mir)
        return s
    def box(s,c,h,col,bone='head',k=.01,r=.01,rot=(0,0,0),op='u',mir=False):
        if mir: s.box((-c[0],c[1],c[2]),h,col,bone,k,r,(rot[0],-rot[1],-rot[2]),op)
        c=s.T(c); h=V(*h)*s.sc; r=min(r*s.sc,min(h)); R=rotm(*rot); m=np.linalg.norm(h)
        def f(P):
            q=np.abs((P-c)@R)-(h-r); return np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0)-r
        return s._add(f,c-m,c+m,col,bone,k*s.sc,op)
    def torus(s,c,R,r,col,bone='head',k=.005,rot=(0,0,0),sy=1.0,op='u'):
        c=s.T(c);R*=s.sc;r*=s.sc;M=rotm(*rot);m=R*max(1,sy)+r
        def f(P):
            q=(P-c)@M; q=q/V(1,sy,1); return np.hypot(np.hypot(q[:,0],q[:,1])-R,q[:,2])-r
        return s._add(f,c-m,c+m,col,bone,k*s.sc,op)
    def custom(s,f,lo,hi,col,bone='head',k=.01,op='u'): return s._add(f,V(*lo),V(*hi),col,bone,k,op)
    def mesh(s,vox,tint=None):
        lo=np.min([p[1] for p in s.p if p[6]=='u'],0)-vox*3; hi=np.max([p[2] for p in s.p if p[6]=='u'],0)+vox*3
        n=np.ceil((hi-lo)/vox).astype(int)+1; D=np.full(n,1.0,np.float32)
        ax=[lo[i]+np.arange(n[i])*vox for i in range(3)]
        for f,a,b,_,_,k,op in s.p:
            pad=k*2+vox*3
            i0=np.clip(np.floor((a-pad-lo)/vox).astype(int),0,n-1); i1=np.clip(np.ceil((b+pad-lo)/vox).astype(int)+1,1,n)
            if (i1<=i0).any(): continue
            sl=tuple(slice(x,y) for x,y in zip(i0,i1))
            G=np.stack(np.meshgrid(*[ax[i][sl[i]] for i in range(3)],indexing='ij'),-1).reshape(-1,3)
            d=f(G).reshape(D[sl].shape); o=D[sl]; k=max(k,1e-5)
            if op=='u': h=np.maximum(k-np.abs(o-d),0)/k; D[sl]=np.minimum(o,d)-h*h*k*.25
            elif op=='s': h=np.maximum(k-np.abs(o+d),0)/k; D[sl]=np.maximum(o,-d)+h*h*k*.25
            else:
                h=np.maximum(k-np.abs(o-d),0)/k; D[sl]=np.maximum(o,d)+h*h*k*.25
        P,F,_,_=marching_cubes(D,0,spacing=(vox,)*3); P=P+lo
        return P,F[:,::-1] if False else F
    def attrs(s,P,bones=None,soft=.006,wsoft=.035,tint=None):
        """colour by nearest shape, bone weights by soft-nearest shape"""
        n=len(P); best=np.full(n,1e9); bones=bones or ['head']; bd=np.full((n,len(bones)),1e9); C=np.zeros((n,3)); W=np.zeros(n)
        for f,a,b,col,bone,k,op in s.p:
            if op!='u': continue
            d=f(P); best=np.minimum(best,d)
            if bone in bones:
                j=bones.index(bone); bd[:,j]=np.minimum(bd[:,j],d)
        for f,a,b,col,bone,k,op in s.p:
            if op!='u': continue
            w=np.exp(-np.clip((f(P)-best)/soft,0,40)); C+=w[:,None]*np.array(col); W+=w
        C/=W[:,None]; w=np.exp(-np.clip((bd-best[:,None])/wsoft,0,40)*3); w[w<.02]=0; w/=w.sum(1,keepdims=True)
        if tint: C=np.clip(tint(P,C),0,1)
        return C,w
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
_m={}
def mat(name,col=(1,1,1),rough=.7,metal=0,emit=None,vc=False,alpha=1):
    m=bpy.data.materials.get(name)
    if m: return m
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; b=nt.nodes.get('Principled BSDF')
    b.inputs['Base Color'].default_value=(*lin(col),1); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if emit: b.inputs['Emission Color'].default_value=(*lin(emit),1); b.inputs['Emission Strength'].default_value=1
    if vc:
        a=nt.nodes.new('ShaderNodeVertexColor'); a.layer_name='Col'; nt.links.new(a.outputs[0],b.inputs['Base Color'])
    return m
def obj(name,P,F,C=None,material=None,tris=None,smooth=True):
    me=bpy.data.meshes.new(name); me.from_pydata(P.tolist(),[],F.tolist()); me.update()
    if C is not None:
        a=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.c_[lin(C),np.ones(len(C))].astype(np.float32).ravel()); me.color_attributes.active_color=a
    o=bpy.data.objects.new(name,me); bpy.context.collection.objects.link(o)
    if material: me.materials.append(material)
    bpy.context.view_layer.objects.active=o
    for x in bpy.context.selected_objects: x.select_set(False)
    o.select_set(True)
    if tris and len(F)>tris:
        d=o.modifiers.new('d','DECIMATE'); d.ratio=tris/len(F); bpy.ops.object.modifier_apply(modifier='d')
    if smooth: bpy.ops.object.shade_smooth()
    return o
def flip(o):
    """make sure normals face outwards"""
    import bmesh
    bm=bmesh.new(); bm.from_mesh(o.data); v=bm.calc_volume(signed=True)
    if v<0: bmesh.ops.reverse_faces(bm,faces=bm.faces); bm.to_mesh(o.data)
    bm.free()
def export(path,**k):
    bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',export_yup=True,export_apply=False,export_animations=False,export_vertex_color='ACTIVE',export_all_vertex_colors=False,**k)
