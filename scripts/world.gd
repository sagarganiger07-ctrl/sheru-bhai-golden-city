extends Node3D
## Builds the whole city from the Blender models.
var m; var mats:={}; var noise; var ground:ShaderMaterial; var water:ShaderMaterial; var tower:ShaderMaterial; var shop:ShaderMaterial; var sky:ShaderMaterial
var sun:DirectionalLight3D; var env:Environment; var body:StaticBody3D; var fill:OmniLight3D
var inside:=0.; var hour:=16.6; var hour_to:=16.6; var auto_time:=false; var sky_was:={}; var packs:={}; var weather:="clear"; var cl:=.42; var dk:=0.; var wet:=0.; var snow:=0.; var fogd:=.0009; var flash:=0.
var rain:CPUParticles3D; var snowp:CPUParticles3D; var night:=0.; var specials:={}; var coins:=[]; var sky_t:=0.; var lod:=true
func sm(n:String,t:String)->ShaderMaterial:
	var s:=ShaderMaterial.new(); s.shader=load("res://shaders/%s.gdshader"%n); s.set_shader_parameter("noise",noise)
	if n in ["ground","tower"]: s.set_shader_parameter("detail",load("res://detail.png"))
	if n=="shop": s.set_shader_parameter("signs",load("res://signs.png"))
	return s
func material(n:String)->Material:
	n=n.get_slice(".",0)
	if mats.has(n): return mats[n]
	if n=="skin" or n=="fused" or n=="fusedleaf": var f:=sm(n,""); f.resource_name=n; mats[n]=f; return f
	var s:=StandardMaterial3D.new(); s.resource_name=n
	var P:={"marble":["ddd3c0",.3,0],"cream":["dcc9a6",.75,0],"gold":["f5a21c",.28,.72],"glassw":["141d28",.05,.3],"roof":["7e3c26",.85,0],"dark":["17171b",.55,0],"red":["8c0f16",.8,0],"wood":["5a351c",.7,0],"stone":["7f7a70",.95,0],"white":["f2f2f0",.5,0],"leaf":["2f5a1c",.9,0],"trunk":["66503a",.95,0],"blue":["1b3a86",.5,0],"flower":["d8306a",.8,0],"floor":["d9cdb8",.08,0],"green":["1a4d29",.7,0],"water":["2a8a98",.04,0],"wall":["e4d5b8",.8,0],"glass":["0b1016",.04,.4],"chrome":["d8dade",.12,1],"seat":["6b3b20",.7,0],"paint":["f4f0e6",.16,.15]}
	if P.has(n): s.albedo_color=Color(P[n][0]); s.roughness=P[n][1]; s.metallic=P[n][2]
	if n=="leaf": s.cull_mode=BaseMaterial3D.CULL_DISABLED
	if n=="skin": s.vertex_color_use_as_albedo=true; s.roughness=.72; s.rim_enabled=true; s.rim=.35; s.rim_tint=.6
	var E:={"glow":["ffdca0",1.6],"light":["fff4d8",2.2],"tail":["ff1c10",1.6],"blue_":["2040ff",2.]}
	if n=="skin": pass
	elif E.has(n): s.albedo_color=Color(E[n][0]); s.emission_enabled=true; s.emission=Color(E[n][0]); s.emission_energy_multiplier=E[n][1]
	mats[n]=s; return s
func clear_glass()->Material:
	if not mats.has("!!clear"):
		var g:=StandardMaterial3D.new(); g.albedo_color=Color(.55,.68,.76,.2); g.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; g.roughness=.05; g.metallic_specular=.8; mats["!!clear"]=g
	return mats["!!clear"]
func dress(n:Node)->void:
	if n is MeshInstance3D and n.mesh: dress_mesh(n.mesh)
	for c in n.get_children(): dress(c)
func dress_mesh(me:Mesh)->void:
	for i in me.get_surface_count():
		var o=me.surface_get_material(i)
		if o is BaseMaterial3D and o.albedo_texture:
			var f_:=ShaderMaterial.new(); f_.shader=load("res://shaders/photo.gdshader"); f_.set_shader_parameter("tex",o.albedo_texture); f_.set_shader_parameter("cloth",load("res://cloth.png")); me.surface_set_material(i,f_); continue
		if o and not o is ShaderMaterial and o.resource_name!="" and not mats.has("!"+o.resource_name): me.surface_set_material(i,material(o.resource_name))
func scene(n:String)->Node3D:
	# every model stays in memory: loading one again in the middle of the game is what made it freeze
	if not packs.has(n): packs[n]=load("res://models/%s.glb"%n)
	var s:Node3D=packs[n].instantiate(); dress(s)
	var lb:=100. if n in ["sheru","cub"] or n.begins_with("w_") else 2.5
	for q in s.find_children("*","GeometryInstance3D",true,false): q.lod_bias=lb
	return s
func mesh_of(n:String)->Mesh:
	var s=scene(n); var r=s.find_children("*","MeshInstance3D",true,false)[0].mesh; s.free(); return r
