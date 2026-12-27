/* The mesher of dark/arms/bake with several coarse levels, for dark/heroes and dark/hands: fn returns vec3 (distance, material, paint 0..1); every corner also gets how sharp the edge is there (.5 flat, 1 sharp, 0 a groove). Runs in a page. bake({lib,src,fn,box:[x0,y0,z0,x1,y1,z1],cell,tris,scale,at,u}) -> base64 arrays.
   Grid of distances on the GPU -> surface nets -> points pulled onto the surface -> edge collapse -> one material per face ->
   corner normals from the field itself -> ambient occlusion from the field. */
(function(){
const cv=document.querySelector("canvas"),gl=cv.getContext("webgl2");gl.getExtension("EXT_color_buffer_float");
const W=1024;let progs={};
function program(a){const key=a.src+a.fn+(a.ao||"")+(a.sun||"")+(a.shade||"");if(progs[key])return progs[key];
  const vs="#version 300 es\nin vec2 a;void main(){gl_Position=vec4(a,0.,1.);}";
  const fs="#version 300 es\nprecision highp float;precision highp int;uniform sampler2D uPts;uniform int uMode;uniform vec3 uO;uniform float uCell,uAoh,uEdge;uniform ivec3 uN;out vec4 oC;\n"+a.lib+a.src+`
  vec3 F(vec3 p){return ${a.fn}(p);}
  float EP_(){return min(.0025,uCell*.4);}
  vec3 G(vec3 p){vec2 e=vec2(EP_(),-EP_());return normalize(e.xyy*F(p+e.xyy).x+e.yyx*F(p+e.yyx).x+e.yxy*F(p+e.yxy).x+e.xxx*F(p+e.xxx).x+1e-9);}
  float W_(vec3 p){return ${a.ao||a.fn}(p).x;}
  float AO(vec3 p,vec3 n){float o=0.,s=1.;for(int i=1;i<6;i++){float h=uAoh*float(i);o+=(h-W_(p+n*h))/uAoh*.07*s;s*=.72;}return clamp(1.-1.7*o,0.,1.);}
  float WEAR(vec3 p){float h=uEdge,c=F(p).x;vec2 e=vec2(h,0.);float l=F(p+e.xyy).x+F(p-e.xyy).x+F(p+e.yxy).x+F(p-e.yxy).x+F(p+e.yyx).x+F(p-e.yyx).x-6.*c;return clamp(.5+.42*l/h,0.,1.);}
  float SUN(vec3 p){vec3 d=normalize(vec3(${(a.sun||[0,.8,.6]).map(x=>x.toFixed(3)).join()}));float r=1.,t=.1;for(int i=0;i<24;i++){float h=W_(p+d*t);r=min(r,7.*h/t);t+=clamp(h,.05,.3);if(r<.01||t>2.6)break;}return clamp(r,0.,1.);}   // what stands between it and a light above and in front
  void main(){ivec2 f=ivec2(gl_FragCoord.xy);
    if(uMode==0){int i=f.y*${W}+f.x;ivec3 c=ivec3(i%uN.x,(i/uN.x)%uN.y,i/(uN.x*uN.y));if(c.z>=uN.z){oC=vec4(9.);return;}oC=vec4(F(uO+vec3(c)*uCell),0.);return;}
    vec4 q=texelFetch(uPts,f,0);vec3 p=q.xyz;
    if(uMode==1){for(int k=0;k<4;k++){vec3 n=G(p);float d=F(p).x;p-=n*clamp(d,-uCell,uCell)*.9;}oC=vec4(distance(p,q.xyz)<uCell*1.2?p:q.xyz,1.);return;}
    if(uMode==2){vec3 n=G(p);oC=vec4(n,F(p-n*min(.004,uCell*.45)).y);return;}
    if(uMode==4){oC=vec4(WEAR(p),F(p).z,0.,0.);return;}
    vec3 n=G(p);oC=vec4(AO(p,n)*${a.sun?`mix(${(a.shade??.45).toFixed(3)},1.,SUN(p+n*.03))`:"1."},WEAR(p),F(p).z,0.);}`;
  const mk=(t,s)=>{const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(o));return o;};
  const p=gl.createProgram();gl.attachShader(p,mk(gl.VERTEX_SHADER,vs));gl.attachShader(p,mk(gl.FRAGMENT_SHADER,fs));gl.bindAttribLocation(p,0,"a");gl.linkProgram(p);
  if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
  return progs[key]=p;}
const quad=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,quad);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);
function tex(h,data){const t=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,t);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA32F,W,h,0,gl.RGBA,gl.FLOAT,data);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.NEAREST);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.NEAREST);return t;}
function run(a,mode,count,pts,N){const p=program(a),h=Math.ceil(count/W);gl.useProgram(p);
  const U=n=>gl.getUniformLocation(p,n);
  for(const k of ["uTime","uHit","uAtk","uDie","uSpeak","uGrow","uSeed","uFlick"])gl.uniform1f(U(k),a.u[k]||0);gl.uniform1f(U("uIn"),1);
  gl.uniform3f(U("uCam"),0,1.75,6.6);gl.uniform1i(U("uMode"),mode);gl.uniform1f(U("uCell"),a.cell);gl.uniform1f(U("uAoh"),a.aoh||.07);gl.uniform1f(U("uEdge"),a.edge||a.cell*2.);gl.uniform3f(U("uO"),a.box[0],a.box[1],a.box[2]);gl.uniform3i(U("uN"),...N);
  const out=tex(h,null);let inp=null;gl.activeTexture(gl.TEXTURE0);
  if(pts){const d=new Float32Array(W*h*4);d.set(pts);inp=tex(h,d);gl.uniform1i(U("uPts"),0);}
  const fb=gl.createFramebuffer();gl.bindFramebuffer(gl.FRAMEBUFFER,fb);gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,out,0);
  gl.bindTexture(gl.TEXTURE_2D,inp);gl.viewport(0,0,W,h);gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,2,gl.FLOAT,false,0,0);
  const r=new Float32Array(W*h*4);gl.enable(gl.SCISSOR_TEST);
  for(let y=0;y<h;y+=64){gl.scissor(0,y,W,Math.min(64,h-y));gl.drawArrays(gl.TRIANGLES,0,3);gl.finish();}gl.disable(gl.SCISSOR_TEST);
  gl.readPixels(0,0,W,h,gl.RGBA,gl.FLOAT,r);gl.deleteFramebuffer(fb);gl.deleteTexture(out);if(inp)gl.deleteTexture(inp);
  const e=gl.getError();if(e)throw Error("gl "+e);return r;}
