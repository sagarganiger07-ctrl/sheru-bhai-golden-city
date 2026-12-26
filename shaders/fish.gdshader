shader_type spatial;
render_mode cull_disabled;
uniform float tm=0.;
void vertex(){ float a=float(INSTANCE_ID)*1.7; VERTEX.x+=sin(tm*11.+a-VERTEX.z*5.)*.075*(.45-VERTEX.z); }
void fragment(){ ALBEDO=COLOR.rgb*mix(1.,.55,step(.0,sin(UV.y*30.))*.5); ROUGHNESS=.35; SPECULAR=.6; }
