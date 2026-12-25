shader_type spatial;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D detail:repeat_enable,filter_linear_mipmap_anisotropic; uniform float night=0.; uniform float wet=0.; uniform float snow=0.;
varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float bx(vec2 p,vec2 a,vec2 b){ return step(a.x,p.x)*step(p.x,b.x)*step(a.y,p.y)*step(p.y,b.y); }
float h2(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void fragment(){
	vec2 p=w.xz; vec3 n1=texture(noise,p*.013).rgb, n2=texture(noise,p*.11).rgb, n3=texture(noise,p*.6).rgb; vec3 de=texture(detail,p*.31).rgb, de2=texture(detail,p.yx*.093+.37).rgb; float fine=(de.r-.5)*.8+(de2.r-.5)*.5, blade=(de.g-.5)*1.15+(de2.g-.5)*.7, cem=(de.b-.5)*.55+(de2.b-.5)*.45;
	vec3 grass=mix(vec3(.12,.25,.05),vec3(.27,.40,.10),n1.r)*(.72+.3*n2.b)*(1.+blade); vec3 c=grass; float ro=.95, light=0., gl=0.;
	vec3 asph=vec3(.175,.175,.182)*(.85+.4*n1.b)*(1.+fine*1.3); vec3 pave=vec3(.52,.47,.40)*(.84+.25*n2.r)*(1.+cem);
	vec2 t=abs(fract(p/2.)-.5); float fw=fwidth(p.x)*.5+fwidth(p.y)*.5; float seam=smoothstep(.486-fw*.5,.494+fw*.5,max(t.x,t.y))*clamp(1.3-fw*3.,0.,1.);
	vec2 g=abs(fract(p/70.+.5)-.5)*70.; float city=bx(p,vec2(-290.5,-10.5),vec2(290.5,430.5));
	float road=0., line=0.;
	if(city>.5){
		float d=min(g.x,g.y); vec2 cell=floor(p/70.); float hh=fract((cell.x+7.)*.3819+(cell.y+3.)*.6457+(cell.x+7.)*(cell.y+3.)*.1731);
		if(d<7.){ road=1.; float cross_=step(max(g.x,g.y),7.);
			float al=g.x<g.y?p.y:p.x; float o=g.x<g.y?g.y:g.x;
			if(cross_<.5){ line=step(d,.11)*step(.5,fract(al/6.))*step(12.,o); line=max(line,step(abs(d-6.4),.08)*step(9.5,o));
				float zeb=step(7.8,o)*step(o,10.4)*step(.5,fract(d/1.2)); line=max(line,zeb*.9); }
			light=1.;
		} else if(d<10.5){ c=pave*(1.-seam*.35)*1.05; ro=.8; if(d<7.28) c=vec3(.62,.58,.5); light=1.; }
		else { vec2 b=fract(p/70.)-.5; bool park=(cell.y==0.&&(cell.x==-1.||cell.x==0.))||hh>.86; 
			if(park){ float pt=min(abs(length(b)*70.-11.),abs(abs(b.x)-abs(b.y))*45.); c=pt<1.4?pave*vec3(1.1,1.,.85):grass*1.1; } else { c=mix(pave*.82,vec3(.42,.4,.37),n1.b)*(1.-seam*.28); ro=.75; } }
		vec2 l=vec2(g.x-7.4,abs(fract(p.y/35.)-.5)*35.); gl=exp(-dot(l,l)*.028);
	}
	if(bx(p,vec2(-7.,-30.),vec2(7.,-6.9))>.5||bx(p,vec2(-7.,426.9),vec2(7.,466.))>.5||bx(p,vec2(-7.,520.),vec2(7.,700.))>.5){ road=1.; line=step(abs(p.x),.11)*step(.5,fract(p.y/6.)); }
	if(bx(p,vec2(-304.,203.),vec2(-286.9,217.))>.5||bx(p,vec2(-700.,203.),vec2(-358.,217.))>.5||bx(p,vec2(286.9,133.),vec2(372.,147.))>.5){ road=1.; line=step(abs(p.y-(p.x>0.?140.:210.)),.11)*step(.5,fract(p.x/6.)); }
	if(road>.5){ c=mix(asph,vec3(.82,.8,.72),line*(.88+.5*fine)); ro=.86; }
	// Sheru's compound: lawns, marble drive
	if(bx(p,vec2(-80.,-192.),vec2(80.,-24.))>.5){ vec2 f=p-vec2(0.,-62.); float r=length(f);
		float dr=min(min(abs(p.x)-8.,0.)+step(-100.,-abs(p.y+62.))*0.,0.); bool drive=(abs(p.x)<8.&&p.y>-104.)||(r<21.)||(p.y<-78.&&p.y>-101.&&abs(p.x)<66.);
		vec2 m=abs(fract(p/3.)-.5); float s2=smoothstep(.485,.495,max(m.x,m.y)); vec2 mc=floor(p/3.); float ck=mod(mc.x+mc.y,2.);
		if(drive){ c=mix(vec3(.6,.55,.46),vec3(.42,.35,.26),ck)*(.88+.2*n1.r)*(1.+cem*.55); c=mix(c,vec3(.75,.5,.12),s2*.8); ro=.7; } else { c=grass*vec3(.9,1.25,.8)*(.85+.3*step(.5,fract(p.x/5.))); } gl=max(gl,exp(-r*r*.0015)*.6); }
	{ vec2 q=min(p-vec2(-304.,-232.),vec2(516.,464.)-p); float d=min(q.x,q.y); if(d>0.&&d<6.5&&road<.5){ c=pave*(1.-seam*.35)*1.1; ro=.8; if(d>6.2) c=vec3(.62,.58,.5); } }
	// airport
	if(bx(p,vec2(372.,-205.),vec2(500.,445.))>.5){ bool run=abs(p.x-450.)<15.; bool ap=bx(p,vec2(372.,40.),vec2(436.,200.))>.5||bx(p,vec2(372.,-120.),vec2(436.,-105.))>.5;
		if(run||ap){ c=asph*1.25; ro=.85; float l2=0.; if(run){ l2=step(abs(p.x-450.),.35)*step(.45,fract(p.y/24.)); l2=max(l2,step(abs(abs(p.x-450.)-14.),.3)); l2=max(l2,(step(p.y,-180.)*step(-196.,p.y)+step(420.,p.y)*step(p.y,436.))*step(.5,fract(p.x/2.6))*step(abs(p.x-450.),12.)); vec2 e=vec2(abs(p.x-450.)-14.6,(fract(p.y/12.)-.5)*12.); gl=max(gl,exp(-dot(e,e)*1.2)); } else { l2=step(abs(p.x-404.),.18)*.8; } c=mix(c,ap&&!run?vec3(.8,.6,.1):vec3(.85),l2); } }
	c=mix(c,vec3(.86,.89,.94)*(.85+.2*n2.r),snow*smoothstep(.25,.6,n1.b+n2.r*.4)*(road>.5?.45:1.));
	float pud=wet*smoothstep(.42,.6,n1.r+.12*n2.b); c*=1.-wet*.3; ro=mix(ro,.04+.1*n3.g,max(pud,wet*.35)); 
	if(road<.5&&city<.5) ro=max(ro,.18);
	ALBEDO=c; ROUGHNESS=ro; SPECULAR=mix(.22,.5,wet); NORMAL_MAP=vec3(.5+(de.r-.5)*.3*(1.-pud),.5+(de.b-.5)*.3*(1.-pud),1.); NORMAL_MAP_DEPTH=.6;
	EMISSION=c*vec3(1.,.72,.38)*gl*night*1.7;
}
