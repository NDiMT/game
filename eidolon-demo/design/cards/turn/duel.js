// THE OTHER SIDE: a duel of statues. Nobody is ever broken: who is outshone goes over to the other's row.
'use strict';const E=process.env;
const O={flames:+(E.FL||10),row:+(E.ROW||6),cap:+(E.CAP||7),hs:+(E.HS||7),ht:+(E.HT||3),max:40,die:E.DIE==='1',ready:E.READY==='1',foef:+(E.FF||E.FL||10)};
// name: cost, shine, stone, marks
const S={kneel:[1,1,2],soldier:[1,2,1],bust:[2,2,2,'veil'],headless:[2,2,2,'head'],mourner:[2,1,3,'grief'],pray:[2,1,4],dancer:[3,2,3,'dance'],unfin:[3,2,2,'grow'],horse:[4,0,3,'horse'],siren:[4,2,4,'siren'],victory:[5,4,3,'win'],atlas:[5,1,8,'atlas'],medusa:[5,3,4,'stone'],head:[6,5,7],colossus:[7,7,7,'through'],twin:[4,2,2,'twin']};
const TH={lamp:1,mirror:2,bell:1,amphora:1,thread:2,cloth:1};
let sd=1;const rnd=()=>{sd=(Math.imul(sd,1103515245)+12345)&0x7fffffff;return sd/0x7fffffff},ri=n=>Math.floor(rnd()*n);
let id=0;const mk=(k,t)=>({k,sh:S[k]?S[k][1]:1,st:S[k]?S[k][2]:1,m:S[k]?S[k][3]||'':'',c:S[k]?S[k][0]:0,t:t?1:0,z:1,fr:0,id:++id,o:0});
const cpS=s=>Object.assign({},s),cpP=p=>({h:p.h.slice(),x:p.x.slice(),r:p.r.map(cpS),f:p.f,l:p.l,n:p.n}),cpG=g=>({p:[cpP(g.p[0]),cpP(g.p[1])]});
const val=s=>s.fr?-.4:(s.sh*1.15+s.st*.8+(s.m?1.1:0)+(s.m==='grow'?1.5:0));
const sh=(g,i,s)=>s.sh+(s.m==='grief'?g.p[1-i].r.filter(q=>q.o===i).length:0);
function evalG(g,i){let v=0;for(const s of g.p[i].r)v+=val(s);for(const s of g.p[1-i].r)v-=val(s);const w=f=>f<=0?-400:f*1.3-6/(f+.5)*2;return v+w(g.p[i].f)-w(g.p[1-i].f)+(g.p[i].h.length-g.p[1-i].h.length)*1.2+(g.p[i].x.length-g.p[1-i].x.length)*.9}
function give(g,from,s,log){const p=g.p[from],q=g.p[1-from];p.r.splice(p.r.indexOf(s),1);if(log)log.push(s.k);
 if(s.m==='head'&&p.r.length<O.row){const h=mk('plain');h.k='itshead';h.sh=1;h.st=1;h.o=from;h.z=0;p.r.push(h)}
 if(s.m==='horse'){for(let a=0;a<2;a++)if(p.r.length<O.row){const h=mk('soldier');h.o=from;p.r.push(h)}s.m=''}
 if(O.die)return;s.t=1;s.z=1;if(q.r.length<O.row)q.r.push(s);else if(S[s.k])q.h.push(s.k)}
