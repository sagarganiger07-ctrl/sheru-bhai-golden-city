extends CanvasLayer
## Everything on screen: money, map, phone, touch controls.
var m; var root:Control; var ov:Control; var stick:=Vector2.ZERO; var firing:=false; var phone_open:=false; var look_idle:=9.; var fixed_quality:=false; var ph:Control; var pages:={}; var body:VBoxContainer; var ttl:Label; var tst:Label; var tst_t:=0.; var ln:Label; var ln_t:=0.; var bub:=[]; var bold:Font; var norm:Font; var tb:={}; var sid:=-1; var so:=Vector2.ZERO; var lid:=-1; var unt:=0.; var hint:Label; var start_p:Control; var auc:Control; var A:={}; var btn_ids:={}; var tier_b; var usebtn:Button; var ov_t:=0.; var stk:Control; var dial:Control; var tl:Control
const G:=Color("f0b73e"); const INK:=Color("20130a"); const CR:=Color("fff3d9")
func sb(c:Color,r:=14,bw:=0,bc:=G)->StyleBoxFlat:
	var s:=StyleBoxFlat.new(); s.bg_color=c; s.set_corner_radius_all(r); s.set_border_width_all(bw); s.border_color=bc; s.content_margin_left=14; s.content_margin_right=14; s.content_margin_top=6; s.content_margin_bottom=6; return s
func lab(t:String,sz:int,c:=CR,b:=false)->Label:
	var l:=Label.new(); l.text=t; l.add_theme_font_size_override("font_size",sz); l.add_theme_color_override("font_color",c); l.add_theme_font_override("font",bold if b else norm); l.mouse_filter=Control.MOUSE_FILTER_IGNORE; return l
func shad(l:Label)->Label: l.add_theme_color_override("font_shadow_color",Color(0,0,0,.75)); l.add_theme_constant_override("shadow_offset_x",0); l.add_theme_constant_override("shadow_offset_y",2); l.add_theme_constant_override("shadow_outline_size",6); return l
func btn(t:String,f:Callable,sz:=20,main:=false)->Button:
	var b:=Button.new(); b.text=t; b.focus_mode=Control.FOCUS_NONE; b.add_theme_font_override("font",bold); b.add_theme_font_size_override("font_size",sz); b.custom_minimum_size=Vector2(0,50)
	b.add_theme_stylebox_override("normal",sb(G if main else Color("3a2413"),14,0 if main else 2,Color("8a5f22"))); b.add_theme_stylebox_override("hover",sb(Color("ffd06a") if main else Color("52341b"),14,0 if main else 2)); b.add_theme_stylebox_override("pressed",sb(CR,14)); 
	for q in ["font_color","font_hover_color"]: b.add_theme_color_override(q,INK if main else CR)
	b.add_theme_color_override("font_pressed_color",INK); b.pressed.connect(func(): m.sfx("click",-6); f.call()); return b
func build(mm)->void:
	m=mm; bold=load("res://baloo-2-latin-800-normal.woff2"); norm=load("res://baloo-2-latin-500-normal.woff2"); root=Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(root)
	ov=Overlay.new(); ov.h=self; ov.set_anchors_preset(Control.PRESET_FULL_RECT); ov.mouse_filter=Control.MOUSE_FILTER_IGNORE; root.add_child(ov); ov.visible=false; stk=Stick.new(); stk.h=self; stk.mouse_filter=Control.MOUSE_FILTER_IGNORE; stk.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(stk); dial=Dial.new(); dial.h=self; dial.mouse_filter=Control.MOUSE_FILTER_IGNORE; dial.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); dial.offset_left=-68; dial.offset_right=68; dial.offset_top=-146; dial.offset_bottom=-10; root.add_child(dial); dial.visible=false
	tst=shad(lab("",26,CR,true)); tst.set_anchors_preset(Control.PRESET_CENTER_TOP); tst.offset_top=96; tst.grow_horizontal=2; tst.horizontal_alignment=1; root.add_child(tst)
	ln=shad(lab("",30,Color("ffd977"),true)); ln.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); ln.offset_top=-200; ln.grow_horizontal=2; ln.horizontal_alignment=1; root.add_child(ln)
	hint=shad(lab("",20)); hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); hint.offset_top=-56; hint.grow_horizontal=2; hint.horizontal_alignment=1; root.add_child(hint)
	for i in 5: var l:=lab("",25,INK,true); l.add_theme_stylebox_override("normal",sb(Color(1,.96,.87,.95),12)); l.visible=false; root.add_child(l); bub.append({"l":l,"n":null,"t":0.})
	touch_ui(); phone_ui(); auction_ui(); start_ui()
# ---------- start ----------
func start_ui()->void:
	start_p=Control.new(); start_p.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(start_p); var g:=TextureRect.new(); var gt:=GradientTexture2D.new(); var gr:=Gradient.new(); gr.set_color(0,Color(.07,.03,.01,.86)); gr.set_color(1,Color(.07,.03,.01,0)); gt.gradient=gr; gt.fill_to=Vector2(.62,0); g.texture=gt; g.set_anchors_preset(Control.PRESET_FULL_RECT); g.stretch_mode=TextureRect.STRETCH_SCALE; g.expand_mode=1; start_p.add_child(g)
	var v:=VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_CENTER_LEFT); v.offset_left=64; v.grow_vertical=2; v.add_theme_constant_override("separation",0); start_p.add_child(v)
	var a:=lab("Sheru Bhai's",58,CR,true); a.add_theme_constant_override("line_spacing",-20); v.add_child(a); var b:=lab("Golden City",92,G,true); v.add_child(b); var c:=lab("Every car flies. Everyone salutes.\nThe weather asks for your permission.",22,Color("ead9b8")); v.add_child(c); var s:=Control.new(); s.custom_minimum_size.y=22; v.add_child(s)
	var p:=btn("Loading...",press_play,34,true); p.custom_minimum_size=Vector2(240,76); p.size_flags_horizontal=0; v.add_child(p); start_p.set_meta("play",p)
	var k:=lab("WASD move, mouse look, E enter, F fly, P phone, Q guns, M dialogues" if not m.touch else "Left thumb moves, right side looks around",17,Color("c9b48c")); s=Control.new(); s.custom_minimum_size.y=10; v.add_child(s); v.add_child(k); k.set_meta("k",1)
