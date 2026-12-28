// SHINE: many shine on one; if their light reaches her stone she goes over. Who has shone stands with her back turned till her side's next turn.
'use strict';const E=process.env;const D=require('./duel.js');const {S,TH,mk}=D;
const O={fl:+(E.FL||12),ff:+(E.FF||E.FL||12),row:+(E.ROW||6),cap:+(E.CAP||7),hs:+(E.HS||7),ht:+(E.HT||3),back:+(E.BACK||0),arrive:E.ARRIVE||'turned',max:30,start:+(E.START||0),guard:E.GUARD!=='0',sec:+(E.SEC||0),sec1:E.SEC1||'',night:+(E.NIGHT||0),same:+(E.SAME===undefined?1:E.SAME),swap:E.SWAP!=='0',one:E.ONE!=='0',tired:E.TIRED==='1'};
let sd=1;const rnd=()=>{sd=(Math.imul(sd,1103515245)+12345)&0x7fffffff;return sd/0x7fffffff},ri=n=>Math.floor(rnd()*n);
const cs=s=>({k:s.k,sh:s.sh,st:s.st,m:s.m,c:s.c,t:s.t,z:s.z,fr:s.fr,id:s.id,o:s.o,lock:s.lock}),cp=p=>({sec:p.sec,h:p.h.slice(),x:p.x.slice(),r:p.r.map(cs),f:p.f,l:p.l,n:p.n}),cpG=g=>({p:[cp(g.p[0]),cp(g.p[1])]});
const MAT={kneel:'marble',dancer:'marble',unfin:'marble',victory:'marble',twin:'marble',soldier:'clay',headless:'clay',horse:'clay',itshead:'clay',bust:'alabaster',siren:'alabaster',pray:'alabaster',mourner:'night',medusa:'night',atlas:'bronze',head:'bronze',colossus:'bronze'};
const togetherness=A=>{if(!O.same||A.length<2)return 0;const c={};for(const a of A)c[MAT[a.k]]=(c[MAT[a.k]]||0)+1;return Object.values(c).some(x=>x>1)?O.same:0};
const val=s=>s.fr?-.4:(s.sh*1.1+s.st*.75+(s.m?1.1:0)+(s.m==='grow'?1.2:0)+(s.m==='horse'?1:0));
const shi=(g,i,s)=>s.sh+(s.m==='grief'?g.p[1-i].r.reduce((a,q)=>a+(q.o===i?1:0),0):0);
const stone=s=>Math.max(1,s.st-(s.t?O.back:0));
const w=f=>f<=0?-500:f*1.2-10/(f+1);
function evalG(g,i){let v=0;for(const s of g.p[i].r)v+=val(s);for(const s of g.p[1-i].r)v-=val(s);return v+w(g.p[i].f)-w(g.p[1-i].f)+(g.p[i].h.length-g.p[1-i].h.length)*1.2+(g.p[i].x.length-g.p[1-i].x.length)*.8}
// plan: array of [attackerId, targetId|0]; guards: {attackerId:guardId}: a guard takes the light of one
function resolve(g,i,plan,guards,mods,log){const me=g.p[i],ot=g.p[1-i];const by=new Map();for(const [a,t] of plan){if((mods[a]||{}).out)continue;const c=guards[a]||t;if(!by.has(c))by.set(c,[]);by.get(c).push(a)}
 let took=0,hit=0,froze=0,back=0;const moves=[];for(const [a] of plan){const s=me.r.find(q=>q.id===a);if(s&&s.m!=='dance')s.t=1}
 for(const [c,as] of by){const A=as.map(a=>me.r.find(s=>s.id===a)).filter(Boolean);let sum=togetherness(A);for(const a of A)sum+=shi(g,i,a)+((mods[a.id]||{}).sh||0);
  const q=c?ot.r.find(s=>s.id===c):null;if(!q){if(!c){ot.f-=sum;hit+=sum}continue}const m=mods[q.id]||{};
  if(m.mir){const b=A.slice().sort((x,y)=>val(y)-val(x)).find(x=>stone(x)<=sum);if(b)moves.push([i,b]);continue}
  if(q.m==='stone')for(const a of A){a.lock=1;a.t=1;froze++}
  if(m.safe)continue;const over=sum-stone(q)-(m.sn||0);
  if(over>=0){moves.push([1-i,q]);if(A.some(a=>a.m==='through')&&over>0){ot.f-=over;hit+=over}for(const a of A)if(a.m==='win')a.t=0}}
 for(const [side,s] of moves){const p=g.p[side],q=g.p[1-side];const k=p.r.indexOf(s);if(k<0)continue;p.r.splice(k,1);if(side===1-i)took++;else back++;if(log)log.push(s.k);
  if(s.m==='head'&&p.r.length<O.row){const h=mk('plain');h.k='itshead';h.sh=1;h.st=1;h.o=side;h.z=1;p.r.push(h)}
  if(s.m==='horse'){for(let a=0;a<2;a++)if(p.r.length<O.row){const h=mk('soldier');h.o=side;h.z=1;p.r.push(h)}s.m=''}
  if(O.arrive==='gone')continue;s.t=O.arrive==='turned'?1:0;s.z=1;s.fr=0;if(O.arrive==='hand'||q.r.length>=O.row){if(S[s.k])q.h.push(s.k)}else q.r.push(s)}
 return{took,hit,froze,back}}
