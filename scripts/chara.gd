class_name Chara extends Node3D
## A skinned animal character with hand-made procedural animation. Faces +Z.
var sk:Skeleton3D; var b:={}; var ph:=0.; var pose:="idle"; var spd:=0.; var gun:Node3D; var seedv:=randf()*9.; var hipy:=0.; var cur:={}; var aim_pitch:=0.; var mesh:MeshInstance3D; var sc:=1.; var shot:=0.; var photo:=false
const N:=["hips","spine","head","armL","foreL","armR","foreR","legL","shinL","legR","shinR","tail"]
func setup(w,n:String)->Chara:
	world_=w; var s:Node3D=w.scene(n); add_child(s); body=s; body_t=s.transform; sk=s.find_children("*","Skeleton3D",true,false)[0]; mesh=s.find_children("*","MeshInstance3D",true,false)[0]
	for k in N: b[k]=sk.find_bone(k); cur[k]=Quaternion.IDENTITY
	st_=STYLE.get(n,STYLE[""]); skirt=n in ["lioness","elder","snake_lady","tigress"]; photo=n=="sheru" or n=="cub"; hipy=sk.get_bone_rest(b.hips).origin.y; sc=hipy/.98
	ank=sk.get_bone_rest(b.hips).origin+sk.get_bone_rest(b.legL).origin+sk.get_bone_rest(b.shinL).origin+(Vector3(.06,-.4,.035)*(1. if n=="sheru" else .5) if photo else Vector3(0,-.42,.03)*sc)
	return self
func e(x:float,y:=0.,z:=0.)->Quaternion: return Quaternion.from_euler(Vector3(x,y,z))
func to(a:Vector3,d:Vector3)->Quaternion: return Quaternion(a.normalized(),d.normalized())
func arm(side:float,up:Vector3,fo:Vector3)->Array:
	# up/fo: wanted directions of the upper arm / forearm in chest space
	var r0:=sk.get_bone_rest(b.foreL if side>0 else b.foreR).origin; var r1:=Vector3(side*.03,-.215,.03) if not photo else Vector3(-side*.02,-.3,.08); var q:=to(r0,up); return [q,q.inverse()*to(r1,fo)]
# ---- how everybody walks ----
# Each step is planned from the ground up: while a foot carries weight it stays exactly where it was put, so nobody slides.
# sway: hips from side to side, swing: arms, bounce: up and down, stride: length of a step, lift: height of the foot, wide: feet apart, chin: head held up
const STYLE:={"":[1.,1.,1.,1.,1.,1.,0.],"sheru":[1.25,1.1,.8,1.04,.9,1.,-.07],"cub":[1.1,1.35,1.5,1.,1.3,1.,-.07],"elephant":[1.7,.7,.7,.92,.7,1.35,0.],"pol_elephant":[1.6,.7,.7,.92,.7,1.35,0.],"rhino":[1.5,.75,.8,.94,.7,1.3,.05],"pol_rhino":[1.4,.8,.8,.95,.75,1.25,.04],"hippo":[1.8,.7,.8,.9,.65,1.35,0.],"bear":[1.7,.8,.9,.95,.75,1.3,.04],"pol_bear":[1.5,.8,.8,.95,.75,1.25,.03],"bull":[1.3,.9,.9,1.,.8,1.25,.06],"rabbit":[.7,1.2,2.4,.9,1.8,.8,-.04],"rooster":[1.,.4,1.,.88,1.9,.8,-.1],"peacock":[1.3,.6,.7,.92,1.4,.6,-.14],"cat":[1.5,.8,.7,1.06,.9,.35,-.05],"leopard":[1.4,1.,.7,1.08,.9,.5,0.],"lioness":[1.7,.75,.7,.9,.8,.4,-.05],"snake_lady":[1.9,.7,.6,.9,.7,.35,-.06],"elder":[.7,.45,.5,.72,.5,.9,.12],"giraffe":[.9,.9,1.2,1.12,1.1,.9,-.06],"monkey":[1.6,1.6,1.6,.92,1.3,1.3,.05],"cobra":[2.1,.5,.4,.92,.6,.4,-.08],"snake_man":[1.8,.6,.5,.95,.7,.5,-.04],"gorilla":[1.7,1.2,1.,.92,.75,1.35,.08],"guard_gorilla":[1.4,.9,.8,.95,.75,1.3,.05],"guard_rhino":[1.35,.8,.7,.95,.75,1.3,.03],"panda":[1.9,.9,1.2,.88,.8,1.3,.02],"koala":[1.4,1.2,1.6,.9,1.2,1.1,0.],"camel":[.9,.7,1.3,1.1,1.1,.9,-.05],"parrot":[1.2,.5,1.2,.9,1.7,.8,-.08],"buffalo":[1.4,.8,.9,.96,.8,1.3,.06],"hyena":[1.1,1.3,1.3,.98,1.,.9,.1],"tigress":[1.7,.75,.7,.9,.8,.4,-.05],"wolf":[1.,1.1,.9,1.05,.9,.8,.08],"pol_wolf":[1.,1.1,.9,1.05,.9,.8,.05]}
var st_:Array=STYLE[""]; var skirt:=false; var stepped:=false; var mdir:=Vector2(0,1); var lw:=0.; var half:=false; var speaking:=0.; var ank:=Vector3.ZERO
func stride()->float: # in a saree the steps are shorter and quicker
	return (1. if not skirt else lerpf(1.,.6,clampf((spd-2.2)/3.,0.,1.)))*(lerpf(1.02,1.34,clampf(spd/2.2,0.,1.))*sc*st_[3] if spd<2.2 else lerpf(1.34,3.7,clampf((spd-2.2)/7.3,0.,1.))*lerpf(sc,1.,.0)*lerpf(st_[3],1.,.5))
