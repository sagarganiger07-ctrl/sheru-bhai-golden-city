class_name Npc extends CharacterBody3D
## Citizens and Jungle Police.
var m; var c:Chara; var who:=""; var cop:=false; var fam:=false; var state:="walk"; var t:=0.; var blk:=Vector2i.ZERO; var u:=0.; var dir:=1.; var sp:=1.4; var dead:=false; var fly:=Vector3.ZERO; var home:=Vector3.ZERO; var face:=0.; var cd:=0.; var greeted:=0.; var follow:=false; var fixed:=false; var skip:=0; var sit:=false; var acc:=0.; var mood:=""
func setup(mm,n:String)->Npc:
	m=mm; who=n; cop=n.begins_with("pol_"); c=Chara.new(); add_child(c); c.setup(m.world,n); c.mesh.visibility_range_end=[110.,140.,170.][m.tier]; collision_layer=2; collision_mask=1|32; sp=randf_range(1.2,1.9)
	var cs:=CollisionShape3D.new(); var k:=CapsuleShape3D.new(); k.radius=.42; k.height=1.9*c.sc+.1; cs.shape=k; cs.position.y=k.height/2.; add_child(cs)
	if cop: c.gun=m.world.scene("g_pistol"); add_child(c.gun); c.gun.visible=false
	return self
func on_block()->void:
	var per:=(35.-8.9)*2.; var a:=fposmod(u,per*4.); var s:=int(a/per); var q:=a-s*per-per/2.; var h:=per/2.; var o:Vector2=[Vector2(q,-h),Vector2(h,q),Vector2(-q,h),Vector2(-h,-q)][s]; var d:Vector2=[Vector2(1,0),Vector2(0,1),Vector2(-1,0),Vector2(0,-1)][s]*dir
	global_position=Vector3(-245+70*blk.x+o.x,0,35+70*blk.y+o.y); face=atan2(d.x,d.y)
func die(v:Vector3)->void:
	if dead or fam: return
	dead=true; fly=v; t=0; c.pose="dead"; c.spd=0; collision_layer=0; if c.gun: c.gun.visible=false
	m.poof(global_position+Vector3.UP); m.killed(self)
