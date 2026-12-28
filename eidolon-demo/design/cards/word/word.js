// THE LIGHT SAYS WHAT IT PASSES THROUGH, second try. One law of strength, nothing printed: a light is as strong as the statues it has passed, a statue as strong as the lit ones standing with her.
// On a lit one: she goes dark. On a dark one: she comes over. Through an empty place, three strong: a flame of the Great One goes out. Words of the statues change that. One set and one light a turn, any order.
'use strict';const E=process.env;const W=+(E.W||5),FL=+(E.FL||3),NEED=+(E.NEED||3),NIGHT=+(E.NIGHT||10),MAX=30,HAND=+(E.HAND||9),LAW=E.LAW!=='0',COND=E.COND!=='0',CRY=E.CRY!=='0',REM=E.REM!=='0',HOME=E.HOME!=='0';
let sd=1;const rnd=()=>{sd=(Math.imul(sd,1103515245)+12345)&0x7fffffff;return sd/0x7fffffff},ri=n=>Math.floor(rnd()*n);
// w: the word she says to the light; a: what she can do in the other's turn; c: what she asks to stand
const K={kneel:{a:'bear'},siren:{w:'come'},gorgon:{w:'stone',a:'stone',c:'alone'},twins:{w:'beside'},unfin:{w:'same'},veiled:{w:'hush',a:'hide'},archer:{w:'any'},mourner:{w:'grief'},headless:{w:'beyond'},horse:{w:'swap'},dancer:{w:'stay'},mirror:{w:'turn',a:'mirror'},amphora:{w:'keep'},bells:{w:'wake'},atlas:{w:'strong',a:'bear'},colossus:{w:'all',c:'between'},lamp:{w:'lit'}};
const V={kneel:2,siren:3,gorgon:3.2,twins:2.8,unfin:2.4,veiled:2.8,archer:2.8,mourner:2.4,headless:2.6,horse:2.6,dancer:2.5,mirror:2.8,amphora:2.4,bells:2.6,atlas:2.8,colossus:3.4,lamp:2.6,column:0};
const cs=s=>s&&{k:s.k,o:s.o,d:s.d,j:s.j,m:s.m};const cp=g=>({r:[g.r[0].map(cs),g.r[1].map(cs)],h:[g.h[0].slice(),g.h[1].slice()],f:g.f.slice()});
const lit=c=>c&&!c.d&&c.k!=='column';
function hold(row,x){if(!LAW)return 0;if(!lit(row[x]))return 0;let n=0;for(let y=x;y>=0&&lit(row[y]);y--)n+=row[y].k==='atlas'?2:1;for(let y=x+1;y<W&&lit(row[y]);y++)n+=row[y].k==='atlas'?2:1;return n}
const L0=()=>({v:'',b:0,all:0,hush:0,any:0,bey:0,lit:0,s:0,stay:0});
function run(row,i,j){const st=i<=j?1:-1;let L=L0(),prev=null;const path=[];for(let x=i;;x+=st){const c=row[x];if(!lit(c))return null;
  const say=k=>{switch(K[k].w){case'come':case'stone':L.v=K[k].w;break;case'swap':L.v='swap';L.hx=x;break;case'beside':L.b++;break;case'hush':L.hush=1;break;case'any':L.any=1;break;case'turn':L.any=1;break;case'grief':for(let y=0;y<W;y++)if(row[y]&&row[y].d&&row[y].k!=='column')L.s++;break;case'beyond':L.bey=1;break;case'all':L.all=1;break;case'lit':L.lit=1;break;case'strong':L.s++;break}};
  if(x===i&&c.k==='amphora'&&c.j){L=Object.assign({},c.j)}else if(K[c.k].w==='same'){if(prev&&prev!=='unfin'){say(prev);L.s++}}else say(c.k);prev=c.k;path.push(x);L.s++;if(x===j)break}
 L.dir=st;L.path=path;L.last=j;return L}