// fight: atk = list of attackers (objects of side i), blk = Map attacker.id -> [blockers]; mods: {id:{sh,safe,mir}}
function fight(g,i,atk,blk,mods={}){const a=g.p[i],d=g.p[1-i],out=[],dm=new Map(),add=(s,n)=>dm.set(s,(dm.get(s)||0)+n),fr=new Set();let hit=0,took=0,lost=0;const md=s=>mods[s.id]||{};
 for(const s of atk){const b=(blk[s.id]||[]);const p=sh(g,i,s)+(md(s).sh||0);if(!b.length){hit+=p;continue}
  let sf=null;if(s.m==='stone'){sf=b[0];fr.add(b[0])}let back=0;for(const q of b){if(q.m==='stone'&&!fr.has(s)&&q!==sf){fr.add(s)}}
  let left=fr.has(s)&&b.some(q=>q.m==='stone')?0:p;for(const q of b)if(q!==sf)back+=sh(g,1-i,q)+(md(q).sh||0);
  if(md(s).mir){for(const q of b)if(q!==sf){add(q,sh(g,1-i,q)+(md(q).sh||0))}back=0}
  const mq=b.find(q=>md(q).mir);if(mq){back+=left;left=0}
  add(s,back);const ord=b.slice().sort((x,y)=>x.st-y.st);for(let j=0;j<ord.length;j++){const q=ord[j],need=Math.max(0,q.st-(dm.get(q)||0));const u=j===ord.length-1&&s.m!=='through'?left:Math.min(left,need);add(q,u);left-=u}
  if(s.m==='through'&&left>0)hit+=left}
 d.f-=hit;for(const s of atk)if(s.m!=='dance')s.t=1;
 for(const s of fr){s.fr=1;s.t=1}
 const A=[...dm].filter(([s,n])=>n>=s.st&&!fr.has(s)&&!md(s).safe).map(x=>x[0]);const gone=[];
 for(const s of A){if(a.r.includes(s)){give(g,i,s,gone);lost++}else if(d.r.includes(s)){give(g,1-i,s,gone);took++;}}
 if(took)for(const s of atk)if(s.m==='win'&&a.r.includes(s)&&(blk[s.id]||[]).length)s.t=0;
 return{hit,took,lost,fr:fr.size}}
const canB=(g,i)=>g.p[i].r.filter(s=>!s.t&&!s.fr);
// defender's best blocks: greedy improvement on the evaluation
function bestBlocks(g,i,atk,lvl,mods){const D=1-i,bl=canB(g,D);let blk={};const run=b=>{const q=cpG(g);const map=s=>q.p[i].r.find(x=>x.id===s.id),mb=s=>q.p[D].r.find(x=>x.id===s.id);const bb={};for(const k in b)bb[k]=b[k].map(mb);fight(q,i,atk.map(map),bb,mods);return evalG(q,D)};
 let best=run(blk);if(lvl===0)return blk;const used=new Map();for(let it=0;it<8;it++){let B=null;for(const b of bl){if(used.has(b.id)&&b.m!=='atlas')continue;for(const s of atk){if(s.m==='veil')continue;const cur=blk[s.id]||[];if(cur.includes(b))continue;const nb=Object.assign({},blk,{[s.id]:[...cur,b]});const v=run(nb);if(v>best+.01&&(!B||v>B.v))B={v,nb,b}}
   }
  // pairs on one attacker
  if(!B)for(const s of atk){if(s.m==='veil'||(blk[s.id]||[]).length)continue;for(let x=0;x<bl.length;x++)for(let y=x+1;y<bl.length;y++){if(used.has(bl[x].id)||used.has(bl[y].id))continue;const nb=Object.assign({},blk,{[s.id]:[bl[x],bl[y]]});const v=run(nb);if(v>best+.01&&(!B||v>B.v))B={v,nb,b:bl[x],b2:bl[y]}}}
  if(!B)break;blk=B.nb;best=B.v;used.set(B.b.id,1);if(B.b2)used.set(B.b2.id,1)}return blk}
// one answer (small thing) for side w in a fight; returns changed mods
function answer(g,i,w,atk,blk,mods){const p=g.p[w];if(!p.x.length||p.l<1)return null;const run=m=>{const q=cpG(g);const map=s=>q.p[i].r.find(x=>x.id===s.id),mb=s=>q.p[1-i].r.find(x=>x.id===s.id);const bb={};for(const k in blk)bb[k]=blk[k].map(mb);fight(q,i,atk.map(map),bb,m);return evalG(q,w)};
 const base=run(mods);let B=null;const inv=[];for(const s of atk){if(w===i)inv.push(s);else for(const b of blk[s.id]||[])inv.push(b)}
 for(let k=0;k<p.x.length;k++){const x=p.x[k];if(TH[x]>p.l)continue;if(x!=='lamp'&&x!=='mirror'&&x!=='cloth')continue;for(const s of inv){const o=mods[s.id]||{};const m=Object.assign({},mods,{[s.id]:Object.assign({},o,x==='lamp'?{sh:(o.sh||0)+2}:x==='mirror'?{mir:1}:{safe:1})});const v=run(m)-base;if(v>1.6&&(!B||v>B.v))B={v,m,k,x}}}
 if(!B)return null;p.x.splice(B.k,1);p.l-=TH[B.x];return B}
