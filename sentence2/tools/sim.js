/* SIM: plays whole runs without a screen, to balance Engine.TUNE and to check DESIGN's targets.
   node tools/sim.js [runs=100] [players=careful,casual,greedy,random] [chars=orator] [floors=3]
   node tools/sim.js [runs] shapes          one floor per run, each player only ever says ONE shape of sentence (with common sense)
   careful  tries every plain sentence and many long ones, looks one turn ahead, minds what IT will learn
   casual   has five ideas, skips the previews about half the time
   greedy   always the biggest harm on the foe · random says anything that is lit */
"use strict";
var E=require("../src/engine.js"),os=require("os"),cp=require("child_process"),_=E._;
/* try other numbers without touching the engine: SIM_TUNE='{"heal":{"floor":0.8}}' node tools/sim.js ... */
(function merge(a,b){Object.keys(b).forEach(function(k){if(b[k]&&typeof b[k]==="object"&&!Array.isArray(b[k]))merge(a[k],b[k]);else a[k]=b[k];});})(E.TUNE,JSON.parse(process.env.SIM_TUNE||"{}"));
function rng(seed){var a=seed|0;return function(){a=(a+0x6D2B79F5)|0;var t=Math.imul(a^(a>>>15),1|a);t=(t+Math.imul(t^(t>>>7),61|t))^t;return ((t^(t>>>14))>>>0)/4294967296;};}
function K(s,id){var h=s.hand.filter(function(h){return h.id===id;})[0];return h?E.kindOf(h.w):"noun";}
function W(s,id){var h=s.hand.filter(function(h){return h.id===id;})[0];return h?h.w:id;}
/* the plain sentences: (adj) who verb (adj) whom, only lit tiles */
function plain(s){
  var out=[],N0=E.next(s,[]);
  function grow(ids,want,then){var N=E.next(s,ids);Object.keys(N).forEach(function(id){if(K(s,id)===want)then(ids.concat([id]),N[id]);});}
  function who(ids){grow(ids,"verb",function(v,q){if(q.fizzle&&!/LOVES|HATES|KISSES|MARRIES|BECOMES/.test(W(s,v[v.length-1])))return;grow(v,"noun",function(o,r){if(!r.none)out.push(o);});});}
  Object.keys(N0).forEach(function(id){if(K(s,id)==="noun")who([id]);else if(K(s,id)==="adj")grow([id],"noun",who);});
  return out;
}
/* the longer ones that start from a given sentence */
function longer(s,ids,rand,max){
  var out=[],N=E.next(s,ids);
  Object.keys(N).forEach(function(j){
    var w=W(s,j),a=ids.concat([j]),M=E.next(s,a);
    if(w!=="AND"){Object.keys(M).forEach(function(c){out.push(a.concat([c]));});return;}
    var L=[];Object.keys(M).forEach(function(x){var k=K(s,x),b=a.concat([x]);if(M[x].fizzle)return;
      if(k==="noun"){var r=_.read(s,b);if(r&&r.ok)L.push(b);var Q=E.next(s,b);Object.keys(Q).forEach(function(v){if(!Q[v].fizzle)end(b.concat([v]));});}
      else if(k==="verb")end(b);});
    function end(b){var Q=E.next(s,b);Object.keys(Q).forEach(function(o){if(K(s,o)==="noun"&&!Q[o].none)L.push(b.concat([o]));});}
    while(L.length>max)L.splice(Math.floor(rand()*L.length),1);
    out=out.concat(L);
  });
  return out;
}
function shape(s,ids){return ids.map(function(id){var k=K(s,id);if(id==="me")return "ME";if(id==="foe")return "FOE";if(id.indexOf("c:")===0)return "CHIP";if(id.charAt(0)==="g")return "WHY";if(k==="noun")return "X";if(k==="adj")return "ADJ";var w=W(s,id);return k==="joint"?w:/^(BURNS|DROWNS|EATS|CUTS|BREAKS|BURIES)$/.test(w)?"HARM":w;}).join(" ");}
function kindOfPlay(s,ids,p){ /* what sort of idea it is, by what it does */
  var S=shape(s,ids);if(/WHENEVER/.test(S))return "standing";if(/BECAUSE/.test(S))return "revenge";
  if(/^(ADJ )?FOE /.test(S))return "command";var m=S.match(/LOVES|HATES|KISSES|MARRIES|STEALS|BECOMES/);if(m)return m[0];
  if(/AND/.test(S))return "two acts";if(p.effects.foe.d>=0)return "other";
  /* plain harm still differs by what it leaves behind: a fire, a weaker blow, a meal */
  var v=W(s,ids[ids.length-2]);return ids[ids.length-1]!=="foe"?"clear a thing":v==="BURNS"?"set alight":v==="DROWNS"?"weaken":v==="EATS"?"feed":"harm";
}
/* how good the room looks after it */
function worth(s,p,c){
  if(p.dies)return -1e4;if(p.wins)return 1000+p.effects.me.hp*3;
  var f=p.effects.foe,m=p.effects.me,v=-f.d*c.hit+m.d*c.life*(m.hp<8?1.5:1),T=p.effects.things;
  v+=f.fire*.8-m.fire*1.1;if(f.adj==="PAPER"&&s.foe.adj!=="PAPER")v+=1;if(f.stopped)v+=.3;
  Object.keys(T).forEach(function(id){var t=T[id];if(t.comes&&t.owner==="me"&&!t.gone)v+=.7;if(t.gone)v-=s.room.some(function(r){return r.id===id&&r.owner==="me";})?.8:0;if(t.taken==="foe")v-=1.2;if(t.taken==="me")v+=1;
    if(t.owner==="foe"&&t.comes&&!t.gone)v-=.8;
    if(t.line&&!t.gone&&!t.leaves)v+=t.owner==="foe"?-3:3.2;if(t.loves==="me"&&!t.gone)v+=1.6;if(t.hates==="foe"&&!t.gone)v+=1;if(t.loves==="foe")v-=1.5;if(t.adj&&t.owner!=="foe"&&!t.gone)v+=.5;});
  if(p.effects.foe.stopped)v+=.2;
  return v;
}
function wordValue(s,w){var k=E.kindOf(w),n=s.vocab.filter(function(v){return v.w===w;}).length,q={noun:3,verb:3,adj:2.6,joint:4}[k];
  q+=({HAMMER:1.5,RIVER:1.5,KNIFE:1.2,FIRE:1.6,WOLF:1.4,STORM:1,HEART:1,MIRROR:1,DOLL:1,MOTHER:1,COFFIN:1.3,GRAVE:.4,NAME:-.5,KEY:-1,BREAD:.6,HUNGRY:-.5,SECRET:-1,BECOMES:-.5,MARRIES:0,BECAUSE:1,WHENEVER:1})[w]||0;return q-n*1.2;}