func put(n:String,p:Vector3,ry:=0.,solid:=true)->Node3D:
	var s=scene("w_"+n); add_child(s); s.position=p; s.rotation.y=ry
	if solid: solids(n,p,ry)
	return s
var cols:={}
func solids(n:String,p:Vector3,ry:=0.,sc:=Vector3.ONE)->void:
	if not cols.has(n): cols[n]=JSON.parse_string(FileAccess.get_file_as_string("res://models/w_%s.json"%n))
	var T:=Transform3D(Basis(Vector3.UP,ry),p)
	for c in cols[n]: box(T*(Vector3(c[0],c[1],c[2])*sc),Vector3(c[3],c[4],c[5])*sc,ry+deg_to_rad(c[6]),deg_to_rad(c[7]) if c.size()>7 else 0.)
func box(p:Vector3,s:Vector3,ry:=0.,tilt:=0.,to:Node=null)->void:
	var c:=CollisionShape3D.new(); var b:=BoxShape3D.new(); b.size=s; c.shape=b; c.position=p; c.basis=Basis(Vector3.UP,ry)*Basis(Vector3.RIGHT,tilt); (to if to else body).add_child(c)
# ---------- rooms: every building is hollow, and the furniture is put in the ones near Sheru ----------
var rooms:=[]; var pools:={}; var here=null; var room_t:=0.; var towers:=[]; var boats:=[]
func burnt(glass:bool)->Material:
	var k:="!burnt%d"%int(glass); if mats.has(k): return mats[k]
	var s:=StandardMaterial3D.new(); s.albedo_color=Color(.018,.017,.016) if glass else Color(.05,.045,.042); s.roughness=1.; s.metallic=0. if glass else .15; s.albedo_texture=noise if not glass else null
	if not glass: s.albedo_color=Color(.13,.11,.1); s.uv1_triplanar=true; s.uv1_scale=Vector3.ONE*.7
	mats[k]=s; return s
func room(kind:String,p:Vector3,ry:float,half:Vector3,mid:=Vector3.ZERO,tw:=-1)->int:
	rooms.append({"k":kind,"x":Transform3D(Basis(Vector3.UP,ry),p),"h":half,"c":mid,"n":null,"t":tw,"who":null}); return rooms.size()-1
func gap(r:Dictionary,p:Vector3)->float:
	var q:Vector3=(r.x.affine_inverse()*p-r.c).abs()-r.h; return Vector3(maxf(q.x,0),maxf(q.y,0),maxf(q.z,0)).length()
func furnish(r:Dictionary)->void:
	if r.n: return
	var L:Array=pools.get_or_add(r.k,[]); var n:Node3D
	if L.size(): n=L.pop_back()
	else:
		n=scene("w_in_"+r.k); var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://models/w_in_%s.json"%r.k)); var hi:=StaticBody3D.new(); var lo:=StaticBody3D.new(); hi.collision_layer=1; lo.collision_layer=32
		for c in d.cols: box(Vector3(c[0],c[1],c[2]),Vector3(c[3],c[4],c[5]),deg_to_rad(c[6]),deg_to_rad(c[7]) if c.size()>7 else 0.,hi if c[4]>1.9 or c.size()>7 else lo)
		n.add_child(hi); n.add_child(lo); n.set_meta("d",d); n.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
		for q in n.find_children("*","MeshInstance3D",true,false): q.cast_shadow=0
	add_child(n); n.global_transform=r.x; r.n=n; var se:Array=n.get_meta("d").seats
	if se.size()>1 and m.hud and not r.k.begins_with("wing"): r.who=m.resident(r,se[-1])
func clear_room(r:Dictionary)->void:
	if not r.n: return
	remove_child(r.n); pools[r.k].append(r.n); r.n=null
	if r.who and is_instance_valid(r.who): m.remove_npc(r.who)
	r.who=null
func rooms_tick(dt:float,p:Vector3)->void:
	here=null
	for r in rooms: if r.n and gap(r,p+Vector3(0,.6,0))<.01: here=r; break
	room_t-=dt; if room_t>0.: return
	room_t=.12; var best=null; var bd:=30.
	for r in rooms:
		var d:=gap(r,p)
		if r.n:
			if d>40.: clear_room(r)
		elif d<bd: bd=d; best=r
	if best: furnish(best)
var family_home:Vector3:
	get:
		for r in rooms: if r.k=="house": return r.x*Vector3(0,.4,6.3)
		return Vector3(0,.8,-120)
var sky_home:Vector3:
	get:
		var b=null; for d in towers: if d.f!=null and (b==null or d.f.y>b.y): b=d.f
		return b if b!=null else Vector3(0,.8,-120)
func seat_near(p:Vector3):
	if not here: return null
	var q:Vector3=here.x.affine_inverse()*p; var L:Array=here.n.get_meta("d").seats
	for i in L.size() - (1 if here.who else 0): var s:Array=L[i]; if Vector2(q.x-s[0],q.z-s[2]).length()<1.55 and absf(q.y-s[1]+.5)<.8: return here.x*Transform3D(Basis(Vector3.UP,deg_to_rad(s[3])),Vector3(s[0],s[1]-.52,s[2]))
	return null
