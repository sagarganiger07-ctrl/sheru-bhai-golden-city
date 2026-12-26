class_name Deep extends Node3D
## Everything below the water: the river bed, the banks, the view while diving, fish, bubbles and splashes.
const BED:=-10.
var m; var w; var bed:ShaderMaterial; var bank:ShaderMaterial; var under:=0.; var plane:MeshInstance3D; var fish:MultiMeshInstance3D; var fm:ShaderMaterial; var shoals:=[]; var L:=PackedVector4Array(); var bub_t:=0.; var hero:=0.
func setup(world)->Deep:
	w=world; m=w.m; physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF; L.resize(6)
	bed=w.sm("bed",""); bed.set_shader_parameter("detail",load("res://detail.png")); bank=w.sm("bed",""); bank.set_shader_parameter("detail",load("res://detail.png")); bank.set_shader_parameter("stone",1.)
	var pm:=PlaneMesh.new(); pm.size=Vector2(420,420); plane=MeshInstance3D.new(); plane.mesh=pm; plane.material_override=bed; plane.cast_shadow=0; plane.position.y=BED+.01; add_child(plane)
	var floor_:=CollisionShape3D.new(); var fp:=WorldBoundaryShape3D.new(); fp.plane=Plane(Vector3.UP,BED); floor_.shape=fp; w.body.add_child(floor_)
	banks(); shoal(); return self
# the banks go down in two steps; one can wade up the first one
const STEP:=[[0.,0.],[5.,-3.2],[17.,BED-.2]]
func banks()->void:
	var st:=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var F_:=PackedVector3Array()
	for r in [w.IN]+w.LAND:
		var ring:=func(i:int)->Array: var q:Rect2=r.grow(STEP[i][0]); var y:float=STEP[i][1]; return [Vector3(q.position.x,y,q.position.y),Vector3(q.end.x,y,q.position.y),Vector3(q.end.x,y,q.end.y),Vector3(q.position.x,y,q.end.y)]
		for i in 2:
			var A:Array=ring.call(i); var B:Array=ring.call(i+1)
			for k in 4: var j:=(k+1)%4; side(st if i==1 else null,F_,A[j],A[k],B[k],B[j])
	for s in [1.,-1.]: # the foot of the long stone bridge
		var z0:float=w.SETU.position.y+4.; var z1:float=w.SETU.end.y-10.; side(st,F_,Vector3(s*9.,-1.6,z0),Vector3(s*9.,-1.6,z1),Vector3(s*15.,BED-.2,z1),Vector3(s*15.,BED-.2,z0))
	var bm:=BoxMesh.new() # the towers of the two big bridges stand on the bottom
	bm.size=Vector3(2.4,3.,3.); for q in [Vector3(8.4,0,515),Vector3(-8.4,0,515),Vector3(8.4,0,471),Vector3(-8.4,0,471),Vector3(-311,0,218.4),Vector3(-311,0,201.6),Vector3(-355,0,218.4),Vector3(-355,0,201.6)]: st.append_from(bm,0,Transform3D(Basis(),q+Vector3(0,-8.8,0)))
	st.generate_normals(); var mi:=MeshInstance3D.new(); mi.mesh=st.commit(); mi.material_override=bank; mi.cast_shadow=0; add_child(mi)
	var cs:=CollisionShape3D.new(); var cc:=ConcavePolygonShape3D.new(); cc.backface_collision=true; cc.set_faces(F_); cs.shape=cc; w.body.add_child(cs)
func side(st,F_:PackedVector3Array,a:Vector3,b:Vector3,c:Vector3,d:Vector3)->void:
	var T:=[a,b,c,a,c,d]; F_.append_array(T)
	if st:
		if (b-a).cross(c-a).y>0.: T.reverse() # always looks up
		for v in T: st.add_vertex(v)
# the small islands reach down to the bottom too
func root(b:StaticBody3D,rx:float,rz:float,top:=-.95,four:=false)->void:
	var c:=CylinderMesh.new(); c.top_radius=1.; c.bottom_radius=1.3; c.height=-BED+top+.3; c.radial_segments=4 if four else 22; c.rings=1; c.cap_top=false; c.cap_bottom=false
	var g:=MeshInstance3D.new(); g.mesh=c; g.material_override=bank; g.cast_shadow=0; g.basis=Basis.from_scale(Vector3(rx,1,rz))*Basis(Vector3.UP,PI/4. if four else 0.); g.position.y=top-c.height*.5; g.visibility_range_end=160.; b.add_child(g)
	var P:=PackedVector3Array(); var N:=4 if four else 22; for i in N: for k in 2: var a:=TAU*(i+(.5 if four else 0.))/N; P.append(Vector3(cos(a)*rx*[1.,1.3][k],top-c.height*k,sin(a)*rz*[1.,1.3][k]))
	var s:=ConvexPolygonShape3D.new(); s.points=P; var cs:=CollisionShape3D.new(); cs.shape=s; b.add_child(cs)
