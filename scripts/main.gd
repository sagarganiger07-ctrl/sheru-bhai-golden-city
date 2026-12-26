extends Node3D
## Sheru Bhai's Golden City: player, crime and police, missions, input.
var world; var hud; var fx; var cam:Camera3D; var pl:CharacterBody3D; var ch:Chara; var veh:Vehicle; var vehicles:=[]; var npcs:=[]; var flame:StandardMaterial3D; var blueflame:StandardMaterial3D; var focus:=Vector3.ZERO
var yaw:=PI; var pitch:=-.12; var dist:=4.6; var shake:=0.; var vy:=0.; var stars:=0; var heat:=0.; var panic:=0.; var money:=999.0; var gun_i:=-1; var gun_t:=0.; var guns:=[]; var aim:=false; var started:=false; var quiet:=0.; var sheltered:=0.; var fps_low:=0.; var tier:=2; var spawn_t:=0.; var cop_t:=0.; var heli:Vehicle; var son:Npc; var voice:AudioStreamPlayer; var music:AudioStreamPlayer; var engine:AudioStreamPlayer; var siren:AudioStreamPlayer; var rainp:AudioStreamPlayer; var S:={}; var pool:=[]; var pi:=0; var said:=0.; var race:=[]; var race_i:=-1; var race_t:=0.; var ringm; var tracers:=[]; var touch:=false; var kills:=0; var zone:=""; var cast:=[]; var test:=""; var clipcd:=0.; var beam:SpotLight3D; var airpose:=0.
const GUNS:=[["Pistol","pistol",.28,1,"gun"],["Golden Rifle","rifle",.1,1,"rifle"],["Shotgun","shotgun",.75,7,"shotgun"],["Sniper","sniper",1.1,1,"sniper"],["Rocket","rocket",1.1,0,"boom"],["Minigun","minigun",.055,1,"mini"]]
const CIV:=["goldlion","tiger","leopard","elephant","bear","zebra","donkey","giraffe","rhino","wolf","fox","croc","hippo","rabbit","cat","bull","goat","ram","monkey","peacock","rooster","deer","snake_man","snake_lady","cobra","panda","gorilla","camel","koala","parrot","buffalo","hyena","tigress"]
const POL:=["pol_tiger","pol_rhino","pol_bear","pol_elephant","pol_wolf","pol_panther","pol_bull","pol_snake"]
const HELLO:=[["Salaam, Sheru Bhai!","salaam"],["Namaste, King!","namaste"],["Sheru Bhai zindabad!","zindabad"],["Bhai, ek selfie?","selfie"],["King aa gaya!","king"],["Bhai ka swag dekho!","swag"],["Respect, Bhai!","respect"],["Aap mahaan ho, Bhai!","mahaan"],["Kaise ho, Sheru Bhai?","kaise"],["Bhai, chai piyoge?","chai"],["Sheher ki shaan, Sheru Bhai!","shaan"],["Kya suit hai, Bhai!","suit"]]
const LADY:=["lioness","elder","snake_lady","deer","rabbit","cat","giraffe","goat","peacock","tigress","koala"]
const PITCH:={"gorilla":.93,"guard_gorilla":.93,"guard_rhino":.94,"buffalo":.94,"panda":.98,"koala":1.05,"parrot":1.06,"hyena":1.03,"tigress":1.01,"camel":.97,"elephant":.93,"rhino":.94,"hippo":.93,"bear":.95,"bull":.95,"croc":.95,"rabbit":1.06,"cat":1.04,"monkey":1.05,"rooster":1.05,"cub":1.12,"fox":1.02,"goldlion":.98,"tiger":.97}
# what Sheru says in his own voice, with the words that come on the screen while he says them
const SAYS:={"gdp":["Pakistan ki GDP, America ki GDP...","Rus ki GDP, Cheen ki GDP, Bharat ki GDP...","Trillion trillion! Ghap ghap!","Multi trillion dollars!"],
"jalwa":["Dhamaka dhamaka! Sheru Bhai ka jalwa!","Jeb mein paisa, dimaag mein plan,","poori duniya par chalta hai apna naam.","Jahan bhi pade kadam, mach jaaye dhamaal,","Sheru Bhai ka hai apna hi bhaukaal. Samjhe kya, bhai?"],
"voice1":["Are bhai, naam to suna hoga: Sheru Bhai!","Apna rutba alag hai, apna andaaz alag hai."],"voice2":["Jahan hum khade hote hain,","wahan mahaul apne aap garm ho jaata hai. Samjha kya, bhai?"],
"son":["Papa, sab aapko jungle ka raja kehte hain,","lekin meri ek baat batao:","agar aap raja ho, to main kab yuvraj banunga?"]}
const COLS:=["f4f0e6","16171b","9c1420","c9ccd2","123a78","e8a81e","2e5a3a","6b1f4a"]
func act(n:String,keys:Array)->void:
	InputMap.add_action(n)
	for k in keys:
		var e; if k is int and k<10: e=InputEventMouseButton.new(); e.button_index=k
		else: e=InputEventKey.new(); e.physical_keycode=k
		InputMap.action_add_event(n,e)
func _ready()->void:
	randomize(); for a in OS.get_cmdline_user_args(): if a.begins_with("test="): test=a.substr(5)
	for a in [["fw",[KEY_W,KEY_UP]],["bk",[KEY_S,KEY_DOWN]],["lf",[KEY_A,KEY_LEFT]],["rt",[KEY_D,KEY_RIGHT]],["up",[KEY_SPACE]],["dn",[KEY_SHIFT]],["use",[KEY_E,KEY_ENTER]],["fly",[KEY_F]],["gun",[KEY_Q]],["phone",[KEY_P,KEY_TAB]],["talk",[KEY_T]],["horn",[KEY_H]],["nitro",[KEY_C,KEY_N]],["roar",[KEY_R]],["song",[KEY_M]],["fire",[1]],["aim",[2]]]: act(a[0],a[1])
	flame=StandardMaterial3D.new(); flame.shading_mode=0; flame.albedo_color=Color(1.,.62,.15,.75); flame.transparency=1; flame.blend_mode=1; blueflame=flame.duplicate(); blueflame.albedo_color=Color(.3,.62,1.,.85)
	for n in ["gun","shotgun","boom","click","coin","whoosh","horn","splash","thunder","roar","ping","win","jump","land","cardoor","ding","reload","sit","firework","rifle","sniper","mini","crash","thud"]: S[n]=load("res://audio/%s.wav"%n)
	for n in ["stone","grass","wood","water"]: for i in 5: S["step_%s%d"%[n,i]]=load("res://audio/step_%s%d.wav"%[n,i])
	for h in HELLO: for q in ["_m","_f"]: V[h[1]+q]=load("res://audio/v/%s%s.wav"%[h[1],q])
	for n in ["p_stop","p_hands","p_catch","p_sorry","scream_m","scream_f","lioness","elder","cub","take_m"]: V[n]=load("res://audio/v/%s.wav"%n)
	for i in 4: var q:=AudioStreamPlayer3D.new(); q.unit_size=16.; q.max_db=0.; q.panning_strength=.6; q.max_distance=60.; q.attenuation_filter_cutoff_hz=20500.; q.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(q); mouths.append(q)
	for i in 4: var q:=AudioStreamPlayer3D.new(); q.unit_size=4.; q.max_distance=22.; q.attenuation_filter_cutoff_hz=20500.; q.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(q); feet.append(q)
	for n in ["river","wind"]: amb[n]=player_of("res://audio/%s.wav"%n,true); amb[n].volume_db=-60.
	for i in 10: var p:=AudioStreamPlayer.new(); add_child(p); pool.append(p)
	voice=player_of("res://audio/voice1.mp3",false); music=player_of("res://audio/gdp.mp3",false); music.volume_db=0.; music.finished.connect(next_song); engine=player_of("res://audio/engine.wav",true); siren=player_of("res://audio/siren.wav",true); siren.volume_db=-16; rainp=player_of("res://audio/rain.wav",true); rainp.volume_db=-8; buses()
	fx=load("res://scripts/fx.gd").new(); add_child(fx); fx.setup(self); world=load("res://scripts/world.gd").new(); add_child(world); world.build(self)
	cam=Camera3D.new(); cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; cam.fov=66; cam.far=4300; cam.near=.3; add_child(cam); cam.current=true
	pl=CharacterBody3D.new(); pl.collision_layer=8; pl.collision_mask=1|4|32|64; pl.floor_snap_length=.45; pl.floor_max_angle=1.; add_child(pl); var cs:=CollisionShape3D.new(); var k:=CapsuleShape3D.new(); k.radius=.36; k.height=1.95; cs.shape=k; cs.position.y=.98; pl.add_child(cs)
	ch=Chara.new(); pl.add_child(ch); ch.setup(world,"sheru"); pl.position=Vector3(0,.1,-86); pl.rotation.y=0
	for g in GUNS: var s:Node3D=world.scene("g_"+g[1]); s.visible=false; pl.add_child(s); guns.append(s)
	var pr:=MeshInstance3D.new(); ringm=world.mesh_of("w_ring")
	beam=SpotLight3D.new(); beam.spot_range=46; beam.spot_angle=34; beam.light_color=Color("fff0cf"); beam.shadow_enabled=false; add_child(beam); beam.visible=false
	touch=DisplayServer.is_touchscreen_available() and (OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"))
	fleet(); family(); folk(); hud=load("res://scripts/hud.gd").new(); add_child(hud); hud.build(self); bring_back()
	set_tier(1 if touch else 2); hud.set_touch(touch); focus=pl.position; world.tick(.1,Vector3.ZERO); drawn=focus; place_cam(1.)
	if test=="": # the loading picture stays until the city is ready, also when a slow phone needs longer than the web page waits
		cover=CanvasLayer.new(); cover.layer=50; add_child(cover); var pic:=TextureRect.new(); pic.texture=load("res://poster.jpg"); pic.set_anchors_preset(Control.PRESET_FULL_RECT); pic.expand_mode=1; pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; cover.add_child(pic)
		var wt:Label=hud.shad(hud.lab("Waking up Golden City...",30,Color("ffd977"),true)); wt.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); wt.offset_left=48; wt.offset_top=-86; cover.add_child(wt)
	get_window().size_changed.connect(func(): set_tier(tier)); warm()
	if test!="": var t=load("res://tests/auto.gd").new(); t.m=self; add_child(t)
	for a in OS.get_cmdline_user_args(): if a.begins_with("flow="): var f=load("res://tests/flow.gd").new(); f.m=self; f.how=a.substr(5); add_child(f)
	if OS.get_cmdline_user_args().has("pose"): var f=load("res://tests/posecam.gd").new(); f.m=self; add_child(f)
# the game's sounds and the animals' voices each have their own loudness, set on Sheru's phone. His song is separate
var loud:=0; var chatty:=1; var last_step:=-1; var said_t:=0.
func buses()->void:
	for n in ["Sounds","Voices"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,n)
	for a in [engine,siren,rainp]+pool+feet+amb.values(): a.bus="Sounds"
	for a in mouths: a.bus="Voices"
	set_loud(loud); set_chatty(chatty)
func set_loud(i:int)->void: loud=i; var b:=AudioServer.get_bus_index("Sounds"); AudioServer.set_bus_mute(b,i==2); AudioServer.set_bus_volume_db(b,[0.,-9.,-9.][i]-11.*duck)
func set_chatty(i:int)->void: chatty=i; var b:=AudioServer.get_bus_index("Voices"); AudioServer.set_bus_mute(b,i==2)
func player_of(p:String,lp:bool)->AudioStreamPlayer:
	var a:=AudioStreamPlayer.new(); var s=load(p)
	if lp:
		if s is AudioStreamMP3: s.loop=true
		else: s.loop_mode=AudioStreamWAV.LOOP_FORWARD; s.loop_begin=0; s.loop_end=int(s.get_length()*s.mix_rate)
	a.stream=s; add_child(a); return a
