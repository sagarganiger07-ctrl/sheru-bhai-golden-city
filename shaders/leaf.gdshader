shader_type spatial;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap; varying vec3 w; varying vec3 wn;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); VERTEX+=vec3(sin(TIME*1.3+w.x*.4),0.,cos(TIME*1.1+w.z*.4))*.02*max(VERTEX.y-1.,0.); }
void fragment(){ vec3 a=abs(wn); vec2 u=a.y>max(a.x,a.z)?w.xz:(a.x>a.z?w.zy:w.xy); vec3 n1=texture(noise,u*.35).rgb, n2=texture(noise,u*1.05).rgb, n3=texture(noise,u*.16).rgb;
	float l=n1.g*.55+n2.b*.45; float f=dot(NORMAL,VIEW); float d=length(VERTEX); if(d<90.&&f<.52&&l<.62-f*.55) discard;
	vec3 c=mix(vec3(.035,.085,.015),vec3(.17,.30,.05),smoothstep(.3,.72,l)); c=mix(c,vec3(.26,.33,.07),smoothstep(.62,.8,n3.r)*.5); c*=.55+.6*smoothstep(-.7,.8,wn.y);
	ALBEDO=c; ROUGHNESS=.85; SPECULAR=.2; vec3 t=(n1-.5)*1.3+(n2-.5)*.9; NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(t,0.)).xyz*.8); BACKLIGHT=vec3(.08,.12,.02); }
