extends Node
## Plays the game by itself and checks the rules. Run: godot -- test=all
var m; var out:=OS.get_environment("SHOT"); var ok:=0; var bad:=0
func chk(n:String,c:bool)->void:
	print(("PASS " if c else "FAIL ")+n); if c: ok+=1
	else: bad+=1
var quick:=false # draws only the frames that are kept
func w(s:float)->void:
	if quick: RenderingServer.render_loop_enabled=false
	await get_tree().create_timer(s).timeout
func shot(n:String)->void:
	if out=="": return
	if quick: RenderingServer.render_loop_enabled=true; for i in 4: await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(out+"/"+n+".jpg",.85)
func view(y:float,p:float,d:=0.)->void: m.yaw=y; m.pitch=p; if d>0: m.dist=d
func tap(a:String)->void: Input.action_press(a); await get_tree().physics_frame; await get_tree().physics_frame; Input.action_release(a); await get_tree().physics_frame
func _ready()->void:
	if m.test=="warm": warm(); return
	await w(.4); await shot("00_start"); m.hud.start_p.get_meta("play").pressed.emit(); call(m.test)
func done()->void: print("RESULT ok=%d bad=%d"%[ok,bad]); get_tree().quit(bad)
func rules()->void:
	m.world.auto_time=false; await w(.3); var z:float=m.pl.global_position.z
	m.set_meta("inp",Vector2(0,1)); await w(1.); chk("walk",absf(m.pl.global_position.z-z)>2.); m.set_meta("inp",Vector2.ZERO)
	await tap("up"); await w(.15); print("J ",m.pl.global_position,m.pl.is_on_floor()," ",m.vy); chk("jump",m.pl.global_position.y>.4)
	for id in Vehicle.D:
		if Vehicle.D[id][1]=="boat": continue # boatsok looks after them
		m.teleport(Vector3(450,.3,120)); m.pl.rotation.y=PI; await w(.1); m.summon(id); await w(.35); var v=m.vehicles[-1]; m.enter(v); v.global_position=Vector3(450,.1,300); v.rotation.y=PI; var p0:Vector3=v.global_position; m.set_meta("inp",Vector2(0,1)); await w(.9); chk(id+" drives",v.global_position.distance_to(p0)>1.5)
		if not v.flying: v.toggle_fly()
		Input.action_press("up"); await w(.7); Input.action_release("up"); chk(id+" flies",v.global_position.y>5.); m.set_meta("inp",Vector2.ZERO); m.leave(); m.vehicles.erase(v); v.queue_free()
	m.teleport(Vector3(9,.3,62)); m.clear_wanted(); await w(1.5); var cz:=0; for x in m.npcs: if not x.cop and not x.fixed: cz+=1
	chk("citizens appear",cz>3)
	var c=m.person("tiger",Vector3(12,.05,66),0.); await w(.8); chk("citizen salutes",c.c.pose=="salute"); var q=m.person("pol_wolf",Vector3(5,.05,66),0.); q.fixed=false; await w(.8); chk("police peaceful before crime",m.stars==0 and q.cd<=0 or q.c.pose!="aim")
	c.die(Vector3.ZERO); await w(.8); chk("crime gives stars",m.stars>=1); chk("police aim after crime",q.c.pose=="aim"); var h=m.focus; await w(2.); chk("sheru unharmed",m.pl.visible and m.focus.distance_to(h)<3.)
	m.select_gun(1); var d:Vector3=(q.global_position+Vector3(0,1.1,0))-(m.focus+Vector3(0,1.6,0)); view(atan2(-d.x,-d.z),asin(d.normalized().y)); await w(.3); for i in 8: m.gun_t=0; m.shoot(); await get_tree().physics_frame
	chk("one shot drops police",q==null or not is_instance_valid(q) or q.dead); m.clear_wanted(); chk("case closed",m.stars==0)
	m.world.set_weather("rain"); chk("rain",m.world.rain.emitting); m.world.set_weather("clear"); m.world.hour_to=23.; await w(2.5); chk("night",m.world.night>.8)
	m.hud.toggle_phone(); for p in ["sky","weather","garage","guns","map","music","bank","police","set","home"]: m.hud.page(p); await get_tree().process_frame
	chk("phone pages",m.hud.phone_open); m.hud.toggle_phone()
	m.teleport(Vector3(-105,.4,107)); await w(.4); chk("auction zone",m.zone=="auction"); m.use(); for i in 3: m.hud.bid()
	await w(.4); chk("auction prize",m.vehicles[-1].global_position.distance_to(m.focus)<16.)
	m.summon("fighter"); await w(.3); m.enter(m.vehicles[-1]); m.start_race(); for i in 12: m.veh.global_position=m.race[m.race_i].global_position; m.focus=m.veh.global_position; await get_tree().physics_frame; await get_tree().physics_frame
	if m.race_i!=-1: print("RACE stuck ",m.race_i," ring ",m.race[m.race_i].global_position," car ",m.veh.global_position)
	chk("sky race",m.race_i==-1); m.leave(); m.teleport(Vector3(-335,.5,120)); await w(1.); print("R ",m.pl.global_position,m.veh," ",m.pl.collision_mask); chk("swims in the river",m.swimming); chk("family safe",m.son and not m.son.dead); done()
func shots()->void:
	m.world.auto_time=false; view(PI-.35,-.02,3.); await w(1.); await shot("01_sheru"); view(.4,-.1,6.5); await w(.3); await shot("02_mansion")
	view(0.,.02,14.); await w(.2); m.teleport(Vector3(0,.3,-50)); await w(.3); await shot("03_facade"); m.teleport(Vector3(0,.8,-117)); view(0,-.05,6.); await w(1.2); await shot("04_throne")
	done()
func shots2()->void:
	m.world.auto_time=false; m.teleport(Vector3(9,.3,62)); view(PI+.2,-.08,5.); await w(4.); await shot("05_city"); m.teleport(Vector3(35,.3,190)); view(0,.0,5.5); await w(1.5); await shot("06_gang"); m.teleport(Vector3(105,.3,131)); view(0,.0,5.); await w(1.); await shot("07_police")
	m.crime(9,m.focus); m.select_gun(1); await w(3.); m.shoot(); await get_tree().physics_frame; await shot("08_fight"); done()
func shots3()->void:
	m.world.auto_time=false; m.teleport(Vector3(0,.3,200)); m.summon("hyper",true); await w(.4); m.enter(m.vehicles[-1]); m.veh.rotation.y=PI; view(0,-.12); m.set_meta("inp",Vector2(0,.5)); await w(1.); view(.5,-.14); await shot("09_drive"); m.veh.toggle_fly(); Input.action_press("up"); await w(2.4); Input.action_release("up"); view(-.3,-.32); await w(.1); await shot("10_fly")
	m.veh.global_position=Vector3(-250,75,420); m.veh.rotation.y=2.4; m.set_meta("inp",Vector2.ZERO); view(2.4+PI,-.42); await w(.6); await shot("11_river"); m.world.hour=22; m.world.hour_to=22; m.veh.global_position=Vector3(0,.2,330); m.veh.flying=false; m.veh.rotation.y=PI; view(0,-.08); await w(1.); await shot("12_night"); done()
func shots4()->void:
	m.world.auto_time=false; m.teleport(Vector3(0,.3,300)); m.world.set_weather("storm"); view(0.2,-.05,4.); await w(3.); await shot("13_storm"); m.hud.toggle_phone(); await w(.2); await shot("14_phone"); m.hud.toggle_phone(); m.world.set_weather("snow"); await w(3.); await shot("15_snow"); m.touch=true; m.hud.set_touch(true); m.world.set_weather("clear"); m.teleport(Vector3(395,.3,115)); view(-PI/2+.3,-.05,5.); await w(2.); await shot("16_touch_airport"); done()

func close()->void:
	m.world.auto_time=false; m.teleport(Vector3(9,.3,62)); view(.35,.02,2.3); await w(.8); await shot("20_face"); view(PI+.4,-.05,2.6); await w(.2); await shot("21_back")
	m.select_gun(1); var q=m.person("pol_wolf",Vector3(8,.05,60.5),.3); var r=m.person("tiger",Vector3(10.8,.05,60.8),-.2); m.person("snake_lady",Vector3(11.8,.05,61.4),-.3); m.person("lioness",Vector3(7.3,.05,62.3),.2); m.person("elephant",Vector3(6.6,.05,60.8),.3)
	await w(.5); m.shoot(); await w(.1); m.cam.global_position=Vector3(9.6,1.6,65.4); m.cam.look_at(Vector3(9.2,1.1,60)); m.set_physics_process(false); await w(.1); await shot("22_aim"); done()
