// Looks at a body once, straight, in the light of the land (soft key from the upper left, blue sky, rose from below, light through wax and leaf) -> Float32 rgba, size x size, premultiplied
//   shot(body, {turn, size, ss, fit, grow, halo})
import {M,grad} from "../../tools/bake/sdf.mjs";
const H=Math.hypot,mx=Math.max,mn=Math.min,ab=Math.abs,cl=x=>mx(0,mn(1,x)),nz=v=>{const l=H(...v)||1;return v.map(x=>x/l);};
const KEY=nz([-.55,.75,.62]),KC=[1.55,1.36,1.12],SKY=[.50,.58,.92],DN=[.62,.36,.40],RIM=nz([.75,.25,-.55]);
export const tone=c=>{const e=c.map(x=>1-Math.exp(-x*1.25)),y=.3*e[0]+.59*e[1]+.11*e[2];return e.map(x=>cl(y+(x-y)*1.18));};
export const srgb=x=>x<=.0031308?x*12.92:1.055*x**(1/2.4)-.055;
export function shot(body,o={}){const size=o.size||128,ss=o.ss||2,N=size*ss,R=M(...(o.turn||[16,-20,0]));
  const fat=o.fat||0,F=(x,y,z)=>body.f(R[0][0]*x+R[1][0]*y+R[2][0]*z,R[0][1]*x+R[1][1]*y+R[2][1]*z,R[0][2]*x+R[1][2]*y+R[2][2]*z)-fat,back=(x,y,z)=>[R[0][0]*x+R[1][0]*y+R[2][0]*z,R[0][1]*x+R[1][1]*y+R[2][1]*z,R[0][2]*x+R[1][2]*y+R[2][2]*z];
  // the frame: first coarse, to find what is really seen
  const P=body.p.filter(p=>!p.cut).map(p=>{const b=p.b,c=[0,1,2].map(i=>R[i][0]*b[0]+R[i][1]*b[1]+R[i][2]*b[2]);return [...c,b[3]+fat];});let lo=[1e9,1e9,1e9],hi=[-1e9,-1e9,-1e9];for(const c of P)for(let i=0;i<3;i++){lo[i]=mn(lo[i],c[i]-c[3]);hi[i]=mx(hi[i],c[i]+c[3]);}
  const hit=(x,y,z0,z1,e)=>{let z=z0;for(let i=0;i<110&&z>z1;i++){const d=F(x,y,z);if(d<e)return z;z-=mx(d*.86,e*.5);}return null;};
  if(!o.frame){const n=56,w=mx(hi[0]-lo[0],hi[1]-lo[1])/n,b=[1e9,1e9,-1e9,-1e9];for(let j=0;j<=n;j++)for(let i=0;i<=n;i++){const x=lo[0]+i*w,y=lo[1]+j*w;if(x<=hi[0]&&y<=hi[1]&&hit(x,y,hi[2]+.01,lo[2],w*.5)!==null){b[0]=mn(b[0],x-w*.5);b[1]=mn(b[1],y-w*.5);b[2]=mx(b[2],x+w*.5);b[3]=mx(b[3],y+w*.5);}}lo[0]=b[0];lo[1]=b[1];hi[0]=b[2];hi[1]=b[3];}
  const W=o.frame?o.frame[2]:mx(hi[0]-lo[0],hi[1]-lo[1])/((o.fit||.9)*(o.grow||1)),cx=o.frame?o.frame[0]:(lo[0]+hi[0])/2,cy=o.frame?o.frame[1]:(lo[1]+hi[1])/2,px=W/N,e=px*.35,S=W*.5,out=new Float32Array(size*size*4);
  for(let j=0;j<N;j++)for(let i=0;i<N;i++){const x=cx+(i+.5-N/2)*px,y=cy-(j+.5-N/2)*px;if(x<lo[0]-px||x>hi[0]+px||y<lo[1]-px||y>hi[1]+px)continue;const z=hit(x,y,hi[2]+.01,lo[2]-.01,e);if(z===null)continue;
    const n=grad(F,x,y,z,px*.9),q=back(x,y,z),w=body.who(q[0]-0,q[1],q[2]);if(!w)continue;const m=w.m,bn=back(...n);
    let a=0,aw=0;for(const t of[.05,.13,.28,.55]){const r=t*S,v=cl(F(x+n[0]*r,y+n[1]*r,z+n[2]*r)/r),k=1/(.35+t);a+=v*k;aw+=k;}a=.25+.75*a/aw;
    let sh=1;{let t=px*4;for(let k=0;k<22&&t<W*.8;k++){const d=F(x+KEY[0]*t,y+KEY[1]*t,z+KEY[2]*t);sh=mn(sh,.5+.5*d/(.07*t+px));if(sh<.02)break;t+=mx(d*.9,px*2.5);}sh=cl(sh);sh=sh*sh*(3-2*sh);}
    const c=typeof m.c==="function"?m.c(...q,bn,a):m.c,nl=n[0]*KEY[0]+n[1]*KEY[1]+n[2]*KEY[2],wrap=m.tr?.35*m.tr:.06,dif=cl((nl+wrap)/(1+wrap)),up=.5+.5*n[1];
    let th=0;if(m.tr){const tau=(m.tau||.08);for(const d of[KEY,[0,0,1]]){let r=tau*.1;for(let u=0;u<10;u++){const k=F(x-n[0]*r*.5+ -d[0]*r,y-n[1]*r*.5-d[1]*r,z-d[2]*r);if(k>0)break;r+=mx(-k,tau*.15);if(r>tau*4)break;}th+=.5*Math.exp(-r/tau);}th*=m.tr;}
    const h=nz([KEY[0],KEY[1],KEY[2]+1]),gl=m.gl??.4,pw=Math.exp(2+gl*6),nh=cl(n[0]*h[0]+n[1]*h[1]+n[2]*h[2]),fr=(1-cl(n[2]))**4,ry=2*n[2]*n[1],rx=2*n[2]*n[0],rim=cl(n[0]*RIM[0]+n[1]*RIM[1]+n[2]*RIM[2])*cl(1-n[2])**1.5;
    let col;if(m.code===4)col=c.map((v,k)=>v*(1.5+.9*cl(n[2]))+.12);
    else if(m.code===2){const env=k=>{const s=cl(ry*.5+.5);let v=s>.5?[.32,.36,.62][k]+([1.5,1.45,1.4][k]-[.32,.36,.62][k])*cl((s-.5)*2.1)**1.3:[.26,.16,.26][k]+([.85,.5,.42][k]-[.26,.16,.26][k])*cl(s*2)**3;return v;};const st=cl(1-ab(rx+.35)*2.4)**2*cl(ry*.6+.5)*.9;col=c.map((v,k)=>v*(env(k)*(.35+.65*a)+.55*KC[k]*dif*sh+st*.9)+.9*gl*nh**pw*sh*KC[k]);}
    else{const spec=(gl*gl*.95*nh**pw*sh+fr*gl*.35*(.4+up))*(m.code===3?1.4:1);col=c.map((v,k)=>{const sat=v**1.0;return v*(KC[k]*dif*sh+SKY[k]*up*a+DN[k]*(1-up)*.8*a)+th*v*KC[k]*.95+spec*[1.3,1.25,1.2][k]+rim*[.55,.5,.75][k]*(.3+v)*.8;});
      if(m.code===3)col=col.map((v,k)=>v+[.06,.08,.14][k]);}
    const t=tone(col),o4=((j/ss|0)*size+(i/ss|0))*4,k=1/(ss*ss);let al=1;if(m.code===5){const sp=nh**240*.95+cl(n[0]*-.5+n[1]*.62+n[2]*.6-.955)*18*.5;al=cl(m.a+.75*(1-cl(n[2]))**2.2+sp);for(let q=0;q<3;q++)t[q]=(m.hue[q]*(m.a*.5+.6*(1-cl(n[2]))**2.2)+cl(sp)*[1,.98,.94][q]+rim*.25)/1;}out[o4]+=mn(t[0],al)*k;out[o4+1]+=mn(t[1],al)*k;out[o4+2]+=mn(t[2],al)*k;out[o4+3]+=al*k;}
  return out;}