const fresh=(g,i)=>g.p[i].r.filter(s=>!s.t&&!s.z&&!s.fr&&!s.lock&&s.sh>0),ward=(g,i)=>O.guard?g.p[i].r.filter(s=>!s.t&&!s.fr&&!s.lock):[];
const sim=(g,i,plan,gd,mods,who)=>{const q=cpG(g);resolve(q,i,plan,gd,mods);return evalG(q,who)};
function guardsFor(g,i,plan,lvl){const gd={};if(!lvl||!plan.length)return gd;const d=1-i;let best=sim(g,i,plan,gd,{},d);const T=plan.filter(([a])=>(g.p[i].r.find(s=>s.id===a)||{}).m!=='veil');const used=new Set();const W=ward(g,d);
 for(let k=0;k<5;k++){let B=null;for(const s of W){if(used.has(s.id)&&s.m!=='atlas')continue;for(const [a,t] of T){if(t===s.id||gd[a])continue;const n=Object.assign({},gd,{[a]:s.id});const v=sim(g,i,plan,n,{},d);if(v>best+.01&&(!B||v>B.v))B={v,n,s}}}
  if(!B&&k===0&&W.length>1){for(const s of W)for(const q of W)if(s.id<q.id)for(const [a,t] of T)for(const [b,u] of T)if(a!==b&&t!==s.id&&u!==q.id){const n={[a]:s.id,[b]:q.id};const v=sim(g,i,plan,n,{},d);if(v>best+.01&&(!B||v>B.v))B={v,n,s,q}}}
  if(!B)break;best=B.v;Object.assign(gd,B.n);used.add(B.s.id);if(B.q)used.add(B.q.id)}return gd}
function answer(g,i,who,plan,gd,mods){const p=g.p[who];const base=sim(g,i,plan,gd,mods,who);let B=null;const at=plan.map(q=>q[0]),df=[...new Set(plan.map(q=>gd[q[0]]||q[1]))].filter(Boolean);
 for(let k=0;k<p.x.length;k++){const x=p.x[k];if(TH[x]>p.l)continue;const inv=who===i?(x==='lamp'?at:[]):x==='bell'?at:(x==='mirror'||x==='cloth'||x==='lamp')?df:[];for(const s of inv){const o=mods[s]||{};const m=Object.assign({},mods,{[s]:Object.assign({},o,x==='lamp'?(who===i?{sh:(o.sh||0)+2}:{sn:(o.sn||0)+2}):x==='bell'?{out:1}:x==='mirror'?{mir:1}:{safe:1})});const v=sim(g,i,plan,gd,m,who)-base;if(v>1.5&&(!B||v>B.v))B={v,m,k,x}}}
 if(!B)return null;p.x.splice(B.k,1);p.l-=TH[B.x];return B}
function plans(g,i,n){const L=fresh(g,i),T=g.p[1-i].r.filter(s=>!s.fr);const out=[[]];if(!L.length)return out;out.push(L.map(s=>[s.id,0]));
 for(let k=0;k<n;k++){const left=L.slice(),pl=[];const ts=T.slice().sort((a,b)=>val(b)/stone(b)-val(a)/stone(a)+(rnd()-.5)*4);for(const t of ts){if(rnd()<.2)continue;let need=stone(t),pick=[];const c=left.slice().sort((a,b)=>rnd()<.7?shi(g,i,a)-shi(g,i,b):rnd()-.5);const one=c.find(s=>shi(g,i,s)>=need);if(one)pick=[one];else{let u=0;for(const s of c.reverse()){if(u>=need)break;pick.push(s);u+=shi(g,i,s)}if(u<need)continue}for(const s of pick){pl.push([s.id,t.id]);left.splice(left.indexOf(s),1)}if(!left.length)break}
  const r=rnd();if(r<.4)for(const s of left)pl.push([s.id,0]);else if(r<.7)for(const s of left)if(rnd()<.5)pl.push([s.id,0]);out.push(pl)}return out}