func stat()->void:
	m.set_tier(1); m.teleport(Vector3(9,.3,62)); view(PI,-.05,5.); await w(2.); await RenderingServer.frame_post_draw
	for y in [0.,3.14]:
		m.yaw=y; await w(.3); print("STAT draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prims ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," phys ",Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.," proc ",Performance.get_monitor(Performance.TIME_PROCESS)*1000.)
	done()
func poster()->void:
	m.hud.root.visible=false; m.world.auto_time=false; m.set_physics_process(false); m.set_process(false); m.pl.position=Vector3(0,.02,-86); m.pl.rotation.y=0; m.cam.fov=42; m.cam.global_position=Vector3(1.55,1.35,-81.6); m.cam.look_at(Vector3(-.95,1.45,-86)); await w(.5); await shot("poster"); done()
func races()->void:
	var good:=0; var hit:=0
	for k in 25:
		m.teleport(Vector3(randf_range(-250,250),1.,randf_range(0,420))); await w(.1); m.start_race()
		var q:=PhysicsShapeQueryParameters3D.new(); var s:=SphereShape3D.new(); s.radius=8.; q.shape=s; q.collision_mask=1
		var bad:=0
		for r in m.race: q.transform.origin=r.global_position; bad+=m.get_world_3d().direct_space_state.intersect_shape(q,1).size()
		hit+=bad; m.summon("fighter"); await w(.1); m.enter(m.vehicles[-1])
		for i in 12:
			if m.race_i<0: break
			m.veh.global_position=m.race[m.race_i].global_position; await get_tree().physics_frame; await get_tree().physics_frame
		if m.race_i==-1: good+=1
		else: print("RACE stuck ",m.race_i," ",m.veh.global_position)
		m.leave()
	chk("25 races finish",good==25); chk("no ring in a building",hit==0); print("races ",good," blocked rings ",hit); done()
# how even is the motion? runs at a frame rate that does not match the 60 physics steps
func smooth()->void:
	await w(.5); m.started=true; m.teleport(Vector3(2,.1,100)); m.yaw=PI; m.set_meta("inp",Vector2(0,1)); await w(1.5)
	for mode in ["walk","car"]:
		if mode=="car": m.set_meta("inp",Vector2.ZERO); m.teleport(Vector3(-280,.1,60)); await w(.2); m.summon("super"); await w(.3); m.enter(m.vehicles[-1]); m.veh.rotation.y=0; m.veh.global_position=Vector3(-283,.1,60); m.set_meta("inp",Vector2(0,1)); await w(2.)
		var st:=[]; var rel:=[]; var pp=null; var suns:=0; var sb:Basis=m.world.sun.global_basis
		for i in 90:
			await RenderingServer.frame_post_draw
			var o:Node3D=m.veh if m.veh else m.pl; var p:=o.get_global_transform_interpolated().origin if ProjectSettings.get_setting("physics/common/physics_interpolation") else o.global_position
			if pp!=null: st.append((p-pp).length())
			pp=p; rel.append((m.cam.global_position-p).length()); if not m.world.sun.global_basis.is_equal_approx(sb): suns+=1; sb=m.world.sun.global_basis
		var a:=0.; for x in st: a+=x
		a/=st.size(); var dev:=0.; for i in range(1,st.size()): dev=maxf(dev,absf(st[i]-st[i-1]))
		var rj:=0.; for i in range(1,rel.size()): rj=maxf(rj,absf(rel[i]-rel[i-1]))
		var worst:=0; for i in range(1,st.size()): if absf(st[i]-st[i-1])>.9*dev: worst=i
		print("   around worst: ",st.slice(maxi(0,worst-4),worst+4)," at ",pp)
		print("SMOOTH %s step %.3f m, worst change between frames %.0f%%, camera wobble %.1f mm, sun jumps %d"%[mode,a,dev/a*100,rj*1000,suns])
	done()

func zoo()->void:
	m.hud.root.visible=false; m.teleport(Vector3(0,.1,-60)); m.set_process(false); m.set_physics_process(false); var L:=["lioness","elder","tiger","snake_lady","cobra","wolf","elephant","cub","pol_tiger","pol_snake","fox","croc","goldlion","rabbit"]
	for i in L.size(): var q=m.person(L[i],Vector3(-4.5+(i%7)*1.5,.05,-84.+(i/7)*3.),0.); q.set_physics_process(false); q.c.pose="idle"; for k in 30: q.c.animate(.03)
	for i in 2: m.cam.fov=40; m.cam.global_position=Vector3(0,1.7,-76.5+i*1.6); m.cam.look_at(Vector3(0,1.,-84.+i*3.)); await w(.5); await shot("zoo%d"%i)
	m.spawn("royal",Vector3(-4,.05,-66),.7,"",true); m.spawn("hyper",Vector3(1,.05,-66),.7,"9c1420"); m.spawn("sportbike",Vector3(4.6,.05,-66),.7,"16171b"); for v in m.vehicles.slice(-3): v.global_position+=Vector3(0,0,30)
	m.cam.fov=50; m.cam.global_position=Vector3(0,2.,-28); m.cam.look_at(Vector3(0,.7,-36)); await w(.5); await shot("zoo2"); done()

func cars()->void:
	m.hud.root.visible=false; m.started=true; m.teleport(Vector3(300,.1,-150)); var i:=0; var L:=[]
	for n in Vehicle.D: var v=m.spawn(n,(Vector3(-280+(i%5)*9.,1.2,-60-(i/5)*8.) if not n in ["jet","fighter","plane"] else Vector3(-160+(i%5)*40.,1.2,-70.)),PI/2,"9c1420" if i%2 else "f4f0e6"); L.append(v); i+=1
	m.teleport(Vector3(-262,.1,-30)); await w(2.); m.set_process(false)
	for v in L: if not v.id in ["jet","fighter","plane"]: if v.kind!="boat": chk("rests on wheels "+v.id,absf(v.global_position.y)<.06)
	for v in L: print(v.id," y ",snappedf(v.global_position.y,.001)," wheel ",v.wheels.map(func(q): return snappedf(q.position.y,.01)))
	m.teleport(Vector3(385,.1,115)); await w(2.)
	for v in m.vehicles: if v.kind in ["plane","heli"] and v.global_position.x>390: chk("parked aircraft "+v.id+" y %.3f"%v.global_position.y,absf(v.global_position.y)<.06)
	m.cam.fov=60; m.cam.global_position=Vector3(383,6,140); m.cam.look_at(Vector3(406,1,100)); await w(.4); await shot("air")
	m.teleport(Vector3(-262,.1,-30)); await w(.3)
	for k in 3: m.cam.fov=52; m.cam.global_position=Vector3(-262,3.2,-44-k*8.); m.cam.look_at(Vector3(-262,.6,-60-k*8.)); await w(.4); await shot("cars%d"%k)
	done()

func smooth2()->void:
	await w(.5); m.started=true; m.set_tier(0); m.teleport(Vector3(2,.1,100)); await w(2.)
	var T:={}; var P:=func(o): return o.get_global_transform_interpolated().origin
	for v in m.vehicles: if v.ai=="traffic" and v.global_position.distance_to(m.focus)<180. and T.size()<6: T["traffic%d"%T.size()]=v
	for x in m.npcs: if not x.fixed and not x.fam and T.size()<16: T["citizen%d"%T.size()]=x
	await track(T,60,P)
	m.summon("royal"); await w(.4); m.enter(m.vehicles[-1]); m.veh.global_position=Vector3(-283,30,60); m.veh.rotation.y=0; m.veh.flying=true; m.veh.reset_physics_interpolation(); m.set_meta("inp",Vector2(0,1)); await w(2.5)
	await track({"flying car":m.veh},60,P); done()
func track(T:Dictionary,n:int,P:Callable)->void:
	var st:={}; var pp:={}; for i in n:
		await RenderingServer.frame_post_draw
		for k in T:
			if not is_instance_valid(T[k]): continue
			var p:Vector3=P.call(T[k])
			if pp.has(k): st[k]=st.get(k,[])+[(p-pp[k]).length()]
			pp[k]=p
	for k in st:
		var a:=0.; for x in st[k]: a+=x
		a/=st[k].size(); var dev:=0.; for i in range(1,st[k].size()): dev=maxf(dev,absf(st[k][i]-st[k][i-1]))
		if a>.004: print("TRACK %s step %.3f m worst change %.0f%%"%[k,a,dev/a*100])

func tiers()->void:
	m.started=true; m.teleport(Vector3(0,.1,-46)); m.yaw=0.; m.set_meta("inp",Vector2(0,1)); await w(3.); print("STAT walked into fountain, stopped at ",m.pl.global_position); m.set_meta("inp",Vector2.ZERO); m.teleport(Vector3(0,.1,-46)); m.yaw=PI; await w(.5)
	for k in 3: m.set_tier(k); await w(.4); await shot("tier%d"%k); print("STAT tier ",k," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prims ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	done()

func rides()->void: await ride(["heli","jet","super","hyper"])
func rides2()->void: await ride(["royal","super","hyper","coupe"])
func rides3()->void: await ride(["boxy","legend","sedan","classic"])
func rides4()->void: await ride(["police","jet","plane"])
func ride(L:Array)->void:
	m.hud.root.visible=false; m.set_tier(2); m.teleport(Vector3(-262,.1,-30))
	for x in m.npcs.duplicate(): if x.fam: x.visible=false
	for n in L:
		var v=m.spawn(n,Vector3(-262,.1,-60),0.); await w(.2); m.enter(v); await w(.6)
		var o:Vector3=v.to_global(Vehicle.SEAT[n][0])+Vector3(0,.35 if v.kind!="bike" else .1,0); var r:float=4.3 if v.kind=="bike" else (5. if v.kind=="car" else 8.); m.set_process(false); var i:=0
		for a in [-PI/2+.15,-.35,-PI*.82]: m.cam.fov=36; m.cam.global_position=o+Vector3(sin(a)*r,.45,cos(a)*r); m.cam.look_at(o); await w(.1); await shot("r_%s%d"%[n,i]); i+=1
		print("GAP ",n," ",m.ch.gap); m.set_process(true); m.leave(); m.vehicles.erase(v); v.queue_free()
	done()
func gunsee()->void: await gunv([0,1,2])
func gunsee2()->void: await gunv([3,4,5])
func gunv(G:Array)->void:
	m.hud.root.visible=false; m.set_tier(2); m.teleport(Vector3(0,.1,-46))
	for x in m.npcs.duplicate(): if x.fam: x.visible=false
	for g in G:
		m.select_gun(g); m.pl.rotation.y=0.; m.yaw=PI; m.pitch=0.; m.gun_t=-5.; await w(.7); var c:Vector3=m.pl.global_position+Vector3(0,1.3,.2); m.set_process(false)
		for q in [["%d0"%g,-.5],["%d1"%g,-PI/2],["%d2"%g,.6]]:
			if q[0].ends_with("1"): m.gun_t=30.; await w(.6)
			m.cam.fov=34; m.cam.global_position=c+Vector3(sin(q[1])*3.4,.15,cos(q[1])*3.4); m.cam.look_at(c); await w(.1); await shot("g_"+q[0]); print("GAP gun ",q[0]," ",m.ch.pose,m.ch.gap)
		m.set_process(true)
	done()

func misc()->void:
	m.hud.root.visible=false; m.set_tier(2); m.teleport(Vector3(0,1.7,-129)); await w(.5); m.hud.activity("throne"); await w(1.); print("THRONE ",m.pl.global_position," pose ",m.ch.pose); m.set_process(false)
	var c:Vector3=m.pl.global_position+Vector3(0,.9,0)
	for q in [["m0",-.5],["m1",-PI/2]]: m.cam.fov=45; m.cam.global_position=c+Vector3(sin(q[1])*3.6,.4,cos(q[1])*3.6); m.cam.look_at(c); await w(.1); await shot(q[0])
	done()
func cops()->void:
	m.hud.root.visible=false; m.set_tier(1); m.select_gun(1)
	m.teleport(Vector3(9,.3,62)); await w(.3); m.crime(9,m.focus); await w(.4); var i:=4; var c:Vector3
	for n in ["pol_tiger","pol_elephant"]:
		var x=m.person(n,m.pl.global_position+Vector3(6.,0,7.+i),PI); x.cop=true; await w(1.); print("COP ",n,x.c.pose,x.c.gap); m.set_process(false); c=x.global_position+Vector3(0,1.3,0); var f:Vector3=x.global_basis.z
		m.cam.fov=36; m.cam.global_position=c+f.rotated(Vector3.UP,-.9)*3.6; m.cam.look_at(c); await get_tree().process_frame; await shot("m%d"%i); i+=1; m.set_process(true)
	done()

# walks through the real front door of every kind of building, and up every staircase
func go(a:Vector3,b:Vector3,tm:=6.)->bool:
	var n:=0; m.pl.global_position=a; m.vy=0.; m.pl.reset_physics_interpolation(); await get_tree().physics_frame
	return await walk_to(b,tm)
func walk_to(b:Vector3,tm:=6.)->bool:
	var t:=0.
	while t<tm:
		var d:Vector3=b-m.pl.global_position; d.y=0.; if d.length()<.45: m.set_meta("inp",Vector2.ZERO); return true
		m.yaw=atan2(-d.x,-d.z); m.set_meta("inp",Vector2(0,1)); await get_tree().physics_frame; t+=get_physics_process_delta_time()
	m.set_meta("inp",Vector2.ZERO); return false
func inside()->void:
	m.world.auto_time=false; m.people(false); m.traffic_on=false; var by:={}
	for r in m.world.rooms: if not by.has(r.k): by[r.k]=[]
	for r in m.world.rooms: by[r.k].append(r)
	for k in by: print("KIND ",k," x",by[k].size())
	var P:={"b0":[[0,0,11],[0,0,7],[0,0,2]],"b1":[[0,0,12],[0,0,7],[0,0,2]],"b2":[[0,0,12],[0,0,7],[0,0,2]],"b3":[[0,0,12],[0,0,6.5],[0,0,0]],"b4":[[0,0,11],[0,0,6],[0,0,0]],
		"house":[[0,0,11],[0,0,6],[0,0,1],[-1,0,-4.8]],"police":[[0,0,10],[0,0,5],[-6,0,.2]],"hangout":[[0,0,2],[0,0,-2],[0,0,-5]],"terminal":[[-3,0,10.5],[-3,0,5],[-10,0,2]],
		"wingl":[[-8,.6,-3],[-14,.6,-3],[-16,.6,1]],"wingr":[[8,.6,-3],[14,.6,-3],[17,.6,6.5]]}
	for k in P:
		for r in by[k].slice(0,3):
			var L:Array=P[k]; var X:Transform3D=r.x; var a:Vector3=X*Vector3(L[0][0],L[0][1]+.15,L[0][2]); m.pl.global_position=a; m.focus=a; await w(.6); var good:=await go(a,X*Vector3(L[1][0],0,L[1][2]))
			for i in range(2,L.size()): good=good and await walk_to(X*Vector3(L[i][0],0,L[i][2]))
			if not good: print("  stuck ",k," local ",X.affine_inverse()*m.pl.global_position)
			var isin:bool=m.world.here==r; for i in range(L.size()-2,-1,-1): good=good and await walk_to(X*Vector3(L[i][0],0,L[i][2]))
			chk("walk in and out "+k+(" (room seen %s)"%isin),good and isin and m.world.gap(r,m.pl.global_position)>.1 or good and k.begins_with("wing"))
	for q in [["house",[[-5,0,-6.8],[4.7,0,-6.8]],3.2],["wingl",[[-12.75,.6,-12.9],[-12.75,.6,-4]],5.],["wingr",[[12.75,.6,-12.9],[12.75,.6,-4]],5.]]:
		var r=by[q[0]][0]; var X:Transform3D=r.x; var a:Vector3=X*Vector3(q[1][0][0],q[1][0][1]+.2,q[1][0][2]); m.pl.global_position=a; await w(.9); var g:=await go(a,X*Vector3(q[1][1][0],0,q[1][1][2]),9.); print("  up ",q[0]," ",X.affine_inverse()*m.pl.global_position," ",g); chk("stairs up "+q[0],m.pl.global_position.y>q[2])
		await walk_to(a,9.); chk("stairs down "+q[0],m.pl.global_position.y<1.6)
	for i in 5:
		var D=m.world.towers[i*7]
		for k in ["g","f","r"]:
			if D[k]==null: continue
			m.teleport(D[k]); m.focus=D[k]; await w(1.); var e:float=m.pl.global_position.y-D[k].y; if absf(e)>.6: print("  lift ",i," ",k," fell ",e," h ",D[k])
			chk("lift %d %s"%[i,k],absf(e)<.6)
	for r in [by.b0[0],by.house[0],by.police[0]]:
		m.focus=r.x*Vector3(0,.4,3); m.pl.global_position=m.focus; await w(.6); var s:Array=r.n.get_meta("d").seats[0]; m.pl.global_position=r.x*Vector3(s[0],s[1]-.4,s[2])+r.x.basis*Vector3(sin(deg_to_rad(s[3])),0,cos(deg_to_rad(s[3])))*1.; await w(.3); chk("seat offered "+r.k,m.zone=="sit"); m.use(); await w(.3); chk("sits "+r.k,m.seated)
		m.set_meta("inp",Vector2(0,1)); await w(.6); m.set_meta("inp",Vector2.ZERO); await w(.4); chk("stands up "+r.k,not m.seated and m.pl.global_position.y<4.5 and m.pl.is_on_floor())
	done()
func gunrule()->void:
	m.world.auto_time=false; m.teleport(Vector3(9,.3,62)); await w(.5); chk("empty hands at start",m.gun_i==-1 and not m.ch.gun)
	Input.action_press("fire"); await w(1.); Input.action_release("fire"); chk("fire does not pull a gun",m.gun_i==-1 and m.stars==0)
	m.select_gun(2); await w(.3); chk("gun when chosen",m.gun_i==2 and m.ch.gun and m.ch.gun.visible); m.select_gun(-1); await w(.3); chk("gun put away",not m.ch.gun or not is_instance_valid(m.ch.gun) or not m.ch.gun.visible)
	var seen:=0
	for i in 14: # an ordinary, law-abiding day
		m.teleport(Vector3([9,-61,79,149][i%4],.3,[62,120,200][i%3])); m.set_meta("inp",Vector2(0,.6)); await w(1.2)
		for x in m.npcs: if x.cop and x.global_position.distance_to(m.focus)<60. and not x.sit: seen+=1
		for v in m.vehicles: if v.id=="police" and v.ai!="" and v.ai!=null and str(v.ai)!="none": seen+=1; print("police car ai ",v.ai)
	m.set_meta("inp",Vector2.ZERO); chk("no police without a crime (%d)"%seen,seen==0 and m.stars==0)
	m.crime(3,m.focus); var c:=0; var tt:=0
	while c==0 and tt<20: await w(1.); tt+=1; for x in m.npcs: if x.cop and not x.sit: c+=1
	print("police arrived after ",tt," s")
	chk("police come after a crime (%d)"%c,c>0); m.clear_wanted(); await w(22.); c=0; for x in m.npcs: if x.cop and not x.sit: c+=1
	chk("police leave when it is over (%d left)"%c,c==0); m.police_off=true; m.crime(5,m.focus); chk("police day off",m.stars==0); m.police_off=false; done()
func at_(r:Dictionary,a:Vector3,look:Vector3,n:String)->void:
	m.pl.visible=true; m.pl.global_position=r.x*a; m.vy=0.; m.pl.reset_physics_interpolation(); m.focus=m.pl.global_position; var d:Vector3=r.x.basis*(look-a); m.yaw=atan2(-d.x,-d.z); m.pitch=-.12; m.dist=3.6; await w(1.6); await shot(n)
func kind(k:String)->Dictionary:
	for r in m.world.rooms: if r.k==k: return r
	return {}
func in1()->void:
	m.world.auto_time=false; await at_(kind("house"),Vector3(0,.1,15),Vector3(0,0,0),"i01_house"); await at_(kind("house"),Vector3(-1,.1,5.6),Vector3(-6,0,-2),"i02_living"); await at_(kind("house"),Vector3(2.6,.1,5.6),Vector3(6,0,-4),"i03_kitchen"); await at_(kind("house"),Vector3(-3,3.6,5.5),Vector3(-6,0,-3),"i04_bed"); done()
func in2()->void:
	m.world.auto_time=false; await at_(kind("wingl"),Vector3(-13,.7,-1),Vector3(-22,0,5),"i05_dining"); await at_(kind("wingl"),Vector3(-15,5.5,7),Vector3(-23,0,-4),"i06_bedroom"); await at_(kind("wingr"),Vector3(13,.7,-4),Vector3(22,0,8),"i07_cinema"); await at_(kind("wingr"),Vector3(16,5.5,7),Vector3(23,0,1),"i08_office"); done()
func in3()->void:
	m.world.auto_time=false; await at_(kind("b0"),Vector3(0,.1,14),Vector3(0,0,0),"i09_front"); await at_(kind("b0"),Vector3(0,.1,6),Vector3(1,0,-8),"i10_lobby"); await at_(kind("b1"),Vector3(0,.1,7),Vector3(2,0,-8),"i11_cafe"); await at_(kind("b3"),Vector3(0,.1,7),Vector3(-1,0,-8),"i12_shop"); done()
func in4()->void:
	m.world.auto_time=false; await at_(kind("police"),Vector3(0,.1,5.6),Vector3(5,0,-4),"i13_police"); await at_(kind("hangout"),Vector3(0,.1,-1.3),Vector3(2,0,-7),"i14_gang"); await at_(kind("terminal"),Vector3(-3,.1,5),Vector3(2,0,-6),"i15_airport"); await at_(kind("flat"),Vector3(3,.1,.3),Vector3(-2,0,4.5),"i16_flat"); done()
func out1()->void:
	m.world.auto_time=false; m.teleport(Vector3(-60,.3,456)); view(.5,-.1,6.); await w(1.5); await shot("o1_river"); m.teleport(Vector3(9,.3,62)); view(PI+.2,-.05,5.); await w(3.); await shot("o2_city"); m.hud.toggle_phone(); await w(1.); await shot("o3_phone"); m.hud.page("city"); await w(.4); await shot("o4_control"); done()
func out2()->void:
	m.world.auto_time=false; m.summon("heli"); await w(.4); m.enter(m.vehicles[-1]); m.veh.flying=true; m.veh.global_position=Vector3(-250,75,420); m.veh.rotation.y=2.4; view(2.4+PI,-.42); await w(1.5); await shot("o5_air"); m.leave(); m.teleport(Vector3(0,.4,-60)); view(0,.02,6.); await w(1.); await shot("o6_mansion"); m.world.set_weather("gold"); await w(2.); await shot("o7_gold"); m.world.set_weather("clear"); m.world.hour=22.; m.world.hour_to=22.; m.world.lights_on=true; m.teleport(Vector3(9,.3,62)); view(PI+.2,-.03,5.); await w(2.); await shot("o8_night"); done()
func ph1()->void:
	m.world.auto_time=false; m.teleport(Vector3(9,.3,62)); view(PI+.2,-.05,5.); await w(.5); m.hud.toggle_phone(); await w(1.); await shot("o3_phone"); m.hud.page("city"); await w(.3); await shot("o4_control"); m.hud.page("weather"); await w(.2); await shot("o4b_weather"); done()
func rv1()->void:
	m.world.auto_time=false; m.teleport(Vector3(-60,.3,460)); view(.5+PI,-.12,5.); await w(1.2); await shot("o1_river"); m.teleport(Vector3(-60,-.4,490)); view(.9,-.04,5.); await w(1.2); await shot("o1b_river"); done()
func nt1()->void:
	m.world.auto_time=false; m.world.hour=22.; m.world.hour_to=22.; m.world.lights_on=true; m.teleport(Vector3(9,.3,62)); view(PI+.2,-.03,5.); await w(1.5); await shot("o8_night"); done()

func perfin()->void: # cost of the view inside and outside
	m.set_tier(1); m.world.auto_time=false
	for k in ["house","b3","terminal","wingr"]:
		var r:=kind(k); m.teleport(r.x*Vector3(0 if k!="wingr" else 15,.7,3)); await w(1.); await RenderingServer.frame_post_draw; print("COST ",k," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prims ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	m.teleport(Vector3(9,.3,62)); view(PI,-.05,5.); await w(1.); await RenderingServer.frame_post_draw; print("COST street draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prims ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)); done()
func furn()->void:
	await w(1.)
	for n in 2:
		var mx:=0.; for r in m.world.rooms.slice(0,60)+[kind("house"),kind("terminal"),kind("wingl"),kind("wingr"),kind("police"),kind("hangout"),kind("flat")]:
			if r.n: continue
			var new:bool=m.world.pools.get(r.k,[]).is_empty(); var t:=Time.get_ticks_usec(); m.world.furnish(r); var d:=(Time.get_ticks_usec()-t)/1000.; mx=maxf(mx,d); if d>6.: print("FURN ",r.k," ",d," ms new=",new)
			await get_tree().physics_frame; m.world.clear_room(r)
		print("MAX pass ",n," ",mx)
	done()

func ev(p:Vector2,on:bool,i:=5)->void: var e:=InputEventScreenTouch.new(); e.index=i; e.position=p; e.pressed=on; m.hud._input(e)
func jumps()->void: # presses the real on-screen button, the way a thumb does
	m.world.auto_time=false; m.people(false); m.traffic_on=false; m.touch=true; m.hud.set_touch(true); m.teleport(Vector3(9,.3,62)); await w(1.); await get_tree().process_frame
	var c:Vector2=m.hud.tb.up.get_global_rect().get_center(); var g:float=m.pl.global_position.y; var F:=func(): await get_tree().physics_frame
	# 20 very quick taps: finger down and up before the game looks
	var good:=0; for i in 20:
		ev(c,true); ev(c,false); var top:=g; for q in 60: await F.call(); top=maxf(top,m.pl.global_position.y)
		if top-g>1.3 and m.pl.is_on_floor() and absf(m.pl.global_position.y-g)<.03: good+=1
	chk("quick taps %d of 20 jump and land"%good,good==20)
	ev(c,true); var n:=0; var was:=true; var hi:=0.; var fr:=0; for q in 150:
		await F.call(); hi=maxf(hi,m.pl.global_position.y-g); var f:bool=m.pl.is_on_floor(); if was and not f: n+=1
		if not f: fr+=1
		was=f
	ev(c,false); chk("holding jumps once (%d), height %.2f m, %.2f s in the air"%[n,hi,fr/60.],n==1 and hi>1.4 and hi<2.2)
	await w(.5); m.hud.running=true; m.set_meta("inp",Vector2(0,1)); m.yaw=0.; m.teleport(Vector3(0,.3,250)); await w(.8); var a:Vector3=m.pl.global_position; ev(c,true); ev(c,false); var mx:=0.; var low:=false; for q in 45: await F.call(); mx=maxf(mx,m.pl.global_position.y-a.y); 
	chk("running jump goes forward %.1f m"%a.distance_to(m.pl.global_position),mx>1.3 and a.distance_to(m.pl.global_position)>4.)
	await w(.3); var air:=0; for q in 90: await F.call(); if m.ch.pose=="air": air+=1
	chk("no jump pose while just running (%d)"%air,air==0); m.set_meta("inp",Vector2.ZERO); m.hud.running=false
	var h:=kind("house"); m.teleport(h.x*Vector3(-5,.2,2)); await w(1.); var y0:float=m.pl.global_position.y; ev(c,true); ev(c,false); var t0:=0; mx=0.; for q in 60: await F.call(); mx=maxf(mx,m.pl.global_position.y-y0); 
	chk("jump inside a home stays under the ceiling (%.2f)"%mx,mx<1.9 and m.pl.is_on_floor() and absf(m.pl.global_position.y-y0)<.05)
	m.teleport(Vector3(9,.3,62)); await w(.6); m.touch=true; m.select_gun(1); await w(.2); ev(c,true); ev(c,false); await w(.2); chk("jumps with a gun",m.pl.global_position.y-g>.8); await w(.8); var fc:Vector2=m.hud.tb.fire.get_global_rect().get_center(); m.gun_t=0.; ev(fc,true); ev(fc,false); await F.call(); await F.call(); chk("quick tap on fire shoots",m.gun_t>0.); m.clear_wanted(); m.select_gun(-1)
	var ac:Vector2=m.hud.tb.gun.get_global_rect().get_center(); ev(ac,true); ev(ac,false); await w(.2); chk("quick tap on the gun picture opens the guns",m.hud.phone_open); m.hud.toggle_phone()
	m.summon("hyper"); await w(.4); ac=m.hud.tb.use.get_global_rect().get_center(); ev(ac,true); ev(ac,false); await w(.3); chk("quick tap on the car gets in",m.veh!=null); ac=m.hud.tb.fly.get_global_rect().get_center(); ev(ac,true); ev(ac,false); await w(.2); chk("quick tap on the plane flies",m.veh.flying); await get_tree().process_frame; var uc:Vector2=m.hud.tb.vup.get_global_rect().get_center(); ev(uc,true); await w(.5); ev(uc,false); chk("arrow up climbs",m.veh.global_position.y>3.); m.leave(); await w(2.)
	m.teleport(Vector3(-60,.3,490)); await w(1.); y0=m.pl.global_position.y; ev(c,true); ev(c,false); await w(.2); chk("the jump button brings him up, not out of the river",m.swimming and absf(m.pl.global_position.y-y0)<.6); done()
func icons()->void:
	m.world.auto_time=false; m.touch=true; m.hud.set_touch(true); m.teleport(Vector3(9,.3,62)); view(PI+2.,-.08,4.); await w(.6); m.select_gun(1); await w(.8); await shot("b1"); m.select_gun(-1); m.summon("hyper"); await w(.3); m.enter(m.vehicles[-1]); await w(.6); await shot("b2"); m.veh.toggle_fly(); await w(.5); await shot("b3"); m.leave()
	var g:=GridContainer.new(); g.columns=7; m.hud.root.add_child(g); g.position=Vector2(60,180)
	for n in ["jump","run","fire","gun","nogun","talk","car","exit","up","down","brake","fly","land","sit","lift","chai","auction","throne"]: var b=m.hud.tb.up.get_script().new(); b.h=m.hud; b.icon=n; b.custom_minimum_size=Vector2(120,120); g.add_child(b)
	await w(.2); await shot("b4"); done()
func jp()->void:
	m.world.auto_time=false; m.teleport(Vector3(9,.3,62)); await w(.6); m.pl.rotation.y=PI/2; view(0.,-.02,3.8); await w(.3); Input.action_press("up"); var i:=0
	for s in [.09,.25,.17,.17,.17]:
		await w(s); if i==0: Input.action_release("up")
		await shot("j%d"%i); i+=1
	done()
func clr()->void:
	m.world.auto_time=false; m.teleport(Vector3(9,.3,62)); view(.35,.0,2.2); await w(1.2); await shot("c1"); view(PI+.4,-.06,5.); await w(.6); await shot("c2"); done()

func gaits()->void: # side views of one full step, slow and fast, and how much a foot slides
	m.world.auto_time=false; m.people(false); m.traffic_on=false; m.teleport(Vector3(0,.3,30)); await w(.5); m.hud.visible=false; m.set_physics_process(false); m.set_process(false)
	var L:=[]; for n in ["sheru","elephant","lioness","rabbit","tiger","cub"]: var c:=Chara.new(); m.add_child(c); c.setup(m.world,n); c.physics_interpolation_mode=1; c.position=Vector3(0,.0,60+L.size()*1.7); c.rotation.y=0.; L.append(c)
	m.pl.visible=false; m.cam.global_position=Vector3(9.5,1.2,64.2); m.cam.look_at(Vector3(0,.9,64.2)); m.cam.fov=50
	for sp in [1.6,4.2,9.5]:
		for c in L: c.spd=sp*(1. if c.sc>.7 else .6)
		var worst:=0.; var was:={}
		for i in 60:
			for c in L:
				c.animate(1./60.)
				var o=Vector3(0,-.42,.03)*c.sc if not c.photo else Vector3(.06,-.4,.035)*(1. if c.sc>.7 else .5); var a:Vector3=c.sk.get_bone_global_pose(c.b.shinL)*o; var p:float=c.ph/TAU
				if i>25 and was.has(c) and p>.1 and p<.24 and was[c][1]<p: worst=maxf(worst,rep(absf((a.z-was[c][0])*60.+c.spd)/c.spd,c,p))
				was[c]=[a.z,p]
		print("SLIDE speed ",sp," worst ",snappedf(worst,.01)); chk("feet stay put at %.1f"%sp,worst<.15)
		for j in 4:
			for i in 60:
				if L[0].ph/TAU>=j*.25 and L[0].ph/TAU<j*.25+.06 and i>1: break
				for c in L: c.animate(1./60.)
			await get_tree().process_frame; await shot("g%d_%d"%[int(sp),j])
	done()
func rep(e_:float,c,p:float)->float:
	if e_>.1: print("   ",snappedf(c.sc,.01)," at ",snappedf(p,.01)," ",snappedf(e_,.01))
	return e_
func sounds()->void:
	m.world.auto_time=false; await w(.4); chk("no song at the start",not m.music.playing); m.flip_song(); await w(.1); chk("song button starts it",m.music.playing); m.flip_song(); await w(.1); chk("song button stops it",not m.music.playing)
	m.teleport(Vector3(9,.3,62)); await w(.5); m.set_meta("inp",Vector2(0,.6)); m.heard={}
	for i in 120: await get_tree().physics_frame
	m.set_meta("inp",Vector2.ZERO); chk("footsteps",m.heard.size()>1); await tap("up")
	for i in 90: await get_tree().physics_frame
	chk("jump sound",m.heard.has("jump")); chk("landing sound",m.heard.has("land")); chk("no birds, insects or crowd",m.amb.keys()==["river","wind"])
	for q in [[Vector3(9,.1,62),"stone"],[Vector3(40,.1,-60),"grass"],[Vector3(0,.1,-60),"stone"],[Vector3(-335,-.75,120),"water"]]: chk("ground "+q[1],m.world.surface(q[0])==q[1])
	m.teleport(Vector3(9,.3,62)); await w(.6); var x=m.person("tiger",m.pl.global_position+Vector3(3,0,3),0.); m.hush=0.; m.heard={}
	for i in 200: await get_tree().physics_frame
	print(m.heard.keys()); chk("animals speak",m.heard.keys().any(func(k): return k.ends_with("_m") or k.ends_with("_f"))); var all:=true; for h in m.HELLO: all=all and m.V.has(h[1]+"_m") and m.V.has(h[1]+"_f")
	chk("every line has a voice",all); x.die(Vector3.ZERO); m.hush=0.; var co=m.person("pol_wolf",m.pl.global_position+Vector3(9,0,6),0.); co.fixed=false; m.hush=0.; m.heard={}
	for i in 300: await get_tree().physics_frame
	print(m.heard.keys()); chk("police shout after a crime",m.heard.keys().any(func(k): return k.begins_with("p_"))); m.touch=true; m.hud.set_touch(true); var c:Vector2=m.hud.song_box().get_center(); var e:=InputEventScreenTouch.new(); e.index=3; e.position=m.hud.root.get_viewport_transform()*c if false else c; e.pressed=true; m.hud._input(e); chk("song by thumb",m.song_on); m.hud._input(e); chk("song off by thumb",not m.song_on); done()
func look1()->void:
	m.world.auto_time=false; m.teleport(Vector3(35,.3,190)); view(.5,-.05,4.); await w(1.2); await shot("L1"); m.teleport(Vector3(0,.8,-117)); view(0,-.05,5.); await w(1.); await shot("L2"); done()
func look2()->void:
	m.world.auto_time=false; m.teleport(m.world.family_home); view(.6,-.12,3.); await w(1.2); await shot("L3"); m.teleport(Vector3(9,.3,132)); m.world.hour=21.; m.world.hour_to=21.; view(PI+.3,.0,5.); await w(1.5); await shot("L4"); done()
func cnt()->void: # how many sounds begin in ten seconds of walking
	m.world.auto_time=false; await w(.5); m.set_meta("inp",Vector2(0,1)); var c:={}; var was:={}
	for i in 600:
		await get_tree().physics_frame
		for a in m.pool+m.feet+m.mouths+m.amb.values():
			var pos:float=a.get_playback_position() if a.playing else 99.
			if a.playing and (not was.has(a) or pos<was[a]-.001) and a.stream: var k:String=a.stream.resource_path.get_file(); c[k]=c.get(k,0)+1
			was[a]=pos
	print("COUNT ",c); done()
func mix()->void: # a short scene for listening to the balance: the recording goes to user://mix.wav
	var rec:=AudioEffectRecord.new(); AudioServer.add_bus_effect(0,rec); rec.set_recording_active(true); var t0:=Time.get_ticks_msec()
	var T:=func(n): print("AT %.2f %s"%[(Time.get_ticks_msec()-t0)*.001,n])
	var go:=func(n:int): for i in n: await get_tree().physics_frame
	m.world.auto_time=false; m.people(false); m.traffic_on=false; m.started=true; m.teleport(Vector3(9,.3,40)); m.yaw=PI; await go.call(90)
	T.call("street"); await go.call(180); T.call("walk"); m.set_meta("inp",Vector2(0,.6)); await go.call(240); T.call("run"); m.set_meta("inp",Vector2(0,1.2)); await go.call(200); m.set_meta("inp",Vector2.ZERO); await go.call(60)
	T.call("jump"); await tap("up"); await go.call(100); T.call("pistol"); m.select_gun(0); await go.call(60); m.shoot(); await go.call(100); m.select_gun(-1); await go.call(50)
	T.call("voice"); var x=m.person("tiger",m.pl.global_position+Vector3(2,0,2),0.); m.hush=0.; m.speak(x,"namaste_m",true); await go.call(150); x.queue_free(); m.npcs.erase(x)
	T.call("car"); var v=m.spawn("royal",m.pl.global_position+Vector3(-7,.5,4),0.); await go.call(20); m.enter(v); await go.call(60); m.set_meta("inp",Vector2(0,1)); await go.call(420); T.call("end"); rec.set_recording_active(false); var W:=rec.get_recording(); W.save_to_wav("user://mix.wav"); get_tree().quit()
func sndpage()->void:
	await w(.5); m.started=true; m.hud.toggle_phone(); m.hud.page("music"); await w(.6); await shot("snd1"); m.set_loud(1); m.set_chatty(2); m.hud.page("music"); await w(.2); await shot("snd2")
	chk("sounds soft",AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Sounds"))<-5.); chk("voices off",AudioServer.is_bus_mute(AudioServer.get_bus_index("Voices"))); m.set_loud(2); chk("sounds off",AudioServer.is_bus_mute(AudioServer.get_bus_index("Sounds"))); chk("song on its own",m.music.bus=="Master"); done()
func cost()->void: # what one picture of the game costs, at the quality a phone uses
	m.world.auto_time=false; m.started=true; m.touch=true; var G=Performance.get_monitor; var arg:=0
	for a in OS.get_cmdline_user_args(): if a.begins_with("spot="): arg=int(a.substr(5))
	var q:Array=[["street",Vector3(9,.3,40),PI],["mansion",Vector3(0,.3,-60),0.],["crossing",Vector3(70,.3,75),PI*.75],["high",Vector3(0,90,60),PI]][arg]
	m.set_tier(0); m.teleport(q[1]); m.yaw=q[2]; m.pitch=-.12; if arg==3: m.pl.set_physics_process(false); m.set_physics_process(false); m.pl.global_position.y=90.
	for i in 40: await get_tree().process_frame
	for t in [0,1]:
		m.set_tier(t); for i in 6: await get_tree().process_frame
		print("COST %s tier %d draws %d objects %d triangles %dk"%[q[0],t,G.call(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),G.call(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),G.call(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)/1000])
	done()
func fxpool()->void:
	var F:=func(n:int): for i in n: await get_tree().physics_frame
	m.traffic_on=false; m.people(false); m.started=true; m.teleport(Vector3(9,.3,62)); m.police_off=true; await F.call(60); m.select_gun(5)
	for r in 5:
		for i in 90: m.gun_t=0.; m.shoot(); await get_tree().physics_frame
		await F.call(150); print("PIECES ",m.fx.count)
	done()
func newer()->void: # the son rides along, bullets, burning cars, falling from high up
	var F:=func(n:int): for i in n: await get_tree().physics_frame
	m.traffic_on=false; m.people(false); m.started=true; m.world.auto_time=false; m.teleport(Vector3(9,.3,62)); await F.call(120)
	for k in ["super","cruiser","heli","jet","royal","sportbike","fighter","plane"]:
		var v=m.spawn(k,m.pl.global_position+Vector3(-9,.4,6),0.); await F.call(10); m.enter(v); await F.call(40)
		var d:float=m.son.global_position.distance_to(v.global_position); chk("son sits in %s (%.1f m)"%[k,d],m.son.car==v and d<v.hs.z+1.6 and m.son.c.pose in ["drive","ride"])
		m.set_meta("inp",Vector2(0,1)); await F.call(90); m.set_meta("inp",Vector2.ZERO); chk("he stays in his seat while %s drives"%k,m.son.global_position.distance_to(v.global_position)<v.hs.z+1.6); v.speed=0.; m.leave(); await F.call(50); chk("both get out of %s"%k,m.son.car==null and m.son.global_position.distance_to(m.pl.global_position)<9. and m.son.c.pose!="drive"); m.vehicles.erase(v); v.queue_free(); m.teleport(Vector3(9,.3,62)); await F.call(30)
	# falling
	for go in [0.,1.]:
		m.teleport(Vector3(0,75,-45)); m.set_meta("inp",Vector2(0,go*.6)); var seen:={}; var last:=0.; var still:=0; var tl:=0.
		for i in 420:
			await get_tree().physics_frame; seen[m.ch.pose]=true; if m.ch.pose=="sky": tl=maxf(tl,1.-m.ch.sk.global_basis.y.normalized().y)
			if m.ch.busy>0. and m.ch.sk.global_basis.y.y<-.5: seen["head over"]=true
			if m.ch.busy>0.: seen[m.ch.how]=true
			if m.son.c.pose=="sky": seen["son sky"]=true
			still=still+1 if m.pl.is_on_floor() and m.ch.busy<=0. else 0; if still>4: break
		print("FALL ",seen.keys()," lean ",snappedf(tl,.01)); chk("falls lying on the wind",seen.has("sky") and tl>.55); chk("feet first before the ground",seen.has("reach")); chk("lands with a "+("roll" if go>0. else "knee"),seen.has("roll" if go>0. else "kneel")); chk("the roll turns him right over",go==0. or seen.has("head over")); chk("son falls beside him",seen.has("son sky"))
		m.set_meta("inp",Vector2.ZERO); await F.call(150); chk("stands straight again",m.ch.body.transform.is_equal_approx(m.ch.body_t) and m.pl.is_on_floor()); chk("son is with him",m.son.global_position.distance_to(m.pl.global_position)<6. and absf(m.son.global_position.y-m.pl.global_position.y)<1.2)
	# a small jump is still a small jump
	m.teleport(Vector3(9,.3,62)); await F.call(40); var P:={}; await tap("up"); for i in 70: await get_tree().physics_frame; P[m.ch.pose]=true
	chk("a normal jump has no dive in it",not P.has("sky") and not P.has("reach"))
	# shooting
	m.touch=true
	for k in ["super","sedan","cruiser","boxy"]:
		m.clear_wanted(); m.police_off=true; m.teleport(Vector3(9,.3,62)); await F.call(20); var v=m.spawn(k,Vector3(9,.1,78),PI/2); await F.call(20); m.yaw=PI; m.pitch=-.05; m.select_gun(0); await F.call(20); var h0:int=v.hp; var n:=0
		while is_instance_valid(v) and not v.wreck and n<20: m.gun_t=0.; m.shoot(); n+=1; await F.call(16); if n==1: chk("first bullet reaches %s"%k,v.hp==h0-1)
		chk("%s explodes after some shots (%d)"%[k,n],is_instance_valid(v) and v.wreck and n>=5 and n<=9); chk("the wreck stays and burns",is_instance_valid(v) and v.fire!=null and not m.vehicles.has(v)); await F.call(200); chk("the wreck lies on the ground",is_instance_valid(v) and v.global_position.y<.8 and not v.air); m.select_gun(-1); v.scrap(); await F.call(5)
	var x=m.person("tiger",Vector3(9,.05,80),0.); x.fixed=true; m.select_gun(0); await F.call(30); m.gun_t=0.; m.shoot(); await F.call(12); chk("bullet reaches a person",x.dead)
	var v3=m.spawn("sedan",Vector3(9,.1,84),PI/2); await F.call(20); m.select_gun(4); await F.call(20); m.gun_t=0.; m.shoot(); await F.call(60); chk("rocket blows it up",not is_instance_valid(v3) or v3.wreck)
	# hundreds of shots must not leave anything behind
	m.select_gun(5); for i in 60: m.gun_t=0.; m.shoot(); await get_tree().physics_frame
	await w(2.5); var c0:int=m.fx.count; for i in 200: m.gun_t=0.; m.shoot(); await get_tree().physics_frame
	await w(2.5); print("EFFECT PIECES ",c0," -> ",m.fx.count); chk("effects are reused",m.fx.count<=c0+25); done()
func freeze()->void: # walks away after every change of quality and checks that the picture on the screen really follows
	m.world.auto_time=false; m.traffic_on=false; m.started=true; m.hud.root.visible=false; m.phone=true
	var spots:=[Vector3(9,.3,40),Vector3(9,.3,320),Vector3(0,.3,-60)]; var last:Image=null; var i:=0
	for q in [1,0,1,0,2,0,2,1,0]:
		if q==0 and i>2: m.easy=(m.easy+1)%4; m.sharp=[1.,1.,.84,.7][m.easy]
		m.set_tier(q); await get_tree().process_frame; m.teleport(spots[i%3]); m.yaw=PI+i; i+=1; for k in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var g:=get_viewport().get_texture().get_image(); g.resize(64,36); g.convert(Image.FORMAT_RGB8)
		if last:
			var a:=g.get_data(); var b:=last.get_data(); var s:=0.
			for k in a.size(): s+=absf(a[k]-b[k])
			chk("quality %d: the picture moves (%.1f)"%[q,s/a.size()],s/a.size()>4.)
		last=g
	done()
func cpu()->void: # how long the game's own thinking takes for one step, with a full street
	var F:=func(n:int): for i in n: await get_tree().physics_frame
	seed(5); m.world.auto_time=false; m.started=true; m.tier=1; m.teleport(Vector3(9,.3,110)); await F.call(400); m.set_meta("inp",Vector2(0,.5)); await F.call(60)
	for r in 4:
		var a:=Time.get_ticks_usec(); for i in 200: await get_tree().physics_frame
		print("CPU %.2f ms a step, people %d, cars %d"%[(Time.get_ticks_usec()-a)/200000.,m.npcs.size(),m.vehicles.size()])
	done()
func pics1()->void: # the fall and the landing on one knee, step by step
	m.world.auto_time=false; m.started=true; m.hud.root.visible=false; m.set_tier(0); m.traffic_on=false; m.people(false); m.teleport(Vector3(0,60,-45)); m.yaw=PI-.9; m.pitch=-.1; m.dist=4.2; var F:=func(k:int): for i in k: await get_tree().physics_frame
	await F.call(65); await shot("f0"); await F.call(40); m.yaw=PI/2.; m.pitch=-.35; await F.call(3); await shot("f1")
	while not (m.ch.pose=="reach"): await get_tree().physics_frame
	await F.call(4); await shot("f2")
	while m.ch.busy<=0.: await get_tree().physics_frame
	m.pitch=-.12; await F.call(9); await shot("f3"); await F.call(28); await shot("f4"); done()
func pics1b()->void: # the roll
	m.world.auto_time=false; m.started=true; m.hud.root.visible=false; m.set_tier(0); m.traffic_on=false; m.people(false); var F:=func(k:int): for i in k: await get_tree().physics_frame
	m.teleport(Vector3(0,28,-45)); m.set_meta("inp",Vector2(0,.6)); m.yaw=PI; await F.call(60); 
	while m.ch.busy<=0.: await get_tree().physics_frame
	m.set_process(false); m.cam.fov=50; for i in 6: await F.call(6); m.cam.global_position=m.pl.global_position+Vector3(4.2,1.3,.5); m.cam.look_at(m.pl.global_position+Vector3(0,.8,0)); await get_tree().process_frame; await shot("r%d"%i)
	done()
func pics2()->void: await seats(["heli"])
func pics2b()->void: await seats(["jet"])
func pics2c()->void: # the bullet on its way, and the burnt car from near
	m.world.auto_time=false; m.started=true; m.hud.root.visible=false; m.set_tier(0); m.traffic_on=false; m.people(false); m.teleport(Vector3(9,.3,62)); var F:=func(k:int): for i in k: await get_tree().physics_frame
	var v=m.spawn("sedan",Vector3(9,.1,84),PI/2.6,"9c1420"); m.yaw=PI; m.pitch=-.05; m.select_gun(1); await F.call(40); m.set_process(false); m.cam.global_position=Vector3(14,2.6,64); m.cam.look_at(Vector3(9,.9,76)); m.gun_t=0.; m.shoot(); await F.call(2); await get_tree().process_frame; await shot("b8"); await F.call(4); await shot("b9"); v.hurt(3); await F.call(70); m.cam.global_position=Vector3(12,2.4,76); m.cam.look_at(Vector3(9,1.,84)); await F.call(2); await shot("c0"); v.hurt(3); await F.call(26); await shot("c1"); await F.call(230); await shot("c2"); done()
func seats(L:Array)->void:
	m.world.auto_time=false; m.started=true; m.hud.root.visible=false; m.set_tier(0); m.traffic_on=false; m.people(false); var F:=func(k:int): for i in k: await get_tree().physics_frame
	for k in L:
		m.teleport(Vector3(9,.3,62)); var v=m.spawn(k,Vector3(9,.2,72),0.); await F.call(4); m.enter(v); await F.call(40); m.set_process(false); m.cam.fov=50
		for a in 2:
			var c:Vector3=v.global_position+(v.SEAT[k][0] if v.SEAT.has(k) else Vector3(0,1,0)); m.cam.global_position=c+[Vector3(2.4,1.3,3.),Vector3(-3.4,1.1,.2)][a]; m.cam.look_at(c); await get_tree().process_frame; await shot("s_%s%d"%[k,a])
		m.set_process(true); m.leave(); m.vehicles.erase(v); v.queue_free()
	done()
func pics3()->void: await blow(0)
func pics4()->void: await blow(1)
func blow(half:int)->void:
	m.world.auto_time=false; m.started=true; m.hud.root.visible=false; m.set_tier(half); m.traffic_on=false; m.people(false); m.teleport(Vector3(9,.3,62)); var F:=func(k:int): for i in k: await get_tree().physics_frame
	var v=m.spawn("sedan",Vector3(6,.1,74),PI/2.6,"9c1420"); m.yaw=PI; m.pitch=-.08; await F.call(20)
	if half==0:
		m.select_gun(1); await F.call(30); m.gun_t=0.; m.shoot(); await get_tree().process_frame; await shot("b0"); v.hurt(3); await F.call(50); await shot("b1"); v.hurt(3); await F.call(28); await shot("b2")
	else:
		v.hurt(4); await F.call(30); v.hurt(4)
		while not v.wreck: await get_tree().physics_frame
		for i in 5: await F.call([3,8,14,40,120][i]); await shot("b%d"%(3+i))
	done()
func parts()->void: # which things are drawn, seen from the street
	m.world.auto_time=false; m.started=true; m.set_tier(0); m.teleport(Vector3(9,.3,40)); m.yaw=PI; m.pitch=-.12; var G=Performance.get_monitor
	for i in 30: await get_tree().process_frame
	var rows:={}; var P:Array=m.cam.get_frustum(); var cp:Vector3=m.cam.global_position
	for q in get_tree().root.find_children("*","GeometryInstance3D",true,false):
		if not q.is_visible_in_tree(): continue
		var bb:AABB=q.global_transform*q.get_aabb(); var ce:=bb.get_center(); var r:=bb.size.length()*.5; var ok:=true
		for pl in P: if pl.distance_to(ce)>r: ok=false
		if not ok or (q.visibility_range_end>0. and ce.distance_to(cp)>q.visibility_range_end): continue
		var ms:Mesh=q.mesh if q is MeshInstance3D else (q.multimesh.mesh if q is MultiMeshInstance3D else null); if not ms: continue
		var o:Node=q; while o.get_parent() and o.get_parent()!=m and o.get_parent()!=m.world: o=o.get_parent()
		var k:String=("person" if o is Npc else "vehicle" if o is Vehicle else String(q.name).rstrip("0123456789") if o==q else String(o.name).rstrip("0123456789@")) ; var far:=" far" if ce.distance_to(cp)>90. else " near"; if q is MultiMeshInstance3D: far=" multi"; k=q.get_meta("kind","?")+" (%d surfaces, %d triangles)"%[ms.get_surface_count(),ms.get_faces().size()/3]
		var a:Array=rows.get_or_add(k+far,[0,0]); a[0]+=ms.get_surface_count(); a[1]+=1
	var L:=rows.keys(); L.sort_custom(func(a,b): return rows[a][0]>rows[b][0]); for k in L.slice(0,40): print("PART %4d draws %4d things  %s"%[rows[k][0],rows[k][1],k])
	done()
func costs()->void: # leaves out one thing at a time and times the picture
	m.world.auto_time=false; m.started=true; m.touch=true; m.set_tier(0); m.teleport(Vector3(9,.3,40)); m.yaw=PI; m.pitch=-.12
	for i in 30: await get_tree().process_frame
	m.set_physics_process(false); m.pl.set_physics_process(false); for x in m.npcs+m.vehicles: x.set_physics_process(false)
	var by:={}; for q in get_tree().root.find_children("*","MultiMeshInstance3D",true,false): by.get_or_add(q.get_meta("kind","?"),[]).append(q)
	var G:Array=[]; for q in m.world.get_children(): if q is MeshInstance3D and q.material_override==m.world.ground: G.append(q)
	var B:=[]; for k in ["b0","b1","b2","b3","b4"]: B+=by.get(k,[])
	var W:=[]; for k in ["t0","t1","t2","t3","t4"]: W+=by.get(k,[])
	var sets:=[["everything",[]],["ground",G],["trees",by.get("tree",[])],["shops below",B],["towers",W],["houses",by.get("house",[])],["palms lamps bushes",by.get("palm",[])+by.get("lamp",[])+by.get("bush",[])],["people",m.npcs],["cars",m.vehicles],["buttons and map",[m.hud.root]],["everything",[]]]
	for s in sets:
		var was:=[]; for q in s[1]: was.append(q.visible); q.visible=false
		for i in 3: await get_tree().process_frame
		var a:=Time.get_ticks_usec(); for i in 12: await RenderingServer.frame_post_draw
		print("TIME %6.1f ms without %s (%d)"%[(Time.get_ticks_usec()-a)/12000.,s[0],s[1].size()])
		for i in s[1].size(): s[1][i].visible=was[i]
	done()
func costs2()->void:
	m.world.auto_time=false; m.started=true; m.touch=true; m.set_tier(0); m.teleport(Vector3(9,.3,40)); m.yaw=PI; m.pitch=-.12
	for i in 30: await get_tree().process_frame
	m.set_physics_process(false); m.pl.set_physics_process(false); for x in m.npcs+m.vehicles: x.set_physics_process(false)
	var v:=get_viewport(); var W=m.world
	var T:=[["everything",func(_o): pass],["no smoothing",func(o): v.msaa_3d=1 if o else 0],["plain sky",func(o): W.env.background_mode=2 if o else 1],["no fill light",func(o): W.fill.visible=o],["no sunlight",func(o): W.sun.visible=o],["no fog",func(o): W.env.fog_enabled=o],["70% size",func(o): v.scaling_3d_scale=1. if o else .7],["no world",func(o): W.visible=o],["no rain boxes",func(o): W.goldp.visible=o],["water",func(o): for q in W.get_children(): if q is MeshInstance3D and q.material_override: q.visible=o],["everything",func(_o): pass]]
	for s in T:
		s[1].call(false); for i in 3: await get_tree().process_frame
		var a:=Time.get_ticks_usec(); for i in 14: await RenderingServer.frame_post_draw
		print("TIME %6.1f ms with %s"%[(Time.get_ticks_usec()-a)/14000.,s[0]]); s[1].call(true)
	done()
func cpu2()->void: # who does the thinking: leaves out one group at a time
	seed(5); m.world.auto_time=false; m.started=true; m.tier=0; m.teleport(Vector3(9,.3,110)); for i in 300: await get_tree().physics_frame
	var N:Array=m.npcs.duplicate(); var V:Array=m.vehicles.duplicate()
	var T:=[["everything",func(_o): pass],["no people",func(o): for x in N: if is_instance_valid(x): x.set_physics_process(o)],["no cars",func(o): for x in V: if is_instance_valid(x): x.set_physics_process(o)],["no main step",func(o): m.set_physics_process(o)],["no main picture step",func(o): m.set_process(o)],["no buttons",func(o): m.hud.set_process(o)],["everything",func(_o): pass]]
	for s in T:
		s[1].call(false); await get_tree().physics_frame; var a:=Time.get_ticks_usec(); for i in 240: await get_tree().physics_frame
		print("CPU %.2f ms with %s"%[(Time.get_ticks_usec()-a)/240000.,s[0]]); s[1].call(true)
	done()

func frames()->void: # the same walk through the street, timed
	seed(5); m.world.auto_time=false; m.started=true; m.touch=true
	if "easy" in m: m.easy=1
	m.set_tier(0); m.yaw=PI; m.pitch=-.1; m.teleport(Vector3(9,.3,40)); m.set_meta("inp",Vector2(0,.6)); for i in 25: await get_tree().process_frame
	for r in 3:
		var a:=Time.get_ticks_usec(); for i in 40: await RenderingServer.frame_post_draw
		print("FRAME %.1f ms"%((Time.get_ticks_usec()-a)/40000.))
	done()

func snap64()->PackedByteArray:
	await RenderingServer.frame_post_draw; var g:=get_viewport().get_texture().get_image(); g=g.get_region(Rect2i(g.get_width()/4,g.get_height()/5,g.get_width()/2,g.get_height()/2)); g.resize(64,36); g.convert(Image.FORMAT_RGB8); return g.get_data()
func diff(a:PackedByteArray,b:PackedByteArray)->float:
	var s:=0.; for i in a.size(): s+=absf(a[i]-b[i])
	return s/a.size()
func warm()->void: # a complete start as on a phone: loading, speed measurement, Play, walking, and the picture must follow all the time
	var t0:=Time.get_ticks_msec(); while not m.ready_to_play: await get_tree().process_frame
	print("READY after %.1f s, quality %d, easy %d, sharp %.2f, %.0f ms a picture"%[(Time.get_ticks_msec()-t0)/1000.,m.tier,m.easy,m.sharp,m.bench]); m.hud.start_p.get_meta("play").pressed.emit(); for i in 4: await get_tree().process_frame
	await shot("w0"); var last:=await snap64(); var q:=""
	for i in 7:
		m.set_meta("inp",Vector2(0,1)); m.yaw+=.9; var a:=Time.get_ticks_msec(); while Time.get_ticks_msec()-a<3200: await get_tree().process_frame
		var now:=await snap64(); var d:=diff(last,now); last=now; q+=" %d/%d/%.2f"%[m.tier,m.easy,m.sharp]; chk("the picture follows him (%.1f)"%d,d>3.); await shot("w%d"%(i+1))
	print("STEPS",q); done()

func drag(p:Vector2,i:int)->void: var e:=InputEventScreenDrag.new(); e.index=i; e.position=p; e.relative=Vector2(3,0); m.hud._input(e)
func at(k:String)->Vector2: return m.hud.tb[k].get_global_rect().get_center()
func vis_()->Array: return m.hud.tb.keys().filter(func(k): return m.hud.tb[k].visible)
func thumbs()->void: # walking with the circle, running only with its button, and the driving buttons, all with real fingers
	m.world.auto_time=false; m.people(false); m.traffic_on=false; m.touch=true; m.hud.set_touch(true); m.teleport(Vector3(0,.3,250)); m.yaw=0.; await w(1.); var F:=func(): await get_tree().physics_frame
	var S0:=Vector2(150,580); var sp:=func()->float: return Vector2(m.pl.velocity.x,m.pl.velocity.z).length()
	ev(S0,true,1); drag(S0+Vector2(0,-200),1); await w(.7); var a:float=sp.call(); chk("circle pushed fully: walks (%.1f)"%a,a>3.9 and a<4.5)
	drag(S0+Vector2(0,-25),1); await w(.5); a=sp.call(); chk("circle pushed a little: slow walk (%.1f)"%a,a>1.8 and a<3.6); drag(S0+Vector2(0,-200),1)
	ev(at("dn"),true,2); await w(.1); ev(at("dn"),false,2); await w(.8); a=sp.call(); chk("one tap on the run button: runs (%.1f)"%a,a>9. and m.hud.tb.dn.on)
	ev(at("dn"),true,2); await w(.1); ev(at("dn"),false,2); await w(.8); a=sp.call(); chk("tap again: walks (%.1f)"%a,a<4.5 and not m.hud.tb.dn.on)
	ev(at("dn"),true,2); await w(1.); a=sp.call(); ev(at("dn"),false,2); await w(.6); chk("held: runs while held (%.1f, then %.1f)"%[a,sp.call()],a>9. and sp.call()<4.5)
	ev(S0,false,1); await w(.5); chk("circle let go: stands (%.2f)"%sp.call(),sp.call()<.1)
	m.teleport(Vector3(450,.3,300)); m.pl.rotation.y=PI; m.summon("hyper"); await w(.4); ev(at("use"),true,1); ev(at("use"),false,1); await w(.3); chk("gets in",m.veh!=null); await get_tree().process_frame
	var v=m.veh; v.global_position=Vector3(450,.1,380); v.rotation.y=PI; v.speed=0.; print("SEEN ",vis_()); chk("driving buttons shown, walking ones hidden",["gas","brk","lft","rgt","nitro","horn","fly","use"].all(func(k): return m.hud.tb[k].visible) and not m.hud.tb.up.visible and not m.hud.tb.dn.visible and not m.hud.tb.talk.visible and m.hud.dial.visible)
	var ks:=vis_(); var over:=""; m.select_gun(0); await get_tree().process_frame; ks=vis_(); for i in ks.size(): for j in range(i+1,ks.size()): if m.hud.tb[ks[i]].get_global_rect().grow(-5).intersects(m.hud.tb[ks[j]].get_global_rect().grow(-5)) and at(ks[i]).distance_to(at(ks[j]))<(m.hud.tb[ks[i]].size.x+m.hud.tb[ks[j]].size.x)*.5-4.: over+=ks[i]+"/"+ks[j]+" "
	chk("no two buttons overlap "+over,over==""); m.select_gun(-1)
	ev(S0+Vector2(0,-190),true,3); chk("no walking circle in the car",m.hud.sid<0); ev(S0+Vector2(0,-190),false,3)
	ev(at("gas"),true,1); var top:=0.; var t100:=-1.; for q in 50: await F.call(); top=maxf(top,v.speed); if t100<0. and v.speed>27.8: t100=q/60.
	chk("gas: %.0f km/h after 0.8 s, 100 km/h after %.2f s"%[top*3.6,t100],top>27.8)
	v.global_position=Vector3(450,.1,380); await w(.1); var r0:float=v.rotation.y; ev(at("lft"),true,2); await w(.35); chk("left arrow turns left with the gas held (%.2f)"%(v.rotation.y-r0),v.rotation.y-r0>.05 and v.speed>25.)
	drag(at("rgt"),2); await w(.25); r0=v.rotation.y; await w(.3); chk("thumb slides to the right arrow (%.2f)"%(v.rotation.y-r0),v.rotation.y-r0<-.05); ev(at("rgt"),false,2); await w(.3)
	v.global_position=Vector3(450,.1,380); v.rotation=Vector3(0,PI,0); drag(at("brk"),1); await F.call(); var s0:float=v.speed; await w(.3); chk("slide to the brake slows (%.0f to %.0f)"%[s0,v.speed],v.speed<s0-10.); await w(3.); chk("brake held goes back (%.1f)"%v.speed,v.speed<-3.); ev(at("brk"),false,1); await w(1.5); chk("all let go: stops (%.1f)"%v.speed,absf(v.speed)<.5)
	# top speed on an endless straight: the car is put back on the road again and again
	var keep:=func(n:int): for q in n: await F.call(); v.rotation.y=PI; v.global_position=Vector3(450,v.global_position.y,v.global_position.z if v.global_position.z>0. else 380.)
	ev(at("gas"),true,1); await keep.call(420)
	var full:float=v.speed; ev(at("nitro"),true,2); await keep.call(200)
	chk("top %.0f km/h, with nitro %.0f km/h, flames %s"%[full*3.6,v.speed*3.6,v.jets.visible],full>105. and v.speed>full*1.3 and v.jets.visible)
	ev(at("nitro"),false,2); await w(.2); chk("nitro off: no flames",not v.jets.visible); ev(at("gas"),false,1)
	ev(at("fly"),true,1); ev(at("fly"),false,1); await w(.2); chk("flying shows up and down",v.flying and m.hud.tb.vup.visible and m.hud.tb.vdn.visible)
	ev(at("vup"),true,2); ev(at("gas"),true,1); await w(1.); var y1:float=v.global_position.y; chk("climbs (%.0f m)"%y1,y1>10.); drag(at("vdn"),2); await w(.8); chk("slides to down (%.0f m)"%v.global_position.y,v.global_position.y<y1)
	# out while fingers are still on the buttons: nothing may stay pressed
	ev(at("use"),true,4); await w(.2); ev(at("use"),false,4); await w(.2); chk("out with fingers down: no key stuck",m.veh==null and not Input.is_action_pressed("fw") and not Input.is_action_pressed("dn") and not Input.is_action_pressed("up") and m.hud.tb.up.visible and not m.hud.tb.gas.visible and not m.hud.dial.visible); ev(Vector2(1,1),false,1); ev(Vector2(1,1),false,2)
	await w(5.); ev(S0,true,1); drag(S0+Vector2(0,-200),1); await w(.8); chk("walks again afterwards (%.1f)"%sp.call(),sp.call()>3.5 and sp.call()<4.6); ev(S0,false,1); done()
func pics14()->void:
	m.world.auto_time=false; m.touch=true; m.hud.set_touch(true); m.teleport(Vector3(9,.3,62)); view(PI+2.,-.08,4.); await w(.4); ev(at("dn"),true,2); ev(at("dn"),false,2); ev(Vector2(150,580),true,1); drag(Vector2(150,480),1); await w(.5); await shot("n_walk"); ev(Vector2(150,480),false,1)
	m.teleport(Vector3(450,.3,300)); m.pl.rotation.y=PI; m.summon("hyper"); await w(.3); m.enter(m.vehicles[-1]); var v=m.veh; v.global_position=Vector3(450,.1,380); v.rotation.y=PI; await w(.3); await shot("n_car0"); ev(at("gas"),true,1); await w(1.4); ev(at("nitro"),true,2); ev(at("lft"),true,3); await w(.35); ev(at("lft"),false,3); await w(.3); await shot("n_nitro")
	view(m.yaw+.9,-.12); m.hud.look_idle=-9.; await w(.1); await shot("n_nitro2"); ev(at("nitro"),false,2); m.select_gun(0); v.toggle_fly(); ev(at("vup"),true,2); await w(1.); m.hud.look_idle=9.; await w(.6); await shot("n_fly"); m.select_gun(-1); m.hud.vehicle(null); m.leave()
	m.touch=false; m.hud.set_touch(false); m.teleport(Vector3(450,.3,300)); m.summon("sportbike"); await w(.3); m.enter(m.vehicles[-1]); v=m.veh; v.global_position=Vector3(450,.1,380); v.rotation.y=PI; m.set_meta("inp",Vector2(0,1)); Input.action_press("nitro"); await w(1.6); await shot("n_bike"); Input.action_release("nitro"); done()

func trees()->void: # everything he drives is stopped by trunks, palms and lamp posts; so is he on foot; bullets land on them too
	m.world.auto_time=false; m.people(false); m.traffic_on=false; await w(.4); for v in m.vehicles.duplicate(): if v.ai!="": m.vehicles.erase(v); v.queue_free()
	var W=m.world; var L:={"tree":[],"palm":[],"lamp":[]}; var F:=func(): await get_tree().physics_frame
	for c in W.trunks.get_children(): L["lamp" if c.shape.radius<.2 else ("tree" if c.shape.height/c.shape.radius<16. else "palm")].append(c)
	print("SEEN ",L.tree.size()," trees ",L.palm.size()," palms ",L.lamp.size()," lamps"); var sp:=get_tree().root.get_world_3d().direct_space_state; var inside:=0
	for v in m.vehicles:
		var q:=PhysicsShapeQueryParameters3D.new(); var b:=BoxShape3D.new(); b.size=v.hs*2.; q.shape=b; q.transform=Transform3D(v.global_basis,v.global_position+Vector3(0,v.hs.y+.05,0)); q.collision_mask=64; if sp.intersect_shape(q,1): inside+=1; print("INSIDE ",v.id,v.global_position)
	chk("no parked vehicle stands in a tree",inside==0)
	for id in ["hyper","royal","boxy","sportbike"]:
		var n:=0; var stop:=0
		for k in L: for c in L[k]:
			var p:Vector3=c.global_position; p.y=.12
			for a in 8: # a free run-up of 16 metres towards the middle of the trunk
				var d:=Vector3(sin(a*PI/4),0,cos(a*PI/4)); var q:=PhysicsShapeQueryParameters3D.new(); var b:=BoxShape3D.new(); b.size=Vector3(2.6,1.6,20.); q.shape=b; q.transform=Transform3D(Basis(Vector3.UP,a*PI/4),p-d*13.+Vector3(0,1.1,0)); q.collision_mask=1|4|64
				if not sp.intersect_shape(q,1).is_empty() or not W.IN.has_point(Vector2(p.x,p.z)): continue
				if n%9!=0: n+=1; break
				n+=1; m.summon(id); var v=m.vehicles[-1]; m.enter(v); v.global_position=p-d*(v.hs.z+9.); v.rotation=Vector3(0,a*PI/4,0); v.speed=70.; m.set_meta("inp",Vector2(0,1)); Input.action_press("nitro"); var past:=false
				for z in 30: await F.call(); if (v.global_position-p).dot(d)>0. and Vector2((v.global_position-p).x,(v.global_position-p).z).length()<v.hs.x+c.shape.radius-.12: past=true
				Input.action_release("nitro"); m.set_meta("inp",Vector2.ZERO); stop+=0 if past else 1; if past: print("THROUGH ",id," ",k," ",p)
				chk("%s against a %s: %s"%[id,k,"stopped" if not past else "WENT THROUGH"],not past); m.leave(); m.vehicles.erase(v); v.queue_free(); await F.call(); break
	var c=L.palm[3]; var p:Vector3=c.global_position; p.y=.1; m.teleport(p-Vector3(0,0,3.)); m.yaw=PI; m.set_meta("inp",Vector2(0,1)); var near:=9.; for z in 90: await F.call(); near=minf(near,Vector2(m.pl.global_position.x-p.x,m.pl.global_position.z-p.z).length())
	m.set_meta("inp",Vector2.ZERO); chk("on foot he goes round a palm (%.2f m)"%near,near>.5)
	var t=L.tree[5]; m.summon("super"); var v=m.vehicles[-1]; m.enter(v); v.flying=true; var top:Vector3=t.global_position; top.y=t.shape.height*1.25; v.global_position=top-Vector3(0,.6,14.); v.rotation=Vector3.ZERO; v.speed=60.; m.set_meta("inp",Vector2(0,1)); var deep:=99.; for z in 40: await F.call(); deep=minf(deep,v.global_position.distance_to(top-Vector3(0,.6,0)))
	m.set_meta("inp",Vector2.ZERO); chk("a flying car does not go through the leaves (%.1f m from the middle)"%deep,deep>2.); done()
func speech()->void: # someone speaks to him: loud, clear, everything else steps back
	m.world.auto_time=false; m.traffic_on=false; m.teleport(Vector3(9,.3,62)); m.summon("hyper"); await w(1.5); var B:=AudioServer.get_bus_index("Sounds"); var a:=AudioServer.get_bus_volume_db(B); m.hush=0.
	var x=m.person("tiger",Vector3(12,.05,66),0.); await w(.1); m.hush=0.; m.greet(x); await w(.5); var b:=AudioServer.get_bus_volume_db(B); chk("other sounds step back (%.0f to %.0f dB)"%[a,b],b<a-9.); chk("his voice is at full level",m.mouths.any(func(q): return q.playing and q.volume_db>=0. and q.unit_size>=16.))
	await w(4.); m.hush=0.; m.people(false); await w(1.5); chk("and come back afterwards (%.0f dB)"%AudioServer.get_bus_volume_db(B),AudioServer.get_bus_volume_db(B)>a-.5)
	var n:=0; for q in m.feet: if q.playing: n+=1
	chk("nobody else's footsteps",n==0); done()
# pictures from outside the city: on the ground, from the air and far away
func outsee()->void:
	m.world.auto_time=false; var i:=0
	for q in [[Vector3(-420,.4,120),1.2,-.05],[Vector3(0,.4,600),0.,-.06],[Vector3(700,.4,300),1.6,-.05],[Vector3(-900,60,-600),.7,-.16],[Vector3(1200,140,900),2.2,-.2],[Vector3(2600,90,300),-1.6,-.12]]:
		m.teleport(q[0]); if q[0].y>5.: m.summon("jet"); await w(.3); m.enter(m.vehicles[-1]); m.veh.flying=true; m.veh.global_position=q[0]; m.veh.rotation.y=q[1]+PI
		view(q[1],q[2],6.); await w(.5); await shot("out%d"%i); i+=1
		if m.veh: m.leave()
	done()
# ---------- version 1.5: water, boats, the stone bridge, the golden island ----------
func pic(p:Vector3,y:float,pt:float,d:float,n:String)->void: m.teleport(p); m.pl.rotation.y=y+PI; view(y,pt,d); await w(.55); view(y,pt,d); await shot(n)
func land1()->void:
	quick=true; m.world.auto_time=false; await pic(Vector3(3,.3,617),PI,-.08,6.,"n0"); await pic(Vector3(0,.3,860),PI,-.12,7.,"n1"); await pic(Vector3(0,.3,1124),PI,-.05,7.,"n2"); await pic(Vector3(0,.3,1200),PI,-.04,7.,"n3"); await pic(Vector3(0,1.5,1254),PI,-.05,5.,"n4"); await pic(Vector3(60,.3,1390),2.3,-.1,7.,"n5"); done()
func land2()->void:
	quick=true; m.world.auto_time=false; var i:=0
	for k in ["jetski","speedboat","yacht","steamer"]:
		m.teleport(Vector3(120,.3,1360)); await w(.2); m.call_boat(k); m.set_meta("inp",Vector2(0,1)); view(m.veh.rotation.y+PI+.5,-.14); await w(2.2); view(m.veh.rotation.y+PI+.6,-.14); await shot("b%d"%i); i+=1; m.set_meta("inp",Vector2.ZERO); view(m.veh.rotation.y+.5,-.12,m.veh.hs.z*.9+3.); await w(.3); await shot("b%d"%i); i+=1; m.leave()
	done()
func land3()->void:
	quick=true; m.world.auto_time=false; m.teleport(Vector3(120,.3,1360)); await w(.2); m.call_boat("speedboat"); m.veh.global_position=Vector3(500,-.7,900); m.veh.rotation.y=1.; m.set_meta("inp",Vector2(0,1)); await w(3.); view(m.veh.rotation.y+PI+.9,-.35,16.); await w(.3); await shot("c0")
	m.world.hour_to=18.3; await w(2.5); view(m.veh.rotation.y+PI+.2,-.1,9.); await w(.2); await shot("c1"); m.world.hour_to=22.; await w(3.); await shot("c2"); m.world.hour_to=12.; m.world.set_weather("storm"); await w(3.5); await shot("c3"); m.world.set_weather("clear"); m.leave(); await w(1.)
	await pic(Vector3(-20,.3,467),PI,-.25,6.,"c4"); await pic(Vector3(90,-.6,540),2.,-.1,7.,"c5"); done()
func seatsee(a:int,b:int)->void:
	quick=true; m.world.auto_time=false; m.people(false); m.traffic_on=false; var L:=[]; var by:={}
	for r in m.world.rooms: if not by.has(r.k): by[r.k]=r
	m.hud.root.visible=false; m.set_process(false)
	for k in by: var n:int=JSON.parse_string(FileAccess.get_file_as_string("res://models/w_in_%s.json"%k)).seats.size(); for i in n: L.append([k,i])
	L.append(["bench",0]); L.append(["throne",0]); L.append(["throne",1]); print("SEATS ",L.size())
	for j in range(a,mini(b,L.size())):
		if pickseats.size() and not j in pickseats: continue
		var q:Array=L[j]; m.seated=false
		if q[0]=="bench": var c:Array=m.world.park[0]; m.pl.global_position=c[0]+Vector3(0,.1,0)+Basis(Vector3.UP,c[1])*Vector3(0,0,.9); m.focus=m.pl.global_position
		elif q[0]=="throne": m.pl.global_position=Vector3(0,.8,-129.5) if q[1]==0 else Vector3(0,1.5,1270); m.focus=m.pl.global_position
		else:
			var r=by[q[0]]; m.focus=r.x*Vector3(0,.6,3); m.pl.global_position=m.focus; await w(.35)
			if r.n==null: m.world.furnish(r)
			await w(.1); var s:Array=r.n.get_meta("d").seats[q[1]]; m.pl.global_position=r.x*(Vector3(s[0],s[1]-.45,s[2])+Vector3(sin(deg_to_rad(s[3])),0,cos(deg_to_rad(s[3])))*.8); m.focus=m.pl.global_position; m.pl.velocity=Vector3.ZERO
		await w(.25); m.set_process(true); await get_tree().process_frame; m.set_process(false); m.pl.reset_physics_interpolation(); if q[0]=="throne": m.hud.activity("throne")
		else: m.use()
		await w(.5); var X:Transform3D=m.pl.global_transform; m.cam.fov=52; m.cam.global_position=X*Vector3(1.5,1.15,2.5); m.cam.look_at(X*Vector3(0,.75,.15)); print("SEAT %d %s%d seated=%s zone=%s"%[j,q[0],q[1],m.seated,m.zone]); await shot("st%02d"%j)
	done()
func seat1()->void: await seatsee(0,18)
func seat2()->void: await seatsee(18,36)
func seat3()->void: await seatsee(36,60)
func seat4()->void: await seatsee(49,60)
func seat5()->void: # one of each kind only, close up
	pickseats=[0,3,9,13,28,30,37,46]; await seatsee(0,60)
var pickseats:=[]
var F:=func(k:int): for i in k: await get_tree().physics_frame
func calm()->void: m.world.auto_time=false; m.people(false); m.traffic_on=false; await w(.3)
func boatsok()->void: # every boat: comes when called, floats, drives, turns, stops at land, lands only on water, lets him off
	await calm(); var W=m.world
	for k in ["jetski","speedboat","yacht","steamer"]:
		m.teleport(Vector3(9,.3,62)); await F.call(5); m.call_boat(k); await F.call(60); var v=m.veh; chk(k+" comes to the water",v!=null and v.id==k and W.on_water(v.global_position))
		if v==null: continue
		m.leave(); m.teleport(Vector3(200,.3,1262)); m.call_boat(k); v=m.veh; v.global_position=Vector3(700,W.WL,1262); v.rotation.y=PI/2; v.drift=Vector3.ZERO; await F.call(60); var lo:=9.; var hi:=-9.; m.set_meta("inp",Vector2(0,1)); var t90:=0.
		for i in 900:
			await get_tree().physics_frame; lo=minf(lo,v.global_position.y); hi=maxf(hi,v.global_position.y); if t90==0. and v.speed>v.D[k][3]*.9: t90=i/60.
		print("BOAT %s speed %.1f of %.0f, 90%% after %.1f s, height %.2f to %.2f"%[k,v.speed,v.D[k][3],t90,lo,hi]); chk(k+" is fast",v.speed>v.D[k][3]*.9); chk(k+" floats",lo>W.WL-.6 and hi<W.WL+1.)
		var a:float=v.rotation.y; m.set_meta("inp",Vector2(1,1)); await F.call(120); chk(k+" turns right",angle_difference(a,v.rotation.y)<-.25); m.set_meta("inp",Vector2.ZERO)
		for q in [[Vector3(330,W.WL,1262),-PI/2,"golden island"],[Vector3(80,W.WL,850),-PI/2,"bridge"],[Vector3(700,W.WL,200),-PI/2,"city"]]:
			v.global_position=q[0]; v.rotation.y=q[1]; v.speed=v.D[k][3]; v.drift=Vector3.ZERO; m.set_meta("inp",Vector2(0,1)); await F.call(420); var p:Vector3=v.global_position; m.set_meta("inp",Vector2.ZERO)
			chk("%s stops at the %s"%[k,q[2]],(W.on_water(p) or q[2]=="golden island" and W.isle2_d(Vector2(p.x,p.z))<9.) and p.y<1.2); if not W.on_water(p): print("   at ",p)
		m.leave(); await F.call(50); chk(k+" lets him off",m.veh==null and (m.pl.is_on_floor() or m.swimming) and m.pl.global_position.y<2.); print("   he stands at ",m.pl.global_position," water ",W.on_water(m.pl.global_position))
	m.call_boat("speedboat"); var v=m.veh; v.toggle_fly(); v.global_position=Vector3(9,3,62); await F.call(3); v.toggle_fly(); chk("a boat does not land on a street",v.flying); v.global_position=Vector3(900,3,900); v.toggle_fly(); await F.call(90); chk("and lands on water",not v.flying and v.global_position.y<0.); m.leave(); done()
func setu()->void: # drives over the bridge as fast as it goes, and tries to break through the sides
	await calm(); var v=m.spawn("hyper",Vector3(0,.2,560),0.); await F.call(20); m.enter(v); m.set_meta("inp",Vector2(0,1)); var lo:=9.; var hi:=-9.; var drop:=0.; var was:=0.; var t:=0
	while v.global_position.z<1205. and t<1500: await get_tree().physics_frame; t+=1; lo=minf(lo,v.global_position.y); hi=maxf(hi,v.global_position.y); drop=maxf(drop,was-v.speed); was=v.speed
	print("SETU %.1f s, height %.2f to %.2f, biggest jolt %.1f m/s, x %.2f, z %.0f"%[t/60.,lo,hi,drop,v.global_position.x,v.global_position.z]); chk("drives over the bridge to the island",v.global_position.z>=1205.); chk("smoothly",lo>-.3 and hi<.6 and drop<3.)
	for s in [1.,-1.]:
		for z in [700.,860.,1040.]: v.global_position=Vector3(0,.2,z); v.rotation.y=s*.6; v.speed=80.; v.knock=Vector3.ZERO; await F.call(150); chk("the side holds",absf(v.global_position.x)<9. and v.global_position.y>-.5); if absf(v.global_position.x)>9.: print("   ",v.global_position)
	m.set_meta("inp",Vector2.ZERO); m.leave(); m.teleport(Vector3(0,.3,900)); chk("he walks the bridge",await go(Vector3(0,.3,900),Vector3(3,.3,935),9.)); done()
func isleok()->void: # firm ground everywhere on the island, into the palace, up on the throne, out to the pier, down the beach
	await calm(); m.set_physics_process(false); m.set_process(false); var bad_:=0; var sp:PhysicsDirectSpaceState3D=m.get_world_3d().direct_space_state
	for i in 1200: var a:=i*2.39996; var r:=sqrt(i/1200.)*175.; var p:=Vector3(cos(a)*r,30,1262.1+sin(a)*r); var h:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3(0,40,0),1|32)); if h.is_empty(): bad_+=1; print("  hole ",p)
	chk("no holes in the island",bad_==0); m.set_physics_process(true); m.set_process(true)
	m.teleport(Vector3(0,.3,1225)); chk("into the palace",await go(Vector3(0,.3,1225),Vector3(0,1.4,1258),12.)); chk("up the palace steps",m.pl.global_position.y>1.); chk("to the throne",await walk_to(Vector3(0,1.4,1270.5),8.)); await w(.3); chk("throne offered",m.zone=="throne"); m.use(); await F.call(5); chk("sits on it",m.seated); await F.call(60); m.set_meta("inp",Vector2(0,1)); await F.call(30); m.set_meta("inp",Vector2.ZERO); await F.call(40); chk("and gets up",not m.seated and m.pl.is_on_floor())
	var pg:bool=await go(Vector3(140,.4,1172),Vector3(204,.4,1172),20.); print("   pier ",m.pl.global_position); chk("along the pier",pg and m.pl.global_position.y>-.3); chk("down the beach into the water",await go(Vector3(120,.4,1340),Vector3(150,.4,1370),15.)); await F.call(30); print("   ",m.pl.global_position); chk("he swims off the beach",m.swimming); chk("and back up",await walk_to(Vector3(112,.4,1330),15.) and m.pl.global_position.y>-.2)
	var hang:=0; for x in m.npcs: if x.fixed and x.global_position.z>500. and not x.sit: var p:Vector3=x.global_position; var h:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3(0,1.2,0),p-Vector3(0,6,0),1|32)); var e:float=p.y-h.position.y if h else 9.; if absf(e)>.12: hang+=1; print("  ",x.who," ",p," off by ",e)
	chk("everybody on the ground",hang==0); done()
