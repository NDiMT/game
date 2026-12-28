'use strict';const L=require('./light.js');const {W,H,N,T,NAME,NB,mk,cp,settle,set,on,show,colour}=L;const E=process.env;
let seed=1;const rnd=()=>{seed=(seed*1103515245+12345)&0x7fffffff;return seed/0x7fffffff},ri=n=>Math.floor(rnd()*n);
const P={per:+(E.PER||3),eshow:+(E.ESHOW||2),ehide:+(E.EHIDE||1),hand:+(E.HAND||9),foes:+(E.FOES||9),ms:+(E.MS||2),es:+(E.ES||4),goal:E.GOAL||'great',max:30,mine:(E.MINE||'plain,plain,plain,lamp,column,mirror,amphora,veiled,colossus,dancer,seated,mourner,atlas,gorgon,siren,bell,archer').split(','),theirs:(E.THEIRS||'plain,plain,plain,plain,lamp,colossus,seated,veiled,dancer').split(','),ione:E.IONE!=='0'};
const pick=(a,n)=>Array.from({length:n},()=>T[a[ri(a.length)]]);
const greatAt=(b,s)=>{for(let i=0;i<N;i++)if(b[i]===s*T.great)return i;return -1};
function newGame(sd){seed=sd*7919+13;for(let i=0;i<5;i++)rnd();const G={fl:[+(E.FL||3),+(E.EFL||E.FL||3)],g:mk(),hand:pick(P.mine,P.hand),foe:pick(P.theirs,P.foes),turn:0,intent:[]};
 if(E.FIX)G.hand[0]=T[E.FIX];
 for(let tr=0;tr<300;tr++){const g=mk();if(P.goal==='great')g.b[L.at(W>>1,0)]=-T.great;if(P.ione)g.b[L.at(W>>1,H-1)]=T.great;let k=0;while(k<P.es){const c=ri(W*2);if(!g.b[c]){g.b[c]=-T.plain;k++}}k=0;while(k<P.ms){const c=N-1-ri(W*2);if(!g.b[c]){g.b[c]=T.plain;k++}}const q=cp(g),r=settle(q,-1);if(!r.mf&&!r.ef){G.g=g;break}}
 plan(G);return G}
function over(G){const b=G.g.b,m=on(b,1),e=on(b,-1);if(P.goal==='great'){if(G.fl[1]<=0)return 1;if(G.fl[0]<=0)return -1;for(let i=0;i<N;i++)if(!b[i])return 0;G.full=1;return G.fl[0]!==G.fl[1]?(G.fl[0]>G.fl[1]?1:-1):(m>e?1:-1)}
 if(!e)return 1;if(!m)return -1;for(let i=0;i<N;i++)if(!b[i])return 0;return m>e?1:-1}
function score(g,r,s,last){let v=0;for(const x of r.out){const t=Math.abs(x);v+=(x*s<0?1:-1)*(t===T.great?1000:10)}v+=(on(g.b,s)-on(g.b,-s))*1.5;v+=(r.hit[s>0?1:0]-r.hit[s>0?0:1])*(+(E.HV||28));
 if(P.goal==='great'){const f=(k)=>{const i=greatAt(g.b,k);if(i<0)return 0;let q=0;for(const n of NB[i])if(n>=0){if(!g.b[n]){const c=colour(g,n,-k);q+=c===-k?4:c===k?-1:0}else if(g.b[n]*k<0&&g.b[n]!==T.column)q+=2.5;else if(g.b[n]*k>0)q-=1.5}return q};v+=f(-s)-f(s)}
 // loose ones: my statues beside a place where one more of theirs would turn it
 let risk=0;for(let i=0;i<N;i++)if(!g.b[i]&&!g.st[i]){const [m,e]=L.lit(g,i);const a=s>0?m:e,d=s>0?e:m;let fr=0;for(const n of NB[i])if(n>=0&&!g.b[n])fr++;if(a&&d+Math.min(2,fr)>=a)risk+=a;if(d&&a+Math.min(2,fr)>=d)risk-=d}
 return v-risk*.7}
function moves(g,hand,mask){const seen=new Set(),o=[];for(let h=0;h<hand.length&&h<28;h++)if(!(mask>>h&1)){const t=hand[h];if(seen.has(t))continue;seen.add(t);for(let c=0;c<N;c++)if(!g.b[c])o.push([h,t,c])}return o}
function best(g0,hand,s,per,BW,after,noise){const ev=g=>{const q=cp(g),r=settle(q,s);let v=score(q,r,s);if(after&&Math.abs(v)<6000)v=after(q,v);return v+(noise?rnd()*noise:0)};
 let beam=[{g:cp(g0),mask:0,pl:[],s:-1e9}],B=null;
 for(let k=0;k<per;k++){const nx=[],seen=new Set();for(const n of beam)for(const mv of moves(n.g,hand,n.mask)){const q=cp(n.g);set(q,mv[2],mv[1],s);const key=q.b.join();if(seen.has(key))continue;seen.add(key);const sc=ev(q);nx.push({g:q,mask:n.mask|1<<mv[0],pl:[...n.pl,mv],s:sc})}
  if(!nx.length)break;nx.sort((a,b)=>b.s-a.s);if(!B||nx[0].s>B.s)B=nx[0];beam=nx.slice(0,BW)}
 return B?B.pl:[]}