function falls(L,t){const o=[];if(L.all)for(let x=0;x<W;x++)o.push(x);else{o.push(t);for(let k=1;k<=L.b;k++){const x=t+L.dir*k;if(x>=0&&x<W)o.push(x)}}return o}
function toRow(g,s,x,c){const p=g.r[s];let y=-1;for(const q of [x,x-1,x+1,x-2,x+2,x-3,x+3,x-4,x+4])if(q>=0&&q<W&&!p[q]){y=q;break}c.o=s;c.d=HOME?2:1;c.j=null;if(y>=0)p[y]=c;else g.h[s].push(c.k)}
function hit(g,s,x,L,ev,h){const D=1-s,row=g.r[D],c=row[x];const fl=()=>{if(!ev.fl){g.f[D]--;ev.fl=1}};if(!c){if(L.s>=NEED)fl();return}if(c.k==='column')return;if(REM&&c.m===s){row[x]=null;toRow(g,s,x,c);ev.come++;ev.home=(ev.home||0)+1;return}
 if(L.s<h[x]&&L.v!=='stone'){ev.held++;return}
 if(L.bey&&L.s>=NEED)fl();
 if(L.v==='stone'){row[x]={k:'column',o:D,d:0};ev.stone++;return}
 if(L.v==='swap'){const hx=L.hx,me=g.r[s][hx];if(me&&me.k==='horse'){row[x]=me;me.d=1;me.o=D;g.r[s][hx]=c;c.o=s;c.d=1;c.j=null;ev.come++;return}}
 if(L.v==='come'||c.d){row[x]=null;toRow(g,s,x,c);ev.come++;return}
 c.d=2;ev.dark++}
const EV=()=>({fl:0,dark:0,stone:0,come:0,back:0,held:0});
function send(g,s,L,t,ans){const row=g.r[s],D=1-s,ev=EV();const T=falls(L,t);const h=g.r[D].map((c,x)=>hold(g.r[D],x));
 for(const x of L.path){const c=row[x];if(c&&c.k!=='dancer'&&!L.lit)c.d=1;if(c&&c.k==='amphora')c.j=null}
 let tg=T;if(ans&&!L.hush){const a=g.r[D][ans.x];a.d=1;ev.ans=1;const w=K[a.k].a;if(w==='bear'){tg=[ans.x];h[ans.x]=Math.max(h[ans.x],1)+(a.k==='atlas'?2:0)}else if(w==='hide')tg=T.filter(x=>x!==ans.p);else if(w==='stone'){if(row[L.last])row[L.last]={k:'column',o:s,d:0};ev.back++;tg=T.filter(x=>x!==ans.x)}else if(w==='mirror'){ev.back++;const M=Object.assign({},L,{v:L.v==='swap'?'':L.v,bey:0});const h2=g.r[s].map((c,x)=>hold(g.r[s],x));const e2=EV();for(const x of T)hit(g,D,x,M,e2,h2);return ev}}
 for(const x of tg)hit(g,s,x,L,ev,h);
 if(CRY&&ev.fl)for(const c of g.r[D])if(c&&c.k!=='column'&&c.o===D)c.d=0;
 for(const x of L.path){const c=row[x];if(c&&c.k==='bells')for(const y of [x-1,x+1]){const q=row[y];if(q&&q.k!=='column')q.d=0}}
 return ev}
function answers(g,s,L,t){const D=1-s,o=[null];if(L.hush)return o;const T=falls(L,t);for(let x=0;x<W;x++){const c=g.r[D][x];if(!lit(c)||!K[c.k].a)continue;if(!T.some(q=>Math.abs(q-x)<=1))continue;const w=K[c.k].a;if(w==='stone'&&!T.includes(x))continue;if(w==='hide'){for(const p of T)if(Math.abs(p-x)<=1&&g.r[D][p])o.push({x,p})}else o.push({x})}return o}
const val=c=>!c||c.k==='column'?0:V[c.k]*(c.d===2?.6:c.d?.85:1)+(c.j?1+c.j.s*.5:0);
function evalG(g,s){let v=0;for(const [q,m] of [[s,1],[1-s,-1]]){const row=g.r[q];for(let x=0;x<W;x++){const c=row[x];v+=m*val(c);if(!c)v-=m*.5;else if(c.k==='column')v-=m*.7;if(lit(c)){v+=m*.12*hold(row,x);if(K[c.k].a)v+=m*.4}}}
 const w=f=>f<=0?-300:[0,-15,-6,0,3,5][Math.min(5,f)];return v+w(g.f[s])-w(g.f[1-s])+(g.h[s].length-g.h[1-s].length)*1.2}
const dawn=(g,s)=>{for(const c of g.r[s])if(c&&c.d)c.d--};
function lights(g,s){const o=[null];const row=g.r[s];for(let i=0;i<W;i++)for(let j=0;j<W;j++){const L=run(row,i,j);if(!L)continue;if(row[j].k==='amphora'&&i!==j&&!row[j].j)o.push({i,j,L,keep:1});if(L.all){o.push({i,j,L,t:j});continue}if(L.any)for(let t=0;t<W;t++)o.push({i,j,L,t});else o.push({i,j,L,t:j})}return o}
function doLight(g,s,m,lvl){if(!m)return EV();if(m.keep){const L=m.L;for(const x of L.path)if(g.r[s][x].k!=='dancer'&&!L.lit)g.r[s][x].d=1;const a=g.r[s][m.j];a.j=Object.assign({},L,{v:L.v==='swap'?'':L.v});a.d=0;return EV()}
 let B=null,bv=-1e9;const D=1-s;const A=answers(g,s,m.L,m.t);if(lvl===0)B=A[ri(A.length)];else for(const a of A){const q=cp(g);send(q,s,m.L,m.t,a);const v=evalG(q,D);if(v>bv+1e-9){bv=v;B=a}}return send(g,s,m.L,m.t,B)}