func roofs()->void: # he stands still and level on every kind of roof, and does not tremble
	await calm(); var by:={}; var n:=0; var sp:PhysicsDirectSpaceState3D=m.get_world_3d().direct_space_state; var L:=[]
	for d in m.world.towers: if d.r!=null: L.append(d.r)
	for r in m.world.rooms: if not by.has(r.k): by[r.k]=1; L.append(r.x*Vector3(1,60,1)); L.append(r.x*Vector3(-4,60,4))
	L.append(Vector3(0,30,-140)); L.append(Vector3(8,30,-133)); L.append(Vector3(0,40,1262)); L.append(Vector3(14,40,1256)); L.append(Vector3(0,20,637))
	for i in range(0,L.size(),maxi(1,L.size()/45)):
		var p:Vector3=L[i]; var h:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3(0,3,0),p-Vector3(0,80,0),1|32)); if h.is_empty(): print("  no roof ",p); continue
		m.teleport(h.position+Vector3(0,.25,0)); await F.call(45); var lo:=1e9; var hi:=-1e9; var fl:=0; var a:Vector3=m.pl.global_position
		for k in 60: await get_tree().physics_frame; lo=minf(lo,m.pl.global_position.y); hi=maxf(hi,m.pl.global_position.y); fl+=int(m.pl.is_on_floor())
		n+=1; if hi-lo>.02 or fl<58 or a.distance_to(m.pl.global_position)>.05: chk("stands firm at %s: moved %.3f, on floor %d of 60, slid %.2f"%[a,hi-lo,fl,a.distance_to(m.pl.global_position)],false)
	chk("stood on %d roofs"%n,n>20); done()