# ---------- touch ----------
func touch_ui()->void:
	tl=Control.new(); tl.set_anchors_preset(Control.PRESET_FULL_RECT); tl.mouse_filter=Control.MOUSE_FILTER_IGNORE; root.add_child(tl); tl.visible=false
	for q in [["fire","fire",-150,-150,118],["up","jump",-290,-118,92],["dn","run",-268,-232,84],["use","car",-142,-282,92],["fly","fly",-262,-338,84],["gun","gun",-120,-396,78],["talk","talk",-212,-440,70],["gas","gas",-150,-172,122,150],["brk","brk",-296,-138,122,116],["nitro","nitro",-284,-250,92],["horn","horn",-216,-432,72],["lft","lft",28,-168,136],["rgt","rgt",196,-168,136],["vup","up",44,-292,104],["vdn","down",212,-292,104]]:
		var r:=Rbtn.new(); r.h=self; r.id=q[0]; r.icon=q[1]; r.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if q[2]<0 else Control.PRESET_BOTTOM_LEFT); r.offset_left=q[2]; r.offset_top=q[3]; r.offset_right=q[2]+q[4]; r.offset_bottom=q[3]+(q[5] if q.size()>5 else q[4]); r.mouse_filter=Control.MOUSE_FILTER_IGNORE; tl.add_child(r); tb[q[0]]=r
# the driving buttons press the same things as the keys on a laptop
const ACT:={"gas":"fw","brk":"bk","lft":"lf","rgt":"rt","vup":"up","vdn":"dn"}
# a thumb may slide from one of these to its neighbour without being lifted
const SLIDE:=[["lft","rgt","vup","vdn"],["gas","brk","nitro"]]
const DRIVE:=["gas","brk","lft","rgt","nitro","horn"]
var running:=false; var run_t:=0
func under(p:Vector2)->String:
	for k in tb: if tb[k].visible and tb[k].hit(p): return k
	return ""
func set_touch(on:bool)->void:
	stk_was=[Vector2(9,9),-9]; tl.visible=on and m.started
var wants:=false
# Play only starts a city that is ready. Pressed too early, it is remembered and the game starts by itself
func press_play()->void:
	if not m.ready_to_play: wants=true; start_p.get_meta("play").text="Starting..."; return
	if m.started: return
	start_p.queue_free(); ov.visible=true; tl.visible=m.touch; m.start()
func can_play()->void:
	start_p.get_meta("play").text="Play"
	if wants: press_play()
func _input(e:InputEvent)->void:
	if not m or not m.started: return
	if e is InputEventScreenTouch:
		if not m.touch: m.touch=true; tl.visible=true; Input.mouse_mode=0
		if e.pressed:
			if phone_open or auc.visible: return
			var k:=under(e.position); if k!="": btn_ids[e.index]=k; press(k,true); return
			if Rect2(ov.size.x-96,14,82,82).has_point(e.position): toggle_phone(); return
			if song_box().grow(8).has_point(e.position): m.flip_song(); return
			if e.position.x<ov.size.x*.42 and sid<0 and not m.veh: sid=e.index; so=e.position; stick=Vector2.ZERO
			elif lid<0: lid=e.index
		else:
			if btn_ids.has(e.index): press(btn_ids[e.index],false); btn_ids.erase(e.index)
			if e.index==sid: sid=-1; stick=Vector2.ZERO
			if e.index==lid: lid=-1
	elif e is InputEventMouseButton and e.pressed and e.button_index==1 and not m.touch and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED and not phone_open and song_box().has_point(e.position): m.flip_song(); get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag:
		if e.index==sid: var d:Vector2=(e.position-so)/78.; stick=d.limit_length(1.); stick.y=-stick.y
		elif btn_ids.get(e.index,"") in DRIVE or btn_ids.get(e.index,"") in ["vup","vdn"]:
			var a:String=btn_ids[e.index]; var b:=under(e.position)
			if b!="" and b!=a: for g in SLIDE: if a in g and b in g: press(a,false); btn_ids[e.index]=b; press(b,true); return
		elif e.index==lid or (btn_ids.get(e.index,"")=="fire"): m.look(e.relative*.0052); look_idle=0
var song_t:=0.
func song_box()->Rect2: return Rect2(ov.size.x-90,104 if m.touch else 130,68,60)
func press(k:String,on:bool)->void:
	tb[k].on=on; tb[k].queue_redraw()
	if k=="fire": firing=on; fire_tap=fire_tap or on; return
	if k=="dn" and m.swimming and not m.veh: diving=on; return # in the water the same button takes him down while it is held
	diving=diving and k!="dn"
	if k=="dn": # running: one tap switches it on, the next one off. Held down, he runs until it is let go
		if on: running=not running; run_t=Engine.get_physics_frames()
		elif running and Engine.get_physics_frames()-run_t>42: running=false
		tb.dn.on=running; return
	var a:String=ACT.get(k,k)
	if on: held.erase(a); pressed_at[a]=Engine.get_physics_frames(); Input.action_press(a)
	elif Engine.get_physics_frames()<=pressed_at.get(a,-9)+1: held[a]=true
	else: Input.action_release(a)
var diving:=false
var stk_was:=[Vector2(9,9),-9]; var held:={}; var pressed_at:={}; var fire_tap:=false
func _physics_process(_dt:float)->void:
	for k in held.keys(): if Engine.get_physics_frames()>pressed_at[k]+1: held.erase(k); Input.action_release(k)
# in and out of a vehicle: every finger starts afresh, and the buttons change
func vehicle(v)->void:
	for i in btn_ids: press(btn_ids[i],false)
	diving=false; btn_ids.clear(); sid=-1; lid=-1; stick=Vector2.ZERO; running=false; tb.dn.on=false; tb.dn.queue_redraw(); stk_was=[Vector2(9,9),-9]
	var f:Control=tb.fire; var at:=Vector2(-420,-206) if v else Vector2(-150,-150); f.offset_left=at.x; f.offset_top=at.y; f.offset_right=at.x+118; f.offset_bottom=at.y+118; dial.visible=v!=null; var dx:=0. if m.touch else -530.; dial.offset_left=dx-68; dial.offset_right=dx+68
	if v: toast(v.label())
func gun_label()->void:
	if m.gun_i>=0: toast(m.GUNS[m.gun_i][0])
	else: toast("Hands free")
func toast(t:String)->void: tst.text=t; tst_t=2.6; tst.modulate.a=1
func line(t:String)->void: ln.text=t; ln_t=4.
func untouch()->void: unt=1.
func bubble(n,t:String)->void:
	var b=bub[0]; for q in bub: if q.t<b.t: b=q
	b.n=n; b.t=4.; b.l.text=t; b.l.reset_size()
