class_name Vehicle extends CharacterBody3D
## Cars, bikes, helicopters and planes. Every one of them can fly.
const D:={ # label, kind, half-size, top speed, fly speed, sound
"royal":["Sheru Royale","car",Vector3(1.02,.85,2.8),64,85],"super":["Tufaan GT","car",Vector3(1.04,.6,2.3),96,135],"hyper":["Bijli Hyper","car",Vector3(1.05,.62,2.3),112,160],"coupe":["Cheetah 900","car",Vector3(.96,.66,2.25),88,125],"boxy":["Pahad Boss","car",Vector3(.99,1.,2.35),58,82],"legend":["Legend 4x4","car",Vector3(.97,.95,2.42),62,86],"sedan":["Shaan Sport","car",Vector3(.96,.72,2.42),78,108],"classic":["Maharaja 1938","car",Vector3(.95,.85,2.55),50,80],"police":["Jungle Police","car",Vector3(.99,1.05,2.35),66,92],
"cruiser":["Goli Classic","bike",Vector3(.35,.6,1.1),60,85],"sportbike":["Katana K1","bike",Vector3(.35,.6,1.1),94,130],
"heli":["Royal Helicopter","heli",Vector3(1.1,1.6,2.6),14,70],"jet":["Sheru Private Jet","plane",Vector3(1.6,1.6,7.),30,150],"fighter":["Lion Fighter","plane",Vector3(1.4,1.4,6.),36,230],"plane":["Sky Plane","plane",Vector3(1.,1.2,3.6),26,85]}
# where the driver sits: hip point, size, and for bikes how far he leans, plus the hand grips and foot pegs
const SEAT:={"royal":[Vector3(-.4,.68,0),1.],"super":[Vector3(-.36,.29,0),.85],"hyper":[Vector3(-.36,.33,.05),.88],"coupe":[Vector3(-.36,.38,0),.92],"boxy":[Vector3(-.42,.98,.25),1.],"police":[Vector3(-.42,.98,.25),1.],"legend":[Vector3(-.4,.87,.05),1.],"sedan":[Vector3(-.37,.45,-.05),.96],"classic":[Vector3(-.3,.69,-.5),1.],
"heli":[Vector3(0,1.38,1.),1.],"jet":[Vector3(0,1.6,6.35),1.],"fighter":[Vector3(0,1.88,3.2),1.],"plane":[Vector3(0,1.38,.75),1.],
"cruiser":[Vector3(0,1.03,-.14),1.,.2,Vector3(.355,1.12,.4),Vector3(.21,.37,.2)],"sportbike":[Vector3(0,1.05,-.18),1.,.45,Vector3(.355,1.04,.4),Vector3(.21,.455,-.25)]}
var glass:=[]
func seat(pl:Node3D,ch:Chara)->void:
	var s:Array=SEAT[id]; var k:float=s[1]; var root:Vector3=s[0]-Vector3(0,ch.hipy*k,0); var bike:=kind=="bike"
	ch.scale=Vector3.ONE*k; pl.global_basis=vis.global_basis.orthonormalized(); pl.global_position=vis.to_global(root); ch.spd=0.; ch.pose="ride" if bike else "drive"; ch.lean=s[2] if bike else -.1
	for sd in [1.,-1.]:
		var q:Vector3=Vector3(sd*s[3].x,s[3].y,s[3].z) if bike else s[0]+Vector3(sd*.15,.4,.4)*k
		ch.ik["handL" if sd>0 else "handR"]=(q-root)/k
		if bike: ch.ik["footL" if sd>0 else "footR"]=Vector3(sd*s[4].x,s[4].y,s[4].z)-root