func sfx(n:String,db:=0.,pt:=1.)->void:
	if not started: return
	if test!="": heard[n]=1
	pi=(pi+1)%pool.size(); var p=pool[pi]; p.stream=S[n]; p.volume_db=db-4; p.pitch_scale=pt; p.play()
var heard:={}; var V:={}; var mouths:=[]; var feet:=[]; var fi:=0; var amb:={}; var hush:=0.; var amb_t:=0.; var shout:=0.; var song_on:=false
# an animal speaks from its own place in the street. Only one speaks at a time, so the words stay clear
func speak(x,key:String,first:=false)->bool:
	if not started or (hush>0. and not first) or not V.has(key): return false
	if x and not first and test=="" and Time.get_ticks_msec()*.001-said_t<[6.,14.,6.][chatty] and not (key.begins_with("p_") or key.begins_with("scream")): return false # passers-by leave some quiet between them
	said_t=Time.get_ticks_msec()*.001
	if test!="": heard[key]=1
	var p=mouths[0]
	for q in mouths: if not q.playing: p=q; break
	p.stream=V[key]; p.pitch_scale=PITCH.get(x.who,1.) if x else 1.; p.volume_db=0.; p.global_position=x.global_position+Vector3(0,1.6,0) if x else focus; p.play(); hush=maxf(hush,p.stream.get_length()/p.pitch_scale+.35)
	if x: x.c.speaking=hush-.3
	return true
func voice_of(x)->String: return "_f" if x.who in LADY else "_m"
func step(p:Vector3,mine:bool,big:=1.,run:=false)->void:
	if not started: return
	var k:=(last_step+1+randi()%4)%5; last_step=k; var n:="step_%s%d"%[world.surface(p),k] # never the same step twice running
	if mine: sfx(n,randf_range(-5.,-3.5) if run else randf_range(-8.5,-7.),randf_range(.96,1.04)*big)
# only the river and the wind: no birds, no insects, no murmuring crowd
var duck:=0.
func ambience(dt:float)->void:
	# while somebody speaks, everything else steps back, so that every word is understood
	var d0:=duck; duck=move_toward(duck,1. if hush>.3 else 0.,dt*(7. if hush>.3 else 1.6))
	if duck!=d0: AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Sounds"),[0.,-9.,-9.][loud]-11.*duck)
	hush-=dt; shout-=dt; amb_t-=dt
	if amb_t>0.: return
	amb_t=.1; var ins:float=world.inside; var I:Rect2=world.IN; var q:=Vector2(focus.x,focus.z); var e:=minf(minf(q.x-I.position.x,I.end.x-q.x),minf(q.y-I.position.y,I.end.y-q.y)); var high:=clampf(focus.y/70.,0.,1.)
	var sp:=absf(veh.speed) if veh else 0.; var L:={"river":clampf(1.-e/45.,0.,1.)*(1.-high)*.45,"wind":clampf(high*.6+sp/90.,0.,1.)*.45}
	for n in L:
		var a=amb[n]; var v:float=L[n]*(1.-ins*.8)*(.5 if song_on else 1.); var db:=linear_to_db(maxf(v,.0005)); a.volume_db=move_toward(a.volume_db,db-4.,4.)
		if v>.01 and not a.playing: a.play()
		elif v<=.01 and a.playing and a.volume_db<-48.: a.stop()
# a car changes gear: the engine climbs, drops and climbs again, and it works harder when he presses on
var rev:=0.
func engine_note(dt:float,push:float,lift:bool)->void:
	var sp:=absf(veh.speed); var pt:=1.; var db:=-10.
	if veh.kind=="heli": pt=.92+.1*float(lift)+sp/400.; db=-5.
	elif veh.kind=="plane": pt=.8+sp/220.; db=-5.
	elif veh.kind=="boat": pt=lerpf(.5,1.05,clampf(sp/veh.most(),0.,1.))*(1.25 if veh.id=="jetski" else 1.)*(.72 if veh.hs.z>9. else 1.); db=-10.+4.*absf(push)
	else:
		var top:=0.; var bot:=0.
		for g in [9.,19.,32.,48.,70.,110.]: bot=top; top=g; if sp<g: break
		var want:=clampf((sp-bot)/(top-bot),0.,1.)*(.55 if bot>0. else .7)+(.3 if bot>0. else 0.); if veh.flying: want=clampf(sp/70.,.15,.8)
		rev=lerpf(rev,want,1.-exp(-dt*7.)); pt=.62+rev*.95; db=-11.+4.*absf(push)+rev*2.
	engine.pitch_scale=lerpf(engine.pitch_scale,pt,1.-exp(-dt*8.)); engine.volume_db=lerpf(engine.volume_db,db,1.-exp(-dt*5.))
# the big dialogues play only when their own button is pressed: first the GDP one, then the Dhamaka one, and then it is quiet again
const SONG:=["gdp","jalwa"]; var song_i:=0
func flip_song()->void:
	song_on=not song_on; music.stop(); voice.stop(); hud.caption([],0.); hush=0.
	if song_on: song_i=0; song_part()
	hud.song_t=9.
func song_part()->void:
	var f:String=SONG[song_i]; music.stream=load("res://audio/%s.mp3"%f); music.play(); hush=music.stream.get_length()+.2; said=hush; hud.caption(SAYS[f],music.stream.get_length()); note("Sheru Bhai"," ".join(SAYS[f]))
func next_song()->void:
	if not song_on: return
	song_i+=1
	if song_i<SONG.size(): song_part()
	else: song_on=false
	hud.song_t=9.
func say(f:String)->void:
	if voice.playing or not started: return
	if song_on: song_on=false; music.stop()
	voice.stream=load("res://audio/%s.mp3"%f); voice.play(); hush=voice.stream.get_length(); hud.caption(SAYS[f],hush); note("Son" if f=="son" else "Sheru Bhai"," ".join(SAYS[f]))
	if f!="son": said=hush
	elif son and is_instance_valid(son): son.c.speaking=hush
# ---------- his chat, and everything the game remembers for the next time ----------
const NAMES:={"cub":"Son","lioness":"Lioness","elder":"Elder lioness","goldlion":"Golden lion","croc":"Crocodile","snake_man":"Snake","snake_lady":"Snake lady","guard_rhino":"Rhino guard","guard_gorilla":"Gorilla guard"}
var chat:=[]; var dirty:=false; var save_t:=0.; var store:="user://sheru.json"
func name_of(x)->String: return NAMES.get(x.who,("Officer "+x.who.substr(4) if x.cop else x.who).capitalize())
func note(who:String,t:String)->void:
	if chat.size() and chat[-1][0]==who and chat[-1][1]==t: return
	var h:=fposmod(world.hour,24.); chat.append([who,t,"%02d:%02d"%[int(h),int(fmod(h,1.)*60)]]); if chat.size()>80: chat=chat.slice(-80)
	dirty=true; hud.new_chat()
func keep_all()->void:
	if test!="" and store=="user://sheru.json": return
	var f:=FileAccess.open(store,FileAccess.WRITE); if not f: return
	f.store_string(JSON.stringify({"v":1,"money":money,"hour":fposmod(world.hour_to,24.),"runs":world.auto_time,"weather":world.weather,"loud":loud,"chatty":chatty,"chat":chat,"quality":tier if hud.fixed_quality else -1})); dirty=false
func bring_back()->void:
	if test!="" and store=="user://sheru.json": return
	if not FileAccess.file_exists(store): return
	var d=JSON.parse_string(FileAccess.get_file_as_string(store)); if not d is Dictionary: return # a damaged file never stops the game
	money=clampf(float(d.get("money",money)),0.,1e12); world.hour=clampf(float(d.get("hour",16.6)),0.,23.99); world.hour_to=world.hour; world.auto_time=bool(d.get("runs",false))
	var w_:=str(d.get("weather","clear")); if w_ in ["clear","cloudy","rain","storm","fog","snow","gold"]: world.set_weather(w_)
	set_loud(clampi(int(d.get("loud",0)),0,2)); set_chatty(clampi(int(d.get("chatty",1)),0,2)); chat=[]
	var c=d.get("chat",[]); if c is Array: for q in c: if q is Array and q.size()==3: chat.append([str(q[0]),str(q[1]),str(q[2])])
	var ql:=int(d.get("quality",-1)); if ql>=0 and ql<3: hud.fixed_quality=true; set_tier(ql)
# short messages he can send, what comes back, and what happens
const ASK:=[["Gaadi bhejo","Driver","Royale aa gayi, Bhai!"],["Boat taiyaar karo","Captain","Speedboat taiyaar hai. Aap hi chalaiye, Bhai!"],["Beta, idhar aao","Son","Aa gaya, Papa!"],["Gang, party shuru!","Jungle Gang","Abhi aaye, Bhai! Dhamaal hoga!"],["Police ki chhutti","Inspector","Ji Bhai. Aaj poori police chhutti par."],["Mausam saaf karo","Weather office","Baadal hata diye. Dhoop hazir hai, Bhai."],["Kitna paisa hua?","Bank",""],["Golden Island","Captain","Palace aapka intezaar kar raha hai, Bhai."]]
func send(i:int)->void:
	var q:Array=ASK[i]; note("Sheru Bhai",q[0]); sfx("click",-6); await get_tree().create_timer(.7).timeout
	note(q[1],q[2] if q[2]!="" else "$%.3f trillion, Bhai. Ginte ginte machine garam ho gayi."%money); sfx("ding",-8); if i in [6]: return
	await get_tree().create_timer(.9).timeout
	if i!=4 and i!=5 and hud.phone_open: hud.toggle_phone()
	match i:
		0: summon("royal")
		1: call_boat("speedboat")
		2: if son and is_instance_valid(son): son.global_position=pl.global_position+pl.global_basis.x*1.4; son.reset_physics_interpolation(); say("son")
		3: party=14.; show_t=14.
		4: police_off=true; clear_wanted(); hud.toast("Police: day off")
		5: world.set_weather("clear"); hud.toast("Sunny")
		7: teleport(ISLAND); yaw=PI
const ISLAND:=Vector3(0,.3,1226)
var easy:=0; var slow_was:=0.; var capped:=false; var sharp:=1.; var app:=OS.has_feature("android") or OS.get_cmdline_user_args().has("app"); var phone:=app or OS.has_feature("web_android") or OS.has_feature("web_ios")
func set_tier(t:int)->void:
	# the picture is drawn at the full sharpness of the screen. A slow phone gets fewer shadows and lights, not a blurry picture
	tier=t; var v:=get_viewport(); var sc_:=clampf([960.,1260.,1800.][t]*sharp/maxf(1.,minf(get_window().size.x,get_window().size.y)),.5,1.); v.scaling_3d_scale=1. if sc_>.96 else sc_
	var s:DirectionalLight3D=world.sun; s.shadow_enabled=t>0; s.directional_shadow_max_distance=[34,48,90][t]; s.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if t>1 else DirectionalLight3D.SHADOW_ORTHOGONAL
	# On phones the city is drawn straight onto the screen. With glow or colour changes the engine draws on a hidden picture first and copies it:
	# that costs speed, and in the installed app the copy could go on showing one old, frozen picture after the quality changed.
	var direct:=phone or t<2; var small:=v.scaling_3d_scale<1.
	RenderingServer.directional_shadow_atlas_set_size([1024,2048,4096][t],true); v.mesh_lod_threshold=[2.,1.2,1.][t]; world.env.glow_enabled=not direct; world.env.adjustment_enabled=not direct
	v.msaa_3d=Viewport.MSAA_DISABLED; v.msaa_3d=Viewport.MSAA_DISABLED if app and small or t==0 and easy>0 else (Viewport.MSAA_4X if t>1 else Viewport.MSAA_2X) # off and on again: the engine throws away every old picture
	v.anisotropic_filtering_level=[Viewport.ANISOTROPY_4X,Viewport.ANISOTROPY_4X,Viewport.ANISOTROPY_8X][t]; world.detail(t)
	if hud: hud.tier_label()