func talkok()->void: # the two dialogues, one after the other, then quiet; the chat; and everything comes back next time
	await calm(); chk("quiet at the start",not m.music.playing and not m.song_on); m.flip_song(); await F.call(3); chk("first the GDP dialogue",m.music.playing and m.music.stream.resource_path.ends_with("gdp.mp3")); chk("with words on the screen",m.hud.ln.text.begins_with("Pakistan"))
	m.next_song(); await F.call(3); chk("then Dhamaka",m.music.stream.resource_path.ends_with("jalwa.mp3") and m.song_on); m.music.stop(); m.next_song(); await F.call(3); chk("then quiet",not m.song_on and not m.music.playing); m.flip_song(); await F.call(2); m.flip_song(); await F.call(2); chk("pressed again it stops at once",not m.music.playing and m.hud.ln_t<=.1)
	chk("Tadban is gone",not ResourceLoader.exists("res://audio/anthem.mp3") and not ResourceLoader.exists("res://audio/hook.mp3")); var said_:={}; for i in 4: m.voice.stop(); m.talk(); await F.call(2); said_[m.voice.stream.resource_path.get_file()]=1
	chk("all four lines take turns",said_.size()==4 or said_.has("son.mp3")); m.voice.stop(); m.store="user://test_sheru.json"
	if not m.hud.phone_open: m.hud.toggle_phone()
	m.hud.page("chat"); var n:int=m.chat.size(); m.send(5); await w(2.); chk("message and answer in the chat",m.chat.size()==n+2 and m.chat[-2][0]=="Sheru Bhai" and m.chat[-1][0]=="Weather office"); m.send(6); await w(1.2); chk("bank answers","trillion" in m.chat[-1][1])
	m.hud.page("boats"); chk("boats page",true); m.hud.toggle_phone(); m.send(1); await w(2.2); chk("boat by message",m.veh!=null and m.veh.id=="speedboat"); m.leave(); m.send(0); await w(2.2); chk("car by message",m.vehicles[-1].id=="royal")
	m.money=1234.5; m.world.set_weather("snow"); m.world.hour_to=20.; m.set_chatty(2); var last=m.chat[-1]; m.keep_all(); m.money=1.; m.world.set_weather("clear"); m.world.hour_to=9.; m.set_chatty(0); m.chat=[]; m.bring_back(); chk("money, weather, time, settings and chat come back",m.money==1234.5 and m.world.weather=="snow" and absf(m.world.hour_to-20.)<.01 and m.chatty==2 and m.chat[-1]==last)
	for t in ["","{","[1,2]","{\"money\":\"x\",\"chat\":[1,[2],[1,2,3]],\"weather\":7,\"quality\":99}"]: var f:=FileAccess.open(m.store,FileAccess.WRITE); f.store_string(t); f.close(); m.bring_back()
	chk("a damaged save does no harm",m.chat.size()<=1 and m.world.weather in ["snow","clear"]); DirAccess.remove_absolute(m.store); done()