# the seat next to him; on a bike and in a one-man cockpit, the place behind him
func seat_son(x:Node3D,ch:Chara,k_:float)->void:
	var s:Array=SEAT[id]; var bike:=kind=="bike"; var root:Vector3=SON.get(id,Vector3(-s[0].x,s[0].y+.1,s[0].z)); var at:=root-Vector3(0,ch.hipy,0); ch.spd=0.; ch.pose="ride" if bike else "drive"; ch.lean=.16 if bike else -.06
	for sd in [1.,-1.]:
		ch.ik["handL" if sd>0 else "handR"]=(root+(Vector3(sd*.2,.22,.36) if bike else Vector3(sd*.13,.13,.3)))-at
		if bike: ch.ik["footL" if sd>0 else "footR"]=root+Vector3(sd*.25,-.38,.16)-at
	var to_:=vis.global_transform.orthonormalized()*Transform3D(Basis(),at)
	x.global_transform=to_ if k_>=1. else Transform3D(x.global_basis.orthonormalized().slerp(to_.basis,k_),x.global_position.lerp(to_.origin,k_)+Vector3(0,sin(k_*PI)*.35,0))
const SON:={"cruiser":Vector3(0,1.1,-.6),"sportbike":Vector3(0,1.16,-.62),"heli":Vector3(.47,1.36,.98),"jet":Vector3(.4,1.6,6.42),"fighter":Vector3(0,1.98,2.3),"plane":Vector3(0,1.66,-.05)}
func clear_glass()->void:
	for g in glass: g[0].set_surface_override_material(g[1],m.world.clear_glass())
var m; var id:=""; var kind:=""; var hs:Vector3; var vis:Node3D; var wheels:=[]; var rot:=[]; var speed:=0.; var flying:=false; var driver:=false; var hp:=6; var wreck:=false; var burn:=-1.; var fire; var smoke; var bits:=[]; var gone:=0.; var ai:=""; var steer:=0.; var vy:=0.; var roll:=0.; var pit:=0.; var col:=Color.WHITE; var spin:=0.; var knock:=Vector3.ZERO; var wr:=.4; var glow:Node3D; var jets:Node3D; var nitro:=false; var leaf_t:=0; var full:=1.; var idle:=0.; var tar:Vector3; var look_t:=randi()%5; var near:=[]; var nodeA:Vector2i; var nodeB:Vector2i; var state:=0; var cops:=0; var blink:=0.; var strobe:=[]; var pm:ShaderMaterial
func setup(mm,n:String,c:=Color("f4f0e6"),gold:=false)->Vehicle:
	m=mm; id=n; kind=D[n][1]; hs=D[n][2]; col=c; collision_layer=4; collision_mask=1|4|64|128; motion_mode=MOTION_MODE_GROUNDED; floor_snap_length=.3; safe_margin=.02
	vis=Node3D.new(); add_child(vis); var s:Node3D=m.world.scene("v_"+n); vis.add_child(s)
	pm=m.world.sm("fused",""); pm.set_shader_parameter("paint",Color("f5a21c") if gold else c); pm.set_shader_parameter("gold",1. if gold else 0.); pm.set_shader_parameter("night",m.world.night)
	for q in s.find_children("*","MeshInstance3D",true,false):
		var bi=q.mesh.get_surface_count()
		for i in bi:
			var mt=q.mesh.surface_get_material(i)
			if mt and mt.resource_name=="fused": q.set_surface_override_material(i,pm)
			if mt and mt.resource_name=="glass": glass.append([q,i])
		q.visibility_range_end=[170.,220.,260.][m.tier]
		if q.name.begins_with("wheel"): q.visibility_range_end=[75.,95.,110.][m.tier]; q.cast_shadow=0; wheels.append(q); wr=q.position.y
		elif q.name.contains("rotor") or q.name.begins_with("prop"): rot.append(q)
	var cs:=CollisionShape3D.new(); var b:=BoxShape3D.new(); b.size=Vector3(hs.x*2,hs.y*2-.04,hs.z*2); cs.shape=b; cs.position.y=hs.y; add_child(cs)
	# golden thrusters that open in flying mode
	glow=Node3D.new(); vis.add_child(glow); glow.visible=false
	if kind=="car" or kind=="bike":
		for x in [-1,1]: for z in [-1,1]:
			var f:=MeshInstance3D.new(); var cm:=CylinderMesh.new(); cm.top_radius=.24 if kind=="car" else .1; cm.bottom_radius=.02; cm.height=.9; cm.radial_segments=10; cm.rings=1; f.mesh=cm; f.material_override=m.flame; f.position=Vector3(x*hs.x*.75,-.1,z*hs.z*.6); f.cast_shadow=0; glow.add_child(f)
	# two blue flames out of the back while the nitro is on
	jets=Node3D.new(); vis.add_child(jets); jets.visible=false
	if kind=="car" or kind=="bike":
		for x in ([-1.,1.] if kind=="car" else [1.]):
			var f:=MeshInstance3D.new(); var cm:=CylinderMesh.new(); cm.top_radius=.11 if kind=="car" else .075; cm.bottom_radius=.01; cm.height=1.15; cm.radial_segments=10; cm.rings=1; f.mesh=cm; f.material_override=m.blueflame; f.rotation.x=PI/2; f.position=Vector3(x*(hs.x*.55 if kind=="car" else .19),.4 if kind=="car" else .5,-hs.z-.5); f.cast_shadow=0; jets.add_child(f)
	return self