# Draws one of everything behind the loading picture. Phones prepare each material the first time they see it,
# and doing that in the middle of the game is a freeze.
var ready_to_play:=false; var slow:=0.; var drawn:=Vector3.ZERO; var seated:=false; var arm_len:=4.6
func warm()->void:
	if test!="" and test!="warm": ready_to_play=true; hud.can_play(); return
	var began:=Time.get_ticks_msec() # a slow phone skips what is left after this long, and meets it during play instead
	var st:=Node3D.new(); st.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(st); var at:=Vector3(0,300,0); st.position=at; var L:=[]
	for n in CIV+POL+["lioness","elder","cub"]: L.append([n,1.4])
	for n in Vehicle.D: L.append(["v_"+n,7.])
	for g in GUNS: L.append(["g_"+g[1],1.])
	L.append(["w_ring",9.]); L.append(["w_phone",1.]); L.append(["w_house",26.]); beam.visible=true; beam.position=at+Vector3(0,1,9)
	cam.position=at+Vector3(0,1.2,11); cam.basis=Basis(); warming=true
	for q in [world.rain,world.snowp,world.goldp]: q.emitting=true
	var kinds:={}
	for r in world.rooms: if not kinds.has(r.k): kinds[r.k]=r; L.append(["w_in_"+r.k,24.])
	for k in kinds: if Time.get_ticks_msec()-began<12000: world.furnish(kinds[k]); await get_tree().process_frame; world.clear_room(kinds[k])
	for i in range(0,L.size(),2):
		if Time.get_ticks_msec()-began>24000: break
		for k in 2:
			if i+k<L.size(): var x:Node3D=world.scene(L[i+k][0]); st.add_child(x); x.position=Vector3((k*2-1)*2.2,0,-L[i+k][1])
		if i%8==0: tracer(at+Vector3(-1,0,0),at+Vector3(1,0,0),Color.WHITE); burst(at,Color(1,.6,.2,.8),6,2.,.1,.3); var f:=MeshInstance3D.new(); f.mesh=BoxMesh.new(); f.material_override=flame; st.add_child(f); var cg:=MeshInstance3D.new(); cg.mesh=f.mesh; cg.material_override=world.clear_glass(); cg.position.x=1.5; st.add_child(cg)
		await get_tree().process_frame; await get_tree().process_frame
		for c in st.get_children(): c.queue_free()
	for q in [world.rain,world.snowp,world.goldp]: q.emitting=false
	beam.visible=false; st.queue_free()
	for q in S.values()+V.values()+[music.stream,engine.stream,siren.stream,rainp.stream]+["rotor","jetloop","bike"].map(func(x): keep.append(load("res://audio/%s.wav"%x)); return keep[-1])+["voice1","voice2","son","gdp","jalwa"].map(func(x): keep.append(load("res://audio/%s.mp3"%x)); return keep[-1]):
		if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(q): AudioServer.register_stream_as_sample(q); await get_tree().process_frame
	# look round the real city once, then time it and choose the quality this phone can hold
	for i in 8: if Time.get_ticks_msec()-began<30000 and not started: cam.position=Vector3(0,6,90); cam.basis=Basis(Vector3.UP,i*TAU/8.); await get_tree().process_frame
	for i in 4: if Time.get_ticks_msec()-began<31000 and not started: cam.position=Vector3(60,-4. if i<3 else 3.,493); cam.basis=Basis(Vector3.UP,PI/2.); await get_tree().process_frame # and once under the water
	if not hud.fixed_quality and not started:
		for t in range(2,-1,-1):
			if started: break
			set_tier(t); cam.position=Vector3(0,6,90); cam.basis=Basis(Vector3.UP,PI); for i in 4: await get_tree().process_frame
			var a:=Time.get_ticks_usec(); var n:=0
			while n<24 and not started and (n<4 or Time.get_ticks_usec()-a<1000000): await get_tree().process_frame; n+=1
			bench=(Time.get_ticks_usec()-a)/(maxi(n,1)*1000.); if bench<17.8: break
		if tier==0 and bench>24.: easy=1; set_tier(0)
	warming=false; ready_to_play=true; drawn=pl.global_position; place_cam(1.); hud.can_play()
	if cover: cover.queue_free(); cover=null
	if OS.has_feature("web"): JavaScriptBridge.eval("window.gameReady&&window.gameReady()")
var cover:CanvasLayer; var back_t:=-9999
# the phone's Back button: closes what is open, and leaves the game only when pressed twice
func _notification(w_:int)->void:
	if w_ in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_CLOSE_REQUEST] and hud and started: keep_all()
	if w_!=NOTIFICATION_WM_GO_BACK_REQUEST: return
	if hud and started and (hud.phone_open or hud.auc.visible): hud.toggle_phone(); return
	if Time.get_ticks_msec()-back_t<2500 or not started: keep_all(); get_tree().quit(); return
	back_t=Time.get_ticks_msec(); hud.toast("Press Back again to leave")
var warming:=false; var keep:=[]; var bench:=0.
func spawn(n:String,p:Vector3,ry:=0.,c:="",gold:=false)->Vehicle:
	var v:=Vehicle.new(); add_child(v); v.setup(self,n,Color(c if c!="" else "f4f0e6"),gold); v.position=p; v.rotation.y=ry; v.reset_physics_interpolation(); vehicles.append(v); return v
func fleet()->void:
	var row:=["royal","hyper","super","classic","coupe","boxy"]
	for i in 6: var s:=-1 if i<3 else 1; spawn(row[i],Vector3(s*(27+(i%3)*8.5),.05,-89),0.,["f4f0e6","f4f0e6","e8a81e","f4f0e6","9c1420","16171b"][i])
	spawn("royal",Vector3(5,.05,-79),0,"",true); spawn("cruiser",Vector3(-5,.05,-79),0,"16171b"); spawn("sportbike",Vector3(-7.5,.05,-79),0,"",true); spawn("heli",Vector3(21.5,11.,-125),0.); spawn("heli",Vector3(-46,.05,-58),0,"16171b")
	spawn("jet",Vector3(405,.05,70),PI/2); spawn("fighter",Vector3(405,.05,100),PI/2,"8a9098"); spawn("plane",Vector3(405,.05,128),PI/2,"e8a81e"); spawn("heli",Vector3(405,.05,160),PI/2,"9c1420")
	for p in [["legend",-17,86,"f4f0e6"],["sedan",56,17,"123a78"],["boxy",-56,86.5,"2e5a3a"],["sportbike",12,145,"9c1420"],["cruiser",30,153,"6b1f4a"],["super",126,145,"2e5a3a"],["coupe",-126,214,"e8a81e"],["classic",92,284,"6b1f4a"]]: spawn(p[0],Vector3(p[1],.05,p[2]),PI/2,p[3])
	spawn("police",Vector3(92,.05,146),PI/2,"17306e"); spawn("police",Vector3(118,.05,133.5),-PI/2,"17306e")
	for b in [["speedboat",-100.,468.,PI/2],["jetski",-88.,467.2,PI/2],["yacht",62.,470.5,PI/2],["steamer",205.,474.,PI/2],["speedboat",-31.,637.,PI/2],["speedboat",196.,1180.5,-PI/2],["jetski",186.,1163.,-PI/2],["yacht",190.,1186.5,-PI/2]]: spawn(b[0],Vector3(b[1],world.WL,b[2]),b[3])
	for i in 11:
		var a:=Vector2i(randi_range(0,8),randi_range(0,6)); var v:=spawn(["sedan","legend","coupe","boxy","classic","sedan","cruiser"][i%7],Vector3.ZERO,0.,COLS[randi()%8]); v.ai="traffic"; road_start(v,a)
func family()->void:
	son=person("cub",Vector3(1.6,.66,-108),0.); son.fam=true; son.follow=true
	for q in [["lioness",Vector3(-3.4,.68,-126.5),.3],["elder",Vector3(3.2,.68,-126.5),-.3]]: person(q[0],q[1],q[2]).fam=true
	for s in [-1,1]: person("guard_rhino",Vector3(s*5.2,.05,-21.),0.); person("guard_gorilla" if s>0 else "guard_rhino",Vector3(s*4.2,.62,-103.5),0.)
	var g:=["goldlion","elephant","tiger","bear","cobra","croc","fox"]; for i in 7: person(g[i],Vector3(35-9+i*3,.05,181.5+(i%2)*1.6),0.)
	person("monkey",Vector3(21,.05,13.2),0.); person("goat",Vector3(-49,.05,225.8),PI); person("snake_lady",Vector3(-105,.75,102),0.); person("snake_man",Vector3(23.5,.05,18.6),2.6)
# more citizens, each with a place and something to do. mood: how he stands; small: a child
func one(n:String,x:float,z:float,ry:float,mood:="",y:=.05,small:=1.)->Npc:
	var p:=person(n,Vector3(x,y,z),ry); p.mood=mood
	if small<1.: p.c.scale=Vector3.ONE*small
	return p
func pair(a:String,b:String,x:float,z:float,ang:float,y:=.05)->void: # two friends talking
	var d:=Vector3(sin(ang),0,cos(ang))*.8; one(a,x-d.x,z-d.z,ang,"talk",y); one(b,x+d.x,z+d.z,ang+PI,"boss",y)
func folk()->void:
	pair("panda","koala",-35.,46.,1.2); pair("tigress","camel",35.,46.,-.6); one("koala",-31.,47.5,2.4,"cheer",.05,.62); one("panda",-39.,47.5,-2.2,"cheer",.05,.6) # the parks
	one("buffalo",18.2,17.2,1.9,"talk"); one("parrot",25.2,17.4,-1.2); one("hyena",41.,180.,-.5,"boss"); one("gorilla",23.,180.4,.5,"talk") # chai stall and the gang
	one("camel",-122.,461.6,0.,"idle"); one("tigress",-120.4,461.6,0.,"idle"); one("panda",-70.,461.6,0.,"boss"); one("parrot",40.,461.6,0.,"idle"); pair("gorilla","buffalo",96.,459.,1.4) # looking at the river
	one("guard_gorilla",371.,101.,PI/2,"boss"); one("guard_rhino",371.,111.,PI/2,"boss"); pair("camel","parrot",388.,119.,.4) # airport
	pair("koala","hyena",-14.,560.,.8); one("fox",-30.,630.6,0.,"idle"); one("cat",-33.,630.6,0.,"idle"); one("guard_rhino",-10.5,627.,PI,"boss"); one("guard_rhino",10.5,627.,PI,"boss") # the landing before the stone bridge
	for s in [-1.,1.]: one("guard_rhino",s*8.6,1237.5,PI,"boss"); one("guard_gorilla",s*4.2,1258.,PI,"boss",1.25); one("guard_gorilla",s*11.5,1112.,PI,"boss")
	for i in 5: one(["tigress","peacock","panda","monkey","parrot"][i],-16.+i*1.9,1229.+absf(i-2.)*.7,PI,"cheer") # they always dance before the palace
	pair("goldlion","tigress",13.,1262.,.5,1.25); pair("camel","buffalo",20.,1229.,1.); one("koala",26.5,1227.,2.,"cheer",.05,.62); one("rabbit",28.2,1228.4,-2.,"cheer",.05,.62); one("parrot",150.5,1170.5,PI/2,"talk"); one("croc",160.,1174.,0.,"idle"); one("goat",-24.,1148.7,0.); one("panda",-21.5,1152.,-2.,"boss")
	for q in [world.park[2],world.park[7]]: var x:=person("deer" if q[0].x>0 else "koala",q[0]+Vector3(0,.02,0),q[1]); x.sit=true