func speeds()->void: # how fast each one pulls away, against version 1.4
	await calm(); var old:={"royal":64,"super":96,"hyper":112,"coupe":88,"boxy":58,"legend":62,"sedan":78,"classic":50,"police":66,"cruiser":60,"sportbike":94}; var seen:={}
	for k in old:
		m.teleport(Vector3(450,.3,120)); var v=m.spawn(k,Vector3(450,.1,340),PI); await F.call(5); m.enter(v); m.set_meta("inp",Vector2(0,1)); var t100:=0.; var s3:=0.
		for i in 240: await get_tree().physics_frame; if t100==0. and v.speed>27.8: t100=i/60.
		s3=v.speed; m.set_meta("inp",Vector2.ZERO); print("SPEED %-10s top %3.0f km/h (was %3.0f), 0-100 in %.1f s, %3.0f km/h after 4 s"%[k,v.D[k][3]*3.6,old[k]*3.6,t100,s3*3.6]); chk(k+" is faster than before",v.D[k][3]>old[k]*1.1 and s3>old[k]*.75); seen[v.D[k][3]]=1; m.leave(); m.vehicles.erase(v); v.queue_free()
	chk("each its own speed",seen.size()==old.size()); done()
func wrapok()->void: # endlessly in one direction: the world goes round without a jolt
	await calm(); m.call_boat("speedboat"); var v=m.veh; v.global_position=Vector3(11985,m.world.WL,900); v.rotation.y=PI/2; v.speed=56.; m.set_meta("inp",Vector2(0,1)); var d0:Vector3=m.cam.global_position-v.global_position; await F.call(60); v.global_position.x=11985.; m.focus=v.global_position; await F.call(4); d0=m.cam.global_position-v.global_position; var worst:=0.; var went:=false
	for i in 60:
		var x0:float=v.global_position.x; await get_tree().physics_frame; went=went or v.global_position.x<0.; var d1:Vector3=m.cam.global_position-v.global_position; worst=maxf(worst,(d1-d0).length()); if (d1-d0).length()>1.5: print("  jump ",i," ",(d1-d0) ," x ",x0," -> ",v.global_position.x)
		d0=d1
	print("WRAP camera moved against the boat by at most ",worst," in one step, now at ",v.global_position); chk("goes round",went and v.global_position.x<-11000.); chk("the picture does not jump",worst<4.); m.set_meta("inp",Vector2.ZERO); chk("there are islands there",m.world.isle_at.size()>20); done()

