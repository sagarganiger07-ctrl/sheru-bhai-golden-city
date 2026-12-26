shader_type spatial;
render_mode cull_disabled,shadows_disabled;
// the bottom of the river and the banks under water: sand, stones, and moving nets of light
uniform sampler2D noise:repeat_enable,filter_linear_mipmap; uniform sampler2D detail:repeat_enable,filter_linear_mipmap; uniform float night=0.; uniform float under=0.; uniform float tm=0.; uniform float stone=0.;
varying vec3 w; varying vec3 wn;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz); }
void fragment(){
	const vec3 dk=vec3(.010,.085,.105);
	if(under<.5&&w.y<-4.8){ ALBEDO=dk; ROUGHNESS=1.; SPECULAR=0.; } else {
	vec2 p=w.xz; vec3 n1=texture(noise,p*.021).rgb,n2=texture(noise,p*.17).rgb,de=texture(detail,p*.22).rgb;
	vec3 sand=mix(vec3(.50,.44,.30),vec3(.66,.58,.41),n1.r)*(.86+.2*sin(p.x*1.9+n1.g*22.+p.y*.7)*.35)*(1.+(de.r-.5)*.5);
	vec3 rock=mix(vec3(.30,.29,.26),vec3(.50,.47,.40),n2.r)*(1.+(de.g-.5)*.9); rock=mix(rock,vec3(.13,.24,.10),smoothstep(.5,.72,n1.b)*smoothstep(-.4,-2.,w.y)*.8);
	vec3 c=mix(sand,rock,max(stone*smoothstep(-9.6,-7.4,w.y),smoothstep(.62,.7,n2.g)*.55)); c*=mix(1.,.62,smoothstep(-.35,-.7,w.y)*(1.-under));
	// from above, deep things sink into the dark of the water
	c=mix(c,dk,smoothstep(-1.2,-4.6,w.y)*(1.-under));
	vec2 q=p*.16; float a=texture(noise,q+vec2(tm*.021,tm*.013)).r,b=texture(noise,q*1.27-vec2(tm*.017,-tm*.019)).g; float ca=pow(max(0.,1.-abs(a-b)*3.2),7.);
	ALBEDO=c; ROUGHNESS=.95; SPECULAR=.1; EMISSION=c*ca*1.1*under*(1.-night)*smoothstep(-12.,-1.,w.y);
	}
}
