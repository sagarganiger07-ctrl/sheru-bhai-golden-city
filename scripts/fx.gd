class_name Fx extends Node3D
## Bullets, sparks, fire, smoke and explosions. Every piece is used again and again, so shooting never slows the game down.
var m; var free_:={}; var puff:Texture2D; var mats:={}; var lights:=[]; var li:=0; var count:=0
func setup(mm)->Fx:
	m=mm; physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; puff=load("res://puff.png"); return self
# ---- small solid bits: sparks, gold dust, water drops ----
func burst(p:Vector3,c:Color,n:int,sp:float,size:float,life:float,grav:=-9.)->void:
	if m.tier==0 and n>10: n=int(n*.6)
	var q:CPUParticles3D=take("b%d"%n,func(): return make_burst(n)); var mt:StandardMaterial3D=q.mesh.surface_get_material(0); mt.albedo_color=c; q.scale_amount_min=size; q.scale_amount_max=size
	q.lifetime=life; q.initial_velocity_min=sp*.3; q.initial_velocity_max=sp; q.gravity=Vector3(0,grav,0); play(q,p,life)
func make_burst(n:int)->CPUParticles3D:
	var q:=base(n,1.); q.direction=Vector3.UP; q.spread=180; var sm:=SphereMesh.new(); sm.radius=1.; sm.height=2.; sm.radial_segments=8; sm.rings=4; var mt:=StandardMaterial3D.new(); mt.shading_mode=0; mt.transparency=1; sm.material=mt; q.mesh=sm
	var cv:=Curve.new(); cv.add_point(Vector2(0,1)); cv.add_point(Vector2(1,0)); q.scale_amount_curve=cv; return q
func base(n:int,life:float)->CPUParticles3D:
	var q:=CPUParticles3D.new(); q.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; q.emitting=false; q.amount=n; q.one_shot=true; q.explosiveness=1.; q.lifetime=life; q.cast_shadow=0; q.local_coords=false; add_child(q); count+=1; return q
func take(k:String,mk:Callable)->Node3D:
	var L:Array=free_.get_or_add(k,[]); var q:Node3D=L.pop_back() if L.size() else mk.call(); q.set_meta("k",k); q.visible=true; return q
func give(q:Node3D)->void: q.visible=false; free_[q.get_meta("k")].append(q)
func play(q:CPUParticles3D,p:Vector3,life:float)->void:
	q.global_position=p; q.restart(); q.emitting=true; get_tree().create_timer(life+.15,false).timeout.connect(give.bind(q))
# ---- soft clouds that change colour while they live: fire turns into smoke ----
const LOOK:={ # colours over time, size at birth and at the end, seconds, speed, rise, glowing
"flash":[["fff6d8ff","ffd070ff","ff8a2000"],3.4,7.5,.2,.5,0.,true],
"fire":[["fff0b0ff","ffb02eff","f2600fee","8a2a0a99","2a201c00"],2.1,5.2,1.0,10.,3.2,true],
"smoke":[["3a302800","2c2724dd","2b2928c4","3c3a3988","55555500"],2.6,7.8,3.6,4.6,2.8,false],
"dust":[["c9b58e00","cbb893aa","cfc0a266","d8ccb400"],.7,3.2,1.1,6.5,.3,false],
"flame":[["ffe9a000","ffb937ff","f56a12ee","9a300a66","30201800"],1.7,.6,.85,.7,4.2,true],
"spray":[["ffffff00","f4fbffcc","e6f3f866","ffffff00"],1.1,3.4,.9,6.,-3.,false],
"trail":[["40383200","332e2bbb","3f3c3b88","5a585700"],.85,3.6,2.8,.5,2.6,false]}
func cloud(k:String,n:int,wide:float)->CPUParticles3D:
	var o:Array=LOOK[k]; var q:=base(n,o[3]); q.direction=Vector3.UP; q.spread=180. if k in ["fire","smoke","flash","dust"] else 25.; q.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius=wide; q.initial_velocity_min=o[4]*.25; q.initial_velocity_max=o[4]; q.damping_min=o[4]*.9; q.damping_max=o[4]*1.4; q.gravity=Vector3(0,o[5],0)
	q.angle_min=-180; q.angle_max=180; q.angular_velocity_min=-35; q.angular_velocity_max=35; q.anim_offset_min=0.; q.anim_offset_max=1.; q.lifetime_randomness=.35
	if k=="dust": q.flatness=.85
	var g:=Gradient.new(); var L:Array=o[0]; g.offsets=PackedFloat32Array(range(L.size()).map(func(i): return float(i)/(L.size()-1))); g.colors=PackedColorArray(L.map(func(c): return Color(c))); q.color_ramp=g
	var cv:=Curve.new(); cv.max_value=8.; cv.add_point(Vector2(0,o[1]),0,(o[2]-o[1])*2.); cv.add_point(Vector2(1,o[2])); q.scale_amount_curve=cv; q.scale_amount_min=.75; q.scale_amount_max=1.2
	var mk:="glow" if o[6] else "soft"
	if not mats.has(mk):
		var mt:=StandardMaterial3D.new(); mt.shading_mode=0; mt.transparency=1; mt.albedo_texture=puff; mt.vertex_color_use_as_albedo=true; mt.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; mt.particles_anim_h_frames=2; mt.particles_anim_v_frames=2; mt.particles_anim_loop=false; mt.billboard_keep_scale=true; mt.disable_fog=o[6]
		if o[6]: mt.albedo_color=Color(1.6,1.45,1.3)
		mats[mk]=mt
	var qm:=QuadMesh.new(); qm.material=mats[mk]; q.mesh=qm; return q