function b64(x){const u=new Uint8Array(x.buffer,x.byteOffset,x.byteLength);let s="";for(let i=0;i<u.length;i+=32768)s+=String.fromCharCode.apply(null,u.subarray(i,i+32768));return btoa(s);}
const pack=(P,n)=>{const o=new Float32Array(n*4);for(let i=0;i<n;i++){o[i*4]=P[i*3];o[i*4+1]=P[i*3+1];o[i*4+2]=P[i*3+2];}return o;};

window.bake=function(a){
  const c=a.cell,B=a.box,N=[0,1,2].map(i=>Math.ceil((B[i+3]-B[i])/c)+1),[nx,ny,nz]=N;
  const g=run(a,0,nx*ny*nz,null,N),D=(x,y,z)=>g[4*(x+nx*(y+ny*z))];
  // surface nets
  const id=new Int32Array(nx*ny*nz).fill(-1),P=[],Q=[];
  for(let z=0;z<nz-1;z++)for(let y=0;y<ny-1;y++)for(let x=0;x<nx-1;x++){
    let m=0,sx=0,sy=0,sz=0,k=0;const v=[];for(let i=0;i<8;i++){v[i]=D(x+(i&1),y+(i>>1&1),z+(i>>2));if(v[i]<0)m|=1<<i;}
    if(m===0||m===255)continue;
    for(let i=0;i<8;i++)for(const s of [1,2,4]){const j=i|s;if(j===i)continue;if((v[i]<0)!==(v[j]<0)){const t=v[i]/(v[i]-v[j]);
      sx+=(i&1)+(s===1?t:0);sy+=(i>>1&1)+(s===2?t:0);sz+=(i>>2)+(s===4?t:0);k++;}}
    id[x+nx*(y+ny*z)]=P.length/3;P.push(B[0]+c*(x+sx/k),B[1]+c*(y+sy/k),B[2]+c*(z+sz/k));}
  const I=(x,y,z)=>id[x+nx*(y+ny*z)];
  for(let z=1;z<nz-1;z++)for(let y=1;y<ny-1;y++)for(let x=1;x<nx-1;x++){
    const s=D(x,y,z)<0;
    if(s!==D(x+1,y,z)<0){const q=[I(x,y-1,z-1),I(x,y,z-1),I(x,y,z),I(x,y-1,z)];Q.push(s?q:q.reverse());}
    if(s!==D(x,y+1,z)<0){const q=[I(x-1,y,z-1),I(x-1,y,z),I(x,y,z),I(x,y,z-1)];Q.push(s?q:q.reverse());}
    if(s!==D(x,y,z+1)<0){const q=[I(x-1,y-1,z),I(x,y-1,z),I(x,y,z),I(x-1,y,z)];Q.push(s?q:q.reverse());}}
  let n=P.length/3;if(!n)throw Error("nothing inside the box");
  let r=run(a,1,n,pack(P,n),N),V=new Float64Array(n*3);for(let i=0;i<n;i++)for(let j=0;j<3;j++)V[i*3+j]=r[i*4+j];
  let F=[];for(const q of Q){if(q.some(i=>i<0))continue;const d=(i,j)=>Math.hypot(V[i*3]-V[j*3],V[i*3+1]-V[j*3+1],V[i*3+2]-V[j*3+2]);
    if(d(q[0],q[2])<=d(q[1],q[3]))F.push([q[0],q[1],q[2]],[q[0],q[2],q[3]]);else F.push([q[0],q[1],q[3]],[q[1],q[2],q[3]]);}
  {const up=Array.from({length:n},(_,i)=>i),top=i=>{while(up[i]!==i)i=up[i]=up[up[i]];return i;};for(const f of F){up[top(f[1])]=top(f[0]);up[top(f[2])]=top(f[0]);}   // crumbs of a few faces go
   const ct=new Map();for(const f of F){const t=top(f[0]);ct.set(t,(ct.get(t)||0)+1);}F=F.filter(f=>ct.get(top(f[0]))>=(a.dust??90));}
  const mats=f=>{const m=f.length,c=new Float64Array(m*3);for(let i=0;i<m;i++)for(let j=0;j<3;j++)c[i*3+j]=(V[f[i][0]*3+j]+V[f[i][1]*3+j]+V[f[i][2]*3+j])/3;
    const r=run(a,2,m,run(a,1,m,pack(c,m),N),N),o=new Float32Array(m);for(let i=0;i<m;i++)o[i]=Math.round(r[i*4+3]*4)/4;return o;};
  let A2=run(a,4,n,pack(V,n),N),T=new Float32Array(n*2);for(let i=0;i<n;i++){T[i*2]=A2[i*4];T[i*2+1]=A2[i*4+1];}
  let M=mats(F);const before=F.length;
  const finish=()=>{
  // corners: a normal from just inside the face, so creases stay creases
  const fn=F.length,cp=new Float64Array(fn*9);
  for(let i=0;i<fn;i++){const f=F[i];for(let k=0;k<3;k++)for(let j=0;j<3;j++){const m=(V[f[0]*3+j]+V[f[1]*3+j]+V[f[2]*3+j])/3;cp[i*9+k*3+j]=V[f[k]*3+j]*.86+m*.14;}}
  const cn=run(a,2,fn*3,run(a,1,fn*3,pack(cp,fn*3),N),N);
  const key=new Map(),vo=[],no=[],mo=[],io=new Int32Array(fn*3),S=a.scale,A=a.at;
  for(let i=0;i<fn;i++){const f=F[i];
    const u=[0,1,2].map(j=>V[f[1]*3+j]-V[f[0]*3+j]),w=[0,1,2].map(j=>V[f[2]*3+j]-V[f[0]*3+j]);
    const g=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]],gl_=Math.hypot(...g)||1;
    for(let k=0;k<3;k++){const o=(i*3+k)*4;let v=[cn[o],cn[o+1],cn[o+2]];
      if(!(v[0]*g[0]+v[1]*g[1]+v[2]*g[2]>.35*gl_))v=g.map(x=>x/gl_);
      const s=f[k]*64+M[i]*4,h=key.get(s)||key.set(s,[]).get(s);let j=h.find(j=>{const n=no[j],l=Math.hypot(...n);return (n[0]*v[0]+n[1]*v[1]+n[2]*v[2])>(a.crease||.72)*l;});   // one corner per direction: creases stay, the rest is smooth
      if(j===undefined){j=vo.length;h.push(j);vo.push(f[k]);no.push([...v]);mo.push(M[i]);}else for(let x=0;x<3;x++)no[j][x]+=v[x];io[i*3+(k===1?2:k===2?1:0)]=j;}}   // the engine wants clockwise faces
  for(const v of no){const l=Math.hypot(...v)||1;for(let x=0;x<3;x++)v[x]/=l;}
  const vn=vo.length,vp=new Float64Array(vn*3);for(let i=0;i<vn;i++)for(let j=0;j<3;j++)vp[i*3+j]=V[vo[i]*3+j]+no[i][j]*Math.min(.01,c*.3);
  const ao=run(a,3,vn,pack(vp,vn),N);
  const q=(x,s)=>Math.round(x*s)/s,ov=new Float32Array(vn*3),ok=new Float32Array(vn*3),oc=new Uint8Array(vn*4);
  for(let i=0;i<vn;i++){for(let j=0;j<3;j++){ov[i*3+j]=(V[vo[i]*3+j]-A[j])*S;ok[i*3+j]=no[i][j];}
    oc[i*4]=Math.round(mo[i]*16);oc[i*4+1]=Math.round(ao[i*4]*255);oc[i*4+2]=Math.round(Math.min(1,Math.max(0,ao[i*4+1]))*255);oc[i*4+3]=Math.round(Math.min(1,Math.max(0,ao[i*4+2]))*255);}
  return {n:vn,t:fn,from:before,v:b64(ov),k:b64(ok),c:b64(oc),i:b64(io)};};
  [F,M]=collapse(V,F,M,a.tris,c,T,a.keep??1);if(F.length>a.tris*1.08)[F,M]=collapse(V,F,M,a.tris,c,T,(a.keep??1)*.3,true);const near=finish();
  near.far=[];for(const f of a.far||[]){if(f<F.length*.92){[F,M]=collapse(V,F,M,f,c,T,(a.keep??1)*.2);if(F.length>f*1.08)[F,M]=collapse(V,F,M,f,c,T,0,true);}near.far.push(finish());}
  return near;
};

