// Sculpting by distance functions, and from them: an even skin (surface nets), a thinner mesh (quadrics), and per corner: normal, occlusion, thickness, material.
import fs from "node:fs";
const H=Math.hypot,mx=Math.max,mn=Math.min,ab=Math.abs;
export const lin=h=>{const n=typeof h==="string"?parseInt(h.slice(1),16):h;return [n>>16&255,n>>8&255,n&255].map(c=>{c/=255;return c<=.04045?c/12.92:((c+.055)/1.055)**2.4;});};
export const mixc=(a,b,t)=>{t=mx(0,mn(1,t));return [0,1,2].map(i=>a[i]+(b[i]-a[i])*t);};
export const ss=(a,b,x)=>{x=mx(0,mn(1,(x-a)/(b-a)));return x*x*(3-2*x);};
// --- shapes: {f, b:[x,y,z,r]} ---
const S=(f,b)=>({f,b});
export const ball=(x,y,z,r)=>S((a,b,c)=>H(a-x,b-y,c-z)-r,[x,y,z,r]);
export const egg=(x,y,z,rx,ry,rz)=>S((a,b,c)=>{const p=(a-x),q=(b-y),s=(c-z),k0=H(p/rx,q/ry,s/rz),k1=H(p/(rx*rx),q/(ry*ry),s/(rz*rz));return k1<1e-9?-mn(rx,ry,rz):k0*(k0-1)/k1;},[x,y,z,mx(rx,ry,rz)]);
// round cone from a (radius r1) to b (r2)
export const limb=(a,b,r1,r2=r1)=>{const d=[b[0]-a[0],b[1]-a[1],b[2]-a[2]],l=d[0]**2+d[1]**2+d[2]**2||1e-9;const L=Math.sqrt(l),sl=(r1-r2)/L,cs=Math.sqrt(mx(1e-6,1-sl*sl));
  return S((x,y,z)=>{const p=x-a[0],q=y-a[1],s=z-a[2],t=(p*d[0]+q*d[1]+s*d[2])/L,o=Math.sqrt(mx(0,p*p+q*q+s*s-t*t)),k=mx(0,mn(1,(t+o*sl/cs)/L));return H(o,t-k*L)-(r1+(r2-r1)*k);},
  [(a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2,L/2+mx(r1,r2)]);};
export const box=(x,y,z,hx,hy,hz,r=.01)=>S((a,b,c)=>{const p=ab(a-x)-hx+r,q=ab(b-y)-hy+r,s=ab(c-z)-hz+r;return H(mx(p,0),mx(q,0),mx(s,0))+mn(mx(p,q,s),0)-r;},[x,y,z,H(hx,hy,hz)]);
// upright cylinder / cone with rounded edge
export const drum=(x,y,z,r,h,e=.01,r2=r)=>S((a,b,c)=>{const t=mx(0,mn(1,(b-y+h)/(2*h))),R=r+(r2-r)*t,p=(H(a-x,c-z)-R+e)*(r===r2?1:1/Math.sqrt(1+((r2-r)/(2*h))**2)),q=ab(b-y)-h+e;return H(mx(p,0),mx(q,0))+mn(mx(p,q),0)-e;},[x,y,z,H(mx(r,r2),h)]);
export const ring=(x,y,z,R,r,ry=r)=>S((a,b,c)=>{const q=H(a-x,c-z)-R,w=(b-y)*r/ry;return (H(q,w)-r)*mn(1,ry/r);},[x,y,z,R+mx(r,ry)]);
export const tube=(pts,rs)=>{const rr=typeof rs==="number"?()=>rs:rs,n=pts.length,ls=[];for(let i=0;i<n-1;i++)ls.push(limb(pts[i],pts[i+1],rr(i/(n-1)),rr((i+1)/(n-1))));return all(...ls);};
export const bez=(a,b,c,d,n=10)=>{const o=[];for(let i=0;i<=n;i++){const t=i/n,u=1-t;o.push([0,1,2].map(j=>u*u*u*a[j]+3*u*u*t*b[j]+3*u*t*t*c[j]+t*t*t*d[j]));}return o;};
// a flat drawing f2(x,y), made thick along z, rounded edge e
export const plate=(f2,h,R,e=.01)=>S((x,y,z)=>{const p=f2(x,y)+e,q=ab(z)-h+e;return H(mx(p,0),mx(q,0))+mn(mx(p,q),0)-e;},[0,0,0,H(R,h)]);
export const spin=(f2,R)=>S((x,y,z)=>f2(H(x,z),y),[0,0,0,R]);
const box_=(l)=>{let c=[0,0,0];const q=l.filter(s=>s.b);if(q.length<l.length)return null;for(const s of q)for(let i=0;i<3;i++)c[i]+=s.b[i]/q.length;let r=0;for(const s of q)r=mx(r,H(s.b[0]-c[0],s.b[1]-c[1],s.b[2]-c[2])+s.b[3]);return [...c,r];};
export const smin=(a,b,k)=>{if(k<=0)return mn(a,b);const h=mx(k-ab(a-b),0)/k;return mn(a,b)-h*h*k*.25;};
export const all=(...l)=>S((x,y,z)=>{let d=1e9;for(const s of l){if(s.b){const q=H(x-s.b[0],y-s.b[1],z-s.b[2])-s.b[3];if(q>d)continue;}d=mn(d,s.f(x,y,z));}return d;},box_(l));
export const blend=(k,...l)=>S((x,y,z)=>{let d=1e9;for(const s of l){if(s.b){const q=H(x-s.b[0],y-s.b[1],z-s.b[2])-s.b[3];if(q>d+k)continue;}d=smin(d,s.f(x,y,z),k);}return d;},(b=>b&&[b[0],b[1],b[2],b[3]+k*.25])(box_(l)));
export const cut=(a,b,k=0)=>S((x,y,z)=>-smin(-a.f(x,y,z),b.f(x,y,z),k),a.b);
export const both=(a,b,k=0)=>S((x,y,z)=>-smin(-a.f(x,y,z),-b.f(x,y,z),k),a.b);
export const shell=(a,t)=>S((x,y,z)=>ab(a.f(x,y,z)+t*.5)-t*.5,a.b);
export const fat=(a,t)=>S((x,y,z)=>a.f(x,y,z)-t,a.b&&[a.b[0],a.b[1],a.b[2],a.b[3]+t]);
export const plane=(nx,ny,nz,h)=>{const l=H(nx,ny,nz);return S((x,y,z)=>(x*nx+y*ny+z*nz)/l-h,null);};
export const warp=(a,g,slack=.1,s=.8)=>S((x,y,z)=>{const q=g(x,y,z);return a.f(q[0],q[1],q[2])*s;},a.b&&[a.b[0],a.b[1],a.b[2],a.b[3]+slack]);
export const bump=(a,g,amp)=>S((x,y,z)=>{const d=a.f(x,y,z);return d>amp*3?d-amp:d+g(x,y,z);},a.b&&[a.b[0],a.b[1],a.b[2],a.b[3]+amp]);
export const M=(rx=0,ry=0,rz=0)=>{const[a,b,c]=[rx,ry,rz].map(v=>v*Math.PI/180),[sx,sy,sz]=[a,b,c].map(Math.sin),[cx,cy,cz]=[a,b,c].map(Math.cos);
  return [[cy*cz+sy*sx*sz,-cy*sz+sy*sx*cz,sy*cx],[cx*sz,cx*cz,-sx],[-sy*cz+cy*sx*sz,sy*sz+cy*sx*cz,cy*cx]];};  // Y*X*Z
export const mul=(m,p)=>m.map(r=>r[0]*p[0]+r[1]*p[1]+r[2]*p[2]);
export const put=(a,pos,rot=[0,0,0],s=1)=>{const m=Array.isArray(rot[0])?rot:M(...rot),[X,Y,Z]=pos;const b=a.b&&(c=>[c[0]*s+X,c[1]*s+Y,c[2]*s+Z,a.b[3]*s])(mul(m,a.b));
  return S((x,y,z)=>{x-=X;y-=Y;z-=Z;return a.f((m[0][0]*x+m[1][0]*y+m[2][0]*z)/s,(m[0][1]*x+m[1][1]*y+m[2][1]*z)/s,(m[0][2]*x+m[1][2]*y+m[2][2]*z)/s)*s;},b);};
export const aim=(a,b,up=[0,0,1])=>{let y=[b[0]-a[0],b[1]-a[1],b[2]-a[2]],l=H(...y);y=y.map(v=>v/l);let x=[y[1]*up[2]-y[2]*up[1],y[2]*up[0]-y[0]*up[2],y[0]*up[1]-y[1]*up[0]];l=H(...x)||1;x=x.map(v=>v/l);const z=[x[1]*y[2]-x[2]*y[1],x[2]*y[0]-x[0]*y[2],x[0]*y[1]-x[1]*y[0]];return [0,1,2].map(i=>[x[i],y[i],z[i]]);}; // matrix whose y goes from a to b
export const seg2=(x,y,ax,ay,bx,by)=>{const dx=bx-ax,dy=by-ay,t=mx(0,mn(1,((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy||1e-9)));return H(x-ax-dx*t,y-ay-dy*t);};
export const poly2=P=>(x,y)=>{let d=1e9,s=1;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j],ex=b[0]-a[0],ey=b[1]-a[1],wx=x-a[0],wy=y-a[1],t=mx(0,mn(1,(wx*ex+wy*ey)/(ex*ex+ey*ey))),qx=wx-ex*t,qy=wy-ey*t;d=mn(d,qx*qx+qy*qy);const c1=y>=a[1],c2=y<b[1],c3=ex*wy>ey*wx;if((c1&&c2&&c3)||(!c1&&!c2&&!c3))s=-s;}return s*Math.sqrt(d);};
export const curve2=(P,n=8)=>{const o=[],L=P.length;for(let i=0;i<L;i++){const a=P[(i+L-1)%L],b=P[i],c=P[(i+1)%L],d=P[(i+2)%L];if(b[2]){o.push([b[0],b[1]]);}for(let k=b[2]?1:0;k<n;k++){const t=k/n,t2=t*t,t3=t2*t,A=b[2]?b:a,D=c[2]?c:d;o.push([0,1].map(j=>.5*(2*b[j]+(c[j]-A[j])*t+(2*A[j]-5*b[j]+4*c[j]-D[j])*t2+(3*b[j]-A[j]-3*c[j]+D[j])*t3)));}}return o;}; // closed smooth curve; [x,y,1] = a corner
// --- a body: parts with materials. mat: {c, tr 0..1, tau m, gl 0..1, code 0 wax 1 ceramic 2 metal 3 frost 4 glow} ---
export class Body{constructor(){this.p=[];}
  add(s,m,o={}){this.p.push({f:s.f,b:s.b,m,k:0,sway:0,...o});return this;}
  sub(s,o={}){this.p.push({f:s.f,b:s.b,cut:1,k:0,...o});return this;}
  f(x,y,z){let d=1e9;for(const p of this.p){const b=p.b;if(p.cut){if(b&&H(x-b[0],y-b[1],z-b[2])-b[3]>mx(-d,0)+p.k)continue;d=-smin(-d,p.f(x,y,z),p.k);}else{if(b&&H(x-b[0],y-b[1],z-b[2])-b[3]>d+p.k)continue;d=smin(d,p.f(x,y,z),p.k);}}return d;}
  who(x,y,z){let d=1e9,w=null;for(const p of this.p){if(p.cut)continue;const b=p.b;if(b&&H(x-b[0],y-b[1],z-b[2])-b[3]>d)continue;let q=p.f(x,y,z);if(p.lift&&q<.015)q-=p.lift;if(q<d){d=q;w=p;}}return w;}
  box(){const l=[1e9,1e9,1e9],h=[-1e9,-1e9,-1e9];for(const p of this.p)if(!p.cut){if(!p.b)throw Error("no bounds");for(let i=0;i<3;i++){l[i]=mn(l[i],p.b[i]-p.b[3]);h[i]=mx(h[i],p.b[i]+p.b[3]);}}return [l,h];}}