func lift_near(p:Vector3)->bool:
	if not here or here.t<0: return false
	var q:Vector3=here.x.affine_inverse()*p
	for s in here.n.get_meta("d").lifts: if Vector2(q.x-s[0],q.z-s[2]).length()<1.7: return true
	return false
func open_ground(p:Vector3)->bool:
	for r in rooms: if gap(r,p)<1.2: return false
	return p.z>-20. or absf(p.x)>34.
func indoors(p:Vector3)->bool: return here!=null or absf(p.x)<11. and p.z>-136. and p.z<-110. and p.y<12.5
# a tower stands on its own ground floor; one floor higher up is a real flat
func tower_at(t:int,p:Vector3,ry:float,s:Vector3)->void:
	var F:Array=[[18.8,18.8],[19.6,19.6],[19.4,19.4],[22.6,18.6],[22.6,17.2]][t]; solids("b%d"%t,p,ry); var B:=Basis(Vector3.UP,ry); var b0:=4.72; var up:=p+Vector3(0,b0,0); var i:=towers.size(); room("b%d"%t,p,ry,Vector3(F[0]/2.,2.2,F[1]/2.),Vector3(0,2.2,0),i)
	if not cols.has("t%d"%t): cols["t%d"%t]=JSON.parse_string(FileAccess.get_file_as_string("res://models/w_t%d.json"%t))
	var C:Array=cols["t%d"%t]; var h:float=C[0][4]*s.y; var fy:=-1.
	if t==2: if 5.*s.y>3.75: fy=10.*s.y+.25
	elif t<4: fy=3.4*floorf(h*.55/3.4)+.02; if fy<3. or fy+4.5>h: fy=-1.
	for k in C.size():
		var c:Array=C[k]
		if k==0 and fy>0.:
			var hx:float=c[3]/2.; var hz:float=c[5]/2.
			box(up+Vector3(0,fy/2.,0),Vector3(c[3],fy,c[5]),ry); box(up+Vector3(0,(fy+3.3+h)/2.,0),Vector3(c[3],h-fy-3.3,c[5]),ry)
			for q in [[Vector3(hx-.2,0,0),Vector3(.4,3.3,c[5])],[Vector3(.2-hx,0,0),Vector3(.4,3.3,c[5])],[Vector3(0,0,hz-.2),Vector3(c[3],3.3,.4)],[Vector3(0,0,.2-hz),Vector3(c[3],3.3,.4)]]: box(up+Vector3(0,fy+1.65,0)+B*q[0],q[1],ry)
		else: box(up+B*(Vector3(c[0],c[1]*s.y,c[2])),Vector3(c[3],c[4]*s.y,c[5]),ry)
	var ro:Vector3=[Vector3(7.6,h+.2,0),Vector3(0,-1,0),Vector3(3,h-.35,3),Vector3(5,h+.1,0),Vector3(6,h+.1,0)][t]; var D:={"g":p+B*Vector3(-4.,.1,-F[1]/2.+2.4),"f":null,"r":up+B*ro if ro.y>0. else null,"ry":ry}
	if fy>0.: D.f=up+Vector3(0,fy+.1,0)+B*Vector3(-4.2,0,-3.6); room("flat",up+Vector3(0,fy,0),ry,Vector3(6,1.6,6),Vector3(0,1.6,0),i)
	towers.append(D)
# trunks and lamp posts are solid for Sheru and for everything he drives (layer 64), the leaves only for things that fly into them (layer 128)
var trunks:StaticBody3D; var crowns:StaticBody3D
func posts(xf:Array,r:float,h:float,cy:float,cr:float)->void:
	if not trunks: trunks=StaticBody3D.new(); trunks.collision_layer=64; trunks.collision_mask=0; add_child(trunks); crowns=StaticBody3D.new(); crowns.collision_layer=128; crowns.collision_mask=0; add_child(crowns)
	var sh:={}
	for x in xf:
		var s:float=snappedf(x.basis.y.length(),.1)
		if not sh.has(s):
			var a:=CylinderShape3D.new(); a.radius=r*s; a.height=h*s; var b:SphereShape3D=null
			if cr>0.: b=SphereShape3D.new(); b.radius=cr*s
			sh[s]=[a,b]
		var c:=CollisionShape3D.new(); c.shape=sh[s][0]; c.position=x.origin+Vector3(0,h*s*.5,0); trunks.add_child(c)
		if cr>0.: c=CollisionShape3D.new(); c.shape=sh[s][1]; c.position=x.origin+Vector3(0,cy*s,0); crowns.add_child(c)