var MARKV={bang:5,query:3,comma:5,dots:3,paren:3,amp:4,star:7,semi:4,quote:3,hash:3};
function rooms(s,rand,smart){
  var r;
  switch(s.phase){
    case "map":
      if(!smart){r=E.reachable(s);return {t:"enter",node:r[Math.floor(rand()*r.length)]};}
      var hp=s.me.hp/s.me.max,v=function(n){return {fight:3-(1-hp)*4,hard:5.5-(1-hp)*12,word:4,grave:2.5,booth:2.4+Math.min(2,s.heard.length/10),well:2+(1-hp)*9,it:0}[n.type];};
      var deep=function(r,i){var n=s.map.rows[r][i];return v(n)+(n.links.length?.9*Math.max.apply(null,n.links.map(function(j){return deep(r+1,j);})):0);};
      return {t:"enter",node:E.reachable(s).slice().sort(function(a,b){return deep(s.map.row+1,b)-deep(s.map.row+1,a);})[0]};
    case "reward":r=s.reward;
      if(r.marks.length&&s.marks.length<6)return {t:"takeMark",i:smart?r.marks.map(function(m,i){return [MARKV[m],i];}).sort(function(a,b){return b[0]-a[0];})[0][1]:0};
      if(r.home.length&&(!s.mine||rand()<.3)){var h=r.home.map(function(h,i){return [wordValue(s,h.w)+(h.adj?1:0),i];}).sort(function(a,b){return b[0]-a[0];})[0];return {t:"home",i:smart?h[1]:0};}
      if(r.words.length){var w=r.words.map(function(w,i){return [wordValue(s,w),i];}).sort(function(a,b){return b[0]-a[0];})[0];return smart?(w[0]>2.6||s.vocab.length<26?{t:"take",i:w[1]}:{t:"skip"}):{t:"take",i:Math.floor(rand()*r.words.length)};}
      return {t:"skip"};
    case "well":return {t:s.me.hp<s.me.max*.75?"heal":"grow"};
    case "grave":if(smart){var o=s.vocab.filter(function(v){return E.canAct(s,{t:"bury",id:v.id});}).sort(function(a,b){return wordValue(s,a.w)-wordValue(s,b.w);})[0];if(o&&s.vocab.length>20)return {t:"bury",id:o.id};}return {t:"leave"};
    case "booth":if(!s.left||!s.heard.length)return {t:"leave"};
      if(!smart)return {t:"unsay",i:Math.floor(rand()*s.heard.length)};
      return {t:"unsay",i:s.heard.map(function(h,i){return [h.v,i];}).sort(function(a,b){return b[0]-a[0];})[0][1]};
  }
}
function pickAct(s,pol,rand,o){
  var P=plain(s),L,best=null,bv=-1e9,all=[],i,p,v;
  function see(ids){var p=E.preview(s,ids);return p&&p.ok?p:null;}
  if(pol==="random"){L=P;if(rand()<.4&&P.length){var x=longer(s,P[Math.floor(rand()*P.length)],rand,10);if(x.length)L=x;}return L.length?{t:"say",ids:L[Math.floor(rand()*L.length)]}:{t:"hush"};}
  if(pol.indexOf("only:")===0){L=o.filter(s,P,rand);}
  else if(pol==="casual"){
    /* ideas a person has: something here or in hand that suits its verb, at the foe or for me */
    var good=P.filter(function(ids){var t=ids[ids.length-1],f=ids[0];return (t==="foe"||t==="me"&&/LOVES|KISSES/.test(shape(s,ids)))&&f!=="me"&&f!=="foe"&&!/FOE$/.test(shape(s,ids).replace(/HARM FOE|HATES FOE|KISSES FOE|MARRIES FOE|STEALS FOE/,""));});
    if(!good.length)good=P;L=[];for(i=0;i<5&&good.length;i++){var g=good[Math.floor(rand()*good.length)];if(rand()<.35){var y=longer(s,g,rand,4);if(y.length)g=y[Math.floor(rand()*y.length)];}L.push(g);}
    if(rand()<.35&&L.length)return {t:"say",ids:L[0]};
  }else{
    L=P.slice();
  }
  L.forEach(function(ids){p=see(ids);if(!p)return;v=pol==="greedy"?-p.effects.foe.d*10+p.effects.me.d*.1:pol==="casual"?-p.effects.foe.d+p.effects.me.d*.7+rand()*2+(p.wins?50:0)-(p.dies?30:0):worth(s,p,{hit:1,life:1});all.push({ids:ids,p:p,v:v});});
  if(pol==="careful"||pol==="greedy"){
    all.sort(function(a,b){return b.v-a.v;});
    var tops=all.slice(0,10).concat(all.filter(function(a){return a.v>-4;}).filter(function(){return rand()<.08;}).slice(0,6)),seen={};
    tops.forEach(function(a){longer(s,a.ids,rand,22).forEach(function(ids){var k=ids.join();if(seen[k])return;seen[k]=1;p=see(ids);if(!p)return;v=pol==="greedy"?-p.effects.foe.d*10+p.effects.me.d*.1:worth(s,p,{hit:1,life:1})-.25;all.push({ids:ids,p:p,v:v});});});
  }
  all.forEach(function(a){if(a.v>bv){bv=a.v;best=a;}});
  if(o)o.all=all;if(o)o.best=best;
  return best?{t:"say",ids:best.ids}:{t:"hush"};
}
/* only one shape, but said with common sense: suited doer, best preview of its kind; if the hand has none, the plainest thing that is not harm-free */
var SHAPES={
  "HARM WORDS ONLY":/^(?!.*(LOVES|HATES|KISSES|MARRIES|STEALS|BECOMES))(ADJ )?(X|ME) HARM (ADJ )?FOE/,"X HARMS FOE":/^(X|ADJ X|X HARM ADJ) HARM FOE$|^X HARM FOE$/,"ADJ + HARM":/^(ADJ X HARM FOE|X HARM ADJ FOE)$/,"X LOVES ME":/^(ADJ )?X LOVES ME$/,"X HATES FOE":/^(ADJ )?X HATES FOE$/,"FOE EATS X":/^(ADJ )?FOE HARM (X|FOE)$/,
  "X KISSES":/^(ADJ )?(X|ME) KISSES (ME|FOE)$/,"HARM AND ...":/AND/,"HARM WHENEVER":/WHENEVER/,"HARM BECAUSE":/BECAUSE/,"MARRIES":/MARRIES/,"STEALS":/STEALS/};
