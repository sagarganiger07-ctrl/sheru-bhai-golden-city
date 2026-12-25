import bpy,math,sys
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath='/home/user/sheru_game/models/sheru.glb'); s=bpy.context.scene
for o in s.objects: print(o.name,o.type,tuple(round(v,2) for v in o.dimensions))
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type=='BSDF_PRINCIPLED': n.inputs['Roughness'].default_value=.6
def light(loc,e,size,col):
    l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=size; l.color=col; o=bpy.data.objects.new('l',l); s.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector((0,0,1.75))-Vector(loc)).to_track_quat('-Z','Y').to_euler()
light((-1.6,-2.6,2.9),85,1.2,(1,.98,.95)); light((2.2,-1.2,2.0),22,1.5,(1,.78,.45)); light((.4,2.0,2.8),190,1.,(1,.72,.25)); light((-2.2,1.2,2.2),60,.8,(1,.8,.45))
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.5,.45,.42,1); w.node_tree.nodes['Background'].inputs[1].default_value=.5
c=bpy.data.cameras.new('c'); c.lens=138; o=bpy.data.objects.new('c',c); s.collection.objects.link(o); o.location=(-.75,-3.0,1.62); o.rotation_euler=(Vector((.02,0,1.62))-o.location).to_track_quat('-Z','Y').to_euler(); s.camera=o
s.render.engine='CYCLES'; s.cycles.samples=40; s.cycles.use_denoising=False; s.render.film_transparent=True; s.render.resolution_x=s.render.resolution_y=1024; s.view_settings.view_transform='Standard'; s.render.filepath=sys.argv[-1]; bpy.ops.render.render(write_still=True)