func label()->String: return D[id][0]
func toggle_fly()->void:
	flying=not flying; m.sfx("whoosh",0)
	if flying: vy=7.
	m.hud.toast("%s is flying"%label() if flying else "Landing mode")
# the nitro makes him faster still; it comes in and fades out softly
func most()->float: return D[id][4] if flying else D[id][3]
func drive(dt:float,inp:Vector2,up:bool,down:bool,nos:=false)->void:
	nos=nos and inp.y>=0.; if nos: inp.y=1.
	if nos and not nitro: m.sfx("whoosh",-3.,1.35)
	var want_:=absf(speed); nitro=nos; full=move_toward(full,1.4 if nos else 1.,dt*(1.6 if nos else .35)); var top:float=most()*full; var f:=global_basis.z; f.y=0; f=f.normalized()
	if kind=="heli" or kind=="plane":
		if not flying and (up or (kind=="plane" and speed>D[id][3]*.8)): flying=true; vy=5.; m.sfx("whoosh",0)
	if flying:
		var ac:float=top*(.75 if nos else .45); speed=move_toward(speed,inp.y*top*(1. if inp.y>0 else .35),dt*(ac if inp.y!=0 else top*.22))
		vy=lerpf(vy,(22. if up else 0.)-(20. if down else 0.),1-exp(-dt*3.)); rotate_y(-inp.x*dt*(1.5 if kind!="plane" else 1.15)); roll=lerpf(roll,inp.x*.55,1-exp(-dt*4.)); pit=lerpf(pit,(-vy*.022)+(speed/top*.12 if kind=="heli" else 0.),1-exp(-dt*4.))
		if global_position.y>420: vy=minf(vy,0)
		velocity=f*speed+Vector3(0,vy,0); move_and_slide()
		if is_on_wall():
			var hv:=Vector2(get_real_velocity().x,get_real_velocity().z).length(); if want_-hv>9.: m.sfx("crash",clampf((want_-hv)*.4-10.,-8.,1.)); m.shake=minf(.5,want_*.012)
			speed=signf(speed)*minf(absf(speed),hv+1.)
		if down and is_on_floor(): flying=false; m.hud.toast("Landed")
	else:
		var br:=down; var boost:=1.
		if inp.y>0: speed=move_toward(speed,top*boost*inp.y,dt*(top*(.5 if nos else .27)*(1.25-clampf(speed/top,0,1))+6.) if speed>=0 else dt*45.)
		elif inp.y<0: speed=move_toward(speed,-14.,dt*(48. if speed>0 else 14.))
		else: speed=move_toward(speed,0,dt*9.)
		if br: speed=move_toward(speed,0,dt*60.)
		steer=lerpf(steer,-inp.x,1-exp(-dt*lerpf(7.,4.,clampf(absf(speed)/80.,0,1)))); var g:=clampf(absf(speed)/9.,0,1)*lerpf(1.,.42,clampf(absf(speed)/60.,0,1))*lerpf(1.,.7,clampf((absf(speed)-60.)/80.,0,1)); rotate_y(steer*g*2.1*dt*signf(speed) if speed!=0 else 0.)
		vy=-.4 if is_on_floor() else vy-26.*dt; roll=lerpf(roll,(-steer*.55 if kind=="bike" else steer*.05)*g,1-exp(-dt*7.)); pit=lerpf(pit,0,1-exp(-dt*6.))
		velocity=f*speed+Vector3(0,vy,0); var want:=absf(speed); move_and_slide(); 
		if is_on_wall():
			var hv:=Vector2(get_real_velocity().x,get_real_velocity().z).length()
			if want-hv>9.: m.sfx("crash",clampf((want-hv)*.4-10.,-8.,1.)); m.shake=minf(.5,want*.012)
			speed=signf(speed)*minf(absf(speed),hv+1.)
	for i in get_slide_collision_count():
		var o=get_slide_collision(i).get_collider()
		if (o==m.world.trunks or o==m.world.crowns) and want_>14. and Time.get_ticks_msec()>leaf_t: # leaves come down from a tree that was hit
			leaf_t=Time.get_ticks_msec()+400; m.burst(get_slide_collision(i).get_position()+Vector3(0,2.2,0),Color(.24,.42,.12),16,5.,.09,1.1)
		if o is Vehicle and absf(speed)>9.: o.bump(f*speed*.7)
