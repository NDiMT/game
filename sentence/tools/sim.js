/* SIM: plays whole runs without a screen, to balance the numbers in Engine.TUNE.
   node tools/sim.js [runs=400] [policies=careless,thoughtful,deaf] [chars=orator,liar,drunk,mute]
   careless   says whatever hurts, looks at nothing
   thoughtful tries every sentence in hand against what is coming, and minds what IT will learn
   deaf       is thoughtful in every way but one: it ignores what IT learns
   A swallow is only ever what the screen allows: the words on the line (one per slot, two verbs with AND) or the whole hand.
   Prints win rates, fight lengths, and which words and marks go with winning. */
"use strict";
var E=require("../src/engine.js"),path=require("path"),cp=require("child_process"),os=require("os");
var _=E._,NUM={ONE:1,TWO:2,THREE:3,FOUR:4,FIVE:5,SIX:6,SEVEN:7,EIGHT:8,NINE:9};
function rng(seed){var a=seed|0;return function(){a=(a+0x6D2B79F5)|0;var t=Math.imul(a^(a>>>15),1|a);t=(t+Math.imul(t^(t>>>7),61|t))^t;return ((t^(t>>>14))>>>0)/4294967296;};}

/* every different sentence the hand can say */
function sentences(s){
  var by={how:[],verb:[],and:[],amt:[],whom:[],when:[]},seen={};
  s.hand.forEach(function(h){if(h.stuck||h.struck||(seen[h.w]=(seen[h.w]||0)+1)>1)return;by[E.kindOf(h.w)].push(h);});
  var out=[],hows=[null].concat(by.how),whens=[null].concat(by.when),vs=by.verb.map(function(v){return [v];});
  if(by.and.length)by.verb.forEach(function(a){by.verb.forEach(function(b){if(a!==b)vs.push([a,by.and[0],b]);});});
  hows.forEach(function(h){vs.forEach(function(v){by.amt.forEach(function(n){by.whom.forEach(function(t){whens.forEach(function(w){
    out.push((h?[h]:[]).concat(v,[n,t],w?[w]:[]));
  });});});});});
  return out;
}
function learn(s,words){if(s.foe.isIt||words.indexOf("QUIETLY")>=0||s.marks.indexOf("paren")>=0&&!s.fx.said)return 0;return words.indexOf("LOUDLY")>=0?2:1;}

/* how good the world looks if the turn ended here */
function worth(b,s0,k){
  if(b.me.hp<=0)return -1e5;
  if(b.foe.hp<=0)return 5000+b.me.hp*2;
  var fx=E.forecast(b),v=0,foeHp=b.foe.hp,st=b.foe.bleed;
  if(fx.dies)v-=600;
  var need=b.me.max*.5,hp=fx.hp;
  v+=hp*(k.block)+Math.min(0,hp-need)*.35;
  v-=foeHp;
  v+=Math.min(foeHp,st*(st+1)/2)*.75;
  v-=b.me.bleed*(b.me.bleed+1)/2*.8;
  v-=b.me.curse*.8;v+=b.foe.curse*.15;
  b.slow.forEach(function(x){if(x.who!=="me")return;x.verbs.forEach(function(vb,i){var n=x.ns[i],g=vb==="SHIELD"?.75:vb==="BLEED"?1:vb==="MEND"?.8:.95,sgn=vb==="SHIELD"||vb==="MEND"?-1:1;
    if(x.whom!=="ME")v+=n*g*sgn;if(x.whom!=="THEM")v-=n*g*sgn;});});
  return v;
}
function bestSaying(s,k){
  var b0=_.box(s),base=worth(b0,s,k),best=null,bv=base+.5;
  sentences(s).forEach(function(hs){
    var words=hs.map(function(h){return h.w;}),b=_.box(s);
    _.speak(b,"me",words,[]);
    b.fx.verbs=b.fx.verbs.concat(words.filter(function(w){return E.kindOf(w)==="verb";}));b.fx.spoken++;
    if(words.indexOf("ME")>=0)b.fx.aimed++;
    if(b.foe.id==="parrot")b.fx.echo=_.calc(s,"me",words).amount;
    var v=worth(b,s,k);
    if(k.minds)v-=learn(s,words)*E.threat(s,words)*k.minds*(s.char==="mute"?k.mute:1); /* it says less, so each thing is repeated more */
    v-=words.length*.12;
    if(v>bv){bv=v;best=hs;}
  });
  return best&&best.map(function(h){return h.id;});
}
/* a deck wants strong numbers, enough verbs, and not too many of anything else */
function wordValue(s,w){
  var n=s.vocab.filter(function(v){return v.w===w;}).length,L=s.char==="liar",M=s.char==="mute",v;
  var t={STRIKE:4,SHIELD:4.4,BLEED:4.6,MEND:4.8,DRAIN:6,CURSE:3.6,AND:M?6.5:5,"MY WOUNDS":5,"THEIR ARMOUR":2,"MY BREATH":3.6,ME:2.4,THEM:2.4,BOTH:M?4:2.6,
    TWICE:7,DEEPLY:3,QUIETLY:5,LOUDLY:4.6,SLOWLY:5,"IF HURT":L?6:4.4,"IF ARMOURED":L?6:4.8,"IF BLEEDING":L?6:3.6,"IF SECOND":L?5.6:5.4};
  v=NUM[w]?NUM[w]*.85-1.2:t[w];
  return v-n*(NUM[w]?.25:.7);
}
var MARKV={bang:8,query:4,comma:6.5,dots:4,paren:5,amp:5.5,star:7.5,semi:6.5,quote:7,hash:8.5};

