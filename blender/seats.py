"""Puts every seat exactly on its cushion: looks at the finished furniture from above, and moves the seat (never more than a
long step) to the nearest cushion that has a back behind it and free air above it. Run after rooms.py and fuse.py."""
import bpy,json,math,glob,os
from mathutils import Vector
from mathutils.bvhtree import BVHTree
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','models')); R=range
for f in sorted(glob.glob('w_in_*.json')):
    d=json.load(open(f)); bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f.replace('.json','.glb')); P=[];F=[]
    for o in bpy.data.objects:
        if o.type=='MESH': n=len(P); P+=[o.matrix_world@v.co for v in o.data.vertices]; F+=[[n+i for i in p.vertices] for p in o.data.polygons]
    T=BVHTree.FromPolygons(P,F); new=[]
    for s in d['seats']:
        a=math.radians(s[3]); fx,fz=math.sin(a),math.cos(a); rx,rz=math.cos(a),-math.sin(a); sofa=False
        def top(u,v): # u: to his left, v: forward
            h=T.ray_cast(Vector((s[0]+rx*u+fx*v,-(s[2]+rz*u+fz*v),s[1]+1.05)),Vector((0,0,-1)))[0]; return h.z-s[1] if h else -9
        best=None
        for i in R(-9,10):
            for j in R(-9,10):
                u,v=i*.1,j*.1; c=[top(u+q,v+r) for q in(-.14,0,.14) for r in(0,.12)]
                if max(map(abs,c))>.05: continue
                if max(top(u,v-b) for b in(.2,.25,.3,.35,.4,.45,.5))<.15: continue
                e=u*u+v*v*1.5
                if best is None or e<best[0]: best=(e,u,v)
        if best is None: print(f,s,'NO CUSHION'); new.append(s); continue
        u,v=best[1:]; g=v; fr=next((q*.02 for q in R(0,60) if top(u,v+q*.02)<-.03),.3) # how far the cushion goes in front of him
        t=max(0.,fr-.30) # his knees bend at the front edge
        new.append([round(s[0]+rx*u+fx*(v+t),3),s[1],round(s[2]+rz*u+fz*(v+t),3),s[3]]); print(f[5:-5],s,'moved',round(u,2),round(v+t,2),'front',round(fr,2))
    d['seats']=new; json.dump(d,open(f,'w'))
