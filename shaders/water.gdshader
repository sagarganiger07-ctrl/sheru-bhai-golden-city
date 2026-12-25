shader_type spatial;
render_mode cull_back;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap; uniform float night=0.; uniform float gold=0.; uniform float wild=0.; varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec2 p=w.xz; vec2 a=texture(noise,p*.022+vec2(TIME*.011,TIME*.017)).rg, b=texture(noise,p*.07-vec2(TIME*.02,-TIME*.013)).gb; a=textureLod(noise,p*.022+vec2(TIME*.011,TIME*.017),4.5).rg; b=textureLod(noise,p*.05-vec2(TIME*.02,-TIME*.013),4.5).gb; float far=clamp(1.-length(VERTEX)/260.,.2,1.); vec2 k=p+3.*a; vec2 n=(a+b-1.)*.5*far+far*(.10*vec2(sin(k.x*.9+k.y*.5+TIME*1.1),sin(k.y*1.1-k.x*.4+TIME*.9))+.07*vec2(sin(k.x*2.3-k.y*1.4+TIME*1.7),cos(k.y*2.7+k.x*1.2+TIME*1.5))+.05*clamp(1.-length(VERTEX)/60.,0.,1.)*vec2(sin(k.x*5.1+k.y*3.3+TIME*2.6),sin(k.y*5.7-k.x*2.9+TIME*2.3)));
	float f=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.); ALBEDO=mix(mix(vec3(.012,.15,.20),vec3(.07,.36,.42),a.x*.7+f*.3),vec3(.95,.6,.1)*(.55+.6*a.x),gold)*(1.-night*.6); ALBEDO+=vec3(.5)*smoothstep(.80-wild*.16,.92-wild*.1,a.x*.55+b.x*.45)*(1.-night*.8);
	ROUGHNESS=.07; SPECULAR=.7; NORMAL_MAP=vec3(.5+n*(.42+wild*.5),1.); NORMAL_MAP_DEPTH=.7; }
