shader_type spatial;
uniform sampler2D noise:repeat_enable,filter_linear_mipmap; uniform sampler2D signs:filter_linear_mipmap_anisotropic; uniform float night=0.; varying vec3 v; varying vec3 n; varying flat vec2 o;
float h(vec2 p){ return fract(sin(dot(p,vec2(12.98,78.23)))*43758.54); }
void vertex(){ v=VERTEX; n=NORMAL; o=MODEL_MATRIX[3].xz; }
void fragment(){ vec3 a=abs(n); vec2 u=a.x>a.z?v.zy:v.xy; float side=step(a.y,.5); float c=floor(u.x/3.1); float f=fract(u.x/3.1)*3.1; float r=h(vec2(c+(n.x+n.z>0.?7.:0.),floor(o.x*.13+o.y*.071+.5))); float fw=fwidth(u.x);
	float g=smoothstep(.16-fw,.16+fw,f)*smoothstep(2.94+fw,2.94-fw,f)*step(.45,u.y)*step(u.y,3.0)*side; float sign_=step(3.2,u.y)*step(u.y,4.05)*side*step(.12,f)*step(f,2.98);
	vec3 pal=r<.2?vec3(.55,.05,.06):r<.4?vec3(.05,.22,.16):r<.6?vec3(.07,.12,.35):r<.8?vec3(.6,.36,.05):vec3(.3,.08,.24);
	vec2 q=vec2(f/3.1+c,u.y*.4); vec3 inn=mix(vec3(.55,.36,.18),vec3(.85,.68,.42),texture(noise,q*.9).r)*(.45+.55*smoothstep(3.,.6,u.y)); float sh=step(.12,fract(u.y*1.55))*.45+.55; inn*=sh*(.6+.7*texture(noise,q*vec2(2.7,.3)).g);
	float sx=clamp((f-.2)/2.7,0.,1.), sy=clamp((4.02-u.y)/.79,0.,1.); if(n.z<-.5||n.x>.5) sx=1.-sx; float wd=floor(r*7.99); float letters=textureGrad(signs,(vec2(mod(wd,2.),floor(wd*.5))+vec2(sx,sy))/vec2(2.,4.),dFdx(u)/vec2(5.4,3.2),dFdy(u)/vec2(5.4,3.2)).r;
	vec3 col=mix(vec3(.36,.32,.27)*(.8+.4*texture(noise,u*.3).r),inn*.42,g); col=mix(col,mix(pal,vec3(.95,.85,.6),letters),sign_);
	ALBEDO=col; ROUGHNESS=mix(.8,.08,g); SPECULAR=.55; EMISSION=(inn*vec3(1.,.8,.5)*g*step(.18,r)*1.1+mix(pal*.5,vec3(1.,.85,.5),letters)*sign_*1.1)*(night*.95+.06); }
