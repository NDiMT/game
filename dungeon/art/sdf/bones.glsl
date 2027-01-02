// Small bones shared by kit, props and heroes. All in the units of the caller.
// A cheap skull, radius about .25, looks along +z. Material comes with it.
vec2 bn_skull(vec3 q){float b=length(q)-.36;if(b>.15)return vec2(b,M_LIGHT);q.x=abs(q.x);
  float d=sdEll(q-vec3(0.,.05,-.01),vec3(.235,.225,.25));
  d=smin(d,sdRBox(q-vec3(0.,-.17,.08),vec3(.125,.1,.13),.05),.07);
  d=smin(d,sdEll(q-vec3(.15,-.03,.13),vec3(.07,.045,.09)),.04);
  float e=length((q-vec3(.092,.0,.235))*vec3(1.,1.05,.8))-.078;d=smax(d,-e,.02);
  float o=length((q-vec3(0.,-.105,.24))*vec3(1.6,1.,1.))-.045;d=max(d,-o);
  float t=max(abs(abs(q.x)-.045)-.009,max(abs(q.y+.225)-.05,.12-q.z));d=max(d,-t);
  return vec2(d,min(min(e,o),t)<.012?M_VOID:M_LIGHT);}
float bn_long(vec3 p,vec3 a,vec3 b,float r){vec3 d=normalize(b-a),s=normalize(cross(d,vec3(.31,.17,.9)))*r*.8;
  float v=sdCaps(p,a,b,r*.72);v=smin(v,min(length(p-a-s)-r*1.15,length(p-a+s)-r*1.15),r*.8);return smin(v,min(length(p-b-s)-r*1.15,length(p-b+s)-r*1.15),r*.8);}
