shader_type spatial;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap; uniform sampler2D detail:repeat_enable,filter_linear_mipmap_anisotropic; uniform float night=0.; varying vec3 v; varying vec3 n; varying flat float id; varying vec3 tint;
float h(vec3 p){ return fract(sin(dot(p,vec3(12.98,78.23,37.71)))*43758.54); }
void vertex(){ v=VERTEX*vec3(1.,length(MODEL_MATRIX[1].xyz),1.); n=NORMAL; tint=COLOR.rgb; id=h(MODEL_MATRIX[3].xyz*.01); }
void fragment(){ vec3 a=abs(n); vec2 u=a.x>a.z?v.zy:v.xy; float side=step(a.y,.5); vec2 s=vec2(2.4,3.4); vec2 c=floor(u/s), f=fract(u/s);
	float fw=fwidth(u.x)*1.2; float win=smoothstep(.13,.13+fw,f.x)*smoothstep(.87,.87-fw,f.x)*smoothstep(.2,.2+fw,f.y)*smoothstep(.86,.86-fw,f.y)*side*step(.4,v.y);
	float fade=clamp(1.-fw*.9,0.,1.); win=mix(.42*side*step(.4,v.y),win,fade);
	float r=h(vec3(c,floor(id*91.)+(n.x+n.z>0.?3.:0.))); float nz=texture(noise,u*.05).r*.3+texture(noise,u*.4).g*.15;
	vec3 wall=tint*(.78+nz)*(1.+(texture(detail,u*.27).b-.5)*.5); wall*=mix(1.,.86,step(.94,f.y)*fade); wall*=mix(1.,.72,smoothstep(.0,.05,f.y)*smoothstep(.2,.14,f.y)*fade*.0+smoothstep(.09,.13,f.x)*smoothstep(.2,.13,f.x)*fade*(1.-win)*.6); vec2 fr=abs(f-vec2(.5,.53)); float mull=max(smoothstep(.02+fw*.5,.012,abs(f.x-.5)),smoothstep(.016+fw*.5,.01,abs(f.y-.62)))*win*fade; wall*=1.-.18*smoothstep(3.,0.,v.y); vec3 gls=mix(vec3(.05,.08,.12),vec3(.12,.17,.22),r);
	float room=step(.62,h(vec3(c.yx,floor(id*37.)))); gls=mix(gls,vec3(.42,.36,.28)*(.4+.6*f.y),room*.35*fade); win*=1.-mull; ALBEDO=mix(mix(wall,vec3(.2,.17,.13),mull),gls,win); ROUGHNESS=mix(.75,.06,win); METALLIC=win*.25; SPECULAR=.6;
	EMISSION=vec3(1.,.72,.38)*win*step(.52,r)*night*(.5+r*.8); }