func gait(dt:float)->void:
	speaking-=dt; if spd<=.2: return
	var was:=half; ph=fposmod(ph+dt*TAU*spd/stride(),TAU); half=ph>PI
	if half!=was: stepped=true
# where one foot is, p from 0 to 1: first on the ground going back, then through the air to the front
func foot(p:float,A:float,on:float,lift:float)->Vector2:
	if p<on: var q:=p/on; return Vector2(lerpf(A,-A,q),smoothstep(.7,1.,q)*.05*sc)
	var u:=(p-on)/(1.-on); return Vector2(lerpf(-A,A,u*u*(3.-2.*u)),lerpf(.05*sc,0.,u)+sin(PI*pow(u,.82))*lift)
func animate(dt:float)->void:
	gait(dt); var t:=Time.get_ticks_msec()*.001+seedv; var T:={}; var y:=0.; var root:=Quaternion.IDENTITY
	for k in N: T[k]=Quaternion.IDENTITY
	var br:=sin(t*1.7)*.018; var run:=clampf((spd-2.2)/4.,0,1); var amp:=clampf(spd/1.3,0,1); var s:=sin(ph); var c:=cos(ph); var walk:=1.-run; var A:=0.; var on:=0.; var lift:=0.
	T.tail=e(-.15+sin(t*2.1)*.08,sin(t*1.6)*.3+c*.28*amp); T.head=e(br,sin(t*.6)*.16*(1-amp),0); T.spine=e(br,0,0)
	if amp>.02:
		on=lerpf(.61,.34,run); A=stride()*on*.5; lift=lerpf(.085,.34,run)*sc*st_[4]*(.35 if skirt else 1.);
		# the hips turn with the leading leg and lean over the leg that carries the weight; the chest turns the other way, the head stays quiet
		var hy:float=c*lerpf(.1,.16,run)*st_[0]; var hz:float=s*.045*st_[0]*amp*lerpf(1.,.6,run); var lean_:=lerpf(.03,.2,run)
		T.hips=e(lean_*.35,-hy*amp,hz); T.spine=e(br+lean_*.65,(hy+c*lerpf(.12,.2,run)*st_[1])*amp,-hz*1.5); T.head=e(br+st_[6]*amp-lean_*.8+absf(s)*.03,-c*lerpf(.1,.17,run)*st_[1]*amp,hz*.6)
		var am:float=lerpf(.42,.95,run)*st_[1]*amp; T.armL=e(c*am+.06,0,.07); T.armR=e(-c*am+.06,0,-.07)
		T.foreL=e(-lerpf(.22+maxf(0.,-c)*.4*st_[1],1.5-c*.25,run)); T.foreR=e(-lerpf(.22+maxf(0.,c)*.4*st_[1],1.5+c*.25,run))
		y=-lerpf(.05,.12,run)-lerpf(.022*cos(2.*ph),-.05*absf(sin(ph+.5)),run)*st_[2]
	else:
		T.armL=e(0,0,.05+br); T.armR=e(0,0,-.05-br); T.foreL=e(-.18); T.foreR=e(-.18); T.legL=e(0,0,.03 if not photo else -.05); T.legR=e(0,0,-.03 if not photo else .05)
	match pose:
		"boss": # hands on hips / in pockets, chin up
			var a=arm(1,Vector3(.5,-.85,-.25),Vector3(-.45,-.75,.4)); T.armL=a[0]; T.foreL=a[1]; a=arm(-1,Vector3(-.5,-.85,-.25),Vector3(.45,-.75,.4)); T.armR=a[0]; T.foreR=a[1]; T.head=e(-.12+br,sin(t*.5)*.25); T.legL=e(0,.1,.1 if not photo else -.05); T.legR=e(0,-.1,-.1 if not photo else .05)
		"salute":
			var a=arm(-1,Vector3(-.95,.12,.35),Vector3(.62,.74,.3)); T.armR=a[0]; T.foreR=a[1]; T.armL=e(0,0,.02); T.foreL=e(-.05); T.spine=e(-.04); T.head=e(.06)
		"aim","fire":
			shot=maxf(0,shot-dt*9.); var long:=gun_kind!="pistol"; T.spine=e(br+.04,-.5 if long else 0.); T.head=e(-aim_pitch*.45,.42 if long else 0.)
		"ride": T.legL=e(-1.45,0,.22); T.legR=e(-1.45,0,-.22); T.shinL=e(1.5); T.shinR=e(1.5); T.spine=e(lean); T.head=e(-lean*.8+br); T.tail=e(-.9)
		"drive": T.spine=e(lean+br*.5); T.head=e(.04,sin(t*.5)*.12); T.legL=e(-1.5); T.legR=e(-1.5)
		"helm": T.spine=e(.07+br); T.head=e(-.03,sin(t*.45)*.22); T.legL=e(.04,0,.09 if not photo else 0.); T.legR=e(-.06,0,-.09 if not photo else 0.)
		"throne":
			T.legL=e(-1.45,.1,.1); T.legR=e(-1.45,-.1,-.1); T.shinL=e(1.5); T.shinR=e(1.5); y=-.42; T.armL=e(-.5,0,.35); T.armR=e(-.5,0,-.35); T.foreL=e(-.9); T.foreR=e(-.9)
		"air": # going up: one knee high, arms thrown forward. Coming down: legs reach for the ground, arms out
			var u:=clampf(airv/7.,-1.,1.)*.5+.5; T.legL=e(lerpf(-.42,-1.25,u)); T.shinL=e(lerpf(.55,1.55,u)); T.legR=e(lerpf(-.16,.32,u)); T.shinR=e(lerpf(.42,.75,u)); T.armL=e(lerpf(-.35,.55,u),0,lerpf(.95,.2,u)); T.armR=e(lerpf(-.35,-1.5,u),0,lerpf(-.95,-.15,u)); T.foreL=e(lerpf(-.35,-1.1,u)); T.foreR=e(lerpf(-.35,-1.,u)); T.spine=e(lerpf(.16,.05,u)); T.tail=e(lerpf(-.7,.35,u)); T.head=e(lerpf(.12,-.12,u))
		"sky": # flat on the wind, arms and legs open, everything flutters a little
			var f:=sin(t*17.)*.05; var g_:=sin(t*13.+1.)*.05; var a=arm(1,Vector3(.92,.3+f,-.22),Vector3(.45,.86,-.1+g_)); T.armL=a[0]; T.foreL=a[1]; a=arm(-1,Vector3(-.92,.3+g_,-.22),Vector3(-.45,.86,-.1+f)); T.armR=a[0]; T.foreR=a[1]
			T.legL=e(.28+f,0,.34); T.legR=e(.28+g_,0,-.34); T.shinL=e(.62+g_*2.); T.shinR=e(.62+f*2.); T.spine=e(-.2+f*.5); T.head=e(-.55); T.tail=e(.5+sin(t*9.)*.25,sin(t*7.)*.3)
		"reach": # feet first, knees soft, arms out for balance
			var f:=sin(t*15.)*.05; T.legL=e(-.75,0,.1); T.shinL=e(.85); T.legR=e(-.35,0,-.12); T.shinR=e(.7); T.armL=e(-.25+f,0,1.25); T.armR=e(-.25-f,0,-1.25); T.foreL=e(-.45); T.foreR=e(-.45); T.spine=e(.18); T.head=e(.22); T.tail=e(-.8+f*3.)
		"crawl": # front crawl: long arms, a kick from the hips, the body rolls and the head turns to breathe
			paddle(dt,lerpf(.5,1.,clampf(sspd/4.8,0.,1.))); var sw:=TAU*sph; for sd in [1.,-1.]: crawl_arm(T,sd,fposmod(sph+(0. if sd>0. else .5),1.))
			var kk:=sph*TAU*3.; T.legL=e(-.1+sin(kk)*.22,0,.02); T.legR=e(-.1-sin(kk)*.22,0,-.02); T.shinL=e(.1+maxf(0.,sin(kk-1.1))*.42); T.shinR=e(.1+maxf(0.,-sin(kk-1.1))*.42)
			var br_:=smoothstep(.35,.95,sin(sw*.5+.6)); T.spine=e(-.1,0,sin(sw)*.05); T.head=e(-.42+.2*br_,-.95*br_); T.tail=e(.25+sin(t*3.)*.12,sin(t*2.6)*.25)
		"dive": # breast stroke under water: reach, sweep out, tuck, kick
			paddle(dt,lerpf(.42,.72,clampf(sspd/3.9,0.,1.))); var q:=sph; var sw:=smoothstep(.28,.58,q)*(1.-smoothstep(.58,.72,q)); var tk:=smoothstep(.55,.72,q)*(1.-smoothstep(.84,1.,q))
			for sd in [1.,-1.]:
				var a=arm(sd,Vector3(sd*(.1+sw*.95+tk*.45),1.-sw*.75-tk*1.35,.1+sw*.25+tk*.55),Vector3(sd*(.02+sw*.5-tk*.3),1.-sw*1.1-tk*.25,.08+sw*.55+tk*.5)); T["armL" if sd>0. else "armR"]=a[0]; T["foreL" if sd>0. else "foreR"]=a[1]
			var fr:=smoothstep(.55,.8,q)*(1.-smoothstep(.86,.99,q)); T.legL=e(.05-1.05*fr,0,.04+.55*fr); T.legR=e(.05-1.05*fr,0,-.04-.55*fr); T.shinL=e(.1+1.75*fr); T.shinR=e(.1+1.75*fr); T.spine=e(-.08-.1*sw); T.head=e(-.5+.15*sin(q*TAU)); T.tail=e(.2+sin(t*3.)*.15,sin(t*2.4)*.25)
		"tread": # upright, hands stroke the water to and fro, the legs go round like a whisk
			var f:=sin(t*3.4); for sd in [1.,-1.]: var a=arm(sd,Vector3(sd*(.72+.12*f),-.42,.42),Vector3(sd*(.12+.62*f),.04+.08*cos(t*3.4),.85)); T["armL" if sd>0. else "armR"]=a[0]; T["foreL" if sd>0. else "foreR"]=a[1]
			T.legL=e(-.52+sin(t*4.6)*.34,0,.2); T.legR=e(-.52-sin(t*4.6)*.34,0,-.2); T.shinL=e(.85+cos(t*4.6)*.45); T.shinR=e(.85-cos(t*4.6)*.45); T.spine=e(.06); T.head=e(-.14+br,sin(t*.7)*.22); T.tail=e(.1+sin(t*2.)*.1,sin(t*2.)*.35)
		"climb": # both hands on the edge, a push, one knee up, and he stands
			var h_:=1.-smoothstep(.25,.6,climb); var kn:=smoothstep(.3,.6,climb)*(1.-smoothstep(.72,1.,climb))
			for sd in [1.,-1.]: var a=arm(sd,Vector3(sd*.3,lerpf(-.9,.75,h_),lerpf(.25,.7,h_)),Vector3(sd*.05,lerpf(-.75,.55,h_),lerpf(.45,.8,h_))); T["armL" if sd>0. else "armR"]=a[0]; T["foreL" if sd>0. else "foreR"]=a[1]
			T.legL=e(-1.5*kn-.1,0,.12); T.shinL=e(1.7*kn+.15); T.legR=e(.25*h_-.5*kn,0,-.06); T.shinR=e(.5*h_+.9*kn); T.spine=e(.12+.5*kn); T.head=e(-.25*h_-.2*kn); y=-.34*kn
		"fear": var a=arm(1,Vector3(.5,.8,.2),Vector3(-.3,.9,.2)); T.armL=a[0]; T.foreL=a[1]; a=arm(-1,Vector3(-.5,.8,.2),Vector3(.3,.9,.2)); T.armR=a[0]; T.foreR=a[1]
		"cheer": var z:=absf(sin(t*7.)); T.armL=e(0,0,2.5+z*.3); T.armR=e(0,0,-2.5-z*.3); y=z*.09
		"talk": var a=arm(-1,Vector3(-.35,-.8,.35),Vector3(.1+sin(t*4.)*.2,.35+sin(t*5.3)*.2,.9)); T.armR=a[0]; T.foreR=a[1]; T.head=e(sin(t*5.)*.06,sin(t*2.)*.15)
		"dead": T.armL=e(-.3,0,1.5); T.armR=e(-.2,0,-1.7); T.legL=e(-.2,0,.25); T.legR=e(.1,0,-.2); T.shinL=e(.5); T.head=e(-.3,.4)
	if sal and pose=="throne": var a=arm(-1,Vector3(-.95,.12,.35),Vector3(.62,.74,.3)); T.armR=a[0]; T.foreR=a[1]; T.head=e(.04)
	if busy>0.:
		busy-=dt
		if how=="roll": # tucked in like a ball, then up and running
			var q:=1.-maxf(busy,0.)/.72; var tk:=sin(clampf(q/.95,0.,1.)*PI); tk=minf(1.,tk*1.7); T.legL=T.legL.slerp(e(-1.9,0,.12),tk); T.legR=T.legR.slerp(e(-1.75,0,-.12),tk); T.shinL=T.shinL.slerp(e(2.1),tk); T.shinR=T.shinR.slerp(e(2.),tk); T.spine=T.spine.slerp(e(.62),tk); T.head=T.head.slerp(e(.6),tk)
			T.armL=T.armL.slerp(e(-1.35,0,.12),tk); T.armR=T.armR.slerp(e(-1.35,0,-.12),tk); T.foreL=T.foreL.slerp(e(-1.2),tk); T.foreR=T.foreR.slerp(e(-1.2),tk); T.tail=e(.5)
		else: # on one knee, fist on the ground, then he slowly stands up
			var tk:=smoothstep(0.,.4,busy); y=lerpf(y,-.5,tk); T.legL=T.legL.slerp(e(-1.62,0,.16),tk); T.shinL=T.shinL.slerp(e(1.72),tk); T.legR=T.legR.slerp(e(-.12,0,-.16),tk); T.shinR=T.shinR.slerp(e(1.78),tk); T.spine=T.spine.slerp(e(.62,.12),tk); T.head=T.head.slerp(e(-.42*tk+.1),tk)
			T.armR=T.armR.slerp(e(-.75,0,-.12),tk); T.foreR=T.foreR.slerp(e(-.1),tk); T.armL=T.armL.slerp(e(.75,0,.95),tk); T.foreL=T.foreL.slerp(e(-.25),tk)
	if land>0.: # soft knees after a jump
		var q_:=sin(clampf(land,0.,1.)*PI*.5)*.75; land=maxf(0.,land-dt*3.6)
		if amp<.3 and pose!="throne" and pose!="ride" and pose!="drive": T.legL*=e(-q_); T.legR*=e(-q_); T.shinL*=e(q_*2.); T.shinR*=e(q_*2.); y-=.9*(1.-cos(q_)); T.spine*=e(q_*.35)
	if gun and gun.visible and gun_kind!="pistol" and pose!="aim": T.spine=T.spine*e(.03,-.32); T.head=e(0,.28)*T.head
	turn_body(dt); var k:=1.-exp(-dt*(16. if busy<=0. else 24.))
	for q in N: cur[q]=cur[q].slerp(T[q],k); sk.set_bone_pose_rotation(b[q],cur[q])
	if speaking>0.: sk.set_bone_pose_rotation(b.head,cur.head*e(sin(t*9.)*.05+sin(t*14.)*.03,sin(t*3.1)*.07))
	var hp:=sk.get_bone_pose_position(b.hips); hp.y=lerpf(hp.y,hipy+y*sc,k); hp.x=lerpf(hp.x,-s*.028*st_[0]*sc*walk if amp>.02 else 0.,k); sk.set_bone_pose_position(b.hips,hp)
	if busy>0. or pose in OFF: lw=0.
	lw=move_toward(lw,1. if amp>.02 and pose!="air" and pose!="dead" and not (pose in OFF) and land<=0. and busy<=0. else 0.,dt*7.)
	if lw>0. and not plain and pose!="ride" and pose!="drive" and pose!="throne":
		if A<=0.: on=.61; A=.0; lift=0.
		for sd in [1.,-1.]:
			var f:=foot(fposmod(ph/TAU+(0. if sd>0 else .5),1.),A,on,lift); var wide:=lerpf(lerpf(1.,.62*st_[5],amp),.4,run*.8); reach("ankL" if sd>0 else "ankR",Vector3(ank.x*sd*wide+f.x*mdir.x,ank.y+f.y,ank.z+f.x*mdir.y),lw)
	var seated:=pose=="ride" or pose=="drive"; var tiny:=Vector3.ONE*(.01 if pose=="drive" else 1.)
	if seated: sk.set_bone_pose_position(b.hips,Vector3(hp.x,hipy,hp.z)); sk.set_bone_pose_rotation(b.hips,Quaternion.IDENTITY)
	if tiny!=was_tiny: # in a car the legs and tail are down inside the body, so they are folded away
		was_tiny=tiny; for q in ["legL","legR","tail"]: sk.set_bone_pose_scale(b[q],tiny)
	if seated:
		for h in ik: reach(h,ik[h],1.)
		return
	if pose=="helm":
		for h in ik: reach(h,ik[h],1.)
	if pose=="throne":
		for sd in [1.,-1.]: if sd>0. or not sal: reach("handL" if sd>0 else "handR",Vector3(sd*.2,hp.y+.15,.36),1.)
	if pose=="phone": # looks at the phone in his hand
		if not gadget: gadget=world_.scene("w_phone"); add_child(gadget); gadget.top_level=true
		var o:=sk.get_bone_global_pose(b.spine).origin+Vector3(-.1,.2,.4)*sc; reach("handR",o,1.); reach("handL",o+Vector3(.12,-.05,-.02)*sc,1.); gadget.global_transform=sk.global_transform*Transform3D((Basis(Vector3.UP,PI)*Basis(Vector3.RIGHT,-.55)).scaled(Vector3.ONE*1.7),o+Vector3(0,.1,.06)*sc)
	if gadget: gadget.visible=pose=="phone"
	ik.clear(); hold(dt)