func person(n:String,p:Vector3,ry:float)->Npc:
	var x:=Npc.new(); add_child(x); x.setup(self,n); x.position=p; x.home=Vector3(0,ry,0); x.face=ry; x.rotation.y=ry; x.reset_physics_interpolation(); x.fixed=true; npcs.append(x); return x
func resident(r:Dictionary,s:Array)->Npc:
	var L:=["goat","rabbit","zebra","deer","ram","cat","fox","giraffe","bull"]; var x:=person(L[randi()%L.size()] if r.k!="police" else "pol_bear",r.x*Vector3(s[0],s[1]-.475,s[2]),r.x.basis.get_euler().y+deg_to_rad(s[3])); x.sit=true; return x
func people(on:bool)->void:
	people_on=on
	if not on: for x in npcs.duplicate(): if not x.fixed and not x.cop and not x.follow: poof(x.global_position+Vector3.UP); remove_npc(x)
func remove_npc(x)->void: npcs.erase(x); x.queue_free()
func player_fwd()->Vector3: return (veh.global_basis.z if veh else pl.global_basis.z)
# ---------- roads ----------
func nd(a:Vector2i)->Vector3: return Vector3(-280+70*a.x,.05,70*a.y)
func road_start(v:Vehicle,a:Vector2i)->void:
	v.nodeA=a; v.nodeB=pick(v,a,Vector2i.ZERO); var d:=Vector3(v.nodeB.x-a.x,0,v.nodeB.y-a.y); v.position=nd(a)+d*randf_range(14,50)+left(d)*3.3; v.rotation.y=atan2(d.x,d.z); v.state=1; v.tar=nd(v.nodeB)-d*9.+left(d)*3.3; if v.is_inside_tree(): v.reset_physics_interpolation()
func left(d:Vector3)->Vector3: return Vector3(d.z,0,-d.x)
func pick(v:Vehicle,a:Vector2i,back:Vector2i)->Vector2i:
	var o:=[]; for q in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]: var b:Vector2i=a+q; if b.x>=0 and b.x<=8 and b.y>=0 and b.y<=6 and b!=back: o.append(b)
	if v.ai=="chase": o.sort_custom(func(x,y): return nd(x).distance_squared_to(focus)<nd(y).distance_squared_to(focus)); return o[0]
	return o[randi()%o.size()]
func road_ai(v:Vehicle,dt:float)->void:
	if v.ai=="traffic" and (not traffic_on or frozen): v.speed=0.; return
	var p:=v.global_position; var to:=v.tar-p; to.y=0; var goal:=11. if v.ai=="traffic" else 27.; var f:=v.global_basis.z
	if v.ai=="chase":
		var pd:=Vector2(p.x-focus.x,p.z-focus.z).length()
		if pd<20.: 
			goal=0.
			if v.cops>0 and v.speed<4.:
				v.cops-=1; var c:=person(POL[randi()%8],p+v.global_basis.x*2.*(1 if v.cops else -1),v.rotation.y); c.fixed=false
		if stars==0 and v.cops<=0: v.ai="traffic"
	v.look_t-=1
	if v.look_t<=0: v.look_t=5; v.near=near_cars(v) # looks round for other cars 12 times a second
	for q in ([focus] if not veh or not veh.flying else [])+v.near: var r:Vector3=q-p; r.y=0; if r.length()<11. and r.normalized().dot(f)>.8 and v.ai=="traffic": goal=0.
	if to.length()<2.4:
		var d:=Vector3(v.nodeB.x-v.nodeA.x,0,v.nodeB.y-v.nodeA.y)
		if v.state==1: var n:=pick(v,v.nodeB,v.nodeA); v.nodeA=v.nodeB; v.nodeB=n; d=Vector3(n.x-v.nodeA.x,0,n.y-v.nodeA.y); v.tar=nd(v.nodeA)+d*9.+left(d)*3.3; v.state=0
		else: v.tar=nd(v.nodeB)-d*9.+left(d)*3.3; v.state=1
	if v.state==0: goal=minf(goal,7. if v.ai=="traffic" else 13.)
	v.speed=move_toward(v.speed,goal,dt*(8. if goal>v.speed else 22.)); var want:=atan2(to.x,to.z)
	if v.speed>.3: v.rotation.y=lerp_angle(v.rotation.y,want,1-exp(-dt*3.6))
	var mv:=v.global_basis.z*v.speed*dt; v.global_position+=mv; v.global_position.y=.05
func near_cars(v)->Array:
	var o:=[]; var p:Vector3=v.global_position; for q in vehicles: if q!=v and q.global_position.distance_squared_to(p)<180: o.append(q.global_position)
	return o
# ---------- crime ----------
var traffic_on:=true; var people_on:=true; var police_off:=false; var frozen:=false; var party:=0.; var show_t:=0.; var moon:=false; var slowmo:=false
func crime(n:int,_p:Vector3)->void:
	if police_off: panic=9.; return
	heat=minf(heat+n,14.); var s:=clampi(ceili(heat/2.6),1,5); quiet=0.; panic=9.
	if s>stars: stars=s; hud.toast("Police are after Sheru Bhai!" if s==1 else "Wanted level %d"%s); cop_t=.4
func killed(x)->void:
	kills+=1; crime(2 if x.cop else 1,x.global_position)
	if x.cop: money+=.5
func clear_wanted()->void:
	stars=0; heat=0; panic=0
	for x in npcs.duplicate(): if x.cop and not x.fixed and x.global_position.distance_to(focus)>40: remove_npc(x)
	if heli: vehicles.erase(heli); heli.queue_free(); heli=null
func cop_shot(from:Vector3,_x)->void:
	if headin and swimming: return # nobody can see him down there
	var to:=focus+Vector3(randf_range(-.5,.5),1.2+randf_range(-.4,.6),randf_range(-.5,.5)); tracer(from,to,Color(1,.9,.6)); sfx("gun",-12,randf_range(.8,1.)); spark(to); if randf()<.35: sfx("ping",-10,randf_range(.8,1.3)); hud.untouch()
func police(dt:float)->void:
	siren.volume_db=-12; var ch_:=0; for v in vehicles: if v.ai=="chase": ch_+=1
	if stars>0 and ch_>0 and not siren.playing and started: siren.play()
	if (stars==0 or ch_==0) and siren.playing: siren.stop()
	if stars==0:
		for v in vehicles.duplicate(): if v.id=="police" and v.ai in ["traffic","chase"] and v!=veh and (v.global_position.distance_to(focus)>70. or cam.is_position_behind(v.global_position)): vehicles.erase(v); v.queue_free()
		return
	quiet+=dt; if quiet>26.: heat=maxf(0,heat-2.6); quiet=16.; stars=ceili(heat/2.6); if stars==0: hud.toast("Police gave up. Nobody can touch Sheru Bhai."); clear_wanted(); return
	cop_t-=dt
	if cop_t<=0:
		cop_t=7.-stars*.8; var n:=0; for x in npcs: if x.cop and not x.dead and x.global_position.distance_to(focus)<90: n+=1
		if ch_<mini(stars,4) and n<4+stars*2 and focus.z>-30 and focus.x<300 and focus.x>-300:
			var best:=Vector2i(4,1); var bd:=1e9; for i in 9: for j in 7: var dd:=absf(nd(Vector2i(i,j)).distance_to(focus)-85.)+randf()*25.; if dd<bd: bd=dd; best=Vector2i(i,j)
			var v:=spawn("police",Vector3.ZERO,0.,"17306e"); v.ai="chase"; v.cops=2; road_start(v,best)
		elif n<3+stars*2 and focus.y<8.:
			cop_t=.4
			for k in 10: # officers arrive on open ground, never inside a building
				var a:=randf()*TAU; var p:=focus+Vector3(cos(a),0,sin(a))*30.; p.y=.1
				if world.IN.grow(-4).has_point(Vector2(p.x,p.z)) and world.open_ground(p): var c:=person(POL[randi()%8],p,0.); c.fixed=false; cop_t=7.-stars*.8; break
		if stars>=4 and not heli: heli=spawn("heli",focus+Vector3(60,40,0),0,"17306e"); heli.ai="orbit"; heli.flying=true
	if heli and is_instance_valid(heli):
		var a:=Time.get_ticks_msec()*.0005; var p:=focus+Vector3(cos(a)*26,20,sin(a)*26); heli.global_position=heli.global_position.lerp(p,dt*1.2); heli.rotation.y=lerp_angle(heli.rotation.y,atan2(-sin(a),cos(a)),dt*3.); heli.idle=1; heli.look(dt); heli.idle=1
		if randf()<dt*2.2: cop_shot(heli.global_position,null)
	elif heli: heli=null
# ---------- effects ----------
func tracer(a:Vector3,b:Vector3,c:Color,then=null)->void: fx.bullet(a,b,c,then)
func burst(p:Vector3,c:Color,n:int,sp:float,size:float,life:float,grav:=-9.)->void: fx.burst(p,c,n,sp,size,life,grav)
func spark(p:Vector3)->void: burst(p,Color(1,.8,.3),5,4.,.03,.25)
func poof(p:Vector3)->void: burst(p,Color(.95,.92,.85,.7),12,3.,.22,.6,1.); burst(p,Color(1,.8,.2),8,5.,.07,.7)
func boom(p:Vector3,from=null)->void:
	fx.blast(p); sfx("boom",2); shake=clampf(18./maxf(8.,p.distance_to(cam.global_position)),0,.8)
	for x in npcs.duplicate(): var d:Vector3=x.global_position-p; if d.length()<8.: x.die(d.normalized()*9.+Vector3(0,7,0))
	for v in vehicles.duplicate(): if v!=veh and v!=from and is_instance_valid(v): var d:Vector3=v.global_position-p; if d.length()<8. and d.length()>.8: v.bump(d.normalized()*13.); v.hurt(4)
	crime(1,p)
# ---------- shooting ----------
var last_gun:=0
func select_gun(i:int)->void:
	if i>=0: last_gun=i
	gun_i=i; for k in guns.size(): guns[k].visible=k==i and not veh
	ch.gun=guns[i] if i>=0 else null; if i>=0: ch.gun_kind=GUNS[i][1]
	hud.gun_label(); sfx("reload" if i>=0 else "click",-5)
