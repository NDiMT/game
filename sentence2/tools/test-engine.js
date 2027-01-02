/* TEST-ENGINE: node tools/test-engine.js [fuzz runs=400] [processes=4]. Exits 1 on the first failed check.
   The fuzz walks the game the way a finger does: only lit tiles, any order, any length. Run 123 is the same run whoever plays it. */
"use strict";
var E=require("../src/engine.js"),A=require("assert"),cp=require("child_process"),n=0,_=E._;
function ok(c,m){n++;if(!c)throw new Error("FAILED: "+m);}
function eq(a,b,m){n++;A.deepStrictEqual(a,b,m);}
function J(o){return JSON.stringify(o);}
function clone(o){return JSON.parse(J(o));}
function group(name,f){var a=n;f();console.log("ok  "+name+" ("+(n-a)+" checks)");}
function rng(a){return function(){a=(a+0x6D2B79F5)|0;var t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return ((t^t>>>14)>>>0)/4294967296;};}
var CH=Object.keys(E.CHARS),MK=Object.keys(E.MARKS),W=E.WORDS,NOUN=Object.keys(W).filter(function(w){return W[w].kind==="noun";}),VERB=Object.keys(W).filter(function(w){return W[w].kind==="verb";});
var HARM=["BURNS","DROWNS","EATS","CUTS","BREAKS","BURIES"];

/* a fight against this foe with exactly these words in hand */
function rig(foe,hand,o){
  o=o||{};var s=E.newRun({char:o.char||"orator",seed:o.seed||3}),isIt=/^it/.test(foe);
  s.floor=E.FOES[foe].floor||0;if(isIt)s.floor=+foe[2]-1;s.marks=(o.marks||[]).slice();if(o.heard)s.heard=o.heard;
  s.map={rows:[[{type:isIt?"it":"fight",links:[0],done:false,foe:foe}],[{type:"fight",links:[],done:false,foe:"bats"}]],row:-1,col:0};
  E.act(s,{t:"enter",node:0});s.fx.turn=2;
  if(hand)s.hand=hand.split(" ").map(function(w,i){return {id:"t"+i,w:w};});
  return s;
}
/* "CANDLE BURNS foe" -> ids; a noun that already stands is meant by name */
function ids(s,t){var used={};return t.split(" ").map(function(w){
  if(w==="me"||w==="foe"||/:|^g\d/.test(w))return w;
  var h=s.hand.filter(function(h){return h.w===w&&!used[h.id];})[0];if(h){used[h.id]=1;return h.id;}
  if(s.room.some(function(r){return r.id===w;}))return w;throw Error("no "+w);});}
function say(s,t){var a={t:"say",ids:ids(s,t)};ok(E.canAct(s,a),"can say "+t);return E.act(s,a);}
function pre(s,t){return E.preview(s,ids(s,t));}
function has(ev,k,id){return ev.some(function(e){return e.e===k&&(id===undefined||e.id===id);});}

