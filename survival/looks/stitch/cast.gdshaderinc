// what the lamp's picture needs: it must not name that picture itself
global uniform vec4 s_from;global uniform vec4 s_span;global uniform float s_time;
vec4 picture(vec3 p){vec3 d=p-s_from.xyz;float r=length(d.xz),a=atan(d.x,d.z)+s_span.x;a-=6.2831853*floor(a/6.2831853+.5);return vec4(a/s_span.y,((d.y/max(r,.05))-s_span.z)/(s_span.w-s_span.z)*2.-1.,r/90.,r);}
vec3 wave(vec3 p,float w){float t=s_time;return vec3(sin(t*1.15+p.x*.35+p.z*.22)*.7+sin(t*2.7+p.x*1.3+p.y)*.3,sin(t*1.9+p.z*.8+p.x)*.18,cos(t*1.4+p.z*.4)*.4)*w*w*.22;}