func shoot()->void:
	if swimming and not veh: return # both hands are busy
	if gun_i<0: return # a gun only comes out when he picks one
	if gun_t>0 or veh and veh.kind=="car" and not veh.flying and false: return
	var g=GUNS[gun_i]; gun_t=g[2]; ch.shot=1.; sfx(g[4],-3 if gun_i!=5 else -9,randf_range(.92,1.08)); shake=maxf(shake,.05+.1*float(gun_i in [2,3,4]))
	var o:=cam.global_position; var d:=-cam.global_basis.z; var mz:Vector3=(guns[gun_i].global_position+guns[gun_i].global_basis.z*[.24,.7,.66,.98,.72,.72][gun_i]) if not veh else veh.global_position+Vector3(0,1.2,0)+player_fwd()*(veh.hs.z+.3); burst(mz,Color(1,.8,.35),4,2.,.07,.08)
	# the shot goes where he looks. Somebody or something very near the middle of the screen pulls it in, so it does not miss by a hair
	var best=null; var bd:=.985 if not touch else .955; var bt:=Vector3.ZERO
	for x in npcs+vehicles:
		if x==veh or (x is Npc and (x.dead or x.fam)): continue
		var c:Vector3=x.global_position+Vector3(0,1.15*x.c.sc if x is Npc else x.hs.y,0); var r:=c-o; if r.length()>150 or r.dot(d)<0: continue
		var q:=r.normalized().dot(d)+(.002 if x is Npc and x.cop else 0.)-(.004 if x is Vehicle and x.ai=="" else 0.); if q>bd: bd=q; best=x; bt=c
	if best: d=(bt-o).normalized()
	var skip:=spared()
	if gun_i==4: rocket(mz,o,d); return
	for i in g[3]:
		var dd:=d if i==0 else (d+Vector3(randf_range(-.045,.045),randf_range(-.04,.04),randf_range(-.045,.045))).normalized()
		var rq:=PhysicsRayQueryParameters3D.create(o+dd*(arm_len*.8 if not veh else 0.),o+dd*260.,1|2|4|64,skip); var h:=get_world_3d().direct_space_state.intersect_ray(rq); var e:Vector3=h.position if h else o+dd*200.
		# from the barrel to that point there may be a pole or a car in between
		var h2:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(mz,e+(e-mz).normalized()*.3,1|2|4|64,skip)); if h2: h=h2; e=h2.position
		var sp_:=into_water(mz,e)
		if sp_!=Vector3.INF: fx.bullet(mz,sp_,Color(1,.82,.4),func(): burst(sp_+Vector3(0,.05,0),Color(.92,.98,1,.85),10,5.,.05,.5,-12.); fx.wave_ring(sp_+Vector3(0,.05,0),.2)); continue
		fx.bullet(mz,e,Color(1,.82,.4),struck.bind(h.collider if h else null,e,dd,h.normal if h else Vector3.UP,3 if gun_i==3 else 1))
# where a shot meets the water, if it does before it meets anything else
func into_water(a:Vector3,e:Vector3)->Vector3:
	if a.y<world.WL or e.y>world.WL or a.y-e.y<.01: return Vector3.INF
	var q:=a.lerp(e,(a.y-world.WL)/(a.y-e.y)); return q if world.on_water(q) else Vector3.INF
# bullets fly past his own car and his family
func spared()->Array:
	var o:=[]; if veh: o.append(veh.get_rid())
	for x in npcs: if x.fam: o.append(x.get_rid())
	return o
# what happens where the bullet lands
func struck(o,e:Vector3,dd:Vector3,n:Vector3,power:int)->void:
	if not is_instance_valid(o): return
	if o is Npc: spark(e); o.die(dd*4.+Vector3(0,2.5,0))
	elif o is Vehicle: burst(e+n*.05,Color(1,.86,.45),9,7.,.035,.35); o.hit(power); if randf()<.6: sfx("ping",-8,randf_range(.8,1.2))
	else: spark(e+n*.05); burst(e+n*.05,Color(.72,.68,.6,.8),4,1.8,.07,.4,-2.)
func rocket(a:Vector3,o:Vector3,d:Vector3)->void:
	var skip:=spared(); var S_:=get_world_3d().direct_space_state; var h:=S_.intersect_ray(PhysicsRayQueryParameters3D.create(o+d*(arm_len*.8 if not veh else 0.),o+d*220.,1|2|4|64,skip)); var e:Vector3=h.position if h else o+d*160.
	var h2:=S_.intersect_ray(PhysicsRayQueryParameters3D.create(a,e+(e-a).normalized()*.3,1|2|4|64,skip)); if h2: h=h2; e=h2.position
	var sp_:=into_water(a,e); if sp_!=Vector3.INF: e=sp_; h={}
	var mi:=MeshInstance3D.new(); if not rocket_m: rocket_m=SphereMesh.new(); rocket_m.radius=.16; rocket_m.height=.32
	mi.mesh=rocket_m; mi.material_override=flame; mi.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mi); mi.global_position=a; var sm:CPUParticles3D=fx.burner("trail",mi,Vector3.ZERO); var tw:=create_tween(); tw.tween_property(mi,"global_position",e,a.distance_to(e)/95.); tw.tween_callback(func(): fx.quench(sm); rocket_end(e,h.collider if h else null,mi))
var rocket_m:SphereMesh
func rocket_end(e:Vector3,o,mi)->void:
	boom(e); mi.queue_free(); if world.wet_at(e): splash(e,4.)
	if is_instance_valid(o) and o is Vehicle and not o.wreck: o.explode()
# ---------- people & lines ----------
func greet(x)->void:
	if not hush<=0.: x.greeted=1.; return # somebody is speaking: wait for a turn
	var h=HELLO[hello_i%HELLO.size()] if not x.fam else {"cub":["Papa, chalo, gaadi udaate hain!","cub"],"lioness":["Chain pehen lo, raja lagte ho.","lioness"],"elder":["Beta, pehle kuch kha lo.","elder"]}[x.who]; hello_i+=1+randi()%4; hud.bubble(x,h[0]); note(name_of(x),h[0]); speak(x,h[1] if x.fam else h[1]+voice_of(x))
	money+=.001
var hello_i:=randi()%12
var turn:=[]
func talk()->void:
	if voice.playing or song_on or not started: return
	if son and is_instance_valid(son) and son.global_position.distance_to(focus)<5. and said_n%4==3: said_n+=1; say("son"); return
	if turn.is_empty(): turn=["gdp","jalwa","voice1","voice2"] # every line once before any comes again
	say(turn.pop_front()); said_n+=1
var said_n:=0
func roar()->void:
	sfx("roar",3); shake=.35; said=1.; for x in npcs: if x.global_position.distance_to(focus)<25 and x.state=="walk": x.greeted=0
# ---------- vehicles ----------
func use()->void:
	if hud.phone_open: return
	if veh: leave(); return
	if zone=="lift": sfx("ding",-4); hud.toggle_phone(); hud.page("lift"); return
	if zone=="sit": var S_=world.seat_near(pl.global_position); if S_: sfx("sit",-3); seated=true; pl.global_transform=S_; yaw=pl.rotation.y+.5; pitch=-.12; pl.reset_physics_interpolation()
	if zone=="sit": return
	if zone!="": hud.activity(zone); return
	var b=null; var bd:=5.2
	for v in vehicles: var d:float=maxf(0.,v.global_position.distance_to(pl.global_position)-(v.hs.z*.6)); if d<bd: bd=d; b=v
	if b: enter(b)
func enter(v:Vehicle)->void:
	swimming=false; climb=-1.; if v.kind!="boat" and v.depth()>v.hs.y: v.flying=true; v.vy=9.; sfx("whoosh") # out of the water it flies
	if v==heli: heli=null
	if son and is_instance_valid(son) and son.follow: son.board(v)
	if v.ai=="traffic" and v.cops==0: hud.toast("Citizen: Le jao Bhai, aapki hi gaadi hai!"); speak(null,"take_m",true)
	veh=v; v.ai=""; v.driver=true; v.knock=Vector3.ZERO; pl.collision_layer=0; pl.collision_mask=0; pl.visible=true; for g in guns: g.visible=false
	v.clear_glass(); v.seat(pl,ch); ch.animate(1.); pl.reset_physics_interpolation()
	sfx("cardoor" if v.kind=="car" else ("step_wood1" if v.kind=="boat" else "click")); hud.vehicle(v); dist=v.hs.z*2.1+3.4 if v.kind!="boat" else v.hs.z*1.45+4.6; ch.position.y=0.; yaw=v.rotation.y+PI; pitch=-.16; engine.stream=load("res://audio/%s.wav"%{"heli":"rotor","plane":"jetloop","bike":"bike"}.get(v.kind if v.id!="jetski" else "bike","engine")); loopit(engine.stream); if started: engine.play()
	if gun_i<0: pass
func loopit(s)->void: s.loop_mode=AudioStreamWAV.LOOP_FORWARD; s.loop_end=int(s.get_length()*s.mix_rate)
func leave()->void:
	beam.visible=false; world.water.set_shader_parameter("wk",Vector3.ZERO)
	var v:=veh; v.nitro=false; v.full=1.; var side:=ashore(v,v.global_basis.x*(v.hs.x+.9)) if v.kind=="boat" else beside(v,1.)
	v.driver=false; v.fold(); veh=null; pl.global_position=v.global_position+side+Vector3(0,.3,0); pl.rotation=Vector3(0,v.rotation.y,0); pl.collision_layer=8; pl.collision_mask=1|4|32|64; pl.visible=true; ch.scale=Vector3.ONE; vy=0; pl.reset_physics_interpolation(); ch.pose="idle"; dist=4.6; engine.stop(); hud.vehicle(null); if v.kind=="car": sfx("cardoor",-3,.94)
	if gun_i>=0: guns[gun_i].visible=true
	if son and is_instance_valid(son) and son.car: son.alight(v)
	if v.global_position.y>4.: airpose=1.; vy=v.vy*.5; fell=0.; airt=.2; pl.velocity=v.global_basis.z*v.speed*.5
# out of a boat: onto the quay if one is within a long step, otherwise beside it on the water
func ashore(v:Vehicle,side:Vector3)->Vector3:
	if v.global_position.y>2.: return side
	for k in [1.,2.2,3.6,5.]:
		for sd in [1.,-1.]:
			for z in [0.,.4,-.4]:
				var q:Vector3=v.global_basis.x*sd*(v.hs.x+k)+v.global_basis.z*z*v.hs.z; var p:=v.global_position+q
				if not world.on_water(p): q.y=.35-v.global_position.y; return q
	return side
# a boat is brought to the nearest open water, and he steps straight to the wheel
func call_boat(n:String)->void:
	if veh: leave()
	seated=false; var hz:float=Vehicle.D[n][2].z; var best=null; var ry:=0.; var p0:=pl.global_position; var f:=pl.global_basis.z
	for i in 60:
		var r:=hz+3.+i*9.
		for j in 24:
			var a:=atan2(f.x,f.z)+(j/2+1)*(1 if j%2 else -1)*TAU/24.*(0. if j==0 else 1.); var p:=Vector3(p0.x+sin(a)*r,world.WL,p0.z+cos(a)*r); var ok:=true
			for k in 12: var b:=TAU*k/12.; if not world.on_water(p+Vector3(sin(b),0,cos(b))*(hz+4.)): ok=false; break
			if ok: for v in vehicles: if v.global_position.distance_to(p)<hz+v.hs.z+2.: ok=false; break
			if ok: for x in world.isle_at.values(): if x[1].position.distance_to(Vector3(p.x,x[1].position.y,p.z))<hz+({"hill":125.,"ship":32.}.get(x[0],36.)): ok=false; break
			if ok: best=p; ry=a; break
		if best!=null: break
	if best==null: hud.toast("No open water here"); return
	poof(p0+Vector3.UP); var v:=spawn(n,best,ry); teleport(best+Vector3(0,.3,0)); enter(v); sfx("splash",-3); hud.toast("%s: you are at the wheel"%v.label()); trim()