function refresh(g,i){const p=g.p[i];p.n++;p.l=Math.min(O.cap,p.n+O.start+(p.sec?O.sec:0));if(O.night&&p.n>=O.night)p.f--;for(const s of p.r){if(s.lock){s.lock=0;s.z=0;s.t=1;continue}if(!s.fr)s.t=0;s.z=0;if(s.m==='grow'&&s.sh<5){s.sh++;s.st++}}}
function reply(g,j){// best simple reply of side j to g (as if its turn began): gain in its eval
 for(const s of g.p[j].r){if(!s.fr&&!s.lock)s.t=0;s.z=0}const b=evalG(g,j);let best=0;for(const pl of plans(g,j,6)){if(!pl.length)continue;const gd=guardsFor(g,j,pl,1);best=Math.max(best,sim(g,j,pl,gd,{},j)-b)}return best}
function place(g,i,k){const p=g.p[i];const s=mk(k);s.o=i;p.r.push(s);p.l-=S[k][0];p.h.splice(p.h.indexOf(k),1);if(k==='twin'&&p.r.length<O.row){const t=mk(k);t.o=i;p.r.push(t)}
 if(s.m==='siren'){const t=g.p[1-i].r.filter(q=>!q.fr).sort((a,b)=>val(b)-val(a))[0];if(t){t.t=1;t.lock=1}}}
function turn(g,i,B,st){const p=g.p[i];refresh(g,i);
 if(B.x)for(let k=0;k<p.x.length;k++){const x=p.x[k];if(TH[x]>p.l)continue;if(x==='thread'){const c=g.p[1-i].r.filter(s=>s.o===i).sort((a,b)=>val(b)-val(a))[0];if(c&&val(c)>4&&p.r.length<O.row){g.p[1-i].r.splice(g.p[1-i].r.indexOf(c),1);c.t=0;c.fr=0;c.z=1;p.r.push(c);p.x.splice(k,1);p.l-=TH[x];k--;st&&st.x++}}
   else if(x==='bell'){const c=ward(g,1-i).sort((a,b)=>b.st-a.st)[0];if(c&&fresh(g,i).length>1&&c.st>3){c.t=1;p.x.splice(k,1);p.l-=1;k--;st&&st.x++}}}
 let pl=[];const L=fresh(g,i);if(L.length){if(B.only==='burn')pl=L.map(s=>[s.id,0]);else if(!B.think){const T=[0,...g.p[1-i].r.map(s=>s.id)];pl=L.filter(()=>rnd()<.7).map(s=>[s.id,T[ri(T.length)]])}
  else{let best=-1e9;const b0=evalG(g,i);for(const c of plans(g,i,B.think>1?26:20)){const gd=guardsFor(g,i,c,B.think>1?1:0);const q=cpG(g);resolve(q,i,c,gd,{});let v=evalG(q,i)-b0;if(B.think>1&&q.p[1-i].f>0){v-=reply(q,1-i)*.85}if(v>best+1e-6){best=v;pl=c}}}}
 let r=null;if(pl.length){const gd=guardsFor(g,i,pl,B.foeg);let mods={};if(B.foex){const y=answer(g,i,1-i,pl,gd,mods);if(y){mods=y.m;st&&st.xd++}}if(B.x){const y=answer(g,i,i,pl,gd,mods);if(y){mods=y.m;st&&st.x++}}
  const held=L.length-pl.length;r=resolve(g,i,pl,gd,mods);if(st){st.att++;st.took+=r.took;st.fz+=r.froze;st.held+=held>0;st.gd+=Object.keys(gd).length>0;const n={};pl.forEach(([a,t])=>t&&(n[t]=(n[t]||0)+1));if(Object.values(n).some(x=>x>1))st.join++;st.tk[Math.min(3,r.took)]++}}else if(st){st.hold++}
 if(g.p[1-i].f>0)for(;;){if(O.swap&&B.think&&p.r.length>=O.row){const lo=p.r.slice().sort((a,b)=>val(a)-val(b))[0];const k=[...new Set(p.h)].filter(k=>S[k][0]<=p.l).sort((a,b)=>S[b][0]-S[a][0])[0];if(k&&lo&&S[k][0]>lo.c+1&&val(mk(k))>val(lo)+2){p.r.splice(p.r.indexOf(lo),1);if(S[lo.k])p.h.push(lo.k);if(st)st.sw=(st.sw||0)+1}}const c=[...new Set(p.h)].filter(k=>S[k][0]<=p.l-(B.x&&p.n>3&&p.x.length?1:0)&&p.r.length<O.row);if(!c.length)break;place(g,i,B.think?c.sort((a,b)=>S[b][0]-S[a][0])[0]:c[ri(c.length)])}
 if(st){st.nt++;st.on+=p.r.length+g.p[1-i].r.length}return r}