# ---------- fish ----------
func shoal()->void:
	var st:=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var R_:=[[.5,0.,0.],[.36,.09,.05],[.1,.15,.075],[-.2,.09,.045],[-.36,.03,.015]]
	var pt:=func(i:int,k:int)->Vector3: var a:=TAU*k/6.; return Vector3(cos(a)*R_[i][2],sin(a)*R_[i][1],R_[i][0])
	for i in 4: for k in 6:
		for v in [[i,k],[i+1,k],[i+1,k+1],[i,k],[i+1,k+1],[i,k+1]]: var p:Vector3=pt.call(v[0],v[1]); st.set_uv(Vector2(p.x,p.z)); st.add_vertex(p)
	for v in [Vector3(0,.0,-.32),Vector3(0,.17,-.58),Vector3(0,.0,-.48),Vector3(0,0,-.32),Vector3(0,-.17,-.58),Vector3(0,0,-.48),Vector3(0,.13,.14),Vector3(0,.23,-.1),Vector3(0,.08,-.2)]: st.set_uv(Vector2(0,v.z)); st.add_vertex(v)
	st.generate_normals(); fm=ShaderMaterial.new(); fm.shader=load("res://shaders/fish.gdshader")
	var mm:=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_colors=true; mm.mesh=st.commit(); mm.instance_count=48; fish=MultiMeshInstance3D.new(); fish.multimesh=mm; fish.material_override=fm; fish.cast_shadow=0; fish.custom_aabb=AABB(Vector3(-40,-14,-40),Vector3(80,16,80)); fish.visible=false; add_child(fish)
	for i in 6: shoals.append([randf()*TAU,randf_range(6.,15.),randf_range(-7.6,-2.8),randf_range(.10,.2)*(1. if i%2 else -1.),Color(["ff8a1e","dfe8ee","2f86d8","ffd23a","e8503a","9fd8c8"][i])])
	for i in 48: mm.set_instance_color(i,shoals[i/8][4])
func swim_fish()->void:
	var t:float=w.ripple; var c:=fish.global_position; if Vector2(c.x-m.focus.x,c.z-m.focus.z).length()>26.: c=Vector3(m.focus.x,0,m.focus.z); fish.global_position=c
	fm.set_shader_parameter("tm",t)
	for i in 48:
		var s:Array=shoals[i/8]; var j:=i%8; var a:float=s[0]+t*s[3]*(1.+.04*sin(t*.7+j))+j*.11; var r:float=s[1]+sin(j*2.4+t*.5)*1.1; var p:=Vector3(cos(a)*r,s[2]+sin(j*1.9+t*.8)*.5,sin(a)*r)
		var f:=Vector3(-sin(a),sin(t*.8+j)*.12,cos(a))*signf(s[3]); var g:=c+p; var ok:bool=w.on_water(g) and w.shore(g)>7.
		fish.multimesh.set_instance_transform(i,Transform3D(Basis.looking_at(-f,Vector3.UP).scaled(Vector3.ONE*(.75+.12*(j%4) if ok else .001)),p))
# ---------- every frame ----------
func tick(cam:Vector3)->void:
	var u:=1. if cam.y<w.WL+w.wave(cam.x,cam.z)-.02 and (w.on_water(cam) or cam.y<-1.2) else 0.
	if u!=under: under=u; bed.set_shader_parameter("under",u); bank.set_shader_parameter("under",u); w.isle_mat.set_shader_parameter("under",u); w.hill_mat.set_shader_parameter("under",u); fish.visible=u>0.; m.dipped(u>0.)
	plane.position.x=cam.x; plane.position.z=cam.z
	for q in [bed,bank]: q.set_shader_parameter("tm",w.ripple); q.set_shader_parameter("night",w.night)
	if u>0.: swim_fish()
	# clear water round everybody who is in it; what sinks grows dim
	var n:=0; for i in 6: L[i]=Vector4(0,-9e5,1.,1.)
	for q in ([m.pl] if not m.veh else [])+([m.son] if m.son and is_instance_valid(m.son) else [])+m.vehicles:
		if n>5: break
		var p:Vector3=q.global_position; if p.y>w.WL+.2 or not w.on_water(p) or p.distance_squared_to(cam)>3600.: continue
		var boat:bool=q is Vehicle and q.kind=="boat"; if boat: continue
		var car:=q is Vehicle; var top_:float=w.WL-p.y-(q.hs.y*2. if car else 1.9); L[n]=Vector4(p.x,p.z,(q.hs.z*2.1 if car else 3.4),lerpf(.66,1.,clampf(top_/3.2,0.,1.))); n+=1
	plane.visible=n>0 or under>0. # nobody looks to the bottom otherwise
	w.water.set_shader_parameter("seen",L)
# ---------- splashes ----------
func splash(p:Vector3,k:float)->void: # k: 1 a man who jumps in, 3 a car
	var q:=Vector3(p.x,w.WL+w.wave(p.x,p.z)+.05,p.z); var c:=Color(.92,.98,1.,.85)
	m.burst(q,c,30 if k>.6 else 10,4.5+k*2.4,.045+.03*k,.75+.14*k,-13.); if k>.6: m.burst(q,Color(1,1,1,.6),16,2.5+k*1.3,.09+.05*k,.6+.1*k,-9.)
	if k>1.4: m.fx.puffs("spray",10,q+Vector3(0,.4,0),.6*k,.35*k)
	ripple(q,k); m.sfx("splash",clampf(-9.+k*4.,-14.,2.),clampf(1.15-k*.13,.7,1.2))
func ripple(p:Vector3,k:float)->void: m.fx.wave_ring(p,k)
func bubbles(p:Vector3,n:=6)->void: m.burst(p,Color(.85,.97,1.,.5),n,.7,.045,1.3,2.6)