func scatter(n:String,xf:Array,colors:=[],shadow:=true,vis:=0.)->void:
	# split in regions so the phone only draws what it can see
	var me:=mesh_of("w_"+n); var reg:={}
	if n=="tree" or n=="bush":
		if not mats.has("!!leafy"): mats["!!leafy"]=sm("leaf","")
		for s in me.get_surface_count():
			var o=me.surface_get_material(s)
			if o and o.resource_name=="leaf": me.surface_set_material(s,mats["!!leafy"])
	for i in xf.size(): var k:=Vector2i(floori((xf[i].origin.x+20)/140.),floori(xf[i].origin.z/140.)); reg.get_or_add(k,[]).append(i)
	for k in reg:
		var mm:=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_colors=colors.size()>0; mm.mesh=me; mm.instance_count=reg[k].size(); var j:=0
		for i in reg[k]:
			mm.set_instance_transform(j,xf[i]); 
			if colors.size()>0: mm.set_instance_color(j,colors[i])
			j+=1
		var mi:=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if vis>0: mi.visibility_range_end=vis
		# straight walls must stay straight: buildings are never simplified, plants only a little
		mi.lod_bias=2.5 if n in ["tree","bush","palm","lamp"] else 100.
		mi.set_meta("kind",n); add_child(mi); pieces.append(mi)
# how far away small things are still drawn, for the three picture qualities; far plants are also made of fewer pieces
var pieces:=[]
const FAR:={"bush":[190.,240.,0.],"lamp":[260.,340.,420.],"palm":[360.,480.,0.]}
func detail(t:int)->void:
	for q in pieces:
		var k:String=q.get_meta("kind"); if FAR.has(k): q.visibility_range_end=FAR[k][t]
		if k in ["tree","bush","palm","lamp"]: q.lod_bias=[.9,1.5,2.5][t]
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,mt:Material)->void:
	var st:=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nn:=(c-a).cross(b-a).normalized()
	for v in [a,b,c,a,c,d]: st.set_normal(nn); st.set_uv(Vector2(v.x,v.z)); st.add_vertex(v)
	st.generate_tangents(); var mi:=MeshInstance3D.new(); mi.mesh=st.commit(); mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
func flat(x0,z0,x1,z1,y,mt)->void: quad(Vector3(x0,y,z0),Vector3(x1,y,z0),Vector3(x1,y,z1),Vector3(x0,y,z1),mt)
const IN:=Rect2(-304,-232,820,696) # island
const RW:=58.
const WL:=-.75
func river_side()->void:
	var L:=[]; var a:=IN.position; var e:=IN.end
	for i in 82: for z in [a.y+.6,e.y-.6]: var x:=a.x+5+i*10; if not (z>0 and absf(x)<11.): L.append(Transform3D(Basis(),Vector3(x,0,z)))
	for i in 69: for x in [a.x+.6,e.x-.6]: var z:=a.y+5+i*10; if not (x<0 and absf(z-210)<11.): L.append(Transform3D(Basis(Vector3.UP,PI/2),Vector3(x,0,z)))
	scatter("rail",L,[],false,190.); var W:=e.x-a.x
	box(Vector3(105.+1.,.5,a.y+.6),Vector3(W,1.,.2)); box(Vector3((a.x-8.)/2.,.5,e.y-.6),Vector3(-8.-a.x,1.,.2)); box(Vector3((e.x+8.)/2.,.5,e.y-.6),Vector3(e.x-8.,1.,.2)); box(Vector3(e.x-.6,.5,(a.y+e.y)/2.),Vector3(.2,1.,e.y-a.y)); box(Vector3(a.x+.6,.5,(a.y+202.)/2.),Vector3(.2,1.,202.-a.y)); box(Vector3(a.x+.6,.5,(e.y+218.)/2.),Vector3(.2,1.,e.y-218.))
	for i in 9: var b:=scene("w_boat"); add_child(b); b.scale=Vector3.ONE*1.5; b.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; boats.append([b,i/9.,1. if i%3 else -1.])
var ripple:=0.; var gold_river:=0.
func boats_tick(dt:float)->void:
	var r:=IN.grow(RW*.5); var P:=2.*(r.size.x+r.size.y); ripple+=dt
	for b in boats:
		b[1]=fposmod(b[1]+dt*b[2]*4.5/P,1.); var p:=loop_at(r,b[1]*P); var q:=loop_at(r,fposmod(b[1]*P+b[2]*9.,P)); b[0].position=Vector3(p.x,WL-.02+sin(ripple*1.3+b[1]*40.)*.07,p.y); b[0].rotation=Vector3(sin(ripple*1.1+b[1]*9.)*.03,atan2(q.x-p.x,q.y-p.y),sin(ripple*.9+b[1]*20.)*.04)
func loop_at(r:Rect2,s:float)->Vector2:
	if s<r.size.x: return r.position+Vector2(s,0)
	s-=r.size.x
	if s<r.size.y: return Vector2(r.end.x,r.position.y+s)
	s-=r.size.y
	if s<r.size.x: return r.end-Vector2(s,0)
	return Vector2(r.position.x,r.end.y-(s-r.size.x))
func on_water(p:Vector3)->bool:
	var q:=Vector2(p.x,p.z); return not IN.has_point(q) and IN.grow(RW).has_point(q)