# ---- swimming ----
const OFF:=["sky","reach","crawl","dive","tread","climb"]; var sph:=0.; var sspd:=0.; var dip:=0.; var climb:=0.; var stroked:=false; var side_:=1.; var sal:=false; var spin:=0.
func paddle(dt:float,rate:float)->void:
	var w:=sph; sph=fposmod(sph+dt*rate,1.)
	if sph<w: stroked=true; side_=1.
	elif w<.5 and sph>=.5: stroked=true; side_=-1.
# one arm, p from 0 to 1: it goes in far ahead, pulls down past the belly to the hip, and swings forward above the water with a high elbow
func crawl_arm(T:Dictionary,sd:float,p:float)->void:
	var a:float; var up:Vector3; var fo:Vector3
	if p<.55: var q:=p/.55; a=lerpf(.02,PI-.12,smoothstep(.08,1.,q)); var f:=a+.85*sin(PI*q); up=Vector3(sd*.16,cos(a),sin(a)); fo=Vector3(-sd*.22*sin(PI*q),cos(f),sin(f))
	else: var q:=(p-.55)/.45; var h_:=sin(PI*q); a=lerpf(PI-.12,TAU+.02,q); var f:=a+2.*h_; up=Vector3(sd*(.16+.85*h_),cos(a),sin(a)*.7); fo=Vector3(sd*.25*h_,cos(f),sin(f))
	var r:=arm(sd,up,fo); T["armL" if sd>0. else "armR"]=r[0]; T["foreL" if sd>0. else "foreR"]=r[1]
