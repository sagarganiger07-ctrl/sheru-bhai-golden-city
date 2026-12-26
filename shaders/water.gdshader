shader_type spatial;
render_mode cull_disabled,depth_draw_always;
// Water like the real thing: rolling swell, many small crossing waves, a dark deep and a clear shallow edge, foam that runs up the shore, and the wake of Sheru's boat.
uniform sampler2D noise:repeat_enable,filter_linear_mipmap; uniform float night=0.; uniform float gold=0.; uniform float wild=0.; uniform float amp=1.; uniform float tm=0.;
uniform vec3 hor:source_color=vec3(.66,.78,.89); uniform vec3 top:source_color=vec3(.16,.4,.72);
uniform vec4 seen[6]; // who or what is in the water near him: place, how far round it one can look in, how dark it is above
uniform vec4 isl[4]; uniform vec4 wake=vec4(0.,-9999.,0.,1.); uniform vec3 wk=vec3(0.);
varying vec3 w; varying float hgt;
const float U=.000261799388; // 2 pi / 24000 m: after 24 km every wave is back at its start
float bx(vec2 p,vec2 a,vec2 b){ vec2 d=abs(p-(a+b)*.5)-(b-a)*.5; return length(max(d,0.))+min(max(d.x,d.y),0.); }
float isle2(vec2 p){ vec2 q=p-vec2(0.,1262.1); float a=atan(q.y,q.x); return length(q)-(165.+6.*sin(3.*a+1.)+2.5*sin(5.*a)); }
// how far it is to the nearest land
float shore(vec2 p){ float d=min(min(bx(p,vec2(-304.,-232.),vec2(516.,464.)),bx(p,vec2(-80.,522.),vec2(80.,632.))),min(bx(p,vec2(-482.,140.),vec2(-362.,280.)),bx(p,vec2(-10.5,632.),vec2(10.5,1100.))));
	d=min(d,isle2(p)-2.); for(int i=0;i<4;i++) d=min(d,(length((p-isl[i].xy)*vec2(1.,isl[i].w))-isl[i].z)); return d; }
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vec2 p=w.xz*U; float f=amp*(1.-smoothstep(70.,115.,length(VERTEX.xz)));
	hgt=.10*sin(780.*p.x+480.*p.y+1.53*tm)+.065*sin(-620.*p.x+1240.*p.y+1.88*tm)+.03*sin(1900.*p.x+900.*p.y+2.3*tm); VERTEX.y+=hgt*f; }
