shader_type spatial;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap_anisotropic;
void fragment(){
	float x=UV.x, z=UV.y, y=UV2.x, fur=clamp(UV2.y,0.,1.); float px=x+y*.8;
	float near=clamp(1.5-length(VERTEX)*.09,0.,1.);
	float a=texture(noise,vec2(px*3.4+z*.4,z*.5)).g-.5, b=texture(noise,vec2(px*1.5-z*.3,z*.28)).b-.5, big=texture(noise,vec2(px,z)*.8).r-.5;
	float k=mix(big*.22,(a*.5+b*.4)*near+big*.18,fur); vec3 c=pow(max(COLOR.rgb,vec3(0.)),vec3(.5))*.92*(1.+k);
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.); ALBEDO=c+c*rim*mix(.12,.55,fur); ROUGHNESS=mix(.85,.75,fur); SPECULAR=.25;
}