# ---- the whole body: lying on the wind while he falls, rolling over the shoulder when he lands ----
var plain:=false; var bank:=Vector2.ZERO; var busy:=0.; var how:=""; var tilt:=Vector2.ZERO; var body:Node3D; var body_t:=Transform3D.IDENTITY
func fresh()->void: tilt=Vector2.ZERO if not (pose in ["sky","crawl","dive","tread"]) else tilt; busy=0.; how=""; land=0.
func touchdown(k:String)->void: how=k; busy=.72 if k=="roll" else 1.05; land=0.
func turn_body(dt:float)->void:
	var want:=Vector2.ZERO; var turn:=0.; var down:=0.
	if pose=="sky": var t:=Time.get_ticks_msec()*.001+seedv; want=Vector2(1.22-clampf(bank.y,-.4,1.)*.12+sin(t*2.3)*.05,-clampf(bank.x,-1.,1.)*.45+sin(t*1.7)*.06)
	elif pose=="reach": want=Vector2(-.16,0.)
	elif pose=="crawl" or pose=="dive": want=Vector2(clampf(1.44-dip,.3,2.6),0.)
	elif pose=="tread": want=Vector2(.1+sin(Time.get_ticks_msec()*.0013+seedv)*.04,0.)
	elif pose=="climb": want=Vector2(.12,0.)
	spin=lerpf(spin,-sin(TAU*sph-.5)*.42 if pose=="crawl" else 0.,1.-exp(-dt*9.))
	tilt=tilt.lerp(want,1.-exp(-dt*(4.5 if pose=="sky" else 9.)))
	if busy>0. and how=="roll": var q:=1.-busy/.72; turn=TAU*smoothstep(.02,.86,q); down=minf(1.,sin(clampf(q/.92,0.,1.)*PI)*1.9)
	if turn==0. and tilt.length()<.002 and absf(spin)<.002:
		if body.transform!=body_t: body.transform=body_t
	else: # turns round the middle of the rolled-up body, and that middle is kept just above the ground
		var mid:=Vector3(0,hipy+.14*sc*down,.1*sc*down); body.transform=Transform3D(Basis(Vector3.RIGHT,tilt.x+turn)*Basis(Vector3.UP,spin)*Basis(Vector3.BACK,tilt.y),Vector3(0,lerpf(mid.y,.5*sc,down),mid.z))*Transform3D(Basis(),-mid)*body_t
