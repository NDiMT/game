/* ENGINE: the rules of SENTENCE. No DOM, no clock, no Math.random: the same state and action always give the same result.

   STATE (plain JSON)
   phase "map|fight|reward|well|grave|booth|won|lost", floor 0..2
   map   {rows:[[{type:"fight|hard|word|well|grave|booth|it",links:[index in next row],done,foe}]], row (-1 = not entered yet), col}
   me    {hp,max,arm,bleed,curse}
   foe   null | {id,name,trick,hard,isIt,hp,max,arm,bleed,curse,turn,note}   note = short live line about its trick ("" if none)
   says / swallows   how many are LEFT this turn
   hand  [{id,w,stuck?,struck?,was?}]   stuck/struck words cannot be placed; was = the word before the drunk slurred it
   said  [{words}]   what IT has learned this floor (the booth's unsay index points here); past = what it keeps from earlier floors
   reward {words:[tokens],marks:[ids],from:"fight|hard|it|word"}   the word and the mark are separate picks; "skip" leaves the rest, "skipWord" only the word
   left  burials / confessions still allowed in this grave / booth ("leave" ends the visit)
   HELPERS beyond the contract
   Engine.reachable(s) -> node indexes that "enter" accepts     Engine.handSize(s)     Engine.kindOf(token)
   Engine.back(s,tokens) -> {text,effects,threat,gift,open} what a sentence does from ITS mouth; threat < 0 = gift = it helps you;
   open = the number is not known yet (MY WOUNDS, THEIR ARMOUR): show text, not a tally of effects
   Engine.preview adds: when,met (the IF word and whether it doubles now), loud (+3 or 0), markAdds [{id,n}], bleedHalf, gift
   Engine.forecast(s) -> {hp,lost,dies,wins} what ending the turn right now leads to (foe turn and your next turn start) */