func _physics_process(dt:float)->void:
	if m.frozen and not dead: return
	t+=dt; var P:Vector3=m.focus; var d:=global_position.distance_to(P)
	if dead:
		global_position+=fly*dt; fly.x*=1-dt*2.5; fly.z*=1-dt*2.5; fly.y-=20*dt
		var wet_:bool=m.world.on_water(global_position); var g:float=.05 if not wet_ else m.world.level(global_position)-.12-maxf(0.,t-3.)*.4
		if wet_ and global_position.y<=g and fly.y<-3.: m.splash(global_position,.9)
		if global_position.y<=g and fly.y<0: global_position.y=g; fly.y=0
		c.rotation.x=lerpf(c.rotation.x,-PI/2,1-exp(-dt*8.)); c.position.y=lerpf(c.position.y,.22,dt*5.); c.animate(dt)
		if t>7.: m.remove_npc(self)
		return
	if fixed and not cop and not fam and not follow and d>190.: return # too far to be seen
	if d>14. and not cop and not fam: # nobody looks at people behind the camera: they take one long step instead of four short ones
		if m.cam.is_position_behind(global_position):
			lag+=dt; nap=(nap+1)%4
			if nap: return
			dt=lag; lag=0.
		elif lag>0.: dt+=lag; lag=0.
	var scared:bool=m.panic>0. and d<60. and not cop and not fam; cd-=dt; greeted-=dt; c.spd=0.; var pose:="idle"
	if not follow and (swims or wet()): if swim(dt,P): return
	if cop and m.stars>0 and not fixed_guard(): chase(dt,d,P); rotation.y=lerp_angle(rotation.y,face,1-exp(-dt*9.)); limbs(dt,d); return
	if c.gun: c.gun.visible=false
	near(d,P)
	if sit:
		c.sal=hail; if hail and greeted<=0.: greeted=40.; m.greet(self)
		c.pose="throne"; limbs(dt,d); return
	if m.party>0. and not cop and not follow:
		c.pose="cheer"; c.spd=0.; face+=dt*sin(t*2.+u)*3.; rotation.y=face; limbs(dt,d); return
	if cop and not fixed and m.stars==0: # nothing illegal is happening any more: the officer walks off and is gone
		face=atan2(global_position.x-P.x,global_position.z-P.z); velocity=Vector3(sin(face),0,cos(face))*3.4; velocity.y=-.6 if is_on_floor() else -6.; move_and_slide(); c.spd=3.4; c.pose="idle"; rotation.y=lerp_angle(rotation.y,face,1-exp(-dt*4.)); limbs(dt,d)
		if d>38. or d>14. and m.cam.is_position_behind(global_position): m.remove_npc(self)
		return
	if car!=null and not is_instance_valid(car): car=null; collision_layer=2; collision_mask=1|32
	if car:
		if m.veh!=car: alight(car); return
		got=minf(1.,got+dt*2.4); car.seat_son(self,c,got); c.animate(dt); return
	if follow and not car and global_position.distance_to(m.pl.global_position)>60. and not m.veh: dive=false; hop=false; swims=false; c.fresh(); global_position=m.pl.global_position-m.player_fwd()*1.6+Vector3(0,.1,0); velocity=Vector3.ZERO; reset_physics_interpolation()
	if follow and (global_position.y>2.2 or m.pl.global_position.y>2.2) and not m.veh and not m.pl.is_on_floor() or follow and dive: # jumps with him and falls beside him
		var side:Vector3=m.pl.global_position+m.pl.global_basis.x*1.9-m.pl.global_basis.z*.4; fallv=maxf(fallv-24.*dt,-38.); if not m.pl.is_on_floor(): fallv=lerpf(fallv,m.vy+(side.y-global_position.y)*2.,1-exp(-dt*6.))
		var hv:=Vector3(side.x-global_position.x,0,side.z-global_position.z)*3.; velocity=hv.limit_length(18.)+Vector3(0,fallv,0); move_and_slide(); face=m.pl.rotation.y; rotation.y=lerp_angle(rotation.y,face,1-exp(-dt*9.)); c.spd=0.; c.airv=fallv; c.bank=m.ch.bank
		if fallv<0. and hop: hop=false; collision_mask=1|32
		dive=not is_on_floor() and not wet(); if wet(): m.splash(global_position,.6); c.fresh(); swims=true; vyy=clampf(fallv*.5,-6.,0.); fallv=0.; return
		c.pose=m.ch.pose if m.ch.pose in ["sky","reach"] and dive else "air"
		if not dive: c.touchdown("roll") if fallv<-15. else c.set("land",.8); fallv=0.
		c.animate(dt); return
	if wet() or swims: if swim(dt,P): return
	if follow and lost(dt): return
	if global_position.y<-.12 and m.world.shore(global_position)<-2.: global_position.y=.02 # pressed down by something heavy: up again
	if c.busy>0.: c.pose="idle"; c.spd=0.; c.animate(dt); return
	fallv=0.
	if follow:
		var pf:Vector3=m.player_fwd(); P+=Vector3(-pf.z,0,pf.x)*1.7+pf*.5; d=global_position.distance_to(P)
		var to:=P-global_position; to.y=0
		held_=held_+dt if d>9. and get_position_delta().length()<dt*1. else maxf(0.,held_-dt*2.) # something is between them that he cannot get past
		if d>60 or held_>1.6: held_=0.; global_position=m.pl.global_position-m.player_fwd()*1.6+Vector3(0,.1,0); velocity=Vector3.ZERO; reset_physics_interpolation()
		elif d>.9: face=atan2(to.x,to.z); c.spd=minf(8.,1.5+d*.8); velocity=to.normalized()*c.spd; velocity.y=-.6 if is_on_floor() else -6.; move_and_slide()
		else: face=m.pl.rotation.y; pose="boss" if m.party<=0. else "cheer"
		global_position.y=lerpf(global_position.y,maxf(P.y,0.),dt*6.) if absf(P.y-global_position.y)>1.2 else global_position.y
	elif scared:
		if state!="flee": if d<30.: m.speak(self,"scream"+m.voice_of(self))
		if state!="flee": state="flee"; t=0; face=atan2(global_position.x-P.x,global_position.z-P.z)+randf_range(-.7,.7)
		if edge(Vector3(sin(face),0,cos(face))*1.6): face+=PI*.6
		velocity=Vector3(sin(face),0,cos(face))*6.2; velocity.y=-.6 if is_on_floor() else -6.; move_and_slide(); c.spd=6.2; pose="fear"
		if is_on_wall(): face+=randf_range(1.2,2.4)
	elif hail: # he turns to Sheru Bhai once, quickly. Then he stands like a rock and salutes until Sheru Bhai has gone
		if turning: pose="idle"; rotation.y=rotate_toward(rotation.y,face,dt*7.); turning=absf(angle_difference(rotation.y,face))>.02
		else: pose="salute"
		c.pose=pose; limbs(dt,d)
		if greeted<=0: greeted=25; m.greet(self)
		return
	elif state=="flee":
		pose="fear"
		if d>45 or m.panic<=0: state="walk"; if not fixed: snap()
	elif fixed: face=home.y; pose=mood if mood!="" else ["idle","talk","boss"][int(global_position.x*7.)%3 if not fam else 0]
	elif state=="walk": u+=dir*sp*dt; on_block(); c.spd=sp
	c.pose=pose; rotation.y=lerp_angle(rotation.y,face,1-exp(-dt*7.)); limbs(dt,d)
