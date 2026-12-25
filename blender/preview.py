import bpy,sys,os,math
"""contact sheet of GLBs: preview.py out.png cols a.glb b.glb ..."""
out,cols=sys.argv[1],int(sys.argv[2]); fs=sys.argv[3:]
gap=float(os.environ.get('GAP','1.1')); H=float(os.environ.get('HH','2.5')); ang=float(os.environ.get('ANG','-20'))
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
for i,f in enumerate(fs):
    b=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f); e=bpy.data.objects.new('e',None); sc.collection.objects.link(e)
    for o in set(bpy.data.objects)-b-{e}:
        if o.name.startswith('Icosphere'): o.hide_render=True
        if not o.parent: o.parent=e
    e.location=((i%cols)*gap,0,-(i//cols)*H); e.rotation_euler=(0,0,math.radians(ang if 'TURN' not in os.environ else [0,180,-90,90][i%4]))
rows=(len(fs)-1)//cols+1
c=bpy.data.cameras.new('c'); c.type='ORTHO'; W=cols*gap; T=rows*H; c.ortho_scale=max(W,T); co=bpy.data.objects.new('c',c); sc.collection.objects.link(co); sc.camera=co
co.location=((cols-1)*gap/2,-60,H/2-(rows-1)*H/2-.05+6); co.rotation_euler=(math.radians(90-5.7),0,0); c.clip_end=500
l=bpy.data.lights.new('s','SUN'); l.energy=2.2; lo=bpy.data.objects.new('s',l); lo.rotation_euler=(.8,.3,-.4); sc.collection.objects.link(lo)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.45,.55,.7,1)
sc.render.engine='CYCLES'; sc.cycles.samples=20; sc.cycles.use_denoising=False; sc.view_settings.view_transform='Standard'
R=1400; sc.render.resolution_x=int(R*W/max(W,T)); sc.render.resolution_y=int(R*T/max(W,T)); sc.render.filepath=out; bpy.ops.render.render(write_still=True)