func build(mm)->void:
	m=mm; noise=load("res://noise.png"); body=StaticBody3D.new(); body.collision_layer=1; add_child(body)
	ground=sm("ground",""); water=sm("water",""); tower=sm("tower",""); shop=sm("shop",""); mats["wall_t"]=tower; mats["shop"]=shop; mats["clear"]=clear_glass()
	sky_setup()
	# --- land and the river that surrounds the city
	var I:=IN; var O:=I.grow(RW); var F:=Rect2(-1300,-1300,2800,2700)
	flat(I.position.x,I.position.y,I.end.x,I.end.y,0.,ground); flat(O.position.x-5,O.position.y-5,O.end.x+5,O.end.y+5,WL,water); river_side()
	flat(F.position.x,F.position.y,F.end.x,O.position.y,0,ground); flat(F.position.x,O.end.y,F.end.x,F.end.y,0,ground); flat(F.position.x,O.position.y,O.position.x,O.end.y,0,ground); flat(O.end.x,O.position.y,F.end.x,O.end.y,0,ground)
	var st:=material("stone")
	for r in [[I,1.],[O,-1.]]:
		var a:Vector2=r[0].position; var b:Vector2=r[0].end; var s:float=r[1]*3.
		var A:=[Vector3(a.x,0,a.y),Vector3(b.x,0,a.y),Vector3(b.x,0,b.y),Vector3(a.x,0,b.y)]; var B:=[Vector3(a.x-s,-1.9,a.y-s),Vector3(b.x+s,-1.9,a.y-s),Vector3(b.x+s,-1.9,b.y+s),Vector3(a.x-s,-1.9,b.y+s)]
		for i in 4: var k:=(i+1)%4; quad(A[k],A[i],B[i],B[k],st)
	box(Vector3(I.get_center().x,-5,I.get_center().y),Vector3(I.size.x,10,I.size.y))
	for r in [Rect2(F.position.x,F.position.y,F.size.x,O.position.y-F.position.y),Rect2(F.position.x,O.end.y,F.size.x,F.end.y-O.end.y),Rect2(F.position.x,O.position.y,O.position.x-F.position.x,O.size.y),Rect2(O.end.x,O.position.y,F.end.x-O.end.x,O.size.y)]: box(Vector3(r.get_center().x,-5,r.get_center().y),Vector3(r.size.x,10,r.size.y))
	box(Vector3(O.get_center().x,WL-5.,O.get_center().y),Vector3(O.size.x,10,O.size.y)) # Sheru walks on water
	put("bridge",Vector3(0,0,493)); put("bridge",Vector3(-333,0,210),PI/2)
	box(Vector3(0,-.5,493),Vector3(16,1.02,74)); box(Vector3(-333,-.5,210),Vector3(74,1.02,16))
	flat(-7.4,462,7.4,524,.03,ground2()); flat(-364,202.6,-302,217.4,.03,ground2())
	# --- mansion
	put("mansion",Vector3(0,0,-122)); put("gate",Vector3(0,0,-24)); put("fountain",Vector3(0,0,-62))
	var wx:=[]
	for i in 7: for s in [1,-1]: wx.append(Transform3D(Basis(Vector3.UP,0. if s>0 else PI),Vector3(s*(13.5+i*10),0,-24)))
	for i in 15: for s in [1,-1]: wx.append(Transform3D(Basis(Vector3.UP,PI/2),Vector3(s*80,0,-31-i*10.6)))
	for i in 16: wx.append(Transform3D(Basis(),Vector3(-75+i*10,0,-190)))
	scatter("wall",wx); 
	for x in wx: solids("wall",x.origin,x.basis.get_euler().y)
	# --- city blocks
	var R:=RandomNumberGenerator.new(); R.seed=77; var bs:=[[],[],[],[],[]]; var hs:=[]; var tw:=[[],[],[],[],[],[]]; var tc:=[[],[],[],[],[],[]]; var palms:=[]; var trees:=[]; var bushes:=[]; var lamps:=[]
	var pal:=[Color("efe2c6"),Color("d9b77a"),Color("f4f1ea"),Color("c9a266"),Color("b9c4cc"),Color("e8cf9a"),Color("8f7a5c")]
	specials={Vector2i(5,1):"police",Vector2i(2,1):"auction",Vector2i(4,2):"hangout",Vector2i(3,0):"park",Vector2i(4,0):"park"}
	for i in 8: for j in 6:
		var c:=Vector3(-245+70*i,0,35+70*j); var k:=Vector2i(i,j); var ck:=Vector2(i-4,j); var hh:=fposmod((ck.x+7.)*.3819+(ck.y+3.)*.6457+(ck.x+7.)*(ck.y+3.)*.1731,1.)
		if specials.has(k) or hh>.86:
			var s:String=specials.get(k,"park")
			if s!="park":
				put(s,c+Vector3(0,0,4 if s!="hangout" else 0))
				if s=="police": room(s,c+Vector3(0,0,4),0.,Vector3(13,2.2,7),Vector3(0,2.2,0))
				elif s=="hangout": room(s,c,0.,Vector3(9,2.2,4),Vector3(0,2.2,-4))
			else:
				put("statue",c); 
				for q in 14: var a:=R.randf()*TAU; var r:=R.randf_range(14,21); trees.append(xf(c+Vector3(cos(a)*r,0,sin(a)*r),R.randf()*TAU,R.randf_range(.8,1.35)))
			for q in 6: bushes.append(xf(c+Vector3(-20+q*8,0,22),0,1.2)); bushes.append(xf(c+Vector3(-20+q*8,0,-22),0,1.2))
			continue
		var tall:=clampf(1.25-c.distance_to(Vector3(0,0,180))/420.,.55,1.25)
		for sx in [-1,1]: for sz in [-1,1]:
			var p:=c+Vector3(sx*13.2,0,sz*13.2)
			if R.randf()<.12: for q in 4: trees.append(xf(p+Vector3(R.randf_range(-8,8),0,R.randf_range(-8,8)),R.randf()*TAU,R.randf_range(.7,1.1)))
			else:
				var t:=R.randi_range(0,5); if tall<.75 and R.randf()<.6: t=[3,5][R.randi()%2]
				var ry:=0. if sz>0 else PI; var s:=Vector3(1,R.randf_range(.75,1.2)*tall if t!=5 else 1.,1); var col_:Color=pal[R.randi()%pal.size()]
				if t==5: hs.append(Transform3D(Basis(Vector3.UP,ry),p)); solids("house",p,ry); room("house",p,ry,Vector3(9.8,3.3,7.8),Vector3(0,3.3,0))
				else: bs[t].append(Transform3D(Basis(Vector3.UP,ry),p)); tw[t].append(Transform3D(Basis(Vector3.UP,ry).scaled(s),p+Vector3(0,4.72,0))); tc[t].append(col_); tower_at(t,p,ry,s)
		for q in 3: bushes.append(xf(c+Vector3(-14+q*14,0,0),R.randf()*TAU,1.3))
	for i in 9:
		for q in 12:
			for s in [1,-1]: lamps.append(Transform3D(Basis(Vector3.UP,PI/2*s*-1+0.),Vector3(-280+70*i+s*8.2,0,17.5+35*q)))
			if q%2==0 or i==4: for s in [1,-1]: palms.append(xf(Vector3(-280+70*i+s*9.3,0,(8.+35*q)+ (17.5 if q%2==0 else 0.)),R.randf()*TAU,R.randf_range(.85,1.2)))
	for q in 7: for s in [1,-1]: palms.append(xf(Vector3(s*11,0,-32-q*9 if q<2 else -78-(q-2)*4.5),R.randf()*TAU,1.05)); trees.append(xf(Vector3(s*(30+q*7),0,-38),R.randf()*TAU,1.2)); trees.append(xf(Vector3(s*(44+q*5),0,-168+R.randf()*10),0,1.4)); bushes.append(xf(Vector3(s*(16+q*8),0,-29),0,1.4))
	for q in 70: var s:=1 if q%2 else -1; trees.append(xf(Vector3(s*R.randf_range(95,285),0,R.randf_range(-215,-20)),R.randf()*TAU,R.randf_range(1,1.9)))
	for q in 230: 
		var a:=R.randf()*TAU; var p:=Vector3(105+cos(a)*R.randf_range(560,900),0,115+sin(a)*R.randf_range(480,800))
		if IN.grow(RW+8).has_point(Vector2(p.x,p.z)) or absf(p.x)<14 or absf(p.z-210)<14: continue
		trees.append(xf(p,a,R.randf_range(1.4,2.8)))
	for q in 36: var a:=TAU*q/36.; var p:=Vector2(cos(a),sin(a)); var k:=1./maxf(absf(p.x)/(IN.size.x/2-9),absf(p.y)/(IN.size.y/2-9)); var c:=IN.get_center()+p*k; if absf(c.x)>16 and absf(c.y-210)>16 and c.x<430: palms.append(xf(Vector3(c.x,0,c.y),a,1.25))
	posts(trees,.24,3.,3.75,1.6); posts(palms,.24,7.6,7.6,1.1); posts(lamps,.13,6.,0.,0.)
	scatter("palm",palms,[],true); scatter("tree",trees,[],true); scatter("bush",bushes,[],false); scatter("lamp",lamps,[],false,420.)
	scatter("house",hs,[],true); room("wingl",Vector3(0,0,-122),0.,Vector3(10,4.7,12),Vector3(-21.4,5.2,-2)); room("wingr",Vector3(0,0,-122),0.,Vector3(10,4.7,12),Vector3(21.4,5.2,-2))
	for t in 5: scatter("b%d"%t,bs[t],[],true)
	for t in 5:
		var me:=mesh_of("w_t%d"%t)
		for s in me.get_surface_count():
			var rn=me.surface_get_material(s).resource_name
			if rn=="wall": me.surface_set_material(s,tower)
			elif rn=="shop": me.surface_set_material(s,shop)
		scatter("t%d"%t,tw[t],tc[t])
	put("chai",Vector3(21,0,14.5),0); put("chai",Vector3(-49,0,224.5),PI)
	put("terminal",Vector3(345,0,105),PI/2); room("terminal",Vector3(345,0,105),PI/2,Vector3(30,5,8),Vector3(0,5,0))
	var hl:=[]
	for q in 26: var a:=TAU*q/26.; hl.append(Transform3D(Basis(Vector3.UP,-a+PI/2).scaled(Vector3(R.randf_range(1.2,1.9),R.randf_range(1.2,2.9),1.5)),Vector3(105+cos(a)*1050,-3,115+sin(a)*980)))
	material("stone"); var hm:=mesh_of("w_hill"); var gm:=StandardMaterial3D.new(); gm.albedo_color=Color("44592f"); gm.roughness=1; gm.resource_name="!hill"; mats["!!hill"]=gm; hm.surface_set_material(0,gm); scatter("hill",hl,[],false)
	var cm:=mesh_of("w_coin")
	for q in 46:
		var c:=MeshInstance3D.new(); c.mesh=cm; c.cast_shadow=0; add_child(c); var i:=R.randi_range(-4,4)*70; var z:=R.randf_range(0,420); c.position=Vector3(i+R.randf_range(-5,5),1.2,z) if q%2 else Vector3(R.randf_range(-280,280),1.2,R.randi_range(0,6)*70+R.randf_range(-5,5))
		if q%6==0: c.position.y=R.randf_range(20,70)
		coins.append(c)