func decks()->void: # he can walk about on the decks of a boat that lies on the waves, and the son comes along
	await calm()
	for q in [["yacht",[Vector3(0,3.,-10.),Vector3(0,6.5,.2),Vector3(0,3.4,9.)]],["steamer",[Vector3(3.,5.,22.),Vector3(-1.5,12.,4.),Vector3(4.5,4.,-22.)]],["speedboat",[Vector3(-.4,1.4,-1.4)]]]:
		m.teleport(Vector3(200,.3,1262)); m.call_boat(q[0]); var v=m.veh; v.global_position=Vector3({"yacht":620,"steamer":720,"speedboat":840}[q[0]],m.world.WL,1262); v.speed=0.; v.drift=Vector3.ZERO; await F.call(60)
		if m.son: print("  son car ",m.son.car," at ",m.son.global_position," boat ",v.global_position); chk("the son is on board the "+q[0],m.son.car==v and m.son.global_position.distance_to(v.global_position)<v.hs.z+8.)
		m.leave()
		for l in q[1]:
			m.pl.global_position=v.to_global(l); m.vy=0.; await F.call(50); var a:Vector3=v.to_local(m.pl.global_position); var fl:=0; var worst:=0.; var y0:float=m.pl.global_position.y
			for i in 90:
				await get_tree().physics_frame; fl+=int(m.pl.is_on_floor())
				if absf(m.pl.global_position.y-y0)>.05 and worst<.05: print("   step ",i," he ",y0," -> ",m.pl.global_position.y," boat ",v.global_position.y," vy ",v.vy," far ",v.global_position.distance_to(m.focus))
				worst=maxf(worst,absf(m.pl.global_position.y-y0)); y0=m.pl.global_position.y
			var b:Vector3=v.to_local(m.pl.global_position); print("  deck ",q[0]," ",l," -> ",a," on floor ",fl," biggest step ",worst); chk("stands on the %s"%q[0],fl>80 and a.y>.2 and worst<.05 and Vector2(a.x-b.x,a.z-b.z).length()<.5)
	done()
func phone15()->void:
	quick=true; m.world.auto_time=false; m.started=true; m.teleport(Vector3(9,.3,62)); view(PI+.2,-.05,5.); await w(.6); m.hud.toggle_phone(); await w(1.); await shot("p0"); m.hud.page("boats"); await w(.3); await shot("p1"); m.hud.page("garage"); await w(.3); await shot("p2")
	m.hud.page("chat"); m.send(6); await w(1.5); m.note("Tiger","Sheru Bhai, namaste! Aaj kya plan hai?"); m.note("Sheru Bhai","Dhamaka dhamaka! Sheru Bhai ka jalwa!"); await w(.5); await shot("p3"); m.hud.page("music"); await w(.3); await shot("p4"); m.hud.page("map"); await w(.3); await shot("p5"); m.hud.toggle_phone(); m.flip_song(); await w(1.2); await shot("p6"); done()
func folk1()->void:
	quick=true; m.world.auto_time=false; m.hud.root.visible=false
	for q in [["f0",Vector3(-36,.3,51),0.1],["f1",Vector3(0,.3,-28),PI+PI],["f2",Vector3(-120,.3,466),0.],["f3",Vector3(0,.3,1224),PI],["f4",Vector3(0,.3,1234),PI],["f5",Vector3(-22,.3,1154),PI/2+.5]]: m.pl.visible=false; await pic(q[1],q[2],-.03,3.,q[0])
	done()
func land4()->void:
	quick=true; m.world.auto_time=false; m.teleport(Vector3(120,.3,1360)); await w(.2); m.call_boat("steamer"); m.veh.global_position=Vector3(520,-.7,1000); m.veh.rotation.y=PI/2; m.set_meta("inp",Vector2(0,1)); await w(3.); view(m.veh.rotation.y+PI+.5,-.14); await w(.2); await shot("b6"); view(m.veh.rotation.y+.5,-.12,m.veh.hs.z*.9+3.); await w(.3); await shot("b7"); view(m.veh.rotation.y+2.2,-.1,3.); m.set_process(true); await w(.3); await shot("b8"); done()

func deckpic()->void:
	quick=true; m.world.auto_time=false; m.people(false); m.hud.root.visible=false
	for q in [["yacht",Vector3(0,2.2,9.5),2.4,"d0"],["steamer",Vector3(2.,3.2,21.),2.6,"d1"],["steamer",Vector3(-1.5,11.4,4.5),2.9,"d2"],["speedboat",Vector3(-.4,.8,-.8),2.4,"d3"]]:
		m.teleport(Vector3(200,.3,1262)); m.call_boat(q[0]); var v=m.veh; v.global_position=Vector3(700+m.vehicles.size()*3.,m.world.WL,1262); await w(.4)
		if q[3]!="d2": m.leave(); m.pl.global_position=v.to_global(q[1]); m.vy=0.; m.focus=m.pl.global_position; await w(.6)
		m.set_process(false); m.cam.fov=60; m.cam.global_position=v.to_global(q[1]+Vector3(2.6,1.2,3.2)); m.cam.look_at(v.to_global(q[1]+Vector3(0,.8,0))); await w(.1); await shot(q[3]); m.set_process(true)
		if m.veh: m.leave()
	done()

func watercost()->void: # the time of one picture, street against open water, at phone quality
	m.world.auto_time=false; m.started=true; m.touch=true; if "easy" in m: m.easy=1
	m.set_tier(0); m.people(false); m.traffic_on=false
	for q in [["street",Vector3(9,.3,40),PI,-.1],["river",Vector3(700,.0,700),.6,-.14],["island",Vector3(0,.3,1130),PI,-.05],["bridge",Vector3(0,.3,800),PI,-.1],["mansion",Vector3(0,.3,-50),0.,-.05]]:
		m.teleport(q[1]); m.yaw=q[2]; m.pitch=q[3]; for i in 12: await RenderingServer.frame_post_draw
		var a:=Time.get_ticks_usec(); for i in 14: await RenderingServer.frame_post_draw
		print("FRAME %-8s %.1f ms  draws %d  triangles %dk"%[q[0],(Time.get_ticks_usec()-a)/14000.,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)/1000])
	done()
func parts2()->void: # single far things by name
	m.world.auto_time=false; m.set_tier(0); m.teleport(Vector3(9,.3,40)); m.yaw=PI; m.pitch=-.12; await w(.6); var cp:Vector3=m.cam.global_position; var r:={}
	for q in m.world.get_children(): if q is MeshInstance3D and q.visible and m.cam.is_position_in_frustum(q.global_position) and not (q.visibility_range_end>0. and q.global_position.distance_to(cp)>q.visibility_range_end): var k:=str(q.mesh.resource_path.get_file() if q.mesh.resource_path!="" else q.mesh.get_class())+" "+str(q.mesh.get_faces().size()/3); r[k]=r.get(k,0)+1
	print("P2 ",r); done()
func air1()->void: # general look from above and from the edges
	quick=true; m.world.auto_time=false; var i:=0
	for q in [[Vector3(0,220,1650),0.,-.42],[Vector3(300,150,700),2.5,-.3],[Vector3(-420,60,560),-.9,-.2],[Vector3(620,40,470),1.2,-.1],[Vector3(0,.3,520),PI,-.05],[Vector3(-50,.3,1180),PI*.75,-.08]]:
		if q[0].y>5.: m.teleport(Vector3(450,.4,200)); m.summon("jet"); await w(.2); m.enter(m.vehicles[-1]); m.veh.flying=true; m.veh.global_position=q[0]; m.veh.rotation.y=q[1]+PI; m.focus=q[0]
		else: m.teleport(q[0])
		view(q[1],q[2],6.); await w(.7); view(q[1],q[2]); await w(.1); await shot("a%d"%i); i+=1
		if m.veh: m.leave()
	done()
func helm()->void:
	quick=true; m.world.auto_time=false; m.people(false); m.touch=true; m.hud.set_touch(true); var i:=0; m.teleport(Vector3(200,.3,1262)); await w(.3)
	for k in ["jetski","speedboat","yacht","steamer"]:
		m.call_boat(k); m.veh.global_position=Vector3(700,m.world.WL,1000+i*90); m.veh.speed=0.; await w(1.); await shot("h%d"%(i*2)); m.set_process(false); m.hud.root.visible=false; var c:Vector3=m.pl.global_position+Vector3(0,1.1,0); var b:Basis=m.veh.vis.global_basis.orthonormalized(); m.cam.fov=55; m.cam.global_position=c+b*[Vector3(-2.2,.7,1.),Vector3(-1.9,.9,-1.1),Vector3(-1.6,.6,-1.3),Vector3(-1.9,.8,-1.5)][i]; m.cam.look_at(c+b*Vector3(0,-.15,.3)); await w(.1); await shot("h%d"%(i*2+1)); m.set_process(true); m.hud.root.visible=true; i+=1; m.leave(); await w(.1)
	done()
# ---------- version 1.6: into the water ----------
func side(o:Vector3,at:Vector3,n:String)->void: # a look at him from a place beside him
	m.set_process(false); m.cam.fov=50; var X:Transform3D=m.pl.global_transform; m.cam.global_position=X*o; m.cam.look_at(X*at); m.world.tick(.016,m.cam.global_position); await shot(n); m.set_process(true)
func swimpic()->void:
	quick=true; m.world.auto_time=false; m.hud.root.visible=false; m.teleport(Vector3(60,-1.6,500)); await w(1.2)
	print("AT ",m.pl.global_position," swimming ",m.swimming," pose ",m.ch.pose," level ",m.world.level(m.pl.global_position)); await side(Vector3(1.6,1.9,3.2),Vector3(0,1.3,0),"s0")
	view(0,-.1); m.set_meta("inp",Vector2(0,1)); m.yaw=PI/2; await w(2.)
	for i in 6: await w(.17); await side(Vector3(2.7,1.75,.7),Vector3(0,.9,.2),"s%d"%(i+1))
	await side(Vector3(-1.2,3.,-3.),Vector3(0,.9,.4),"s7"); await w(.2); await shot("s8")
	Input.action_press("dn"); await w(1.6); print("DIVE ",m.pl.global_position," pose ",m.ch.pose); await side(Vector3(2.7,1.2,.7),Vector3(0,.9,.2),"s9"); await w(.4); await side(Vector3(2.7,1.2,.7),Vector3(0,.9,.2),"s10"); await w(.4); await shot("s11"); await w(.6); await shot("s12"); await w(2.); await shot("s13"); Input.action_release("dn"); m.set_meta("inp",Vector2.ZERO); await w(.8); await side(Vector3(1.6,1.9,3.2),Vector3(0,1.3,0),"s14")
	Input.action_press("up"); await w(3.); Input.action_release("up"); print("UP ",m.pl.global_position," pose ",m.ch.pose); await shot("s15"); done()
func sinkpic()->void:
	quick=true; m.world.auto_time=false; m.hud.root.visible=false; m.people(false); m.teleport(Vector3(-20,.3,440)); m.summon("royal",false); await w(.2); m.enter(m.vehicles[-1]); var v=m.veh; v.global_position=Vector3(-40,1.2,474); v.rotation.y=0.; v.speed=14.; v.vy=2.; v.reset_physics_interpolation(); m.yaw=PI+.8
	for i in 8: await w([.45,.2,.5,1.,1.5,1.5,1.2,1.2][i]); print("SINK %d at %s flood %.2f driver %s swimming %s pose %s"%[i,v.global_position,v.flood,m.veh==v,m.swimming,m.ch.pose]); await shot("k%d"%i)
	m.set_process(false); m.cam.global_position=v.global_position+Vector3(5,2.5,5); m.cam.look_at(v.global_position); m.world.tick(.016,m.cam.global_position); await shot("k8"); m.set_process(true)
	m.pl.global_position=Vector3(-20,-1.7,467.); m.yaw=0.; await w(.5); m.set_meta("inp",Vector2(0,1))
	for i in 40:
		await w(.05)
		if m.climb>=0.: break
	print("CLIMB ",m.climb," ",m.pl.global_position)
	for i in 3: await side(Vector3(2.4,1.6,1.),Vector3(0,.9,.2),"k%d"%(9+i)); await w(.2)
	m.set_meta("inp",Vector2.ZERO); await w(.6); print("OUT ",m.pl.global_position," ",m.ch.pose," ",m.swimming); done()