const LV={burn:{think:1,x:0,only:'burn'},random:{think:0,x:0},greedy:{think:1,x:0},think:{think:2,x:1},nox:{think:2,x:0}};
const POOL=(E.POOL||'kneel,kneel,soldier,soldier,bust,headless,mourner,pray,dancer,unfin,horse,siren,victory,atlas,medusa,head,colossus,twin').split(',');
const deal=()=>{const h=[];const P=POOL.slice();for(let k=0;k<O.hs&&P.length;k++)h.push(P.splice(ri(P.length),1)[0]);if(!h.some(k=>S[k][0]<=1))h[0]='kneel';if(!h.some(k=>S[k][0]===2))h[1]='bust';return h};
const things=()=>{const P=Object.keys(TH);return Array.from({length:Math.min(O.ht,P.length)},()=>P.splice(ri(P.length),1)[0])};
function game(seed,A,B,st,fix,vb){sd=seed*7919+17;for(let k=0;k<5;k++)rnd();const g={p:[0,1].map(i=>({h:deal(),x:things(),r:[],f:i?O.ff:O.fl,l:0,n:0}))};if(fix)g.p[0].h[2]=fix;const first=seed&1;g.p[1-first].sec=1;if(O.sec1)for(const k of O.sec1.split('+')){const c=mk(k);c.o=1-first;c.z=0;g.p[1-first].r.push(c)}const lead=[];let ll=0,fp=0;
 for(let t=0;t<O.max*2;t++){const i=(t+first)&1;const me=i?B:A,ot=i?A:B;if(vb)vb(g,i,t);turn(g,i,Object.assign({},me,{foeg:ot.think?1:(rnd()<.5?1:0),foex:ot.x}),i===0?st:null);const v=evalG(g,0),e=Math.abs(v)>3?Math.sign(v):0;if(e&&e!==ll){if(ll)fp++;ll=e}lead.push(v);if(g.p[i].f<=0||g.p[1-i].f<=0)return{w:(g.p[1-i].f<=0?i===0:i!==0)?1:-1,t:(t>>1)+1,fp,lead,first,won:g.p[0].r.filter(s=>s.o===1).length}}
 return{w:0,t:O.max,fp,lead,first,won:0}}
module.exports={O,LV,game,cpG,resolve,evalG,val,shi,stone,fresh,ward,plans,guardsFor,turn};
if(require.main===module){const n=+(process.argv[2]||100),lim=+(E.LIM||20000);for(const pr of (E.PAIRS||'think-think').split(',')){const [a,b]=pr.split('-');const st={att:0,took:0,fz:0,held:0,gd:0,join:0,hold:0,nt:0,on:0,x:0,xd:0,tk:[0,0,0,0]};const R=[],t0=Date.now();for(let k=0;k<n&&Date.now()-t0<lim;k++)R.push(game(k+1,LV[a],LV[b],st,E.FIX));const N=R.length,p=x=>(100*x).toFixed(0)+'%',tn=R.map(r=>r.t).sort((x,y)=>x-y);let cb=0;for(const r of R){const m=r.lead.slice(0,Math.floor(r.lead.length*.7));if(r.w===1&&Math.min(...m)<-6||r.w===-1&&Math.max(...m)>6)cb++}
 console.log((E.TAG||'').padEnd(12)+pr.padEnd(14),N,'win',p(R.filter(r=>r.w===1).length/N),'draw',p(R.filter(r=>!r.w).length/N),'| first',p(R.filter(r=>r.w&&((r.w===1)===(r.first===0))).length/N),'| turns',tn[N*.1|0]+'/'+tn[N>>1]+'/'+tn[N*.9|0],'| lead ch',(R.reduce((s,r)=>s+r.fp,0)/N).toFixed(1),'comeback',p(cb/N),'| attacks',p(st.att/st.nt),'guarded',p(st.gd/(st.att||1)),'some held back',p(st.held/(st.att||1)),'join',p(st.join/(st.att||1)),'| took 0/1/2/3+',st.tk.map(x=>p(x/(st.att||1))).join(' '),'a game',(st.took/N).toFixed(1),'stone',(st.fz/N).toFixed(1),'| field',(st.on/st.nt).toFixed(1),'| swaps',((st.sw||0)/N).toFixed(1),'answers',((st.x+st.xd)/N).toFixed(1),'| his ones with me at the end',(R.filter(r=>r.w===1).reduce((s,r)=>s+r.won,0)/Math.max(1,R.filter(r=>r.w===1).length)).toFixed(1))}}