# an open place near him under the sky, on firm ground, as long and as wide as this vehicle
func parking(hs:Vector3):
	var S_:=get_world_3d().direct_space_state; var p0:=pl.global_position; var a0:=pl.rotation.y; var q:=PhysicsShapeQueryParameters3D.new(); var bx:=BoxShape3D.new(); bx.size=hs*2.+Vector3(.5,-.1,.5); q.shape=bx; q.collision_mask=1|4|32|64
	for r in [3.,6.,10.,15.,21.,28.,36.,46.,60.,80.]:
		for i in 12:
			var a:=a0+float((i+1)/2)*(1. if i%2 else -1.)*PI/6.; var p=p0+Vector3(sin(a),0,cos(a))*(r+hs.z); if world.IN.has_point(Vector2(p0.x,p0.z)) and world.on_water(p): continue
			var h:=S_.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x,p0.y+75.,p.z),Vector3(p.x,-1.,p.z),1|4|32)); if not h or h.normal.y<.95 or h.position.y>p0.y+.8 or h.position.y<-.3 or h.collider is Vehicle: continue
			for t in [PI/2.,0.]:
				q.transform=Transform3D(Basis(Vector3.UP,a+t),Vector3(p.x,h.position.y+hs.y+.3,p.z)); if S_.intersect_shape(q,1).is_empty(): return Transform3D(Basis(Vector3.UP,a+t),Vector3(p.x,h.position.y+.35,p.z))
	if not world.IN.grow(90.).has_point(Vector2(p0.x,p0.z)): return null
	var b:=Vector2i(clampi(roundi((p0.x+280.)/70.),0,8),clampi(roundi(p0.z/70.),0,6)); return Transform3D(Basis(),nd(b)+Vector3(0,.4,0))
# where one can stand beside a vehicle without being in a wall
func beside(v:Vehicle,sd:float)->Vector3:
	var S_:=get_world_3d().direct_space_state; var o:=v.global_position+Vector3(0,maxf(v.hs.y,.9),0); var X:=v.global_basis; var q:=PhysicsShapeQueryParameters3D.new(); var k:=CapsuleShape3D.new(); k.radius=.34; k.height=1.7; q.shape=k; q.collision_mask=1|4|32|64; q.exclude=[v.get_rid()]
	for c in [X.x*sd*(v.hs.x+.9),X.x*sd*(v.hs.x+.9)-X.z*v.hs.z*.6,X.x*sd*(v.hs.x+.9)+X.z*v.hs.z*.6,-X.x*sd*(v.hs.x+.9),-X.z*(v.hs.z+.9),X.z*(v.hs.z+.9)]:
		var p:Vector3=v.global_position+c; if not S_.intersect_ray(PhysicsRayQueryParameters3D.create(o,Vector3(p.x,o.y,p.z),1|32,[v.get_rid()])).is_empty(): continue
		q.transform.origin=p+Vector3(0,1.3,0); if S_.intersect_shape(q,1).is_empty(): return c
	return Vector3(0,v.hs.y*2.+.2,0)
func summon(n:String,gold:=false)->void:
	if Vehicle.D[n][1]=="boat": call_boat(n); return
	if veh: leave()
	var X=null if swimming or world.wet_at(pl.global_position) else parking(Vehicle.room(n))
	if X==null: # there is no road here: it comes flying, and he is in it at once
		var w_:=spawn(n,pl.global_position+Vector3(0,4.5,0),pl.rotation.y,"" if n!="fighter" else "8a9098",gold); sfx("whoosh"); enter(w_); w_.flying=true; w_.vy=5.; hud.toast("%s has arrived"%w_.label()); trim(); return
	var p:Vector3=X.origin; var v:=spawn(n,p,X.basis.get_euler().y,"" if n!="fighter" else "8a9098",gold); poof(p+Vector3.UP); sfx("whoosh"); hud.toast("%s has arrived"%v.label())
	trim()
func trim()->void:
	var extra:=[]; for q in vehicles: if q.ai=="" and q!=veh and q.global_position.distance_to(focus)>160: extra.append(q)
	if vehicles.size()>56 and extra.size(): vehicles.erase(extra[0]); extra[0].queue_free()
func teleport(p:Vector3)->void:
	if veh: leave()
	seated=false; climb=-1.; pl.global_position=p; vy=0; focus=p; ch.fresh(); pl.velocity=Vector3.ZERO; pl.reset_physics_interpolation(); arm_len=dist; sfx("whoosh"); poof(p+Vector3.UP)
# ---------- sky race ----------
func start_race()->void:
	for r in race: r.queue_free()
	race=[]; race_i=0; race_t=0.; var c:=focus+Vector3(0,22,0); var f:=player_fwd(); var a:=atan2(f.x,f.z); var p:=c
	for i in 12:
		a+=randf_range(-.5,.5); p+=Vector3(sin(a),0,cos(a))*62.; p.y=clampf(p.y+randf_range(-14,18),24,130); if absf(p.x-100)>420 or absf(p.z-110)>370: a+=PI*.6
		p=clear_air(p)
		var r:=MeshInstance3D.new(); r.mesh=ringm; add_child(r); r.global_position=p; r.rotation.y=a; r.cast_shadow=0; race.append(r)
	hud.toast("Fly through 12 golden rings!")
# lifts a ring until nothing solid is near it
func clear_air(p:Vector3)->Vector3:
	var q:=PhysicsShapeQueryParameters3D.new(); var s:=SphereShape3D.new(); s.radius=11.; q.shape=s; q.collision_mask=1
	for i in 40:
		q.transform.origin=p
		if get_world_3d().direct_space_state.intersect_shape(q,1).is_empty(): break
		p.y+=6.
	return p
func race_tick(dt:float)->void:
	race_t+=dt; for i in race.size(): race[i].visible=i>=race_i and i<race_i+3
	if race[race_i].global_position.distance_to(focus)<8.5:
		race_i+=1; sfx("coin",0,1.+race_i*.04)
		if race_i>=race.size(): sfx("win"); money+=100.; hud.toast("Sky race won in %.1f seconds. +100 trillion!"%race_t); race_i=-1; for r in race: r.queue_free()
		if race_i<0: race=[]
# ---------- loop ----------
func _unhandled_input(e:InputEvent)->void:
	if not started: return
	if e is InputEventMouseMotion and not touch and (Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or e.button_mask&3): look(e.relative*.0028)
	if e is InputEventMouseButton and e.pressed and not touch:
		if e.button_index==1 and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED and not hud.phone_open and test=="": Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		if e.button_index==4: dist=maxf(2.4,dist-.6)
		if e.button_index==5: dist=minf(24,dist+.6)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode>=KEY_1 and e.physical_keycode<=KEY_6: var gk:int=e.physical_keycode-KEY_1; select_gun(-1 if gun_i==gk else gk)
		elif e.physical_keycode==KEY_0: select_gun(-1)
func look(d:Vector2)->void: yaw-=d.x; pitch=clampf(pitch-d.y,-1.25,.75)
func _physics_process(dt:float)->void:
	focus=veh.global_position if veh else pl.global_position; world.tick(dt,cam.global_position); world.rooms_tick(dt,focus); world.boats_tick(dt); world.isles_tick(focus); shows(dt); round_world(); wake(dt)
	save_t+=dt; if save_t>12. and started: save_t=0.; keep_all()
	if not started: yaw=.42+sin(Time.get_ticks_msec()*.00022)*.3; pitch=.03; dist=3.3; ch.pose="boss"; ch.animate(dt); return
	var J=Input.is_action_just_pressed; var P=Input.is_action_pressed; var inp:=Vector2.ZERO
	if not hud.phone_open: inp=Vector2(Input.get_axis("lf","rt"),Input.get_axis("bk","fw")); if not veh and hud.stick.length()>.08: inp=hud.stick.normalized()*lerpf(.5,1.,hud.stick.length())
	if test!="" and has_meta("inp"): inp=get_meta("inp")
	if J.call("use"): use()
	if J.call("phone"): hud.toggle_phone()
	if J.call("talk"): talk()
	if J.call("roar"): roar()
	if J.call("horn") and veh: sfx("horn")
	if J.call("song"): flip_song()
	if J.call("gun"): # out of the pocket: he chooses. Back in the pocket: one press
		if gun_i>=0: select_gun(-1)
		elif not hud.phone_open: hud.toggle_phone(); hud.page("guns")
	if J.call("fly") and veh: veh.toggle_fly()
	var upnow:bool=P.call("up") and not hud.phone_open; jbuf=.15 if upnow and not was_up else jbuf-dt; was_up=upnow
	gun_t-=dt; said-=dt; clipcd-=dt; panic=maxf(0,panic-dt); aim=P.call("aim")
	var fire:bool=P.call("fire") and not hud.phone_open and (touch and hud.firing or not touch and (Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or P.call("aim"))) or hud.firing or hud.fire_tap
	hud.fire_tap=false
	if fire: shoot()
	if veh: 
		veh.drive(dt,Vector2(inp.x,inp.y),P.call("up"),P.call("dn"),P.call("nitro") and not hud.phone_open); veh.seat(pl,ch); ch.animate(dt)
		if absf(veh.speed)>7. and focus.y<3.: for x in npcs.duplicate(): if not x.dead and not x.fam and x.global_position.distance_to(focus+veh.global_basis.z*veh.hs.z*.5*signf(veh.speed))<veh.hs.x+1.3: x.die(veh.global_basis.z*veh.speed*.55+Vector3(0,6,0)); sfx("thud",-2.,randf_range(.9,1.1))
		engine_note(dt,inp.y,P.call("up") or P.call("dn"))
		beam.visible=world.night>.3 or world.dk>.6; beam.light_energy=7.; var vb:=veh.global_basis; beam.global_position=veh.global_position+vb.z*(veh.hs.z+.1)+Vector3(0,.75,0); beam.global_basis=Basis.looking_at((vb.z-vb.y*.13).normalized(),Vector3.UP)
	elif climb>=0. or in_deep(): swim(dt,inp,P.call("up") and not hud.phone_open,(P.call("dn") or hud.diving) and not hud.phone_open)
	else: walk(dt,inp,upnow,P.call("dn") or hud.running or inp.length()>1.05,fire)
	focus=veh.global_position if veh else pl.global_position
	police(dt); ambience(dt); crowd(dt); zones(dt); if race_i>=0: race_tick(dt)
	var wetnow:bool=world.weather in ["rain","storm"]
	if wetnow and not rainp.playing: rainp.play()
	if not wetnow and rainp.playing: rainp.stop()
func _process(dt:float)->void:
	if warming and not started: return # once he plays, the camera is his and nobody else's
	# the camera follows the smooth, in-between position on every drawn frame
	drawn=(veh if veh else pl).get_global_transform_interpolated().origin; place_cam(dt); perf(dt)
func shows(dt:float)->void:
	party=maxf(0.,party-dt); if show_t<=0.: return
	show_t-=dt; if randf()<dt*3.2:
		var a:=yaw+PI+randf_range(-.8,.8); var p:=focus+Vector3(sin(a),0,cos(a))*randf_range(45,80)+Vector3(0,randf_range(32,55),0); burst(p,Color.from_hsv(randf(),.75,1.),46,17.,.34,1.7,-5.); burst(p,Color(1,.95,.7),16,9.,.2,1.,-5.); sfx("firework",-6,randf_range(.85,1.2))
