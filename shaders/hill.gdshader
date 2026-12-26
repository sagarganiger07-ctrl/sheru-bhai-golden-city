shader_type spatial;
// the green hills in the sea: a sandy foot, grass on the gentle parts, bare rock where it is steep
uniform sampler2D noise:repeat_enable,filter_linear_mipmap; uniform sampler2D detail:repeat_enable,filter_linear_mipmap; uniform float wet=0.; uniform float snow=0.; uniform float under=0.;
varying vec3 w; varying vec3 wn;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec2 p=w.xz; vec3 n1=texture(noise,p*.009).rgb,n2=texture(noise,p*.07).rgb; vec3 de=texture(detail,p*.27).rgb,d2=texture(detail,p.yx*.061+.37).rgb; float up=normalize(wn).y;
	vec3 grass=mix(vec3(.10,.22,.05),vec3(.25,.37,.10),n1.r*.7+n2.r*.3)*(.74+.3*n2.b)*(1.+(de.g-.5)*1.1+(d2.g-.5)*.8);
	vec2 s=vec2(abs(wn.x)>abs(wn.z)?p.y:p.x,w.y); float r1=texture(noise,s*vec2(.02,.075)).r,r2=texture(detail,s*vec2(.11,.19)).g; vec3 rock=mix(vec3(.25,.23,.20),vec3(.47,.43,.37),r1)*(.62+.76*r2);
	vec3 sand=mix(vec3(.60,.49,.33),vec3(.73,.61,.43),n2.r)*(1.+(de.r-.5)*.35); sand=mix(sand,sand*.52,1.-smoothstep(-.62,-.1,w.y+n2.g*.2));
	vec3 c=mix(grass,rock,smoothstep(.70,.56,up+(n2.g-.5)*.3)); c=mix(c,sand,1.-smoothstep(.3,2.,w.y+n1.g*2.-1.));
	c=mix(c,vec3(.86,.89,.94)*(.85+.2*n2.r),snow*smoothstep(.45,.75,up+n2.r*.2)); c*=1.-wet*.3;
	c=mix(c,vec3(.010,.085,.105),smoothstep(-.78,-1.,w.y)*(1.-under));
	ALBEDO=c; ROUGHNESS=mix(.95,.45,wet*.6); SPECULAR=.25;
}