const subsets=(L,n)=>{const o=[];const N=1<<Math.min(L.length,n);for(let m=0;m<N;m++)o.push(L.filter((_,j)=>m>>j&1));return o};
function place(g,i,k){const p=g.p[i];const s=mk(k);s.o=i;p.r.push(s);p.l-=S[k][0];p.h.splice(p.h.indexOf(k),1);if(k==='twin'&&p.r.length<O.row){const t=mk(k);t.o=i;p.r.push(t)}
 if(s.m==='siren'){const t=g.p[1-i].r.filter(q=>!q.fr).sort((a,b)=>val(b)-val(a))[0];if(t){t.t=1;t.lock=1}}}
function turn(g,i,B,st){const p=g.p[i];p.n++;p.l=Math.min(O.cap,p.n);for(const s of p.r){if(s.lock){s.lock=0;s.z=0;continue}if(!s.fr)s.t=0;s.z=0;if(s.m==='grow'&&s.sh<5){s.sh++;s.st++}}
 const rd=()=>p.r.filter(s=>!s.t&&!s.z&&!s.fr&&(s.sh>0));
 // things for one's own turn
 if(B.x){for(let k=0;k<p.x.length;k++){const x=p.x[k];if(TH[x]>p.l)continue;if(x==='thread'){const c=g.p[1-i].r.filter(s=>s.o===i).sort((a,b)=>val(b)-val(a))[0];if(c&&val(c)>3.5&&p.r.length<O.row){g.p[1-i].r.splice(g.p[1-i].r.indexOf(c),1);c.t=0;c.fr=0;c.z=1;p.r.push(c);p.x.splice(k,1);p.l-=TH[x];k--;st&&st.x++}}
   else if(x==='bell'){const c=g.p[1-i].r.filter(s=>!s.t&&!s.fr).sort((a,b)=>val(b)-val(a))[0];if(c&&rd().length>1&&val(c)>5){c.t=1;p.x.splice(k,1);p.l-=1;k--;st&&st.x++}}}}
 const keep=B.x&&p.x.some(x=>x==='lamp'||x==='mirror'||x==='cloth')?B.keep:0;
 const lay=()=>{for(;;){const c=[...new Set(p.h)].filter(k=>S[k][0]<=p.l-(p.n>3?keep:0)&&p.r.length<O.row);if(!c.length)break;if(!B.think){place(g,i,c[ri(c.length)]);continue}c.sort((a,b)=>S[b][0]-S[a][0]);place(g,i,c[0])}};
 // attack
 let L=rd();let atk=[];if(L.length){if(!B.think)atk=L.filter(()=>rnd()<.5);else{let best=-1e9;L=L.sort((a,b)=>val(b)-val(a)).slice(0,6);for(const A of subsets(L,6)){const bl=bestBlocks(g,i,A,B.think>1?1:0,{});const q=cpG(g);const map=s=>q.p[i].r.find(x=>x.id===s.id),mb=s=>q.p[1-i].r.find(x=>x.id===s.id);const bb={};for(const k in bl)bb[k]=bl[k].map(mb);const at=A.map(map);const r=fight(q,i,at,bb,{});let v=evalG(q,i);
    if(B.think>1&&q.p[1-i].f>0){// what comes back: their ready ones against who is left standing
     for(const s of q.p[1-i].r)if(!s.fr&&!s.lock){s.t=0;s.z=0}const Lb=q.p[1-i].r.filter(s=>!s.fr&&s.sh>0);let w=-1e9;const bas=evalG(q,1-i);for(const C of [[],Lb,Lb.slice().sort((a,b)=>b.sh-a.sh).slice(0,2),Lb.filter(s=>s.sh>=3)]){const z=cpG(q);const mz=C.map(s=>z.p[1-i].r.find(x=>x.id===s.id));const b3=bestBlocks(z,1-i,mz,1,{});fight(z,1-i,mz,b3,{});w=Math.max(w,evalG(z,1-i)-bas)}v-=w*.8}
    if(v>best+1e-6){best=v;atk=A}}}}
 let r=null;if(atk.length){let blk=bestBlocks(g,i,atk,B.foeb,{});let mods={};if(B.foex){const y=answer(g,i,1-i,atk,blk,mods);if(y){mods=y.m;st&&st.xd++}}if(B.x){const y=answer(g,i,i,atk,blk,mods);if(y){mods=y.m;st&&st.x++}}r=fight(g,i,atk,blk,mods);if(st){st.att++;st.took+=r.took;st.lost+=r.lost;if(r.took&&r.lost)st.swap++;if(Object.keys(blk).some(k=>blk[k].length))st.blocked++}}
 else if(st)st.hold++;
 if(g.p[1-i].f>0)lay();if(st){st.nt++;st.on+=p.r.length+g.p[1-i].r.length;st.kinds+=new Set([...p.r,...g.p[1-i].r].map(s=>s.k)).size}return r}