# ---- the salute: only while Sheru Bhai is near ----
var held_:=0.; var hail:=false; var turning:=false
func near(d:float,P:Vector3)->void:
	if follow: return
	var on:bool=m.panic<=0. and absf(P.y-global_position.y)<3. and d<(8. if not hail else 9.5)
	if on and not hail: face=atan2(P.x-global_position.x,P.z-global_position.z) if not sit else face; turning=not sit
	elif hail and not on and fixed: face=home.y
	hail=on
# is there only water where he would step next?
func edge(v:Vector3)->bool:
	var p:=global_position+v; if p.y>1.5 or not m.world.on_water(p): return false
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3(0,1,0),Vector3(p.x,m.world.WL-.35,p.z),1)).is_empty()
# ---- in the water: he swims beside Papa, dives with him, and comes out with him ----
var swims:=false; var vyy:=0.; var wait_:=0.; var hop:=false
func tall()->float: return 1.5*c.sc
func wet()->bool:
	var p:=global_position; if p.y>m.world.WL-.05 or not m.world.wet_at(p): return false
	return m.world.level(p)-p.y>(tall()*.72 if not swims else tall()*.3)
func swim(dt:float,P:Vector3)->bool:
	var p:=global_position; var L:float=m.world.level(p)
	if not swims: swims=true; vyy=0.
	var to:=P-p; if follow: var f_:Vector3=m.player_fwd(); to=P+Vector3(-f_.z,0,f_.x)*2.1+f_*.7-p
	else: to=Vector3(m.world.C2.x-p.x,0,m.world.C2.y-p.z) if p.z>700. else Vector3(100.-p.x,0,116.-p.z) # everybody else makes for land
	var under_:bool=follow and m.swimming and P.y<L-2.3; var flat_:=Vector3(to.x,0,to.z); var d:=flat_.length(); var v:=clampf(d*1.3+(Vector2(m.pl.velocity.x,m.pl.velocity.z).length()*.9 if follow else 0.),0.,6.8) if d>.5 else 0.; if not follow: v=2.4
	var hv:=Vector3(velocity.x,0,velocity.z).lerp(flat_.normalized()*v,1.-exp(-dt*3.)); var cr:=clampf(hv.length()/2.,0.,1.); var rest:=L-tall()*lerpf(1.,.74,cr)
	var want:=clampf((rest-p.y)*6.,-2.4,2.4) if not under_ else clampf((P.y+.5-p.y)*3.,-3.,3.); vyy=lerpf(vyy,want,1.-exp(-dt*5.)); velocity=hv+Vector3(0,vyy,0); move_and_slide()
	if d>60. and follow: global_position=P-m.player_fwd()*3.; reset_physics_interpolation()
	if hv.length()>.4: face=atan2(hv.x,hv.z)
	elif follow: face=m.pl.rotation.y
	rotation.y=lerp_angle(rotation.y,face,1.-exp(-dt*5.)); c.spd=0.; c.land=0.; c.sspd=hv.length(); c.dip=0. if not under_ else clampf(atan2(vyy,maxf(hv.length(),.5)),-1.,1.); c.pose=("dive" if hv.length()>.5 else "tread") if under_ else ("crawl" if c.sspd>.7 else "tread"); c.animate(dt); c.stroked=false
	if is_on_floor() and L-p.y<tall()*.72: swims=false; c.fresh(); return false
	if follow and lost(dt): return true
	return true
