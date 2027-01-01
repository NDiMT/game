shader_type canvas_item;
// the pictures of things on the interface: the same bent light as the land, unbent here; out of picture.sheet()
void fragment(){vec4 t=texture(TEXTURE,UV);vec3 c=t.rgb*t.rgb;c/=max(1.-c,.004);c=1.-exp(-c*1.5);float y=dot(c,vec3(.3,.58,.12));c=mix(vec3(y),c,1.15);COLOR=vec4(pow(clamp(c,0.,1.),vec3(.4545)),t.a)*COLOR;}
