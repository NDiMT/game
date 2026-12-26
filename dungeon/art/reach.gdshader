shader_type canvas_item;
// For each of 16 lamps the floor plan of the room: red = reached at the height of a head, green = reached on the ground (low things throw shadows there).
render_mode unshaded,blend_disabled;
uniform sampler2D plan : filter_nearest, repeat_disable;
uniform vec4 lamps[16];
uniform float size;
void fragment(){
	ivec2 t=ivec2(floor(UV*4.));vec4 l=lamps[t.y*4+t.x];vec2 p=fract(UV*4.)*size,o=vec2(0.);
	float g=(texture(plan,p/size).g-.5)*8.;if(g>3.9)g=0.;
	for(int k=0;k<4;k++){
		vec2 e=l.xz+vec2(k<2?-.13:.13,(k&1)==0?-.13:.13);vec2 d=e-p;float n=ceil(length(d)/.16),a=1.,b=1.;
		for(float i=1.;i<n;i++){float f=i/n;vec2 q=texture(plan,(p+d*f)/size).rg;
			if(q.r>.5){a=0.;b=0.;break;}
			if((q.g-.5)*8.>mix(g+.06,l.y,f)+.12)b=0.;}
		o+=vec2(a,b)*.25;}
	COLOR=vec4(o*l.w,0.,1.);}