func _process(dt:float)->void:
	if not m or not m.started: return
	look_idle+=dt; unt=maxf(0,unt-dt*.7); tst_t-=dt; tst.modulate.a=clampf(tst_t*2.,0,1); ln_t-=dt; captions(dt); ln.modulate.a=clampf(ln_t*2.,0,1)
	for b in bub:
		b.t-=dt; var ok:bool=b.t>0 and is_instance_valid(b.n); if ok: var p:Vector3=b.n.get_global_transform_interpolated().origin+Vector3(0,2.45*b.n.c.sc,0); ok=not m.cam.is_position_behind(p); if ok: b.l.position=m.cam.unproject_position(p)-Vector2(b.l.size.x/2,b.l.size.y); b.l.modulate.a=clampf(b.t*3,0,1)
		b.l.visible=ok
	tb.fly.visible=m.veh!=null; tb.fire.visible=m.gun_i>=0; tb.gun.show_icon("gun" if m.gun_i<0 else "nogun"); var dr:bool=m.veh!=null; tb.up.visible=not dr; tb.dn.visible=not dr; for k in DRIVE: tb[k].visible=dr
	tb.vdn.visible=dr and m.veh.flying; tb.vup.visible=dr and (m.veh.flying or m.veh.kind=="heli")
	var sw:bool=m.swimming and not m.veh; tb.up.show_icon("swimup" if sw else "jump"); tb.dn.show_icon("dive" if sw else "run"); if not sw and diving: diving=false; tb.dn.on=running; tb.dn.queue_redraw()
	tb.fire.visible=tb.fire.visible and not sw; tb.gun.visible=not sw
	if m.veh: tb.fly.show_icon("land" if m.veh.flying else "fly")
	tb.use.show_icon("exit" if m.veh else (m.zone if m.zone!="" else "car"))
	tb.talk.visible=m.veh==null
	var near:=false; if not m.veh: for v in m.vehicles: if v.global_position.distance_to(m.focus)-v.hs.z*.6<5.2: near=true; break
	tb.use.visible=m.veh!=null or near or m.zone!=""; var h:=""
	if m.zone!="" and not m.veh: h={"auction":"join the auction","chai":"drink chai","throne":"sit on the throne","lift":"take the lift","sit":"sit down"}[m.zone]; h=h.capitalize().left(1)+h.substr(1) if m.touch else "E: "+h
	elif m.veh and not m.touch: h="W: go   Space: up   Shift: down   C: nitro   F: land   E: jump out" if m.veh.flying else "W: go   S: back   Space: brake   C: nitro   F: fly   E: get off" if m.veh.kind=="boat" else "W: gas   S: brake   C: nitro   F: fly   H: horn   E: get out"
	elif near and not m.touch: h="E: get in"
	elif sw and not m.touch: h="Space: up and out   Shift: dive"
	hint.text=h if not phone_open else ""; ov_t-=dt; if stick!=stk_was[0] or sid!=stk_was[1]: stk_was=[stick,sid]; stk.queue_redraw()
	if ov_t<=0.: ov_t=.066; ov.queue_redraw()
func captions(dt:float)->void:
	if cap.is_empty(): return
	cap_t+=dt; var n:=0; for q in cap: n+=q.length()
	var at:=cap_t/maxf(cap_len,.1)*n
	for q in cap:
		at-=q.length(); if at<0.: ln.text=q; ln_t=.6; return
	cap=[]
