"""Joins all the plain materials of a model into one, so the phone draws a car in 1 step instead of 12.
Colour goes in the vertex colours, (roughness, metal) in the first UV, (light, paint) in the second."""
import bpy,sys,os,numpy as np
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','models')
T=dict(rock1=('8f8676',.95,0),rock2=('a89e8a',.95,0),rock3=('6c665c',.95,0),saffron=('f27a14',.8,0),sand=('dcbf8a',.95,0),straw=('b08a48',.95,0),grass_=('4a7a2a',.95,0),marble=('ddd3c0',.3,0),cream=('dcc9a6',.75,0),gold=('f5a21c',.28,.72),glassw=('141d28',.05,.3),roof=('7e3c26',.85,0),dark=('17171b',.55,0),red=('8c0f16',.8,0),wood=('5a351c',.7,0),stone=('7f7a70',.95,0),white=('f2f2f0',.5,0),leaf=('2f5a1c',.9,0),trunk=('66503a',.95,0),blue=('1b3a86',.5,0),flower=('d8306a',.8,0),floor=('d9cdb8',.12,0),green=('1a4d29',.7,0),water=('2a8a98',.04,0),glass=('0b1016',.04,.4),chrome=('d8dade',.12,1),seat=('6b3b20',.7,0),paint=('ffffff',.15,.2),glow=('ffdca0',.6,0),light=('fff4d8',.6,0),tail=('ff1c10',.5,0),blue_=('2040ff',.5,0),sofa=('cfc3ab',.85,0),linen=('f0e8d6',.85,0),teal=('1d5a5c',.85,0),navy=('1c2a52',.8,0),plant=('2f6a22',.8,0),screen=('5aa8ee',.3,0),parquet=('8d5a30',.35,0),tile=('e2d6c2',.14,0),plaster=('f1dfbf',.9,0),sage=('9aa88a',.9,0),brick=('8c4a34',.9,0),carpet=('7a1820',1.,0),steel=('a4a9b0',.28,.6))
LIT=dict(glow=1,light=2,tail=3,blue_=3,screen=1,parquet=4,floor=5,tile=5,brick=6,sofa=7,carpet=7,teal=7,navy=7,linen=0)
def occl(me,mw,bv,rng):
    """soft corner shadows: how much of the room each corner of each face can see"""
    from mathutils import Vector
    k=28; u=rng.rand(k); a=np.arange(k)*2.39996; r=np.sqrt(u); D=np.c_[r*np.cos(a),r*np.sin(a),np.sqrt(1-u)]; out=np.ones(len(me.loops),np.float32); memo={}
    for f in me.polygons:
        n=f.normal; c=f.center; t=n.orthogonal().normalized(); b=n.cross(t)
        dirs=[t*float(q[0])+b*float(q[1])+n*float(q[2]) for q in D]
        for li in f.loop_indices:
            v=me.vertices[me.loops[li].vertex_index].co; key=(round(v.x,2),round(v.y,2),round(v.z,2),round(n.x,1),round(n.y,1),round(n.z,1))
            if key not in memo:
                o=v.lerp(c,.1)+n*.025; s=0.
                for d in dirs:
                    h=bv.ray_cast(o,d,2.6)[3]; s+=1. if h is None else min(1.,h/2.6)**.7
                memo[key]=.3+.7*s/k
            out[li]=memo[key]
    return out

def run(n):
    keep={'wall','shop','clear'}|({'leaf'} if n in('w_tree','w_bush') else set())|({'glass'} if n[:2]=='v_' and n not in('v_cruiser','v_sportbike') else set()); two=n in('w_palm','w_isletop','w_light','w_arch')
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{D}/{n}.glb')
    F=bpy.data.materials.new('fusedleaf' if two else 'fused'); seen=set()
    for o in [o for o in bpy.data.objects if o.type=='MESH']:
        me=o.data
        if me.name in seen: continue
        seen.add(me.name); names=[(m.name if m else 'white') for m in me.materials]; names=[x if x in T or x in keep or x=='wall' else x.split('.')[0] for x in names]
        bad=[x for x in names if x not in T and x not in keep]
        if bad: print(n,'unknown',bad)
        np_=len(me.polygons); mi=np.empty(np_,np.int32); me.polygons.foreach_get('material_index',mi); lt=np.empty(np_,np.int32); me.polygons.foreach_get('loop_total',lt); lm=np.repeat(mi,lt); nl=len(me.loops)
        C=np.ones((len(names),4),np.float32); A=np.zeros((len(names),2),np.float32); B=np.zeros((len(names),2),np.float32); sl=[]
        for i,x in enumerate(names):
            if x in keep: sl.append(x); continue
            c,r,m=T.get(x,T['white']); C[i,:3]=[int(c[k:k+2],16)/255 for k in(0,2,4)]; A[i]=(r,m); B[i]=(LIT.get(x,0),x=='paint'); sl.append(None)
        if not all(x in keep for x in names):
            old=me.uv_layers[0] if me.uv_layers else None; uv=np.zeros((nl,2),np.float32)
            if old: old.data.foreach_get('uv',uv.reshape(-1)) if False else None; buf=np.empty(nl*2,np.float32); old.data.foreach_get('uv',buf); uv=buf.reshape(-1,2)
            kp=np.array([x is not None for x in sl])[lm]; u1=np.where(kp[:,None],uv,np.c_[A[lm][:,0],1-A[lm][:,1]]); u2=np.c_[B[lm][:,0],1-B[lm][:,1]]
            while me.uv_layers: me.uv_layers.remove(me.uv_layers[0])
            for q in list(me.color_attributes): me.color_attributes.remove(q)
            for nm,q in(('a',u1),('b',u2)): l=me.uv_layers.new(name=nm); l.data.foreach_set('uv',q.astype(np.float32).ravel())
            ca=me.color_attributes.new('Col','FLOAT_COLOR','CORNER'); ca.data.foreach_set('color',C[lm].ravel()); me.color_attributes.active_color=ca; me.color_attributes.render_color_index=0
        uniq=[x for x in dict.fromkeys(sl)]; ms={x:(F if x is None else next(m for m in me.materials if m and m.name.split('.')[0]==x)) for x in uniq}; idx=np.array([uniq.index(x) for x in sl],np.int32)[mi]
        if n.startswith('w_in_') and not all(x in keep for x in names):
            from mathutils.bvhtree import BVHTree
            ao=occl(me,None,BVHTree.FromPolygons([v.co for v in me.vertices],[tuple(p.vertices) for p in me.polygons]),np.random.RandomState(3)); C2=C[lm].copy(); lit=B[lm][:,0]; g=np.where((lit>0)&(lit<3.5),1.,ao); C2[:,:3]*=g[:,None]; ca.data.foreach_set('color',C2.ravel())
        me.materials.clear()
        for x in uniq: me.materials.append(ms[x])
        me.polygons.foreach_set('material_index',idx); me.update()
        if n in('w_tree','w_bush'):
            d=o.modifiers.new('d','DECIMATE'); d.ratio=.62
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=f'{D}/{n}.glb',export_format='GLB',use_selection=True,export_apply=True,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
for n in sys.argv[1:]: run(n)