export function grad(F,x,y,z,e){const a=F(x+e,y-e,z-e),b=F(x-e,y-e,z+e),c=F(x-e,y+e,z-e),d=F(x+e,y+e,z+e);const g=[a-b-c+d,-a-b+c+d,-a+b-c+d],l=H(...g)||1;return [g[0]/l,g[1]/l,g[2]/l];}
export function nets(F,lo,hi,h){const B=8;lo=lo.map(v=>v-h*2);const n=[0,1,2].map(i=>Math.ceil((hi[i]+h*2-lo[i])/h/B)*B),W=n[0]+1,D=(n[0]+1)*(n[1]+1);if(D*(n[2]+1)>9e7)throw Error("grid "+n);
  const v=new Float32Array(D*(n[2]+1)).fill(NaN),act=[];const R=h*B*.87;
  for(let c=0;c<n[2];c+=B)for(let b=0;b<n[1];b+=B)for(let a=0;a<n[0];a+=B){const d=F(lo[0]+(a+B/2)*h,lo[1]+(b+B/2)*h,lo[2]+(c+B/2)*h);if(ab(d)<R*1.35)act.push([a,b,c]);}
  for(const[a,b,c]of act)for(let k=c;k<=c+B;k++)for(let j=b;j<=b+B;j++)for(let i=a;i<=a+B;i++){const o=k*D+j*W+i;if(v[o]!==v[o])v[o]=F(lo[0]+i*h,lo[1]+j*h,lo[2]+k*h);}
  const id=new Map(),P=[],T=[];const cn=[[0,0,0],[1,0,0],[0,1,0],[1,1,0],[0,0,1],[1,0,1],[0,1,1],[1,1,1]],ed=[[0,1],[2,3],[4,5],[6,7],[0,2],[1,3],[4,6],[5,7],[0,4],[1,5],[2,6],[3,7]];
  for(const[a,b,c]of act)for(let k=c;k<c+B;k++)for(let j=b;j<b+B;j++)for(let i=a;i<a+B;i++){const o=k*D+j*W+i,q=[v[o],v[o+1],v[o+W],v[o+W+1],v[o+D],v[o+D+1],v[o+D+W],v[o+D+W+1]];let m=0;for(let t=0;t<8;t++)if(q[t]<0)m|=1<<t;if(m===0||m===255)continue;
    let X=0,Y=0,Z=0,N=0;for(const[s,t]of ed)if((q[s]<0)!==(q[t]<0)){const u=q[s]/(q[s]-q[t]);X+=cn[s][0]+(cn[t][0]-cn[s][0])*u;Y+=cn[s][1]+(cn[t][1]-cn[s][1])*u;Z+=cn[s][2]+(cn[t][2]-cn[s][2])*u;N++;}
    id.set(o,P.length/3);P.push(lo[0]+(i+X/N)*h,lo[1]+(j+Y/N)*h,lo[2]+(k+Z/N)*h);}
  for(const o of id.keys()){const s=v[o]<0;for(const[e,p,q]of[[1,W,D],[W,D,1],[D,1,W]]){const r=v[o+e];if(r!==r||(r<0)===s)continue;const A=id.get(o),b=id.get(o-p),c=id.get(o-p-q),d=id.get(o-q);if(b===undefined||c===undefined||d===undefined)continue;if(!s)T.push(A,b,c,A,c,d);else T.push(A,c,b,A,d,c);}}
  return {P:new Float64Array(P),T:new Int32Array(T)};}