function may(row,k,x){if(row[x])return false;if(!COND)return true;const c=K[k].c;const a=row[x-1],b=row[x+1];if(c==='between')return!!(a&&b&&a.k!=='column'&&b.k!=='column');if(c==='alone')return!((a&&a.k!=='column')||(b&&b.k!=='column'));return true}
function sets(g,s){const o=[null];for(const k of new Set(g.h[s]))for(let x=0;x<W;x++)if(may(g.r[s],k,x))o.push({k,x});return o}
const doSet=(g,s,m)=>{if(m){g.r[s][m.x]={k:m.k,o:s,d:0,m:s};g.h[s].splice(g.h[s].indexOf(m.k),1)}};
function best(g,s,B,st){let bv=-1e9,bm=null;const cand=[];
 for(const a of sets(g,s)){const g1=cp(g);doSet(g1,s,a);for(const l of lights(g1,s)){const q=cp(g1);doLight(q,s,l,1);cand.push({a,l,o:0,v:evalG(q,s)+rnd()*.01,q})}}
 for(const l of lights(g,s)){if(!l)continue;const g1=cp(g);doLight(g1,s,l,1);let bb=null;for(const a of sets(g1,s)){const q=cp(g1);doSet(q,s,a);const v=evalG(q,s)+rnd()*.01;if(!bb||v>bb.v)bb={a,l,o:1,v,q}}cand.push(bb)}
 cand.sort((x,y)=>y.v-x.v);if(B.short){const f=cand.filter(c=>!c.l||c.l.L.path.length<2);return f[0]}
 if(B.think<2)return cand[0];for(const c of cand.slice(0,B.bw||14)){let v=c.v;if(c.q.f[1-s]>0){const z=cp(c.q);dawn(z,1-s);let w=-1e9;for(const l of lights(z,1-s)){const y=cp(z);doLight(y,1-s,l,1);w=Math.max(w,evalG(y,1-s))}v=v*.25-w*.75}c.w=v;if(v>bv){bv=v;bm=c}}
 if(st){st.on++;st.opt+=cand.length;const q=cand.slice(0,B.bw||14).sort((a,b)=>b.w-a.w);st.gap+=q[0].w-(q[2]||q[0]).w;if(cand[0]!==bm)st.think++}
 return bm}
