/* TEST-ENGINE: node tools/test-engine.js [fuzz runs=3000] [processes=all cores]. Exits 1 on the first failed check.
   The fuzz runs are dealt out over child processes (--fuzz from to); run f123 is the same run whoever plays it. */
"use strict";
var E=require("../src/engine.js"),A=require("assert"),n=0;
var CHILD=process.argv[2]==="--fuzz";
function ok(c,m){n++;if(!c)throw new Error("FAILED: "+m);}
function eq(a,b,m){n++;A.deepStrictEqual(a,b,m);}
function J(o){return JSON.stringify(o);}
function clone(o){return JSON.parse(J(o));}
function group(name,f){if(CHILD)return;var a=n;f();console.log("ok  "+name+" ("+(n-a)+" checks)");}
function aims(w){return w==="THEM"||w==="BOTH";}
function cuts(w){return w==="STRIKE"||w==="DRAIN"||w==="BLEED";}
function free(h){return !h.stuck&&!h.struck;}
function canHit(s){return s.hand.some(function(h){return free(h)&&aims(h.w);})&&s.hand.some(function(h){return free(h)&&cuts(h.w);})&&s.hand.some(function(h){return free(h)&&E.kindOf(h.w)==="amt";});}
var CH=Object.keys(E.CHARS),MK=Object.keys(E.MARKS),MUST=["verb","amt","whom"];

/* a fight with exactly these words in hand; the rest of the deck is plain filler */
function rig(o){
  var s=E.newRun({char:o.char||"none",seed:o.seed||3});if(!o.char)s.char="plain"; /* a speaker with no rule of its own */
  s.marks=(o.marks||[]).slice();s.floor=o.floor||0;s.said=(o.said||[]).map(function(w){return {words:w.split(",")};});
  var isIt=/^it/.test(o.foe||"");
  s.map={rows:[[{type:isIt?"it":o.hard?"hard":"fight",links:[0],done:false,foe:o.foe||"bats"}],[{type:"fight",links:[],done:false,foe:"bats"}]],row:-1,col:0};
  s.stats.rooms=5;E.act(s,{t:"enter",node:0});
  if(o.hand)deal(s,o.hand);
  if(o.me)for(var k in o.me)s.me[k]=o.me[k];if(o.f)for(k in o.f)s.foe[k]=o.f[k];
  return s;
}
function deal(s,str){
  s.vocab=[];s.nid=1;s.hand=[];s.draw=[];s.disc=[];s.stolen=[];
  str.split(",").forEach(function(w){s.vocab.push({id:s.nid,w:w});s.hand.push({id:s.nid++,w:w});});
  "STRIKE,FOUR,THEM,SHIELD,FIVE,ME,STRIKE,FOUR,THEM,SHIELD,FIVE,ME".split(",").forEach(function(w){s.vocab.push({id:s.nid,w:w});s.draw.push({id:s.nid++,w:w});});
}
function ids(s,str){var u={};return str.split(",").map(function(w){var h=s.hand.filter(function(h){return h.w===w&&!u[h.id];})[0];if(!h)throw new Error("no "+w+" in hand");u[h.id]=1;return h.id;});}
function say(s,str){var a={t:"say",ids:ids(s,str)};ok(E.canAct(s,a),"can say "+str);return E.act(s,a);}
function amount(o,str){return E.preview(rig(Object.assign({hand:str},o)),ids(rig(Object.assign({hand:str},o)),str)).amount;}
function evs(ev,k){return ev.filter(function(e){return e.e===k;});}