var airv:=0.; var land:=0.; var gadget:Node3D; var world_
var ik:={}; var lean:=0.; var was_tiny:=Vector3.ONE; var gun_kind:="pistol"; var gp:=Vector3(0,-9,0); var gd:=Vector3.FORWARD; var wl:=0.
# for each gun, from the chest: grip place and direction when carried, grip place when aimed; then on the gun: right hand, left hand
const HOLD:={"pistol":[Vector3(-.33,-.2,.13),Vector3(0,-.9,.5),Vector3(-.05,.36,.47),Vector3(0,-.04,-.02),Vector3(.025,-.055,0)],
"rifle":[Vector3(-.16,.0,.25),Vector3(.72,-.32,.6),Vector3(-.13,.32,.24),Vector3(0,-.05,-.05),Vector3(0,.01,.22)],
"shotgun":[Vector3(-.16,.0,.25),Vector3(.72,-.32,.6),Vector3(-.13,.32,.24),Vector3(0,-.02,-.08),Vector3(0,.0,.24)],
"sniper":[Vector3(-.16,.0,.25),Vector3(.72,-.32,.6),Vector3(-.13,.32,.24),Vector3(0,-.05,-.05),Vector3(0,.0,.2)],
"rocket":[Vector3(-.3,.46,.2),Vector3(0,.25,1),Vector3(-.3,.46,.22),Vector3(0,-.04,0),Vector3(0,-.04,.2)],
"minigun":[Vector3(-.2,-.08,.2),Vector3(.3,-.3,.9),Vector3(-.2,-.02,.22),Vector3(0,-.08,-.1),Vector3(.03,.08,.08)]}
func hold(dt:float)->void:
	if not gun or not gun.visible: gp.y=-9.; wl=0.; return
	var H:Array=HOLD[gun_kind]; var aiming:=pose=="aim" or pose=="fire"; var C:=sk.get_bone_global_pose(b.spine).origin; var kk:=1.-exp(-dt*15.)
	var d:Vector3=(Vector3(0,sin(aim_pitch),cos(aim_pitch)) if aiming else H[1]).normalized(); var p:Vector3=H[2] if aiming else H[0]
	if aiming: p+=Vector3(0,sin(aim_pitch)*p.z*.8,-shot*.05); d=(d+Vector3(0,shot*.1,0)).normalized()
	else: p.y+=sin(ph*2.)*.02*clampf(spd/3.,0,1)
	if gp.y<-5.: gp=p; gd=d
	gp=gp.lerp(p,kk); gd=gd.slerp(d,kk).normalized()
	var B:=Basis.looking_at(-gd,Vector3.UP).scaled(Vector3.ONE*1.25); var o:=C+gp*sc-B*Vector3(H[3]); gun.global_transform=sk.global_transform*Transform3D(B,o)
	wl=lerpf(wl,1. if aiming or gun_kind!="pistol" else 0.,kk); reach("handR",o+B*Vector3(H[3]),1.); if wl>.02: reach("handL",o+B*Vector3(H[4]),wl)