const POOL=(E.POOL||'kneel,kneel,siren,gorgon,twins,unfin,veiled,archer,mourner,headless,horse,dancer,mirror,amphora,bells,atlas,colossus,lamp').split(',');
const deal=n=>{const P=POOL.slice(),h=[];while(h.length<n&&P.length)h.push(P.splice(ri(P.length),1)[0]);return h};
const BOT={random:{think:0},greedy:{think:1},short:{think:1,short:1},think:{think:2}};
function game(seed,A,B,st,fix){sd=seed*7919+17;for(let k=0;k<5;k++)rnd();const g={r:[Array(W).fill(null),Array(W).fill(null)],h:[deal(HAND),deal(HAND)],f:[FL,FL]};if(fix)g.h[0][0]=fix;for(const s of[0,1])for(const x of (E.START||'1,2,3').split(','))if(x!=='')doSet(g,s,{k:(()=>{const k=g.h[s].find(k=>!K[k].c)||g.h[s][0];return k})(),x:+x});
 const first=seed&1;if(E.EXTRA)for(const x of E.EXTRA.split(','))if(!g.r[1-first][+x]){const k=g.h[1-first].find(k=>!K[k].c);if(k)doSet(g,1-first,{k,x:+x})}let ll=0,fp=0,lo=[0,0];for(let t=0;t<MAX*2;t++){const s=(t+first)&1,bot=s?B:A;dawn(g,s);let m;const O=s?A:B;if(!bot.think){const S=sets(g,s);const a=S[ri(S.length)];doSet(g,s,a);const l=lights(g,s);m={a,l:l[ri(l.length)]};m.ev=doLight(g,s,m.l,O.think?1:0)}else{m=best(g,s,bot,s===0?st:null);if(t===0&&E.SEC==='1')m={a:m.a&&may(g.r[s],m.a.k,m.a.x)?m.a:null,l:null,o:0};if(m.o){m.ev=doLight(g,s,m.l,O.think?1:0);if(m.a&&may(g.r[s],m.a.k,m.a.x))doSet(g,s,m.a)}else{doSet(g,s,m.a);m.ev=doLight(g,s,m.l,O.think?1:0)}}
  if(st){const e=m.ev||{};st.nt++;if(m.l){st.len[Math.min(5,m.l.L.path.length)]++;const wd=new Set(m.l.L.path.map(()=>0));st.v[m.l.L.v||'plain']=(st.v[m.l.L.v||'plain']||0)+1;if(m.l.keep)st.keep++}else st.len[0]++;for(const k of ['fl','come','stone','ans','back','held','dark','home'])st[k]+=e[k]||0;const nz=(e.come||0)+(e.stone||0)+(e.dark||0)+(e.fl||0);st.ch[Math.min(4,nz)]++;st.field+=g.r[0].filter(c=>c&&c.k!=='column').length+g.r[1].filter(c=>c&&c.k!=='column').length;if(E.LOG&&+E.LOG===seed)st.log.push({t,s,a:m.a,o:m.o,l:m.l&&{i:m.l.i,j:m.l.j,t:m.l.t,keep:m.l.keep,path:m.l.L.path,s:m.l.L.s},ev:m.ev,r:cp(g)})}
  const v=evalG(g,0),e=Math.abs(v)>4?Math.sign(v):0;if(v<-7)lo[0]=1;if(v>7)lo[1]=1;if(e&&e!==ll){if(ll)fp++;ll=e}
  if(NIGHT&&(t>>1)+1>=NIGHT)g.f[s]--;
  if(g.f[0]<=0||g.f[1]<=0)return{w:g.f[1]<=0&&g.f[0]>0?1:g.f[0]<=0&&g.f[1]>0?-1:0,t:(t>>1)+1,first,fp,lo}}
 return{w:0,t:MAX,first,fp,cap:1}}
module.exports={W,K,run,falls,send,answers,lights,sets,best,game,BOT,cp,evalG,dawn,doSet,doLight,hold};
if(require.main===module){const n=+(process.argv[2]||100),lim=+(E.LIM||12000);for(const pr of (E.PAIRS||'think-think').split(',')){const [a,b]=pr.split('-');const st={opt:0,gap:0,on:0,think:0,nt:0,len:[0,0,0,0,0,0],v:{},keep:0,fl:0,come:0,stone:0,dark:0,held:0,ans:0,back:0,home:0,ch:[0,0,0,0,0],field:0,log:[]};const R=[],t0=Date.now();for(let k=0;k<n&&Date.now()-t0<lim;k++)R.push(game(k+1,BOT[a],BOT[b],st,E.FIX));const N=R.length,p=x=>(100*x).toFixed(0)+'%',tn=R.map(r=>r.t).sort((x,y)=>x-y);if(E.LOG)console.log(JSON.stringify(st.log));
 console.log((E.TAG||'').padEnd(8)+pr.padEnd(13),N,'win',p(R.filter(r=>r.w===1).length/N),'draw',p(R.filter(r=>!r.w).length/N),'| first',p(R.filter(r=>r.w&&((r.w===1)===(r.first===0))).length/N),'| turns',tn[N*.1|0]+'/'+tn[N>>1]+'/'+tn[N*.9|0],'| lead ch',(R.reduce((s,r)=>s+r.fp,0)/N).toFixed(1),'came back from far',p(R.filter(r=>r.w&&r.lo&&r.lo[r.w===1?0:1]).length/N),'| options',(st.opt/(st.on||1)).toFixed(0),'gap3',(st.gap/(st.on||1)).toFixed(1),'not the obvious',p(st.think/(st.on||1)),'| statues in the light 0..5',st.len.map(x=>p(x/st.nt)).join(' '),'|',Object.entries(st.v).map(([k,v])=>k+' '+p(v/st.nt)).join(', '),'| kept',p(st.keep/st.nt),'| a battle: flames',(st.fl/N).toFixed(1),'over',(st.come/N).toFixed(1),'home',(st.home/N).toFixed(1),'stone',(st.stone/N).toFixed(1),'dark',(st.dark/N).toFixed(1),'held',(st.held/N).toFixed(1),'answers',(st.ans/N).toFixed(1),'thrown back',(st.back/N).toFixed(1),'| field',(st.field/st.nt).toFixed(1))}}
