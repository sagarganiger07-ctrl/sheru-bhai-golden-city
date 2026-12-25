class_name Vehicle extends CharacterBody3D
## Cars, bikes, helicopters and planes. Every one of them can fly.
const D:={ # label, kind, half-size, top speed, fly speed, sound
"royal":["Sheru Royale","car",Vector3(1.02,.85,2.8),48,75],"super":["Tufaan GT","car",Vector3(1.04,.6,2.3),82,120],"hyper":["Bijli Hyper","car",Vector3(1.05,.62,2.3),95,140],"coupe":["Cheetah 900","car",Vector3(.96,.66,2.25),74,110],"boxy":["Pahad Boss","car",Vector3(.99,1.,2.35),46,72],"legend":["Legend 4x4","car",Vector3(.97,.95,2.42),50,76],"sedan":["Shaan Sport","car",Vector3(.96,.72,2.42),64,95],"classic":["Maharaja 1938","car",Vector3(.95,.85,2.55),40,70],"police":["Jungle Police","car",Vector3(.99,1.05,2.35),54,80],
"cruiser":["Goli Classic","bike",Vector3(.35,.6,1.1),46,70],"sportbike":["Katana K1","bike",Vector3(.35,.6,1.1),78,105],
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
func clear_glass()->void:
	for g in glass: g[0].set_surface_override_material(g[1],m.world.clear_glass())
var m; var id:=""; var kind:=""; var hs:Vector3; var vis:Node3D; var wheels:=[]; var rot:=[]; var speed:=0.; var flying:=false; var driver:=false; var hp:=3; var ai:=""; var steer:=0.; var vy:=0.; var roll:=0.; var pit:=0.; var col:=Color.WHITE; var spin:=0.; var knock:=Vector3.ZERO; var wr:=.4; var glow:Node3D; var idle:=0.; var tar:Vector3; var nodeA:Vector2i; var nodeB:Vector2i; var state:=0; var cops:=0; var blink:=0.; var strobe:=[]; var pm:ShaderMaterial
func setup(mm,n:String,c:=Color("f4f0e6"),gold:=false)->Vehicle:
	m=mm; id=n; kind=D[n][1]; hs=D[n][2]; col=c; collision_layer=4; collision_mask=1|4; motion_mode=MOTION_MODE_GROUNDED; floor_snap_length=.3; safe_margin=.02
	vis=Node3D.new(); add_child(vis); var s:Node3D=m.world.scene("v_"+n); vis.add_child(s)
	pm=m.world.sm("fused",""); pm.set_shader_parameter("paint",Color("f5a21c") if gold else c); pm.set_shader_parameter("gold",1. if gold else 0.); pm.set_shader_parameter("night",m.world.night)
	for q in s.find_children("*","MeshInstance3D",true,false):
		var bi=q.mesh.get_surface_count()
		for i in bi:
			var mt=q.mesh.surface_get_material(i)
			if mt and mt.resource_name=="fused": q.set_surface_override_material(i,pm)
			if mt and mt.resource_name=="glass": glass.append([q,i])
		q.visibility_range_end=260.
		if q.name.begins_with("wheel"): q.visibility_range_end=110.; q.cast_shadow=0; wheels.append(q); wr=q.position.y
		elif q.name.contains("rotor") or q.name.begins_with("prop"): rot.append(q)
	var cs:=CollisionShape3D.new(); var b:=BoxShape3D.new(); b.size=Vector3(hs.x*2,hs.y*2-.04,hs.z*2); cs.shape=b; cs.position.y=hs.y; add_child(cs)
	# golden thrusters that open in flying mode
	glow=Node3D.new(); vis.add_child(glow); glow.visible=false
	if kind=="car" or kind=="bike":
		for x in [-1,1]: for z in [-1,1]:
			var f:=MeshInstance3D.new(); var cm:=CylinderMesh.new(); cm.top_radius=.24 if kind=="car" else .1; cm.bottom_radius=.02; cm.height=.9; cm.radial_segments=10; cm.rings=1; f.mesh=cm; f.material_override=m.flame; f.position=Vector3(x*hs.x*.75,-.1,z*hs.z*.6); f.cast_shadow=0; glow.add_child(f)
	return self
func label()->String: return D[id][0]
func toggle_fly()->void:
	flying=not flying; m.sfx("whoosh",0)
	if flying: vy=7.
	m.hud.toast("%s is flying"%label() if flying else "Landing mode")
func drive(dt:float,inp:Vector2,up:bool,down:bool)->void:
	var top:float=D[id][4] if flying else D[id][3]; var f:=global_basis.z; f.y=0; f=f.normalized()
	if kind=="heli" or kind=="plane":
		if not flying and (up or (kind=="plane" and speed>D[id][3]*.8)): flying=true; vy=5.; m.sfx("whoosh",0)
	if flying:
		var ac:float=top*.45; speed=move_toward(speed,inp.y*top*(1. if inp.y>0 else .35),dt*(ac if inp.y!=0 else top*.22))
		vy=lerpf(vy,(22. if up else 0.)-(20. if down else 0.),1-exp(-dt*3.)); rotate_y(-inp.x*dt*(1.5 if kind!="plane" else 1.15)); roll=lerpf(roll,inp.x*.55,1-exp(-dt*4.)); pit=lerpf(pit,(-vy*.022)+(speed/top*.12 if kind=="heli" else 0.),1-exp(-dt*4.))
		if global_position.y>420: vy=minf(vy,0)
		velocity=f*speed+Vector3(0,vy,0); move_and_slide()
		if down and is_on_floor(): flying=false; m.hud.toast("Landed")
	else:
		var br:=down; var boost:=1.
		if inp.y>0: speed=move_toward(speed,top*boost*inp.y,dt*(top*.36*(1.25-clampf(speed/top,0,1))+6.) if speed>=0 else dt*45.)
		elif inp.y<0: speed=move_toward(speed,-14.,dt*(48. if speed>0 else 14.))
		else: speed=move_toward(speed,0,dt*9.)
		if br: speed=move_toward(speed,0,dt*60.)
		steer=lerpf(steer,-inp.x,1-exp(-dt*7.)); var g:=clampf(absf(speed)/9.,0,1)*lerpf(1.,.42,clampf(absf(speed)/60.,0,1)); rotate_y(steer*g*2.1*dt*signf(speed) if speed!=0 else 0.)
		vy=-.4 if is_on_floor() else vy-26.*dt; roll=lerpf(roll,(-steer*.55 if kind=="bike" else steer*.05)*g,1-exp(-dt*7.)); pit=lerpf(pit,0,1-exp(-dt*6.))
		velocity=f*speed+Vector3(0,vy,0); var want:=absf(speed); move_and_slide(); 
		if is_on_wall():
			var hv:=Vector2(get_real_velocity().x,get_real_velocity().z).length()
			if want-hv>9.: m.sfx("crash",clampf((want-hv)*.4-10.,-8.,1.)); m.shake=minf(.5,want*.012)
			speed=signf(speed)*minf(absf(speed),hv+1.)
	for i in get_slide_collision_count():
		var o=get_slide_collision(i).get_collider()
		if o is Vehicle and absf(speed)>9.: o.bump(f*speed*.7)
func bump(v:Vector3)->void:
	if driver: return
	ai=""; knock=v+Vector3(0,absf(v.length())*.16,0); spin=randf_range(-3,3)
func hit(n:int)->void:
	if driver: return
	hp-=n; m.crime(1,global_position)
	if hp<=0: explode()
func explode()->void:
	m.boom(global_position+Vector3.UP); m.vehicles.erase(self); queue_free()
func look(dt:float)->void:
	vis.rotation=Vector3(pit,0,roll*(1. if flying or kind=="bike" else 1.)); 
	for w in wheels: w.rotate_object_local(Vector3.RIGHT,speed*dt/wr)
	var on:=1. if driver or flying else 0.; idle=lerpf(idle,on,1-exp(-dt*1.2))
	for r in rot: r.rotate_object_local(Vector3.UP if r.name.begins_with("rotor") else (Vector3.RIGHT if r.name.begins_with("tail") else Vector3.BACK),idle*dt*24.)
	glow.visible=flying
	if flying: glow.scale=Vector3.ONE*(1.+sin(Time.get_ticks_msec()*.05)*.12)
func _physics_process(dt:float)->void:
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