# the river has no end: after 12 km in one direction he goes on from 12 km on the other side, where the water looks just the same
func round_world()->void:
	var w:float=world.CELL*world.ROUND; var d:=Vector3.ZERO
	if absf(focus.x)>w*.5: d.x=-signf(focus.x)*w
	if absf(focus.z)>w*.5: d.z=-signf(focus.z)*w
	if d==Vector3.ZERO: return
	for q in ([veh] if veh else [])+[pl]+([son] if son and is_instance_valid(son) else [])+([heli] if heli else []): q.global_position+=d; q.reset_physics_interpolation()
	focus+=d; drawn+=d; cam.global_position+=d; world.isle_cell=Vector2i(999,999); world.isles_tick(focus)
var wk:=Vector3.ZERO
func wake(dt:float)->void: # tells the water where his boat is
	if not veh or veh.kind!="boat": return
	var on:=0. if veh.flying else clampf(veh.speed/(veh.most()*.45),0.,1.); wk=Vector3(lerpf(wk.x,on,1.-exp(-dt*2.5)),veh.hs.x,lerpf(wk.z,-veh.steer*.35*clampf(absf(veh.speed)/20.,0.,1.),1.-exp(-dt*1.5))); var f:Vector3=veh.global_basis.z; var o:Vector3=veh.global_position-f*veh.hs.z*.92
	world.water.set_shader_parameter("wk",wk); world.water.set_shader_parameter("wake",Vector4(o.x,o.z,f.x,f.z))
var dived:=false; var jbuf:=0.; var was_up:=false; var airt:=0.; var jumping:=false; var fell:=0.
var wade:=0.
# ---------- in the water ----------
var swimming:=false; var climb:=-1.; var climb_a:=Vector3.ZERO; var climb_b:=Vector3.ZERO; var stroke:=0.; var breath:=0.; var headin:=false; var divein:=false; var hop:=0.
# the ground under a place in the water
func bottom(p:Vector3,skip:=[])->float:
	var h:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3(0,1.,0),Vector3(p.x,Deep.BED-2.,p.z),1|4,[pl.get_rid()]+skip)); return h.position.y if h else Deep.BED
func in_deep()->bool: # too deep to stand?
	if climb>=0.: return true
	var p:=pl.global_position
	if not world.wet_at(p): swimming=false; return false
	var L:float=world.level(p); var g:=bottom(p); var was:=swimming
	swimming=(L-g>1.42 and L-p.y>(.95 if not was else .4)) or was and L-g>1.2
	if swimming and not was: # in he goes
		seated=false; jumping=false; stroke=0.; var k:=clampf(.7+absf(minf(pl.velocity.y,0.))*.09,.7,2.6); splash(p,k); vy=clampf(pl.velocity.y*.55,-13.,1.); ch.busy=0.; ch.land=0.; airt=0.; dived=false; divein=false; shake=maxf(shake,k*.05)
		if gun_i>=0: for g_ in guns: g_.visible=false
	elif was and not swimming: vy=-.4; airt=0.; fell=0.; if gun_i>=0: guns[gun_i].visible=true
	return swimming
func swim(dt:float,inp:Vector2,up:bool,down:bool)->void:
	if climb>=0.: climbing(dt); return
	var fw:=Vector3(-sin(yaw),0,-cos(yaw)); var rt:=Vector3(cos(yaw),0,-sin(yaw)); var mv:=fw*inp.y+rt*inp.x; if mv.length()>1.: mv=mv.normalized()
	var p:=pl.global_position; var L:float=world.level(p); var go:=mv.length(); var crawl:=clampf(Vector2(pl.velocity.x,pl.velocity.z).length()/2.2,0.,1.); var rest:=L-lerpf(1.5,1.2,crawl); var deep_:=rest-p.y
	var top:=deep_<.45 and not down; var sp:=lerpf(1.6,4.8,go) if top else lerpf(1.4,3.9,go); var want:=0.
	divein=(divein or down) and not top # he went down because he wanted to; whoever just fell in comes up by himself
	if top: want=clampf((rest-p.y)*7.,-2.4,2.4)
	elif not divein: want=2.6
	else: want=(-2.7 if down else (3. if up else clampf(sin(pitch)*inp.y*4.2,-2.6,2.6)+(.45 if go<.1 else .12)))
	if deep_<0. and vy<want and not top: want=minf(want,0.)
	vy=lerpf(vy,want,1.-exp(-dt*(6. if top and absf(vy)<4. else 3.2))); if p.y+vy*dt>rest+.05 and vy>0.: vy=(rest+.05-p.y)*4.
	var hv:=Vector3(pl.velocity.x,0,pl.velocity.z).lerp(mv*sp,1.-exp(-dt*2.6)); pl.velocity=hv+Vector3(0,vy,0); pl.move_and_slide(); var mo:=pl.global_position-p; var mx:=(hv.length()+absf(vy))*dt+.07; if mo.length()>mx: pl.global_position=p+mo.normalized()*mx # something that sinks beside him pushes him gently, not with a jerk
	vy=clampf(vy,pl.velocity.y-6.,pl.velocity.y+6.)
	if go>.1: pl.rotation.y=lerp_angle(pl.rotation.y,atan2(mv.x,mv.z),1.-exp(-dt*4.5))
	pl.rotation.x=0.; pl.rotation.z=0.; var v:=hv.length(); ch.spd=0.; ch.airv=0.; ch.land=0.; ch.sspd=v; ch.dip=0. if top else clampf(atan2(vy,maxf(v,.5)),-1.2,1.2); ch.pose=("crawl" if v>.7 else "tread") if top else ("dive" if v>.5 or absf(vy)>1. else "tread")
	ch.bank=Vector2.ZERO; if ch.gun: ch.gun.visible=false
	ch.animate(dt)
	if ch.stroked: # one arm goes in
		ch.stroked=false; if top: var q:=pl.global_position+pl.global_basis.z*.85+pl.global_basis.x*.3*ch.side_; burst(Vector3(q.x,L+.03,q.z),Color(.93,.99,1,.8),9,1.9,.03,.42); step_water(-13.)
	if top and v>1.2 and randf()<dt*9.: var q:=pl.global_position-pl.global_basis.z*.95; burst(Vector3(q.x,L+.02,q.z),Color(.93,.99,1,.7),7,1.7,.03,.4) # his feet
	stroke-=dt
	if stroke<=0.: stroke=.8; if top and v<=1.2: world.deep.ripple(Vector3(p.x,L+.03,p.z),.1)
	breath-=dt; if not top and breath<=0.: breath=randf_range(.5,1.1); world.deep.bubbles(pl.global_position+pl.global_basis.z*.7+Vector3(0,1.1,0),4)
	if deep_<.7 and (go>.35 and pl.is_on_wall() or up): climb_out(L,go>.1)
func step_water(db:float)->void: sfx("step_water%d"%(randi()%5),db,randf_range(.85,1.))
# a quay, a pier or a deck within reach: he pulls himself up
func climb_out(L:float,_push:bool)->void:
	var f:=pl.global_basis.z; var S_:=get_world_3d().direct_space_state; var p:=pl.global_position
	for r in [.75,1.05]:
		var h:=S_.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x,L+1.9,p.z)+f*r,Vector3(p.x,L-.3,p.z)+f*r,1|4,[pl.get_rid()]))
		if not h or h.normal.y<.7 or h.position.y<L+.05: continue
		var q:=PhysicsShapeQueryParameters3D.new(); var k:=CapsuleShape3D.new(); k.radius=.3; k.height=1.7; q.shape=k; q.collision_mask=1|4|64; q.transform.origin=h.position+Vector3(0,1.02,0)+f*.05
		if not S_.intersect_shape(q,1).is_empty(): continue
		climb=0.; hop=0.; climb_a=p; climb_b=h.position+f*.05+Vector3(0,.03,0); step_water(-6.); return
# he stands between the water and the railing: over it he goes, one hand on the top
func vault(mv:Vector3)->void:
	var p:=pl.global_position; var s_:float=world.shore(p); if s_<-1. or s_>1.5 or p.y<-1. or p.y>.6: return
	var d:=mv.normalized(); var S_:=get_world_3d().direct_space_state; if S_.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3(0,.6-p.y,0),p+Vector3(0,.6-p.y,0)+d*1.1,1)).is_empty(): return
	var to:=p+d*1.7; if world.shore(to)>-1. or not S_.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3(0,1.5-p.y,0),Vector3(to.x,1.5,to.z),1|4|64,[pl.get_rid()])).is_empty(): return
	var q:=PhysicsShapeQueryParameters3D.new(); var k:=CapsuleShape3D.new(); k.radius=.32; k.height=1.7; q.shape=k; q.collision_mask=1|4|64; q.transform.origin=Vector3(to.x,1.05,to.z); if not S_.intersect_shape(q,1).is_empty(): return
	climb=0.; hop=.75; climb_a=p; climb_b=Vector3(to.x,.03,to.z)
func climbing(dt:float)->void:
	climb+=dt/.8; var a:=smoothstep(0.,.7,climb); var b:=smoothstep(.45,1.,climb); pl.global_position=Vector3(lerpf(climb_a.x,climb_b.x,b),lerpf(climb_a.y,climb_b.y,a)+sin(PI*minf(climb,1.))*hop,lerpf(climb_a.z,climb_b.z,b)); pl.velocity=Vector3.ZERO; vy=0.; ch.spd=0.; ch.climb=climb; ch.pose="climb"; ch.animate(dt)
	if climb>=1.: climb=-1.; swimming=false; airt=0.; ch.pose="idle"; if gun_i>=0: guns[gun_i].visible=true
func splash(p:Vector3,k:float)->void: world.deep.splash(p,k)
# the car has gone under: he and his son come out of it by themselves
func swim_out()->void:
	var v:=veh; if not v: return
	leave(); var a_:Vector3=v.global_position+v.global_basis.x*(v.hs.x+.75); a_.y=maxf(world.level(a_)-1.9,bottom(a_)+.1); pl.global_position=a_; pl.reset_physics_interpolation(); vy=1.; swimming=true; ch.pose="tread"; divein=false
	if gun_i>=0: guns[gun_i].visible=false
	if son and is_instance_valid(son): son.global_position=v.global_position-v.global_basis.x*(v.hs.x+.75); son.global_position.y=pl.global_position.y+.5; son.swims=true; son.reset_physics_interpolation()
	hud.toast("%s has gone under"%v.label())
# the picture goes below the surface, or comes up again
func dipped(on:bool)->void:
	headin=on; amb.river.pitch_scale=.45 if on else 1.; if started: step_water(-9. if on else -7.)