(function(root,factory){
  var E=factory();
  if(typeof module==="object"&&module.exports)module.exports=E;else root.Engine=E;
})(typeof window!=="undefined"?window:this,function(){
"use strict";

/* ===================== every number lives here ===================== */
var TUNE={
  life:{orator:70,liar:60,drunk:62,mute:78},
  hand:7,drunkHand:9,says:2,swallows:1,
  loud:3,orator:1,mute:2,
  bang:2,amp:2,quote:3,
  woundsPer:5,woundsMin:2,woundsMax:10,armourMax:12,itBreath:4,
  bleedDiv:2,drainDiv:2,
  hardLife:1.35,hardDmg:1.2,
  patience:6,impatience:3,          /* foes hit harder from this turn on, so nobody can farm healing */
  shrug:4,houndMe:2,feeFrom:3,echoMin:6,echoCap:22,echoStart:12,
  foes:{
    slime:  {life:32,pat:[["hit",7],["hit",9],["block",6]]},
    bats:   {life:30,pat:[["hit",3],["hit",5],["hit",4]],times:2},
    imp:    {life:31,pat:[["hit",7],["block",5],["hit",10]]},
    boulder:{life:44,pat:[["block",12],["hit",18]]},
    watcher:{life:47,pat:[["hit",11],["curse",7],["hit",15]]},
    hound:  {life:46,pat:[["hit",10],["hit",12],["howl",3]]},
    censor: {life:62,pat:[["hit",14],["block",12],["hit",18]]},
    clerk:  {life:60,pat:[["hit",13],["curse",7],["hit",17]]},
    parrot: {life:60,pat:[["echo",0]]}
  },
  it:{life:[40,97,145],perSaid:.7,perSaidMax:16,says:2,min:6,hoarseFrom:6,hoarse:3},
  heal:{well:.35,floor:.6},grow:4,
  bury:2,unsay:4,minVocab:14,
  offer:3,wordRoom:4,hardMarks:2,itMarks:3,maxMarks:6,
  rarity:[[10,5,2],[8,7,4],[6,8,7]] /* weight of rarity 1,2,3 on each floor */
};

/* ===================== words ===================== */
var WORDS={};
function word(w,kind,rarity,text,letter){WORDS[w]={w:w,kind:kind,letter:letter||w.charAt(0),text:text,rarity:rarity};}
word("STRIKE","verb",1,"Hurt. The honest verb.");
word("SHIELD","verb",1,"Armour, until its owner's next turn.");
word("BLEED","verb",2,"Bleeds half the number, a bit less each turn.");
word("MEND","verb",3,"Give life back.");
word("DRAIN","verb",3,"Hurt, and drink half of what lands.");
word("CURSE","verb",2,"Weakens the next thing they do.");
word("AND","and",2,"Lets a second verb into the sentence.");
var NUM=["ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE"];
["Barely worth the breath.","Small. Ask what it rhymes with first.","Enough to be noticed.","Four. Nobody argues with four.",
 "A handful.","The number after five. Bites harder.","Lucky, for one of you.","Nearly too much.","As big as numbers get in here."
].forEach(function(t,i){word(NUM[i],"amt",i===8?3:i>5||i===0?2:1,t);});
WORDS.TWO.text="Small, but it starts like THEM.";
word("MY WOUNDS","amt",3,"One for every 5 life you are missing, 2 to 10.","W");
word("THEIR ARMOUR","amt",2,"As much as the armour they wear, up to 12.","A");
word("MY BREATH","amt",3,"One for every word still in your hand.","B");
word("ME","whom",1,"You. Careful.");
word("THEM","whom",1,"The other one.");
word("BOTH","whom",2,"Everybody in the room.");
word("TWICE","how",3,"The number, times 2.");
word("DEEPLY","how",2,"Goes straight through armour.");
word("QUIETLY","how",2,"IT never hears this one.");
word("LOUDLY","how",2,"+3, but IT learns it two times over.");
word("SLOWLY","how",2,"Lands at the start of your next turn, times 2.");
word("IF HURT","when",2,"Times 2 at half life or less.","H");
word("IF ARMOURED","when",2,"Times 2 while you wear armour.","A");
word("IF BLEEDING","when",2,"Times 2 if the other one is bleeding.","B");
word("IF SECOND","when",2,"Times 2 as the second thing you say.","S");
var KINDS={};Object.keys(WORDS).forEach(function(w){(KINDS[WORDS[w].kind]=KINDS[WORDS[w].kind]||[]).push(w);});
function K(w){return WORDS[w].kind;}
var MUST=["verb","amt","whom"];

/* ===================== speakers ===================== */
function list(s){return s.split(",").map(function(w){return w.trim();});}
var CHARS={
  orator:{id:"orator",name:"THE ORATOR",line:"Says it plainly.",rule:"Words that start alike push twice as hard.",
    lead:list("STRIKE,SIX,THEM,SHIELD,SEVEN,ME,THREE"),
    words:list("STRIKE,STRIKE,SHIELD,SHIELD,MEND,BLEED,BLEED,CURSE,TWO,THREE,THREE,FOUR,FOUR,FIVE,SIX,SEVEN,THEM,THEM,THEM,THEM,ME,ME,ME,LOUDLY,IF SECOND,AND")},
  liar:{id:"liar",name:"THE LIAR",line:"Every word of it is true.",rule:"Your IF words double when they are FALSE.",
    lead:list("STRIKE,SIX,THEM,IF ARMOURED,SHIELD,ME,FIVE"),
    words:list("STRIKE,STRIKE,BLEED,DRAIN,SHIELD,SHIELD,SHIELD,MEND,THREE,FOUR,FOUR,FIVE,FIVE,SIX,SIX,THEM,THEM,THEM,ME,ME,ME,SLOWLY,IF ARMOURED,IF HURT,IF BLEEDING")},
  drunk:{id:"drunk",name:"THE DRUNK",line:"Meant to say something else.",rule:"Hand of 9. Each turn one word slurs into another.",
    lead:list("STRIKE,SIX,THEM,BLEED,BOTH,SHIELD,ME,FOUR,TWO"),
    words:list("STRIKE,STRIKE,SHIELD,SHIELD,SHIELD,BLEED,BLEED,MEND,TWO,THREE,FOUR,FOUR,FIVE,FIVE,SIX,SIX,THEM,THEM,THEM,ME,ME,BOTH,SLOWLY,TWICE,IF BLEEDING,AND")},
  mute:{id:"mute",name:"THE MUTE",line:"...",rule:"One sentence a turn. It counts double.",
    lead:list("STRIKE,SIX,THEM,SHIELD,ME,DRAIN,FIVE"),
    words:list("STRIKE,STRIKE,BLEED,SHIELD,SHIELD,SHIELD,DRAIN,CURSE,MEND,FOUR,FOUR,FIVE,FIVE,SIX,SIX,SEVEN,THEM,THEM,THEM,ME,ME,ME,LOUDLY,IF HURT,QUIETLY,AND")}
};
Object.keys(CHARS).forEach(function(c){Object.defineProperty(CHARS[c],"life",{enumerable:true,get:function(){return TUNE.life[c];}});});

/* ===================== marks ===================== */
var MARKS={};
[["bang","!","EXCLAMATION","The first thing you say each turn gets +2."],
 ["query","?","QUESTION","Every offer of words has one more word."],
 ["comma",",","COMMA","Hold one more word."],
 ["dots","\u2026","ELLIPSIS","Say one thing. Next turn's first is times 2."],
 ["paren","( )","ASIDE","IT never learns the first sentence of a fight."],
 ["amp","&","AMPERSAND","Gain an AND. Sentences with AND get +2."],
 ["star","*","FOOTNOTE","The first time you die, you don't. It burns up."],
 ["semi",";","SEMICOLON","Your armour halves instead of falling off."],
 ["quote","\u201C \u201D","QUOTATION","Repeat your last verb for +3."],
 ["hash","#","HASH","Your number words count one higher."]
].forEach(function(m){MARKS[m[0]]={id:m[0],glyph:m[1],name:m[2],text:m[3]};});

/* ===================== foes ===================== */
var FOES={};
function foe(id,name,floor,trick,hello,bye){FOES[id]={id:id,name:name,floor:floor,trick:trick,hello:hello,bye:bye};}
foe("slime","SLIME",0,"STICKY. Glues one of your words each turn.","It has been licking the dictionary.","It lets go of the word.");
foe("bats","BATS",0,"ECHO. Two hits. A curse weakens both.","They heard you. They heard you.","Gone. Gone.");
foe("imp","IMP",0,"POCKETS. A hit that lands steals a word.","It is already holding one of yours.","Its pockets were full of you.");
foe("boulder","BOULDER",1,"SHRUGS. Anything under 4 does nothing to it.","It has heard worse.","It took that one personally.");
foe("watcher","WATCHER",1,"READS YOU. Same verb twice a turn does half.","It read ahead.","It did not see that coming.");
foe("hound","HOUND",1,"SMELLS PRIDE. +2 to its hit when you say ME.","It only wants to hear you say me.","Good dog.");
foe("censor","CENSOR",2,"BLACKS OUT words. It says which a turn ahead.","Parts of you are not suitable.","Approved.");
foe("clerk","CLERK",2,"CHARGES 1 life for each word past the third.","He bills by the word.","Account closed.");
foe("parrot","PARROT",2,"REPEATS. Hits for the last number you reached.","Go on. Say something big.","It had nothing of its own to say.");
["it1","it2","it3"].forEach(function(id,i){foe(id,"IT",i,"Says what you said.",
  ["You talked. IT listened.","IT has been practising you.","IT knows how this sentence ends."][i],
  ["IT runs out of your words.","IT forgets how you sound.","Nobody left to repeat you."][i]);});
var IT_NAME={STRIKE:"THE STRIKER",SHIELD:"THE WALL",BLEED:"THE BLEEDER",MEND:"THE MENDER",DRAIN:"THE DRAIN",CURSE:"THE CURSE"};
/* what IT falls back on when you have said too little */
var PLAIN=[
  [["STRIKE","THEM","FIVE"],["STRIKE","THEM","SIX"],["SHIELD","ME","FIVE"],["STRIKE","THEM","FOUR"],["CURSE","THEM","FOUR"],["STRIKE","THEM","SEVEN"]],
  [["STRIKE","THEM","SEVEN"],["LOUDLY","STRIKE","THEM","FIVE"],["SHIELD","ME","SEVEN"],["STRIKE","THEM","EIGHT"],["BLEED","THEM","SIX"],["STRIKE","THEM","SIX","IF SECOND"]],
  [["LOUDLY","STRIKE","THEM","SEVEN"],["DRAIN","THEM","EIGHT"],["STRIKE","AND","SHIELD","BOTH","SIX"],["STRIKE","THEM","SEVEN","IF SECOND"],["BLEED","THEM","NINE"],["STRIKE","THEM","NINE"]]
];

/* ===================== chance ===================== */
function rnd(s){s.rng=(s.rng+0x6D2B79F5)|0;var t=Math.imul(s.rng^(s.rng>>>15),1|s.rng);t=(t+Math.imul(t^(t>>>7),61|t))^t;return ((t^(t>>>14))>>>0)/4294967296;}
function ri(s,n){return Math.floor(rnd(s)*n);}
function pick(s,a){return a[ri(s,a.length)];}
function shuffle(s,a){for(var i=a.length-1;i>0;i--){var j=ri(s,i+1),t=a[i];a[i]=a[j];a[j]=t;}return a;}
function weighted(s,a,f){var sum=0,i,r;for(i=0;i<a.length;i++)sum+=f(a[i]);r=rnd(s)*sum;for(i=0;i<a.length;i++){r-=f(a[i]);if(r<0)return a[i];}return a[a.length-1];}
function hashSeed(v){v=String(v);var h=2166136261;for(var i=0;i<v.length;i++)h=Math.imul(h^v.charCodeAt(i),16777619);return h|0;}
function clamp(v,a,b){return v<a?a:v>b?b:v;}
function has(s,m){return s.marks.indexOf(m)>=0;}
function join(words){return words.join(" ");}

/* a scratch copy that shares nothing the rules write to; previews and forecasts run the real rules on it */
function copy(o){var r={};for(var k in o)r[k]=Array.isArray(o[k])?o[k].slice():o[k];return r;}
function box(s){
  var b=copy(s);b.me=copy(s.me);b.foe=s.foe?copy(s.foe):null;b.fx=copy(s.fx);b.stats=copy(s.stats);
  b.hand=s.hand.map(copy);return b;
}

/* ===================== the one sentence function ===================== */
/* reads a sentence from the speaker's side. Works on unfinished sentences too (missing number = 0) */
function calc(s,who,words){
  var me=who==="me",sp=s[who],ot=s[me?"foe":"me"],fx=s.fx,r={verbs:[],how:"",amt:"",whom:"",when:"",and:false,base:0,letters:[],mults:[],marks:[],adds:[],met:false,loud:0,plus:0};
  words.forEach(function(w){var k=K(w);if(k==="verb")r.verbs.push(w);else if(k==="and")r.and=true;else r[k]=w;});
  var a=r.amt,n=NUM.indexOf(a)+1;
  if(n){if(me&&has(s,"hash")){n++;r.marks.push("hash");r.adds.push({id:"hash",n:1});}}
  else if(a==="MY WOUNDS")n=clamp(Math.floor((sp.max-sp.hp)/TUNE.woundsPer),TUNE.woundsMin,TUNE.woundsMax);
  else if(a==="THEIR ARMOUR")n=Math.min(ot.arm,TUNE.armourMax);
  else if(a==="MY BREATH")n=me?Math.max(1,s.hand.length-words.length):TUNE.itBreath;
  r.base=n;
  var seen={},order=[];
  words.forEach(function(w){if(K(w)==="and")return;var l=WORDS[w].letter;if(!seen[l]){seen[l]=0;order.push(l);}seen[l]++;});
  order.forEach(function(l){var k=seen[l];if(k>1){r.letters.push({l:l,k:k});r.plus+=k+(me&&s.char==="orator"?k*TUNE.orator:0);}});
  if(r.how==="LOUDLY"){r.loud=TUNE.loud;r.plus+=r.loud;}
  function add(id,n){r.plus+=n;r.marks.push(id);r.adds.push({id:id,n:n});}
  var spoken=me?fx.spoken:fx.itSpoken;
  if(me){
    if(has(s,"bang")&&!spoken)add("bang",TUNE.bang);
    if(has(s,"amp")&&r.and)add("amp",TUNE.amp);
    if(has(s,"quote")&&r.verbs.some(function(v){return fx.last.indexOf(v)>=0;}))add("quote",TUNE.quote);
  }
  var m=1;
  function times(k,label){m*=k;r.mults.push(label+" x"+k);}
  if(r.how==="TWICE")times(2,"TWICE");
  if(r.how==="SLOWLY")times(2,"SLOWLY");
  if(r.when){
    var t=r.when==="IF HURT"?sp.hp*2<=sp.max:r.when==="IF ARMOURED"?sp.arm>0:r.when==="IF BLEEDING"?ot.bleed>0:spoken===1;
    if(s.force!==undefined)t=s.force;
    if(me&&s.char==="liar")t=!t;
    r.met=t;if(t)times(2,r.when);
  }
  if(me&&s.char==="mute")times(TUNE.mute,"MUTE");
  if(me&&!spoken&&fx.dots){times(2,"\u2026");r.marks.push("dots");}
  var full=a?(r.base+r.plus)*m:0;
  r.cursed=a?Math.min(full,sp.curse):0;
  r.amount=full-r.cursed;
  /* per verb, because the watcher halves only the verb it has already read */
  var used=me&&s.foe&&s.foe.id==="watcher"?fx.verbs.slice():null;
  r.ns=r.verbs.map(function(v){
    if(!used)return r.amount;
    var again=used.indexOf(v)>=0;used.push(v);if(again)r.half=true;
    return again?Math.floor(r.amount/2):r.amount;
  });
  if(r.half)r.amount=Math.max.apply(null,r.ns);
  return r;
}
function side(){return {dmg:0,blocked:0,arm:0,bleed:0,heal:0,curse:0};}
function hurt(s,to,n,deep,src,ev){
  var t=s[to],blocked=deep?0:Math.min(t.arm,n),n2=n-blocked,before=t.hp,saved=false;
  t.arm-=blocked;t.hp=Math.max(0,t.hp-n2);
  if(to==="me"&&t.hp<=0&&(has(s,"star")||s.fx.saved)){
    t.hp=1;if(!s.fx.saved){saved=true;s.fx.saved=true;s.marks.splice(s.marks.indexOf("star"),1);s.burnt.push("star");}
  }
  var landed=before-t.hp;
  ev.push({e:"dmg",to:to,n:landed,blocked:blocked,src:src,hp:t.hp,arm:t.arm});
  if(saved)ev.push({e:"mark",id:"star",burn:true});
  return {landed:landed,blocked:blocked};
}
/* put a finished reading into the world; returns what actually changed */
function land(s,who,r,ev){
  var ot=who==="me"?"foe":"me",fxs={me:side(),foe:side()},to=r.whom==="ME"?[who]:r.whom==="THEM"?[ot]:[ot,who];
  r.verbs.forEach(function(v,i){
    var n=r.ns[i],drunkUp=0;
    to.forEach(function(k){
      var t=s[k],f=fxs[k],h;
      if(t.hp<=0||s[who].hp<=0&&k===who)return;
      if(k==="foe"&&s.foe.id==="boulder"&&who==="me"&&n<TUNE.shrug){ev.push({e:"trick",text:"It shrugs."});fxs.shrug=true;return;}
      if(n<=0)return;
      if(v==="STRIKE"||v==="DRAIN"){h=hurt(s,k,n,r.how==="DEEPLY","say",ev);f.dmg+=h.landed;f.blocked+=h.blocked;drunkUp+=h.landed;}
      else if(v==="SHIELD"){t.arm+=n;f.arm+=n;ev.push({e:"arm",to:k,n:n,arm:t.arm});}
      else if(v==="BLEED"){h=Math.ceil(n/TUNE.bleedDiv);t.bleed+=h;f.bleed+=h;ev.push({e:"bleed",to:k,n:h,bleed:t.bleed});}
      else if(v==="MEND"){h=heal(s,k,n,ev);f.heal+=h;if(!h)fxs.full=true;}
      else if(v==="CURSE"){t.curse+=n;f.curse+=n;ev.push({e:"curse",to:k,n:n,curse:t.curse});}
    });
    if(v==="DRAIN"&&drunkUp>=TUNE.drainDiv&&s[who].hp>0)fxs[who].heal+=heal(s,who,Math.floor(drunkUp/TUNE.drainDiv),ev);
  });
  return fxs;
}
function heal(s,k,n,ev){var t=s[k],g=Math.min(n,t.max-t.hp);t.hp+=g;ev.push({e:"heal",to:k,n:g,hp:t.hp});return g;}
/* "It hurts them 8 and shields you 5." from the player's chair, whoever is talking */
function describe(fxs,who,later,bare){
  function N(n){return bare?"":" "+n;}
  var a=[],o=who==="me"?{foe:"them",me:"you"}:{foe:"itself",me:"you"},ks=who==="me"?["foe","me"]:["me","foe"];
  /* one clause per effect; when both sides get the same, say it one time */
  [["hurts","dmg"],["armour","blocked"],["bleeds","bleed"],["weakens","curse"],["shields","arm"],["heals","heal"]].forEach(function(q){
    var k=q[1],x=fxs[ks[0]][k],y=fxs[ks[1]][k];
    if(x&&x===y&&k!=="blocked"){a.push(q[0]+" you both"+N(x));return;}
    ks.forEach(function(s){
      var n=fxs[s][k];if(!n)return;
      a.push(k==="blocked"?"hits "+(s==="me"?"your":who==="me"?"their":"its own")+" armour for "+n:q[0]+" "+o[s]+N(n));
    });
  });
  if(!a.length)return later?(fxs.shrug?"Next turn it shrugs.":fxs.full?"Nothing to mend next turn, so far.":"Next turn it does nothing."):fxs.shrug?"It shrugs.":fxs.full?"Nothing to mend.":"It does nothing.";
  var tail=a.length>1?a.slice(0,-1).join(", ")+" and "+a[a.length-1]:a[0];
  return (later?"Next turn it ":"It ")+tail+".";
}
/* the world a SLOWLY sentence will land in if nothing else is said: armour gone, and for you, whatever the foe has announced */
function slowBox(s,who,r,len){
  var b=box(s);b.slow=[];b[who].curse=0;b.fx.saved=false;
  if(who==="me"){
    if(s.foe.id==="clerk")b.me.hp=Math.max(1,b.me.hp-Math.max(0,len-TUNE.feeFrom));
    var c=box(b);c.fx.echo=r.amount;if(r.whom==="ME")c.fx.aimed++;
    if(foeTurn(c,[])&&c.phase==="fight")b=c;else b.foe.arm=0;
    b.me.arm=has(b,"semi")?Math.floor(b.me.arm/2):0;
  }else b.me.arm=b.foe.arm=0;
  return b;
}
/* one side says one sentence. The player, IT, and every preview come through here. */
function speak(s,who,words,ev){
  var r=calc(s,who,words),sayEv={e:"say",who:who,words:words.slice(),text:"",amount:r.amount},fxs;
  ev.push(sayEv);
  s[who].curse=0;
  r.marks.forEach(function(m){ev.push({e:"mark",id:m});});
  if(r.how==="SLOWLY"){
    fxs=land(slowBox(s,who,r,words.length),who,r,[]);
    s.slow.push({who:who,words:words.slice(),verbs:r.verbs,ns:r.ns,whom:r.whom,how:r.how,amount:r.amount});
    sayEv.text=describe(fxs,who,true);sayEv.slow=true;
    ev.push({e:"slow",text:who==="me"?"Not yet.":"Not yet, it says.",who:who});
  }else{
    fxs=land(s,who,r,ev);sayEv.text=describe(fxs,who);
  }
  if(who==="me"&&s.foe.id==="clerk"&&s.foe.hp>0&&s.me.hp>0&&words.length>TUNE.feeFrom){
    var fee=words.length-TUNE.feeFrom,h;
    ev.push({e:"trick",text:"That will be "+fee+"."});h=hurt(s,"me",fee,true,"fee",ev);fxs.me.dmg+=h.landed;fxs.fee=fee;
    sayEv.text+=" The clerk takes "+fee+".";
  }
  r.effects=fxs;r.text=sayEv.text;
  return r;
}

/* ---- what a sentence is worth in ITS mouth ---- */
function calmIt(s,force){
  var L=TUNE.it.life[s.floor],b={char:"",marks:[],hand:[],slow:[],force:force,fx:{spoken:0,itSpoken:0,verbs:[],last:[]},
    me:{hp:s.me.max,max:s.me.max,arm:0,bleed:0,curse:0},foe:{id:"it",hp:L,max:L,arm:0,bleed:0,curse:0,isIt:true}};
  return b;
}
function backOf(s,words,quiet){
  var b=calmIt(s,false),r=calc(b,"foe",words),whom=r.whom,you=whom!=="ME",self=whom!=="THEM",f={me:side(),foe:side()};
  /* on paper: no armour in the way, nothing already missing, so a heal shows its full number */
  r.verbs.forEach(function(v){
    var n=r.amount,key={STRIKE:"dmg",DRAIN:"dmg",SHIELD:"arm",BLEED:"bleed",MEND:"heal",CURSE:"curse"}[v];
    if(v==="BLEED")n=Math.ceil(n/TUNE.bleedDiv);
    if(you)f.me[key]+=n;if(self)f.foe[key]+=n;
    if(v==="DRAIN")f.foe.heal+=Math.floor(n*((you?1:0)+(self?1:0))/TUNE.drainDiv);
  });
  var slow=r.how==="SLOWLY",open=r.amt==="MY WOUNDS"||r.amt==="THEIR ARMOUR",text,v=threat(s,words);
  if(r.amt==="THEIR ARMOUR"){ /* on paper you wear none, so the plain number would say "nothing" about a sentence that can be big */
    var bl=r.verbs.length===1&&r.verbs[0]==="BLEED",g=["half ","","twice ","four times "][r.mults.length+(bl?0:1)]; /* BLEED counts half */
    ["me","foe"].forEach(function(k){var on=k==="me"?you:self;r.verbs.forEach(function(w){if(on)f[k][{STRIKE:"dmg",DRAIN:"dmg",SHIELD:"arm",BLEED:"bleed",MEND:"heal",CURSE:"curse"}[w]]=Math.max(1,r.amount);});});
    text=describe(f,"foe",slow,true).slice(0,-1)+(g?", "+g+"your armour":", as much as your armour")+(r.plus?" and more":"");
  }else text=describe(f,"foe",slow).slice(0,-1);
  if(r.amt==="MY WOUNDS")text+=", more as IT loses life";
  if(r.when)text+=", double if "+{"IF HURT":"IT is hurt","IF ARMOURED":"IT has armour","IF BLEEDING":"you are bleeding","IF SECOND":"IT says it second"}[r.when];
  text+=".";
  if(quiet)text="IT won't hear this.";
  return {text:text,effects:f,threat:v,gift:v<0,open:open};
}
/* rough damage-equivalent of a sentence when IT says it. Negative: it does you a favour. */
function threat(s,words){
  var b=calmIt(s,false),lo=calc(b,"foe",words),n=lo.amount,p={"IF HURT":.45,"IF ARMOURED":.25,"IF BLEEDING":.35,"IF SECOND":.5}[lo.when];
  if(p)n*=1+p;
  if(lo.amt==="MY WOUNDS")n+=3;if(lo.amt==="THEIR ARMOUR")n+=4;
  var v=0;
  lo.verbs.forEach(function(k){
    var st=n/TUNE.bleedDiv,on=k==="STRIKE"?n:k==="DRAIN"?n*1.4:k==="BLEED"?Math.min(st*(st+1)/2,st*4)*.9:k==="CURSE"?n*.6:k==="SHIELD"?-n*.75:-n*.85;
    var me=k==="DRAIN"?-n*.5:-on;
    if(lo.whom!=="ME")v+=on;
    if(lo.whom!=="THEM")v+=me;
  });
  return Math.round(v*10)/10;
}

/* ===================== the hand ===================== */
function handSize(s){return (s.char==="drunk"?TUNE.drunkHand:TUNE.hand)+(has(s,"comma")?1:0);}
function usable(h){return !h.stuck&&!h.struck;}
function blacked(s,w){var f=s.foe,k=f&&f.strike;return !!k&&(k.t==="kind"?K(w)===k.v:WORDS[w].letter===k.v&&K(w)!=="and");}
function mark1(s,h){if(blacked(s,h.w))h.struck=true;else delete h.struck;}
function refill(s,got){
  var size=handSize(s);
  while(s.hand.length<size){
    if(!s.draw.length){if(!s.disc.length)break;s.draw=shuffle(s,s.disc);s.disc=[];}
    var h=s.draw.pop();delete h.stuck;delete h.struck;mark1(s,h);s.hand.push(h);got.push(h.id);
  }
}
/* the hand can always say something, and always something that hurts the other one */
function reaches(w){return w==="THEM"||w==="BOTH";}
function hurts(w){return w==="STRIKE"||w==="DRAIN"||w==="BLEED";}
var NEED=[hurts,function(w){return K(w)==="amt";},reaches];
function guarantee(s,got){
  NEED.forEach(function(fits,ni){
    function met(f,skip){return s.hand.some(function(h){return h!==skip&&usable(h)&&f(h.w);});}
    if(met(fits))return;
    var pile=null,at=-1;
    function find(inked){[s.draw,s.disc].forEach(function(p){for(var i=p.length-1;i>=0&&!pile;i--)if(fits(p[i].w)&&(inked||!blacked(s,p[i].w))){pile=p;at=i;}});}
    find(false);
    if(!pile){ /* nothing left to swap in: the ink missed one, rather than leave you with nothing to say */
      for(var m=0;m<s.hand.length;m++)if(s.hand[m].struck&&!s.hand[m].stuck&&fits(s.hand[m].w)){delete s.hand[m].struck;return;}
      find(true);if(!pile)return;
    }
    var n={},same={},best=-1,bs=-1,kind=["verb","amt","whom"][ni];
    s.hand.forEach(function(h){if(usable(h)){n[K(h.w)]=(n[K(h.w)]||0)+1;same[h.w]=(same[h.w]||0)+1;}});
    s.hand.forEach(function(h,i){
      if(h.stuck)return;var q=K(h.w),v;
      if(h.struck)v=got.indexOf(h.id)>=0?85:45;
      else if(NEED.some(function(f,j){return j!==ni&&f(h.w)&&!met(f,h);}))return;                 /* it is the only one of its sort */
      else v=(q===kind&&same[h.w]>1?25:MUST.indexOf(q)>=0&&n[q]>2?20:q===kind?14:MUST.indexOf(q)>=0&&n[q]>1?12:8)+(got.indexOf(h.id)>=0?40:0); /* rather a word you have not seen yet than one you kept */
      if(v>bs){bs=v;best=i;}
    });
    var w=pile[at];
    if(best<0){pile.splice(at,1);s.hand.push(w);}
    else{var spare=s.hand[best];delete spare.struck;pile[at]=spare;s.hand[best]=w;var g=got.indexOf(spare.id);if(g>=0)got.splice(g,1);}
    delete w.stuck;delete w.struck;got.push(w.id);
  });
}
/* would every need still have a word somewhere, now and after the next blackout? */
function canReach(s){
  var all=s.hand.concat(s.draw,s.disc),f=s.foe;
  return [f.strike,f.announce].every(function(k){var t={foe:{strike:k}};return NEED.every(function(q){return all.filter(function(h){return !h.stuck&&q(h.w)&&!blacked(t,h.w);}).length>1;});});
}

/* ===================== fights ===================== */
function setPhase(s,p,ev){s.phase=p;ev.push({e:"phase",phase:p});}
function foeStep(s){var f=s.foe,p=TUNE.foes[f.id].pat;return p[f.turn%p.length];}
/* the exact next action of an ordinary foe, as things stand now */
function plan(s){
  var f=s.foe,st=foeStep(s),k=st[0],n=st[1],times=TUNE.foes[f.id].times||1;
  if(k==="hit"||k==="echo"){
    if(k==="echo")n=clamp(s.fx.echo,TUNE.echoMin,TUNE.echoCap);
    if(f.hard&&k!=="echo")n=Math.round(n*TUNE.hardDmg);
    n+=f.rage+(f.id==="hound"?s.fx.aimed*TUNE.houndMe:0)+Math.max(0,f.turn+1-TUNE.patience)*TUNE.impatience;
    n=Math.max(0,n-f.curse);
    return {kind:"hit",label:(k==="echo"?"REPEATS ":"HITS FOR ")+n+(times>1?", TWICE":""),n:n,times:times};
  }
  if(f.hard)n=Math.round(n*TUNE.hardDmg);
  if(k==="block")return {kind:"block",label:"BRACES FOR "+n,n:n,times:1};
  if(k==="curse")return {kind:"special",label:"WEAKENS YOU BY "+n,n:n,times:1,does:"curse"};
  return {kind:"special",label:"HOWLS. HITS GROW BY "+n,n:n,times:1,does:"howl"};
}
function startFight(s,node,ev){
  var id=node.foe,F=FOES[id],isIt=node.type==="it",life,f;
  s.fx={turn:0,spoken:0,itSpoken:0,verbs:[],last:[],echo:TUNE.echoStart,aimed:0,dots:false,said:0,saved:false};
  s.slow=[];s.stolen=[];s.hand=[];s.disc=[];
  s.draw=shuffle(s,s.vocab.map(function(v){return {id:v.id,w:v.w};}));
  if(s.stats.rooms===1){ /* the first hand of a run is dealt, not drawn: it can already say something that rhymes */
    CHARS[s.char].lead.slice().reverse().forEach(function(w){
      for(var i=0;i<s.draw.length;i++)if(s.draw[i].w===w&&!s.draw[i].top){var h=s.draw.splice(i,1)[0];h.top=1;s.draw.push(h);break;}
    });
    s.draw.forEach(function(h){delete h.top;});
  }
  if(isIt){
    var deck=s.said.concat(s.floor===2?s.past:[]).map(function(x){return x.words;}),i=0,count={},top="STRIKE",learned=deck.length;
    while(deck.length<TUNE.it.min)deck.push(PLAIN[s.floor][i++]);
    deck.forEach(function(w){w.forEach(function(t){if(K(t)==="verb"){count[t]=(count[t]||0)+1;if(count[t]>(count[top]||0))top=t;}});});
    life=Math.round(TUNE.it.life[s.floor]+Math.min(TUNE.it.perSaidMax,learned*TUNE.it.perSaid));
    f={id:id,name:IT_NAME[top],trick:F.trick,isIt:true,hard:false,deck:deck,pile:[],queue:[]};
  }else{
    life=Math.round(TUNE.foes[id].life*(node.type==="hard"?TUNE.hardLife:1));
    f={id:id,name:F.name,trick:F.trick,isIt:false,hard:node.type==="hard",rage:0};
  }
  f.hp=f.max=life;f.arm=f.bleed=f.curse=f.turn=0;f.note="";
  s.foe=f;
  if(isIt)queueIt(s);
  if(id==="censor")f.announce=chooseStrike(s);
  setPhase(s,"fight",ev);
  startMe(s,ev);
}
function queueIt(s){
  var f=s.foe;f.queue=[];
  while(f.queue.length<TUNE.it.says){
    if(!f.pile.length)f.pile=shuffle(s,f.deck.map(function(_,i){return i;}));
    f.queue.push(f.deck[f.pile.pop()]);
  }
}
function chooseStrike(s){
  var opts=[],now=s.foe.announce,letters={};
  ["how","when","and"].forEach(function(k){if(s.vocab.some(function(v){return K(v.w)===k;}))opts.push({t:"kind",v:k});});
  s.vocab.forEach(function(v){if(K(v.w)!=="and")letters[WORDS[v.w].letter]=(letters[WORDS[v.w].letter]||0)+1;});
  Object.keys(letters).forEach(function(l){
    if(letters[l]>2&&NEED.every(function(f){return s.vocab.filter(function(v){return f(v.w)&&WORDS[v.w].letter!==l;}).length>1;}))opts.push({t:"letter",v:l});
  });
  opts=opts.filter(function(o){return !now||o.v!==now.v;});
  return opts.length?pick(s,opts):null;
}
function strikeText(k){return !k?"NOTHING":k.t==="letter"?"NO "+k.v+" WORDS":{how:"NO HOW WORDS",when:"NO IF WORDS",and:"NO AND"}[k.v];}
/* armour goes, slow sentences arrive, wounds bleed. Shared by both sides. false = the fight is over */
function openTurn(s,who,ev){
  var t=s[who],old=t.arm;
  ev.push({e:"turn",who:who});
  t.arm=who==="me"&&has(s,"semi")?Math.floor(old/2):0;
  if(old)ev.push({e:"fade",to:who,arm:t.arm});
  var due=s.slow.filter(function(x){return x.who===who;});
  s.slow=s.slow.filter(function(x){return x.who!==who;});
  for(var i=0;i<due.length;i++){
    var say={e:"slow",text:"",who:who,words:due[i].words,lands:true};ev.push(say);
    say.text=describe(land(s,who,due[i],ev),who);
    if(over(s,ev))return false;
  }
  if(t.bleed>0){
    hurt(s,who,t.bleed,true,"bleed",ev);t.bleed--;
    if(over(s,ev))return false;
  }
  return true;
}
function startMe(s,ev){
  var f=s.foe,got=[],fx=s.fx,h;
  fx.turn++;s.stats.turns++;
  fx.dots=has(s,"dots")&&fx.spoken===1;
  fx.spoken=0;fx.verbs=[];fx.aimed=0;
  s.says=s.char==="mute"?1:TUNE.says;s.swallows=TUNE.swallows;
  if(!openTurn(s,"me",ev))return;
  if(f.id==="censor"){
    f.strike=fx.turn>1?f.announce:null;if(fx.turn>1)f.announce=chooseStrike(s);
    if(f.strike)ev.push({e:"trick",text:f.strike.t==="letter"?"No words in "+f.strike.v+" this turn.":{how:"No HOW words this turn.",when:"No IF words this turn.",and:"No AND this turn."}[f.strike.v]});
  }
  s.hand.forEach(function(h){delete h.stuck;mark1(s,h);});
  refill(s,got);
  if(s.char==="drunk"){
    var can=s.hand.filter(function(h){return KINDS[K(h.w)].length>1;});
    if(can.length){
      h=pick(s,can);var from=h.w,to=pick(s,KINDS[K(from)].filter(function(w){return w!==from;}));
      var was=h.was;if(!was)h.was=from;h.w=to;
      if(!canReach(s)){h.w=from;if(!was)delete h.was;}
      else mark1(s,h),ev.push({e:"slur",id:h.id,from:from,to:to});
    }
  }
  if(f.id==="slime"&&(fx.turn>1||s.stats.rooms>1)){ /* it leaves you a word of every sort where it can, so nothing has to be swapped */
    var glue=s.hand.filter(function(x){return NEED.every(function(q){return !q(x.w)||s.hand.some(function(y){return y!==x&&q(y.w);});});});
    h=pick(s,glue.length?glue:s.hand);h.stuck=true;
  }
  guarantee(s,got);
  ev.push({e:"draw",ids:got});
  if(h&&h.stuck)ev.push({e:"stuck",id:h.id});
}
/* player at 0 loses even if the foe is at 0 too */
function over(s,ev){
  if(s.me.hp<=0){ev.push({e:"die",who:"me"});closeFight(s);setPhase(s,"lost",ev);return true;}
  if(s.foe.hp<=0){
    var f=s.foe,type=f.isIt?"it":f.hard?"hard":"fight";
    ev.push({e:"die",who:"foe"});
    if(s.stolen.length)ev.push({e:"trick",text:"Your words come back."});
    closeFight(s);
    if(f.isIt&&s.floor===2)setPhase(s,"won",ev);
    else{s.reward=offer(s,type);setPhase(s,"reward",ev);}
    return true;
  }
  return false;
}
function closeFight(s){
  if(s.phase!=="fight")return;
  s.lastFoe={id:s.foe.id,name:s.foe.name,hp:s.foe.hp};
  s.foe=null;s.hand=[];s.draw=[];s.disc=[];s.stolen=[];s.slow=[];s.says=0;s.swallows=0;
  s.me.arm=0;s.me.bleed=0;s.me.curse=0;
}
function foeTurn(s,ev){
  var f=s.foe,i;
  s.fx.saved=false;
  if(!openTurn(s,"foe",ev))return false;
  if(f.isIt){
    f.turn++;s.fx.itSpoken=0;
    var ho=(f.turn-TUNE.it.hoarseFrom+1)*TUNE.it.hoarse;
    if(ho>0){ev.push({e:"hoarse",n:ho});hurt(s,"foe",ho,true,"hoarse",ev);if(over(s,ev))return false;}
    for(i=0;i<f.queue.length;i++){speak(s,"foe",f.queue[i],ev);s.fx.itSpoken++;if(over(s,ev))return false;}
    queueIt(s);
    return true;
  }
  var p=plan(s);
  if(p.kind==="hit"){
    f.curse=0;
    ev.push({e:"attack"});
    for(i=0;i<p.times;i++){
      var h=hurt(s,"me",p.n,false,"hit",ev);
      if(over(s,ev))return false;
      if(f.id==="imp"&&h.landed>0)steal(s,ev);
    }
    if(f.turn+1===TUNE.patience)ev.push({e:"trick",text:f.name+(f.id==="bats"?" are":" is")+" losing patience."});
  }else if(p.kind==="block"){f.arm+=p.n;ev.push({e:"arm",to:"foe",n:p.n,arm:f.arm});}
  else if(p.does==="curse"){s.me.curse+=p.n;ev.push({e:"trick",text:"It weakens your next sentence."},{e:"curse",to:"me",n:p.n,curse:s.me.curse});}
  else{f.rage+=p.n;ev.push({e:"trick",text:"It howls."});}
  f.turn++;
  return true;
}
/* never takes the last verb, number or target you own */
function steal(s,ev){
  var all=s.hand.concat(s.draw,s.disc),n={};
  all.forEach(function(h){n[K(h.w)]=(n[K(h.w)]||0)+1;});
  var can=s.hand.filter(function(h){return (MUST.indexOf(K(h.w))<0||n[K(h.w)]>2)&&NEED.every(function(f){return !f(h.w)||all.filter(function(x){return f(x.w);}).length>2;});});
  if(!can.length)return;
  var h=pick(s,can);s.hand.splice(s.hand.indexOf(h),1);delete h.stuck;delete h.struck;s.stolen.push(h);
  ev.push({e:"steal",id:h.id,w:h.w});
}
function note(s){
  var f=s.foe;if(!f)return;
  var st=s.hand.filter(function(h){return h.stuck;})[0];
  f.note=f.id==="slime"&&st?"STUCK: "+st.w:f.id==="imp"&&s.stolen.length?"HOLDS: "+s.stolen.map(function(h){return h.w;}).join(", "):
    f.id==="hound"&&s.fx.aimed?"+"+s.fx.aimed*TUNE.houndMe+" SO FAR":f.id==="watcher"&&s.fx.verbs.length?"HAS READ "+s.fx.verbs.filter(function(v,i,a){return a.indexOf(v)===i;}).join(", "):
    f.id==="censor"?(f.strike?"NOW: "+strikeText(f.strike)+". ":"")+"NEXT: "+strikeText(f.announce)+".":"";
}

/* ===================== rewards and rooms ===================== */
function offer(s,from){
  var n=(from==="word"?TUNE.wordRoom:TUNE.offer)+(has(s,"query")?1:0),W=TUNE.rarity[s.floor],out=[],kinds={},marks=[];
  var pool=Object.keys(WORDS).filter(function(w){return !(s.char==="mute"&&w==="IF SECOND");});
  while(out.length<n&&pool.length){
    var w=weighted(s,pool,function(w){
      var k=K(w),v=W[WORDS[w].rarity-1]*(k==="amt"?.55:k==="whom"?.5:k==="verb"?.95:k==="and"?1.6:1);
      if(w==="ONE")v*=.25;if(w==="TWO"||w==="THREE")v*=.4;
      return v*(kinds[k]>1?.05:kinds[k]?.45:1);
    });
    pool.splice(pool.indexOf(w),1);kinds[K(w)]=(kinds[K(w)]||0)+1;out.push(w);
  }
  if((from==="hard"||from==="it")&&s.marks.length<TUNE.maxMarks){
    var free=Object.keys(MARKS).filter(function(m){return !has(s,m)&&!(s.char==="mute"&&m==="dots")&&s.burnt.indexOf(m)<0;});
    marks=shuffle(s,free).slice(0,from==="it"?TUNE.itMarks:TUNE.hardMarks);
  }
  return {words:out,marks:marks,from:from};
}
function closeReward(s,ev){
  var it=s.reward.from==="it";s.reward=null;
  if(!it)return setPhase(s,"map",ev);
  /* IT keeps the best thing you said on every floor, for the last fight */
  var best=null,bt=-1e9;
  s.said.forEach(function(x){var t=threat(s,x.words);if(t>bt){bt=t;best=x;}});
  if(best)s.past.push({words:best.words.slice()});
  s.said=[];s.floor++;
  var g=Math.ceil((s.me.max-s.me.hp)*TUNE.heal.floor);s.me.hp+=g;
  s.map=makeMap(s);
  ev.push({e:"heal",to:"me",n:g,hp:s.me.hp});ev.push({e:"floor",floor:s.floor});
  setPhase(s,"map",ev);
}

/* ===================== map ===================== */
var WIDTH=[2,3,3,3,2,1];
function weave(s,a,b){ /* a random staircase from corner to corner: everything is linked and nothing crosses */
  var L=[],i=0,j=0;for(var k=0;k<a;k++)L.push([]);
  L[0].push(0);
  while(i<a-1||j<b-1){
    var r=rnd(s);
    if(i===a-1)j++;else if(j===b-1)i++;else if(r<.5){i++;j++;}else if(r<.75)i++;else j++;
    L[i].push(j);
  }
  return L;
}
function isFight(t){return t==="fight"||t==="hard";}
function minFights(rows){
  var next=[0];
  for(var r=rows.length-2;r>=0;r--){
    next=rows[r].map(function(n){return (isFight(n.type)?1:0)+Math.min.apply(null,n.links.map(function(j){return next[j];}));});
  }
  return Math.min.apply(null,next);
}
function makeMap(s){
  var bag=[["fight",10],["hard",5],["word",4],["grave",4],["booth",4]],early=bag.filter(function(b){return b[0]!=="hard";});
  var rows,tries=0,ok;
  function ty(b){return weighted(s,b,function(x){return x[1];})[0];}
  do{
    rows=WIDTH.map(function(w,r){
      var a=[];for(var i=0;i<w;i++)a.push({type:r===0?"fight":r===5?"it":r===4?"well":ty(r===1?early:bag),links:[],done:false,foe:""});
      if(r===4)a[ri(s,2)].type=ty([["booth",5],["word",3],["grave",2],["fight",2]]);
      return a;
    });
    for(var r=0;r<5;r++)weave(s,WIDTH[r],WIDTH[r+1]).forEach(function(l,i){rows[r][i].links=l;});
    var c={};rows.forEach(function(row){row.forEach(function(n){c[n.type]=(c[n.type]||0)+1;});});
    ok=minFights(rows)>=3&&c.hard>=1&&c.hard<=3&&c.booth>=1&&(c.word||0)+(c.grave||0)>=2;
  }while(!ok&&++tries<400);
  if(!ok)for(var q=1;q<4;q++)rows[q].forEach(function(n){n.type="fight";});
  var ids=Object.keys(FOES).filter(function(f){return FOES[f].floor===s.floor&&f.slice(0,2)!=="it";});
  rows.forEach(function(row,r){
    var o=shuffle(s,ids.slice());if(s.floor===0&&r===0)o=["slime","bats"];
    row.forEach(function(n,i){n.foe=n.type==="it"?"it"+(s.floor+1):isFight(n.type)?o[i]:"";});
  });
  return {rows:rows,row:-1,col:0};
}
function reachable(s){
  if(s.phase!=="map")return [];
  var m=s.map;return m.row<0?m.rows[0].map(function(_,i){return i;}):m.row>=5?[]:m.rows[m.row][m.col].links.slice();
}

/* ===================== the outside ===================== */
function newRun(o){
  o=o||{};var c=CHARS[o.char]?o.char:"orator",seed=o.seed===undefined||o.seed===null?1:o.seed,L=TUNE.life[c];
  var s={v:2,seed:seed,rng:hashSeed(seed+"/"+c),char:c,phase:"map",floor:0,map:null,me:{hp:L,max:L,arm:0,bleed:0,curse:0},foe:null,
    vocab:[],nid:1,hand:[],draw:[],disc:[],stolen:[],slow:[],says:0,swallows:0,said:[],past:[],marks:[],burnt:[],reward:null,left:0,
    fx:{turn:0,spoken:0,itSpoken:0,verbs:[],last:[],echo:0,aimed:0,dots:false,said:0,saved:false},
    lastFoe:null,stats:{turns:0,said:0,best:{text:"",amount:0},rooms:0}};
  CHARS[c].words.forEach(function(w){s.vocab.push({id:s.nid++,w:w});});
  s.map=makeMap(s);
  return s;
}
/* ids -> the hand words, or null when an id is unknown or used two times */
function pull(s,ids){
  if(!Array.isArray(ids))return null;
  var out=[],seen={};
  for(var i=0;i<ids.length;i++){
    var h=null;for(var j=0;j<s.hand.length;j++)if(s.hand[j].id===ids[i])h=s.hand[j];
    if(!h||seen[ids[i]])return null;seen[ids[i]]=1;out.push(h);
  }
  return out;
}
function arrange(hs){
  var by={how:[],verb:[],and:[],amt:[],whom:[],when:[]};hs.forEach(function(h){by[K(h.w)].push(h);});
  var why="";
  if(by.how.length>1)why="One HOW is plenty.";
  else if(by.verb.length>2)why="Two verbs at most.";
  else if(by.and.length>1)why="One AND at most.";
  else if(by.amt.length>1)why="One number at a time.";
  else if(by.whom.length>1)why="One target at a time.";
  else if(by.when.length>1)why="One IF at a time.";
  else if(!by.verb.length)why="Needs a verb.";
  else if(by.verb.length===2&&!by.and.length)why="Two verbs need an AND.";
  else if(by.and.length&&by.verb.length<2)why="AND what? Needs another verb.";
  else if(!by.whom.length)why="Needs a target.";
  else if(!by.amt.length)why="Needs a number.";
  return {why:why,hs:by.how.concat(by.verb.slice(0,1),by.and,by.verb.slice(1),by.whom,by.amt,by.when)};
}
function learnCount(s,words){
  if(s.foe.isIt||words.indexOf("QUIETLY")>=0||has(s,"paren")&&!s.fx.said)return 0;
  return words.indexOf("LOUDLY")>=0?2:1;
}
function toks(hs){return hs.map(function(h){return h.w;});}
function preview(s,ids){
  if(s.phase!=="fight")return null;
  var hs=pull(s,ids);if(!hs)return null;
  var a=arrange(hs),words=toks(a.hs),why=a.why;
  if(!why&&hs.some(function(h){return h.struck;}))why="That word is blacked out.";
  if(!why&&hs.some(function(h){return h.stuck;}))why="That word is stuck.";
  if(!why&&s.says<=0)why="You have said enough this turn.";
  var b=why?null:box(s),r=why?calc(s,"me",words):speak(b,"me",words,[]);
  var p={ok:!why,why:why,order:a.hs.map(function(h){return h.id;}),words:words,amount:r.amount,base:r.base,plus:r.plus,letters:r.letters,mults:r.mults,marks:r.marks,kills:!!b&&b.foe.hp<=0,dies:!!b&&b.me.hp<=0,
    when:r.when,met:!!r.met,loud:r.loud,markAdds:r.adds,bleedHalf:r.verbs.indexOf("BLEED")>=0,gift:false,
    cursed:r.cursed,half:!!r.half,slow:r.how==="SLOWLY",text:"",effects:null,back:null,learned:0};
  if(p.ok){
    p.text=r.text;p.effects=r.effects;p.learned=learnCount(s,words);
    p.back=backOf(s,words,!p.learned);p.gift=p.learned>0&&p.back.gift;
  }else p.effects={me:side(),foe:side()};
  return p;
}
function intent(s){
  if(s.phase!=="fight")return null;
  var f=s.foe;if(!f.isIt)return plan(s);
  var b=box(s),ev=[],says=[];foeTurn(b,ev);
  ev.forEach(function(e){if(e.e==="say"&&e.who==="foe")says.push({words:e.words,text:e.text,amount:e.amount,effects:null});});
  /* effects per sentence: walk the events between two "say"s */
  var i=-1,due=[],d0=null; /* due: slow sentences of its own that land before it opens its mouth */
  ev.forEach(function(e){
    if(i<0&&e.e==="slow"&&e.lands){due.push(d0={words:e.words.slice(),effects:{me:side(),foe:side()}});return;}
    if(i<0&&d0&&e.to&&d0.effects[e.to]&&(!e.src||e.src==="say")){var q=d0.effects[e.to];if(e.e==="dmg"){q.dmg+=e.n;q.blocked+=e.blocked;}else if(q[e.e]!==undefined)q[e.e]+=e.n;return;}
    if(e.e==="hoarse")d0=null;
    if(e.e==="say"){i++;says[i].effects={me:side(),foe:side()};return;}
    if(i<0||!e.to||e.src&&e.src!=="say")return;
    if(e.e==="turn")return;
    var t=says[i].effects[e.to];if(e.e==="dmg"){t.dmg+=e.n;t.blocked+=e.blocked;}else if(t[e.e]!==undefined)t[e.e]+=e.n;
  });
  while(says.length<f.queue.length)says.push({words:f.queue[says.length].slice(),text:"IT won't get that far.",amount:0,effects:{me:side(),foe:side()},never:true});
  var ho=(f.turn+2-TUNE.it.hoarseFrom)*TUNE.it.hoarse;
  return {kind:"say",label:"SAYS",says:says,due:due,hoarse:Math.max(0,ho)};
}
function forecast(s){
  if(s.phase!=="fight")return null;
  var b=box(s),ev=[],hp=s.me.hp;b.rng=s.rng;
  if(foeTurn(b,ev))openTurn(b,"me",ev);
  return {hp:b.me.hp,lost:hp-b.me.hp,dies:b.phase==="lost",wins:b.phase!=="lost"&&b.phase!=="fight"};
}
function int(i,n){return typeof i==="number"&&i===Math.floor(i)&&i>=0&&i<n;}
function buriable(s,id){
  var v=s.vocab.filter(function(x){return x.id===id;})[0];if(!v||s.vocab.length<=TUNE.minVocab)return false;
  if(NEED.some(function(f){return f(v.w)&&s.vocab.filter(function(x){return f(x.w);}).length<3;}))return false; /* something must still reach IT */
  return MUST.indexOf(K(v.w))<0||s.vocab.filter(function(x){return K(x.w)===K(v.w);}).length>3;
}
function canAct(s,a){
  if(!s||!a||typeof a!=="object")return false;
  var p=s.phase,hs,v;
  switch(a.t){
    case "enter":return p==="map"&&reachable(s).indexOf(a.node)>=0;
    case "say":if(p!=="fight"||s.says<=0)return false;hs=pull(s,a.ids);return !!hs&&hs.every(usable)&&!arrange(hs).why;
    case "swallow":if(p!=="fight"||s.swallows<=0)return false;hs=pull(s,a.ids);return !!hs&&hs.length>0&&hs.every(usable);
    case "end":return p==="fight";
    case "take":return p==="reward"&&int(a.i,s.reward.words.length);
    case "takeMark":return p==="reward"&&int(a.i,s.reward.marks.length)&&s.marks.length<TUNE.maxMarks;
    case "skip":return p==="reward";
    case "skipWord":return p==="reward"&&s.reward.words.length>0;
    case "bury":return p==="grave"&&s.left>0&&buriable(s,a.id);
    case "unsay":return p==="booth"&&s.left>0&&int(a.i,s.said.length);
    case "heal":case "grow":return p==="well";
    case "leave":return p==="well"||p==="grave"||p==="booth";
  }
  return false;
}
function act(s,a){
  var ev=[];if(!canAct(s,a))return ev;
  var hs,words,r,got,n;
  switch(a.t){
    case "enter":
      s.map.row++;s.map.col=a.node;n=s.map.rows[s.map.row][a.node];n.done=true;s.stats.rooms++;
      if(n.type==="it"||isFight(n.type))startFight(s,n,ev);
      else if(n.type==="word"){s.reward=offer(s,"word");setPhase(s,"reward",ev);}
      else{s.left=n.type==="grave"?TUNE.bury:n.type==="booth"?TUNE.unsay:0;setPhase(s,n.type,ev);}
      break;
    case "say":
      hs=arrange(pull(s,a.ids)).hs;words=toks(hs);n=learnCount(s,words);
      r=speak(s,"me",words,ev);
      hs.forEach(function(h){s.hand.splice(s.hand.indexOf(h),1);s.disc.push(h);});
      s.says--;s.fx.spoken++;s.fx.said++;s.fx.last=r.verbs.slice();s.fx.verbs=s.fx.verbs.concat(r.verbs);s.fx.echo=r.amount;
      if(r.whom==="ME")s.fx.aimed++;
      s.stats.said++;if(r.amount>s.stats.best.amount)s.stats.best={text:join(words),amount:r.amount};
      for(var i=0;i<n;i++)s.said.push({words:words.slice()});
      ev.push({e:"learn",n:n});
      if(!over(s,ev)){got=[];refill(s,got);guarantee(s,got);ev.push({e:"draw",ids:got});}
      break;
    case "swallow":
      pull(s,a.ids).forEach(function(h){s.hand.splice(s.hand.indexOf(h),1);s.disc.push(h);});
      s.swallows--;got=[];refill(s,got);guarantee(s,got);ev.push({e:"draw",ids:got});
      break;
    case "end":if(foeTurn(s,ev))startMe(s,ev);break;
    case "take":
      s.vocab.push({id:s.nid++,w:s.reward.words[a.i]});s.reward.words=[];if(!s.reward.marks.length)closeReward(s,ev);break;
    case "takeMark":
      n=s.reward.marks[a.i];s.marks.push(n);s.reward.marks=[];ev.push({e:"mark",id:n,gain:true});
      if(n==="amp")s.vocab.push({id:s.nid++,w:"AND"});
      if(!s.reward.words.length)closeReward(s,ev);
      break;
    case "skip":closeReward(s,ev);break;
    case "skipWord":s.reward.words=[];if(!s.reward.marks.length)closeReward(s,ev);break;
    case "bury":s.vocab=s.vocab.filter(function(v){return v.id!==a.id;});s.left--;ev.push({e:"bury",id:a.id});break;
    case "unsay":s.said.splice(a.i,1);s.left--;ev.push({e:"unsay",i:a.i});break;
    case "heal":n=Math.min(s.me.max-s.me.hp,Math.ceil(s.me.max*TUNE.heal.well));s.me.hp+=n;ev.push({e:"heal",to:"me",n:n,hp:s.me.hp});setPhase(s,"map",ev);break;
    case "grow":s.me.max+=TUNE.grow;s.me.hp+=TUNE.grow;ev.push({e:"grow",n:TUNE.grow,hp:s.me.hp,max:s.me.max});setPhase(s,"map",ev);break;
    case "leave":s.left=0;setPhase(s,"map",ev);break;
  }
  s.fx.saved=false; /* the footnote covers one action, not the next */
  note(s);
  return ev;
}

return {TUNE:TUNE,WORDS:WORDS,CHARS:CHARS,MARKS:MARKS,FOES:FOES,KINDS:KINDS,
  newRun:newRun,act:act,canAct:canAct,preview:preview,intent:intent,
  reachable:reachable,handSize:handSize,kindOf:K,back:function(s,words){return backOf(s,words);},threat:threat,forecast:forecast,
  _:{calc:calc,box:box,speak:speak,minFights:minFights,PLAIN:PLAIN,foeTurn:foeTurn,openTurn:openTurn}};
});