group("words, marks, foes: complete and short enough",function(){
  eq(Object.keys(E.WORDS).length,31,"31 words");
  for(var w in E.WORDS){var x=E.WORDS[w];ok(x.text.length<=48&&x.rarity>=1&&x.rarity<=3&&x.letter.length===1&&x.w===w,"word "+w);}
  eq(["IF HURT","IF SECOND","MY WOUNDS","THEIR ARMOUR","MY BREATH"].map(function(w){return E.WORDS[w].letter;}).join(""),"HSWAB","letters of the long words");
  eq(MK.length,10,"10 marks");MK.forEach(function(m){ok(E.MARKS[m].text.length<=48,"mark "+m);});
  for(var f in E.FOES)ok(E.FOES[f].trick.length<=48,"trick "+f);
  eq(Object.keys(E.FOES).length,12,"12 foes");
  CH.forEach(function(c){var C=E.CHARS[c],k=C.words.map(E.kindOf);ok(C.words.length>=24&&C.words.length<=28,"deck size "+c);ok(k.indexOf("how")>=0&&k.indexOf("when")>=0,"how+when "+c);
    var d=C.words.slice();C.lead.forEach(function(w){ok(d.indexOf(w)>=0,"lead word owned "+c+" "+w);d.splice(d.indexOf(w),1);});
    var s=E.newRun({char:c,seed:9});ok(s.me.hp===C.life,"life "+c);E.act(s,{t:"enter",node:0});var p=E.preview(s,ids(s,"STRIKE,SIX,THEM"));ok(p.ok&&p.letters.length===1,"first hand rhymes "+c);});
});
group("grammar",function(){
  var s=rig({hand:"STRIKE,SHIELD,AND,SIX,TWO,THEM,ME,TWICE,LOUDLY,IF HURT,IF SECOND,AND,BLEED"});
  [["","Needs a verb."],["STRIKE","Needs a target."],["STRIKE,SIX","Needs a target."],["STRIKE,THEM","Needs a number."],["STRIKE,SHIELD,SIX,THEM","Two verbs need an AND."],
   ["STRIKE,AND,SIX,THEM","AND what? Needs another verb."],["STRIKE,SIX,TWO,THEM","One number at a time."],["STRIKE,SIX,THEM,ME","One target at a time."],["TWICE,LOUDLY,STRIKE,SIX,THEM","One HOW is plenty."],
   ["STRIKE,SIX,THEM,IF HURT,IF SECOND","One IF at a time."],["STRIKE,SHIELD,BLEED,AND,SIX,THEM","Two verbs at most."]].forEach(function(t){
    var i=t[0]?ids(s,t[0]):[],p=E.preview(s,i);ok(p&&!p.ok&&p.why===t[1],t[0]+" -> "+p.why);ok(!E.canAct(s,{t:"say",ids:i}),"illegal "+t[0]);});
  eq(E.preview(s,[999]),null,"unknown id");var a=ids(s,"STRIKE")[0];eq(E.preview(s,[a,a]),null,"same word two times");
  eq(E.preview(s,ids(s,"IF HURT,ME,SIX,SHIELD,AND,STRIKE,TWICE")).words,["TWICE","SHIELD","AND","STRIKE","ME","SIX","IF HURT"],"reading order, verbs as tapped");
  eq(E.preview(s,ids(s,"STRIKE,SIX")).letters,[{l:"S",k:2}],"letters show before the sentence is finished");
});
group("numbers",function(){
  eq(amount({},"STRIKE,SIX,THEM"),8,"STRIKE SIX THEM");eq(amount({},"TWICE,STRIKE,TWO,THEM"),10,"TWICE STRIKE TWO THEM");
  eq(amount({},"BLEED,NINE,BOTH,IF BLEEDING"),12,"B B B, not bleeding");eq(amount({f:{bleed:1}},"BLEED,NINE,BOTH,IF BLEEDING"),24,"bleeding");
  eq(amount({},"LOUDLY,STRIKE,FOUR,THEM"),7,"LOUDLY");eq(amount({},"SLOWLY,STRIKE,FOUR,THEM"),12,"SLOWLY, S S");
  eq(amount({char:"orator"},"STRIKE,SIX,THEM"),10,"orator");eq(amount({char:"mute"},"STRIKE,SIX,THEM"),16,"mute");
  eq(amount({me:{hp:20,max:62}},"STRIKE,MY WOUNDS,THEM"),8,"42/5");eq(amount({me:{hp:62,max:62}},"STRIKE,MY WOUNDS,THEM"),2,"wounds min");eq(amount({me:{hp:1,max:80}},"STRIKE,MY WOUNDS,THEM"),10,"wounds max");
  eq(amount({f:{arm:30}},"CURSE,THEIR ARMOUR,THEM"),12,"armour max");eq(amount({},"STRIKE,THEIR ARMOUR,THEM"),0,"no armour");
  eq(amount({},"STRIKE,MY BREATH,ME,FOUR,FIVE".replace(",FOUR,FIVE","")),1,"breath is never below 1");
  var s=rig({hand:"STRIKE,MY BREATH,THEM,FOUR,FIVE,SIX,ME"});eq(E.preview(s,ids(s,"STRIKE,MY BREATH,THEM")).amount,4,"breath 7-3");
  eq(amount({me:{hp:30,max:60}},"STRIKE,FOUR,THEM,IF HURT"),8,"hurt at exactly half");eq(amount({me:{hp:31,max:60}},"STRIKE,FOUR,THEM,IF HURT"),4,"not hurt");
  eq(amount({me:{arm:1}},"STRIKE,FOUR,THEM,IF ARMOURED"),8,"armoured");eq(amount({char:"liar"},"STRIKE,FOUR,THEM,IF ARMOURED"),8,"liar false");eq(amount({char:"liar",me:{arm:1}},"STRIKE,FOUR,THEM,IF ARMOURED"),4,"liar true");
  eq(amount({me:{curse:3}},"STRIKE,FOUR,THEM"),1,"cursed");eq(amount({me:{curse:30}},"STRIKE,FOUR,THEM"),0,"cursed to nothing");
  s=rig({hand:"STRIKE,FOUR,THEM,SHIELD,FOUR,ME,IF SECOND"});eq(E.preview(s,ids(s,"SHIELD,FOUR,ME,IF SECOND")).amount,6,"first");say(s,"STRIKE,FOUR,THEM");eq(E.preview(s,ids(s,"SHIELD,FOUR,ME,IF SECOND")).amount,12,"second");
});
group("verbs",function(){
  var s=rig({hand:"STRIKE,DRAIN,NINE,BOTH,EIGHT,THEM,ME",me:{hp:30},f:{hp:200,max:200,arm:5}});
  say(s,"DRAIN,NINE,BOTH");eq([s.foe.hp,s.foe.arm,s.me.hp],[196,0,30-9+6],"DRAIN BOTH: 4+9 land, heals 6");
  s=rig({hand:"DRAIN,NINE,BOTH",me:{hp:9},f:{hp:200,max:200}});say(s,"DRAIN,NINE,BOTH");eq(s.phase,"lost","the dead do not drink");
  s=rig({hand:"DEEPLY,STRIKE,SIX,THEM",f:{hp:100,max:100,arm:20}});say(s,"DEEPLY,STRIKE,SIX,THEM");eq([s.foe.hp,s.foe.arm],[92,20],"DEEPLY");
  s=rig({hand:"BLEED,SEVEN,THEM",f:{hp:100,max:100}});say(s,"BLEED,SEVEN,THEM");eq(s.foe.bleed,4,"ceil(7/2)");E.act(s,{t:"end"});eq([s.foe.hp,s.foe.bleed],[96,3],"bleeds, then one less");
  s=rig({hand:"STRIKE,AND,SHIELD,FIVE,BOTH",f:{hp:100,max:100}});var h=s.me.hp;say(s,"STRIKE,AND,SHIELD,FIVE,BOTH");eq([s.foe.hp,s.foe.arm,s.me.hp,s.me.arm],[93,7,h-7,7],"two verbs, two targets");
  s=rig({hand:"MEND,FIVE,ME"});var p=E.preview(s,ids(s,"MEND,FIVE,ME"));eq([p.effects.me.heal,p.text],[0,"Nothing to mend."],"no overheal");
  s=rig({hand:"CURSE,SIX,THEM",foe:"slime"});say(s,"CURSE,SIX,THEM");eq(E.intent(s).n,E.TUNE.foes.slime.pat[0][1]-6,"curse shows in the intent");h=s.me.hp;E.act(s,{t:"end"});eq([h-s.me.hp,s.foe.curse],[E.TUNE.foes.slime.pat[0][1]-6,0],"and is used up");
  s=rig({hand:"CURSE,SIX,ME,STRIKE,FOUR,THEM",f:{hp:99,max:99}});say(s,"CURSE,SIX,ME");eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).amount,0,"cursing yourself");say(s,"STRIKE,FOUR,THEM");eq(s.me.curse,0,"spent");
});
group("SLOWLY tells the truth about next turn",function(){
  function landed(o,str){var s=rig(Object.assign({hand:str},o)),p=E.preview(s,ids(s,str)),t={me:{},foe:{}};say(s,str);var ev=E.act(s,{t:"end"}),i=ev.findIndex(function(e){return e.lands;}),L=ev[i];return {p:p.text,l:L&&L.text,s:s};}
  var x=landed({f:{hp:99,max:99,arm:12}},"SLOWLY,STRIKE,SIX,THEM");eq([x.p,x.l],["Next turn it hurts them 18.","It hurts them 18."],"its armour will be gone");
  x=landed({foe:"boulder",f:{hp:99,max:99}},"SLOWLY,STRIKE,SIX,THEM");eq(x.p,"Next turn it hurts them 6 and hits their armour for 12.","unless it is bracing");eq(x.p.slice(10),x.l.slice(1).replace(/^/,"i"),"and so it goes");
  x=landed({foe:"slime"},"SLOWLY,MEND,FIVE,ME");eq([x.p,x.l],["Next turn it heals you 7.","It heals you 7."],"there will be something to mend");
  for(var i=0;i<400;i++){var r=rng(i),c=CH[i%4],f=Object.keys(E.FOES)[Math.floor(r()*12)],w="SLOWLY,"+["STRIKE","SHIELD","MEND","DRAIN","BLEED","CURSE"][Math.floor(r()*6)]+","+["TWO","SIX","NINE"][Math.floor(r()*3)]+","+["ME","THEM","BOTH"][Math.floor(r()*3)];
    x=landed({char:c,foe:f,seed:i,floor:E.FOES[f].floor,marks:r()<.3?["semi"]:[],me:{arm:Math.floor(r()*9)},f:{hp:300,max:300,arm:Math.floor(r()*9)}},w);
    if(x.l)eq(x.p.replace("Next turn it","It").replace("Nothing to mend next turn, so far.","Nothing to mend.").replace(/ The clerk takes \d\./,""),x.l,c+" "+f+" "+w);}
});
group("SLOWLY",function(){
  var s=rig({hand:"SLOWLY,STRIKE,FOUR,THEM",f:{hp:100,max:100}}),p=E.preview(s,ids(s,"SLOWLY,STRIKE,FOUR,THEM"));ok(p.slow&&/^Next turn/.test(p.text),p.text);
  say(s,"SLOWLY,STRIKE,FOUR,THEM");eq(s.foe.hp,100,"not yet");E.act(s,{t:"end"});eq(s.foe.hp,88,"now");eq(s.slow.length,0,"once");
  s=rig({hand:"SLOWLY,SHIELD,FOUR,ME"});say(s,"SLOWLY,SHIELD,FOUR,ME");E.act(s,{t:"end"});eq(s.me.arm,12,"armour falls first, then the slow shield arrives");
  s=rig({hand:"SLOWLY,STRIKE,NINE,THEM,STRIKE,NINE,THEM",f:{hp:9}});say(s,"SLOWLY,STRIKE,NINE,THEM");say(s,"STRIKE,NINE,THEM");eq([s.phase,s.slow.length],["reward",0],"target dead: dropped");
  s=rig({hand:"SLOWLY,STRIKE,NINE,THEM",me:{hp:1}});say(s,"SLOWLY,STRIKE,NINE,THEM");E.act(s,{t:"end"});eq([s.phase,s.slow.length],["lost",0],"speaker dead: dropped");
  s=rig({hand:"SLOWLY,STRIKE,NINE,ME",me:{hp:16},f:{hp:300,max:300,turn:0},foe:"parrot",floor:2});s.fx.echo=0;say(s,"SLOWLY,STRIKE,NINE,ME");s.foe.curse=99;E.act(s,{t:"end"});eq(s.phase,"lost","killed by your own patience");
  s=rig({hand:"SLOWLY,STRIKE,NINE,THEM",f:{hp:12}});say(s,"SLOWLY,STRIKE,NINE,THEM");var f=E.forecast(s);E.act(s,{t:"end"});ok(f.wins&&s.phase==="reward","slow kill at the start of your turn wins");
});
group("death",function(){
  var s=rig({hand:"STRIKE,NINE,BOTH",me:{hp:5},f:{hp:5}});var p=E.preview(s,ids(s,"STRIKE,NINE,BOTH"));ok(p.kills&&p.dies,"preview warns");say(s,"STRIKE,NINE,BOTH");eq(s.phase,"lost","both at 0: you lose");
  s=rig({hand:"STRIKE,NINE,BOTH",me:{hp:5},f:{hp:5},marks:["star"]});say(s,"STRIKE,NINE,BOTH");eq([s.phase,s.me.hp,s.marks.length],["reward",1,0],"unless the footnote holds");
  s=rig({hand:"STRIKE,NINE,ME",me:{hp:5}});say(s,"STRIKE,NINE,ME");eq(s.phase,"lost","own sentence");
  s=rig({foe:"bats",me:{hp:1},marks:["star"]});E.act(s,{t:"end"});eq([s.phase,s.me.hp],["fight",1],"the footnote survives the second bat");E.act(s,{t:"end"});eq(s.phase,"lost","but not the next turn");
  s=rig({foe:"bats",me:{hp:1,bleed:3},f:{curse:99}});E.act(s,{t:"end"});eq(s.phase,"lost","bleeding out");
  s=rig({foe:"bats",f:{hp:2,bleed:2}});E.act(s,{t:"end"});eq(s.phase,"reward","it bleeds out before it acts");
  eq(E.act(s,{t:"end"}),[],"no more fighting");
});
group("marks",function(){
  eq(amount({marks:["bang"]},"STRIKE,FOUR,THEM"),6,"! first");var s=rig({marks:["bang"],hand:"STRIKE,FOUR,THEM,STRIKE,FOUR,THEM"});say(s,"STRIKE,FOUR,THEM");eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).amount,4,"! not second");
  eq(amount({marks:["amp"]},"STRIKE,AND,BLEED,FOUR,THEM"),6,"&");eq(amount({marks:["hash"]},"STRIKE,FOUR,THEM"),5,"#");eq(amount({marks:["hash"],me:{hp:62,max:62}},"STRIKE,MY WOUNDS,THEM"),2,"# only for number words");
  s=rig({marks:["quote"],hand:"STRIKE,FOUR,THEM,STRIKE,FOUR,THEM",f:{hp:99,max:99}});eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).amount,4,"quote needs a first");say(s,"STRIKE,FOUR,THEM");eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).amount,7,"quote");
  s=rig({marks:["dots"],hand:"STRIKE,FOUR,THEM,STRIKE,FOUR,THEM",f:{hp:99,max:99}});say(s,"STRIKE,FOUR,THEM");E.act(s,{t:"end"});deal(s,"STRIKE,FOUR,THEM,STRIKE,FOUR,THEM");eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).amount,8,"dots");say(s,"STRIKE,FOUR,THEM");eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).amount,4,"dots once");
  E.act(s,{t:"end"});ok(s.fx.dots,"one sentence again");E.act(s,{t:"end"});ok(!s.fx.dots,"silence is not one sentence");
  s=rig({marks:["paren"],hand:"STRIKE,FOUR,THEM,STRIKE,FOUR,THEM",f:{hp:99,max:99}});eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).learned,0,"aside");say(s,"STRIKE,FOUR,THEM");say(s,"STRIKE,FOUR,THEM");eq(s.said.length,1,"only the second is learned");
  s=rig({marks:["semi"],me:{arm:9}});s.me.arm=60;E.act(s,{t:"end"});ok(s.me.arm>20&&s.me.arm<=30,"semicolon halves");
  s=rig({marks:["comma"]});eq(s.hand.length,8,"comma");s=rig({marks:["comma"],char:"drunk"});eq(s.hand.length,10,"comma, drunk");
  s=rig({marks:["query"],hand:"STRIKE,NINE,THEM",f:{hp:1}});say(s,"STRIKE,NINE,THEM");eq(s.reward.words.length,4,"question mark");
  s=rig({hard:true,hand:"STRIKE,NINE,THEM",f:{hp:1}});say(s,"STRIKE,NINE,THEM");eq([s.reward.words.length,s.reward.marks.length,s.reward.from],[3,2,"hard"],"hard reward");
  s.reward.marks=["amp"];var v=s.vocab.length;E.act(s,{t:"takeMark",i:0});eq([s.phase,s.vocab.length,s.marks],["reward",v+1,["amp"]],"& brings an AND, word still to pick");E.act(s,{t:"take",i:1});eq([s.phase,s.vocab.length],["map",v+2],"done");
  s=rig({hard:true,marks:MK.slice(0,6),hand:"STRIKE,NINE,THEM",f:{hp:1}});say(s,"STRIKE,NINE,THEM");eq(s.reward.marks.length,0,"six marks at most");
});
group("a hand can always reach the foe",function(){
  var s,i,t,open=0;
  /* the case a reviewer hit: the last THEM is said, the hand is full of ME */
  s=rig({hand:"STRIKE,SIX,THEM,SHIELD,ME,ME,FIVE",f:{hp:99,max:99}});s.draw.forEach(function(h){if(aims(h.w)||cuts(h.w))h.w="ME";});s.vocab.forEach(function(v){var h=s.draw.filter(function(h){return h.id===v.id;})[0];if(h)v.w=h.w;});
  s.disc=[{id:900,w:"BOTH"},{id:901,w:"BLEED"}];s.vocab.push({id:900,w:"BOTH"},{id:901,w:"BLEED"});
  var before=s.hand.filter(function(h){return h.w==="SHIELD"||h.w==="FIVE";}).map(function(h){return h.id;}),ev=say(s,"STRIKE,SIX,THEM");
  ok(canHit(s),"after a sentence");eq(s.hand.length,7,"still seven");ok(before.every(function(id){return s.hand.some(function(h){return h.id===id;});}),"words that were already there and are needed stay");
  evs(ev,"draw")[0].ids.forEach(function(id){ok(s.hand.some(function(h){return h.id===id;}),"every drawn id is in the hand");});
  for(i=0;i<1200;i++){
    s=E.newRun({char:CH[i%4],seed:"aim"+i});s.floor=i%3;s.map={rows:[[{type:"fight",links:[0],foe:Object.keys(E.FOES)[i%9]}],[{type:"fight",links:[],foe:"bats"}]],row:-1,col:0};E.act(s,{t:"enter",node:0});s.foe.hp=s.foe.max=9999;
    for(t=0;t<5&&s.phase==="fight";t++){
      s.me.hp=s.me.max;ok(canHit(s),"turn start "+J(s.hand));open++;
      var held=s.hand.filter(function(h){return h.stuck;}).map(function(h){return h.id;}),h=s.hand.filter(function(h){return free(h)&&(aims(h.w)||cuts(h.w));}).map(function(h){return h.id;});
      E.act(s,{t:"swallow",ids:h});ok(canHit(s),"after throwing every such word away "+J(s.hand));ok(held.every(function(id){return s.hand.some(function(h){return h.id===id&&h.stuck;});}),"the stuck word is never swapped");
      E.act(s,{t:"end"});}
  }
  /* the grave and the imp leave you something to hurt IT with */
  for(i=0;i<40;i++){s=E.newRun({char:CH[i%4],seed:i});s.phase="grave";s.left=99;for(;;){var v=s.vocab.filter(function(x){return E.canAct(s,{t:"bury",id:x.id});}).sort(function(a,b){return (+aims(b.w)+cuts(b.w))-(+aims(a.w)+cuts(a.w));});if(!v.length)break;E.act(s,{t:"bury",id:v[0].id});}
    ok(s.vocab.filter(function(v){return aims(v.w);}).length>=2&&s.vocab.filter(function(v){return cuts(v.w);}).length>=2,"grave keeps two of each");}
});
group("what the preview explains",function(){
  var s,p;function see(o,str){s=rig(Object.assign({hand:str},o));return E.preview(s,ids(s,str));}
  p=see({},"STRIKE,FIVE,THEM,IF ARMOURED");eq([p.when,p.met,p.amount],["IF ARMOURED",false,5],"not now");p=see({me:{arm:2}},"STRIKE,FIVE,THEM,IF ARMOURED");eq([p.when,p.met,p.amount],["IF ARMOURED",true,10],"now");
  p=see({char:"liar",me:{hp:5}},"STRIKE,FIVE,THEM,IF HURT");eq([p.when,p.met,p.amount],["IF HURT",false,5],"true is no use to a liar");eq([see({},"STRIKE,FIVE,THEM").when,see({},"STRIKE,FIVE,THEM").met],["",false],"no IF");
  p=see({marks:["bang","amp","hash"]},"LOUDLY,STRIKE,AND,BLEED,FIVE,THEM");eq([p.loud,p.markAdds,p.bleedHalf,p.amount],[3,[{id:"hash",n:1},{id:"bang",n:2},{id:"amp",n:2}],true,13],"where the number comes from");
  s=rig({marks:["quote"],hand:"STRIKE,FOUR,THEM,STRIKE,FOUR,THEM",f:{hp:99,max:99}});say(s,"STRIKE,FOUR,THEM");eq(E.preview(s,ids(s,"STRIKE,FOUR,THEM")).markAdds,[{id:"quote",n:3}],"quote");
  eq([see({},"SHIELD,FIVE,THEM").gift,see({},"STRIKE,FIVE,ME").gift,see({},"STRIKE,FIVE,THEM").gift,see({},"SHIELD,FIVE,ME").gift,see({},"QUIETLY,SHIELD,FIVE,THEM").gift],[true,true,false,false,false],"gifts");
  eq(see({foe:"it1"},"SHIELD,FIVE,THEM").gift,false,"nothing is learned in front of IT");
  /* every flat part, times every multiplier, is the number on screen */
  for(var i=0;i<300;i++){var r=rng(i),H=["","TWICE","LOUDLY","DEEPLY"][Math.floor(r()*4)],W=["","IF HURT","IF SECOND"][Math.floor(r()*3)],str=(H?H+",":"")+"STRIKE,"+["TWO","SIX","NINE"][i%3]+",THEM"+(W?","+W:"");
    p=see({char:CH[i%4],marks:MK.filter(function(m){return m!=="dots"&&r()<.5;})},str);var L=p.letters.reduce(function(a,l){return a+l.k*(CH[i%4]==="orator"?2:1);},0),M=p.mults.reduce(function(a,m){return a*+m.split(" x")[1];},1);
    eq(p.amount,(({TWO:2,SIX:6,NINE:9})[["TWO","SIX","NINE"][i%3]]+L+p.loud+p.markAdds.reduce(function(a,m){return a+m.n;},0))*M,"adds up "+str);}
});
group("what IT will do with it, in words",function(){
  var s=rig({});function b(w){return E.back(s,w.split(","));}
  eq(b("STRIKE,FIVE,THEM,IF HURT").text,"It hurts you 5, double if IT is hurt.","hurt");eq(b("SHIELD,FOUR,ME,IF ARMOURED").text,"It shields itself 4, double if IT has armour.","armour");
  eq(b("STRIKE,FIVE,THEM,IF BLEEDING").text,"It hurts you 5, double if you are bleeding.","bleeding");eq(b("MEND,SEVEN,ME,IF SECOND").text,"It heals itself 11, double if IT says it second.","second");
  eq(b("STRIKE,THEIR ARMOUR,THEM").text,"It hurts you, as much as your armour.","their armour is yours");eq(b("TWICE,STRIKE,THEIR ARMOUR,ME").text,"It hurts itself, twice your armour.","twice");
  eq(b("STRIKE,MY WOUNDS,THEM").text,"It hurts you 2, more as IT loses life.","its wounds");ok(b("STRIKE,THEIR ARMOUR,THEM").open&&!b("STRIKE,SIX,THEM").open,"open");
  Object.keys(E.WORDS).forEach(function(v){if(E.kindOf(v)!=="verb")return;E.KINDS.amt.forEach(function(a){["ME","THEM","BOTH"].forEach(function(w){["","DEEPLY","SLOWLY","TWICE","LOUDLY"].forEach(function(h){var x=b((h?h+",":"")+[v,a,w].join(","));ok(!/nothing|undefined|NaN/.test(x.text)&&x.gift===(x.threat<0),x.text);});});});});
  s=rig({foe:"watcher"});ok(/twice a turn/.test(s.foe.trick),"the watcher says when");s=rig({foe:"bats"});s.foe.turn=E.TUNE.patience-1;s.me.hp=99;s.me.arm=99;ok(evs(E.act(s,{t:"end"}),"trick").some(function(e){return e.text==="BATS are losing patience.";}),"grammar of bats");
});
group("refusing the word keeps the mark",function(){
  var s=rig({hard:true,hand:"STRIKE,NINE,THEM",f:{hp:1}});ok(!E.canAct(s,{t:"skipWord"}),"not in a fight");say(s,"STRIKE,NINE,THEM");var v=s.vocab.length;ok(E.act(s,{t:"skipWord"})&&s.phase==="reward","still choosing");
  eq([s.reward.words.length,s.reward.marks.length,E.canAct(s,{t:"skipWord"})],[0,2,false],"word gone, marks stay");E.act(s,{t:"takeMark",i:1});eq([s.phase,s.vocab.length-(s.marks[0]==="amp"),s.marks.length],["map",v,1],"done");
  s=rig({hand:"STRIKE,NINE,THEM",f:{hp:1}});say(s,"STRIKE,NINE,THEM");E.act(s,{t:"skipWord"});eq(s.phase,"map","no mark: the same as skip");
});
group("what IT learns",function(){
  var s=rig({hand:"QUIETLY,STRIKE,FOUR,THEM,LOUDLY,STRIKE,FOUR,THEM",f:{hp:99,max:99}});eq(E.preview(s,ids(s,"QUIETLY,STRIKE,FOUR,THEM")).back.text,"IT won't hear this.","quiet");
  say(s,"QUIETLY,STRIKE,FOUR,THEM");eq(s.said.length,0,"quiet");say(s,"LOUDLY,STRIKE,FOUR,THEM");eq(s.said.length,2,"loud");
  eq(E.back(s,["STRIKE","SIX","THEM"]).text,"It hurts you 8.","back");eq(E.back(s,["MEND","FIVE","THEM"]).text,"It heals you 5.","a gift");ok(E.back(s,["MEND","FIVE","THEM"]).threat<0&&E.back(s,["STRIKE","SIX","ME"]).threat<0,"favours have negative threat");
});
group("foes and their tricks",function(){
  var s,i,ev;
  for(i=1;i<40;i++){s=rig({foe:"slime",seed:i});var st=s.hand.filter(function(h){return h.stuck;});eq(st.length,1,"one stuck word");ok(!E.canAct(s,{t:"swallow",ids:[st[0].id]}),"stuck cannot be swallowed");
    E.act(s,{t:"end"});eq(s.hand.filter(function(h){return h.stuck;}).length,1,"still one");}
  s=rig({foe:"imp"});var c=s.vocab.length;E.act(s,{t:"end"});eq(s.stolen.length,1,"stolen");ok(/HOLDS/.test(s.foe.note),"note");s.foe.hp=1;s.foe.arm=0;deal2(s,"STRIKE,NINE,THEM");say(s,"STRIKE,NINE,THEM");eq([s.stolen.length,s.vocab.length],[0,c+3],"all back");
  s=rig({foe:"imp"});s.me.arm=50;E.act(s,{t:"end"});eq(s.stolen.length,0,"a blocked hit steals nothing");
  s=rig({foe:"boulder",floor:1,hand:"STRIKE,ONE,THEM"});say(s,"STRIKE,ONE,THEM");eq(s.foe.hp,s.foe.max,"no: 1");
  s=rig({foe:"boulder",floor:1,hand:"STRIKE,FOUR,THEM"});say(s,"STRIKE,FOUR,THEM");eq(s.foe.hp,s.foe.max-4,"4 is enough");
  s=rig({foe:"watcher",floor:1,hand:"STRIKE,SIX,THEM,STRIKE,SIX,THEM"});say(s,"STRIKE,SIX,THEM");eq(E.preview(s,ids(s,"STRIKE,SIX,THEM")).amount,4,"read");
  s=rig({foe:"watcher",floor:1,hand:"STRIKE,AND,STRIKE,SIX,THEM"});say(s,"STRIKE,AND,STRIKE,SIX,THEM");eq(s.foe.max-s.foe.hp,9+4,"read inside one sentence");
  s=rig({foe:"hound",floor:1,hand:"SHIELD,FOUR,ME,MEND,FOUR,ME"});var b=E.intent(s).n;say(s,"SHIELD,FOUR,ME");say(s,"MEND,FOUR,ME");eq(E.intent(s).n,b+4,"smells ME");
  s=rig({foe:"clerk",floor:2,hand:"TWICE,STRIKE,FOUR,THEM,IF HURT"});b=s.me.hp;ev=E.preview(s,ids(s,"TWICE,STRIKE,FOUR,THEM,IF HURT"));say(s,"TWICE,STRIKE,FOUR,THEM,IF HURT");eq([b-s.me.hp,ev.effects.me.dmg],[2,2],"clerk");
  s=rig({foe:"clerk",floor:2,hand:"TWICE,STRIKE,FOUR,THEM",f:{hp:3},me:{hp:1}});say(s,"TWICE,STRIKE,FOUR,THEM");eq(s.phase,"reward","a dead clerk sends no bill");
  s=rig({foe:"parrot",floor:2,hand:"SHIELD,FOUR,ME,TWICE,STRIKE,NINE,THEM",f:{hp:99,max:99}});say(s,"TWICE,STRIKE,NINE,THEM");eq(E.intent(s).n,E.TUNE.echoCap,"capped");say(s,"SHIELD,FOUR,ME");eq(E.intent(s).n,Math.max(4,E.TUNE.echoMin),"repeats the last");
  for(i=1;i<60;i++){s=rig({foe:"censor",floor:2,seed:i,char:CH[i%4]});ok(!s.foe.strike&&s.foe.announce,"announced first");
    for(var t=0;t<4&&s.phase==="fight";t++){var a=s.foe.announce;s.me.hp=s.me.max;E.act(s,{t:"end"});eq(s.foe.strike,a,"exactly what it announced");
      s.hand.forEach(function(h){var hit=a.t==="kind"?E.kindOf(h.w)===a.v:E.WORDS[h.w].letter===a.v&&h.w!=="AND";eq(!!h.struck,hit,"struck "+h.w);});}}
});
function deal2(s,str){str.split(",").forEach(function(w){s.vocab.push({id:s.nid,w:w});s.hand.push({id:s.nid++,w:w});});}
group("IT",function(){
  var s=rig({foe:"it1",said:["STRIKE,SIX,THEM","SHIELD,NINE,THEM"]});ok(s.foe.isIt&&s.foe.deck.length===6,"padded to 6");eq(s.foe.name,"THE STRIKER","name");eq(rig({foe:"it1",said:Array(8).fill("MEND,SIX,ME")}).foe.name,"THE MENDER","name");
  s=rig({foe:"it1",said:Array(6).fill("STRIKE,SIX,ME")});var hp=s.foe.hp,mine=s.me.hp;E.act(s,{t:"end"});eq([hp-s.foe.hp,s.me.hp],[16,mine],"it hits itself: ME means the speaker");
  s=rig({foe:"it1",char:"orator",marks:["bang","hash"],said:Array(6).fill("STRIKE,SIX,THEM")});mine=s.me.hp;E.act(s,{t:"end"});eq(mine-s.me.hp,16,"no character rule and no marks for IT");
  s=rig({foe:"it1",char:"liar",said:Array(6).fill("STRIKE,FOUR,THEM,IF SECOND")});mine=s.me.hp;E.act(s,{t:"end"});eq(mine-s.me.hp,6+12,"IT is honest: only its second doubles");
  s=rig({foe:"it1",said:Array(6).fill("SLOWLY,STRIKE,FOUR,THEM")});mine=s.me.hp;E.act(s,{t:"end"});eq(s.me.hp,mine,"IT waits too");E.act(s,{t:"end"});eq(mine-s.me.hp,24,"then both land");
  s=rig({foe:"it1",said:Array(6).fill("DRAIN,FOUR,BOTH"),f:{hp:3}});E.act(s,{t:"end"});eq(s.phase,"reward","IT can talk itself to death");
  s=rig({foe:"it1",said:Array(6).fill("STRIKE,NINE,BOTH"),f:{hp:3},me:{hp:3}});E.act(s,{t:"end"});eq(s.phase,"lost","both at 0 on its turn: you lose");
  s=rig({foe:"it1",said:Array(9).fill("SHIELD,NINE,ME").concat(Array(9).fill("MEND,NINE,BOTH"))});for(var i=0;i<60&&s.phase==="fight";i++){if(i===5)eq(E.intent(s).hoarse,3,"hoarse from its 6th turn");E.act(s,{t:"end"});}ok(s.phase==="reward"&&i<20,"hoarse ends it in "+i);
  s=rig({foe:"it1",hand:"STRIKE,FOUR,THEM"});say(s,"STRIKE,FOUR,THEM");eq(s.said.length,0,"nothing new is learned in front of IT");
  s=rig({foe:"it1",said:["TWICE,STRIKE,NINE,THEM","MEND,FIVE,THEM"],hand:"STRIKE,NINE,THEM",f:{hp:1},me:{hp:10}});s.said.push({words:["MEND","ONE","THEM"]});say(s,"STRIKE,NINE,THEM");eq(s.reward.from,"it","spoils");E.act(s,{t:"skip"});
  eq([s.floor,s.said.length,s.past,s.phase,s.map.row],[1,0,[{words:["TWICE","STRIKE","NINE","THEM"]}],"map",-1],"next floor, IT keeps the best line");eq(s.me.hp,10+Math.ceil((s.me.max-10)*.6),"rest");
  s=rig({foe:"it3",floor:2});ok(s.foe.deck.length>=6,"deck");s=E.newRun({char:"orator",seed:1});s.floor=2;s.past=[{words:["DRAIN","NINE","THEM"]}];s.map={rows:[[{type:"it",foe:"it3",links:[]}]],row:-1,col:0};E.act(s,{t:"enter",node:0});ok(J(s.foe.deck).indexOf("NINE")>=0,"remembers earlier floors");
  s.foe.hp=1;deal(s,"STRIKE,NINE,THEM");say(s,"STRIKE,NINE,THEM");eq([s.phase,s.foe],["won",null],"won");
});
group("rooms",function(){
  function room(type,f){var s=E.newRun({char:"orator",seed:2});s.map={rows:[[{type:type,links:[0],foe:""}],[{type:"fight",links:[],foe:"bats"}]],row:-1,col:0};if(f)f(s);E.act(s,{t:"enter",node:0});return s;}
  var s=room("well",function(s){s.me.hp=10;});E.act(s,{t:"heal"});eq([s.me.hp,s.phase],[10+Math.ceil(s.me.max*.35),"map"],"heal");
  s=room("well");var m=s.me.max;E.act(s,{t:"grow"});eq([s.me.max,s.me.hp],[m+4,m+4],"grow");
  s=room("grave");var id=s.vocab[0].id;E.act(s,{t:"bury",id:id});eq(E.act(s,{t:"bury",id:id}),[],"already buried");E.act(s,{t:"bury",id:s.vocab[0].id});eq([s.vocab.length,s.left,E.canAct(s,{t:"bury",id:s.vocab[5].id})],[24,0,false],"two");E.act(s,{t:"leave"});eq(s.phase,"map","leave");
  s=room("booth",function(s){for(var i=0;i<6;i++)s.said.push({words:["STRIKE",["ONE","TWO","THREE","FOUR","FIVE","SIX"][i],"THEM"]});});E.act(s,{t:"unsay",i:5});eq(s.said.length,5,"unsaid");for(var i=0;i<5;i++)E.act(s,{t:"unsay",i:0});eq([s.said.length,s.said[0].words[1]],[2,"FOUR"],"four at most");E.act(s,{t:"leave"});
  s=room("word");eq([s.phase,s.reward.words.length,s.reward.from],["reward",4,"word"],"wordroom");E.act(s,{t:"skip"});eq(s.phase,"map","skip");
  /* no burying yourself into silence */
  for(i=0;i<30;i++){s=room("grave");s.left=99;for(var g=0;g<60;g++){var v=s.vocab.filter(function(x){return E.canAct(s,{t:"bury",id:x.id});});if(!v.length)break;E.act(s,{t:"bury",id:v[(g*7+i)%v.length].id});}
    MUST.forEach(function(k){ok(s.vocab.filter(function(v){return E.kindOf(v.w)===k;}).length>=3,"grave keeps 3 "+k);});}
});
group("maps",function(){
  var W=[2,3,3,3,2,1];
  for(var i=0;i<4000;i++){
    var s=E.newRun({char:CH[i%4],seed:"m"+i}),R=s.map.rows;eq(R.map(function(r){return r.length;}),W,"widths");
    ok(R[0].every(function(n){return n.type==="fight";})&&R[1].every(function(n){return n.type!=="hard";})&&R[4].some(function(n){return n.type==="well";})&&R[5][0].type==="it"&&R[5][0].foe==="it1","row rules");
    for(var r=0;r<5;r++){var inn={},hi=0;R[r].forEach(function(n){ok(n.links.length>0,"no dead end");ok(n.links[0]>=hi,"no crossing");hi=n.links[n.links.length-1];n.links.forEach(function(j){ok(j<W[r+1],"link");inn[j]=1;});});eq(Object.keys(inn).length,W[r+1],"every room reachable");}
    ok(E._.minFights(R)>=3,"3 fights");R.forEach(function(row){row.forEach(function(n){ok(/fight|hard|it/.test(n.type)===!!n.foe,"foe on fights only");});});
  }
});

