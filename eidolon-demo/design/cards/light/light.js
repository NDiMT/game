// LIGHT: every empty place takes the colour of the side that lights it more (even: the last who came).
// A statue touching a place lit by the other side goes over: into the other's hand. The place she leaves is judged at once.
'use strict';
const E=process.env,W=+(E.W||5),H=+(E.H||5),N=W*H;
const T={plain:1,lamp:2,column:3,mirror:4,amphora:5,veiled:6,colossus:7,dancer:8,seated:9,mourner:10,atlas:11,gorgon:12,siren:13,bell:14,archer:15,great:16};
const NAME=Object.keys(T).reduce((o,k)=>(o[T[k]]=k,o),{});
const CH={1:'o',2:'L',3:'#',4:'M',5:'A',6:'V',7:'C',8:'D',9:'S',10:'W',11:'X',12:'G',13:'I',14:'B',15:'R',16:'Q'};
const D=[[0,-1],[1,0],[0,1],[-1,0]];
const at=(x,y)=>x<0||y<0||x>=W||y>=H?-1:y*W+x;
const NB=[],NB2=[];for(let i=0;i<N;i++){const x=i%W,y=i/W|0;NB.push(D.map(([a,b])=>at(x+a,y+b)));NB2.push(D.map(([a,b])=>at(x+2*a,y+2*b)))}
const STR=new Int8Array(20).fill(1);STR[T.veiled]=0;STR[T.colossus]=2;STR[T.mirror]=0;STR[T.great]=+(E.GSTR||1);
const GN=+(E.GN||1),PUSH=E.PUSH!=='0';const TIE=E.TIE||'last';const NEED=+(E.NEED||2); // how many places of the other's light round a great one, and none of her own
const mk=()=>({b:new Int8Array(N),st:new Int8Array(N),dk:new Uint8Array(N)});
const cp=g=>({b:Int8Array.from(g.b),st:Int8Array.from(g.st),dk:Uint8Array.from(g.dk)});
function lit(g,i){const b=g.b;let m=0,e=0,wm=0,we=0;
 for(let d=0;d<4;d++){let n=NB[i][d];if(n<0)continue;let v=b[n],k=n;const a=v<0?-v:v;
  if(a===T.mirror||v===0){const q=NB2[i][d];if(q<0)continue;const w=b[q],c=w<0?-w:w;if(v===0){if(c!==T.lamp)continue}else if(!w)continue;v=w;k=q}
  const t=v<0?-v:v;if(t===T.column||g.dk[k])continue;const s=STR[t];if(v>0)m+=s;else e+=s;if(t===T.mourner){if(v>0)wm=1;else we=1}}
 return[m,e,wm,we]}
function colour(g,i,last){if(g.st[i])return g.st[i];const [m,e,wm,we]=lit(g,i);if(m>e)return 1;if(e>m)return -1;if(!m)return 0;if(wm!==we)return wm?1:-1;return TIE==='last'?last:0}
function settle(g,last){const b=g.b;let waves=0,out=[],hit=[0,0];
 for(;waves<40;){const col=new Int8Array(N);for(let i=0;i<N;i++)if(!b[i])col[i]=colour(g,i,last);
  const go=[],ld=[];for(let i=0;i<N;i++){const v=b[i];if(!v)continue;const t=v<0?-v:v,s=v<0?-1:1;if(t===T.column||t===T.veiled)continue;let bad=0,good=0,x=0;
   for(let d=0;d<4;d++){const n=NB[i][d];if(n<0)continue;if(b[n]===0){if(col[n]===-s)bad++;else if(col[n]===s)good++}else if(b[n]*s===T.atlas&&t!==T.atlas)x=1}
   if(t===T.great){if(bad&&!hit[s>0?0:1]&&bad>=GN){hit[s>0?0:1]=1;ld.push(i)}}else if(bad&&!x)go.push(i)}
  if(!go.length&&!ld.length)break;waves++;const left=[];
  for(const i of go){out.push(b[i]);const t=Math.abs(b[i]),s=b[i]<0?-1:1;if(t===T.seated)b[i]=T.column;else{b[i]=0;g.dk[i]=0;if(t===T.amphora)g.st[i]=s;left.push(i)}}
  for(const i of left)if(!b[i])for(let d=0;d<4;d++){const n=NB[i][d];if(n>=0&&Math.abs(b[n])===T.dancer&&!g.dk[n]){b[i]=b[n];b[n]=0;break}}
  if(PUSH)for(const i of ld)for(let d=0;d<4;d++){const n=NB[i][d],q=NB2[i][d];if(n>=0&&q>=0&&b[n]&&b[n]!==T.column&&!b[q]&&Math.abs(b[n])!==T.great){b[q]=b[n];b[n]=0}}}
 let m=0,e=0;for(const v of out)if(v>0)m++;else e++;return{waves,out,mf:m,ef:e,hit}}
function set(g,c,t,s){const b=g.b;b[c]=t===T.column?t:s*t;const x=c%W,y=c/W|0;
 if(t===T.gorgon||t===T.archer){for(let k=1;k<H;k++){const n=at(x,y-s*k);if(n<0)break;if(b[n]===T.column)break;if(b[n]*s<0){if(t===T.archer)g.dk[n]=1;else if(Math.abs(b[n])!==T.great)b[n]=T.column;break}if(b[n])break}}
 else if(t===T.siren){for(const n of [0,1,2,3].map(d=>{for(let k=1;k<Math.max(W,H);k++){const q=at(x+D[d][0]*k,y+D[d][1]*k);if(q<0)return null;if(b[q])return b[q]*s<0&&b[q]!==T.column&&k>1&&Math.abs(b[q])!==T.great?[q,at(x+D[d][0]*(k-1),y+D[d][1]*(k-1))]:null}return null}))if(n){b[n[1]]=b[n[0]];b[n[0]]=0}}
 else if(t===T.bell){for(let d=0;d<4;d++){const n=NB[c][d],q=NB2[c][d];if(n>=0&&q>=0&&b[n]&&b[n]!==T.column&&Math.abs(b[n])!==T.great&&!b[q]){b[q]=b[n];b[n]=0}}}}
const on=(b,s)=>{let c=0;for(let i=0;i<N;i++)if(b[i]!==T.column&&b[i]*s>0)c++;return c};
const show=(g,last)=>{let s='';for(let y=0;y<H;y++){for(let x=0;x<W;x++){const i=y*W+x,v=g.b[i];const c=v?0:colour(g,i,last||1);s+=v?(v===T.column?' # ':(v<0?' '+CH[-v].toLowerCase()+"'":' '+CH[v]+' ')):(c>0?' + ':c<0?' - ':' . ')}s+='\n'}return s};
module.exports={W,H,N,T,NAME,CH,NB,mk,cp,lit,colour,settle,set,on,show,at};