class Rbtn extends Control:
	func hit(p:Vector2)->bool:
		var q:=get_global_rect(); return q.grow(9.).has_point(p) if id=="gas" or id=="brk" else q.get_center().distance_to(p)<q.size.x*.56
	# foot pedals: rubber pads with ridges, the gas tall and the brake wide
	func pedal()->void:
		var tall:=id=="gas"; var q:=Rect2(Vector2(size.x*.12,3) if tall else Vector2(3,size.y*.12),Vector2(size.x*.76,size.y-6) if tall else Vector2(size.x-6,size.y*.76)); if on: q=q.grow(-4)
		var c:=Color(.94,.72,.24,.95) if on else Color(.13,.07,.03,.66); draw_style_box(h.sb(c,22,3,Color(.94,.72,.24,.95)),q); ink=h.INK if on else Color("fff3d6")
		var n:=6 if tall else 4
		for i in n: var y:=q.position.y+q.size.y*(i+1.)/(n+1.); draw_line(Vector2(q.position.x+q.size.x*.2,y),Vector2(q.end.x-q.size.x*.2,y),ink,6.,true)
	var h; var id:=""; var on:=false; var icon:=""; var ink:=Color.WHITE; var o:=Vector2.ZERO; var k:=1.
	func show_icon(n:String)->void:
		if n!=icon: icon=n; queue_redraw()
	# everything is drawn on a small board that runs from -1 to 1
	func V(a:Array)->PackedVector2Array:
		var p:=PackedVector2Array(); for i in range(0,a.size(),2): p.append(o+Vector2(a[i],a[i+1])*k)
		return p
	func L(a:Array,w:=.17)->void:
		var p:=V(a); draw_polyline(p,ink,w*k,true); for q in p: draw_circle(q,w*k*.5,ink,true,-1,true)
	func F(a:Array,c:=ink)->void:
		var p:=V(a); draw_colored_polygon(p,c); p.append(p[0]); draw_polyline(p,c,1.2,true)
	func O(x:float,y:float,r:float,c:=ink)->void: draw_circle(o+Vector2(x,y)*k,r*k,c,true,-1,true)
	func R(x:float,y:float,r:float,w:=.13,a:=0.,b:=TAU)->void: draw_arc(o+Vector2(x,y)*k,r*k,a,b,32,ink,w*k,true)
	func pistol()->void: F([-.95,-.42,.62,-.42,.62,-.56,.74,-.56,.74,-.42,.92,-.42,.92,-.02,.3,-.02,.12,.18,-.22,.18,-.34,.78,-.86,.78,-.68,.02,-.95,-.08]); F([-.14,.0,.12,.0,.02,.1,-.17,.1],back())
	func back()->Color: return Color(.94,.72,.24) if on else Color(.15,.09,.05)
	func car()->void: F([-.62,-.12,-.42,-.58,.42,-.58,.62,-.12,.84,.02,.84,.5,-.84,.5,-.84,.02]); F([-.42,-.14,-.3,-.42,.3,-.42,.42,-.14],back()); O(-.55,.18,.12,back()); O(.55,.18,.12,back()); F([-.76,.5,-.44,.5,-.44,.74,-.76,.74]); F([.44,.5,.76,.5,.76,.74,.44,.74])
	func plane()->void: F([0,-.98,.13,-.72,.13,-.26,.95,.24,.95,.42,.13,.16,.1,.58,.36,.8,.36,.94,0,.82,-.36,.94,-.36,.8,-.1,.58,-.13,.16,-.95,.42,-.95,.24,-.13,-.26,-.13,-.72])
	func _draw()->void:
		if id=="gas" or id=="brk": pedal(); return
		var r:=size.x/2; o=size/2; k=r*.56; ink=h.INK if on else Color("fff3d6"); draw_circle(o,r,Color(.94,.72,.24,.95) if on else Color(.13,.07,.03,.62),true,-1,true); draw_arc(o,r-2,0,TAU,48,Color(.94,.72,.24,.95),3,true)
		match icon:
			"jump": O(.12,-.84,.2); L([.06,-.48,-.04,.02],.3); L([.06,-.5,.5,-.72,.72,-1.02]); L([.02,-.46,-.42,-.34,-.62,-.66]); L([-.02,.06,.4,.12,.34,.5],.2); L([-.06,.06,-.3,.36,-.68,.42],.2); L([-.5,.92,.5,.92],.12)
			"run": O(.3,-.84,.2); L([.14,-.46,-.08,.06],.3); L([.12,-.46,.42,-.14,.76,-.3]); L([.08,-.48,-.38,-.48,-.56,-.12]); L([-.04,.08,.36,.3,.28,.86],.2); L([-.1,.08,-.3,.48,-.82,.5],.2)
			"dive": O(-.1,.62,.2); L([.12,.3,.5,-.3],.3); L([-.02,.42,-.5,.86],.18); L([.5,-.3,.66,-.92],.2); L([-1.,-.1,-.7,-.24,-.4,-.1,-.1,-.24],.13); L([-1.,-.46,-.7,-.6,-.4,-.46,-.1,-.6],.13)
			"swimup": O(-.42,-.12,.2); L([-.16,.12,.42,.22],.28); L([-.1,.02,.1,-.52,.52,-.34],.17); L([-.95,.6,-.62,.44,-.3,.6,.02,.44,.34,.6,.66,.44,.95,.58],.14); L([-.95,.92,-.62,.76,-.3,.92,.02,.76,.34,.92,.66,.76,.95,.9],.14)
			"fire": # a bullet
				draw_set_transform(o,.75,Vector2.ONE); var s:=o; o=Vector2.ZERO; F([-.36,-.12,-.32,-.5,-.18,-.84,0,-1.04,.18,-.84,.32,-.5,.36,-.12]); F([-.36,-.0,.36,-.0,.36,.72,-.36,.72]); F([-.44,.84,.44,.84,.44,1.,-.44,1.]); o=s; draw_set_transform(Vector2.ZERO)
			"gun": pistol()
			"nogun": pistol(); draw_line(o+Vector2(-.86,.98)*k,o+Vector2(.86,-.98)*k,back(),.34*k,true); L([-.86,.98,.86,-.98],.15)
			"talk": F([-.9,-.66,-.76,-.8,.76,-.8,.9,-.66,.9,.3,.76,.44,-.1,.44,-.5,.88,-.46,.44,-.76,.44,-.9,.3]); O(-.44,-.18,.13,back()); O(0,-.18,.13,back()); O(.44,-.18,.13,back())
			"up": L([0,.8,0,-.7],.24); L([-.58,-.16,0,-.76,.58,-.16],.24)
			"down": L([0,-.8,0,.7],.24); L([-.58,.16,0,.76,.58,.16],.24)
			"brake": R(0,0,.62,.15); R(0,0,.98,.13,-.7,.7); R(0,0,.98,.13,PI-.7,PI+.7); L([0,-.3,0,.08],.17); O(0,.34,.1)
			"fly": plane()
			"lft": F([-.78,0,.5,-.78,.5,.78])
			"rgt": F([.78,0,-.5,-.78,-.5,.78])
			"nitro": F([-.02,-1.,.34,-.5,.42,-.18,.62,-.4,.76,.2,.56,.7,.2,.94,-.2,.94,-.56,.7,-.76,.2,-.6,-.24,-.3,.02,-.24,-.5]); F([.0,-.06,.32,.4,.2,.74,-.2,.74,-.32,.4],back())
			"horn": F([-.9,-.2,-.46,-.2,.16,-.66,.16,.66,-.46,.2,-.9,.2]); R(.16,0,.42,.13,-.8,.8); R(.16,0,.76,.13,-.8,.8)
			"land": var s:=o; o+=Vector2(0,-.24)*k; k*=.78; plane(); k/=.78; o=s; L([-.8,.94,.8,.94],.14)
			"car": car()
			"exit": L([.1,-.86,-.72,-.86,-.72,.86,.1,.86],.17); L([-.26,0,.86,0],.19); L([.46,-.42,.9,0,.46,.42],.19)
			"sit": L([-.44,-.9,-.44,.14],.24); L([-.44,.16,.46,.16],.26); L([-.44,.16,-.44,.88],.15); L([.48,.16,.48,.88],.15)
			"lift": L([-.72,-.9,.72,-.9,.72,.9,-.72,.9,-.72,-.9],.13); F([0,-.62,.36,-.12,-.36,-.12]); F([0,.62,.36,.12,-.36,.12])
			"chai": F([-.66,-.22,.42,-.22,.32,.6,.14,.76,-.38,.76,-.56,.6]); R(.46,.14,.24,.13,-1.4,1.7); L([-.36,-.48,-.24,-.68,-.36,-.92],.1); L([.06,-.48,.18,-.68,.06,-.92],.1)
			"auction": O(.0,-.3,.6); L([0,.2,0,.96],.24); draw_arc(o+Vector2(0,-.3)*k,.42*k,0,TAU,32,back(),.07*k,true); F([-.08,-.56,.08,-.56,.08,-.04,-.08,-.04],back())
			"throne": F([-.9,-.5,-.44,-.08,0,-.78,.44,-.08,.9,-.5,.72,.5,-.72,.5]); F([-.72,.62,.72,.62,.72,.8,-.72,.8]); O(-.9,-.56,.11); O(0,-.86,.12); O(.9,-.56,.11)