/* every caption and sentence goes through here */
var BAD=[/undefined|null|NaN|\[object/,/ {2,}/,/ [.,;]/,/\.\./,/\{|\}/,/^\s|\s$/,/\b(THE|the) (MY|my|THE|the|its|ITS|your)\b/,/\b(MY|ITS|YOUR) (MY|ITS|YOUR|ME|I)\b/,/\b(you|You) (loses|is|has|burns|steps|goes)\b/,/\bYOU (EATS|BURNS|CUTS|IS|OWES|KNOWS|WAS)\b/,
  /\bI (EATS|BURNS|CUTS|BREAKS|BURIES|DROWNS|LOVES|HATES|KISSES|STEALS|MARRIES)\b/,/\b(bats|teeth|BATS|TEETH) (is|loses|steps|goes|IS|OWES|WAS|EATS|BURNS)\b/,/\bkis\b|\bmarrie\b|\bKIS\b/,/[\u{1F000}-\u{1FFFF}\u2600-\u27BF]/u,/\bA [AEIOU]/,/THERE IS NO TEETH/];
function english(t,where){ok(typeof t==="string","text is a string "+where);for(var i=0;i<BAD.length;i++)if(BAD[i].test(t)&&t!=="\u2026"&&!(i===3&&/\.\.\./.test(t)))ok(false,"English "+BAD[i]+" in: "+t+"   ("+where+")");n++;}
function checkFoe(s){var p=E.intent(s);english(p.text,"foe");if(p.lines)p.lines.forEach(function(l){english(l.text,"it");english(l.caption,"caption");});if(p.saved){english(p.saved.text,"saved");english(p.saved.caption,"caption");}return p;}
function checkPreview(s,L){
  var b=J(s),p=E.preview(s,L);ok(J(s)===b,"preview changes nothing");
  ok(p,"legal ids have a preview");english(p.text,"sentence");ok(E.canAct(s,{t:"say",ids:L})===p.ok,"canAct is preview.ok");
  if(p.ok){english(p.result,"result of "+p.text);ok(p.result&&_.words(p.result)<=12,"12 words: "+p.result);
    ok(p.words.map(function(t){return t.t;}).join(" ")===p.text,"words make the text");
    if(!p.wins&&!p.dies)p.events.forEach(function(e){ /* what I lose is always named */
      if((e.e==="gone"&&e.owner==="me"||e.e==="steal"&&e.to==="foe"||e.e==="leave"&&!/Full pockets/.test(e.text))&&p.after.indexOf(e.id)<0)ok(p.result.toLowerCase().indexOf(e.id.toLowerCase())>=0,"the loss of "+e.id+" is named: "+p.text+" -> "+p.result);});
    if(p.dies&&p.effects.foe.d<0)ok(/\u2212\d.*This kills you/.test(p.result),"how close it was: "+p.result);
    if(p.dies)ok(/This kills you/.test(p.result),"a warning");
    L.forEach(function(id){ok(p.words.some(function(t){return t.id===id&&!t.small||t.id===id;}),"every tile is in the sentence: "+id+" / "+p.text);});}
  return p;
}
/* say it, and hold the game to what the preview said */
function sayChecked(s,L){
  var p=checkPreview(s,L),ev=E.act(s,{t:"say",ids:L});
  ok(ev.length>=p.events.length,"no fewer events");p.events.forEach(function(e,i){if(J(e)!==J(ev[i]))ok(false,"preview event "+i+" "+J(e)+" but got "+J(ev[i])+" for "+p.text);n++;});
  ev.forEach(function(e){if(e.text)english(e.text,e.e+" after "+p.text);});
  if(p.wins)ok(s.phase!=="fight"&&s.phase!=="lost","wins means wins");if(p.dies)ok(s.phase==="lost","dies means dies: "+p.text);if(!p.dies)ok(s.phase!=="lost","no death without a warning: "+p.text);
  if(s.phase==="fight"){eq(s.me.hp,p.effects.me.hp,"my life after "+p.text);eq(s.foe.hp,p.effects.foe.hp,"its life after "+p.text);
    eq(s.room.map(function(t){return t.id;}),p.after,"the room after "+p.text);}
  return ev;
}
function shape(s){
  ok(s.room.filter(function(t){return t.owner==="foe";}).length<=4,"its four places at the very most: "+s.room.map(function(t){return t.owner+":"+t.w;}).join(" ")+" vs "+s.foe.fid);ok(s.room.filter(function(t){return t.owner==="me";}).length<=E.TUNE.places,"my four places");
  var seen={};s.room.forEach(function(t){ok(!seen[t.id],"a thing stands once "+t.id);seen[t.id]=1;});
  ok(s.me.hp>=0&&s.me.hp<=s.me.max,"life in range");ok(s.vocab.length>=E.TUNE.minVocab,"words left");
  var c={};s.hand.concat(s.draw,s.disc).filter(function(h){return !h.loan;}).forEach(function(h){ok(!c[h.id],"no word twice "+h.id+" "+h.w);c[h.id]=1;});
}
/* one whole run by a finger that cannot read */
function finger(seed,resume){
  var s=E.newRun({seed:seed,char:CH[seed%4]}),r=rng(seed*977+5),k=0,L,N,keys,a,p,st={said:0,floor:0};
  if(seed%5===0){s.me.hp=s.me.max=90;}if(seed%7===0)s.floor=seed%3;
  if(seed%7===0){s.marks=MK.filter(function(){return r()<.4;}).slice(0,6);}
  while(s.phase!=="won"&&s.phase!=="lost"){
    ok(++k<1500,"no stall in run "+seed+" "+s.phase+" "+(s.foe&&s.foe.fid));
    if(resume&&k%9===0){var z=clone(s);eq(z,clone(s),"plain JSON");s=z;}
    if(s.phase==="fight"){
      shape(s);var it=checkFoe(s);
      if(k%6===0){var h=clone(s),he=E.act(h,{t:"hush"}),sy=he.filter(function(e){return e.e==="say"&&e.who==="foe";})[0];if(sy&&!s.foe.isIt&&!s.foe.fire&&!s.room.some(function(t){return t.line||t.wed;})&&!s.me.wed)eq(sy.text,it.text,"it says what it said it would");}
      L=[];for(;;){N=E.next(s,L);keys=Object.keys(N);p=L.length?checkPreview(s,L):null;
        if(p&&p.ok&&(r()<.55||!keys.length))break;ok(keys.length||!L.length,"no dead end after "+J(L)+" "+(p&&p.text));if(!keys.length)break;
        L=L.concat([keys[Math.floor(r()*keys.length)]]);ok(L.length<16,"sentences end");}
      if(!L.length){E.act(s,{t:"hush"});continue;}
      if(r()<.05&&s.hand.length){a={t:"swallow",ids:s.hand.slice(0,2).map(function(q){return q.id;})};if(E.canAct(s,a)){ok(E.act(s,a).length,"swallow does something");continue;}}
      sayChecked(s,L);st.said++;
    }else{
      var acts=[];if(s.phase==="map")E.reachable(s).forEach(function(i){acts.push({t:"enter",node:i});});
      else{["take","takeMark","home","unsay"].forEach(function(t){for(var i=0;i<4;i++)acts.push({t:t,i:i});});s.vocab.forEach(function(v){acts.push({t:"bury",id:v.id});});["skipWord","skipHome","skip","heal","grow","leave"].forEach(function(t){acts.push({t:t});});}
      acts=acts.filter(function(a){return E.canAct(s,a);});ok(acts.length,"always something to do in "+s.phase);
      a=acts[Math.floor(r()*acts.length)];var ev=E.act(s,a);ok(ev.length,"a legal action answers: "+J(a));ev.forEach(function(e){if(e.text)english(e.text,a.t);});
    }
  }
  st.floor=s.floor;st.phase=s.phase;st.final=J(s);return st;
}

if(process.argv[2]==="--fuzz"){
  var f=+process.argv[3],t=+process.argv[4],step=+process.argv[5],said=0;
  for(;f<=t;f+=step)try{said+=finger(f,true).said;}catch(e){console.log("run "+f+": "+(e.stack||e).toString().slice(0,900));process.exit(1);}
  console.log(J({n:n,said:said}));process.exit(0);
}

group("words, marks, speakers, foes",function(){
  Object.keys(W).forEach(function(w){ok(W[w].text&&W[w].text.length<=60,"line of "+w);english(W[w].text,w);});
  ok(E.HINTS.length===3,"three hints");eq(MK.length,10,"ten marks");MK.forEach(function(m){ok(E.MARKS[m].glyph&&E.MARKS[m].text.length<=60,"mark "+m);english(E.MARKS[m].text,m);});
  eq(CH.length,4,"four speakers");eq(Object.keys(E.FOES).length,12,"nine foes and IT three times");eq(Object.keys(E.NATURES).length,7,"seven natures");
  CH.forEach(function(c){E.CHARS[c].words.concat(E.CHARS[c].then).concat.apply(E.CHARS[c].words,E.CHARS[c].open).forEach(function(w){ok(W[w],"known word "+w);});});
  ok(CH.every(function(c){return !E.CHARS[c].words.some(function(w){return /^\d+$/.test(w);});}),"no number tiles");
});
group("the first hand is a gift, and not always the same one (300 runs a speaker)",function(){
  CH.forEach(function(c){var seen={},best={};for(var i=1;i<=300;i++){
    var s=E.newRun({char:c,seed:i,first:i%10===0});E.act(s,{t:"enter",node:E.reachable(s)[i%E.reachable(s).length]});
    if(i%10===0)eq(s.open,0,"the very first run is the guided one");else ok(s.open>0,"later runs are not");seen[s.open]=1;
    eq(s.room.length,0,"turn one: a creature and words, nothing else");ok(s.hand.length===E.handSize(s)&&s.hand.length<=8,"seven words (the drunk has eight)");
    eq(s.hand.map(function(h){return h.w;}).sort(),E.CHARS[c].open[s.open].slice().sort(),"the hand is its opening");ok(s.vocab.length===E.CHARS[c].words.length,"a guest takes a place, it does not add one");
    if(c!=="liar")ok(!s.hand.some(function(h){return W[h.w].kind==="joint";}),"no joints yet "+c);
    var good=0,bv=0,bt="";s.hand.forEach(function(a){if(W[a.w].kind!=="noun")return;s.hand.forEach(function(v){if(W[v.w].kind!=="verb")return;["foe","me"].forEach(function(o){var p=E.preview(s,[a.id,v.id,o]);if(p&&p.ok&&!p.fizzle&&p.effects.foe.d<0){good++;if(-p.effects.foe.d>bv){bv=-p.effects.foe.d;bt=p.text;}}});});});
    ok(good>=2&&bv>=3,"a plain joy in hand: "+c+" "+s.open+" "+s.foe.fid+" "+good+"/"+bv);best[bt.replace(/ THE (SLIME|BATS)/,"")]=1;
  }
  ok(Object.keys(seen).length>=8,"eight openings "+c);ok(Object.keys(best).length>=5,"the hardest first blow differs: "+Object.keys(best));ok(E.newRun({char:c,seed:9,last:E.newRun({char:c,seed:9}).open}).open!==E.newRun({char:c,seed:9}).open,"not the same twice running");});
});
group("common sense: who can, can; who cannot, fizzles and hurts nobody",function(){
  [["RAIN","BURNS"],["RIVER","BURNS"],["CANDLE","DROWNS"],["LETTER","EATS"],["KNIFE","EATS"],["BREAD","CUTS"],["MOTHER","EATS"]].forEach(function(q){var s=rig("hound",q.join(" "));ok(pre(s,q.join(" ")+" foe").fizzle,q.join(" ")+" fizzles");ok(E.next(s,["t0"]).t1.fizzle,"and the tile says so");});
  [["CANDLE","BURNS"],["RIVER","DROWNS"],["WOLF","EATS"],["KNIFE","CUTS"],["HAMMER","BREAKS"],["GRAVE","BURIES"],["WITCH","BURNS"],["RAIN","DROWNS"]].forEach(function(q){var p=pre(rig("hound",q.join(" ")),q.join(" ")+" foe");ok(!p.fizzle&&p.effects.foe.d<0,q.join(" ")+" works");});
  NOUN.forEach(function(w){HARM.forEach(function(v){var s=rig("hound",w+" "+v),q=ids(s,w+" "+v+" foe"),lit=E.next(s,["t0"]).t1,p=E.preview(s,q);ok(!!lit.fizzle===!!p.fizzle,"tile and preview agree: "+w+" "+v);
    if(p.fizzle){var cut=0;while(cut<p.events.length&&!(p.events[cut].e==="say"&&p.events[cut].who==="foe"))cut++;ok(!p.events.slice(0,cut).some(function(e){return e.e==="hurt";}),"a fizzle hurts nobody: "+w+" "+v);}});});
});
group("things do what their one line says",function(){
  var s=rig("hound","MOTHER LOVES CANDLE BURNS");s.foe.n=4;say(s,"MOTHER LOVES me");s.foe.adj=null;
  s=rig("bats","MOTHER LOVES CANDLE BURNS");var ev=say(s,"MOTHER LOVES me");ok(has(ev,"guard","MOTHER"),"mother steps in front");
  var bl=ev.filter(function(e){return e.e==="stands"&&e.id==="MOTHER";}).length;ok(bl<=1,"mother stands once");
  s=rig("watcher","MIRROR LOVES CANDLE BURNS");ev=say(s,"MIRROR LOVES me");ok(has(ev,"return")&&s.foe.hp<s.foe.max,"the mirror sends it back");
  s=rig("slime","CANDLE LETTER EATS LOVES");say(s,"foe EATS CANDLE");ok(s.foe.hp<=s.foe.max-3&&s.foe.belly.length,"a swallowed candle burns");
  s=rig("hound","COFFIN BURIES");ev=say(s,"COFFIN BURIES foe");ok(has(ev,"skip"),"the coffin shuts it in");
  s=rig("slime","BREAD EATS");s.me.hp=10;ev=say(s,"me EATS BREAD");ok(has(ev,"heal"),"bread heals");
  s=rig("bats","CANDLE HATES");ev=say(s,"CANDLE HATES foe");ok(has(ev,"instead","CANDLE"),"hate draws the next blow");
});
group("joints",function(){
  var s=rig("hound","KNIFE CUTS BECAUSE WHENEVER AND CANDLE BURNS LOVES"),c;
  s.why=[{id:"g1",v:"EATS",w:"LETTER",my:false}];var a=pre(s,"KNIFE CUTS foe").effects.foe.d,q=ids(s,"KNIFE CUTS foe BECAUSE");
  c=E.chips(s,q);eq(c.map(function(x){return x.text;}),["IT ATE THE LETTER"],"a true reason");
  var b=E.preview(s,q.concat(["g1"]));ok(b.ok&&b.effects.foe.d<a,"a reason hits harder: "+a+" "+b.effects.foe.d);
  E.act(s,{t:"say",ids:q.concat(["g1"])});ok(!s.why.some(function(g){return g.id==="g1"&&!g.used;}),"a reason is good once");
  s=rig("hound","CANDLE BURNS WHENEVER");q=ids(s,"CANDLE BURNS foe WHENEVER");c=E.chips(s,q);ok(c.length>=2&&c.length<=6,"a few chips");
  var h=s.foe.hp;E.act(s,{t:"say",ids:q.concat([c.filter(function(x){return /EATS/.test(x.text);})[0].id])});ok(s.foe.hp<h,"it ate, so it burned");ok(s.room[0].line&&s.room[0].line.left===2,"two more times");
  s=rig("hound","KNIFE CUTS CANDLE BURNS AND");ok(pre(s,"KNIFE CUTS foe AND CANDLE BURNS foe").ok,"two acts");
  s=rig("hound","KNIFE CUTS BECAUSE",{char:"liar"});s.why=[];ok(E.chips(s,ids(s,"KNIFE CUTS foe BECAUSE")).every(function(x){return x.lie;}),"the liar always has a reason");
  s=rig("hound","KNIFE CUTS LOVES",{char:"mute"});ok(!E.next(s,[]).me&&!E.next(s,ids(s,"KNIFE LOVES")).me,"the mute cannot say I or ME");
});
group("a promise is kept on the way out",function(){
  function promise(foe,hand,line,turn,re){var s=rig(foe,hand);s.foe.turn=turn||0;var q=ids(s,line),c=E.chips(s,q).filter(function(x){return re.test(x.text);})[0];ok(c,"a chip for it: "+line+" "+J(E.chips(s,q)));var L=q.concat([c.id]),p=E.preview(s,L),h=s.foe.hp,ev=E.act(s,{t:"say",ids:L});return {s:s,ev:ev,p:p,h:h};}
  var r=promise("imp","DOG EATS WHENEVER","DOG EATS foe WHENEVER",0,/STEALS/);ok(has(r.ev,"goes","DOG")&&has(r.ev,"steal","DOG"),"the dog bites the thief, then it is stolen");ok(r.s.foe.hp<r.h,"and that hurts");ok(/dog/.test(r.p.result)&&/promise/.test(r.p.result),"and you see it before: "+r.p.result);
  r=promise("slime","TEETH EATS WHENEVER","TEETH EATS foe WHENEVER",0,/EATS/);ok(has(r.ev,"goes","TEETH")&&has(r.ev,"gone","TEETH"),"eaten, biting");
  r=promise("slime","KNIFE CUTS WHENEVER","KNIFE CUTS foe WHENEVER",0,/LOSE/);ok(has(r.ev,"goes","KNIFE"),"I lose something: the one that waits for it counts too");
  r=promise("censor","KNIFE CUTS WHENEVER","KNIFE CUTS foe WHENEVER",1,/CUTS/);ok(has(r.ev,"goes","KNIFE")&&r.s.foe.hp<r.h,"struck out, cutting");
  var s=rig("imp","KNIFE CUTS WHENEVER");s.foe.hp=2;var q=ids(s,"KNIFE CUTS foe WHENEVER"),c=E.chips(s,q).filter(function(x){return /STEALS/.test(x.text);})[0].id;ok(E.preview(s,q.concat([c])).wins,"it can even be the last blow");
});
group("a kiss and a cough go for whatever it says next",function(){
  var s=rig("it1","MOTHER KISSES BREAD");s.foe.nat=[];s.foe.lines=[];s.foe.next={x:{c:[{s:[{r:"thing",w:"KNIFE",adj:null,my:false}],v:"CUTS",o:[{r:"me"}]}],j:""},at:"bats"};
  var a=E.intent(s).cost,p=pre(s,"MOTHER KISSES foe");ok(/Next blow/.test(p.result)&&-p.effects.me.d===a-2,"the knife IT holds is 2 weaker: "+a+" "+p.effects.me.d+" "+p.result);
});
group("a footnote is worth mentioning",function(){
  var s=rig("hound","KNIFE CUTS",{marks:["star"]});s.me.hp=2;var p=pre(s,"KNIFE CUTS foe");ok(!p.dies&&/You live/.test(p.result),"it says that you live: "+p.result);
});
group("no knife, no cut",function(){
  var s=rig("it1","DOG EATS BREAD");s.foe.nat=[];s.room.push({id:"KNIFE",w:"KNIFE",adj:null,as:null,owner:"foe",mine:false,love:null,hate:null,wed:null,line:null,slip:false,tile:null,word:"KNIFE"});
  s.foe.next={x:{c:[{s:[{r:"thing",w:"KNIFE",adj:null,my:false}],v:"CUTS",o:[{r:"me"}]}],j:""},at:"bats"};
  var p=pre(s,"DOG EATS KNIFE");ok(p.effects.me.d===0&&/No knife/.test(p.result),"IT reaches for it: "+p.result);
});
group("the loud ones answer what you said",function(){
  var said=["KNIFE CUTS foe","CANDLE BURNS foe","MOTHER LOVES me","MOTHER BREAKS foe"],F={clerk:/ITEM ONE, .*(KNIFE|CUTS|CANDLE|BURNS|MOTHER|LOVES|BREAKS|YOU|ME)/,watcher:/I SEE .*(MOTHER|KNIFE|CANDLE)/,censor:/CUTS|BURNS|LOVES|BREAKS|KNIFE|CANDLE|MOTHER|THERE|WHO/,boulder:/./};
  Object.keys(F).forEach(function(f){var seen={},k=0;for(var i=1;i<=30;i++)said.forEach(function(t){var s=rig(f,"KNIFE CUTS CANDLE BURNS MOTHER LOVES BREAKS",{seed:i});s.me.hp=s.me.max=99;s.foe.hp=99;s.foe.turn=i%4;var ev=say(s,t),q=ev.filter(function(e){return e.e==="say"&&e.who==="foe";})[0];if(!q)return;k++;ok(F[f].test(q.text)||s.foe.turn%3===0,f+" answers "+t+": "+q.text);seen[q.text]=1;});
    ok(Object.keys(seen).length>=8,f+" has things to say: "+Object.keys(seen).length);});
});
group("nothing dead is lit",function(){
  var s=rig("hound","CANDLE EATS WHENEVER BECAUSE MOTHER LETTER");s.why=[{id:"g1",v:"EATS",w:"LETTER",my:false}];eq(Object.keys(E.next(s,ids(s,"CANDLE EATS"))),["foe"],"one dud, not five");
  eq(Object.keys(E.next(s,ids(s,"CANDLE EATS foe"))),[],"no promise and no reason for somebody who cannot");
  s=rig("hound","MOTHER KISSES CANDLE BURNS RIVER");ok(!E.next(s,ids(s,"MOTHER KISSES")).t2,"a kiss that leaves nothing");ok(!E.next(s,ids(s,"CANDLE BURNS")).t4,"nobody burns a river");
});
group("IT",function(){
  var s=rig("hound","MOTHER BURIES CANDLE BURNS");var x=_.settled(_.read(s,ids(s,"MOTHER BURIES foe")));
  var heard=[{x:x,at:"bats",text:"MY MOTHER BURIES THE BATS",v:2}];
  for(var i=1;i<=3;i++){s=rig("it"+i,"MOTHER LOVES KNIFE CUTS",{heard:clone(heard)});var p=E.intent(s);checkFoe(s);
    ok(p.lines&&p.lines.length&&p.saved&&p.saved.text&&p.saved["in"]>0,"it shows what it saves from the first turn");ok(s.foe.made?s.foe.made.length:true,"made of your words");}
  var seen=false,will=false;for(i=1;i<60&&!(seen&&will);i++){s=rig("it1","MOTHER LOVES KNIFE CUTS",{heard:clone(heard),seed:i});p=E.intent(s);if(/YOU/.test(p.lines[0].text)&&/said that to the bats/.test(p.lines[0].caption))seen=true;
    if(/MOTHER BURIES YOU/.test(p.lines[0].text)){var ev=say(s,"MOTHER LOVES me");if(has(ev,"refuse","MOTHER"))will=true;}}
  ok(seen,"your sentence, back, with where you said it");ok(will,"what loves you will not obey IT");
});
group("SPEC.md knows every event, word, mark and foe",function(){
  var fs=require("fs"),path=require("path"),spec=fs.readFileSync(path.join(__dirname,"..","SPEC.md"),"utf8"),src=fs.readFileSync(path.join(__dirname,"..","src","engine.js"),"utf8"),m,re=/\{e:"(\w+)"/g,kinds={};
  while((m=re.exec(src)))kinds[m[1]]=1;Object.keys(kinds).forEach(function(k){ok(new RegExp("^\\|[^|]*\\b"+k+"\\b","m").test(spec),"event in SPEC: "+k);});
  Object.keys(W).forEach(function(w){ok(spec.indexOf("| "+w+" |")>=0&&spec.indexOf(W[w].text)>=0,"word in SPEC: "+w);});MK.forEach(function(k){ok(spec.indexOf(E.MARKS[k].text)>=0,"mark in SPEC: "+k);});
  Object.keys(E.FOES).forEach(function(k){ok(spec.indexOf(E.FOES[k].trick)>=0&&spec.indexOf(E.FOES[k].bye)>=0,"foe in SPEC: "+k);ok(spec.indexOf("| "+k+" | "+(E.FOES[k].floor+1)+" | "+(E.FOES[k].isIt?E.TUNE.it.life[E.FOES[k].floor]:E.TUNE.foes[k].life)+" |")>=0,"its life in SPEC: "+k);});CH.forEach(function(k){ok(spec.indexOf("| "+E.CHARS[k].rule+" | "+E.CHARS[k].life+" |")>=0,"speaker in SPEC: "+k);});
});
group("illegal is nothing",function(){
  var s=E.newRun({seed:4}),b=J(s);[null,{},{t:"say",ids:[]},{t:"say",ids:["w1"]},{t:"take",i:0},{t:"enter",node:99},{t:"heal"},{t:"leave"},{t:"swallow",ids:["w1"]}].forEach(function(a){ok(!E.canAct(s,a),"cannot "+J(a));eq(E.act(s,a),[],"no events");});eq(J(s),b,"nothing changed");
  E.act(s,{t:"enter",node:0});b=J(s);["zz","me","foe"].forEach(function(i){ok(!E.canAct(s,{t:"say",ids:[i]}),"not a sentence "+i);});ok(E.preview(s,["zz"])===null&&J(s)===b,"unknown tile");
});
group("same seed, same run; saved in the middle, same run",function(){for(var i=1;i<=12;i++){var a=finger(i,false),b=finger(i,true);ok(a.final===b.final,"run "+i);}});

var runs=+process.argv[2]||400,procs=Math.min(+process.argv[3]||4,runs),left=procs,sum={n:0,said:0},bad=false;
for(var i=1;i<=procs;i++)(function(i){
  var o="",c=cp.spawn(process.execPath,[__filename,"--fuzz",String(1000+i),String(1000+runs),String(procs)]);
  c.stdout.on("data",function(d){o+=d;});c.stderr.on("data",function(d){o+=d;});
  c.on("close",function(code){if(code){bad=true;console.log("FUZZ "+o);}else{var r=JSON.parse(o);sum.n+=r.n;sum.said+=r.said;}
    if(!--left){if(bad)process.exit(1);console.log("ok  fuzz: "+runs+" runs, "+sum.said+" sentences ("+sum.n+" checks)\nall "+(n+sum.n)+" checks passed");}});
})(i);
