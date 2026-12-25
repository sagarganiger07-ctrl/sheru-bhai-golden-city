shader_type spatial;
render_mode cull_disabled;
uniform vec3 paint:source_color=vec3(.9,.87,.8); uniform float gold=0.; uniform float night=0.;
void fragment(){
	vec3 c=COLOR.rgb; float lit=UV2.x; float p=UV2.y;
	c=mix(c,paint,p); ROUGHNESS=mix(UV.x,.2,p*gold); METALLIC=mix(UV.y,.75,p*gold);
	float e=0.; if(lit>2.5) e=1.8; else if(lit>1.5) e=mix(.8,3.2,night); else if(lit>.5) e=mix(.7,2.6,night);
	ALBEDO=c; EMISSION=c*e; SPECULAR=.5;
}