// --- thinner (after Garland, Heckbert and the quick variant that goes round with a rising threshold) ---
export function thin(P,T,want,even=1e-6,focus=null){let nt=T.length/3,nv=P.length/3;P=Float64Array.from(P);T=Int32Array.from(T);const Q=new Float64Array(nv*10),N=new Float64Array(nt*3),E=new Float64Array(nt*4),del=new Uint8Array(nt),dirty=new Uint8Array(nt);let live=nt;
  const nrm=(a,b,c)=>{const ux=P[b*3]-P[a*3],uy=P[b*3+1]-P[a*3+1],uz=P[b*3+2]-P[a*3+2],vx=P[c*3]-P[a*3],vy=P[c*3+1]-P[a*3+1],vz=P[c*3+2]-P[a*3+2];let x=uy*vz-uz*vy,y=uz*vx-ux*vz,z=ux*vy-uy*vx;const l=H(x,y,z)||1e-12;return [x/l,y/l,z/l,l];};
  for(let t=0;t<nt;t++){const[x,y,z,l]=nrm(T[t*3],T[t*3+1],T[t*3+2]);N.set([x,y,z],t*3);const a=T[t*3]*3,w=-(x*P[a]+y*P[a+1]+z*P[a+2]),q=[x*x,x*y,x*z,x*w,y*y,y*z,y*w,z*z,z*w,w*w];let W=1;if(focus)for(const[fx,fy,fz,fr,fw]of focus)if(H(P[a]-fx,P[a+1]-fy,P[a+2]-fz)<fr)W=mx(W,fw);for(let i=0;i<3;i++)for(let j=0;j<10;j++)Q[T[t*3+i]*10+j]+=q[j]*W;}
  const ve=(q,x,y,z)=>q[0]*x*x+2*q[1]*x*y+2*q[2]*x*z+2*q[3]*x+q[4]*y*y+2*q[5]*y*z+2*q[6]*y+q[7]*z*z+2*q[8]*z+q[9];const q=new Float64Array(10),R=[0,0,0];
  const err=(a,b)=>{for(let j=0;j<10;j++)q[j]=Q[a*10+j]+Q[b*10+j];const d=q[0]*(q[4]*q[7]-q[5]*q[5])-q[1]*(q[1]*q[7]-q[5]*q[2])+q[2]*(q[1]*q[5]-q[4]*q[2]);const L2=(P[a*3]-P[b*3])**2+(P[a*3+1]-P[b*3+1])**2+(P[a*3+2]-P[b*3+2])**2;
    if(ab(d)>1e-10){const x=-1/d*(q[1]*(q[5]*q[8]-q[7]*q[6])-q[2]*(q[4]*q[8]-q[5]*q[6])+q[3]*(q[4]*q[7]-q[5]*q[5]));const y=1/d*(q[0]*(q[5]*q[8]-q[7]*q[6])-q[2]*(q[1]*q[8]-q[5]*q[3])+q[3]*(q[1]*q[7]-q[5]*q[2]));const z=-1/d*(q[0]*(q[4]*q[8]-q[5]*q[6])-q[1]*(q[1]*q[8]-q[2]*q[6])+q[3]*(q[1]*q[5]-q[2]*q[4]));
      const mX=(P[a*3]+P[b*3])/2,mY=(P[a*3+1]+P[b*3+1])/2,mZ=(P[a*3+2]+P[b*3+2])/2;if((x-mX)**2+(y-mY)**2+(z-mZ)**2<L2){R[0]=x;R[1]=y;R[2]=z;return ab(ve(q,x,y,z))+L2*even;}}
    let best=1e30;for(const t of[0,.5,1]){const x=P[a*3]+(P[b*3]-P[a*3])*t,y=P[a*3+1]+(P[b*3+1]-P[a*3+1])*t,z=P[a*3+2]+(P[b*3+2]-P[a*3+2])*t,e=ab(ve(q,x,y,z));if(e<best){best=e;R[0]=x;R[1]=y;R[2]=z;}}return best+L2*even;};
  const upd=t=>{for(let j=0;j<3;j++)E[t*4+j]=err(T[t*3+j],T[t*3+(j+1)%3]);E[t*4+3]=mn(E[t*4],E[t*4+1],E[t*4+2]);};for(let t=0;t<nt;t++)upd(t);
  let st=new Int32Array(nv+1),ref;const refs=()=>{st=new Int32Array(nv+1);for(let t=0;t<nt;t++)if(!del[t])for(let j=0;j<3;j++)st[T[t*3+j]+1]++;for(let i=0;i<nv;i++)st[i+1]+=st[i];ref=new Int32Array(st[nv]);const c=st.slice();for(let t=0;t<nt;t++)if(!del[t])for(let j=0;j<3;j++)ref[c[T[t*3+j]]++]=t;};
  const sz=(()=>{let a=[1e9,1e9,1e9],b=[-1e9,-1e9,-1e9];for(let i=0;i<nv;i++)for(let j=0;j<3;j++){a[j]=mn(a[j],P[i*3+j]);b[j]=mx(b[j],P[i*3+j]);}return H(b[0]-a[0],b[1]-a[1],b[2]-a[2]);})();
  for(let it=0;it<140&&live>want;it++){refs();dirty.fill(0);const th=1e-10*Math.pow(it+3,5.)*sz*sz*.02,lock=new Uint8Array(nv);
    for(let t=0;t<nt&&live>want;t++){if(del[t]||dirty[t]||E[t*4+3]>th)continue;for(let j=0;j<3;j++){if(E[t*4+j]>=th)continue;const a=T[t*3+j],b=T[t*3+(j+1)%3];if(lock[a]||lock[b])continue;err(a,b);const X=R[0],Y=R[1],Z=R[2];
      const flip=(i0,i1)=>{for(let r=st[i0];r<st[i0+1];r++){const f=ref[r];if(del[f])continue;const A=T[f*3],B=T[f*3+1],C=T[f*3+2];if(A===i1||B===i1||C===i1)continue;let u,w;if(A===i0){u=B;w=C;}else if(B===i0){u=C;w=A;}else{u=A;w=B;}
        let ax=P[u*3]-X,ay=P[u*3+1]-Y,az=P[u*3+2]-Z,bx=P[w*3]-X,by=P[w*3+1]-Y,bz=P[w*3+2]-Z;let l=H(ax,ay,az)||1e-12;ax/=l;ay/=l;az/=l;l=H(bx,by,bz)||1e-12;bx/=l;by/=l;bz/=l;if(ab(ax*bx+ay*by+az*bz)>.998)return true;let nx=ay*bz-az*by,ny=az*bx-ax*bz,nz=ax*by-ay*bx;l=H(nx,ny,nz)||1e-12;if((nx*N[f*3]+ny*N[f*3+1]+nz*N[f*3+2])/l<.25)return true;}return false;};
      if(flip(a,b)||flip(b,a))continue;
      P[a*3]=X;P[a*3+1]=Y;P[a*3+2]=Z;for(let i=0;i<10;i++)Q[a*10+i]+=Q[b*10+i];lock[a]=lock[b]=1;
      for(const s of[a,b])for(let r=st[s];r<st[s+1];r++){const f=ref[r];if(del[f])continue;const has=s===b?(T[f*3]===a||T[f*3+1]===a||T[f*3+2]===a):(T[f*3]===b||T[f*3+1]===b||T[f*3+2]===b);if(has){del[f]=1;live--;continue;}for(let i=0;i<3;i++)if(T[f*3+i]===b)T[f*3+i]=a;dirty[f]=1;const m=nrm(T[f*3],T[f*3+1],T[f*3+2]);N[f*3]=m[0];N[f*3+1]=m[1];N[f*3+2]=m[2];upd(f);}
      break;}}}
  const re=new Map(),p=[],o=[];for(let t=0;t<nt;t++)if(!del[t])for(let j=0;j<3;j++){const i=T[t*3+j];if(!re.has(i)){re.set(i,p.length/3);p.push(P[i*3],P[i*3+1],P[i*3+2]);}o.push(re.get(i));}
  return {P:new Float64Array(p),T:new Int32Array(o)};}