/* quadric edge collapse; edges between two materials count as creases */
function collapse(V,F,M,target,cell,T,keep,loose=false){
  const n=V.length/3,Qd=new Float64Array(n*10),vf=Array.from({length:n},()=>new Set()),alive=new Uint8Array(F.length).fill(1),ver=new Int32Array(n);let left=F.length;
  const add=(i,a,b,c,d,w)=>{const o=i*10;Qd[o]+=w*a*a;Qd[o+1]+=w*a*b;Qd[o+2]+=w*a*c;Qd[o+3]+=w*a*d;Qd[o+4]+=w*b*b;Qd[o+5]+=w*b*c;Qd[o+6]+=w*b*d;Qd[o+7]+=w*c*c;Qd[o+8]+=w*c*d;Qd[o+9]+=w*d*d;};
  const nor=(a,b,c)=>{const ux=V[b*3]-V[a*3],uy=V[b*3+1]-V[a*3+1],uz=V[b*3+2]-V[a*3+2],wx=V[c*3]-V[a*3],wy=V[c*3+1]-V[a*3+1],wz=V[c*3+2]-V[a*3+2];
    return [uy*wz-uz*wy,uz*wx-ux*wz,ux*wy-uy*wx];};
  const em=new Map();
  F.forEach((f,i)=>{const g=nor(...f),l=Math.hypot(...g)||1e-12,a=g[0]/l,b=g[1]/l,c=g[2]/l,d=-(a*V[f[0]*3]+b*V[f[0]*3+1]+c*V[f[0]*3+2]);
    for(const v of f){vf[v].add(i);add(v,a,b,c,d,l);}
    for(let k=0;k<3;k++){const u=f[k],w=f[(k+1)%3],s=u<w?u*n+w:w*n+u,o=em.get(s);
      if(o===undefined)em.set(s,i);else if(M[o]!==M[i]){const ex=V[w*3]-V[u*3],ey=V[w*3+1]-V[u*3+1],ez=V[w*3+2]-V[u*3+2];let px=ey*c-ez*b,py=ez*a-ex*c,pz=ex*b-ey*a;const q=Math.hypot(px,py,pz)||1;px/=q;py/=q;pz/=q;
        const dd=-(px*V[u*3]+py*V[u*3+1]+pz*V[u*3+2]);add(u,px,py,pz,dd,cell*cell*6);add(w,px,py,pz,dd,cell*cell*6);}}});
  const heap=[];const push=e=>{let i=heap.length;heap.push(e);while(i){const p=i-1>>1;if(heap[p].c<=e.c)break;heap[i]=heap[p];i=p;}heap[i]=e;};
  const pop=()=>{const t=heap[0],e=heap.pop();if(heap.length){let i=0;for(;;){let j=2*i+1;if(j>=heap.length)break;if(j+1<heap.length&&heap[j+1].c<heap[j].c)j++;if(heap[j].c>=e.c)break;heap[i]=heap[j];i=j;}heap[i]=e;}return t;};
  const err=(q,x,y,z)=>q[0]*x*x+2*q[1]*x*y+2*q[2]*x*z+2*q[3]*x+q[4]*y*y+2*q[5]*y*z+2*q[6]*y+q[7]*z*z+2*q[8]*z+q[9];
  const cost=(u,w)=>{const q=[];for(let i=0;i<10;i++)q[i]=Qd[u*10+i]+Qd[w*10+i];const A=V.subarray(u*3,u*3+3),B=V.subarray(w*3,w*3+3);
    let best=[(A[0]+B[0])/2,(A[1]+B[1])/2,(A[2]+B[2])/2],c=err(q,...best);for(const s of [A,B]){const e=err(q,s[0],s[1],s[2]);if(e<c){c=e;best=[s[0],s[1],s[2]];}}
    // the best place of all, when it is near
    const [a,b,d,g,e,f,h,i,j]=q,det=a*(e*i-f*f)-b*(b*i-f*d)+d*(b*f-e*d);
    if(Math.abs(det)>1e-18){const x=-(g*(e*i-f*f)-b*(h*i-f*j)+d*(h*f-e*j))/det,y=-(a*(h*i-j*f)-g*(b*i-f*d)+d*(b*j-h*d))/det,z=-(a*(e*j-h*f)-b*(b*j-h*d)+g*(b*f-e*d))/det;
      if(Math.hypot(x-best[0],y-best[1],z-best[2])<cell*2){const t=err(q,x,y,z);if(t<c){c=t;best=[x,y,z];}}}
    const len=Math.hypot(A[0]-B[0],A[1]-B[1],A[2]-B[2]);const dw=T[u*2]-T[w*2],dp=T[u*2+1]-T[w*2+1];return {c:Math.max(c,0)+len*len*cell*cell*1e-4+keep*(dw*dw+dp*dp)*cell*cell*len*len*.03,p:best};};
  const edge=(u,w)=>{const k=cost(u,w);push({c:k.c,u,w,p:k.p,a:ver[u],b:ver[w]});};
  for(const s of em.keys())edge(Math.floor(s/n),s%n);
  while(left>target&&heap.length){const e=pop(),{u,w}=e;if(ver[u]!==e.a||ver[w]!==e.b)continue;
    // same surface after the join? (link condition, no flipped face)
    const nu=new Set(),nw=new Set();for(const f of vf[u])for(const v of F[f])nu.add(v);for(const f of vf[w])for(const v of F[f])nw.add(v);
    let common=0;for(const v of nu)if(v!==u&&v!==w&&nw.has(v))common++;let nf=0;for(const f of vf[u])if(vf[w].has(f))nf++;if(loose?common>9||nf<1:common!==nf||nf<1)continue;                              // loose: where thin things touch each other the strict rule never ends
    let ok=true;const old=[V[u*3],V[u*3+1],V[u*3+2],V[w*3],V[w*3+1],V[w*3+2]];
    const fs=[...vf[u]].filter(f=>!vf[w].has(f)).concat([...vf[w]].filter(f=>!vf[u].has(f))),nb=fs.map(f=>nor(...F[f]));
    for(let j=0;j<3;j++)V[u*3+j]=V[w*3+j]=e.p[j];
    for(let i=0;i<fs.length&&ok;i++){const a=nb[i],b=nor(...F[fs[i]]),la=Math.hypot(...a),lb=Math.hypot(...b);if(la>1e-12&&a[0]*b[0]+a[1]*b[1]+a[2]*b[2]<.25*la*lb||lb<1e-10)ok=false;}
    if(ok){T[u*2]=(T[u*2]+T[w*2])*.5;T[u*2+1]=(T[u*2+1]+T[w*2+1])*.5;}
    if(!ok){for(let j=0;j<3;j++){V[u*3+j]=old[j];V[w*3+j]=old[3+j];}continue;}
    for(const f of [...vf[w]]){if(vf[u].has(f)){alive[f]=0;left--;for(const v of F[f])vf[v].delete(f);}else{F[f]=F[f].map(v=>v===w?u:v);vf[u].add(f);}}
    vf[w].clear();ver[w]=-1;ver[u]++;for(let i=0;i<10;i++)Qd[u*10+i]+=Qd[w*10+i];
    const nn=new Set();for(const f of vf[u])for(const v of F[f])if(v!==u)nn.add(v);for(const v of nn)edge(Math.min(u,v),Math.max(u,v));}
  const fo=[],mo=[];F.forEach((f,i)=>{if(alive[i]){fo.push(f);mo.push(M[i]);}});return [fo,mo];}
})();