function plan(G){G.intent=best(G.g,G.foe,-1,P.eshow,1,null,3)}
function apply(G,hand,pl,s){const hs=[];for(const [h,t,c] of pl)if(!G.g.b[c]){set(G.g,c,t,s);hs.push(h)}hs.sort((a,b)=>b-a).forEach(h=>hand.splice(h,1))}
function done(G,s){const r=settle(G.g,s);for(const v of r.out){const t=Math.abs(v);if(t!==T.great)(v>0?G.foe:G.hand).push(t)}G.fl[0]-=r.hit[0];G.fl[1]-=r.hit[1];G.g.dk.fill(0);return r}
const BOTS={random:G=>{const g=cp(G.g),pl=[];let mask=0;for(let k=0;k<P.per;k++){const m=moves(g,G.hand,mask);if(!m.length)break;const v=m[ri(m.length)];set(g,v[2],v[1],1);mask|=1<<v[0];pl.push(v)}return pl},
 greedy:G=>best(G.g,G.hand,1,P.per,1,null,.01),
 look:G=>best(G.g,G.hand,1,P.per,+(E.BW||6),(q,v)=>{const g=cp(q);g.dk.fill(0);for(const [h,t,c] of G.intent)if(!g.b[c])set(g,c,t,-1);const r=settle(g,-1);return v*.6+score(g,r,1)},.01)};
function play(sd,bot,st,vb){const G=newGame(sd);let r=0;for(;;){G.turn++;const before=cp(G.g);const pl=BOTS[bot](G);
  if(st){const q=cp(G.g);let pv=settle(cp(q),1);for(const mv of pl){set(q,mv[2],mv[1],1);const x=settle(cp(q),1);const d=Math.abs(x.ef-pv.ef)+Math.abs(x.mf-pv.mf);st.ch[Math.min(4,d)]++;pv=x}}
  if(vb)vb(G,pl,before);
  apply(G,G.hand,pl,1);let x=done(G,1);if(st){st.tk[Math.min(5,x.ef)]++;st.wv[Math.min(5,x.waves)]++;st.T1+=x.ef;st.T2+=x.mf;if(x.mf&&x.ef>x.mf)st.sac++;st.nt++;st.on+=on(G.g.b,1)+on(G.g.b,-1);for(const mv of pl)st.used[mv[1]]=(st.used[mv[1]]||0)+1}
  if(r=over(G))break;apply(G,G.foe,G.intent,-1);for(let z=0;z<P.ehide;z++)apply(G,G.foe,best(G.g,G.foe,-1,1,1,null,1),-1);x=done(G,-1);if(st){st.T1+=x.ef;st.T2+=x.mf}if(r=over(G))break;if(G.turn>=P.max)break;plan(G)}
 return{r,turns:G.turn,full:G.full||0,fl:G.fl}}
module.exports={P,newGame,play,best,BOTS,over,moves,plan,apply,done,score,greatAt};
if(require.main===module){const n=+(process.argv[2]||100),lim=+(E.LIM||14000);for(const bot of (E.BOTSET||'random,greedy,look').split(',')){const st={ch:[0,0,0,0,0],tk:[0,0,0,0,0,0],wv:[0,0,0,0,0,0],T1:0,T2:0,sac:0,nt:0,on:0,used:{}};const R=[],t0=Date.now();for(let i=0;i<n&&Date.now()-t0<lim;i++)R.push(play(i+1,bot,st));const p=x=>(100*x).toFixed(0)+'%',tn=R.map(r=>r.turns).sort((a,b)=>a-b),k=R.length,cs=st.ch.reduce((a,b)=>a+b,0)||1;
 console.log(bot.padEnd(7),k,'win',p(R.filter(r=>r.r===1).length/k),'lose',p(R.filter(r=>r.r===-1).length/k),'stall',p(R.filter(r=>!r.r).length/k),'turns',tn[k*.1|0]+'/'+tn[k>>1]+'/'+tn[k*.9|0],'byfull',p(R.filter(r=>r.full).length/k),'took',(st.T1/k).toFixed(1),'lost',(st.T2/k).toFixed(1),'on field',(st.on/st.nt).toFixed(0),'| a card changes 0/1/2/3/4+',st.ch.map(x=>p(x/cs)).join(' '),'| turns taking 0..5+',st.tk.map(x=>p(x/st.nt)).join(' '),'| waves',st.wv.map(x=>p(x/st.nt)).join(' '),'| sacrifice',p(st.sac/st.nt))}}