void fragment(){
	vec2 p=w.xz; float fp=max(length(dFdx(p)),length(dFdy(p))); fp*=fp*.18; float dist=length(VERTEX); vec3 n0=texture(noise,p*.006+vec2(tm*.0012,-tm*.0009)).rgb; vec2 q=p+n0.rg*2.;
	// the swell
	vec2 u=p*U; vec2 s=amp*U*(exp(-fp*.057)*.10*vec2(780.,480.)*cos(780.*u.x+480.*u.y+1.53*tm)+exp(-fp*.13)*.065*vec2(-620.,1240.)*cos(-620.*u.x+1240.*u.y+1.88*tm)+exp(-fp*.30)*.03*vec2(1900.,900.)*cos(1900.*u.x+900.*u.y+2.3*tm));
	// smaller and smaller waves, each pushed along by the one before it
	// (waves finer than a point of the screen are left out: they would only flicker and make rings)
	int n=dist<45.?9:(dist<160.?7:(dist<500.?5:3)); float k=.42,a=1.,an=.7,sum=0.,cr=0.; vec2 r=q; vec2 g=vec2(0.);
	for(int i=0;i<n;i++){ vec2 d=vec2(cos(an),sin(an)); float x=dot(r,d)*k+tm*(.9+.42*float(i)); float see=exp(-fp*k*k*3.); float e=mix(.46,exp(sin(x)-1.),see); vec2 h=d*e*cos(x)*a*see; g-=h*k*.30; r-=h*.15/k; sum+=a; cr+=e*a; k*=1.42; a*=.74; an+=2.39996; }
	cr/=sum; float calm=.3+.9*smoothstep(.3,.7,texture(noise,p*.0021-vec2(tm*.0016,0.)).b*.6+n0.b*.4); g*=calm*(.75+.55*amp)*mix(1.,.24,smoothstep(60.,600.,dist)); s+=g*.46; float nr=1.-smoothstep(10.,70.,dist); if(nr>0.) s+=((texture(noise,p*.37+vec2(tm*.035,tm*.021)).rg+texture(noise,p.yx*.71-vec2(tm*.03,-tm*.041)).gr)-1.)*.17*nr; // the small wrinkles the wind makes
	float sh=shore(p); float edge=1.-smoothstep(0.,26.,sh); float near_=1.-smoothstep(0.,7.,sh);
	vec3 deep=mix(vec3(.005,.050,.076),vec3(.010,.098,.122),n0.r); vec3 c=mix(deep,vec3(.03,.24,.25),edge*edge*.8); c=mix(c,vec3(.20,.33,.27),near_*near_*.75);
	c+=vec3(.0,.085,.075)*smoothstep(.45,.9,cr)*(.5+hgt*3.)*(1.-smoothstep(60.,260.,dist)); c=mix(c,vec3(.95,.6,.1)*(.35+.7*cr),gold);
	// foam: at the shore it comes and goes, on open water only when it blows
	float fn=texture(noise,p*.09+s*.5+vec2(tm*.012,0.)).g*.6+texture(noise,p*.31-vec2(0.,tm*.02)).r*.4; float fm=0.;
	float wv=sin(sh*.75-tm*.8+n0.g*9.); fm=max(fm,smoothstep(.72,1.,wv)*near_*smoothstep(.44,.66,fn)*.8); fm=max(fm,(1.-smoothstep(.2,1.5+.5*wv,sh))*smoothstep(.28,.5,fn));
	fm=max(fm,smoothstep(.62,.95,cr*.65+fn*.5)*clamp(wild*.9+(amp-1.)*.5,0.,1.)*(1.-smoothstep(200.,600.,dist)));
	// the wake: two arms and a boiling middle that slowly closes
	if(wk.x>.01){ vec2 b=p-wake.xy; float l=-dot(b,wake.zw); float v=dot(b,vec2(wake.w,-wake.z)); v-=wk.z*l*l*.012; float L=26.+wk.y*9.; if(l>-wk.y*5.&&l<L*2.){ float t=clamp(l/L,0.,2.); float o=abs(v); float arm=wk.y*.9+max(l+wk.y*3.5,0.)*.24; float wd=.35+wk.y*.16+max(l,0.)*.045;
		float A=exp(-pow((o-arm)/wd,2.))*exp(-t*1.5)*smoothstep(-wk.y*5.,-wk.y*2.,l); float M=exp(-pow(v/(wk.y*(.8+t*.7)),2.))*exp(-t*2.1)*smoothstep(-.6,.8,l); float ff=smoothstep(.62-.5*max(A,M),.95-.45*max(A,M),fn+.12); fm=max(fm,ff*clamp(A*1.1+M*1.35,0.,1.)*wk.x); s+=vec2(wake.w,-wake.z)*sign(v)*A*.25*wk.x; } }
	fm*=1.-gold*.6; c=mix(c,vec3(.80,.86,.87),fm*.92);
	vec3 wn=normalize(vec3(-s.x,1.,-s.y)); vec3 vd=normalize(w-CAMERA_POSITION_WORLD);
	ALBEDO=c*(1.-night*.5); SPECULAR=mix(.42,.1,fm); ROUGHNESS=mix(mix(.045,.2,smoothstep(30.,900.,dist)),.8,fm); METALLIC=0.;
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(-s.x,1.,-s.y)),0.)).xyz);
	// far out the water melts into the sky, so there is no edge to be seen
	float z=smoothstep(900.,3700.,dist); ALBEDO*=1.-z; SPECULAR*=1.-z; ROUGHNESS=mix(ROUGHNESS,1.,z); EMISSION=hor*z*.96+c*3.0*(1.-fm)*(1.-gold)*dot(hor,vec3(.33))*(1.-night)*(1.-z)+vec3(.016,.036,.068)*night*(.4+cr*1.3)*(1.-z);
	// near the bank and round a swimmer the water is clear, seen steeply more than seen flat
	float al=mix(.45,1.,smoothstep(-.4,5.2,sh)); for(int i=0;i<6;i++){ float l=length(p-seen[i].xy); al=min(al,mix(seen[i].w,1.,smoothstep(seen[i].z*.45,seen[i].z,l))); }
	al=mix(al,1.,max(pow(1.-clamp(-vd.y,0.,1.),5.),smoothstep(60.,130.,dist))); ALPHA=clamp(max(al,fm),0.,1.);
	if(!FRONT_FACING){ // seen from below: a bright round window straight up, dark mirror all round it
		float win=smoothstep(.52,.80,vd.y+(s.x+s.y)*.55+(cr-.5)*.25); vec3 sky_=mix(hor,top,.25); c=mix(vec3(.012,.16,.19),sky_*1.05+vec3(.0,.05,.05),win); c+=vec3(.35,.5,.46)*pow(clamp(cr*1.25,0.,1.),6.)*(.3+win); c=mix(c,vec3(.85,.95,.95),fm*.35);
		ALBEDO=vec3(0.); SPECULAR=0.; ROUGHNESS=1.; ALPHA=1.; EMISSION=c*(1.-night*.86); }
}