// --- corners with everything the shader wants ---
export function dress(body,g,o){const F=(x,y,z)=>body.f(x,y,z),G=o.floor?(x,y,z)=>mn(F(x,y,z),y+.0):F,e=o.cell*(o.soft||.6),nv=g.P.length/3,P=g.P;
  for(let i=0;i<nv;i++)for(let r=0;r<3;r++){const x=P[i*3],y=P[i*3+1],z=P[i*3+2],d=F(x,y,z);if(ab(d)>o.cell*2||ab(d)<1e-5)break;const n=grad(F,x,y,z,e);for(let j=0;j<3;j++)P[i*3+j]-=n[j]*d*.8;}
  const cor=Array.from({length:nv},()=>[]),nt=g.T.length/3;const out={p:[],n:[],uv:[],uv2:[],c:[],I:new Array(nt*3)};
  for(let t=0;t<nt;t++){const a=[0,1,2].map(j=>g.T[t*3+j]),c=[0,1,2].map(k=>(P[a[0]*3+k]+P[a[1]*3+k]+P[a[2]*3+k])/3);for(let j=0;j<3;j++){const i=a[j],q=[0,1,2].map(k=>P[i*3+k]*.72+c[k]*.28);const n=grad(F,...q,e);const s=F(...q),w=body.who(q[0]-n[0]*s,q[1]-n[1]*s,q[2]-n[2]*s);cor[i].push([t*3+j,n,w]);}}
  const cs=Math.cos((o.crease||38)*Math.PI/180);
  for(let i=0;i<nv;i++){const x=P[i*3],y=P[i*3+1],z=P[i*3+2],cl=[];for(const[k,n,w]of cor[i]){let c=cl.find(c=>c.w===w&&c.n[0]*n[0]+c.n[1]*n[1]+c.n[2]*n[2]>cs*H(...c.n));if(!c)cl.push(c={n:[0,0,0],w,k:[]});for(let j=0;j<3;j++)c.n[j]+=n[j];c.k.push(k);}
    const one=cl.length===1||cl.every(c=>c.n[0]*cl[0].n[0]+c.n[1]*cl[0].n[1]+c.n[2]*cl[0].n[2]>cs*H(...c.n)*H(...cl[0].n));
    for(const c of cl){let n=c.n,l=H(...n)||1;n=one?grad(F,x,y,z,e):n.map(v=>v/l);const m=c.w.m,S=o.ao||.5;let a=0,w=0;for(const t of[.06,.15,.32,.62,1]){const r=t*S,v=mx(0,mn(1,G(x+n[0]*r,y+n[1]*r,z+n[2]*r)/r)),q=1/(.4+t);a+=v*q;w+=q;}a=a/w;
      let th=0;if(m.tr){const tau=m.tau||.08;let s=0,N=0;for(const d of[n,[n[0]*.7+.5,n[1]*.7,n[2]*.7+.3],[n[0]*.7-.5,n[1]*.7,n[2]*.7-.3]]){const L=H(...d);let r=tau*.12;for(let u=0;u<9;u++){const q=F(x-d[0]/L*r,y-d[1]/L*r,z-d[2]/L*r);if(q>0)break;r+=mx(-q,tau*.15);if(r>tau*5)break;}s+=Math.exp(-r/tau);N++;}th=s/N*m.tr;}if(m.th)th=mx(th,m.th(x,y,z,n));
      const col=typeof m.c==="function"?m.c(x,y,z,n,a):m.c,k=out.p.length/3;out.p.push(x,y,z);out.n.push(...n);out.uv.push(a,m.gl??.4);const sw=c.w.sway;out.uv2.push(typeof sw==="function"?sw(x,y,z):sw,(m.code||0)+(c.w.bone||0)*8);out.c.push(...col.map(v=>Math.round(255*Math.sqrt(mx(0,mn(1,v))))),Math.round(255*mx(0,mn(1,th))));for(const q of c.k)out.I[q]=k;}}
  return out;}