class Overlay extends Control:
	var h
	func T(p:Vector2,t:String,s:int,c:Color,al:=0)->void:
		var w:float=h.bold.get_string_size(t,0,-1,s).x; var q:=p-Vector2(w*al/2.,0); draw_string_outline(h.bold,q,t,0,-1,s,8,Color(.08,.04,.01,.8)); draw_string(h.bold,q,t,0,-1,s,c)
	func star(c:Vector2,r:float,col:Color)->void:
		var p:=PackedVector2Array(); for i in 10: var a:=-PI/2+i*PI/5; p.append(c+Vector2(cos(a),sin(a))*(r if i%2==0 else r*.45))
		draw_colored_polygon(p,col)
	func _draw()->void:
		var m=h.m; var W:=size.x; var H:=size.y
		# map
		var R:=84.; var c:=Vector2(24+R,22+R); var sc:=.62; var f:=Vector2(m.focus.x,m.focus.z); draw_circle(c,R+5,h.G); draw_circle(c,R,Color("2a7f96")); var w=m.world; var green:=Color("35502c"); var dsc:=PackedVector2Array(); for i in 40: dsc.append(Vector2.from_angle(TAU*i/40.)*R)
		var lands:=[]; for r in [w.IN,w.LAND[0],w.LAND[1]]: var e_:Vector2=r.end; var b_:Vector2=r.position; lands.append(PackedVector2Array([b_,Vector2(e_.x,b_.y),e_,Vector2(b_.x,e_.y)]))
		var i2:=PackedVector2Array(); for i in 32: var q:=TAU*i/32.; i2.append(w.C2+Vector2.from_angle(q)*w.isle2_r(q))
		lands.append(i2); for k in w.isle_at: var o=w.isle_at[k]; if o[0]!="ship": var ir:=30. if o[0]!="hill" else 85.; var pc:=PackedVector2Array(); for i in 12: pc.append(Vector2(o[1].position.x,o[1].position.z)+Vector2.from_angle(TAU*i/12.)*ir); lands.append(pc)
		for i in lands.size():
			var pg:PackedVector2Array=lands[i]; for j in pg.size(): pg[j]=(pg[j]-f)*sc
			for part in Geometry2D.intersect_polygons(pg,dsc):
				for j in part.size(): part[j]+=c
				if part.size()>2 and not Geometry2D.triangulate_polygon(part).is_empty(): draw_colored_polygon(part,green if i<4 else Color("8f9a55"))
		for q in [[Vector2(0,464),Vector2(0,522)],[Vector2(-304,210),Vector2(-362,210)],[Vector2(0,520),Vector2(0,632)]]: seg(c,R,(q[0]-f)*sc,(q[1]-f)*sc,Color("d9cdb2"),7)
		seg(c,R,(Vector2(0,632)-f)*sc,(Vector2(0,1240)-f)*sc,Color("b9ad92"),9)
		for i in 9: seg(c,R,(Vector2(-280+70*i,0)-f)*sc,(Vector2(-280+70*i,420)-f)*sc,Color("d9cdb2"),6)
		for i in 7: seg(c,R,(Vector2(-280,70*i)-f)*sc,(Vector2(280,70*i)-f)*sc,Color("d9cdb2"),6)
		seg(c,R,(Vector2(450,-200)-f)*sc,(Vector2(450,430)-f)*sc,Color("8c8c92"),13); seg(c,R,(Vector2(0,-60)-f)*sc,Vector2(0,0)*sc-f*sc,Color("d9cdb2"),6)
		for q in [[Vector2(0,-122),h.G,9],[Vector2(105,105),Color("4a7cff"),6],[Vector2(-105,105),Color("ff5a7a"),6],[Vector2(405,110),Color.WHITE,6],[Vector2(21,14),Color("ff9a3c"),5],[Vector2(0,1262),h.G,8]]: var p:Vector2=(q[0]-f)*sc; p=p.limit_length(R-6); draw_circle(c+p,q[2]+1.5,Color(0,0,0,.5)); draw_circle(c+p,q[2],q[1])
		for x in m.npcs: if x.cop and not x.dead and m.stars>0: var p:Vector2=(Vector2(x.global_position.x,x.global_position.z)-f)*sc; if p.length()<R: draw_circle(c+p,3.5,Color("ff3b30") if int(Time.get_ticks_msec()/220)%2 else Color("3b6bff"))
		if m.race_i>=0 and m.race.size()>m.race_i: var p:Vector2=(Vector2(m.race[m.race_i].global_position.x,m.race[m.race_i].global_position.z)-f)*sc; draw_circle(c+p.limit_length(R-6),7,Color("ffe680"))
		var a:float=-(m.veh.rotation.y if m.veh else m.pl.rotation.y); var pt:=PackedVector2Array(); for q in [Vector2(0,11),Vector2(8,-8),Vector2(0,-4),Vector2(-8,-8)]: pt.append(c+q.rotated(a))
		draw_colored_polygon(pt,Color.WHITE); 
		var hr:float=fposmod(m.world.hour,24.); T(Vector2(c.x,c.y+R+30),"%02d:%02d"%[int(hr),int(fmod(hr,1.)*60)],20,h.CR,1)
		if not w.IN.grow(90.).has_point(f): # far from home: how far it is
			var km:float=Vector2(0,-60).distance_to(f)/1000.; T(Vector2(c.x,c.y+R+52),"Home %.1f km"%km,17,h.G,1)
		for v in m.vehicles: if v.kind=="boat" and v!=m.veh: var p:Vector2=(Vector2(v.global_position.x,v.global_position.z)-f)*sc; if p.length()<R-4.: draw_circle(c+p,4.5,Color(0,0,0,.5)); draw_circle(c+p,3.4,Color.WHITE)
		# money and stars
		T(Vector2(W-112,50),"$%.3f trillion"%m.money,30,h.G,2)
		for i in 5: star(Vector2(W-128-i*34,82),14,Color("ffcf3f") if i<m.stars else Color(0,0,0,.35))
		# phone button
		var pr:=Rect2(W-90,18,68,76); draw_style_box(h.sb(Color("20130a"),16,3),pr); draw_style_box(h.sb(h.G,8),Rect2(W-79,31,46,44)); draw_circle(Vector2(W-56,85),3,h.G)
		if m.touch: # small pictures of the apps: sun, cloud, car, music
			for q in [[-68,42,"e8892a"],[-46,42,"3f7fc4"],[-68,64,"a3262c"],[-46,64,"3c8a4a"]]: draw_style_box(h.sb(Color(q[2]),5),Rect2(W+q[0]-7,q[1]-7,16,16))
			draw_circle(Vector2(W-67,43),4,Color("ffe9a8")); draw_circle(Vector2(W-48,45),3,Color.WHITE); draw_circle(Vector2(W-43,44),4,Color.WHITE); draw_rect(Rect2(W-72,63,11,4),Color.WHITE); draw_rect(Rect2(W-70,60,7,3),Color.WHITE); draw_circle(Vector2(W-47,68),2.5,Color.WHITE); draw_line(Vector2(W-45,68),Vector2(W-45,60),Color.WHITE,1.6); draw_line(Vector2(W-45,60),Vector2(W-41,62),Color.WHITE,1.6)
		else: T(Vector2(W-56,59),"P",24,h.INK,1); T(Vector2(W-56,116),"PHONE",18,h.CR,1)
		var sb_:Rect2=h.song_box(); var on:bool=m.song_on; draw_style_box(h.sb(h.G if on else Color("20130a"),16,3),sb_); var ic:Color=h.INK if on else h.CR; var sc_:=sb_.get_center(); draw_circle(sc_+Vector2(-10,13),7,ic,true,-1,true); draw_circle(sc_+Vector2(12,8),7,ic,true,-1,true); draw_line(sc_+Vector2(-5,13),sc_+Vector2(-5,-16),ic,3.5,true); draw_line(sc_+Vector2(17,8),sc_+Vector2(17,-20),ic,3.5,true); draw_line(sc_+Vector2(-6,-14),sc_+Vector2(18,-19),ic,8,true)
		if not on: draw_line(sc_+Vector2(-22,20),sc_+Vector2(24,-22),h.INK,7,true); draw_line(sc_+Vector2(-22,20),sc_+Vector2(24,-22),h.G,3.5,true)
		if not m.touch: T(Vector2(W-56,sb_.end.y+20),"M: PLAY",16,h.CR,1)
		if h.unt>0: T(Vector2(W/2,178),"Bullets can't touch Sheru Bhai",22,Color(1,.85,.45,h.unt),1)
		if m.gun_i>=0: var q:=Vector2(W/2,H/2); for d in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]: draw_line(q+d*6,q+d*15,Color(0,0,0,.6),5); draw_line(q+d*6,q+d*15,Color.WHITE,2.5)
		if m.gun_i>=0 and not m.touch: T(Vector2(W-24,H-28),m.GUNS[m.gun_i][0],24,h.CR,2)
		if m.race_i>=0: T(Vector2(W/2,60),"Ring %d of 12   %.1f s"%[m.race_i+1,m.race_t],26,h.G,1)
	func seg(c:Vector2,R:float,a:Vector2,b:Vector2,col:Color,w:float)->void:
		var d:=b-a; var L:=d.length(); if L<.1: return
		d/=L; var t:=-a.dot(d); var q:=a+d*t; var k:=R*R-q.length_squared(); if k<=0: return
		k=sqrt(k); var t0:=maxf(0,t-k); var t1:=minf(L,t+k); if t1>t0: draw_line(c+a+d*t0,c+a+d*t1,col,w)
