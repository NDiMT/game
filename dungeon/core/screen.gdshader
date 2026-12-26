shader_type canvas_item;
// Four tones, ordered dither, outlines. Runs at art resolution, one fragment per art pixel.
uniform sampler2D src : filter_nearest, repeat_disable;
uniform vec3 pal[4] : source_color;
uniform vec2 slide=vec2(0.);    // how far the picture has moved since the start, in art pixels: the dither goes with it
uniform float pain=0.0;         // 0..1 the edge of the picture closes in
uniform float fade=0.0;         // 0..1 to black
uniform float flash=0.0;        // 0..1 to the lightest tone
uniform float gain=1.0;
float bayer(ivec2 p){
	const int B[64]={0,32,8,40,2,34,10,42,48,16,56,24,50,18,58,26,12,44,4,36,14,46,6,38,60,28,52,20,62,30,54,22,3,35,11,43,1,33,9,41,51,19,59,27,49,17,57,25,15,47,7,39,13,45,5,37,63,31,55,23,61,29,53,21};
	return (float(B[(p.y&7)*8+(p.x&7)])+.5)/64.;}
void fragment(){
	ivec2 p=ivec2(FRAGCOORD.xy),s=textureSize(src,0);
	vec3 c=texelFetch(src,p,0).rgb;float v=c.r*gain,d=-log(max(c.g,.004))*18.;
	bool line=false;float dim=1.;
	for(int i=0;i<4;i++){ivec2 q=p+(i==0?ivec2(1,0):i==1?ivec2(-1,0):i==2?ivec2(0,1):ivec2(0,-1));if(q.x<0||q.y<0||q.x>=s.x||q.y>=s.y)continue;
		vec3 e=texelFetch(src,q,0).rgb;float de=-log(max(e.g,.004))*18.;
		if(e.b>.006&&abs(e.b-c.b)>.002&&de<d+.02)line=true;
		else if(de<d-.3-.07*d&&c.b<.006)dim=.4;}
	v*=dim;if(line)v=0.;
	vec2 u=(vec2(p)+.5)/vec2(s)*2.-1.;
	v=mix(v,0.,clamp(pain*(dot(u*u,vec2(.75,.95))*1.2-.12),0.,1.));
	v=mix(v,1.2,flash);v-=fade*1.35;
	float k=floor(clamp(v*3.+bayer(p-ivec2(slide))-.5,0.,3.)+.5);
	COLOR=vec4(k<.5?pal[0]:k<1.5?pal[1]:k<2.5?pal[2]:pal[3],1.);}