// a small smooth piece laid on a skin: disc of rings x segs, drawn on the face plane, pressed onto the head along its own -z. h = how far it domes, col(t 0..1 from the middle, u, v) = [rgb,light through]
export function patch(out,{F,c,r,rot,at,ru,rv=ru,h=0,up=.004,rings=3,segs=16,col,code=0,gl=.3,ao=.8,warp=null,sway=0}){const m=Array.isArray(rot[0])?rot:M(...rot),z0=out.p.length/3,dir=mul(m,[0,0,1]),base=[];
  for(let i=0;i<=rings;i++)for(let j=0;j<(i?segs:1);j++){const t=i/rings,a=j/segs*2*Math.PI,uu=Math.cos(a)*t,vv=Math.sin(a)*t,[u,v]=warp?warp(uu,vv):[at[0]+uu*ru,at[1]+vv*rv],q=mul(m,[u*r,v*r,1.6*r]).map((x,k)=>x+c[k]);
    for(let k=0;k<60;k++){const d=F(...q);if(ab(d)<2e-4)break;for(let l=0;l<3;l++)q[l]-=dir[l]*d*.9;}
    const n=grad(F,...q,r*.02),lift=up+h*Math.sqrt(mx(0,1-t*t*.97))-(h?h*.17:0),e=mul(m,[uu,vv,0]),b=h?mn(1,h/(mn(ru,rv)*r)*1.3)*t:0,N=n.map((x,k)=>x*Math.sqrt(mx(.05,1-b*b))+e[k]*b),L=H(...N);out.p.push(...q.map((x,k)=>x+n[k]*lift));out.n.push(...N.map(x=>x/L));out.uv.push(ao,gl);out.uv2.push(sway,code);const[C,th]=col(t,u,v,vv);out.c.push(...C.map(x=>Math.round(255*Math.sqrt(mx(0,mn(1,x))))),Math.round(255*th));}
  const id=(i,j)=>z0+(i?1+(i-1)*segs+j%segs:0),tri=(a,b,d)=>{const g=k=>[0,1,2].map(j=>out.p[k*3+j]),A=g(a),B=g(b),D=g(d),u=B.map((x,j)=>x-A[j]),w=D.map((x,j)=>x-A[j]),k=(u[1]*w[2]-u[2]*w[1])*dir[0]+(u[2]*w[0]-u[0]*w[2])*dir[1]+(u[0]*w[1]-u[1]*w[0])*dir[2];k<0?out.I.push(a,b,d):out.I.push(a,d,b);};
  for(let j=0;j<segs;j++){tri(0+z0,id(1,j),id(1,j+1));for(let i=1;i<rings;i++){tri(id(i,j),id(i+1,j),id(i+1,j+1));tri(id(i,j),id(i+1,j+1),id(i,j+1));}}}