# the round speed dial: needle, numbers, and the height while flying
class Dial extends Control:
	var h; var n:=0
	func _process(_d:float)->void:
		n+=1; if visible and n%2==0: queue_redraw()
	func _draw()->void:
		var v=h.m.veh; if not v: return
		var o:=size/2; var r:=size.x/2; var kmh:float=absf(v.speed)*3.6; var mx:float=ceilf(v.most()*1.4*3.6/80.)*80.; var A:=PI*.75; var S:=PI*1.5; var f:=clampf(kmh/mx,0.,1.); var hot:=Color("ff8a2a") if not v.nitro else Color("58b0ff")
		draw_circle(o,r,Color(.08,.04,.02,.72),true,-1,true); draw_arc(o,r-2,0,TAU,56,h.G,3,true); draw_arc(o,r-13,A,A+S,40,Color(1,1,1,.16),8,true)
		if f>.005: draw_arc(o,r-13,A,A+S*f,40,hot,8,true)
		for i in 9: var d:=Vector2.from_angle(A+S*i/8.); draw_line(o+d*(r-20),o+d*(r-(30 if i%2==0 else 26)),h.CR,2.5,true)
		var e:=Vector2.from_angle(A+S*f); draw_line(o+e*30,o+e*(r-17),Color("ff4a30"),5,true); draw_circle(o+e*(r-17),2.5,Color("ff4a30"),true,-1,true)
		var t:=str(int(kmh)); var w:float=h.bold.get_string_size(t,0,-1,36).x; draw_string(h.bold,o+Vector2(-w/2,12),t,0,-1,36,h.CR); w=h.bold.get_string_size("km/h",0,-1,16).x; draw_string(h.bold,o+Vector2(-w/2,r-20),"km/h",0,-1,16,h.G)
		if v.flying: t="%d m high"%int(h.m.focus.y); draw_string_outline(h.bold,Vector2(size.x+12,o.y+8),t,0,-1,24,8,Color(.08,.04,.01,.8)); draw_string(h.bold,Vector2(size.x+12,o.y+8),t,0,-1,24,h.CR)
class Stick extends Control:
	var h
	func _draw()->void:
		if not h.m.touch or not h.m.started or h.m.veh: return
		var H:=size.y; var o:Vector2=h.so if h.sid>=0 else Vector2(150,H-140); draw_circle(o,78,Color(.13,.07,.03,.4)); draw_arc(o,78,0,TAU,48,Color(.94,.72,.24,.8),3,true); draw_circle(o+Vector2(h.stick.x,-h.stick.y)*60,32,Color(.94,.72,.24,.92))
# ---------- phone ----------
func phone_ui()->void:
	ph=Control.new(); ph.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(ph); ph.visible=false; var dim:=ColorRect.new(); dim.color=Color(.05,.02,0,.45); dim.set_anchors_preset(Control.PRESET_FULL_RECT); dim.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: toggle_phone()); ph.add_child(dim)
	var p:=PanelContainer.new(); p.add_theme_stylebox_override("panel",sb(Color("20130a"),34,5)); p.set_anchors_preset(Control.PRESET_CENTER_RIGHT); p.offset_left=-470; p.offset_right=-40; p.offset_top=-335; p.offset_bottom=335; ph.add_child(p)
	var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",8); p.add_child(v); var top:=HBoxContainer.new(); v.add_child(top); ttl=lab("Sheru Phone",28,G,true); ttl.size_flags_horizontal=3; top.add_child(ttl); var hb:=btn("Home",func(): page("home"),17); hb.custom_minimum_size=Vector2(76,44); top.add_child(hb); var x:=btn("Close",toggle_phone,17); x.custom_minimum_size=Vector2(76,44); top.add_child(x)
	var s:=ScrollContainer.new(); s.size_flags_vertical=3; s.horizontal_scroll_mode=0; v.add_child(s); body=VBoxContainer.new(); body.size_flags_horizontal=3; body.add_theme_constant_override("separation",8); s.add_child(body)
func toggle_phone()->void:
	if auc.visible: auc.visible=false; phone_open=false; return
	phone_open=not phone_open; ph.visible=phone_open
	if phone_open:
		Input.mouse_mode=0; page("home"); stick=Vector2.ZERO; sid=-1; firing=false
		if not m.veh: was_yaw=Vector2(m.yaw,m.pitch); m.yaw=m.pl.rotation.y-.35; m.pitch=-.04
	elif was_yaw!=Vector2.INF: m.yaw=was_yaw.x; m.pitch=was_yaw.y
	if not phone_open: was_yaw=Vector2.INF
var was_yaw:=Vector2.INF
func grid(items:Array,cols:=2,h:=62)->void:
	var g:=GridContainer.new(); g.columns=cols; g.add_theme_constant_override("h_separation",8); g.add_theme_constant_override("v_separation",8); body.add_child(g)
	for i in items: var b:=btn(i[0],i[1],19,i.size()>2 and i[2]); b.size_flags_horizontal=3; b.custom_minimum_size.y=h; b.clip_text=true; g.add_child(b)