func puffs(k:String,n:int,p:Vector3,wide:=.5,scale_:=1.)->void:
	if m.tier==0: n=maxi(1,int(n*.65))
	var q:CPUParticles3D=take(k+str(n),func(): return cloud(k,n,wide)); q.scale_amount_min=.75*scale_; q.scale_amount_max=1.2*scale_; play(q,p,LOOK[k][3])
# ---- a bullet that can be seen flying, straight from the barrel to what it hits ----
func bullet(a:Vector3,b:Vector3,c:Color,then=null)->void:
	var L:=a.distance_to(b); if L<.3:
		if then: then.call()
		return
	var q:MeshInstance3D=take("shot",make_shot); q.material_override.set("albedo_color",c); var len_:=minf(5.,L*.5); var d:=(b-a)/L; q.scale=Vector3.ONE; q.look_at_from_position(a+d*len_*.5,b,Vector3.UP if absf(d.y)<.98 else Vector3.RIGHT); q.scale=Vector3(1,1,len_)
	var tm:=clampf(L/190.,.06,.45); var tw:=create_tween().set_process_mode(Tween.TWEEN_PROCESS_IDLE); tw.tween_property(q,"global_position",b-d*len_*.5,tm); tw.tween_callback(func(): give(q); if then: then.call())
func make_shot()->MeshInstance3D:
	var q:=MeshInstance3D.new(); q.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; var bm:=BoxMesh.new(); bm.size=Vector3(.07,.07,1.); q.mesh=bm; var mt:=StandardMaterial3D.new(); mt.shading_mode=0; mt.blend_mode=1; mt.transparency=1; q.material_override=mt; q.cast_shadow=0; add_child(q); count+=1; return q
# ---- light of a shot or a blast ----
func light(p:Vector3,power:float,range_:float,secs:float)->void:
	if m.tier==0: return
	if lights.is_empty(): for i in 2: var o:=OmniLight3D.new(); o.shadow_enabled=false; o.light_color=Color("ffb45a"); o.visible=false; o.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(o); lights.append([o,null])
	li=(li+1)%2; var L:Array=lights[li]; if L[1]: L[1].kill()
	L[0].global_position=p; L[0].omni_range=range_; L[0].light_energy=power; L[0].visible=true; L[1]=create_tween(); L[1].tween_property(L[0],"light_energy",0.,secs); L[1].tween_callback(func(): L[0].visible=false)
# ---- the big one ----
func blast(p:Vector3,k:=1.)->void:
	puffs("flash",3,p,.3,k); puffs("fire",20,p,1.2,k); puffs("smoke",14,p+Vector3(0,1.6,0),1.3,k); puffs("dust",12,Vector3(p.x,maxf(p.y-1.,.1),p.z),1.,k)
	burst(p,Color(1.,.72,.25),16,19.*k,.07,1.1,-14.); burst(p,Color(.09,.085,.08),12,13.*k,.13,1.5,-20.); light(p+Vector3(0,1.5,0),9.,26.,.7); ring(p,k)
func ring(p:Vector3,k:float)->void:
	if p.y>4. or m.world.on_water(p): return
	var q:MeshInstance3D=take("ring",func():
		var o:=MeshInstance3D.new(); o.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; var t:=TorusMesh.new(); t.inner_radius=.82; t.outer_radius=1.; t.rings=28; t.ring_segments=4; o.mesh=t; var mt:=StandardMaterial3D.new(); mt.shading_mode=0; mt.transparency=1; o.material_override=mt; o.cast_shadow=0; add_child(o); count+=1; return o)
	var mt2:StandardMaterial3D=q.material_override; mt2.albedo_color=Color(1.,.86,.6,.55); q.global_position=Vector3(p.x,.12,p.z); q.scale=Vector3(1,.12,1); var tw:=create_tween().set_parallel(); tw.tween_property(q,"scale",Vector3(9.*k,.12,9.*k),.38).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(mt2,"albedo_color:a",0.,.38); tw.chain().tween_callback(give.bind(q))
# a ring that runs outward over the water
func wave_ring(p:Vector3,k:float)->void:
	var q:MeshInstance3D=take("wring",func():
		var o:=MeshInstance3D.new(); o.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; var t:=TorusMesh.new(); t.inner_radius=.93; t.outer_radius=1.; t.rings=36; t.ring_segments=4; o.mesh=t; var mt:=StandardMaterial3D.new(); mt.shading_mode=0; mt.transparency=1; o.material_override=mt; o.cast_shadow=0; add_child(o); count+=1; return o)
	var mt2:StandardMaterial3D=q.material_override; mt2.albedo_color=Color(.9,.97,1.,.2); q.global_position=p; q.scale=Vector3(.4,.06,.4); var r:=1.6+k*1.9; var tw:=create_tween().set_parallel(); tw.tween_property(q,"scale",Vector3(r,.05,r),.8+k*.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(mt2,"albedo_color:a",0.,.8+k*.25); tw.chain().tween_callback(give.bind(q))
# ---- fire or smoke that stays on something until it is taken away ----
func burner(k:String,on_:Node3D,at:Vector3)->CPUParticles3D:
	var n:=int({"flame":24,"trail":13}[k]*(1. if m.tier>0 else .65)); var q:CPUParticles3D=take(k+"_on"+str(n),func(): var o:=cloud(k,n,.55); o.one_shot=false; o.explosiveness=0.; return o); q.reparent(on_,false); q.transform=Transform3D(Basis(),at); q.restart(); q.emitting=true; return q
func quench(q)->void:
	if not is_instance_valid(q): return
	q.emitting=false; q.reparent(self,true); get_tree().create_timer(3.,false).timeout.connect(func(): if is_instance_valid(q): give(q))
