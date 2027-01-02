shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
// A spark: a line one art pixel wide from where it is to where it was. INSTANCE_CUSTOM = light, a = 1 a mote that only hangs there
varying flat vec3 col;
void vertex(){vec3 p=MODEL_MATRIX[3].xyz,q=p-MODEL_MATRIX[0].xyz;vec4 a=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(p,1.)),b=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(q,1.));col=INSTANCE_CUSTOM.rgb;vec2 art=VIEWPORT_SIZE;float s=length(MODEL_MATRIX[1].xyz);
	if(a.w<.15||b.w<.15)POSITION=vec4(2.,2.,2.,1.);else{vec2 u=floor(a.xy/a.w*art*.5)+.5,e=floor(b.xy/b.w*art*.5)+.5,d=e-u;float l=length(d);d=l>.5?d/l:vec2(1.,0.);vec2 n=vec2(-d.y,d.x);float w=max(.55,s*abs(PROJECTION_MATRIX[1][1])*art.y*.5/a.w);
		vec2 v=mix(u-d*w,e+d*w,VERTEX.x+.5)+n*VERTEX.y*2.*w;vec4 c=VERTEX.x<0.?a:b;POSITION=vec4(v/(art*.5)*c.w,c.z,c.w);}}
void fragment(){vec3 c=col*(1.-.75*UV.x);ALBEDO=sqrt(c/(1.+c))*.9;}
