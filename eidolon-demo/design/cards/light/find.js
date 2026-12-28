// positions out of played battles where exactly one set of moves brings the last flame / the most, and a naive look at each card alone sees nothing in it
const B=require('./battle.js'),L=require('./light.js');const {N,W,T,CH,cp,settle,set,show}=L;
const t0=Date.now(),out=[];let seen=0;const lo=+process.argv[2]||1;
for(let sd=lo;Date.now()-t0<50000;sd++){B.play(sd,'greedy',null,(G)=>{ if(G.hand.length<2||G.turn<2)return;seen++;
  // all pairs of set-downs
  const base=G.g,M=B.moves(base,G.hand,0);if(M.length>170)return;let list=[];const solo=new Map();
  for(const m of M){const q=cp(base);set(q,m[2],m[1],1);const r=settle(q,1);solo.set(m,[r.ef,r.mf,r.hit[1],r.waves])}
  let best=null,cnt={};
  for(let i=0;i<M.length;i++)for(let j=0;j<M.length;j++){if(i===j||M[i][0]===M[j][0]||M[i][2]===M[j][2])continue;const q=cp(base);set(q,M[i][2],M[i][1],1);if(q.b[M[j][2]])continue;set(q,M[j][2],M[j][1],1);const r=settle(q,1);const v=(r.hit[1]?100:0)+r.ef*3-r.mf*2-(r.hit[0]?50:0);const k=r.hit[1]?'hit':r.ef;cnt[k]=(cnt[k]||0)+1;if(!best||v>best.v)best={v,a:M[i],b:M[j],r}}
  if(!best)return;const mx=Math.max(...[...solo.values()].map(s=>s[0])),anyhit=[...solo.values()].some(s=>s[2]);
  const types=new Set([best.a[1],best.b[1]]);const fancy=[...types].filter(t=>t!==T.plain).length;
  if(best.r.hit[1]&&!anyhit&&cnt.hit<=4&&best.r.waves>=2&&fancy>=1){out.push({sd,turn:G.turn,score:best.r.waves*3+best.r.ef+fancy*2-cnt.hit+(best.r.mf?2:0),best,cnt:cnt.hit,mx,g:cp(base),hand:[...G.hand],fl:[...G.fl]})}
 })}
out.sort((a,b)=>b.score-a.score);console.log('positions',seen,'found',out.length);
for(const o of out.slice(0,4)){console.log('--- seed',o.sd,'turn',o.turn,'score',o.score,'ways',o.cnt,'best single takes',o.mx,'hand',o.hand.map(t=>L.NAME[t]).join(' '),'flames',o.fl.join('-'));console.log(show(o.g,-1));const p=m=>L.NAME[m[1]]+' at col '+(m[2]%W+1)+' row '+((m[2]/W|0)+1);console.log('PLAY',p(o.best.a),'then',p(o.best.b),'=> takes',o.best.r.ef,'loses',o.best.r.mf,'waves',o.best.r.waves,'hit',o.best.r.hit.join());const q=cp(o.g);set(q,o.best.a[2],o.best.a[1],1);set(q,o.best.b[2],o.best.b[1],1);console.log(show(q,1));settle(q,1);console.log(show(q,1))}
