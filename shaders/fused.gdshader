shader_type spatial;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec3 paint:source_color=vec3(.9,.87,.8); uniform float gold=0.; uniform float night=0.;
varying vec3 v; varying vec3 nn;
void vertex(){ v=VERTEX; nn=abs(NORMAL); }
void fragment(){
	vec3 c=COLOR.rgb; float lit=UV2.x; float p=UV2.y; float ro=UV.x;
	c=mix(c,paint,p);
	if(lit>3.5){ // real materials for floors, brick and cloth
		vec2 u=nn.y>.6?v.xz:(nn.x>nn.z?v.zy:v.xy);
		if(lit<4.5){ float r=floor(u.y/.16); float o=fract(sin(r*37.7)*91.3); vec2 q=vec2(u.x/1.7+o,u.y/.16); float id=fract(sin(dot(vec2(floor(q.x),r),vec2(12.9,78.2)))*437.5); float g=texture(noise,vec2(u.x*.35+id*7.,u.y*4.)).r; vec2 e=min(fract(q),1.-fract(q))*vec2(1.7,.16); float fw=fwidth(u.y); c*=(.72+.38*id)*(.72+.5*g)*mix(1.,.55,smoothstep(.006,.0,min(e.x,e.y))*clamp(1.-fw*22.,0.,1.)); ro=.28+.3*g; }
		else if(lit<5.5){ vec2 q=abs(fract(u/1.2)-.5); vec2 k=u+.35*vec2(sin(u.y*1.7+u.x*.6),sin(u.x*1.3-u.y*.5)); float vn=abs(sin(k.x*1.9+k.y*1.1+1.3*sin(k.y*.9))); float vein=smoothstep(.05+fwidth(vn),.0,vn)*.7+smoothstep(.35,.0,vn)*.2; vec2 id=floor(u/1.2); c*=(.93+.08*mod(id.x+id.y,2.))*(1.-vein*.2)*mix(1.,.72,smoothstep(.49,.497,max(q.x,q.y))*clamp(1.-fwidth(u.x)*9.,0.,1.)); }
		else if(lit<6.5){ float r=floor(u.y/.13); vec2 q=vec2(u.x/.42+mod(r,2.)*.5,u.y/.13); float id=fract(sin(dot(vec2(floor(q.x),r),vec2(12.9,78.2)))*437.5); vec2 f=min(fract(q),1.-fract(q))*vec2(.42,.13); float k=clamp(1.-fwidth(u.y)*16.,0.,1.); c=mix(c*.95,mix(vec3(.62,.56,.48)*c.r*1.5,c*(.72+.5*id),smoothstep(.004,.011,min(f.x,f.y))),k); }
		else c*=.86+.28*texture(noise,u*3.).g;
	}
	ROUGHNESS=mix(ro,.2,p*gold); METALLIC=mix(UV.y,.75,p*gold);
	float e=0.; if(lit<3.5){ if(lit>2.5) e=1.8; else if(lit>1.5) e=mix(.8,3.2,night); else if(lit>.5) e=mix(.7,2.6,night); }
	ALBEDO=c; EMISSION=c*e; SPECULAR=.5;
}