function shapeFilter(re,fallback){return function(s,P,rand){var L=P.filter(function(i){return re.test(shape(s,i));});
  if(/AND|WHEN|BECA|\?!/.test(String(re))){P.slice().sort(function(){return rand()-.5;}).slice(0,14).forEach(function(i){longer(s,i,rand,12).forEach(function(q){if(re.test(shape(s,q)))L.push(q);});});}
  if(!L.length)L=P.filter(function(i){return /^X HARM FOE$/.test(shape(s,i));});return L.length?L:P.slice(0,5);};}
function play(ch,seed,pol,floors){
  var s=E.newRun({char:ch,seed:seed}),rand=rng(seed*7919+13),st={pol:pol,ch:ch,win:false,floors:0,fights:{},verbs:{},shapes:{},nouns:{},tiles:0,said:0,foe:"",hands:0,h3:0,big:0,w12:0,wn:0,wmax:0,it:0,its:0,resay:0,refuse:0},n=0,t0=0,cur="",o={};
  if(pol.indexOf("only:")===0)o.filter=shapeFilter(SHAPES[pol.slice(5)]);
  while(s.phase!=="won"&&s.phase!=="lost"&&s.floor<floors){
    if(++n>3000)throw Error("stall "+ch+seed+pol);
    var a;
    if(s.phase==="fight"){
      cur=s.foe.fid;t0++;
      a=pickAct(s,pol,rand,o);
      if(pol==="careful"&&s.fx.turn&&o.all&&o.all.length){
        /* how many different ideas are within reach of the best one, and is the best one just the hardest hit */
        var b=o.best,k={};o.all.forEach(function(x){if(x.v>=b.v-3)k[kindOfPlay(s,x.ids,x.p)]=1;});
        var mx=Math.max.apply(null,o.all.map(function(x){return -x.p.effects.foe.d;}));st.hands++;if(Object.keys(k).length>=3)st.h3++;if(-b.p.effects.foe.d>=mx&&/^(ADJ )?X HARM (ADJ )?FOE$/.test(shape(s,b.ids)))st.big++;
        var wl=_.words(b.p.result);st.wn+=wl;if(wl>12)st.w12++;st.wmax=Math.max(st.wmax,wl);
      }
      if(a.t==="say"){var sh=shape(s,a.ids);st.shapes[sh]=(st.shapes[sh]||0)+1;st.said++;st.tiles+=a.ids.length;a.ids.forEach(function(id){var k=K(s,id),w=W(s,id);if(k==="verb")st.verbs[w]=(st.verbs[w]||0)+1;if(k==="noun")st.nouns[w]=(st.nouns[w]||0)+1;});}
      var hp0=s.me.hp;
    }else a=rooms(s,rand,pol!=="random"&&pol!=="casual"&&pol!=="greedy"||pol.indexOf("only")===0);
    var ev=E.act(s,a);if(!ev.length&&a.t!=="skip"&&a.t!=="leave")throw Error("illegal "+JSON.stringify(a)+" "+s.phase+" "+ch+seed+pol);
    if(cur&&s.phase!=="fight"){(st.fights[cur]=st.fights[cur]||[]).push([t0,s.phase==="lost"?1:0]);if(s.phase==="lost")st.foe=cur;cur="";t0=0;}
  }
  st.win=s.phase==="won"||s.floor>=floors;st.floors=s.floor+(s.phase==="won"?1:0);return st;
}
module.exports={play:play,plain:plain,longer:longer,shape:shape,pickAct:pickAct,rooms:rooms,rng:rng,SHAPES:SHAPES};
if(require.main!==module)return;
if(process.argv[2]==="--job"){process.once("message",function(j){j.list.forEach(function(q){process.send(play(q[0],q[1],q[2],j.floors));});process.disconnect();});return;}
var runs=+process.argv[2]||100,shapesOnly=process.argv[3]==="shapes",pols=shapesOnly?Object.keys(SHAPES).map(function(k){return "only:"+k;}):(process.argv[3]||"careful,casual,greedy,random").split(","),chars=(process.argv[4]||"orator").split(","),floors=shapesOnly?1:+process.argv[5]||3;
var jobs=[],i;chars.forEach(function(c){pols.forEach(function(p){for(i=1;i<=runs;i++)jobs.push([c,i,p]);});});
var nproc=Math.min(4,os.cpus().length),res=[],done=0;
for(i=0;i<nproc;i++)(function(i){var c=cp.fork(__filename,["--job"]);c.on("message",function(m){res.push(m);});c.on("exit",function(code){if(code)process.exitCode=1;if(++done===nproc)report();});c.send({list:jobs.filter(function(_,k){return k%nproc===i;}),floors:floors});})(i);
function pc(a,b){return b?Math.round(a/b*100)+"%":"-";}
function top(o,n,tot){return Object.keys(o).sort(function(a,b){return o[b]-o[a];}).slice(0,n).map(function(k){return k+" "+pc(o[k],tot);}).join(", ");}
function report(){
  chars.forEach(function(c){pols.forEach(function(p){
    var R=res.filter(function(r){return r.ch===c&&r.pol===p;}),N=R.length,m={},V={},S={},X={},said=0,til=0,z={hands:0,h3:0,big:0,w12:0,wn:0},mx=0,kill={};
    R.forEach(function(r){Object.keys(r.fights).forEach(function(f){(m[f]=m[f]||[]).push.apply(m[f],r.fights[f]);});[[r.verbs,V],[r.shapes,S],[r.nouns,X]].forEach(function(q){Object.keys(q[0]).forEach(function(k){q[1][k]=(q[1][k]||0)+q[0][k];});});said+=r.said;til+=r.tiles;Object.keys(z).forEach(function(k){z[k]+=r[k];});mx=Math.max(mx,r.wmax);if(r.foe)kill[r.foe]=(kill[r.foe]||0)+1;});
    console.log("\n"+c+" / "+p+"  ("+N+")   floor 1 "+pc(R.filter(function(r){return r.floors>=1;}).length,N)+(floors>1?"   floor 2 "+pc(R.filter(function(r){return r.floors>=2;}).length,N)+"   whole run "+pc(R.filter(function(r){return r.win;}).length,N):""));
    if(shapesOnly)return;
    console.log("  turns per fight (lost there): "+Object.keys(E.FOES).filter(function(f){return m[f];}).map(function(f){var a=m[f];return f+" "+(a.reduce(function(q,x){return q+x[0];},0)/a.length).toFixed(1)+" ("+pc(a.filter(function(x){return x[1];}).length,a.length)+")";}).join("  "));
    if(p==="careful"){console.log("  hands with 3+ different good ideas "+pc(z.h3,z.hands)+"   best = plain biggest harm "+pc(z.big,z.hands)+"   preview words avg "+(z.wn/z.hands).toFixed(1)+", over 12: "+pc(z.w12,z.hands)+", longest "+mx);
      console.log("  tiles per sentence "+(til/said).toFixed(1)+"   shapes: "+top(S,7,said)+"  ("+Object.keys(S).length+" different)\n  verbs: "+top(V,12,said)+"\n  nouns: "+top(X,14,said));}
  });});
}