func beachpic()->void:
	quick=true; m.world.auto_time=false; m.hud.root.visible=false; m.people(false); var i:=0
	m.teleport(Vector3(150,.4,1210)); view(PI*1.5,-.15,5.); m.set_meta("inp",Vector2(0,1))
	for q in 7: await w(.9 if q else 1.5); print("BEACH ",m.pl.global_position," ",m.ch.pose," wade ",m.wade," sw ",m.swimming); await shot("b%d"%q)
	m.yaw+=PI; await w(5.); print("BACK ",m.pl.global_position," ",m.ch.pose," ",m.swimming); m.set_meta("inp",Vector2.ZERO); await shot("b7")
	for q in [[Vector3(-60,.3,462),PI*.8,-.35],[Vector3(300,.3,462),PI,-.3],[Vector3(0,.3,540),PI*.6,-.3],[Vector3(40,.3,1420),PI,-.2]]: m.teleport(q[0]); view(q[1],q[2],5.); await w(.6); await shot("b%d"%(8+i)); i+=1
	done()
func steps(n:int)->void: for i in n: await get_tree().physics_frame
func toward(b:Vector3)->void: var d:Vector3=b-m.pl.global_position; m.yaw=atan2(-d.x,-d.z); m.set_meta("inp",Vector2(0,1))
# swims or walks to a place, and gives up after so many seconds
func swim_to(b:Vector3,tm:float,near_:=2.)->bool:
	for i in int(tm*60):
		toward(b); await get_tree().physics_frame
		if Vector2(b.x-m.pl.global_position.x,b.z-m.pl.global_position.z).length()<near_ and not m.swimming and m.climb<0. and m.pl.is_on_floor(): m.set_meta("inp",Vector2.ZERO); return true
	m.set_meta("inp",Vector2.ZERO); return false
func swimok()->void:
	await calm(); var W=m.world; m.teleport(Vector3(150,.4,1210)); await steps(20)
	m.yaw=PI*1.5; m.set_meta("inp",Vector2(0,1)); await steps(700); var L:float=W.level(m.pl.global_position); var y:float=m.pl.global_position.y
	chk("walks down the beach and swims",m.swimming and m.ch.pose=="crawl"); chk("his head is above the water",L-y>.9 and L-y<1.4); var x:float=m.pl.global_position.x; await steps(60); chk("swims forward",m.pl.global_position.x-x>3.5)
	chk("the son swims too",m.son.swims and m.son.global_position.distance_to(m.pl.global_position)<6.); m.set_meta("inp",Vector2.ZERO); await steps(90); chk("treads water when he stops",m.ch.pose=="tread" and m.swimming and m.pl.velocity.length()<1.)
	Input.action_press("dn"); await steps(150); chk("dives",m.pl.global_position.y<-5. and m.swimming); chk("the son dives with him",m.son.global_position.y<-4.); m.place_cam(.5); chk("the camera goes down with him",m.cam.global_position.y<-2.); Input.action_release("dn"); await steps(5); chk("under water picture",W.deep.under>0.)
	Input.action_press("dn"); await steps(300); Input.action_release("dn"); chk("does not go through the bottom",m.pl.global_position.y>-10.2); Input.action_press("up"); await steps(330); Input.action_release("up"); chk("comes up",W.level(m.pl.global_position)-m.pl.global_position.y<1.8)
	# from the quay, over the railing with a jump
	m.teleport(Vector3(-60,.3,461)); await steps(20); m.yaw=PI; m.set_meta("inp",Vector2(0,1)); await steps(8); await tap("up"); await steps(150); chk("jumps over the railing into the river",m.swimming)
	chk("and back out onto the quay",await swim_to(Vector3(-60,0,458),14.)); await steps(120); chk("the son is on the quay as well",m.son.global_position.y>-.3 and m.son.global_position.z<464. and not m.son.swims); print("   son ",m.son.global_position)
	m.select_gun(1); m.teleport(Vector3(25,-1.6,493)); await steps(40); chk("no gun while he swims",m.swimming and not m.guns[1].visible); var g0=m.gun_t; m.shoot(); chk("no shot while he swims",m.gun_t<=g0+.01); chk("gun back on land",await swim_to(Vector3(25,0,458),24.) and m.guns[1].visible); m.select_gun(-1)
	for q in [Vector3(400,120,700),Vector3(60,30,493)]: # out of the sky
		m.teleport(q); m.vy=-20.; var deep_:=0.; var bad_:=false; for i in 900: await get_tree().physics_frame; deep_=minf(deep_,m.pl.global_position.y); bad_=bad_ or m.ch.how=="kneel" and m.ch.busy>0.
		chk("falls into the water and comes up",m.swimming and deep_<-3. and W.level(m.pl.global_position)-m.pl.global_position.y<1.8 and not bad_); print("   deepest ",deep_," now ",m.pl.global_position)
	done()
func shore1()->void: await shores(0)
func shore2()->void: await shores(1)
func shore3()->void: await shores(2)
func shores(k:int)->void: # out of the water at every kind of bank
	await calm(); var P_:=[]
	if k==0: for i in 6: var x:float=-260.+i*145.; P_.append([Vector3(x,-1.6,474),Vector3(x,0,460)]); P_.append([Vector3(x,-1.6,-242),Vector3(x,0,-228)]); var z:float=-190.+i*118.; P_.append([Vector3(526,-1.6,z),Vector3(512,0,z)]); P_.append([Vector3(-314,-1.6,z),Vector3(-300,0,z)])
	elif k==1: for i in 14: var a:=TAU*(i+.12)/14.; var d:=Vector3(cos(a),0,sin(a)); P_.append([W2(d,176.),W2(d,150.)])
	else:
		for q in [Vector3(-60,0,522),Vector3(-80,0,580),Vector3(80,0,570),Vector3(50,0,632),Vector3(-482,0,200),Vector3(-420,0,140),Vector3(-420,0,280)]: var c:=Vector3(0 if q.x>-300 else -422,0,577 if q.x>-300 else 210); var d:Vector3=q-c; d=Vector3(signf(d.x),0,0) if absf(d.x)/(80. if c.x==0 else 60.)>absf(d.z)/(55. if c.x==0 else 70.) else Vector3(0,0,signf(d.z)); P_.append([q+d*10.+Vector3(0,-1.6,0),q-d*5.])
		for z in [700.,850.,1000.]: for s in [-1.,1.]: P_.append([Vector3(s*17.,-1.6,z),Vector3(s*4.,0,z)])
	for q in P_:
		m.teleport(q[0]); await steps(30); var sw:bool=m.swimming; var ok_:=await swim_to(q[1],15.); chk("out of the water at %d,%d"%[q[1].x,q[1].z],ok_); if not ok_ or not sw: var hh=m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(m.pl.global_position+Vector3(0,.8,0),m.pl.global_position+Vector3(0,.8,0)+m.pl.global_basis.z*1.5,1|4|64)); print("   swam ",sw," before him ",hh.collider if hh else null," ",hh.position if hh else null," now ",m.pl.global_position," climb ",m.climb)
		if q==P_[0] or q==P_[-1]: await steps(200); chk("with the son",m.son.global_position.distance_to(m.pl.global_position)<6. and not m.son.swims); print("   son ",m.son.global_position," he ",m.pl.global_position)
	done()
func W2(d:Vector3,r:float)->Vector3: return Vector3(0,-1.6 if r>170. else 0.,1262.1)+d*r
func sinkok()->void: await sinks(0)
func sinkok2()->void: await sinks(1)
func sinks(k_:int)->void:
	await calm(); var W=m.world; var j:=0; m.police_off=true
	for n in Vehicle.D:
		j+=1; if Vehicle.D[n][1]=="boat" or j%2!=k_: continue
		m.teleport(Vector3(200,.3,300)); m.summon(n); await steps(4); if not m.veh: m.enter(m.vehicles[-1])
		var v=m.veh; v.flying=false; v.global_position=Vector3(300+j*45,2.,620); v.rotation.y=0.; v.speed=12.; v.vy=0.; v.reset_physics_interpolation(); var floated:=0; var out_:=-1
		for i in 1500:
			await get_tree().physics_frame; if W.level(v.global_position)-v.global_position.y<v.hs.y*2. and v.wetv: floated+=1
			if not m.veh and out_<0: out_=i
			if out_>0 and i>out_+420: break
		chk("%s floats, then sinks"%n,floated>(40 if v.kind!="bike" else 12) and v.global_position.y<-7.5); chk("he swims away from the "+n,m.veh==null and m.swimming and W.level(m.pl.global_position)-m.pl.global_position.y<1.8); print("   %s floated %.1f s, out after %.1f s, now %.1f, he %s"%[n,floated/60.,out_/60.,v.global_position.y,m.pl.global_position])
		m.enter(v); await steps(150); chk("%s flies out of the water"%n,v.flying and v.global_position.y>1.); m.leave(); m.trim()
		if not v.flying or v.global_position.y<=1.: print("   out: ",v.flying," ",v.global_position," driver ",v.driver)
	# nobody inside: traffic, police and a wreck
	m.teleport(Vector3(300,-1.6,600)); await steps(10); var a=m.spawn("sedan",Vector3(312,1,600)); var b=m.spawn("police",Vector3(290,1,610)); var c=m.spawn("legend",Vector3(300,1,614)); c.hurt(99); await steps(1500)
	print("   empty ",a.global_position," ",b.global_position," ",a.flood," ",b.flood); chk("empty cars sink",a.global_position.y<-7. and b.global_position.y<-7.); print("   wreck ",is_instance_valid(c) and c.global_position); chk("a wreck sinks",not is_instance_valid(c) or c.global_position.y<-7.)
	# floating, he presses Fly
	m.teleport(Vector3(200,.3,300)); m.summon("hyper"); await steps(4); if not m.veh: m.enter(m.vehicles[-1])
	m.veh.flying=false; m.veh.global_position=Vector3(300,1.,640); await steps(90); m.veh.toggle_fly(); await steps(90); chk("flies up off the water",m.veh!=null and m.veh.flying and m.veh.global_position.y>1.)
	done()
func saluteok()->void:
	await calm(); m.police_off=true; var seen_:={}
	var L:Array=m.npcs.duplicate(); var n:=0
	for x in L:
		if not is_instance_valid(x) or x.follow or x.cop or seen_.has([x.who,x.sit]): continue
		seen_[[x.who,x.sit]]=1; var p:Vector3=x.global_position; if m.world.indoors(p): m.teleport(p+Vector3(0,.2,3.)) 
		else: m.teleport(p+Vector3(0,.2,5.))
		await steps(110); if not is_instance_valid(x): continue
		var d:float=x.global_position.distance_to(m.pl.global_position); if d>7.5: continue
		var r0:float=x.rotation.y; var turn_:=0.; var sal:bool=x.c.pose=="salute" or x.sit and x.c.sal; var p0:Vector3=x.global_position
		for i in 12: # he walks round this person
			var a:=TAU*i/12.; m.pl.global_position=p0+Vector3(sin(a),0,cos(a))*3.6+Vector3(0,.1,0); m.vy=0.; await steps(8); turn_=maxf(turn_,absf(angle_difference(x.rotation.y,r0)))
		var still_:bool=(x.c.pose=="salute" or x.sit and x.c.sal) and x.global_position.distance_to(p0)<.05; chk("%s salutes near him%s"%[x.who," sitting" if x.sit else ""],sal and still_); chk("%s does not turn while saluting"%x.who,turn_<.01); if turn_>=.01 or not sal: print("   turned ",turn_," pose ",x.c.pose," d ",d," hail ",x.hail)
		m.teleport(p0+Vector3(24.,.3,0)); await steps(60); chk("%s stops saluting when he has gone"%x.who,not is_instance_valid(x) or x.c.pose!="salute" and not (x.sit and x.c.sal)); n+=1
	print("   kinds ",n); done()
func hudpic()->void:
	quick=true; m.world.auto_time=false; m.touch=true; m.hud.set_touch(true); m.teleport(Vector3(60,-1.6,493)); m.yaw=PI/2; m.set_meta("inp",Vector2(0,1)); await w(1.4); await shot("u0"); Input.action_press("dn"); await w(2.2); await shot("u1"); Input.action_release("dn"); m.set_meta("inp",Vector2.ZERO)
	m.world.hour=22.; m.world.hour_to=22.; m.teleport(Vector3(60,-1.6,493)); await w(1.); await shot("u2"); m.world.hour=16.; m.world.hour_to=16.; m.world.set_weather("storm"); await w(3.); await shot("u3"); m.world.set_weather("clear"); await w(2.)
	m.hud.root.visible=false; m.teleport(Vector3(-122.,.3,456.)); view(PI,-.08,4.); await w(1.4); await shot("u4"); m.teleport(Vector3(0,.3,1242)); view(PI,-.05,5.); await w(1.2); await shot("u5")
	m.teleport(Vector3(m.world.park[2][0].x,.3,m.world.park[2][0].z+3.)); view(0,-.08,4.); await w(1.2); await shot("u6"); m.teleport(Vector3(9,.3,40)); view(PI,-.08,5.); await w(1.5); await shot("u7"); done()
# ---------- a restless player: does everything in any order, for many minutes, while every step is checked ----------
func bot1()->void: await bot(1)
func bot2()->void: await bot(2)
func bot3()->void: await bot(3)
func bot4()->void: await bot(4)
var faults:={}; var pic_:=0
func fault(k:String,info:String)->void:
	if not faults.has(k): faults[k]=0; print("GLITCH ",k," | ",info)
	elif faults[k]<4: print("   again ",k," | ",info)
	faults[k]+=1