func bump(v:Vector3)->void:
	if driver or wreck: return
	ai=""; knock=v+Vector3(0,absf(v.length())*.16,0); spin=randf_range(-3,3)
func hit(n:int)->void:
	if driver or wreck: return
	m.crime(1,global_position); hurt(n)
# the more it is hit, the worse it looks: smoke, then flames, then the explosion
func hurt(n:int)->void:
	if driver or wreck: return
	hp-=n; pit+=randf_range(-.02,.02); roll+=randf_range(-.04,.04)
	if hp<=3 and not smoke: smoke=m.fx.burner("trail",vis,front())
	if hp<=0 and burn<0.: burn=.55; fire=m.fx.burner("flame",vis,front()); m.sfx("whoosh",-6,.7)
func front()->Vector3: return Vector3(0,hs.y*1.35,hs.z*.62) if kind=="car" else Vector3(0,hs.y*1.1,0)
func explode()->void:
	if wreck or driver: return
	wreck=true; burn=-1.; ai=""; flying=false; speed=0.; m.vehicles.erase(self); m.boom(global_position+Vector3.UP,self)
	# it does not vanish: it is thrown up, comes down as a burnt wreck and goes on burning
	for q in vis.find_children("*","MeshInstance3D",true,false):
		if q.get_parent()==glow or q is CPUParticles3D: continue
		for i in q.mesh.get_surface_count(): var mt=q.mesh.surface_get_material(i); q.set_surface_override_material(i,m.world.burnt(mt!=null and mt.resource_name.contains("glass")))
	glow.visible=false; knock=Vector3(randf_range(-2.5,2.5),10.5 if kind=="car" else 12.5,randf_range(-2.5,2.5)); spin=randf_range(1.2,2.4)*(1 if randf()<.5 else -1); tum=Vector2(randf_range(-.5,.5),randf_range(-.5,.5)); gone=0.
	if not fire: fire=m.fx.burner("flame",vis,front())
	fire.position=Vector3(0,hs.y*1.8,hs.z*.12); fire.scale=Vector3(1.6,1.,2.2)
	if not smoke: smoke=m.fx.burner("trail",vis,front())
	for q in wheels.slice(0,3 if kind=="car" else 1): # wheels fly off
		var g:Transform3D=q.global_transform; q.reparent(m,true); q.global_transform=g; q.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; bits.append([q,(g.origin-global_position).normalized()*randf_range(5,9)+Vector3(0,randf_range(6,11),0),randf_range(6,14)])
	wheels=wheels.slice(3 if kind=="car" else 1)
