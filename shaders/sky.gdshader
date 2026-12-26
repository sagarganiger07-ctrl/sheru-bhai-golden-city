shader_type sky;
uniform vec3 top:source_color; uniform vec3 hor:source_color; uniform vec3 suncol:source_color;
uniform vec3 sund=vec3(0,1,0); uniform float night=0.; uniform float cloud=.4; uniform float dark=0.; uniform float tm=0.;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap;
void sky(){
	vec3 d=EYEDIR; float h=max(d.y,0.); vec3 c=mix(hor,top,pow(h,.45));
	float s=max(dot(d,sund),0.); c+=suncol*(pow(s,6.)*.25+pow(s,60.)*.35)*(1.-night)*(1.-dark*.8);
	if(!AT_CUBEMAP_PASS){ c+=suncol*smoothstep(.9992,.9996,s)*6.*(1.-night)*(1.-dark);
		vec3 md=normalize(vec3(-sund.x,abs(sund.y)*.8+.35,-sund.z)); float m=max(dot(d,md),0.); c+=vec3(.95,.95,.85)*(smoothstep(.9988,.9992,m)+pow(m,300.)*.25)*night*(1.-dark);
		vec2 q=d.xz/(abs(d.y)+.35)*3.; float st=texture(noise,q*2.3).g; c+=vec3(smoothstep(.86,.97,st))*night*smoothstep(.02,.3,d.y)*(1.-dark); }
	if(d.y>.015){ vec2 u=d.xz/(d.y+.12)*.09; float n=texture(noise,u+tm*.0012).r*.65+texture(noise,u*3.1-tm*.002).r*.35;
		float a=smoothstep(.78-cloud*.55,.98-cloud*.42,n)*smoothstep(.015,.16,d.y); vec3 cc=mix(hor*.75+vec3(.35)*(1.-night)*(1.-dark*.7),suncol,.25*(1.-night)*(1.-dark)); cc*=mix(1.05,.62,smoothstep(.5,.85,n)*(.4+dark*.6)); c=mix(c,cc,a*(AT_CUBEMAP_PASS?.15:.9)); }
	if(d.y<0.) c=mix(c,hor*.55,smoothstep(-.12,-.4,d.y));
	COLOR=c;
}