# Papa is in the water and he is not, or the other way round: a wall or a railing is between them, so he jumps over it
func lost(dt:float)->bool:
	if m.veh or m.climb>=0. or not (m.swimming!=swims or is_on_wall() and absf(m.world.shore(global_position))<3.) or global_position.distance_to(m.pl.global_position)<2.6: wait_=0.; return false
	wait_+=dt; if wait_<1.1: return false
	wait_=0.; swims=false; dive=true; hop=true; collision_mask=0; fallv=8.5+maxf(0.,m.pl.global_position.y-global_position.y)*2.4; c.fresh(); return true
# ---- riding with Papa ----
var lag:=0.; var nap:=0
var car; var got:=0.; var fallv:=0.; var dive:=false
func board(v)->void: swims=false; dive=false; hop=false; wait_=0.; c.fresh(); c.position.y=0.; car=v; got=0.; collision_layer=0; collision_mask=0; velocity=Vector3.ZERO
func alight(v)->void:
	car=null; c.ik.clear(); global_position=v.global_position+(m.beside(v,-1.) if v.kind!="boat" else -v.global_basis.x*(v.hs.x+.8))+Vector3(0,.3,0); rotation=Vector3(0,v.rotation.y,0); face=v.rotation.y; collision_layer=2; collision_mask=1|32; c.pose="idle"; reset_physics_interpolation(); fallv=v.vy*.5
func limbs(dt:float,d:float)->void:
	# the nearer, the finer: people far away or behind the camera are moved less often
	skip+=1; acc+=dt; var ev:=1 if d<14. else (2 if d<32. else (3 if d<60. else 5)); if d>7. and m.cam.is_position_behind(global_position): ev=8
	if skip%ev: return
	c.plain=d>26.
	c.animate(acc); acc=0.
	if c.stepped: c.stepped=false; if d<9. and c.spd>.8 and randf()<.7: m.step(global_position,false,1./sqrt(maxf(c.sc,.5)))
func fixed_guard()->bool: return fixed and m.stars<2 and global_position.distance_to(m.focus)>70
func snap()->void:
	blk=Vector2i(clampi(floori((global_position.x+280)/70.),0,7),clampi(floori(global_position.z/70.),0,5))
func chase(dt:float,d:float,P:Vector3)->void:
	var to:=P-global_position; var flat_:=Vector3(to.x,0,to.z); face=atan2(to.x,to.z); c.gun.visible=true; if m.shout<=0. and d<34. and m.speak(self,["p_stop","p_hands","p_catch"][randi()%3]): m.shout=4.5; m.hud.bubble(self,"Police! Ruk jao!")
	c.pose="aim"; c.aim_pitch=clampf(atan2(to.y+.2,flat_.length()),-.9,1.2)
	if flat_.length()>13.:
		var v:=flat_.normalized()*5.6; if is_on_wall(): v=v.rotated(Vector3.UP,1.2*dir)
		if edge(v*.25): c.spd=0.
		else: velocity=v; velocity.y=-.6 if is_on_floor() else -6.; move_and_slide(); c.spd=5.6
	else: c.spd=0
	if cd<=0 and d<48.: cd=randf_range(.55,1.3); c.shot=1.; m.cop_shot(c.gun.global_position+Vector3(0,.05,0),self)