func page(n:String)->void:
	for c in body.get_children(): body.remove_child(c); c.queue_free()
	ttl.text={"home":"Sheru Phone","sky":"Time and sky","weather":"Weather","garage":"Garage","guns":"Golden guns","map":"Go to","music":"Sound","boats":"Boats","chat":"Chat","bank":"Bank","police":"Police","set":"Picture","city":"City control","lift":"Lift"}[n]; var w=m.world; var done:=func(): toggle_phone()
	match n:
		"home": grid([["Time",page.bind("sky"),true],["Weather",page.bind("weather"),true],["Garage",page.bind("garage"),true],["Boats",page.bind("boats"),true],["Chat",page.bind("chat"),true],["Guns",page.bind("guns"),true],["City control",page.bind("city"),true],["Go to",page.bind("map"),true],["Sky race",func(): toggle_phone(); m.start_race(),true],["Sound",page.bind("music"),true],["Bank",page.bind("bank")],["Police",page.bind("police")],["Picture",page.bind("set")]],2,84)
		"sky":
			body.add_child(lab("Slide to move the sun.",18)); var sl:=HSlider.new(); sl.min_value=0; sl.max_value=23.9; sl.step=.1; sl.value=fposmod(w.hour,24.); sl.custom_minimum_size.y=54; sl.focus_mode=Control.FOCUS_NONE; sl.value_changed.connect(func(x): w.hour=fposmod(w.hour,24.); w.hour_to=x); body.add_child(sl); var T:=func(h:float): w.hour=fposmod(w.hour,24.); w.hour_to=h if h>=w.hour-12. and h<=w.hour+12. else (h+24. if h<w.hour else h-24.); toast({6.7:"Good morning",12.:"Noon",17.6:"Golden evening",23.:"Night"}[h])
			grid([["Morning",T.bind(6.7),true],["Noon",T.bind(12.),true],["Evening",T.bind(17.6),true],["Night",T.bind(23.),true]],2,100); grid([["Time runs: "+("on" if w.auto_time else "stopped"),func(): w.auto_time=not w.auto_time; page("sky")]],1)
		"weather":
			body.add_child(lab("Tap once. The clouds obey.",18)); var a:=[]; for q in [["Sunny","clear"],["Cloudy","cloudy"],["Rain","rain"],["Thunderstorm","storm"],["Fog","fog"],["Snow","snow"],["Rain of gold","gold"]]: a.append([q[0],func(): w.set_weather(q[1]); page("weather"),w.weather==q[1]])
			grid(a,2,88)
		"garage":
			body.add_child(lab("Pick one. It arrives in front of you.",18)); var a:=[]; for k in Vehicle.D: if k!="police" and Vehicle.D[k][1]!="boat": a.append([Vehicle.D[k][0]+"\n%d km/h"%int(Vehicle.D[k][3 if Vehicle.D[k][1] in ["car","bike"] else 4]*3.6),func(): toggle_phone(); m.summon(k)])
			grid(a,2,74); grid([["Solid gold: "+Vehicle.D.hyper[0],func(): toggle_phone(); m.summon("hyper",true),true],["Solid gold: "+Vehicle.D.sportbike[0],func(): toggle_phone(); m.summon("sportbike",true),true]],1,58)
		"boats":
			body.add_child(lab("Pick one. It comes to the nearest water,\nand you stand at the wheel.",18)); var a:=[]; for k in Vehicle.D: if Vehicle.D[k][1]=="boat": a.append([Vehicle.D[k][0]+"\n%d km/h"%int(Vehicle.D[k][3]*3.6),func(): toggle_phone(); m.call_boat(k),true])
			grid(a,2,96)
		"chat": chat_page()
		"guns":
			var a:=[["Hands free",func(): m.select_gun(-1); toggle_phone()]]; for i in m.GUNS.size(): a.append([m.GUNS[i][0],func(): m.select_gun(i); toggle_phone(),m.gun_i==i])
			grid(a,1,60)
		"lift":
			var R_=w.here; var D=w.towers[R_.t] if R_ and R_.t>=0 else null; if D==null: toggle_phone(); return
			var a:=[]; for q in [["Ground floor",D.g],["Sky home",D.f],["Roof",D.r]]: if q[1]!=null: a.append([q[0],func(): toggle_phone(); m.teleport(q[1]); m.pl.rotation.y=D.ry; m.yaw=D.ry+PI; m.pitch=-.1,true])
			body.add_child(lab("Where to, Sheru Bhai?",20)); grid(a,1,86)
		"city":
			body.add_child(lab("The whole city listens to this phone.",18)); var on:=func(b:bool)->String: return "on" if b else "off"
			grid([["Traffic: "+on.call(m.traffic_on),func(): m.traffic_on=not m.traffic_on; page("city"),m.traffic_on],["People: "+on.call(m.people_on),func(): m.people(not m.people_on); page("city"),m.people_on],
			["City lights: "+("on" if w.lights_on else "auto"),func(): w.lights_on=not w.lights_on; page("city"),w.lights_on],["Police: "+("day off" if m.police_off else "on duty"),func(): m.police_off=not m.police_off; m.clear_wanted(); page("city"),m.police_off],
			["Fireworks",func(): m.show_t=14.; toggle_phone()],["Everybody dance",func(): m.party=14.; toggle_phone()],["Freeze all: "+on.call(m.frozen),func(): m.frozen=not m.frozen; page("city"),m.frozen],["Slow motion: "+on.call(m.slowmo),func(): m.slowmo=not m.slowmo; Engine.time_scale=.35 if m.slowmo else 1.; page("city"),m.slowmo],
			["Moon jump: "+on.call(m.moon),func(): m.moon=not m.moon; page("city"),m.moon],["River: "+["blue","gold","wild"][int(w.gold_river)],func(): w.gold_river=fposmod(w.gold_river+1.,3.); w.water.set_shader_parameter("gold",.85 if w.gold_river==1. else 0.); w.water.set_shader_parameter("wild",1. if w.gold_river==2. else 0.); page("city")]],2,84)
		"map":
			var a:=[]; for q in [["Mansion",Vector3(0,.8,-98)],["Throne room",Vector3(0,.8,-120)],["Dining hall",Vector3(-15,.8,-120)],["Home cinema",Vector3(16,.8,-121)],["Sheru's bedroom",Vector3(-22.5,5.6,-118.5)],["Family home",w.family_home],["Sky home",w.sky_home],["River walk",Vector3(-120,.3,456)],["City centre",Vector3(9,.2,62)],["Airport",Vector3(394,.2,115)],["Golden Auction",Vector3(-105,.4,107)],["Jungle Police",Vector3(105,.2,128)],["Jungle Gang",Vector3(35,.2,188)],["Chai stall",Vector3(21,.2,18.5)],["River bridge",Vector3(0,.5,458)],["Ram Setu",Vector3(0,.3,622)],["Golden Island",m.ISLAND],["Island palace",Vector3(0,1.5,1256)],["Boat pier",Vector3(158,.3,1172)],["Rooftop helipad",Vector3(17,11.2,-122)]]: a.append([q[0],func(): toggle_phone(); m.teleport(q[1])])
			grid(a,2,72)
		"music": grid([["GDP and Dhamaka: "+("playing" if m.song_on else "play"),flip_music,true],["Game sounds: "+["full","soft","off"][m.loud],func(): m.set_loud((m.loud+1)%3); page("music"),true],["Animals talk: "+["often","sometimes","never"][m.chatty],func(): m.set_chatty((m.chatty+1)%3); page("music"),true],["GDP dialogue",func(): m.voice.stop(); m.say("gdp")],["Dhamaka dialogue",func(): m.voice.stop(); m.say("jalwa")],["Naam to suna hoga",func(): m.voice.stop(); m.say("voice1")],["Mahaul garm",func(): m.voice.stop(); m.say("voice2")],["With his son",func(): m.voice.stop(); m.say("son")]],1,56)
		"bank": body.add_child(lab("$%.3f trillion"%m.money,40,G,true)); body.add_child(lab("10x richer than the second richest.",18)); grid([["Ask the bank for more",func(): m.money+=99; m.sfx("coin"); page("bank"),true],["Buy the bank",func(): m.money+=999; m.sfx("win"); toast("The bank now belongs to Sheru Bhai"); page("bank")]],1,72)
		"police": body.add_child(lab("Wanted level: %d"%m.stars,28,CR,true)); body.add_child(lab("Officers knocked out: %d"%m.kills,18)); grid([["Close my case",func(): m.clear_wanted(); toast("Case closed"); page("police"),true],["Call the police for fun",func(): toggle_phone(); m.crime(6,m.focus)]],1,72)
		"set":
			body.add_child(lab("Clearest looks best. Smooth is for older phones.",18)); var a:=[]; var i:=0; for q in ["Smooth","Clear","Clearest"]: var k:=i; a.append([q,func(): fixed_quality=true; m.sharp=1.; m.easy=0; m.set_tier(k); page("set"),m.tier==k]); i+=1
			grid(a,1,72)