func ground2()->Material:
	var s:=StandardMaterial3D.new(); s.albedo_color=Color(.1,.1,.108); s.roughness=.85; return s
func xf(p:Vector3,ry:float,s:float)->Transform3D: return Transform3D(Basis(Vector3.UP,ry).scaled(Vector3.ONE*s),p)
func sky_setup()->void:
	env=Environment.new(); env.background_mode=Environment.BG_SKY; var sk:=Sky.new(); sky=sm("sky",""); sk.sky_material=sky; sk.radiance_size=Sky.RADIANCE_SIZE_128; sk.process_mode=Sky.PROCESS_MODE_INCREMENTAL; env.sky=sk
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; env.ambient_light_sky_contribution=.55; env.tonemap_mode=Environment.TONE_MAPPER_FILMIC; env.tonemap_exposure=.92; env.tonemap_white=2.6
	env.fog_enabled=true; env.fog_sky_affect=0.; env.glow_enabled=true; env.glow_intensity=.5; env.glow_bloom=.02; env.glow_hdr_threshold=1.05
	env.adjustment_enabled=true; env.adjustment_saturation=1.08; env.adjustment_contrast=1.04
	var we:=WorldEnvironment.new(); we.environment=env; add_child(we)
	sun=DirectionalLight3D.new(); sun.shadow_enabled=true; sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.directional_shadow_max_distance=110; sun.directional_shadow_split_1=.2; sun.shadow_blur=1.2; sun.shadow_bias=.12; sun.shadow_normal_bias=3.2; add_child(sun); sun.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	fill=OmniLight3D.new(); fill.omni_range=15; fill.light_color=Color("ffd9a0"); fill.shadow_enabled=false; add_child(fill); fill.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	goldp=parts(260,3.5,Vector3(.3,-5.,.2),Vector3(.13,.13,.13),Color("ffc62e")); rain=parts(420,1.,Vector3(0,-30,0),Vector3(.016,.9,.016),Color(.75,.82,.95,.45)); snowp=parts(420,5.,Vector3(.6,-3.2,.3),Vector3(.06,.06,.06),Color(1,1,1,.95))
