shader_type canvas_item;render_mode blend_disabled;
// all fires and torches seen from above, 48 m wide, each with the shadows of what stands round it: out of it the land takes its firelight with one look (light.gdshaderinc pool()). Does not include the light: what draws into a picture must not declare it
uniform sampler2D near_:filter_nearest,repeat_enable;            // a row per fire: what stands nearest in each direction: distance, height of its head over the fire's foot
uniform vec4 f[8];                                               // x, z, reach, height of the flame over its foot
uniform vec4 box;                                                // middle x z, half its width, how many fires
float open_(vec2 d,float l,float row){float a=atan(d.y,d.x)/6.2831853+.5,s=0.,w=.0028+.010/(1.+l);for(int i=-1;i<2;i++){vec2 o=textureLod(near_,vec2(a+float(i)*w,(row+.5)/8.),0.).rg;s+=l<o.r+.28?1.:smoothstep(o.g*1.1,o.g*2.6,l-o.r)*.85;}return s/3.;}
void fragment(){vec2 p=box.xy+(UV-.5)*2.*box.z,way=vec2(0.);float sum=0.;int m=int(box.w);
	for(int i=0;i<8;i++){if(i>=m)break;vec2 d=f[i].xy-p;float R=f[i].z,z=dot(d,d);if(z>R*R*1.44)continue;float l=sqrt(z),k=z/(R*R);
		float q=open_(-d,l,float(i))*smoothstep(1.44,.35,k)*(2.9+R*.34)/(1.+k*3.2+k*k*8.);way+=q*d/sqrt(z+.5625);sum+=q;}
	way/=max(sum,.0001);COLOR=vec4(way*.5+.5,sqrt(min(sum,8.)/8.),1.);}