export function save(path,M){const a=M.length,b=[];const hd=new Int32Array(1+a*2);hd[0]=a;M.forEach((m,i)=>{hd[1+i*2]=m.p.length/3;hd[2+i*2]=m.I.length;});b.push(Buffer.from(hd.buffer));for(const m of M){for(const k of["p","n","uv","uv2"])b.push(Buffer.from(new Float32Array(m[k]).buffer));b.push(Buffer.from(m.c));b.push(Buffer.from(new Int32Array(m.I).buffer));}fs.writeFileSync(path,Buffer.concat(b));}
// o: {cell, tris, lo, floor, ao, crease}
export function bake(name,body,o,dir){const t=Date.now();let[l,h]=body.box();if(o.lo_)l=l.map((v,i)=>mx(v,o.lo_[i]));if(o.hi_)h=h.map((v,i)=>mn(v,o.hi_[i]));const g=nets((x,y,z)=>body.f(x,y,z),l,h,o.cell);const A=thin(g.P,g.T,o.tris,o.even,o.focus),d=dress(body,A,o);const B=thin(A.P,A.T,o.lo||Math.max(60,o.tris*.2|0)),lo=dress(body,B,o);if(o.after)o.after(d);save(dir+"/"+name+".bin",[d,lo]);
  const bb=[[1e9,1e9,1e9],[-1e9,-1e9,-1e9]];for(let i=0;i<d.p.length;i++){bb[0][i%3]=mn(bb[0][i%3],d.p[i]);bb[1][i%3]=mx(bb[1][i%3],d.p[i]);}
  console.log(name,"cells",g.T.length/3,"->",d.I.length/3,"tris",d.p.length/3,"corners, lo",lo.I.length/3,"box",bb.map(b=>b.map(v=>v.toFixed(2)).join(" ")).join(" / "),Date.now()-t,"ms");}