const LV={random:{think:0,x:0,keep:0},greedy:{think:1,x:0,keep:0},think:{think:2,x:1,keep:1},nox:{think:2,x:0,keep:0}};
const POOL=(E.POOL||'kneel,kneel,soldier,soldier,bust,headless,mourner,pray,dancer,unfin,horse,siren,victory,atlas,medusa,head,colossus,twin').split(',');
const deal=()=>{const h=[];const P=POOL.slice();for(let k=0;k<O.hs;k++)h.push(P.splice(ri(P.length),1)[0]);if(!h.some(k=>S[k][0]<=1))h[0]='kneel';if(!h.some(k=>S[k][0]===2))h[1]='bust';return h};
const things=()=>{const P=Object.keys(TH);return Array.from({length:O.ht},()=>P.splice(ri(P.length),1)[0])};
function game(seed,A,B,st,fix){sd=seed*7919+17;for(let k=0;k<5;k++)rnd();const g={p:[0,1].map(i=>({h:deal(),x:things(),r:[],f:i?O.foef:O.flames,l:0,n:0}))};if(fix)g.p[0].h[2]=fix;const first=seed&1;const lead=[];let lastlead=0,flips=0;
 for(let t=0;t<O.max*2;t++){const i=(t+first)&1;const me=i?B:A,ot=i?A:B;const b=Object.assign({},me,{foeb:ot.think?1:(rnd()<.5?1:0),foex:ot.x});turn(g,i,b,i===0?st:null);const e=Math.sign(evalG(g,0)*(Math.abs(evalG(g,0))>3?1:0));if(e&&e!==lastlead){if(lastlead)flips++;lastlead=e}lead.push(evalG(g,0));if(g.p[1-i].f<=0)return{w:i===0?1:-1,t:(t>>1)+1,flips,lead,first,mine:g.p[0].r.filter(s=>s.o===1).length,theirs:g.p[1].r.filter(s=>s.o===0).length}}
 return{w:0,t:O.max,flips,lead,first,mine:0,theirs:0}}
module.exports={O,S,TH,game,LV,mk,fight,evalG,bestBlocks,cpG,place,turn,val,sh};
if(require.main===module){const n=+(process.argv[2]||100);const lim=+(E.LIM||20000);for(const pr of (E.PAIRS||'think-think,think-greedy,think-random,greedy-random,think-nox').split(',')){const [a,b]=pr.split('-');const st={att:0,took:0,lost:0,swap:0,blocked:0,hold:0,nt:0,on:0,kinds:0,x:0,xd:0};const R=[],t0=Date.now();for(let k=0;k<n&&Date.now()-t0<lim;k++)R.push(game(k+1,LV[a],LV[b],st,E.FIX));const N=R.length,p=x=>(100*x).toFixed(0)+'%',tn=R.map(r=>r.t).sort((x,y)=>x-y);
 const fw=R.filter(r=>r.w&&((r.w===1)===(r.first===0))).length/N;let cb=0;for(const r of R){const m=r.lead.slice(0,Math.floor(r.lead.length*.6));if(r.w===1&&Math.min(...m)<-6||r.w===-1&&Math.max(...m)>6)cb++}
 console.log(pr.padEnd(14),N,'win',p(R.filter(r=>r.w===1).length/N),'draw',p(R.filter(r=>!r.w).length/N),'| first wins',p(fw),'| turns',tn[N*.1|0]+'/'+tn[N>>1]+'/'+tn[N*.9|0],'| lead changes',(R.reduce((s,r)=>s+r.flips,0)/N).toFixed(1),'comeback',p(cb/N),'| attacks in',p(st.att/st.nt),'blocked',p(st.blocked/(st.att||1)),'took/lost a game',(st.took/N).toFixed(1)+'/'+(st.lost/N).toFixed(1),'both ways',p(st.swap/(st.att||1)),'| on field',(st.on/st.nt).toFixed(1),'kinds',(st.kinds/st.nt).toFixed(1),'| answers',(st.x/N).toFixed(1))}}