const SPOTS:=[Vector3(9,.3,40),Vector3(0,.3,-60),Vector3(0,.8,-117),Vector3(35,.3,190),Vector3(-105,.9,96),Vector3(105,.3,131),Vector3(-250,.3,380),Vector3(345,.4,105),Vector3(400,.4,60),Vector3(0,.3,560),Vector3(0,1.,800),Vector3(0,.3,1150),Vector3(10,1.4,1262),Vector3(150,.4,1205),Vector3(-100,.4,1300),Vector3(-420,.3,210),Vector3(60,-1.6,493),Vector3(-335,-1.6,120),Vector3(9,60,62),Vector3(9,.3,452),Vector3(-122,.3,456),Vector3(1198,62,-398),Vector3(1235,45,-360),Vector3(1310,1,-370),Vector3(1198,1,-490)]
func bot(seed_:int)->void:
	seed(seed_*7919+int(OS.get_environment("SEED") if OS.get_environment("SEED")!="" else "0")*131); m.world.auto_time=false; await w(.3); var n:=0; var act:=""; var t0:=Time.get_ticks_msec(); var last_:Vector3=m.focus; var was_v=null; var ring:=[]; var moved_:=0; var log_:=[]; var sonfar:=0; var hist:=[]; var cam_in:=0; var stuck_:=0; var hov:={}; var salr:={}; var cd_:=0; var hit:=false
	var sp=m.get_world_3d().direct_space_state
	var pics_:=OS.get_environment("PIC")!=""; quick=pics_; if pics_: RenderingServer.render_loop_enabled=false
	while Time.get_ticks_msec()-t0<(50000 if DisplayServer.get_name()=="headless" else 62000):
		if n%int(randf_range(60,200))==0 or cd_<=0:
			cd_=randi_range(70,260); for a in ["up","dn","fire","aim","nitro"]: if Input.is_action_pressed(a): Input.action_release(a)
			m.hud.firing=false; m.set_meta("inp",Vector2.ZERO); if m.hud.phone_open: m.hud.toggle_phone()
			var r:=randi()%26; act=["walk","walk","walk","run","run","jump","swimdown","enter","enter","summon","fly","drive","drive","drive","boat","leave","shoot","holster","teleport","teleport","phone","weather","talk","party","use","up"][r]
			if r in [7,8,11,12,13] and not m.veh and randi()%2: act="summon"
			match act:
				"walk","jump","swimdown": m.set_meta("inp",Vector2.from_angle(randf()*TAU)); m.yaw=randf()*TAU
				"run": m.set_meta("inp",Vector2(0,1)); m.yaw=randf()*TAU; Input.action_press("dn")
				"enter","use": moved_=2; m.use()
				"summon": moved_=2; m.summon(["royal","super","hyper","heli","jet","fighter","sportbike","cruiser","classic"][randi()%9]); await steps(12); moved_=2; if not m.veh: m.enter(m.vehicles[-1])
				"fly": if m.veh: m.veh.toggle_fly()
				"drive": m.set_meta("inp",Vector2(randf_range(-1,1)*float(randi()%2),1. if randi()%6 else -1.)); if randi()%3==0: Input.action_press("nitro")
				"boat": moved_=2; m.call_boat(["speedboat","jetski","yacht","steamer"][randi()%4])
				"leave": moved_=2; if m.veh: m.leave()
				"shoot": m.select_gun(randi()%6); m.hud.firing=randi()%2==0; hit=true; m.set_meta("inp",Vector2(randf_range(-1,1),randf_range(-1,1)))
				"holster": m.select_gun(-1); m.clear_wanted(); hit=false
				"teleport": moved_=2; m.teleport(SPOTS[randi()%SPOTS.size()]); m.set_meta("inp",Vector2(0,1)); m.yaw=randf()*TAU
				"phone": m.hud.toggle_phone(); m.hud.page(["home","guns","garage","boats","chat","music","lift"][randi()%7])
				"weather": m.world.set_weather(["clear","cloudy","rain","storm","fog","snow","gold"][randi()%7]); m.world.hour_to=randf()*24.
				"talk": m.talk(); m.roar()
				"party": m.party=6.; m.show_t=4.
				"up": Input.action_press("up"); m.set_meta("inp",Vector2(0,1))
			if act=="jump": Input.action_press("up")
			if act=="swimdown": Input.action_press("dn")
			log_.append(act); if log_.size()>5: log_.pop_front()
			if act in ["walk","run","jump"]: hist=[m.pl.global_position,n]
			else: hist=[]
		cd_-=1; n+=1; await get_tree().physics_frame
		if OS.get_environment("PIC")!="" and n%500==0 and pic_<8: await shot("z%d%d"%[seed_,pic_]); pic_+=1; RenderingServer.render_loop_enabled=false
		var p:Vector3=m.focus; var W=m.world; var nv:=99.; for v in m.vehicles: if v!=m.veh: nv=minf(nv,v.global_position.distance_to(p))
		var ctx:="%s at %v do %s veh %s pose %s seated %s zone %s vy %.1f floor %s car %.1f away"%[n,p,log_,m.veh.id if m.veh else "-",m.ch.pose,m.seated,m.zone,m.vy,m.pl.is_on_floor(),nv]
		if not p.is_finite(): fault("lost position",ctx); break
		if hit and m.stars>0 and randi()%900==0: m.clear_wanted()
		if m.veh!=was_v: was_v=m.veh; moved_=maxi(moved_,2)
		if moved_>0: moved_-=1
		elif p.distance_to(last_)>(maxf(4.,m.veh.velocity.length()/60.+1.5) if m.veh else 6. if not m.swimming and p.y>4. else 1.1): fault("jumps through space",ctx+" from %v"%last_+" BEFORE "+str(ring))
		last_=p; ring.append("%.2f/%.2f/%.2f %.1f %s%s%s"%[p.x,p.y,p.z,m.vy,m.ch.pose," S" if m.seated else ""," C" if m.climb>=0. else ""]); if ring.size()>9: ring.pop_front()
		if not m.veh:
			if not W.on_water(p) and p.y<-.2 and W.shore(p)<-2. and not (p.z>1000. and W.isle2_d(Vector2(p.x,p.z))>-16.):
				var uq:=PhysicsShapeQueryParameters3D.new(); var uk:=CapsuleShape3D.new(); uk.radius=.38; uk.height=2.; uq.shape=uk; uq.collision_mask=1|4|32|64; uq.exclude=[m.pl.get_rid()]; uq.transform.origin=p+Vector3(0,1.,0); var us:=""; for z in sp.intersect_shape(uq,8): var ow=z.collider.shape_owner_get_owner(z.collider.shape_find_owner(z.shape)); us+=" [%s layer %d shape %s at %v]"%[z.collider.name,z.collider.collision_layer,ow.shape.get_class() if ow is CollisionShape3D else ow,ow.global_position if ow is Node3D else Vector3.ZERO]
				fault("under the ground",ctx+us+" BEFORE "+str(ring))
			if W.on_water(p) and not m.swimming and m.climb<0. and W.level(p)-p.y>1.7: cam_in+=1; if cam_in>30: fault("under water without swimming",ctx)
			else: cam_in=0
			if m.swimming and m.gun_i>=0 and m.guns[m.gun_i].visible and m.climb<0.: fault("gun in the water",ctx)
			if not m.pl.visible or absf(m.ch.scale.x-1.)>.01: fault("he is not to be seen",ctx)
			if n%30==0 and m.climb<0.: 
				var q:=PhysicsShapeQueryParameters3D.new(); var k:=CapsuleShape3D.new(); k.radius=.2; k.height=1.2; q.shape=k; q.collision_mask=1; q.transform.origin=p+Vector3(0,1.05,0); if not sp.intersect_shape(q,1).is_empty(): stuck_+=1; if stuck_>2: fault("inside a wall",ctx)
				else: stuck_=0
			if hist.size() and n-hist[1]>150 and m.climb<0. and not m.seated and not m.hud.phone_open and p.distance_to(hist[0])<.12 and m.get_meta("inp",Vector2.ZERO).length()>.5:
				var free_:=0; for i in 8: var d:=Vector3(sin(i*PI/4.),0,cos(i*PI/4.))*.4; free_+=int(not m.pl.test_move(m.pl.global_transform.translated(Vector3(0,.05,0)),d))
				if free_<2: fault("cannot get away",ctx+" free ways %d"%free_)
				hist=[]
		if n%10==0:
			var cq:=PhysicsPointQueryParameters3D.new(); cq.position=m.cam.global_position; cq.collision_mask=1; if m.drawn.distance_to(p)<1.5 and not sp.intersect_point(cq,1).is_empty(): fault("the camera is inside something",ctx+" cam %v"%m.cam.global_position)
			if m.son and is_instance_valid(m.son):
				var sd:float=m.son.global_position.distance_to(p); sonfar=sonfar+1 if sd>(26. if not m.veh else m.veh.hs.z*2.+8.) else 0; if sonfar>45: fault("the son is left behind",ctx+" son %v pose %s swims %s"%[m.son.global_position,m.son.c.pose,m.son.swims]); sonfar=0
				if m.son.car==null and not W.on_water(m.son.global_position) and m.son.global_position.y<-.4 and W.shore(m.son.global_position)<-2. and m.son.global_position.z<700.: fault("son under the ground",ctx+" son %v"%m.son.global_position)
			var hb=W.isle_near(p,0.); if hb: var dp:=in_hill(hb,p+Vector3(0,1.2 if not m.veh else m.veh.hs.y,0),[m.pl.get_rid()]+([m.veh.get_rid()] if m.veh else [])); if dp>.5: fault("inside a hill or island",ctx+" deep %.1f"%dp)
			if m.stars>0 and not hit and m.kills==0: fault("police without a crime",ctx)
			for x in m.npcs:
				if not is_instance_valid(x) or x.dead or x.follow: continue
				var o:Vector3=x.global_position; if not o.is_finite(): fault("person without a place",x.who); continue
				if o.distance_to(p)>60.: continue
				if not W.on_water(o) and o.y<-.25 and W.shore(o)<-2. and o.z<700.: fault("person under the ground",ctx+" %s %v fixed %s"%[x.who,o,x.fixed])
				if x.c.pose=="salute":
					if salr.has(x) and salr[x][1]==n-10 and absf(angle_difference(salr[x][0],x.rotation.y))>.004: fault("turns while saluting",ctx+" "+x.who)
					salr[x]=[x.rotation.y,n]; if o.distance_to(p)>11.: fault("salutes from far away",ctx+" "+x.who+" %.1f"%o.distance_to(p))
			for v in m.vehicles:
				if not is_instance_valid(v) or v==m.veh or v.kind=="boat" or v.ai!="" or v.global_position.distance_to(p)>90.: continue
				var o:Vector3=v.global_position; if not W.on_water(o) and o.y<-.4 and W.shore(o)<-3. and o.z<700.: fault("vehicle under the ground",ctx+" %s %v"%[v.id,o])
				if v.velocity.length()<.05 and v.knock==Vector3.ZERO and v.depth()<=0.:
					var h=sp.intersect_ray(PhysicsRayQueryParameters3D.create(o+Vector3(0,.3,0),o-Vector3(0,40,0),1|4|32,[v.get_rid()])); if h and o.y-h.position.y>.7: hov[v]=hov.get(v,0)+1; if hov[v]==20: fault("vehicle hangs in the air",ctx+" %s %v over %.1f flying %s"%[v.id,o,h.position.y,v.flying])
					else: hov.erase(v)
	print("PLAYED %d steps = %.1f minutes, %d people, %d vehicles, pieces %d"%[n,n/3600.,m.npcs.size(),m.vehicles.size(),m.fx.count]); chk("no glitch while playing",faults.is_empty()); print("   ",faults); done()
func tan1()->void: await tans(OS.get_environment("KK"))
func tans(k:String)->void: # the colour of the water at several hours and in several kinds of weather
	quick=true; m.world.auto_time=false; var i:=0
	for q in [[16.6,"clear"],[11.,"clear"],[18.3,"cloudy"],[12.,"storm"]]:
		m.world.set_weather(q[1]); m.world.hour=q[0]; m.world.hour_to=q[0]; m.teleport(Vector3(60,-1.6,493)); view(PI/2,-.3,6.); await w(2.5); await shot("t%s%d"%[k,i]); i+=1
	done()
func salpic()->void: # standing and sitting people, near him and far from him
	quick=true; m.world.auto_time=false; m.world.hour=11.; m.world.hour_to=11.; m.hud.root.visible=false; m.traffic_on=false; var i:=0
	for q in ["walk","sit"]:
		var best=null; for k in 14:
			for x in m.npcs: if is_instance_valid(x) and not x.follow and not x.cop and not x.fam and x.sit==(q=="sit"): best=x; break
			if best: break
			m.teleport([Vector3(9,.3,40),Vector3(21,.3,22),Vector3(-49,.3,218),Vector3(35,.3,190),Vector3(-21,.3,1154),Vector3(-122,.3,456),Vector3(0,.3,1242)][k%7]); await w(.8)
		if not best: print("none ",q); continue
		var o:Vector3=best.global_position; var f:=Vector3(sin(best.rotation.y),0,cos(best.rotation.y)); print(q," ",best.who," ",o)
		m.teleport(o+f*14.); await w(1.);
		for d in [13.,5.,3.]:
			if not is_instance_valid(best): break
			o=best.global_position; m.teleport(o+f*d+Vector3(0,.2,0)); m.pl.rotation.y=best.rotation.y+PI; view(atan2(f.x,f.z)+.35,-.12,3.2); await w(1.6); await shot("s%d"%i); i+=1
	done()
func hills1()->void: await hills(0)
func hills2()->void: await hills(1)
func hills3()->void: await hills(2)
func hills4()->void: await hills(3)
# how deep a place is inside a hill: the ground of the hill straight above it
func in_hill(b,p:Vector3,own:Array)->float:
	var h=m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x,140.,p.z),Vector3(p.x,-1.5,p.z),1,own)); return h.position.y-p.y if h and h.collider==b else -99.
func hills(part:int)->void: # drives and flies everything into the hills from all sides, at every height, as fast as it goes
	m.world.auto_time=false; m.people(false); m.traffic_on=false; await w(.2); var c0=null
	for x in range(3,16): if c0==null: for z in range(-8,9): var q:Array=m.world.isle_kind(Vector2i(x,z)); if q and q[0]=="hill": c0=q; break
	var C:=Vector3(c0[1].x,0,c0[1].y); m.teleport(C+Vector3(180,1,0)); await w(.6); var b=null; for k in m.world.isle_at: if m.world.isle_at[k][0]=="hill" and Vector2(m.world.isle_at[k][1].position.x-C.x,m.world.isle_at[k][1].position.z-C.z).length()<2.: b=m.world.isle_at[k][1]
	var ids:Array=[["hyper","jet","yacht"],["heli","fighter","jetski"],["sportbike","classic","speedboat"],["royal","super","steamer"]][part]; var worst:=-99.; var bad_:=0; var tries:=0; print("hill ",b," at ",C," top there %.1f"%in_hill(b,C-Vector3(0,1.4,0),[m.pl.get_rid()]))
	for id in ids:
		var boat:bool=Vehicle.D[id][1]=="boat"
		for i in 10:
			var a:=TAU*(i+.13*part)/10.; var o:=Vector3(sin(a),0,cos(a)); var y:=[-.6,12.,-5.,45.,.6][i%5] as float; if boat: y=m.world.WL
			var v:Vehicle=m.spawn(id,C+o*150.+Vector3(0,y,0),a+PI); m.enter(v); v.flying=not boat and y>1.; v.speed=v.most()*1.35; m.set_meta("inp",Vector2(0,1)); var deepest:=-99.
			for n in 200:
				await get_tree().physics_frame; if n==100: m.set_meta("inp",Vector2(.4,1))
				if n%4==0 and is_instance_valid(v): deepest=maxf(deepest,in_hill(b,v.global_position+Vector3(0,v.hs.y,0),[v.get_rid(),m.pl.get_rid()]))
				if n%4==0 and is_instance_valid(v) and v.wings: for P in Vehicle.parts(id): var c:=Vector3.ZERO; for p in P: c+=p/P.size(); deepest=maxf(deepest,in_hill(b,v.vis.to_global(c),[v.get_rid(),m.pl.get_rid()]))
				if m.veh==null: break
			if part==0 or i<2: print(id,i," ends at ",v.global_position-C if is_instance_valid(v) else null," speed %.0f deepest %.1f"%[v.speed,deepest])
			tries+=1; worst=maxf(worst,deepest); if deepest>.3: bad_+=1; print("INSIDE ",id," from ",i," height ",y," deep %.1f"%deepest," at ",v.global_position-C)
			m.set_meta("inp",Vector2.ZERO); if m.veh: m.leave()
			m.vehicles.erase(v); v.queue_free(); m.teleport(C+Vector3(180,1,0)); await steps(2)
	print("hill tries %d, inside %d, deepest %.1f"%[tries,bad_,worst]); chk("nothing drives or flies into a hill",bad_==0); done()
func hillpic1()->void: await hillpic(["hyper","jet","yacht"],0)
func hillpic2()->void: await hillpic(["heli","fighter","speedboat"],1)
func hillpic(ids:Array,g:int)->void:
	quick=true; RenderingServer.render_loop_enabled=false; m.world.auto_time=false; m.world.hour=11.; m.world.hour_to=11.; m.people(false); m.traffic_on=false; m.hud.root.visible=false; var C:=Vector3(1198,0,-398); m.teleport(C+Vector3(180,1,0)); await w(1.); var n_:=0
	for id in ids:
		for i in [1,4]:
			var a=TAU*i/10.; var o:=Vector3(sin(a),0,cos(a)); var boat:bool=Vehicle.D[id][1]=="boat"; var v:Vehicle=m.spawn(id,C+o*140.+Vector3(0,m.world.WL if boat else 9.,0),a+PI); m.enter(v); v.flying=not boat; v.speed=v.most(); m.set_meta("inp",Vector2(0,1)); await steps(170)
			view(v.rotation.y+PI/2.+.5,-.18); await steps(2); view(v.rotation.y+PI/2.+.5,-.18); print(id," wings out ",v.spread," speed ",v.speed); await shot("h%d%d"%[g,n_]); RenderingServer.render_loop_enabled=false; n_+=1
			m.set_meta("inp",Vector2.ZERO); if m.veh: m.leave()
			m.vehicles.erase(v); v.queue_free(); m.teleport(C+Vector3(180,1,0)); await steps(4)
	done()
func sizes()->void: # is any vehicle bigger than the box it collides with
	for id in Vehicle.D:
		var v:Vehicle=m.spawn(id,Vector3(0,200,0),0.); await steps(2); var bb:=AABB(); var first:=true
		for q in v.vis.find_children("*","MeshInstance3D",true,false):
			if not q.is_visible_in_tree(): continue
			var a:AABB=v.global_transform.affine_inverse()*q.global_transform*q.get_aabb(); bb=a if first else bb.merge(a); first=false
		print("SIZE %-12s box half %.1f %.1f %.1f  model x %.1f..%.1f y %.1f..%.1f z %.1f..%.1f"%[id,v.hs.x,v.hs.y,v.hs.z,bb.position.x,bb.end.x,bb.position.y,bb.end.y,bb.position.z,bb.end.z]); m.vehicles.erase(v); v.queue_free()
	done()
func wingdata()->void: # writes down the corners of everything that sticks out of the box of an aircraft or a car
	var O:={}
	for id in Vehicle.D:
		if Vehicle.D[id][1]=="boat": continue
		var v:Vehicle=m.spawn(id,Vector3(0,200,0),0.); await steps(1); var G:={"l":[],"r":[],"n":[],"t":[],"u":[]}; var R_:=[]; var h:=v.hs
		for q in v.vis.find_children("*","MeshInstance3D",true,false):
			var nm:=String(q.name); if not q.is_visible_in_tree() or nm.begins_with("wheel"): continue
			var X:Transform3D=v.global_transform.affine_inverse()*q.global_transform
			if nm.begins_with("rotor"): var a:AABB=X*q.get_aabb(); R_=[X.origin.x,a.get_center().y,X.origin.z,maxf(a.size.x,a.size.z)*.5]; continue
			for s in q.mesh.get_surface_count():
				for p0 in q.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
					var p:Vector3=X*p0; var e:=.3
					if p.x>h.x+e: G.l.append(p)
					elif p.x<-h.x-e: G.r.append(p)
					elif p.z>h.z+e: G.n.append(p)
					elif p.z<-h.z-e: G.t.append(p)
					elif p.y>h.y*2.+e: G.u.append(p)
		var out_:=[]; for k in G:
			var P:Array=G[k]; if P.size()<4: continue
			var seen:={}; for i in 26:
				var d:=Vector3([-1,0,1][i%3],[-1,0,1][(i/3)%3],[-1,0,1][i/9]) if i<13 else -Vector3([-1,0,1][(i-13)%3],[-1,0,1][((i-13)/3)%3],[-1,0,1][(i-13)/9]); if d==Vector3.ZERO: continue
				var b=P[0]; for p in P: if d.normalized().dot(p)>d.normalized().dot(b): b=p
				seen["%.2f,%.2f,%.2f"%[b.x,b.y,b.z]]=[snappedf(b.x,.01),snappedf(b.y,.01),snappedf(b.z,.01)]
			if seen.size()>3: out_.append(seen.values())
		if out_.size() or R_: O[id]={"hulls":out_,"rotor":R_.map(func(x): return snappedf(x,.01))}; print(id," parts ",out_.size()," corners ",out_.map(func(x): return x.size())," rotor ",R_)
		m.vehicles.erase(v); v.queue_free()
	var f:=FileAccess.open("res://models/w_wings.json",FileAccess.WRITE); f.store_string(JSON.stringify(O)); f.close(); done()
func hillpic3()->void: # landed on the slope, driving up, and Sheru Bhai on foot
	quick=true; RenderingServer.render_loop_enabled=false; m.world.auto_time=false; m.world.hour=11.; m.world.hour_to=11.; m.people(false); m.traffic_on=false; m.hud.root.visible=false; var C:=Vector3(1198,0,-398); m.teleport(C+Vector3(180,1,0)); await w(1.); var n_:=0
	for id in ["super","cruiser","heli","jet"]:
		var v:Vehicle=m.spawn(id,C+Vector3(45,62,-38),1.); m.enter(v); v.flying=false; await steps(200); view(v.rotation.y+PI/2.+.5,-.12); await steps(2); view(v.rotation.y+PI/2.+.5,-.12); await shot("k%d"%n_); RenderingServer.render_loop_enabled=false; n_+=1; print(id," lies ",v.global_position-C," tilt ",v.vis.rotation," floor ",v.is_on_floor())
		if id=="super": m.set_meta("inp",Vector2(0,1)); await steps(60); view(v.rotation.y+PI/2.+.5,-.12); await shot("k6"); RenderingServer.render_loop_enabled=false; m.set_meta("inp",Vector2.ZERO)
		m.leave(); await steps(40); print("  out at ",m.pl.global_position-C," floor ",m.pl.is_on_floor()); if id=="jet": view(1.,-.15); await shot("k4"); RenderingServer.render_loop_enabled=false
		m.vehicles.erase(v); v.queue_free()
	m.set_meta("inp",Vector2(0,1)); m.yaw=-1.; await steps(150); await shot("k5"); RenderingServer.render_loop_enabled=false; m.set_meta("inp",Vector2.ZERO); await steps(20); m.summon("royal"); await steps(60); view(m.pl.rotation.y+2.6,-.12,5.); await shot("k7"); done()
func docpic()->void: # two pictures for the front page
	quick=true; m.world.auto_time=false; m.world.hour=11.; m.world.hour_to=11.; m.hud.root.visible=false; m.teleport(Vector3(60,-1.6,493)); m.yaw=PI/2+.0; await w(1.); m.set_meta("inp",Vector2(0,1)); await w(2.6); view(PI/2+1.15,-.2,4.6); m.set_meta("inp",Vector2(.92,.4)); await w(.9); await shot("doc0")
	m.set_meta("inp",Vector2.ZERO); var C:=Vector3(1198,0,-398); m.teleport(C+Vector3(200,1,0)); await w(.6); var v:Vehicle=m.spawn("speedboat",C+Vector3(150,m.world.WL,70),PI*1.35); m.enter(v); m.set_meta("inp",Vector2(0,1)); await w(1.3); view(v.rotation.y+PI-.5,-.1); await steps(2); view(v.rotation.y+PI-.5,-.1); await shot("doc1"); done()