func walk(dt:float,inp:Vector2,held:bool,run:bool,fire:bool)->void:
	if seated and (inp.length()>.25 or jbuf>0. or fire): seated=false; jbuf=0.; pl.global_position+=pl.global_basis.z*1.+Vector3(0,.35,0); pl.reset_physics_interpolation()
	if seated:
		pl.velocity=Vector3.ZERO; vy=0.; ch.spd=0.; ch.pose="throne"; if ch.gun: ch.gun.visible=false
		ch.animate(dt); return
	var fw:=Vector3(-sin(yaw),0,-cos(yaw)); var rt:=Vector3(cos(yaw),0,-sin(yaw)); var mv:=(fw*inp.y+rt*inp.x); if mv.length()>1.: mv=mv.normalized()
	var sp:=9.5 if run else 4.2; var fl:=pl.is_on_floor(); wade=clampf(world.level(pl.global_position)-pl.global_position.y,0.,1.3) if world.wet_at(pl.global_position) else 0.; sp=lerpf(sp,minf(sp,2.),clampf(wade/1.,0.,1.))
	if fl:
		if airt>.12 or jumping: # landing: knees give a little, and dust flies after a big drop
			var wetf:=wade>.1; sfx("splash" if wetf else "land",lerpf(-12.,-2.,clampf(-fell/14.,0.,1.)),randf_range(.95,1.05))
			var go:=Vector2(pl.velocity.x,pl.velocity.z).length()
			if fell<-15. and gun_i<0: # from high up: he rolls on if he is moving, and otherwise lands on one knee, fist on the ground
				ch.touchdown("roll" if go>2.5 or mv.length()>.3 else "kneel"); shake=.35; sfx("thud",-3.,.8)
				if wetf: burst(pl.global_position,Color(.8,.95,1,.8),16,8.,.09,.8)
				else: fx.puffs("dust",12,pl.global_position+Vector3(0,.15,0),.5,.55)
			else:
				ch.land=clampf(-fell/14.,.35,1.); if fell<-7.: fx.puffs("dust",6,pl.global_position+Vector3(0,.1,0),.3,.3)
		vy=-.4; airpose=0; airt=0.; jumping=false
	else:
		airt+=dt; fell=minf(vy,0.) if vy<fell else fell; if pl.is_on_ceiling() and vy>0.: vy=0.
		vy=maxf(vy-(5. if moon else 24.)*dt,-38. if not held else -6.)
	# one press is one jump. A press just before landing, or just after stepping off an edge, still counts
	if jbuf>0. and not jumping and (fl or airt<.12): vy=9.2; fl=false; jumping=true; jbuf=0.; airt=0.; fell=0.; ch.land=0.; sfx("jump",-7,randf_range(.96,1.05))
	var below:=99.
	var sea_b:=false
	if not fl and vy<-9.6: # how far is the ground, and what is he doing with his body on the way down
		var hg:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pl.global_position+Vector3(0,.4,0),pl.global_position-Vector3(0,60,0),1|4|32|256,[pl.get_rid()])); if hg: below=pl.global_position.y-hg.position.y; sea_b=hg.collider.collision_layer==256
	if not fl and vy<0. and below<-vy*dt and not sea_b: vy=-(below+.03)/dt # the last bit of a fast fall ends on the ground, not in it
	var diving:=not fl and vy<-9.6 and below>maxf(3.4,-vy*.42); if diving: dived=true
	if fl or vy>0.: dived=false
	if ch.busy>0.: mv=pl.global_basis.z*(.75 if ch.how=="roll" else 0.); sp=6.5; jbuf=0. # finishes the landing first
	if diving: sp=13.
	var hv:=Vector3(pl.velocity.x,0,pl.velocity.z).lerp(mv*sp,1-exp(-dt*(11. if fl else (1.6 if diving else 4.)))); var y1:=pl.global_position.y; pl.velocity=Vector3(hv.x,vy,hv.z); pl.move_and_slide()
	if pl.global_position.y<y1-.12: # squeezed between two cars he stays on the ground instead of being pressed into it
		var g:=pl.global_position; var hs_:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(g.x,y1+.6,g.z),g,1|32)); if hs_ and hs_.position.y>g.y+.06: pl.global_position.y=hs_.position.y
	if pl.is_on_wall() and fl and mv.length()>.1: # step up small ledges
		if not pl.test_move(pl.global_transform.translated(Vector3(0,.42,0)),mv*.35): pl.global_position+=Vector3(0,.42,0)+mv*.12
		else: vault(mv); if climb>=0.: return
	var armed:=gun_i>=0 and (fire or aim or gun_t>-1.2)
	if armed: pl.rotation.y=lerp_angle(pl.rotation.y,yaw+PI,1-exp(-dt*18.))
	elif mv.length()>.1: pl.rotation.y=lerp_angle(pl.rotation.y,atan2(mv.x,mv.z),1-exp(-dt*12.))
	pl.rotation.x=0; pl.rotation.z=0; ch.spd=hv.length() if fl else 0.; ch.airv=vy; ch.bank=Vector2(pl.global_basis.x.dot(hv),pl.global_basis.z.dot(hv))/13.; ch.aim_pitch=pitch if armed else -.5; ch.pose="aim" if armed else ("sky" if diving else "reach" if dived and not pl.is_on_floor() else "air" if not pl.is_on_floor() and (jumping or airt>.12) else ("talk" if said>0 else ("boss" if hv.length()<.2 and gun_i<0 else "idle"))); 
	if hud.phone_open and hud.ph.visible and pl.is_on_floor() and wade<.7: ch.pose="phone"
	if ch.gun: ch.gun.visible=ch.pose!="phone"
	var lv:=pl.global_basis.inverse()*hv; ch.mdir=Vector2(lv.x,lv.z).normalized() if hv.length()>.3 and armed else Vector2(0,1)
	ch.animate(dt)
	if ch.stepped: ch.stepped=false; if fl and hv.length()>.8: step(pl.global_position,true,1.,hv.length()>6.)
	if wade>.05 and hv.length()>1. and randf()<dt*7.: burst(Vector3(pl.global_position.x,world.level(pl.global_position),pl.global_position.z)+hv*.06,Color(.85,.96,1,.8),6,2.4,.05,.4)
	if pl.global_position.y<-20: teleport(Vector3(0,1,-86))
func place_cam(dt:float)->void:
	var t:=drawn+Vector3(0,1.62 if not veh else veh.hs.y*2.+.5,0); var t0:=t; var sp:=get_world_3d().direct_space_state; var B:=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch); var L:=dist
	if veh:
		if inp_idle()>1.1 or not started: var s:=signf(veh.speed) if absf(veh.speed)>2. else 0.; if s!=0.: yaw=lerp_angle(yaw,veh.get_global_transform_interpolated().basis.get_euler().y+PI,1-exp(-dt*2.2)); pitch=lerpf(pitch,-.17,1-exp(-dt*1.2))
		L+=absf(veh.speed)*.035
	elif not started: t+=-B.x*.75-Vector3(0,.25,0)
	else: 
		if world.inside>.3: L=minf(L,2.9)
		if hud.ph.visible: t+=B.x*.75; L=minf(L,2.5) # he stands beside the phone screen
		elif gun_i>=0 or aim: t+=B.x*.62; L=minf(L,1.7 if aim and gun_i==3 else (2.4 if aim else 3.6))
		else: t+=B.x*.25
	if t!=t0 and sp: # the wall beside him keeps the camera on his side of it
		var n_:=(t-t0).normalized(); var g:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(t0,t+n_*.3,1)); if g: t=t0+n_*maxf(0.,t0.distance_to(g.position)-.3)
	var sea_:float=world.level(t); var dv:bool=not veh and swimming and climb<0. and drawn.y+1.5<sea_-(.25 if headin else .55); if dv: t.y=minf(t.y,sea_-.5)
	var e:=t+B.z*L; var rq:=PhysicsRayQueryParameters3D.create(t,e,1); var h:Dictionary=sp.intersect_ray(rq) if sp else {}
	# a wall pulls the camera in at once, and it slides back out gently
	var want:=L if not h else maxf(.06,t.distance_to(h.position)-.35); arm_len=want if want<arm_len else lerpf(arm_len,want,1-exp(-dt*7.)); e=t+B.z*arm_len
	if dv: e.y=clampf(e.y,Deep.BED+.35,world.level(e)-.4) # with him under water
	else: e.y=maxf(e.y,.25 if not world.on_water(e) else world.level(e)+.32)
	if sp and e!=t+B.z*arm_len: var g:=sp.intersect_ray(PhysicsRayQueryParameters3D.create(t,e,1)); if g: e=t.lerp(g.position,.85)
	ch.visible=veh!=null or not started or e.distance_to(t0)>.62 # with a wall right behind him the camera looks past him
	shake=maxf(0,shake-dt*1.6); cam.global_position=e; cam.global_basis=B; cam.h_offset=randf_range(-1,1)*shake*.35; cam.v_offset=randf_range(-1,1)*shake*.35; var fv:=66.+(clampf(absf(veh.speed)*.14,0,18)+(7. if veh.nitro else 0.) if veh else 0.)-(22. if aim and gun_i==3 else 0.); cam.fov=lerpf(cam.fov,fv,1-exp(-dt*5.))
var idle_t:=0.; var last:=Vector2.ZERO
func inp_idle()->float:
	var n:=Vector2(yaw,pitch); return hud.look_idle if touch else (0. if Input.get_last_mouse_velocity().length()>60. else 2.)
func crowd(dt:float)->void:
	spawn_t-=dt; if spawn_t>0: return
	spawn_t=.25; var n:=0; for x in npcs.duplicate():
		if x.fixed or x.dead or x.follow: continue
		var d:float=x.global_position.distance_to(focus)
		if d>185: remove_npc(x)
		elif not x.cop: n+=1
	if not world.IN.grow(60.).has_point(Vector2(focus.x,focus.z)): return
	var mx:int=[9,17,28][tier]
	if n<mx and people_on and not frozen and focus.z>-60 and focus.y<60:
		for k in 6:
			var b:=Vector2i(clampi(floori((focus.x+280)/70.)+randi_range(-1,1),0,7),clampi(floori(focus.z/70.)+randi_range(-1,1),0,5)); var u:=randf()*209.; var x:=Npc.new(); x.blk=b; x.u=u; x.dir=1. if randf()<.5 else -1.
			add_child(x); x.on_block(); var d:=x.global_position.distance_to(focus); if (d<26 and started) or d<95. and started and not cam.is_position_behind(x.global_position) or d>170: x.queue_free(); continue
			x.reset_physics_interpolation()
			x.setup(self,CIV[randi()%CIV.size()]); npcs.append(x); break
func zones(dt:float)->void:
	zone=""; if not veh: 
		if world.lift_near(pl.global_position): zone="lift"
		elif not seated and world.seat_near(pl.global_position): zone="sit"
		for z in [["auction",Vector3(-105,0,105)],["chai",Vector3(21,0,17)],["chai",Vector3(-49,0,222)],["throne",Vector3(0,1.5,-131)],["throne",Vector3(0,2.2,1272)],["chai",Vector3(-21,0,1150)]]: if pl.global_position.distance_to(z[1])<(8. if z[0]=="auction" else 4.2): zone=z[0]
	for c in world.coins:
		if not c.visible: continue
		var d:float=c.global_position.distance_to(focus); if d<120: c.rotate_y(dt*2.6)
		if d<(3.5 if veh else 1.8): c.visible=false; money+=1.; sfx("coin"); hud.toast("+1 trillion"); get_tree().create_timer(60.).timeout.connect(func(): c.visible=true)
func perf(dt:float)->void:
	if test!="" and test!="warm" or hud.fixed_quality or not started or dt>.5: return
	slow=lerpf(slow,dt,.03); fps_low=fps_low+dt if slow>.0205 else maxf(0,fps_low-dt)
	if fps_low<2.5 or capped: return
	fps_low=-4.
	if tier>0: set_tier(tier-1) # fewer shadows and lights first, then no edge smoothing, and only then a slightly softer picture
	elif easy==0: easy=1; set_tier(0)
	elif slow>.024 and easy<3:
		if absf(slow-.0333)<.0009 and absf(slow_was-.0333)<.0009: capped=true; easy=1; sharp=1.; set_tier(0); return # the phone itself holds every game at 30 (battery saver): a softer picture would not help
		slow_was=slow; easy+=1; sharp=.84 if easy==2 else .7; set_tier(0)
func start()->void:
	if OS.has_feature("web"): JavaScriptBridge.eval("window.gameStarted&&window.gameStarted()")
	started=true; yaw=PI; pitch=-.1; dist=4.6; hud.toast("Welcome home, Sheru Bhai")