function thoughtful(k){return {
  fight:function(s){
    var ids;
    if(s.says>0&&(ids=bestSaying(s,k)))return {t:"say",ids:ids};
    if(s.swallows>0){
      var ok=s.hand.filter(function(h){return !h.stuck&&!h.struck;}),c={},low={};
      if(s.says>0&&ok.length)return {t:"swallow",ids:ok.map(function(h){return h.id;})}; /* nothing here is worth saying */
      ok.slice().sort(function(a,b){return wordValue(s,b.w)-wordValue(s,a.w);}).forEach(function(h){
        var q=E.kindOf(h.w);c[q]=(c[q]||0)+1;
        if(c[q]>(q==="verb"?3:q==="amt"?3:q==="whom"?2:1)||NUM[h.w]&&NUM[h.w]<4)low[q]=h.id;
      });
      var junk=Object.keys(low).map(function(q){return low[q];});
      if(junk.length)return {t:"swallow",ids:junk};
    }
    return {t:"end"};
  },
  route:function(s){
    var hp=s.me.hp/s.me.max,heard=s.said.reduce(function(a,x){return a+Math.max(0,E.threat(s,x.words));},0);
    function v(n){return {fight:3-(1-hp)*5,hard:7-(1-hp)*13,word:4.2,grave:3.4,booth:k.minds?2.5+Math.min(4,heard/60):2,well:2+(1-hp)*9,it:0}[n.type];}
    function deep(r,i){var n=s.map.rows[r][i];return v(n)+(n.links.length?.9*Math.max.apply(null,n.links.map(function(j){return deep(r+1,j);})):0);}
    var o=E.reachable(s),r=s.map.row+1;return {t:"enter",node:o.sort(function(a,b){return deep(r,b)-deep(r,a);})[0]};
  },
  reward:function(s){
    var r=s.reward;
    if(r.marks.length)return {t:"takeMark",i:r.marks.map(function(m,i){return i;}).sort(function(a,b){return MARKV[r.marks[b]]-MARKV[r.marks[a]];})[0]};
    var i=r.words.map(function(_,i){return i;}).sort(function(a,b){return wordValue(s,r.words[b])-wordValue(s,r.words[a]);})[0];
    return wordValue(s,r.words[i])>2.6?{t:"take",i:i}:{t:"skip"};
  },
  well:function(s){return {t:s.me.hp<s.me.max*.8?"heal":"grow"};},
  grave:function(s){
    var o=s.vocab.filter(function(v){return E.canAct(s,{t:"bury",id:v.id});}).sort(function(a,b){return wordValue(s,a.w)-wordValue(s,b.w);})[0];
    return o&&wordValue(s,o.w)<2?{t:"bury",id:o.id}:{t:"leave"};
  },
  booth:function(s){
    if(!s.said.length||!s.left)return {t:"leave"};
    if(!k.minds)return {t:"unsay",i:0};
    var i=s.said.map(function(_,i){return i;}).sort(function(a,b){return E.threat(s,s.said[b].words)-E.threat(s,s.said[a].words);})[0];
    return E.threat(s,s.said[i].words)>4?{t:"unsay",i:i}:{t:"leave"};
  }
};}
function careless(rand){
  function any(a){return a[Math.floor(rand()*a.length)];}
  return {
    fight:function(s){
      if(s.says<=0)return {t:"end"};
      var all=sentences(s);if(!all.length)return {t:"end"};
      var best=null,bv=-1e9;
      for(var i=0;i<5;i++){
        var hs=any(all),ids=hs.map(function(h){return h.id;}),p=E.preview(s,ids);
        if(!p.ok)continue;var v=p.effects.foe.dmg-p.effects.me.dmg*1.5+p.effects.me.arm*.45+p.effects.me.heal*.4+p.effects.foe.bleed-p.effects.foe.heal-p.effects.foe.arm-p.effects.me.bleed*2+rand()*3;
        if(v>bv){bv=v;best=ids;}
      }
      return best&&bv>-3?{t:"say",ids:best}:{t:"end"};
    },
    route:function(s){return {t:"enter",node:any(E.reachable(s))};},
    reward:function(s){return s.reward.marks.length?{t:"takeMark",i:Math.floor(rand()*s.reward.marks.length)}:{t:"take",i:Math.floor(rand()*s.reward.words.length)};},
    well:function(){return {t:rand()<.7?"heal":"grow"};},
    grave:function(){return {t:"leave"};},
    booth:function(s){return s.left&&s.said.length?{t:"unsay",i:Math.floor(rand()*s.said.length)}:{t:"leave"};}
  };
}
/* can the screen send this swallow? */
function uiSwallow(s,ids){
  var u=s.hand.filter(function(h){return !h.stuck&&!h.struck;}),c={},hs=u.filter(function(h){return ids.indexOf(h.id)>=0;});
  if(hs.length!==ids.length)return false;if(hs.length===u.length)return true;
  hs.forEach(function(h){var q=E.kindOf(h.w);c[q]=(c[q]||0)+1;});
  return Object.keys(c).every(function(q){return c[q]<=(q==="verb"&&c.and?2:1);});
}
/* STRIKE + the biggest number in hand + THEM and nothing else: the sentence that needs no thinking */
function dull(s,words){
  var top=0;s.hand.forEach(function(h){if(!h.stuck&&!h.struck)top=Math.max(top,NUM[h.w]||0);});
  return words.length===3&&words[0]==="STRIKE"&&words[2]==="THEM"&&NUM[words[1]]===top;
}
function play(ch,seed,pol,opt){
  var s=E.newRun({char:ch,seed:seed}),P=pol==="careless"?careless(rng(seed*7919+13)):thoughtful(Object.assign({block:1,mute:1.7,minds:pol==="deaf"?0:.42},opt||{}));
  var o={char:ch,pol:pol,win:false,floor:0,rooms:0,fights:[],its:[],turns:0,killer:"",verbs:{},says:0,dull:0,open:0,dullOpen:0,idle:0,blunt:0},n=0,cur=null,a,hp0=0;
  while(s.phase!=="won"&&s.phase!=="lost"){
    if(++n>4000)throw new Error("stall "+ch+" "+seed+" "+pol);
    var ph=s.phase;a=(P[ph==="map"?"route":ph])(s);
    if(ph==="fight"&&a.t==="say"){
      var ws=E.preview(s,a.ids).words,d=+dull(s,ws);ws.forEach(function(w){o.verbs[w]=(o.verbs[w]||0)+1;});
      o.says++;o.dull+=d;if(!s.fx.spoken){o.open++;o.dullOpen+=d;}
    }
    if(a.t==="end"&&ph==="fight"){o.idle+=+!s.fx.spoken;o.blunt+=+!s.hand.some(function(h){return !h.stuck&&!h.struck&&(h.w==="THEM"||h.w==="BOTH");});}
    if(a.t==="swallow"&&!uiSwallow(s,a.ids))throw new Error("the screen cannot swallow that");
    if(!E.canAct(s,a))throw new Error("illegal "+JSON.stringify(a)+" in "+ph);
    E.act(s,a);
    if(s.phase==="fight"&&ph!=="fight"){cur=s.foe;hp0=s.me.hp;}
    if(ph==="fight"&&s.phase!=="fight"){
      var T=s.fx.turn;(cur.isIt?o.its:o.fights).push({id:cur.id,hard:cur.hard,floor:cur.isIt?s.lastFoe.id.charAt(2)-1:s.floor,turns:T,lost:hp0-s.me.hp,won:s.phase!=="lost"});
      if(s.phase==="lost")o.killer=cur.id;
    }
  }
  o.win=s.phase==="won";o.floor=o.win?3:s.floor;o.rooms=s.stats.rooms;o.turns=s.stats.turns;o.marks=s.marks.concat(s.burnt);
  o.took=s.vocab.slice(E.CHARS[ch].words.length).map(function(v){return v.w;}).filter(Boolean);o.best=s.stats.best;o.hp=s.me.hp;
  return o;
}
function mean(a){return a.length?a.reduce(function(x,y){return x+y;},0)/a.length:0;}
function pc(x){return (100*x).toFixed(0)+"%";}
function pad(s,n){s=String(s);while(s.length<n)s=" "+s;return s;}
function summary(rs){
  var f=[].concat.apply([],rs.map(function(r){return r.fights;})),it=[].concat.apply([],rs.map(function(r){return r.its;}));
  return {n:rs.length,win:mean(rs.map(function(r){return +r.win;})),f1:mean(rs.map(function(r){return +(r.floor>0);})),f2:mean(rs.map(function(r){return +(r.floor>1);})),
    ft:mean(f.map(function(x){return x.turns;})),it:mean(it.map(function(x){return x.turns;})),rooms:mean(rs.map(function(r){return r.rooms;})),turns:mean(rs.map(function(r){return r.turns;})),
    wr:mean(rs.filter(function(r){return r.win;}).map(function(r){return r.turns;})),fights:f,its:it};
}
function run(jobs,cb){ /* jobs:[ch,seed,pol,opt,tune] spread over a few processes */
  var N=Math.max(1,Math.min(4,os.cpus().length)),out=[],left=N;
  for(var i=0;i<N;i++){
    var c=cp.fork(__filename,["--worker"]);
    c.on("message",function(m){out=out.concat(m);this.kill();if(!--left)cb(out);});
    c.on("exit",function(code){if(code)throw new Error("worker failed");});
    c.send(jobs.filter(function(_,j){return j%N===i;}));
  }
}
function corr(rs,field,keys){
  var base=mean(rs.map(function(r){return +r.win;}));
  return keys.map(function(k){var w=rs.filter(function(r){return r[field].indexOf(k)>=0;});return {k:k,n:w.length,win:mean(w.map(function(r){return +r.win;})),d:mean(w.map(function(r){return +r.win;}))-base};})
    .filter(function(x){return x.n>=20;}).sort(function(a,b){return b.d-a.d;});
}
function report(rs,pols,chars){
  console.log("policy      char     runs   win   fl.1   fl.2  fight-turns  IT-turns  rooms  turns(win)");
  pols.forEach(function(p){chars.concat("all").forEach(function(c){
    var x=summary(rs.filter(function(r){return r.pol===p&&(c==="all"||r.char===c);}));
    console.log((p+"            ").slice(0,12)+(c+"         ").slice(0,8)+pad(x.n,5)+pad(pc(x.win),6)+pad(pc(x.f1),7)+pad(pc(x.f2),7)+pad(x.ft.toFixed(1),13)+pad(x.it.toFixed(1),10)+pad(x.rooms.toFixed(1),7)+pad(x.wr?x.wr.toFixed(0):"-",12));
  });});
  pols.forEach(function(p){
    var t=rs.filter(function(r){return r.pol===p;}),x=summary(t),ids={},k={};
    x.fights.concat(x.its).forEach(function(f){var q=f.id+(f.hard?"+":"");(ids[q]=ids[q]||[]).push(f);});
    t.forEach(function(r){if(r.killer)k[r.killer]=(k[r.killer]||0)+1;});
    console.log("\n"+p+": foe  turns  life lost  kills player");
    console.log(Object.keys(E.FOES).map(function(id){return [id,id+"+"].filter(function(q){return ids[q];}).map(function(q){return q+" "+mean(ids[q].map(function(f){return f.turns;})).toFixed(1)+"t -"+mean(ids[q].map(function(f){return f.lost;})).toFixed(0)+" "+pc(mean(ids[q].map(function(f){return +!f.won;})));}).join(" / ");}).join("\n"));
  });
  console.log("\npolicy      char     dull: of openings  of sentences   silent turns   says/turn   verbs said");
  pols.forEach(function(p){chars.concat("all").forEach(function(c){
    var t=rs.filter(function(r){return r.pol===p&&(c==="all"||r.char===c);}),S=function(k){return t.reduce(function(a,r){return a+r[k];},0);},tot={},sum=0;
    t.forEach(function(r){for(var w in r.verbs)if(E.kindOf(w)==="verb"){tot[w]=(tot[w]||0)+r.verbs[w];sum+=r.verbs[w];}});
    console.log((p+"            ").slice(0,12)+(c+"         ").slice(0,8)+pad(pc(S("dullOpen")/S("open")),18)+pad(pc(S("dull")/S("says")),14)+pad(pc(S("idle")/S("turns")),15)+pad((S("says")/S("turns")).toFixed(2),12)+"   "+
      Object.keys(tot).sort(function(a,b){return tot[b]-tot[a];}).map(function(w){return w+" "+pc(tot[w]/sum);}).join(" \u00b7 "));
  });});
  var th=rs.filter(function(r){return r.pol==="thoughtful";});
  if(th.length){
    console.log("\nthoughtful, words taken vs win rate (difference to its average, runs)");
    console.log(corr(th,"took",Object.keys(E.WORDS)).map(function(x){return x.k+" "+(x.d>=0?"+":"")+(100*x.d).toFixed(0)+" ("+x.n+")";}).join(" · "));
    console.log("marks held vs win rate (longer runs hold more marks, so compare them with each other)");
    console.log(corr(th,"marks",Object.keys(E.MARKS)).map(function(x){return x.k+" "+(x.d>=0?"+":"")+(100*x.d).toFixed(0)+" ("+x.n+")";}).join(" · "));
    var top=th.slice().sort(function(a,b){return b.best.amount-a.best.amount;})[0];console.log("biggest sentence: "+top.best.text+" = "+top.best.amount);
  }
}
module.exports={play:play,run:run,summary:summary,report:report,sentences:sentences,uiSwallow:uiSwallow,dull:dull};
if(require.main===module){
  if(process.argv[2]==="--worker")process.on("message",function(js){process.send(js.map(function(j){
    if(j[4])for(var k in j[4]){var q=k.split("."),t=q[0]==="CHARS"?E:E.TUNE;while(q.length>1)t=t[q.shift()];t[q[0]]=j[4][k];}
    return play(j[0],j[1],j[2],j[3]);}));});
  else{
    var n=+process.argv[2]||400,pols=(process.argv[3]||"careless,thoughtful,deaf").split(","),chars=(process.argv[4]||"orator,liar,drunk,mute").split(","),jobs=[];
    pols.forEach(function(p){chars.forEach(function(c){for(var i=1;i<=n;i++)jobs.push([c,i,p]);});});
    var t0=Date.now();run(jobs,function(rs){report(rs,pols,chars);console.log("\n"+jobs.length+" runs in "+((Date.now()-t0)/1000).toFixed(0)+" s");});
  }
}