var tum:=Vector2.ZERO; var air:=true
func wrecked(dt:float)->void:
	gone+=dt
	if knock!=Vector3.ZERO:
		knock.y-=24.*dt; velocity=knock; rotate_y(spin*dt*(1. if air else 0.)); move_and_slide()
		if air: pit+=tum.x*dt; roll+=tum.y*dt
		if is_on_floor() and knock.y<0.:
			if air and knock.y<-3.: air=false; m.sfx("crash",-3,.85); m.fx.puffs("dust",12,global_position+Vector3(0,.2,0),.8,.8)
			knock.y=0.; knock.x*=1-dt*6.; knock.z*=1-dt*6.; if knock.length()<.4 or gone>6.: knock=Vector3.ZERO
	if not air: pit=lerpf(pit,0.,dt*8.); roll=lerpf(roll,.06,dt*8.)
	vis.rotation=Vector3(pit,0,roll)
	for b in bits:
		var q:Node3D=b[0]; if b[1]==Vector3.ZERO: continue
		b[1].y-=20.*dt; q.global_position+=b[1]*dt; q.rotate(Vector3(b[1].z,.01,-b[1].x).normalized(),b[2]*dt)
		if q.global_position.y<wr and b[1].y<0.: q.global_position.y=wr; b[1]*=Vector3(.6,-.4,.6); b[2]*=.5; if b[1].length()<.9: b[1]=Vector3.ZERO
	if gone>9. and fire: m.fx.quench(fire); fire=null
	if gone>15. and smoke: m.fx.quench(smoke); smoke=null
	if gone>40. or gone>18. and (m.cam.is_position_behind(global_position) or global_position.distance_to(m.focus)>120.): scrap()
func scrap()->void:
	for q in [fire,smoke]: if q: m.fx.quench(q)
	for b in bits: b[0].queue_free()
	bits=[]; fire=null; smoke=null; m.vehicles.erase(self); queue_free()
func look(dt:float)->void:
	vis.rotation=Vector3(pit,0,roll*(1. if flying or kind=="bike" else 1.)); 
	for w in wheels: w.rotate_object_local(Vector3.RIGHT,speed*dt/wr)
	var on:=1. if driver or flying else 0.; idle=lerpf(idle,on,1-exp(-dt*1.2))
	for r in rot: r.rotate_object_local(Vector3.UP if r.name.begins_with("rotor") else (Vector3.RIGHT if r.name.begins_with("tail") else Vector3.BACK),idle*dt*24.)
	glow.visible=flying
	jets.visible=nitro and driver
	if jets.visible: jets.scale=Vector3(1,1,1.+sin(Time.get_ticks_msec()*.06)*.16)
	if flying: glow.scale=Vector3.ONE*(1.+sin(Time.get_ticks_msec()*.05)*.12)
func _physics_process(dt:float)->void:
	if wreck: wrecked(dt); return
	if burn>0.: burn-=dt; if burn<=0.: explode(); return
	if driver: look(dt); return
	var far:=global_position.distance_squared_to(m.focus)
	if knock.length()>.6:
		velocity=knock; rotate_y(spin*dt); knock.x*=1-dt*1.6; knock.z*=1-dt*1.6; knock.y-=24.*dt; spin*=1-dt; move_and_slide()
		if is_on_floor(): knock.y=0; knock*=1-dt*1.5
		look(dt); return
	if ai=="traffic" or ai=="chase":
		if ai=="traffic" and far>300*300: return
		m.road_ai(self,dt); look(dt); return
	if ai=="orbit": return
	if flying: flying=false
	if far<200*200 and (not is_on_floor() or absf(speed)>.1): speed=move_toward(speed,0,dt*12); vy=-.4 if is_on_floor() else vy-26.*dt; roll=lerpf(roll,0,dt*4); pit=lerpf(pit,0,dt*4); velocity=global_basis.z*speed+Vector3(0,vy,0); move_and_slide(); look(dt)
	idle=lerpf(idle,0.,dt)