# everything that was said, the newest at the bottom, and short messages he can send
var chat_at:=0
func chat_page()->void:
	var sc:ScrollContainer=body.get_parent(); var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",7); body.add_child(v); chat_at=m.chat.size()
	if m.chat.is_empty(): v.add_child(lab("No messages yet. Send the first one.",18))
	for q in m.chat.slice(-40):
		var mine:bool=q[0]=="Sheru Bhai"; var row:=HBoxContainer.new(); row.alignment=BoxContainer.ALIGNMENT_END if mine else BoxContainer.ALIGNMENT_BEGIN; v.add_child(row)
		var p:=PanelContainer.new(); p.add_theme_stylebox_override("panel",sb(G if mine else Color("3a2413"),14)); p.mouse_filter=Control.MOUSE_FILTER_PASS; row.add_child(p); var w:=VBoxContainer.new(); w.add_theme_constant_override("separation",-4); w.mouse_filter=Control.MOUSE_FILTER_PASS; p.add_child(w)
		w.add_child(lab(q[0]+"  "+q[2],14,INK if mine else G,true)); var t:=lab(q[1],18,INK if mine else CR); t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x=minf(290.,norm.get_string_size(q[1],0,-1,18).x+4.); w.add_child(t)
	body.add_child(lab("Send:",18,G,true)); var a:=[]; for i in m.ASK.size(): a.append([m.ASK[i][0],m.send.bind(i),true])
	grid(a,2,56); await get_tree().process_frame; await get_tree().process_frame; if is_instance_valid(sc): sc.scroll_vertical=100000
func new_chat()->void:
	if ph and phone_open and ph.visible and ttl.text=="Chat": page("chat")
# words on the screen while somebody speaks, one part after the other
var cap:=[]; var cap_len:=0.; var cap_t:=0.
func caption(a:Array,sec:float)->void:
	cap=a; cap_len=sec; cap_t=0.
	if a.is_empty(): ln_t=0.; ln.text=""
func flip_music()->void:
	m.flip_song(); page("music")
func tier_label()->void: pass
# ---------- auction, chai, throne ----------
func auction_ui()->void:
	auc=PanelContainer.new(); auc.add_theme_stylebox_override("panel",sb(Color("4a0b10"),26,5)); auc.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); auc.offset_left=-330; auc.offset_right=330; auc.offset_top=-310; auc.offset_bottom=-30; root.add_child(auc); auc.visible=false; var v:=VBoxContainer.new(); auc.add_child(v)
	A.t=lab("",28,G,true); A.d=lab("",20); A.d.autowrap_mode=2; A.d.size_flags_vertical=3; v.add_child(A.t); v.add_child(A.d); var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",10); v.add_child(h); A.b=btn("Raise paddle: 1 arab",bid,24,true); A.b.size_flags_horizontal=3; A.b.custom_minimum_size.y=70; h.add_child(A.b); var x:=btn("Leave",func(): auc.visible=false; phone_open=false,20); x.custom_minimum_size=Vector2(120,70); h.add_child(x)
func activity(z:String)->void:
	match z:
		"chai": m.sfx("coin"); m.said=3.; m.money-=.000001; line("Trillions in the bank, but the chai is always from the street.")
		"throne": var far:bool=m.focus.z>600.; m.pl.global_position=Vector3(0,1.58,-134.1) if not far else Vector3(0,2.17,1273.47); m.pl.rotation.y=PI if far else 0.; m.seated=true; m.pl.reset_physics_interpolation(); m.said=0; m.yaw=0. if far else PI; line("The King is seated.")
		"auction":
			A.item=["hyper","classic","fighter","sportbike","royal","heli"][randi()%6]; A.r=0; A.t.text="Lot: solid gold "+Vehicle.D[A.item][0]; A.d.text="The elephant opens at 10 crore. The room looks at Sheru Bhai."; A.b.text="Raise paddle: 1 arab"; auc.visible=true; phone_open=true; Input.mouse_mode=0
func bid()->void:
	A.r+=1; m.sfx("whoosh")
	if A.r==1: A.d.text="Silence. Then the crocodile whispers: \"1 arab and ten rupees...\""; A.b.text="Double it"
	elif A.r==2: A.d.text="The crocodile faints. The peacock tries 5 arab with shaking feathers."; A.b.text="Ek trillion. Final."
	else: auc.visible=false; phone_open=false; m.sfx("win"); m.money-=1.; m.teleport(Vector3(-105,.3,131)); m.summon(A.item,true); toast("Sold to Sheru Bhai! It's parked outside.")
