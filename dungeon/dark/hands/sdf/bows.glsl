// The bows. The string rests BZ behind the grip, its ends at height BL. L = 1 the bow of antlers, 2 the longbow
float way_(float y){float t=y/BL;return -.032*sin(min(t*1.6,1.)*3.1416)*(1.-t)+BZ*t*t*1.02-.012*smoothstep(.93,1.06,t)*3.;}
vec3 arrow(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,.012,0.);float tip=BZ-.70*(LONG?1.16:1.);r=A(r,max(length(q.xy)-.0042,max(q.z-BZ-.004,tip-q.z))*.9,WOOD,.2);
  float z=q.z-tip;vec2 e=abs(q.xy);float w=.0135*clamp((z+.040)/.050,0.,1.);r=A(r,max(max(e.y-w,e.x-.0035*clamp((z+.045)/.03,0.,1.)),max(-.042-z,z-.018+.5*e.y*0.))*.7,IRON,.0);r=A(r,max(length(q.xy)-.0062,abs(z-.022)-.012),IRON,.1);
  float a=atan(q.x,q.y),s=2.0944;a=mod(a+s*.5,s)-s*.5;vec2 k=vec2(sin(a),cos(a))*length(q.xy);r=A(r,max(max(abs(k.x)-.0010-.0004,k.y-.0165*smoothstep(BZ-.115,BZ-.060,q.z)-.004),max(BZ-.115-q.z,q.z-BZ+.018-.3*k.y))*.7,CLOTHC,.2);r=A(r,max(length(q.xy)-.0056,abs(q.z-BZ+.120)-.006),CLOTHB,.2);return r;}
vec3 str_(vec3 p,float s){vec3 r=N3();vec3 q=vec3(p.x,p.y*s,p.z-BZ);r=A(r,max(length(q.xz)-.0024,max(-q.y,q.y-BL))*.9,CLOTHC,.05);r=A(r,max(length(q.xz)-.0036,min(q.y-.055,abs(q.y-BL+.02)-.02)),CLOTHB,.1);return r;}
vec3 su(vec3 p){return str_(p,1.);} vec3 sd(vec3 p){return str_(p,-1.);}