func parts(n,l,g,s,c)->CPUParticles3D:
	var p:=CPUParticles3D.new(); p.amount=n; p.lifetime=l; p.emitting=false; p.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents=Vector3(16,3,16); p.gravity=Vector3.ZERO; p.direction=g.normalized(); p.spread=2; p.initial_velocity_min=g.length()*.85; p.initial_velocity_max=g.length()*1.1; p.local_coords=false
	var b=BoxMesh.new(); b.size=s
	if s.x>.03: b=SphereMesh.new(); b.radius=s.x*.5; b.height=s.x; b.radial_segments=6; b.rings=3
	var mt:=StandardMaterial3D.new(); mt.shading_mode=0; mt.albedo_color=c; mt.transparency=1; b.material=mt; p.mesh=b; p.cast_shadow=0; p.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(p); return p
var goldp:CPUParticles3D; var lights_on:=false
func set_weather(w:String)->void:
	weather=w; goldp.emitting=w=="gold"; rain.emitting=w=="rain" or w=="storm"; snowp.emitting=w=="snow"
func tick(dt:float,cam:Vector3)->void:
	if auto_time: hour_to=hour_to+dt*.012
	var df:=hour_to-hour
	if absf(df)>.0001: hour+=clampf(df,-dt*5.,dt*5.)
	var W:Dictionary={"clear":[.36,0.,0.,0.,.0003],"cloudy":[.72,.35,0.,0.,.0007],"rain":[.95,.7,1.,0.,.003],"storm":[1.,.95,1.,0.,.0045],"fog":[.7,.3,.1,0.,.016],"snow":[.85,.35,.1,1.,.004],"gold":[.3,0.,0.,0.,.0004]}
	var t:Array=W[weather]; var k:=1.-exp(-dt*1.3); cl=lerpf(cl,t[0],k); dk=lerpf(dk,t[1],k); wet=lerpf(wet,t[2],k); snow=lerpf(snow,t[3],k*.6); fogd=lerpf(fogd,t[4],k)
	var ins:=indoors(m.focus); for q in [rain,snowp,goldp]: q.visible=not ins
	goldp.global_position=cam+Vector3(0,11,0); rain.global_position=cam+Vector3(0,13,0); snowp.global_position=cam+Vector3(0,9,0)
	flash=maxf(0,flash-dt*4.)
	if weather=="storm" and randf()<dt*.16: flash=1.; m.sfx("thunder",-4)
	pass
	# sun, sky and shadows are touched only while time or weather really changes, then they stand still
	var now:={"h":snappedf(hour,.008),"d":snappedf(dk,.004),"c":snappedf(cl,.004),"w":snappedf(wet,.01),"s":snappedf(snow,.01),"f":flash,"g":snappedf(fogd,.0001),"l":lights_on}
	fill.global_position=cam if not ins else m.focus+Vector3(0,2.6,0); inside=lerpf(inside,1. if ins else 0.,1.-exp(-dt*5.)); fill.light_energy=maxf(night*.55,inside*1.15)
	if now==sky_was: return
	sky_was=now
	var h:=fposmod(hour,24.); var a:=(h-6.)/12.*PI; var el:=sin(a); night=1.-smoothstep(-.16,.12,el); var low:=1.-smoothstep(.05,.55,absf(el)); low*=1.-night
	var sd:=Vector3(cos(a)*.85,maxf(el,.0)*1.+.02,.45).normalized()
	var top:=Color("2a66b8").lerp(Color("4a5a94"),low).lerp(Color("060a1c"),night); var hor:=Color("a9c8e4").lerp(Color("ffb066"),low).lerp(Color("141c38"),night); var sc:=Color("fff3dc").lerp(Color("ff9a45"),low)
	var gy:=Color("7d8894").lerp(Color("12161f"),night); top=top.lerp(gy*.75,dk); hor=hor.lerp(gy,dk*.9); if weather=="snow": hor=hor.lerp(Color("c8d2dc"),.4*(1-night))
	hor=hor.lerp(Color.WHITE,flash*.7); top=top.lerp(Color.WHITE,flash*.5)
	for q in ["fused","fusedleaf"]: material(q).set_shader_parameter("night",night)
	for v in m.vehicles: v.pm.set_shader_parameter("night",night)
	for q in [["top",top],["hor",hor],["suncol",sc],["sund",sd],["night",night],["cloud",cl],["dark",dk]]: sky.set_shader_parameter(q[0],q[1])
	for q in [ground,water,tower,shop]: q.set_shader_parameter("night",maxf(night,.85 if lights_on else dk*.45))
	ground.set_shader_parameter("wet",wet); ground.set_shader_parameter("snow",snow)
	var md:=Vector3(-sd.x,.75,-sd.z).normalized(); var ld:=sd if night<.6 else md; ld.y=maxf(ld.y,.16); sun.look_at_from_position(ld*10.,Vector3.ZERO)
	sun.light_color=sc.lerp(Color("8fa8e8"),smoothstep(.55,.7,night)); sun.light_energy=(lerpf(1.2,0.,smoothstep(.0,.6,night)) if night<.6 else .5*smoothstep(.6,1.,night))*(1.-dk*.72)+flash*2.
	env.ambient_light_color=Color("c9d3e6").lerp(Color("8494c4"),night); env.ambient_light_energy=lerpf(.72,1.75,night)+flash; env.fog_light_color=hor; env.fog_density=fogd; env.background_energy_multiplier=1.
	material("glow").emission_energy_multiplier=lerpf(.7,2.6,night)
	material("light").emission_energy_multiplier=lerpf(.8,3.2,night)

func surface(p:Vector3)->String:
	if on_water(p) and p.y<.2: return "water"
	if indoors(p): return "wood" if here!=null else "stone"
	if p.y>.6: return "stone"
	var q:=Vector2(p.x,p.z)
	if q.x>-80. and q.x<80. and q.y>-192. and q.y<-24.:
		return "stone" if (absf(q.x)<8. and q.y>-104.) or Vector2(q.x,q.y+62.).length()<21. or (q.y<-78. and q.y>-101. and absf(q.x)<66.) or p.y>.25 else "grass"
	if q.x>-290.5 and q.x<290.5 and q.y>-10.5 and q.y<430.5:
		var g:=Vector2(absf(fposmod(q.x/70.+.5,1.)-.5),absf(fposmod(q.y/70.+.5,1.)-.5))*70.; var c:=Vector2(floorf(q.x/70.),floorf(q.y/70.)); if minf(g.x,g.y)<10.5: return "stone"
		if c.y==0. and (c.x==-1. or c.x==0.): return "grass"
		return "stone"
	if q.x>372. and q.x<500.: return "stone"
	return "grass"
