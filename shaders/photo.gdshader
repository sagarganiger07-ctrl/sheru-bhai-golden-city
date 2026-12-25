shader_type spatial;
// Sheru and his son: their painted picture, plus cloth weave and hair that stay sharp when the camera is close
uniform sampler2D tex:source_color,filter_linear_mipmap_anisotropic; uniform sampler2D cloth:repeat_enable,filter_linear_mipmap_anisotropic;
void fragment(){
	vec3 c=texture(tex,UV).rgb; float l=dot(c,vec3(.3,.59,.11)); float sat=max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b));
	float suit=smoothstep(.38,.62,l)*smoothstep(.16,.05,sat); vec3 d=texture(cloth,UV*34.).rgb-.5; float hair=texture(cloth,UV*11.).g-.5; float near=clamp(1.6-length(VERTEX)*.16,0.,1.);
	c*=1.+near*mix(hair*.55,d.r*.16,suit); c=mix(vec3(dot(c,vec3(.3,.59,.11))),c,1.12); c=pow(max(c,vec3(0.)),vec3(1.16))*1.04;
	float gold=smoothstep(.12,.3,c.r-c.b)*smoothstep(.12,.3,c.r); float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	ALBEDO=c*(1.+rim*.25); ROUGHNESS=mix(mix(.82,.7,suit),.3,gold); METALLIC=gold*.5; SPECULAR=.25;
}