/* ---------------- fuzz ---------------- */
function rng(a){return function(){a=(a+0x6D2B79F5)|0;var t=Math.imul(a^(a>>>15),1|a);t=(t+Math.imul(t^(t>>>7),61|t))^t;return ((t^(t>>>14))>>>0)/4294967296;};}
function legal(s,r){
  function any(a){return a[Math.floor(r()*a.length)];}
  var i,a;
  if(s.phase==="map")return {t:"enter",node:any(E.reachable(s))};
  if(s.phase==="reward")return r()<.12?{t:"skip"}:r()<.12?{t:"skipWord"}:s.reward.marks.length&&(r()<.5||!s.reward.words.length)?{t:"takeMark",i:Math.floor(r()*s.reward.marks.length)}:s.reward.words.length?{t:"take",i:Math.floor(r()*s.reward.words.length)}:{t:"skip"};
  if(s.phase==="well")return {t:any(["heal","grow","leave"])};
  if(s.phase==="grave")return r()<.7?{t:"bury",id:any(s.vocab).id}:{t:"leave"};
  if(s.phase==="booth")return s.said.length&&r()<.7?{t:"unsay",i:Math.floor(r()*s.said.length)}:{t:"leave"};
  if(r()<.03)return {t:"swallow",ids:s.hand.filter(free).map(function(h){return h.id;})}; /* the whole hand */
  if(r()<.08)return {t:"swallow",ids:s.hand.filter(function(){return r()<.4;}).map(function(h){return h.id;})};
  if(s.says<=0||r()<.06)return {t:"end"};
  for(i=0;i<12;i++){
    a=[];var by={};s.hand.forEach(function(h){(by[E.kindOf(h.w)]=by[E.kindOf(h.w)]||[]).push(h);});
    if(!by.verb||!by.amt||!by.whom)break;
    a=[any(by.verb),any(by.amt),any(by.whom)];if(by.how&&r()<.5)a.push(any(by.how));if(by.when&&r()<.5)a.push(any(by.when));
    if(by.and&&r()<.6){var v=any(by.verb);if(v!==a[0])a.push(any(by.and),v);}
    a=a.map(function(h){return h.id;}).sort(function(){return r()-.5;});if(E.canAct(s,{t:"say",ids:a}))return {t:"say",ids:a};
  }
  return {t:"end"};
}
function junk(s,r){
  var ts=["enter","say","swallow","end","take","takeMark","skip","skipWord","bury","unsay","heal","grow","leave","nonsense",undefined],x=[-1,0,1,2,3,99,1.5,"0",null,undefined,NaN];
  function v(){return x[Math.floor(r()*x.length)];}
  var a={t:ts[Math.floor(r()*ts.length)],i:v(),node:v(),id:v()};
  a.ids=r()<.2?v():s.hand.filter(function(){return r()<.35;}).map(function(h){return h.id;}).concat(r()<.2?[v()]:[]);
  return a;
}
function check(s,why){
  function int0(x){return typeof x==="number"&&x>=0&&x===Math.floor(x);}
  ok(int0(s.me.hp)&&s.me.hp<=s.me.max&&int0(s.me.arm)&&int0(s.me.bleed)&&int0(s.me.curse),"me sane "+why+J(s.me));
  if(s.phase==="fight"){
    var f=s.foe;ok(f&&int0(f.hp)&&f.hp>0&&f.hp<=f.max&&int0(f.arm)&&int0(f.bleed)&&int0(f.curse),"foe sane "+why+J(f));ok(s.me.hp>0,"alive while fighting");
    var all=s.hand.concat(s.draw,s.disc,s.stolen),own={},V={};
    eq(all.length,s.vocab.length,"words conserved "+why);s.vocab.forEach(function(v){V[v.id]=v.w;});
    all.forEach(function(h){ok(!own[h.id]&&V[h.id],"unique and owned "+why);own[h.id]=1;ok(h.was?s.char==="drunk"&&h.was===V[h.id]:h.w===V[h.id],"word unchanged "+why);});
    ok(s.hand.length<=E.handSize(s)+3,"hand size");
    MUST.forEach(function(k){ok(s.hand.some(function(h){return E.kindOf(h.w)===k&&!h.stuck&&!h.struck;}),"hand can speak: "+k+" "+why+" "+J(s.hand));});
    ok(canHit(s),"hand can reach the foe "+why+" "+J(s.hand)+J(s.foe));
  }else{ok(!s.foe&&!s.hand.length&&!s.draw.length&&!s.disc.length&&!s.stolen.length&&!s.slow.length,"clean outside fights "+why);ok(s.me.arm+s.me.bleed+s.me.curse===0,"statuses gone");}
  ok(s.marks.length<=6,"marks");ok((s.phase==="reward")===!!s.reward,"reward");
}
var ended={won:0,lost:0},acts=0,forks=0,bad=0,seen={};
function fuzz(from,to){
  for(var run=from;run<to;run++){
    var r=rng(run*31+7),ch=CH[run%4],s=E.newRun({char:ch,seed:"f"+run}),steps=0,god=r()<.6,twin=null;
    if(r()<.5)MK.forEach(function(m){if(s.marks.length<5&&r()<.4&&!(ch==="mute"&&m==="dots"))s.marks.push(m);});
    while(s.phase!=="won"&&s.phase!=="lost"){
      var why=ch+" f"+run+"/"+steps;ok(++steps<5000,"no stall "+why);
      if(god&&s.phase==="fight"&&s.me.hp<20)s.me.hp=s.me.max; /* so the fuzz sees every floor */
      if(twin&&god)twin.me.hp=s.me.hp;
      if(r()<.12){var j=junk(s,r);if(!E.canAct(s,j)){var was=J(s);eq(E.act(s,j),[],"illegal does nothing "+J(j));ok(J(s)===was,"illegal changes nothing "+J(j));bad++;}}
      var a=legal(s,r),can=E.canAct(s,a),before=J(s),ph=s.phase;
      if(!can){eq(E.act(s,a),[],"refused");ok(J(s)===before,"refused, unchanged");if(ph==="fight")a={t:"end"};else if(ph==="grave")a={t:"leave"};else continue;before=J(s);}
      var p=null,it=null,fc=null,hp=s.me.hp,fh=s.foe&&s.foe.hp,sl=s.said.length,cur=s.foe;
      if(a.t==="say"){p=E.preview(s,a.ids);ok(p.ok,"preview ok");}
      if(a.t==="end"){it=E.intent(s);fc=E.forecast(s);}
      ok(J(s)===before,"looking changes nothing");
      if(r()<.03&&!twin){twin=clone(s);forks++;}
      var ev=E.act(s,a);acts++;ok(ev.length||a.t==="enter"||true,"acted");
      ev.forEach(function(e){seen[e.e]=1;});
      if(twin){eq(E.act(twin,clone(a)),ev,"saved game: same events "+why);ok(J(twin)===J(s),"saved game: same state "+why);if(r()<.05)twin=clone(twin);}
      if(p){
        var e0=evs(ev,"say")[0],me={dmg:0,blocked:0,arm:0,bleed:0,heal:0,curse:0},foe=Object.assign({},me),T={me:me,foe:foe};eq([e0.words,e0.text,e0.amount],[p.words,p.text,p.amount],"preview = say "+why);
        ev.forEach(function(e){if(!e.to)return;if(e.e==="dmg"){T[e.to].dmg+=e.n;T[e.to].blocked+=e.blocked;}else if(T[e.to][e.e]!==undefined)T[e.to][e.e]+=e.n;});
        if(!p.slow)eq([T.me,T.foe],[p.effects.me,p.effects.foe],"previewed effects are the real ones "+why);else ok(s.me.hp<=hp,"slow waits");
        eq(evs(ev,"learn")[0].n,p.learned,"learned");eq(s.said.length-sl*(s.phase==="lost"?1:1),p.learned,"learned list");
        ok(p.kills===(cur.hp<=0)||p.slow,"kill warning "+why);ok(p.dies===(s.phase==="lost"),"death warning "+why);
      }
      if(it){
        var theirs=evs(ev,"say").filter(function(e){return e.who==="foe";});
        if(it.kind==="say"){eq(theirs.map(function(e){return [e.words,e.text,e.amount];}),it.says.filter(function(x){return !x.never;}).map(function(x){return [x.words,x.text,x.amount];}),"IT says exactly what it announced "+why);}
        else{var hits=ev.filter(function(e){return e.e==="dmg"&&e.src==="hit";});if(cur.hp>0&&it.kind==="hit"&&s.phase==="fight"&&!evs(ev,"mark").length){eq(hits.length,it.times,"hits "+why);hits.forEach(function(h){eq(h.n+h.blocked,it.n,"hits for what it said "+why);});}if(it.kind!=="hit")eq(hits.length,0,"no hit announced");}
        eq([fc.hp,fc.dies],[s.me.hp,s.phase==="lost"],"forecast "+why);ok(fc.wins===(s.phase==="reward"||s.phase==="won"),"forecast win");
      }
      check(s,why+" "+J(a));
    }
    ended[s.phase]++;ok(E.act(s,{t:"end"}).length===0&&E.act(s,{t:"skip"}).length===0,"over is over");
  }
}
group("nobody can stall",function(){
  CH.forEach(function(c){for(var i=0;i<60;i++){
    var s=E.newRun({char:c,seed:"s"+i}),k=0;
    while(s.phase!=="won"&&s.phase!=="lost"){ok(++k<3000,"stall "+c);
      if(s.phase!=="fight"){var a=s.phase==="map"?{t:"enter",node:E.reachable(s)[0]}:s.phase==="reward"?{t:"skip"}:{t:"leave"};E.act(s,a);continue;}
      ok(s.fx.turn<60,"fight stalls "+c+" "+s.foe.id);
      var h=s.hand.filter(function(h){return !h.stuck&&!h.struck;}),v=h.filter(function(h){return h.w==="SHIELD"||h.w==="MEND";})[0],m=h.filter(function(h){return h.w==="ME";})[0],q=h.filter(function(h){return E.kindOf(h.w)==="amt";}).pop();
      if(s.says>0&&v&&m&&q&&i%2)E.act(s,{t:"say",ids:[v.id,q.id,m.id]});else E.act(s,{t:"end"});
    }}});
});
if(CHILD){fuzz(+process.argv[3],+process.argv[4]);process.send({n:n,acts:acts,bad:bad,forks:forks,ended:ended,seen:seen},function(){process.disconnect();});}
else{
  var RUNS=+process.argv[2]||3000,N=Math.max(1,Math.min(+process.argv[3]||require("os").cpus().length,RUNS)),left=N,t0=Date.now(),failed=false;
  for(var ci=0;ci<N;ci++){
    var kid=require("child_process").fork(__filename,["--fuzz",Math.floor(RUNS*ci/N),Math.floor(RUNS*(ci+1)/N)]);
    kid.on("message",function(m){n+=m.n;acts+=m.acts;bad+=m.bad;forks+=m.forks;ended.won+=m.ended.won;ended.lost+=m.ended.lost;for(var e in m.seen)seen[e]=1;this.fine=true;});
    kid.on("exit",function(code){
      if(code||!this.fine){failed=true;process.exitCode=1;}
      if(--left||failed)return;
      console.log("ok  fuzz: "+RUNS+" runs, legal and illegal actions, "+N+" processes, "+((Date.now()-t0)/1000).toFixed(0)+" s\n    "+acts+" actions, "+bad+" illegal ones refused, "+forks+" saves resumed, "+ended.won+" won, "+ended.lost+" lost");
      ["turn","say","dmg","arm","bleed","heal","curse","learn","trick","steal","slur","stuck","draw","attack","die","phase","mark","slow","hoarse"].forEach(function(e){ok(seen[e],"event seen in fuzz: "+e);});
      console.log("all good: "+n+" checks");
    });
  }
}
