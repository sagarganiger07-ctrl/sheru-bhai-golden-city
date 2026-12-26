shader_type spatial;
// the ground of the golden island: wet sand, dry sand, grass, and a stone avenue
uniform sampler2D noise:repeat_enable,filter_linear_mipmap_anisotropic; uniform sampler2D detail:repeat_enable,filter_linear_mipmap_anisotropic; uniform float night=0.; uniform float wet=0.; uniform float snow=0.; uniform float under=0.;
varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float bx(vec2 p,vec2 a,vec2 b){ vec2 d=abs(p-(a+b)*.5)-(b-a)*.5; return max(d.x,d.y); }
void fragment(){
	vec2 p=w.xz; vec3 n1=texture(noise,p*.013).rgb,n2=texture(noise,p*.11).rgb; vec3 de=texture(detail,p*.31).rgb,d2=texture(detail,p.yx*.093+.37).rgb;
	vec2 q=p-vec2(0.,1262.1); float a=atan(q.y,q.x); float e=165.+6.*sin(3.*a+1.)+2.5*sin(5.*a)-length(q);
	vec3 grass=mix(vec3(.12,.25,.05),vec3(.27,.40,.10),n1.r)*(.72+.3*n2.b)*(1.+(de.g-.5)*1.15+(d2.g-.5)*.7);
	vec3 sand=mix(vec3(.62,.50,.33),vec3(.74,.62,.43),n2.r)*(1.+(de.r-.5)*.35+(d2.r-.5)*.25)*(.94+.08*sin(e*2.1+n1.g*14.)); sand=mix(sand,sand*vec3(.52,.5,.48),1.-smoothstep(-.62,-.2,w.y+n2.g*.18));
	vec3 c=mix(sand,grass,smoothstep(26.,31.,e+n1.g*16.+n2.r*5.-9.)); float ro=mix(.95,.35,1.-smoothstep(-.72,-.45,w.y));
	float av=max(bx(p,vec2(-9.,1090.),vec2(9.,1242.)),-9.); av=min(av,bx(p,vec2(-34.,1222.),vec2(34.,1290.))); av=min(av,bx(p,vec2(9.,1168.),vec2(119.,1176.))); av=min(av,abs(length(p-vec2(0.,1172.))-20.)-5.);
	vec2 t=abs(fract(p/2.)-.5); float fw=fwidth(p.x)*.5+fwidth(p.y)*.5; float seam=smoothstep(.486-fw*.5,.494+fw*.5,max(t.x,t.y))*clamp(1.3-fw*3.,0.,1.); vec2 id=floor(p/2.); float h=fract(sin(dot(id,vec2(12.9,78.2)))*437.5);
	if(av<0.){ c=mix(vec3(.60,.55,.47),vec3(.72,.67,.58),h)*(.86+.2*n2.r)*(1.+(de.b-.5)*.4)*(1.-seam*.38); if(av>-.55) c=vec3(.72,.46,.12)*(.9+.2*n2.r); ro=.55; }
	c=mix(c,vec3(.86,.89,.94)*(.85+.2*n2.r),snow*smoothstep(.25,.6,n1.b+n2.r*.4)); c*=1.-wet*.3; ro=mix(ro,.2,wet*.5);
	float gl=exp(-pow((abs(p.x)-12.)*.12,2.))*step(p.y,1236.)*exp(-pow((fract((p.y-1108.)/22.)-.5)*3.2,2.)); 
	c=mix(c,vec3(.010,.085,.105),smoothstep(-1.2,-4.6,w.y)*(1.-under));
	ALBEDO=c; ROUGHNESS=ro; SPECULAR=.3; NORMAL_MAP=vec3(.5+(de.r-.5)*.3,.5+(de.b-.5)*.3,1.); NORMAL_MAP_DEPTH=.6; EMISSION=c*vec3(1.,.72,.38)*gl*night*1.3;
}