# bends an arm or a leg so that the palm or the ankle is exactly at T (in the space of the body)
func reach(k:String,T:Vector3,w:float)->void:
	var sd:=1. if k.ends_with("L") else -1.; var L:=k.right(1); var hand:=k.begins_with("hand"); var up:int=b[("arm" if hand else "leg")+L]; var fo:int=b[("fore" if hand else "shin")+L]
	var off:=(Vector3(-sd*.028,-.385,.11)*(1. if sc>.7 else .5) if photo else Vector3(sd*.032,-.31,.06)*sc) if hand else (Vector3(sd*.06,-.4,.035)*(1. if sc>.7 else .5) if photo else Vector3(0,-.42,.03)*sc)
	var pole:=Vector3(sd*.75,-1.,-.35) if hand else (Vector3(sd*.12+mdir.x*.2,.15,1.) if k.begins_with("ank") else Vector3(sd*.35,.3,1.))
	var X:=sk.get_bone_global_pose(b.spine if hand else b.hips); var pq:=X.basis.get_rotation_quaternion(); var S:=X*sk.get_bone_rest(up).origin; var u:=sk.get_bone_rest(fo).origin; var a:=u.length(); var c:=off.length()
	var D:=T-S; var dl:=clampf(D.length(),absf(a-c)+.02,(a+c)*.997); var n:=D.normalized(); var ca:=clampf((a*a+dl*dl-c*c)/(2.*a*dl),-1.,1.); var E:=S+n*a*ca+(pole-n*pole.dot(n)).normalized()*a*sqrt(1.-ca*ca)
	var qu:=to(pq*u,E-S)*pq; var qf:=to(qu*off,S+n*dl-E)*qu
	sk.set_bone_pose_rotation(up,sk.get_bone_pose_rotation(up).slerp((pq.inverse()*qu).normalized(),w)); sk.set_bone_pose_rotation(fo,sk.get_bone_pose_rotation(fo).slerp((qu.inverse()*qf).normalized(),w)); gap[k]=(D.length()-dl) if w>.9 else 0.
var gap:={}
