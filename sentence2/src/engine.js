/* ENGINE: the rules of SENTENCE, second core. No DOM, no clock, no Math.random: same state and action, same result.
   Whatever you say comes true. Whatever you name stands in the room. IT heard you.
   State is plain JSON. Everything an interface needs is described in SPEC.md, section 7. */
(function(root,factory){
  var E=factory();
  if(typeof module==="object"&&module.exports)module.exports=E;else root.Engine=E;
})(typeof window!=="undefined"?window:this,function(){
"use strict";

/* ===================== every number lives here ===================== */
var TUNE={
  life:{orator:21,liar:18,drunk:23,mute:28},
  hand:7,drunkHand:8,places:4,itPlaces:2,pockets:3, /* what stands on my side; what IT can call; what a foe can hold */
  me:1,foeSelf:2,                    /* what I can do with my bare hands; what a foe does to itself when told to */
  goes:3,                            /* times a WHENEVER goes off */
  fire:2,hot:2,blade:2,news:2,tooth:1,heldHurts:2,
  feed:1,teethFeed:2,bread:5,kiss:3,calm:2,
  heart:1,heartBreak:3,crow:1,widow:1,
  bossJoint:1,
  patience:6,
  foes:{ /* life, blow */
    slime:{life:12,n:3},bats:{life:12,n:1,cap:3},imp:{life:14,n:3},
    boulder:{life:17,n:5},watcher:{life:18,n:2},hound:{life:18,n:3},
    censor:{life:26,n:5},clerk:{life:26,n:3},parrot:{life:24,n:2}
  },
  hardLife:1.35,hardN:1,
  it:{life:[26,27,37],plus:[1,1,3],n:[2,2,4],save:[4,4,4],two:[99,99,5],min:6},
  heal:{fight:[2,4,3],well:.4,floor:1},grow:3,stairs:{orator:3,liar:3,drunk:4,mute:11}, /* the stairs heal, and leave you this much stronger */
  bury:2,unsay:3,minVocab:12,
  offer:3,wordRoom:4,hardMarks:2,itMarks:3,maxMarks:6,
  rarity:[[10,5,1],[7,7,4],[5,7,7]]
};

/* ===================== words ===================== */
/* natures: the seven icons. Each one says what a thing can do; adj is how it reads when a thing is given it */
var NATURES={
  FIRE:{adj:"BURNING",verb:"BURNS",text:"Can burn. Water ends it."},
  WATER:{adj:"DROWNED",verb:"DROWNS",text:"Can drown. Does not burn."},
  MOUTH:{adj:"HUNGRY",verb:"EATS",text:"Can eat."},
  BLADE:{adj:"SHARP",verb:"CUTS",text:"Can cut."},
  IRON:{adj:"IRON",verb:"BREAKS",text:"Can break things. Only breaking hurts it."},
  DEAD:{adj:"DEAD",verb:"BURIES",text:"Can bury. Burying hurts it twice."},
  PAPER:{adj:"PAPER",verb:"",text:"Burns and cuts twice as easily."}
};
var NAT_ORDER=["FIRE","WATER","MOUTH","BLADE","IRON","DEAD","PAPER"];
var WORDS={};
function list(t){return t?t.split(" "):[];}
/* n: size 1..3. can: what it can do besides what its nature says. */
function noun(w,n,nat,can,rarity,text,o){WORDS[w]=Object.assign({w:w,kind:"noun",n:n,nat:list(nat),can:list(can),rarity:rarity,text:text,his:"ITS"},o||{});}
var MY={my:true};
noun("NAME",1,"PAPER","",2,"Lose it and nothing finds you for a turn.",MY);
noun("TEETH",2,"MOUTH","",1,"What they eat, you taste. Heals you 2.",{my:true,plural:true,his:"THEIR"});
noun("MOTHER",2,"","BREAKS BURIES",1,"Takes two blows for whoever she loves.",{my:true,his:"HER"});
noun("SHADOW",2,"DEAD","",1,"Twice as big when something burns.",MY);
noun("TONGUE",2,"BLADE","",2,"While it is out you hold one more word.",MY);
noun("HEART",1,"","",2,"Heals you 1 a turn. If it breaks, you lose 3.",MY);
noun("HAND",2,"","BREAKS STEALS",1,"Can use whatever else is standing here.",MY);
noun("EYE",2,"WATER","",2,"Weeps. Sees one sentence further ahead.",MY);
noun("DOG",2,"MOUTH","BURIES",1,"Bites whoever hits the one it loves.");
noun("WOLF",3,"MOUTH","",2,"Eats more than its share.");
noun("RAT",1,"MOUTH","STEALS",1,"Slips away from the first blow.");
noun("MOTH",1,"MOUTH","",1,"Small. Eats paper by the pound.");
noun("CROW",2,"BLADE MOUTH","STEALS",2,"Heals you 1 whenever something dies here.");
noun("KING",2,"BLADE","BURIES",2,"Lets somebody else take the blow.",{his:"HIS"});
noun("WITCH",2,"PAPER","BURNS DROWNS",2,"Her kiss makes a toad of it for a turn.",{his:"HER"});
noun("WIDOW",2,"","BURIES",2,"Whoever she marries loses 1 every turn.",{his:"HER"});
noun("GHOST",2,"DEAD","",2,"Comes back to your hand when it is gone.");
noun("CANDLE",2,"FIRE","",1,"Burns whoever eats it.");
noun("KNIFE",3,"BLADE","",1,"Cuts whoever eats it, or steals it.");
noun("LETTER",1,"PAPER","CUTS",1,"Bad news. Whoever takes it loses 2.");
noun("BELL",2,"IRON","",2,"Hit it, and whoever left last wakes up.");
noun("KEY",1,"IRON","STEALS",2,"Everything the foe took comes back out.");
noun("COFFIN",2,"DEAD PAPER","",2,"Shuts a foe in for a turn.",{solid:true});
noun("CROWN",2,"IRON","",2,"They all go for it first.");
noun("MIRROR",2,"BLADE","",2,"Sends the blow back, then it is gone.");
noun("ROPE",1,"PAPER","",2,"Whoever hits it is tied up for a turn.");
noun("HAMMER",3,"IRON","",1,"Does not take no for an answer.");
noun("BREAD",1,"","",1,"Eat it: heals 5. Mouths prefer it to you.");
noun("DOLL",1,"PAPER","",2,"Takes what was meant for you.");
noun("BONE",1,"DEAD","BREAKS",1,"Every mouth goes for it first.",{solid:true,cant:["BURIES"]});
noun("RIVER",3,"WATER","",1,"Nothing can hurt a river.",{sky:true});
noun("RAIN",2,"WATER","",1,"While it rains nothing burns.",{sky:true});
noun("STORM",3,"WATER","BREAKS BURNS",3,"Also takes one thing of yours with it.",{sky:true});
noun("MOON",1,"","DROWNS",3,"Under it every mouth bites twice as hard.",{sky:true});
noun("FIRE",3,"FIRE","",2,"Takes everything made of paper with it.");
noun("GRAVE",1,"DEAD","",2,"One deeper for every thing lost here.");

function verb(w,base,past,pp,fam,rarity,text){WORDS[w]={w:w,kind:"verb",base:base,past:past,pp:pp,fam:fam,rarity:rarity,text:text};}
verb("BURNS","BURN","BURNED","burned","harm",1,"Leaves it on fire: 1 more, two turns.");
verb("DROWNS","DROWN","DROWNED","drowned","harm",1,"Its next blow is 1 weaker.");
verb("EATS","EAT","ATE","eaten","harm",1,"Feeds you 1. You are what you eat.");
verb("CUTS","CUT","CUT","cut to pieces","harm",1,"Paper twice. Iron never.");
verb("BREAKS","BREAK","BROKE","broken","harm",1,"Iron twice. The only thing iron minds.");
verb("BURIES","BURY","BURIED","buried","harm",1,"The dead twice.");
verb("LOVES","LOVE","LOVED","loved","bond",1,"Steps in front of the next blow.");
verb("HATES","HATE","HATED","hated","bond",1,"The two go for each other next.");
verb("MARRIES","MARRY","MARRIED","married","bond",2,"What hurts one next hurts both.");
verb("STEALS","STEAL","STOLE","stolen","turn",2,"Takes the word out of its mouth.");
verb("KISSES","KISS","KISSED","kissed","turn",1,"Leaves behind what it is made of. Or heals.");
verb("BECOMES","BECOME","BECAME","turned","turn",3,"Is that now. A foe, for one turn.");
function adj(w,nat,rarity,text){WORDS[w]={w:w,kind:"adj",nat:nat,rarity:rarity,text:text};}
adj("HUNGRY","MOUTH",1,"Has a mouth now. Can eat.");
adj("BURNING","FIRE",1,"Is on fire now. Can burn.");
adj("DROWNED","WATER",2,"Is wet through now. Can drown.");
adj("SHARP","BLADE",1,"Has an edge now. Can cut.");
adj("IRON","IRON",1,"Only breaking hurts it now. Can break.");
adj("DEAD","DEAD",2,"Can bury. Burying hurts it twice.");
adj("PAPER","PAPER",1,"Burns and cuts twice as easily now.");
adj("ANGRY","",1,"Hits 1 harder, for good.");
adj("ENORMOUS","",3,"Hits 1 harder. It takes two blows to move.");
adj("SECRET","",2,"IT hears nothing said about it.");
function joint(w,rarity,text){WORDS[w]={w:w,kind:"joint",rarity:rarity,text:text};}
joint("AND",1,"Say another thing in the same breath.");
joint("WHENEVER",2,"Not now. Every time that happens, 3 times.");
joint("BECAUSE",1,"A true reason. Twice as hard.");
var KINDS={};Object.keys(WORDS).forEach(function(w){(KINDS[WORDS[w].kind]=KINDS[WORDS[w].kind]||[]).push(w);});
var HARM=KINDS.verb.filter(function(v){return WORDS[v].fam==="harm";});
function K(w){return WORDS[w].kind;}
function isHarm(v){return WORDS[v].fam==="harm";}
/* what a drunk mouth makes of a noun */
var SLUR={MOTHER:"MOTH",MOTH:"MOTHER",CROW:"CROWN",CROWN:"CROW",WIDOW:"WITCH",WITCH:"WIDOW",DOG:"DOLL",DOLL:"DOG",KING:"KEY",KEY:"KING",BELL:"BREAD",BREAD:"BELL",RAT:"RAIN",RAIN:"RAT",
  HEART:"HAND",HAND:"HEART",MOON:"MOTH",BONE:"ROPE",ROPE:"BONE",GRAVE:"GHOST",GHOST:"GRAVE",KNIFE:"NAME",NAME:"KNIFE",RIVER:"LETTER",LETTER:"RIVER",TEETH:"TONGUE",TONGUE:"TEETH",
  WOLF:"WIDOW",HAMMER:"STORM",STORM:"HAMMER",CANDLE:"COFFIN",COFFIN:"CANDLE",FIRE:"EYE",EYE:"FIRE",SHADOW:"WIDOW",MIRROR:"MOTHER"};

/* ===================== speakers ===================== */
function comma(s){return s.split(",").map(function(w){return w.trim();});}
/* the first seven words of a run (eight for the drunk). open[0] is the guided one; after the very first run any other is dealt.
   A word that the speaker does not own yet comes as a guest, instead of one of its kind that he does not need today */
function openings(t){return t.split("|").map(comma);}
var CHARS={
  orator:{id:"orator",name:"THE ORATOR",line:"Never uses one breath for one thing.",rule:"Sentences with AND, BECAUSE or WHENEVER hit 1 harder.",
    then:comma("BECAUSE,KNIFE,CUTS,KISSES,AND"),
    open:openings("CANDLE,MOTHER,LETTER,BURNS,LOVES,EATS,BREAKS|RIVER,DOG,SHADOW,DROWNS,BURIES,LOVES,KISSES|DOG,BONE,LETTER,EATS,BREAKS,LOVES,HATES|MIRROR,TEETH,CANDLE,LOVES,EATS,BURNS,KISSES|"+
      "MOTHER,IRON,HAMMER,BREAKS,BURIES,LOVES,KISSES|KING,CROWN,MOTHER,CUTS,BURIES,LOVES,HATES|CANDLE,PAPER,KNIFE,BURNS,CUTS,HATES,MOTHER|WITCH,RIVER,LETTER,KISSES,DROWNS,BURNS,EATS|HAMMER,SHADOW,CANDLE,BREAKS,BURIES,HATES,EATS"),
    words:comma("CANDLE,MOTHER,LETTER,KNIFE,DOG,RIVER,SHADOW,TEETH,BURNS,EATS,EATS,CUTS,BREAKS,BURIES,DROWNS,LOVES,HATES,KISSES,IRON,AND,WHENEVER,BECAUSE")},
  liar:{id:"liar",name:"THE LIAR",line:"Every word of it is true.",rule:"May give reasons that never happened.",
    then:comma("HAND,STEALS,KNIFE,CUTS,HATES"),
    open:openings("CANDLE,NAME,CROW,BURNS,LOVES,EATS,BECAUSE|CROW,MIRROR,KNIFE,CUTS,LOVES,STEALS,BECAUSE|HAND,KNIFE,CANDLE,CUTS,BURNS,HATES,BECAUSE|MOTHER,WOLF,MIRROR,BREAKS,EATS,LOVES,BECAUSE|"+
      "PAPER,KNIFE,MOTHER,CUTS,LOVES,BURIES,BECAUSE|KING,CROWN,NAME,CUTS,BURIES,HATES,BECAUSE|DOG,BREAD,CROW,EATS,CUTS,LOVES,BECAUSE|WOLF,LETTER,NAME,EATS,CUTS,LOVES,BECAUSE"),
    words:comma("CANDLE,NAME,CROW,HAND,KNIFE,MOTHER,MIRROR,RAT,BURNS,EATS,EATS,CUTS,CUTS,BREAKS,BURIES,LOVES,HATES,STEALS,PAPER,BECAUSE,BECAUSE,AND")},
  drunk:{id:"drunk",name:"THE DRUNK",line:"Meant to say something else.",rule:"Holds 8 words. Each turn one noun slurs.",
    then:comma("DOG,BREAKS,BECAUSE,BURIES,KISSES"),
    open:openings("CANDLE,MOTHER,BREAD,BURNS,LOVES,EATS,WIDOW,MARRIES|RIVER,DOG,BREAD,HUNGRY,DROWNS,EATS,LOVES,KISSES|WIDOW,CROW,KNIFE,MARRIES,EATS,CUTS,BURIES,KISSES|HAMMER,MOTHER,BELL,HUNGRY,BREAKS,BURIES,LOVES,EATS|"+
      "KING,CROWN,DOG,CUTS,EATS,BURIES,LOVES,MARRIES|WITCH,CANDLE,RIVER,KISSES,BURNS,DROWNS,LOVES,EATS|WOLF,BREAD,MOTHER,EATS,BREAKS,LOVES,KISSES,MARRIES|KNIFE,MIRROR,DOG,CUTS,EATS,LOVES,KISSES,HUNGRY"),
    words:comma("CANDLE,MOTHER,BREAD,WIDOW,DOG,RIVER,CROW,BELL,BURNS,EATS,EATS,DROWNS,BREAKS,BURIES,CUTS,LOVES,KISSES,MARRIES,HUNGRY,AND,BECAUSE,WHENEVER")},
  mute:{id:"mute",name:"THE MUTE",line:"...",rule:"Cannot say I or ME. IT hears half. WHENEVER never ends.",
    then:comma("EATS,LETTER,WHENEVER,KNIFE,CUTS"),
    open:openings("CANDLE,DOLL,SHADOW,BURNS,BURIES,HATES,WOLF|GHOST,KNIFE,LETTER,CUTS,BURIES,KISSES,HATES|WOLF,LETTER,KNIFE,SHARP,EATS,CUTS,KISSES|HAMMER,DOLL,CANDLE,BREAKS,BURNS,HATES,KISSES|"+
      "COFFIN,SHADOW,WOLF,BURIES,EATS,KISSES,HATES|MIRROR,KNIFE,DOLL,CUTS,EATS,HATES,KISSES|BONE,WOLF,CANDLE,EATS,BREAKS,BURNS,HATES|ROPE,HAMMER,GHOST,BREAKS,BURIES,HATES,KISSES"),
    words:comma("CANDLE,DOLL,SHADOW,WOLF,KNIFE,HAMMER,GHOST,MIRROR,BURNS,EATS,EATS,CUTS,BURIES,BREAKS,HATES,KISSES,LOVES,MARRIES,SHARP,WHENEVER,WHENEVER,AND")}
};
Object.keys(CHARS).forEach(function(c){Object.defineProperty(CHARS[c],"life",{enumerable:true,get:function(){return TUNE.life[c];}});});
var LIES=["IT STARTED IT","IT OWES ME MONEY","IT LAUGHED AT MY MOTHER","IT KNOWS WHAT IT DID","IT ATE MY HOMEWORK","IT CALLED ME A LIAR","IT WAS NEVER HERE","IT PROMISED"];

/* ===================== marks ===================== */
var MARKS={};
[["bang","!","EXCLAMATION","The first harm you say in a fight hits twice."],
 ["query","?","QUESTION","Every offer of words has one more word."],
 ["comma",",","COMMA","Hold one more word."],
 ["dots","\u2026","ELLIPSIS","WHENEVER goes off two more times."],
 ["paren","( )","ASIDE","IT never hears the first sentence of a fight."],
 ["amp","&","AMPERSAND","Gain an AND. Sentences with AND hit 1 harder."],
 ["star","*","FOOTNOTE","The first time you die, you don't. It burns up."],
 ["semi",";","SEMICOLON","The first thing you lose in a fight stays."],
 ["quote","\u201C \u201D","QUOTATION","Say the same verb again: it hits 1 harder."],
 ["hash","#","HASH","A true reason works a second time."]
].forEach(function(m){MARKS[m[0]]={id:m[0],glyph:m[1],name:m[2],text:m[3]};});

/* ===================== foes ===================== */
var FOES={};
function foe(id,name,floor,nat,can,trick,hello,bye,o){FOES[id]=Object.assign({id:id,name:name,floor:floor,nat:list(nat),can:list(can),trick:trick,hello:hello,bye:bye,his:"ITS",verb:"EATS"},o||{});}
foe("slime","SLIME",0,"MOUTH","","Eats what stands here. Becomes what it eats.","It has been licking the dictionary.","It lets go of the word.");
foe("bats","BATS",0,"MOUTH","","One bite for each bat. One blow, one bat.","They heard you. They heard you.","Gone. Gone.",{plural:true,his:"THEIR"});
foe("imp","IMP",0,"BLADE","STEALS","Steals what stands here, then uses it on you.","It is already holding one of yours.","Its pockets were full of you.",{verb:"STEALS"});
foe("boulder","BOULDER",1,"IRON","","Refuses the last thing you did to it.","It has heard worse.","It took that one personally.",{verb:"BREAKS"});
foe("watcher","WATCHER",1,"","BURIES","Hits 1 harder for each thing standing here.","It read ahead.","It did not see that coming.",{verb:"BURIES"});
foe("hound","HOUND",1,"MOUTH","","Eats whatever loves you. Then you.","It only wants to hear you say please.","Good dog.");
foe("censor","CENSOR",2,"BLADE","","Your last verb is struck out for a turn.","Parts of you are not suitable.","Approved.",{verb:"CUTS",his:"HIS"});
foe("clerk","CLERK",2,"PAPER","CUTS STEALS","One item for every three words you say.","He bills by the word.","Account closed.",{verb:"CUTS",his:"HIS"});
foe("parrot","PARROT",2,"PAPER","CUTS","Says your last sentence back, at you.","Go on. Say something you can live with.","It had nothing of its own to say.",{verb:"CUTS"});
["it1","it2","it3"].forEach(function(id,i){foe(id,"IT",i,"","EATS BREAKS",
  "Made of what you say most. That does not hurt it.",["You talked. IT listened.","IT has been practising you.","IT knows how this sentence ends."][i],
  ["IT runs out of your words.","IT forgets how you sound.","Nobody left to repeat you."][i],{isIt:true});});
var HINTS=["Name something. It comes.","What it is decides what it can do.","IT hears every word."];

/* ===================== chance ===================== */
function rnd(s){s.rng=(s.rng+0x6D2B79F5)|0;var t=Math.imul(s.rng^(s.rng>>>15),1|s.rng);t=(t+Math.imul(t^(t>>>7),61|t))^t;return ((t^(t>>>14))>>>0)/4294967296;}
function ri(s,n){return Math.floor(rnd(s)*n);}
function pick(s,a){return a[ri(s,a.length)];}
function shuffle(s,a){for(var i=a.length-1;i>0;i--){var j=ri(s,i+1),t=a[i];a[i]=a[j];a[j]=t;}return a;}
function weighted(s,a,f){var sum=0,i,r;for(i=0;i<a.length;i++)sum+=f(a[i]);r=rnd(s)*sum;for(i=0;i<a.length;i++){r-=f(a[i]);if(r<0)return a[i];}return a[a.length-1];}
function hashSeed(v){v=String(v);var h=2166136261;for(var i=0;i<v.length;i++)h=Math.imul(h^v.charCodeAt(i),16777619);return h|0;}
function has(s,m){return s.marks.indexOf(m)>=0;}
function clone(o){if(o===null||typeof o!=="object")return o;var r,k;if(Array.isArray(o)){r=new Array(o.length);for(k=0;k<o.length;k++)r[k]=clone(o[k]);return r;}r={};for(k in o)r[k]=clone(o[k]);return r;}
/* a scratch copy that shares only what a round never writes to */
function box(s){var r={},k;for(k in s)r[k]=s[k];r.me=clone(s.me);r.foe=clone(s.foe);r.room=clone(s.room);r.why=clone(s.why);r.fx=clone(s.fx);r.hand=s.hand.slice();r.disc=s.disc.slice();r.marks=s.marks.slice();r.burnt=s.burnt.slice();return r;}

/* ===================== who is here =====================
   ent: {id:"me"|"foe"|NOUN, adj, as, love:{to,n}, hate, wed} · persons also hp,max,fire · things also w,owner:"me"|"foe",mine,line,slip,tile */
function ent(s,id){if(id==="me")return s.me;if(id==="foe")return s.foe;for(var i=0;i<s.room.length;i++)if(s.room[i].id===id)return s.room[i];return null;}
function person(e){return e.id==="me"||e.id==="foe";}
function side(e){return e.id==="me"?"me":e.id==="foe"?"foe":e.owner;}
function mine(s){return s.room.filter(function(t){return t.owner==="me";});}
function standing(s,w){return !!ent(s,w);}
function foeDef(s){return FOES[s.foe.fid];}
function body(e,s){ /* what it is before anybody gave it anything */
  if(e.as){if(e.as==="foe")return {nat:s.foe.nat,can:FOES[s.foe.fid].can,n:2};if(e.as==="me")return {nat:[],can:["EATS","BREAKS","STEALS"],n:1};return WORDS[e.as];}
  if(e.id==="me")return {nat:[],can:["EATS","BREAKS","STEALS"],n:TUNE.me};
  if(e.id==="foe")return {nat:e.nat,can:FOES[e.fid].can,n:TUNE.foeSelf};
  return WORDS[e.w];
}
var FIGHTS={FIRE:["WATER"],WATER:["FIRE","PAPER"],PAPER:["IRON","WATER"],IRON:["PAPER"]};
function natures(s,e){
  var r=body(e,s).nat.slice(),a=e.adj&&WORDS[e.adj].nat;
  if(a){r=r.filter(function(x){return (FIGHTS[a]||[]).indexOf(x)<0;});if(r.indexOf(a)<0)r.push(a);}
  return r;
}
function isA(s,e,n){return natures(s,e).indexOf(n)>=0;}
function can(s,e,v){
  if(!isHarm(v)&&v!=="STEALS")return true;
  var b=body(e,s);
  if(b.cant&&b.cant.indexOf(v)>=0&&!(e.adj&&NATURES[WORDS[e.adj].nat]&&NATURES[WORDS[e.adj].nat].verb===v))return false;
  if(b.can.indexOf(v)>=0)return true;
  if(natures(s,e).some(function(n){return NATURES[n].verb===v;}))return true;
  if(e.w==="HAND"&&!e.as)return s.room.some(function(t){return t.id!==e.id&&t.w!=="HAND"&&t.owner===e.owner&&can(s,t,v);});
  return false;
}
function raining(s){return standing(s,"RAIN");}
function sky(s,e){return !!(!person(e)||e.as)&&!!body(e,s).sky;}
/* how badly v suits o: 0 nothing, 1 yes, 2 twice */
function weigh(s,v,o){
  var N=natures(s,o),P=person(o),b=body(o,s);
  function n(x){return N.indexOf(x)>=0;}
  if(sky(s,o))return 0;
  if(o.id==="foe"&&o.no===v)return 0;
  if(o.id==="foe"&&FOES[o.fid].isIt&&!o.adj&&!o.as){ /* made of your words: those do not hurt IT. Paper is paper. */
    if(v==="BURNS"&&raining(s)||o.nat.some(function(x){return NATURES[x].verb===v;}))return 0;
    return o.nat.indexOf("PAPER")>=0&&(v==="BURNS"||v==="CUTS")?2:1;}
  switch(v){
    case "BURNS":if(raining(s)||n("WATER")||n("FIRE")||n("IRON"))return 0;if(n("PAPER"))return 2;return n("DEAD")&&!P?0:1;
    case "DROWNS":if(n("FIRE"))return 2;return n("WATER")||n("IRON")||(n("DEAD")&&!P)?0:1;
    case "EATS":if(n("IRON"))return 0;if(P)return 1;return n("WATER")||(n("DEAD")&&!b.solid)?0:1;
    case "CUTS":if(n("IRON"))return 0;if(n("PAPER"))return 2;return !P&&(n("WATER")||(n("DEAD")&&!b.solid))?0:1;
    case "BREAKS":if(n("IRON"))return 2;return !P&&(n("WATER")||(n("DEAD")&&!b.solid))?0:1;
    case "BURIES":return n("DEAD")?2:1;
  }
  return 1;
}
function power(s,S,v,T){
  var n;
  if(S.id==="foe")n=s.cx&&s.cx.n!==undefined&&s.cx.who==="foe"?s.cx.n:TUNE.foeSelf;
  else n=body(S,s).n;
  if(S.as&&S.id==="foe")n=Math.min(n,body(S,s).n);
  if(!person(S)){
    if(S.w==="SHADOW"&&anyFire(s,S))n*=2;
    if(S.w==="GRAVE")n=Math.min(4,1+s.fx.lost.length);
    if(S.w==="KING"&&standing(s,"CROWN"))n*=2;
    if(S.w==="HAND")s.room.forEach(function(t){if(t.id!==S.id&&t.owner===S.owner&&can(s,t,v))n=Math.max(n,body(t,s).n);});
  }
  if(S.w==="MOTH"&&T&&isA(s,T,"PAPER"))n=3;
  if(v==="EATS"&&standing(s,"MOON"))n*=2;
  if(S.adj==="ANGRY"||S.adj==="ENORMOUS")n++;
  return n;
}
/* one or two words beside the number, when it is not the plain size of the doer */
function cause(s,S,v,T,m,o,soft){
  var k=1,L=[];function x2(t){k*=2;if(L.indexOf(t)<0)L.push(t);}
  if(!person(S)){
    if(S.w==="SHADOW"&&anyFire(s,S))x2("fire");
    if(S.w==="KING"&&standing(s,"CROWN"))x2("the crown");
  }
  if(v==="EATS"&&standing(s,"MOON"))x2("the moon");
  if(m>1)x2({BURNS:"paper",CUTS:"paper",DROWNS:"fire",BREAKS:"iron",BURIES:"dead"}[v]||"soft");
  if(o.twice)x2(o.why||"a good reason");
  if(k>1)return (k>2?"four times: ":"twice: ")+L.join(", ");
  if(soft)return "\u2212"+soft+": no nerve";
  if(S.w==="MOTH"&&isA(s,T,"PAPER"))return "it is paper";
  if(S.w==="GRAVE"&&s.fx.lost.length)return "a deeper grave";
  if(S.adj==="ANGRY"||S.adj==="ENORMOUS")return "+1: "+low(S.adj);
  if(S.id!=="foe"&&side(S)==="me"&&o.plus)return "+1: "+(s.char==="orator"?"one breath":"a mark");
  return "";
}
function anyFire(s,but){return s.me.fire>0||!!s.foe&&s.foe.fire>0||s.room.some(function(t){return t!==but&&(but===undefined||t.id!==but.id)&&isA(s,t,"FIRE");});}

/* ===================== names, for captions ===================== */
function low(w){return w.toLowerCase();}
function foeName(s){return s.foe.isIt?"IT":"the "+low(s.foe.name);}
function nm(s,e,cap){
  var t;
  if(e.id==="me")t="you";
  else if(e.id==="foe")t=foeName(s);
  else{var W=WORDS[e.w],a=e.adj?low(e.adj)+" ":"";
    t=(e.owner==="foe"?(s.foe&&FOES[s.foe.fid].his?low(FOES[s.foe.fid].his):"its"):W.my||e.mine?"your":"the")+" "+a+low(e.w);}
  return cap?t.charAt(0).toUpperCase()+t.slice(1):t;
}
function plural(s,e){return e.id==="me"||(e.id==="foe"?!!FOES[e.fid].plural:!!WORDS[e.w].plural);}
function vb(s,e,one,many){return plural(s,e)?many||(one==="is"?"are":one==="has"?"have":one==="was"?"were":/(ch|sh|ss)es$/.test(one)?one.slice(0,-2):/ies$/.test(one)?one.slice(0,-3)+"y":one.replace(/s$/,"")):one;}
function their(s,e){return e.id==="me"?"your":e.id==="foe"?low(FOES[e.fid].his):low(WORDS[e.w].his);}
/* {It} {it} {its} {him} in a caption about the foe, whoever that is */
function fp(s,t){var F=FOES[s.foe.fid],L=F.isIt?["IT","IT","its","IT"]:F.plural?["They","they","their","them"]:F.his==="HIS"?["He","he","his","him"]:["It","it","its","it"];
  return t.replace("{It}",L[0]).replace("{it}",L[1]).replace("{its}",L[2]).replace("{him}",L[3]).replace(/\{(\w+)\}/g,function(_,x){return F.plural?(x==="is"?"are":x==="has"?"have":x==="goes"?"go":x.replace(/s$/,"")):x;});}
function loses(s,p,n){return p.id==="me"?"You lose "+n+".":plural(s,p)?"They lose "+n+".":(p.id==="foe"&&s.foe.isIt?"IT":p.id==="foe"&&FOES[p.fid].his==="HIS"?"He":"It")+" loses "+n+".";}
function Cap(t){return t.charAt(0).toUpperCase()+t.slice(1);}
function pro(s,e){return e.id==="me"?"you":e.id==="foe"?(FOES[e.fid].plural?"them":FOES[e.fid].his==="HIS"?"him":s.foe.isIt?"IT":"it"):WORDS[e.w].plural?"them":WORDS[e.w].his==="HER"?"her":WORDS[e.w].his==="HIS"?"him":"it";}

/* ===================== what happens to people and things ===================== */
function over(s){return s.me.hp<=0||s.foe.hp<=0;}
function heal(s,ev,p,n,why){n=Math.min(n,p.max-p.hp);if(n<=0||p.hp<=0)return 0;p.hp+=n;ev.push({e:"heal",to:p.id,n:n,hp:p.hp,text:why||nm(s,p,1)+" "+vb(s,p,"heals")+" "+n+"."});return n;}
/* a reason: something the foe really did to me in this fight */
function grudge(s,k,v,w,my){
  if(s.why.some(function(g){return g.v===v&&g.w===w;}))return;
  s.why.unshift({id:"g"+(++s.fx.gid),v:v,w:w||"",my:!!my,used:false});if(s.why.length>6)s.why.pop();
}
/* n life off a body */
function hit(s,ev,p,n,o){
  o=o||{};if(n<=0||p.hp<=0)return 0;
  var cap=p.id==="foe"&&!o.wed&&TUNE.foes[p.fid]&&TUNE.foes[p.fid].cap,note="";
  if(cap&&o.v&&o.v!=="BURNS"&&n>cap){n=cap;note=" One bat, one blow.";}
  p.hp=Math.max(0,p.hp-n);
  var saved=false;
  if(p.id==="me"&&p.hp<=0&&has(s,"star")){p.hp=1;saved=true;s.marks.splice(s.marks.indexOf("star"),1);s.burnt.push("star");}
  ev.push({e:"hurt",to:p.id,n:n,hp:p.hp,v:o.v||"",by:o.by||"",twice:!!o.twice,why:o.why||"",text:(o.text||nm(s,p,1)+" "+vb(s,p,"loses")+" "+n+".")+note});
  if(saved)ev.push({e:"mark",id:"star",burn:true,text:"See footnote. You stay at 1."});
  if(p.id==="me"&&o.foe)grudge(s,"me",o.v,"",false);
  fire(s,ev,"hurt",p.id);
  if(p.wed&&!o.wed&&!over2(s,p)){
    var q=ent(s,p.wed);
    if(q&&!(q.w==="WIDOW"||p.w==="WIDOW")){p.wed=null;q.wed=null;share(s,ev,q,n);}
  }
  return n;
}
function over2(s,p){return p.id==="me"&&s.me.hp<=0;}
function share(s,ev,q,n){
  if(person(q))hit(s,ev,q,n,{wed:true,why:"married",text:"Married. "+nm(s,q,1)+" "+vb(s,q,"loses")+" "+n+" too."});
  else{ev.push({e:"note",id:q.id,text:"Married. "+nm(s,q,1)+" "+vb(s,q,"goes","go")+" too."});lose(s,ev,q,"gone",null,{wed:true});}
}
function ignite(s,ev,p){
  if(!person(p)||p.fire>=TUNE.fire||raining(s)||isA(s,p,"WATER")||isA(s,p,"IRON"))return;
  var was=p.fire;p.fire=TUNE.fire;if(!was)ev.push({e:"fire",to:p.id,on:true,text:nm(s,p,1)+" "+vb(s,p,"is")+" on fire."});
}
function douse(s,ev,p){if(p.fire){p.fire=0;ev.push({e:"fire",to:p.id,on:false,text:nm(s,p,1)+" "+vb(s,p,"is")+" put out."});}}
/* a thing goes. by = who did it */
function lose(s,ev,t,how,by,o){
  o=o||{};var i=s.room.indexOf(t);if(i<0)return;
  if(t.owner==="me"&&has(s,"semi")&&!s.fx.semi){s.fx.semi=true;ev.push({e:"mark",id:"semi",text:nm(s,t,1)+" "+vb(s,t,"stays")+". The semicolon holds, once."});return;}
  parting(s,ev,t,o.v||"",!!by&&side(by)==="foe");
  if(over(s)&&s.foe.hp<=0&&s.me.hp>0)return; /* it had one last thing to say, and that was enough */
  i=s.room.indexOf(t);if(i<0)return;
  s.room.splice(i,1);s.fx.broke.push(t.w);
  ev.push({e:"gone",id:t.id,how:how,owner:t.owner,by:by?by.id:"",text:nm(s,t,1)+" "+vb(s,t,"is")+" "+how+"."});
  if(t.owner==="me"||t.tile)giveBack(s,t,ev);
  if(t.owner==="me"){
    s.fx.lost.push({w:t.w,adj:t.adj,mine:t.mine,tile:t.tile});
    if(by&&side(by)==="foe"&&o.v)grudge(s,"thing",o.v,t.w,WORDS[t.w].my||t.mine);
  }else if(s.foe.hp>0&&!o.wed&&how!=="stolen"&&by&&side(by)==="me")hit(s,ev,s.foe,TUNE.heldHurts,{why:"it was holding that",text:nm(s,s.foe,1)+" "+vb(s,s.foe,"was")+" holding it. "+loses(s,s.foe,TUNE.heldHurts)});
  unbind(s,t.id);
  s.room.slice().forEach(function(c){if(c.w==="CROW"&&c.owner==="me"&&c!==t)heal(s,ev,s.me,TUNE.crow,"The crow brings you something. You heal "+TUNE.crow+".");});
  if(t.w==="HEART"&&t.owner==="me")hit(s,ev,s.me,TUNE.heartBreak,{text:"That was your heart. You lose "+TUNE.heartBreak+"."});
  if(t.w==="NAME"&&t.owner==="me"){s.me.hidden=true;ev.push({e:"note",id:"me",text:"Nobody knows who you are. For a turn."});}
  if(t.wed&&!o.wed){var q=ent(s,t.wed);if(q&&q.wed===t.id)q.wed=null;if(q&&q.w!=="WIDOW"&&t.w!=="WIDOW")share(s,ev,q,Math.max(1,o.n||2));}
  if(t.owner==="me")fire(s,ev,"lost","me");
}
function unbind(s,id){[s.me,s.foe].concat(s.room).forEach(function(x){if(!x)return;if(x.love&&x.love.to===id)x.love=null;if(x.hate===id)x.hate=null;});}
function giveBack(s,t,ev){
  if(!t.tile)return;var h={id:t.tile,w:t.word||t.w};
  if(t.w==="GHOST"&&t.owner==="me"){s.hand=s.hand.concat([h]);ev.push({e:"back",ids:[h.id],w:h.w,text:"The ghost is back in your hand."});}else s.disc=s.disc.concat([h]);
}
/* a thing walks in. Four places; the oldest leaves */
function come(s,ev,np,own,keep){
  var w=np.w,t=ent(s,w);
  if(!t){
    var max=own==="me"?TUNE.places:TUNE.itPlaces,L=s.room.filter(function(x){return x.owner===own;});
    while(L.length>=max){
      var old=L.filter(function(x){return keep.indexOf(x.id)<0;}),x=old.filter(function(x){return !x.mine;})[0]||old[0];if(!x)break;
      s.room.splice(s.room.indexOf(x),1);giveBack(s,x,ev);unbind(s,x.id);if(x.wed){var q=ent(s,x.wed);if(q)q.wed=null;}
      ev.push({e:"leave",id:x.id,text:nm(s,x,1)+" "+vb(s,x,"leaves")+". No room."});
      L=s.room.filter(function(x){return x.owner===own;});
    }
    t={id:w,w:w,adj:null,as:null,owner:own,mine:!!np.home,love:null,hate:null,wed:null,line:null,slip:w==="RAT",tile:np.tile||null,word:np.word||w};
    s.room.push(t);
    ev.push({e:"come",id:w,owner:own,text:ARRIVE(s,t)});
    if(w==="RAIN")[s.me,s.foe].forEach(function(p){douse(s,ev,p);});
    if(w==="KEY"&&own==="me")release(s,ev);
  }else if(np.tile&&t.tile!==np.tile)s.disc=s.disc.concat([{id:np.tile,w:np.word||w}]);
  if(np.call&&t.adj!==np.call){t.adj=np.call;if(np.call==="ENORMOUS")t.slip=true;ev.push({e:"adj",id:t.id,adj:np.call,text:Cap(nm(s,t))+"."});}
  return t;
}
function ARRIVE(s,t){var a=nm(s,t,1);return t.owner==="foe"?a+". From somewhere.":WORDS[t.w].sky?{RIVER:"A river comes through the wall.",RAIN:"It starts to rain. Indoors.",STORM:"A storm finds the room.",MOON:"The moon comes down to look."}[t.w]:t.w==="GRAVE"?"The floor opens.":a+" "+vb(s,t,"is")+" here.";}
/* everything the foe took comes back */
function release(s,ev){
  var n=0;
  s.room.filter(function(t){return t.owner==="foe"&&t.took;}).forEach(function(t){
    if(over(s))return;var full=mine(s).length>=TUNE.places;n++;t.owner="me";delete t.took;ev.push({e:"steal",id:t.id,to:"me",out:true,text:nm(s,t,1)+" "+vb(s,t,"climbs")+" out."});
    if(full){s.room.splice(s.room.indexOf(t),1);giveBack(s,t,ev);unbind(s,t.id);if(t.wed){var q=ent(s,t.wed);if(q)q.wed=null;}ev.push({e:"leave",id:t.id,text:nm(s,t,1)+" "+vb(s,t,"leaves")+". No room."});}
    hit(s,ev,s.foe,1,{});});
  (s.foe.belly||[]).splice(0).forEach(function(b){
    if(ent(s,b.w)||mine(s).length>=TUNE.places)return;n++;
    var i=s.disc.map(function(h){return h.id;}).indexOf(b.tile);if(i<0)return;s.disc=s.disc.filter(function(h){return h.id!==b.tile;});
    s.room.push({id:b.w,w:b.w,adj:b.adj,as:null,owner:"me",mine:!!b.mine,love:null,hate:null,wed:null,line:null,slip:false,tile:b.tile,word:b.w});
    ev.push({e:"come",id:b.w,owner:"me",out:true,text:nm(s,ent(s,b.w),1)+" "+vb(s,ent(s,b.w),"climbs")+" out of it."});hit(s,ev,s.foe,2,{});});
  if(s.foe.words&&s.foe.words.length){s.hand=s.hand.concat(s.foe.words.map(function(h){return {id:h.id,w:h.w};}));ev.push({e:"back",ids:s.foe.words.map(function(h){return h.id;}),text:"Your words come back out."});s.foe.words=[];n++;}
  if(!n)ev.push({e:"note",id:"KEY",text:"Nothing of yours is locked up. Yet."});
}
/* the foe will not get to speak. Never two turns running */
function stop(s,ev,how,text){
  var f=s.foe;if(f.stop)return;
  if(f.wary){ev.push({e:"note",id:"foe",text:nm(s,f,1)+" "+vb(s,f,"is")+" ready for that now."});return;}
  f.stop=how;ev.push({e:"stop",how:how,text:text});
}

/* ---------- S does v to O, and common sense does the rest ---------- */
var DRY={
  BURNS:["{S} {is} not that warm.","{S} {smokes} a little.","{S} {has} no matches."],
  DROWNS:["{S} {has} no water.","{S} {spits}. It is not enough.","{S} {is} bone dry."],
  EATS:["{S} {has} no mouth.","{S} {licks} it, somehow.","{S} {is} not hungry. Ever."],
  CUTS:["{S} {has} no edge.","{S} {is} rather blunt.","{S} {leaves} a dent. In itself."],
  BREAKS:["{S} {pushes}. Nothing breaks.","{S} {is} too soft for that.","{S} {knocks} politely."],
  BURIES:["{S} {has} no spade.","{S} {throws} a little dust.","{S} {is} not a gravedigger."],
  STEALS:["{S} {has} no pockets.","{S} {has} no hands.","{S} {is} too honest."]
};
/* what mine say when they are asked for something they are not */
var DRYNOUN={
  NAME:["It is only a name.","Your name is mentioned. That is all.","Your name sounds good. It does nothing."],
  TEETH:["Your teeth chatter.","Your teeth only know one thing.","Your teeth grind. Nothing else."],
  MOTHER:["Your mother says no.","Your mother gives it a look.","Not in your mother's house."],
  SHADOW:["Your shadow is mostly an outline.","Your shadow falls on it. Softly.","Your shadow only copies you."],
  TONGUE:["Your tongue is all talk.","Your tongue clicks.","Your tongue ties itself."],
  HEART:["Your heart is not in it.","Your heart skips a beat.","Your heart is too soft."],
  HAND:["Your hand waves.","Your hand has nothing to use.","Your hand points at it. Rudely."],
  EYE:["Your eye looks daggers. Only looks.","Your eye blinks.","Your eye sees no way to."],
  DOG:["The dog wants to play.","The dog sits. Wrong trick.","The dog fetches a stick."],
  WOLF:["The wolf howls instead.","The wolf only knows one way.","The wolf looks insulted."],
  RAT:["The rat has other business.","The rat pretends not to hear.","The rat squeaks something rude."],
  MOTH:["The moth does its best.","The moth bumps into it.","The moth asks for a lamp."],
  CROW:["The crow laughs at you.","The crow would rather have something shiny.","The crow says your line. Badly."],
  KING:["The king has people for that.","The king signs a decree.","The king does not do that personally."],
  WITCH:["The witch only does curses.","The witch rolls her eyes.","The witch is on her break."],
  WIDOW:["The widow has other plans.","The widow has done that before.","The widow adjusts her veil."],
  GHOST:["The ghost goes straight through.","The ghost says boo.","The ghost forgot how that works."],
  CANDLE:["The candle flickers. That is all.","The candle drips on the floor.","The candle has one idea. Not this."],
  KNIFE:["That is not what a knife does.","The knife is sharp, not clever.","The knife lies there, pointing."],
  LETTER:["The letter only says it will.","The letter threatens to.","The letter regrets to inform you."],
  BELL:["The bell only knows one trick.","Ding. Nothing.","The bell strikes one. Not it."],
  KEY:["The key fits nothing here.","The key is for doors.","Wrong key."],
  COFFIN:["The coffin is patient.","The coffin just stands open.","The coffin creaks. Later, it says."],
  CROWN:["The crown just sits there. Royally.","A crown never lifts a finger.","The crown expects others to do it."],
  MIRROR:["The mirror only looks like it.","The mirror does what you do. Nothing.","The mirror shows you failing."],
  ROPE:["The rope lies there.","The rope is at its end.","It is a rope. It hangs around."],
  HAMMER:["The hammer sees only nails.","The hammer waits for a nail.","Wrong tool. It is a hammer."],
  BREAD:["It is bread.","Still bread.","The bread rises. That is all."],
  DOLL:["The doll stares.","The doll falls over.","The doll smiles. It always does."],
  BONE:["The bone just lies there.","The bone was braver once.","It is a bone. It is resting."],
  RIVER:["The river tries. It is a river.","The river runs past.","The river has somewhere to be."],
  RAIN:["The rain tries. It is rain.","The rain gets everybody wet. Nothing else.","The rain is not that kind of rain."],
  STORM:["The storm passes over.","The storm makes a scene.","Thunder. Nothing after it."],
  MOON:["The moon is a long way off.","The moon looks down on that.","The moon hides behind something."],
  FIRE:["The fire only knows one word.","The fire crackles. Not what you asked.","Fire does one thing. Not this."],
  GRAVE:["The grave can wait.","The grave just yawns.","It is a hole. It does hole things."]
};
/* no chance here: the same words twice in one turn fail the same way, tomorrow they fail differently */
function turnPick(s,L,k){return L[(s.fx.salt+s.fx.turn*7+(k||0))%L.length];}
function dryLine(s,S,v){
  if(!person(S)&&!S.adj&&!S.as&&S.owner==="me"&&v!=="STEALS"&&s.cx.who==="me")return turnPick(s,DRYNOUN[S.w],v.length);
  var L=DRY[v];if(s.cx.who==="foe")L=L.filter(function(t){return t.indexOf(". ")<0;});
  return turnPick(s,L,S.id.length).replace("{S}",nm(s,S,1)).replace(/\{(\w+)\}/g,function(_,x){return vb(s,S,x);}).replace("In itself",S.id==="me"?"In yourself":plural(s,S)?"In themselves":"In itself");
}
function immune(s,v,T,S){
  var t=nm(s,T,1);
  if(T.id==="foe"&&FOES[T.fid].isIt&&!T.adj&&!(v==="BURNS"&&raining(s)))return turnPick(s,["IT is made of that.","IT likes that. More, please.","That is what IT is."]);
  if(T.id==="foe"&&T.no===v)return "It said so: nobody "+low(v)+" it.";
  if(sky(s,T))return {RIVER:"It is a river. It closes over.",RAIN:"It is rain. It goes on.",STORM:"The storm does not notice.",MOON:"It is the moon. Aim higher."}[T.as||T.w]||"It does not notice.";
  if(v==="BURNS")return raining(s)?"Nothing burns in this rain.":isA(s,T,"FIRE")?t+" "+vb(s,T,"is")+" already burning.":isA(s,T,"WATER")?t+" "+vb(s,T,"is")+" too wet to burn.":t+" "+vb(s,T,"does","do")+" not burn.";
  if(v==="DROWNS")return isA(s,T,"WATER")?t+" "+vb(s,T,"is")+" wet already.":t+" "+vb(s,T,"sinks")+", and "+vb(s,T,"walks")+" back out.";
  if(v==="EATS")return isA(s,T,"IRON")?nm(s,S,1)+" "+vb(s,S,"breaks")+" a tooth on "+nm(s,T)+".":"There is nothing there to eat.";
  return isA(s,T,"IRON")?"It only makes a noise.":"There is nothing there to hit.";
}
function guardOf(s,O,S){
  var L=[s.foe,s.me].concat(s.room).filter(function(x){return x&&x!==S&&x!==O&&x.love&&x.love.to===O.id&&(!person(x)||x.hp>0);});
  if(L.length)return L[0];
  if(O.id==="me"){var d=ent(s,"DOLL");if(d&&d!==S&&d.owner==="me"&&!d.as)return d;}
  if(O.id==="foe"&&S&&side(S)!=="foe"){return null;}
  return null;
}
function how(v){return WORDS[v].pp;}
/* returns true if something came of it */
function harm(s,ev,S,v,O,o){
  o=o||{};var T=O,n,m,g,thr=0;
  if(s.cx.who==="foe"&&s.foe.isIt&&!o.back&&!o.hated&&(O.id==="me"||O.owner==="me")&&S.id!=="me"){ /* hate gets between IT and whatever IT aims at */
    var X=[s.me].concat(s.room).filter(function(q){return q!==S&&(q.hate==="foe"||s.foe.hate===q.id);})[0];
    if(X){X.hate=null;s.foe.hate=null;
      if(X!==O)ev.push({e:"instead",id:X.id,text:nm(s,S,1)+" "+vb(s,S,"goes","go")+" for "+nm(s,X)+" instead."});
      harm(s,ev,S,v,X,Object.assign({},o,{hated:true}));strike(s,ev,X);return true;}
  }
  if(S.love&&S.love.to===O.id&&S!==O){
    ev.push({e:"refuse",id:S.id,text:nm(s,S,1)+" "+vb(s,S,"will")+" not touch "+nm(s,O)+"."});if(person(S))S.love=null;return false;}
  if(!can(s,S,v)){ev.push({e:"fizzle",id:S.id,v:v,text:dryLine(s,S,v)});
    if(S.id==="foe"&&s.cx.who==="foe"&&S.adj&&!S.as){S.adj=null;ev.push({e:"adj",id:"foe",adj:"",text:nm(s,S,1)+" "+vb(s,S,"remembers")+" what "+(plural(s,S)?"they are":"it is")+"."});}
    return false;}
  if(O.id==="me"&&s.me.hidden&&side(S)==="foe"){s.me.hidden=false;ev.push({e:"miss",id:S.id,text:nm(s,S,1)+" "+vb(s,S,"asks")+" for you by name. Nobody answers."});return false;}
  var soft=s.cx.who==="foe"&&!o.back&&!o.line&&side(O)==="me"?s.foe.weak+s.foe.calm:0;
  function nerve(){ev.push({e:"miss",id:S.id,text:nm(s,S,1)+" "+vb(s,S,"loses")+" "+their(s,S)+" nerve."});return false;}
  if(soft){
    s.foe.weak=0;s.foe.calm=0;
    if(power(s,S,v,O)*Math.max(1,weigh(s,v,O))*(o.twice?2:1)+(o.plus||0)<=soft)return nerve();
  }
  if(S!==O&&S.w!=="GHOST"){
    g=guardOf(s,O,S);
    if(g){
      ev.push({e:"guard",id:g.id,to:O.id,text:nm(s,g,1)+" "+vb(s,g,"steps")+" in front."});
      if(g.love&&g.love.to===O.id&&--g.love.n<=0)g.love=null;T=g;
      if(S.id==="foe"&&S.fid==="boulder")thr=2;
    }
  }
  if(!person(T)&&T.w==="KING"&&S!==T){
    var pawn=s.room.filter(function(x){return x!==T&&x!==S&&x.owner===T.owner&&weigh(s,v,x)>0;})[0];
    if(pawn){ev.push({e:"guard",id:pawn.id,to:T.id,text:"The king lets "+nm(s,pawn)+" take it."});T=pawn;}
  }
  n=power(s,S,v,T);
  if(!person(T)&&T.w==="BELL"&&S!==T&&s.fx.lost.length)ring(s,ev,T);
  if(!person(T)&&T.w==="ROPE"&&S.id==="foe"&&T.owner==="me")stop(s,ev,"tied",nm(s,S,1)+" "+vb(s,S,"is")+" tangled in the rope.");
  if(!person(T)&&T.w==="MIRROR"&&S!==T&&!T.as){
    ev.push({e:"return",id:T.id,to:S.id,text:"The mirror sends it back."});
    lose(s,ev,T,"broken",S,{v:v,n:n});
    if(person(S)){m=weigh(s,v,S);hit(s,ev,S,Math.max(1,n*Math.max(1,m)-soft),{v:v,by:"MIRROR",why:"the mirror"});}else if(ent(s,S.id))lose(s,ev,S,how(v),null,{v:v});
    return true;
  }
  if(!person(T)&&T.w==="DOLL"&&T.as==="foe"&&side(S)==="me"){ /* it is the foe now, and it is made of rags */
    m=Math.max(1,weigh(s,v,Object.assign({},T,{as:null})));n=n*m*(o.twice?2:1);
    ev.push({e:"note",id:T.id,text:"The doll is "+pro(s,s.foe)+". "+nm(s,s.foe,1)+" "+vb(s,s.foe,"feels")+" it."});
    hit(s,ev,s.foe,n,{v:v,by:S.id,twice:m>1,why:"the doll"});if(v==="BURNS")ignite(s,ev,s.foe);return true;
  }
  m=weigh(s,v,T);
  if(m===0&&T.id==="foe"&&T.no===v&&S.w==="HAMMER"){T.no="";m=weigh(s,v,T);ev.push({e:"note",id:"HAMMER",text:"The hammer does not take no."});}
  if(m===0){
    ev.push({e:"immune",id:T.id,v:v,by:S.id,text:immune(s,v,T,S)});
    if(v==="EATS"&&S.id==="foe"&&!S.isIt&&isA(s,T,"IRON")&&S.shy.indexOf("IRON")<0)S.shy.push("IRON");
    if(v==="EATS"&&isA(s,T,"IRON")&&person(S))hit(s,ev,S,TUNE.tooth,{text:nm(s,S,1)+" "+vb(s,S,"loses")+" "+TUNE.tooth+"."});
    if(T.id==="me"&&T.adj)T.adj=null;
    return false;
  }
  n=n*m*(o.twice?2:1)+(o.plus||0);
  if(soft){n-=soft;if(n<=0)return nerve();}
  var why=cause(s,S,v,T,m,o,soft);
  var nats=natures(s,T),flesh=nats.indexOf("PAPER")<0&&nats.indexOf("DEAD")<0;
  if(person(T)){
    hit(s,ev,T,n,{v:v,by:S.id,twice:m>1,foe:side(S)==="foe",why:why});
    if(v==="BURNS"){ignite(s,ev,T);fire(s,ev,"burn","");}
    if(v==="DROWNS"){douse(s,ev,T);if(T.id==="foe"&&T.hp>0&&!T.weak){T.weak=1;ev.push({e:"note",id:"foe",text:nm(s,T,1)+" "+vb(s,T,"coughs")+". Next blow \u22121."});}}
    if(v==="EATS"){
      feed(s,ev,S,T,flesh);
      if((nats.indexOf("FIRE")>=0||T.fire)&&person(S)&&S!==T){hit(s,ev,S,TUNE.hot,{text:nm(s,S,1)+" "+vb(s,S,"burns")+" "+their(s,S)+" mouth. "+loses(s,S,TUNE.hot)});}
    }
    if(T.id==="me"&&T.adj&&S.id==="foe"&&isA(s,T,"FIRE")){T.adj=null;}
    if(S.w==="COFFIN"&&v==="BURIES"&&T.id==="foe"&&T.hp>0)stop(s,ev,"shut",fp(s,"The lid closes on {him}."));
  }else{
    if(T.slip){T.slip=false;ev.push({e:"slip",id:T.id,text:T.w==="RAT"?"The rat slips away from it.":nm(s,T,1)+" "+vb(s,T,"barely notices","barely notice")+"."});}
    else if(T===g&&g.love&&g.love.to===O.id)ev.push({e:"stands",id:T.id,text:nm(s,T,1)+" "+vb(s,T,"does","do")+" not move."});
    else{
      var was={fire:nats.indexOf("FIRE")>=0,blade:nats.indexOf("BLADE")>=0,adj:mainAdj(s,T),w:T.w,tile:T.tile,mine:T.mine,tadj:T.adj,own:T.owner};
      lose(s,ev,T,how(v),S,{v:v,n:n});
      if(v==="BURNS")fire(s,ev,"burn","");
      if(v==="EATS"&&!ent(s,T.id))swallow(s,ev,S,was,T);
      if(v==="CUTS"&&was.w==="LETTER"&&person(S)&&S.id!=="me")news(s,ev,S);
      if(v==="BURNS"&&was.own==="foe"&&s.foe.hp>0)ignite(s,ev,s.foe);
    }
    if(thr&&O.id==="me"&&n>thr){ev.push({e:"note",id:S.id,text:"It keeps rolling."});hit(s,ev,s.me,n-thr,{v:v,by:S.id,foe:true});}
  }
  if(S.w==="FIRE"&&v==="BURNS")s.room.filter(function(t){return t!==S&&isA(s,t,"PAPER");}).forEach(function(t){if(ent(s,t.id))lose(s,ev,t,"burned too",S,{v:v});});
  if(S.w==="STORM"){var pr=mine(s).filter(function(t){return t!==S&&!body(t,s).sky;})[0];if(pr)lose(s,ev,pr,"blown away",S,{});}
  if(g&&g.w==="DOG"&&S!==g&&!over(s)){ev.push({e:"back2",id:"DOG",to:S.id,text:"The dog bites back."});if(person(S)){if(weigh(s,"EATS",S))hit(s,ev,S,body(g,s).n+(g.adj==="ANGRY"?1:0),{v:"EATS",by:"DOG",why:"the dog"});}else if(ent(s,S.id)&&weigh(s,"EATS",S))lose(s,ev,S,"eaten",g,{v:"EATS"});}
  return true;
}
function mainAdj(s,t){if(t.adj&&WORDS[t.adj].nat)return t.adj;var n=body(t,s).nat[0];return n?NATURES[n].adj:null;}
function news(s,ev,p){hit(s,ev,p,TUNE.news,{text:"It was bad news. "+nm(s,p,1)+" "+vb(s,p,"loses")+" "+TUNE.news+"."});}
function feed(s,ev,S,T,flesh){
  if(!flesh&&T&&person(T))flesh=true;if(!flesh)return;
  if(side(S)==="me")heal(s,ev,s.me,S.w==="TEETH"?TUNE.teethFeed:TUNE.feed);
}
/* what became of the one who ate it */
function swallow(s,ev,S,was,T){
  if(was.w==="BREAD"){if(side(S)==="me"&&S.id==="me")heal(s,ev,s.me,TUNE.bread);else if(S.id==="foe")heal(s,ev,s.foe,2);else heal(s,ev,s.me,2);}
  else feed(s,ev,S,null,!was.adj);
  if(person(S)){
    if(was.w==="LETTER")news(s,ev,S);
    if(S.id==="foe"&&!S.isIt)[["fire","FIRE"],["blade","BLADE"]].forEach(function(q){if(was[q[0]]&&S.shy.indexOf(q[1])<0)S.shy.push(q[1]);});
    if(was.fire){hit(s,ev,S,TUNE.hot,{text:nm(s,S,1)+" "+vb(s,S,"swallows")+" the fire. "+loses(s,S,TUNE.hot)});ignite(s,ev,S);}
    if(was.blade)hit(s,ev,S,TUNE.blade,{text:nm(s,S,1)+" "+vb(s,S,"swallows")+" the blade. "+loses(s,S,TUNE.blade)});
    if(S.id==="foe"&&S.fid==="slime"){
      (S.belly=S.belly||[]).push({w:was.w,adj:was.tadj,tile:was.tile,mine:was.mine});
      if(was.adj&&S.hp>0&&S.adj!==was.adj&&was.adj!=="HUNGRY"&&was.adj!=="BURNING"){S.adj=was.adj;ev.push({e:"adj",id:"foe",adj:was.adj,text:"It is a "+low(was.adj)+" slime now."});}
    }
  }else if(ent(s,S.id)&&was.adj&&was.adj!==S.adj){S.adj=was.adj;ev.push({e:"adj",id:S.id,adj:was.adj,text:"You are what you eat: "+nm(s,S)+"."});}
}
function ring(s,ev,bell){
  var L=s.fx.lost,b=null;while(L.length&&!b){b=L.pop();if(ent(s,b.w)||b.w==="BELL")b=null;}
  if(!b)return;
  ev.push({e:"ring",id:"BELL",text:"The bell rings."});
  if(b.tile){var q=s.disc.concat(s.hand).filter(function(h){return h.id===b.tile;})[0];if(!q)b.tile=null;else{s.disc=s.disc.filter(function(h){return h.id!==b.tile;});s.hand=s.hand.filter(function(h){return h.id!==b.tile;});}}
  if(mine(s).length>=TUNE.places)return;
  var t={id:b.w,w:b.w,adj:b.adj,as:null,owner:"me",mine:!!b.mine,love:null,hate:null,wed:null,line:null,slip:false,tile:b.tile,word:b.w};
  s.room.push(t);ev.push({e:"come",id:t.id,owner:"me",text:nm(s,t,1)+" "+vb(s,t,"wakes")+" up."});
}

/* ---------- the verbs that are not harm ---------- */
function bond(s,ev,S,v,O,o){
  var a=nm(s,S,1),b=O===S?"":nm(s,O),q;
  if(v==="LOVES"){
    if(S.hate===O.id)S.hate=null;
    S.love={to:O.id,n:(S.w==="MOTHER"?2:1)*(o.twice?2:1)};
    ev.push({e:"love",id:S.id,to:O.id,text:a+" "+vb(s,S,"loves")+" "+b+"."});return true;}
  if(v==="HATES"){
    if(S.love&&S.love.to===O.id)S.love=null;S.hate=O.id;
    ev.push({e:"hate",id:S.id,to:O.id,text:a+" and "+b+" want each other's blood."});return true;}
  if(v==="MARRIES"){
    [S,O].forEach(function(x){if(x.wed){q=ent(s,x.wed);if(q)q.wed=null;}});S.wed=O.id;O.wed=S.id;
    ev.push({e:"wed",id:S.id,to:O.id,text:a+" and "+b+" are married."});return true;}
  if(v==="KISSES")return kiss(s,ev,S,O,o);
  if(v==="BECOMES"){
    S.as=O.id==="foe"?"foe":O.id==="me"?"me":O.as||O.w;if(person(S))S.asLeft=S.id==="me"?2:1;
    ev.push({e:"become",id:S.id,to:O.id,text:a+" "+vb(s,S,"is")+" now "+(O.id==="me"?"you":O.id==="foe"?foeName(s):(WORDS[O.w].plural?"":/^[AEIOU]/.test(O.w)?"an ":"a ")+low(O.w))+"."});return true;}
  if(v==="STEALS")return steal(s,ev,S,O);
}
/* what it is now, and what that is good for: on a thing of mine, on the foe */
var NOW={FIRE:["burning",". {They} can burn others",""],WATER:["wet through",". {They} can drown others",". No fire will take"],BLADE:["sharp",". {They} can cut",""],IRON:["iron",". Only breaking hurts it",". Breaking hurts twice"],
  DEAD:["dead",". {They} can bury",". Burying hurts twice"],PAPER:["paper",". Handle with care",". Fire and knives hurt twice"],MOUTH:["hungry",". {They} can eat",""]};
function kiss(s,ev,S,O,o){
  var N=natures(s,S),n=S.adj&&WORDS[S.adj].nat||N[0]||"",a=nm(s,S,1),bare=nm(s,Object.assign({},O,{adj:null}),1);
  ev.push({e:"kiss",id:S.id,to:O.id,text:a+" "+vb(s,S,"kisses")+" "+nm(s,O)+"."});
  if(S.w==="WITCH"&&O.id==="foe"){stop(s,ev,"toad",nm(s,O,1)+(plural(s,O)?" are toads":" is a toad")+". For a turn.");return true;}
  if(n&&!person(O)&&isA(s,O,n)){ev.push({e:"fizzle",id:S.id,v:"KISSES",text:"It was nice. Nothing happens."});return false;}
  if(n&&n!=="MOUTH"||n==="MOUTH"&&!person(O)){
    if(n==="FIRE"&&person(O)){if(raining(s)||isA(s,O,"WATER")||isA(s,O,"IRON")){ev.push({e:"immune",id:O.id,v:"BURNS",text:immune(s,"BURNS",O,S)});return false;}if(O.id==="foe"){ignite(s,ev,O);return true;}}
    if(!person(O)&&sky(s,O)){ev.push({e:"fizzle",id:S.id,v:"KISSES",text:"It does not notice."});return false;}
    O.adj=NATURES[n].adj;if(O.id==="me")O.adjLeft=2;
    if(n==="WATER"&&person(O))douse(s,ev,O);
    ev.push({e:"adj",id:O.id,adj:O.adj,text:O.id==="me"?"You are "+{FIRE:"burning",WATER:"wet through",BLADE:"sharp",IRON:"iron",DEAD:"dead inside",PAPER:"paper"}[n]+".":bare+" "+vb(s,O,"is")+" "+NOW[n][0]+" now"+NOW[n][O.id==="foe"?2:1].replace("{They}",O.id!=="foe"&&WORDS[O.w].plural?"They":"It")+"."});
    return true;
  }
  if(O.id==="me"){heal(s,ev,s.me,TUNE.kiss*(o.twice?2:1));return true;}
  if(O.id==="foe"){if(side(S)==="foe"){heal(s,ev,O,TUNE.kiss);return true;}O.calm=TUNE.calm*(o.twice?2:1);ev.push({e:"note",id:"foe",text:nm(s,O,1)+" "+vb(s,O,"blushes")+". Next blow \u2212"+O.calm+"."});return true;}
  ev.push({e:"fizzle",id:S.id,v:"KISSES",text:"It was nice. Nothing happens."});return false;
}
function steal(s,ev,S,O){
  var own=side(S)==="foe"?"foe":"me",a=nm(s,S,1);
  if(!can(s,S,"STEALS")){ev.push({e:"fizzle",id:S.id,v:"STEALS",text:dryLine(s,S,"STEALS")});return false;}
  if(person(O)){
    if(O.id==="foe"){
      if(s.foe.wary||s.foe.stop){stop(s,ev,"robbed","");return false;}
      var p=s.foe.isIt?s.foe.next&&s.foe.next.x.c[0].v:(plan(s).acts[0]||{}).v||foeDef(s).verb;
      if(!s.dry)s.hand=s.hand.concat([{id:"x"+(++s.fx.gid),w:p,loan:true}]);
      ev.push({e:"word",w:p,to:"me",text:a+" "+vb(s,S,"takes")+" "+p+fp(s," out of {its} mouth.")});
      stop(s,ev,"robbed",fp(s,"{It} {has} nothing left to say."));return true;
    }
    if(s.cx.pocket){ /* chosen beforehand, so that a preview never lies */
      var h=s.hand.filter(function(x){return x.id===s.foe.eyes;})[0]||s.hand[0];if(h){s.hand=s.hand.filter(function(x){return x!==h;});(s.foe.words=s.foe.words||[]).push({id:h.id,w:h.w});ev.push({e:"word",id:h.id,w:h.w,to:"foe",text:"It has your "+h.w+"."});grudge(s,"word","STEALS",h.w,true);}}
    return true;
  }
  if(O.owner===own){ev.push({e:"fizzle",id:S.id,v:"STEALS",text:nm(s,S,1)+" already "+vb(s,S,"has")+" it."});return false;}
  if(own==="foe"){
    if(S.love&&S.love.to===O.id){ev.push({e:"refuse",id:S.id,text:nm(s,S,1)+" "+vb(s,S,"will")+" not touch "+nm(s,O)+"."});if(person(S))S.love=null;return false;}
    var g=guardOf(s,O,S);
    if(g){if(--g.love.n<=0)g.love=null;ev.push({e:"guard",id:g.id,to:O.id,text:nm(s,g,1)+" "+vb(s,g,"slaps")+" "+(person(S)?their(s,S)+" hand":nm(s,S))+" away."});return false;}
    parting(s,ev,O,"STEALS",true);if(over(s)||!ent(s,O.id))return true;
  }
  O.love=null;O.hate=null;O.line=null;
  O.owner=own;if(own==="foe")O.took=true;else delete O.took;
  ev.push({e:"steal",id:O.id,by:S.id,to:own,text:a+" "+vb(s,S,"takes")+" "+(WORDS[O.w].my?"your ":"the ")+low(O.w)+"."});
  if(own==="me")while(mine(s).length>TUNE.places){var x=mine(s).filter(function(t){return t!==O;})[0];s.room.splice(s.room.indexOf(x),1);giveBack(s,x,ev);unbind(s,x.id);ev.push({e:"leave",id:x.id,text:nm(s,x,1)+" "+vb(s,x,"leaves")+". No room."});}
  if(own==="foe"){
    var held=s.room.filter(function(t){return t.owner==="foe"&&t!==O;});
    while(held.length>=TUNE.pockets){var d=held.shift();s.room.splice(s.room.indexOf(d),1);giveBack(s,d,ev);unbind(s,d.id);if(d.wed){var dw=ent(s,d.wed);if(dw)dw.wed=null;}ev.push({e:"leave",id:d.id,text:nm(s,s.foe,1)+" "+vb(s,s.foe,"drops")+" the "+low(d.w)+". Full pockets."});}
    grudge(s,"thing","STEALS",O.w,WORDS[O.w].my||O.mine);unbind(s,O.id);
    if(person(S)){
      if(S.id==="foe"&&!S.isIt)["FIRE","BLADE"].forEach(function(q){if(isA(s,O,q)&&S.shy.indexOf(q)<0)S.shy.push(q);});
      if(isA(s,O,"FIRE")){hit(s,ev,S,TUNE.hot,{text:nm(s,S,1)+" "+vb(s,S,"burns")+" "+their(s,S)+" fingers. "+loses(s,S,TUNE.hot)});ignite(s,ev,S);}
      if(isA(s,O,"BLADE"))hit(s,ev,S,TUNE.blade,{text:nm(s,S,1)+" "+vb(s,S,"holds")+" the wrong end. "+loses(s,S,TUNE.blade)});
      if(O.w==="LETTER")news(s,ev,S);
    }
    fire(s,ev,"lost","me");
  }
  return true;
}

/* ---------- WHENEVER: lines that stand over their doer ---------- */
/* k: "act" the other side does v · "hurt" my side is hurt · "burn" anything burns · "lost" my side loses a thing · "speak" my side has spoken */
function goes(s,ev,t,L,last){
  var O=L.o.map(function(id){return ent(s,id);}).filter(Boolean);if(!O.length)return;
  L.used=true;if(L.left<99)L.left--; /* 99: for good */
  ev.push({e:"goes",id:t.id,left:L.left,last:!!last,text:(last?"One last thing. ":"")+L.text+"."});
  s.cx.deep=(s.cx.deep||0)+1;var n0=s.cx.n;s.cx.n=undefined;
  O.forEach(function(o){if(over(s)||!ent(s,o.id)||!ent(s,t.id))return;if(isHarm(L.v))harm(s,ev,t,L.v,o,{plus:L.plus||0,line:true});else bond(s,ev,t,L.v,o,{});});
  s.cx.n=n0;s.cx.deep--;
}
/* my thing is being eaten or taken, and that is just what it was waiting for: it does it, then it goes */
function parting(s,ev,t,v,done){
  var L=t.line,w;if(!L||L.used||L.by!=="me"||t.owner!=="me"||over(s))return;w=L.when;
  if(w.k==="lost"||w.k==="act"&&done&&w.v===v||w.k==="burn"&&v==="BURNS")goes(s,ev,t,L,true);
}
function fire(s,ev,k,who,v){
  if(s.phase!=="fight"&&!s.dry||s.cx.deep>3)return;
  s.room.slice().forEach(function(t){
    var L=t.line;if(!L||L.used||!ent(s,t.id)||over(s))return;
    var own=L.by,w=L.when;
    if(w.k!==k)return;
    if(k==="act"&&(who===own||(own==="me"&&w.v!==v)))return;
    if((k==="hurt"||k==="lost"||k==="speak")&&who!==own)return;
    goes(s,ev,t,L);
    if(L.left<=0&&t.line===L){t.line=null;ev.push({e:"lineEnd",id:t.id,text:nm(s,t,1)+" "+vb(s,t,"has")+" said enough."});}
  });
}

/* ===================== a sentence comes true =====================
   x {c:[{s:[np],v,o:[np],same}], j:""|"AND"|"WHENEVER"|"BECAUSE", t:trigger, g:reason}   np {r:"me"|"foe"|"thing", w, adj, call, my, tile} */
function run(s,ev,x,who,o){
  o=o||{};s.cx={who:who,deep:0,n:o.n,pocket:o.pocket};
  var other=who==="me"?"foe":"me",keep=[],did=false;
  x.c.forEach(function(c){c.s.concat(c.o).forEach(function(n){if(n.r==="thing")keep.push(n.w);});});
  var twice=x.j==="BECAUSE"&&x.g&&x.g.good!==false,plus=o.plus||0;
  if(who==="me"){
    if(x.j&&s.char==="orator")plus+=TUNE.bossJoint;
    if(x.j==="AND"&&has(s,"amp"))plus++;
  }
  if(x.j==="BECAUSE"&&x.g)ev.push({e:"reason",good:twice,text:twice?"A good reason. Twice as hard.":"Nobody remembers that. It counts once."});
  /* one breath: a thing that went in the first half does not come back for the second */
  var been={};if(who==="foe")s.fx.broke.forEach(function(w){been[w]=3;});
  function bring(n){
    if(n.r!=="thing")return ent(s,n.r);
    if(been[n.w]===3&&!ent(s,n.w)){been[n.w]=2;ev.push({e:"miss",id:n.w,text:nm(s,s.foe,1)+" "+vb(s,s.foe,"reaches")+" for the "+low(n.w)+". No "+low(n.w)+"."});return null;}
    if(been[n.w]&&!ent(s,n.w)){if(been[n.w]===1){been[n.w]=2;ev.push({e:"miss",id:n.w,text:Cap((WORDS[n.w].my||n.my?"your ":"the ")+low(n.w))+(WORDS[n.w].plural?" are":" is")+" not here any more."});}return null;}
    been[n.w]=1;return come(s,ev,n,who,keep);}
  function real(q){return !!q;}
  x.c.forEach(function(c){
    if(over(s))return;
    c.o.concat(c.s).forEach(function(n){if(n.r==="foe"&&n.call&&s.foe.adj!==n.call)name(s,ev,n.call);});
    var Ss,Os;if(c.v==="LOVES"){Ss=c.s.map(bring).filter(real);Os=c.o.map(bring).filter(real);}else{Os=c.o.map(bring).filter(real);Ss=c.s.map(bring).filter(real);}
    if(!Ss.length||c.o.length&&!Os.length)return;
    /* what loves you will not take orders from IT */
    if(who==="foe")Ss=Ss.filter(function(S){if(!person(S)&&S.owner==="me"&&(S.love&&S.love.to==="me"||S.hate==="foe")){ev.push({e:"refuse",id:S.id,text:nm(s,S,1)+" "+vb(s,S,"will")+" not."});return false;}return true;});
    if(!Ss.length)return;
    if(who==="foe")Ss.forEach(function(S){if(!person(S)&&S.owner==="me")ev.push({e:"turned",id:S.id,text:nm(s,S,1)+" "+vb(s,S,"does","do")+" as "+(plural(s,S)?"they are":"it is")+" told."});});
    if(x.j==="WHENEVER"&&x.t){
      var t=Ss[0];if(!ent(s,t.id))return;
      if(!can(s,t,c.v)){ev.push({e:"fizzle",id:t.id,v:c.v,text:dryLine(s,t,c.v)});return;}
      t.line={v:c.v,o:Os.map(function(q){return q.id;}),when:{k:x.t.k,v:x.t.v||""},by:who,left:who==="me"&&s.char==="mute"?99:TUNE.goes+(who==="me"&&has(s,"dots")?2:0),used:x.t.k==="speak",plus:plus,text:text(s,x,who==="me"?"me":"it")};
      ev.push({e:"line",id:t.id,text:"Not now. "+nm(s,t,1)+" "+vb(s,t,"waits")+" for it."});did=true;return;
    }
    var pl=plus;
    if(who==="me"&&isHarm(c.v)&&has(s,"quote")&&s.fx.lastVerb===c.v)pl++;
    var tw=twice,bang=false;
    if(who==="me"&&isHarm(c.v)&&has(s,"bang")&&!s.fx.banged&&Ss.some(function(S){return can(s,S,c.v);})){s.fx.banged=true;tw=true;bang=true;ev.push({e:"mark",id:"bang",text:"You raise your voice."});}
    var able=isHarm(c.v)&&Ss.length>1?Ss.filter(function(S){return can(s,S,c.v);}):Ss;if(!able.length)able=Ss.slice(0,1);
    able.forEach(function(S){Os.forEach(function(O){
      if(over(s)||(!person(S)&&!ent(s,S.id))||(!person(O)&&!ent(s,O.id)))return;
      if(isHarm(c.v))did=harm(s,ev,S,c.v,O,{twice:tw,plus:pl,why:bang&&!twice?"loud":""})||did;else did=bond(s,ev,S,c.v,O,{twice:tw})||did;
      if(who==="me"&&isHarm(c.v)&&O.id==="foe")s.fx.lastHit=c.v;
    });});
    if(!over(s))fire(s,ev,"act",who,c.v);
  });
  return did;
}
function name(s,ev,a){
  var f=s.foe,n=WORDS[a].nat;f.adj=a;ev.push({e:"adj",id:"foe",adj:a,text:"You call "+pro(s,f)+" "+low(a)+". "+fp(s,"{It} {is}.")});
  if(n==="FIRE"){f.adj=null;ignite(s,ev,f);}if(n==="WATER")douse(s,ev,f);
}

/* ===================== English ===================== */
/* mouth: "me" = I am the player, the foe is THE SLIME · "foe" = an ordinary foe speaks: I, YOU, YOUR MOTHER · "it" = IT says my sentence: I, YOU, MY MOTHER */
function tokens(s,x,mouth){
  var F=FOES[s.foe?s.foe.fid:"slime"],isIt=!!F.isIt,foePl=!!F.plural,out=[],spoken={};
  function put(t,id,small){out.push({t:t,id:id===undefined?"":id,small:!!small});}
  function idOf(n){return n.id!==undefined?n.id:n.r==="thing"?n.w:n.r;}
  function key(n){return n.r==="thing"?n.w:n.r;}
  function owner(n){ /* MY, YOUR, THE SLIME'S, THE */
    var t=ent(s,n.w),W=WORDS[n.w];
    if(mouth==="me"){if(t&&t.owner==="foe")return isIt?"ITS":spoken.foe?F.his:"THE "+F.name+(foePl?"'":"'S");return W.my||n.my?"MY":"THE";}
    if(mouth==="foe"){if(t&&t.owner==="foe"&&!t.took)return foePl?"OUR":"MY";return W.my||n.my||t&&t.took?"YOUR":"THE";}
    return W.my||n.my?"MY":"THE";
  }
  function np(n,obj,c,ci){
    var id=idOf(n),k=key(n),me=n.r==="me",fo=n.r==="foe",self=obj&&c.s.length===1&&key(c.s[0])===k;
    if(me){
      if(mouth==="me")put(self?"MYSELF":obj?"ME":"I",id);else put(self?"YOURSELF":"YOU",id);spoken.me=1;return;}
    if(fo){
      if(mouth!=="me"){put(self?(foePl?"OURSELVES":"MYSELF"):obj?(foePl?"US":"ME"):foePl?"WE":"I",id);return;}
      if(self&&n.call){put(isIt?"ITS":F.his,id,1);put(n.call,n.callId||id);put(foePl?"SELVES":"SELF",id);return;}
      if(self){put(isIt?"ITSELF":foePl?"THEMSELVES":F.his==="HIS"?"HIMSELF":"ITSELF",id);return;}
      if(ci&&spoken.foe&&!n.call&&obj&&!spoken.amb){put(isIt?"IT":foePl?"THEM":F.his==="HIS"?"HIM":"IT",id);return;}
      spoken.foe=1;
      var a=n.call||s.foe&&s.foe.adj;
      if(isIt){if(a){put("THE",id,1);put(a,n.callId||id,!n.call);put("IT",id);}else put("IT",id);return;}
      put("THE",id,1);if(a)put(a,n.callId||id,!n.call);put(F.name,id);return;
    }
    if(ci&&obj&&spoken[k]===2&&!n.call&&!(isIt&&WORDS[n.w].his==="ITS")&&c.s.every(function(q){return key(q)!==k;})){var W=WORDS[n.w];put(W.plural?"THEM":W.his==="HER"?"HER":W.his==="HIS"?"HIM":"IT",id);return;}
    spoken[k]=obj?2:1;if(obj)spoken.amb=1;
    owner(n).split(" ").forEach(function(t){put(t,id,1);});
    var ad=n.call||n.adj;if(ad)put(ad,n.callId||id,!n.call);
    put(n.w,id);
  }
  function lst(L,obj,c,ci){
    var M=L.slice();if(M.length>1&&M[0].r==="me")M.reverse();
    M.forEach(function(n,i){if(i)put("AND",n.andId||c.andId||"",!(n.andId||c.andId));np(n,obj,c,ci);});}
  x.c.forEach(function(c,i){
    if(i)put("AND",x.jid);
    var plural_=c.s.length>1||(c.s[0].r==="me")||(c.s[0].r==="foe"?(mouth!=="me"||foePl):!!WORDS[c.s[0].w].plural);
    if(!(i&&c.same))lst(c.s,false,c,i);
    if(c.v){put(plural_?WORDS[c.v].base:c.v,c.vid);
      if(c.v==="STEALS"&&c.o[0]&&c.o[0].r!=="thing")put("FROM",c.vid,1);
      if(c.o.length){
        c.o.forEach(function(n,j){if(j)put("AND",x.jid);np(n,true,c,i);});}
    }
  });
  var IT=mouth==="me"?(spoken.foe?(isIt?"IT":foePl?"THEY":F.his==="HIS"?"HE":"IT"):isIt?"IT":"THE "+F.name):"YOU";
  if(x.j==="WHENEVER"){put("WHENEVER",x.jid);if(x.t)trigText(x.t,mouth,IT,foePl).split(" ").forEach(function(w){put(w,x.tid);});}
  if(x.j==="BECAUSE"){put("BECAUSE",x.jid);if(x.g)whyText(s,x.g,mouth,IT).split(" ").forEach(function(w){put(w,x.gid);});}
  if(x.open==="AND"&&x.c.length<2&&!x.c[0].andId)put("AND",x.jid);
  return out;
}
function trigText(t,mouth,IT,pl){
  if(t.k==="act")return mouth==="me"?IT+" "+(pl?WORDS[t.v].base:t.v):"YOU SPEAK";
  return {hurt:"I AM HURT",burn:"SOMETHING BURNS",lost:"I LOSE SOMETHING",speak:"I SPEAK"}[t.k];
}
function whyText(s,g,mouth,IT){
  if(g.lie!==undefined){
    var L=LIES[g.lie],many=mouth!=="me"||FOES[s.foe.fid].plural,he=mouth!=="me"?"YOU":FOES[s.foe.fid].plural?"THEY":FOES[s.foe.fid].his==="HIS"?"HE":"IT";
    if(many)L=L.replace("IT OWES","IT OWE").replace("IT KNOWS","IT KNOW").replace("IT WAS","IT WERE");
    return L.replace("WHAT IT DID","WHAT "+he+" DID").replace(/^IT /,(mouth==="me"?IT:"YOU")+" ");}
  var v=WORDS[g.v].past;
  if(g.v==="STEALS"&&g.w&&K(g.w)!=="noun")return IT+" "+v+" MY WORDS";
  if(g.v==="EATS"&&!g.w)v="BIT";
  return IT+" "+v+" "+(!g.w?"ME":(g.my?"MY ":"THE ")+g.w);
}
function text(s,x,mouth){return tokens(s,x,mouth).map(function(t){return t.t;}).join(" ");}

/* ===================== what the foe will say ===================== */
function T_(t){return {r:"thing",w:t.w,adj:t.adj,my:t.mine};}
var ME={r:"me"},FOE={r:"foe"};
function act_(S,v,O,n){return {s:S,v:v,o:O,n:n};}
function newest(L){return L[L.length-1]||null;}
function bait(s,L,mouth){L=L.filter(function(t){return s.foe.shy.indexOf("IRON")<0||!isA(s,t,"IRON");});return (mouth&&(L.filter(function(t){return t.w==="BONE";})[0]||L.filter(function(t){return t.w==="BREAD";})[0]))||L.filter(function(t){return t.w==="CROWN";})[0]||null;}
/* reads the room as it stands. Pure: no chance in here, so what you were shown is what you get */
function plan(s){
  var f=s.foe,D=TUNE.foes[f.fid],n=D?D.n+(f.hard&&f.fid!=="bats"?TUNE.hardN:0)+f.rage:0,L=mine(s),t=f.turn,acts=[],pre="",post="",see=false,b;
  function edible(x){return safe(x)&&weigh(s,"EATS",x)>0;}
  function safe(x){return !sky(s,x)&&!f.shy.some(function(n){return isA(s,x,n);});}
  if(f.isIt)return planIt(s);
  switch(f.fid){
    case "slime":
      b=bait(s,L,true)||newest(L.filter(edible));
      if(t%3===2){var br=L.filter(function(x){return WORDS[x.w].my;})[0];acts=[act_(FOE,"MARRIES",br?T_(br):ME)];post=br?"SHE IS MINE.":"FOREVER.";if(br&&WORDS[br.w].his!=="HER")post="MINE.";}
      else if(b){acts=[act_(FOE,"EATS",T_(b),n)];post="MINE.";}else{acts=[act_(FOE,"EATS",ME,n)];post=["SLOWLY.","AGAIN."][t%2];}
      break;
    case "bats":
      var k=Math.max(1,Math.ceil(f.hp/3));b=bait(s,L,true)||newest(L.filter(edible));
      for(var i=0;i<k;i++)acts.push(act_(FOE,"EATS",b&&i===k-1&&k>1?T_(b):ME,n));
      if(k===1)post=["","THE OTHERS TASTED IT FIRST.","IT IS ONLY ME NOW.","WE ARE FEWER. WE ARE HUNGRIER."][(t+s.fx.salt)%4];
      break;
    case "imp":
      var h=s.room.filter(function(x){return x.owner==="foe";}),u=newest(h.filter(function(x){return HARM.some(function(v){return can(s,x,v);});}));
      if(t%2===0){b=bait(s,L)||newest(L.filter(safe));
        if(b)acts=[act_(FOE,"STEALS",T_(b))];else{acts=[act_(FOE,"STEALS",ME)];acts[0].pocket=true;}post="FINDERS KEEPERS.";}
      else if(u){acts=[act_(T_(u),HARM.filter(function(v){return can(s,u,v);}).sort(function(a,c){return weigh(s,c,s.me)-weigh(s,a,s.me);})[0],ME)];acts[0].plus=n-1;post="HA.";}
      else{acts=[act_(FOE,"CUTS",ME,n)];post=["OOPS.","EMPTY POCKETS. YOUR FAULT.","GIVE ME SOMETHING."][(t+s.fx.salt)%3];}
      break;
    case "boulder":
      if(t%2===0){acts=[];acts=[{no:s.fx.lastHit||""}];}
      else acts=[act_(FOE,"BREAKS",ME,n)];
      break;
    case "watcher":
      var seen=L.slice();
      if(t%3===2&&seen.length){b=bait(s,L)||seen.filter(function(x){return !sky(s,x);})[0];if(b){acts=[act_(FOE,"BURIES",T_(b),n)];post=["I HAVE SEEN ENOUGH OF "+(WORDS[b.w].plural?"THEM":WORDS[b.w].his==="HER"?"HER":WORDS[b.w].his==="HIS"?"HIM":"IT")+".","NOW I SEE ONE LESS.","IT STARED FIRST."][(t+s.fx.salt)%3].replace("IT STARED",WORDS[b.w].plural?"THEY STARED":WORDS[b.w].his==="HER"?"SHE STARED":WORDS[b.w].his==="HIS"?"HE STARED":"IT STARED");}}
      if(!acts.length){see=true;acts=[act_(FOE,"BURIES",ME,n+seen.length)];}
      break;
    case "hound":
      var lov=L.filter(function(x){return x.love&&x.love.to==="me"&&edible(x);})[0],own=L.filter(function(x){return (WORDS[x.w].my||x.mine)&&edible(x);})[0];
      b=bait(s,L.filter(edible),true);
      if(b)acts=[act_(FOE,"EATS",T_(b),n)];
      else if(lov){acts=[act_(FOE,"EATS",T_(lov),n),act_(FOE,"EATS",ME,n-1)];post="I LOVE YOU TOO.";}
      else if(own&&t%2===1){acts=[act_(FOE,"EATS",T_(own),n)];post=["GOOD DOG.","SHE SMELLED OF YOU.","FETCHED."][(t+s.fx.salt)%3].replace("SHE",WORDS[own.w].plural?"THEY":WORDS[own.w].his==="HER"?"SHE":"IT");}
      else{acts=[act_(FOE,"EATS",ME,n)];post=["PLEASE.","SIT.","STAY.","ROLL OVER.","WHO IS A GOOD DOG? ME.","DROP IT."][(t+s.fx.salt)%6];}
      break;
    case "censor":
      b=bait(s,L)||newest(L);
      if(t%2===1&&b){acts=[{cut:b.id}];}
      else acts=[act_(FOE,"CUTS",ME,n)];
      break;
    case "clerk":
      var c=Math.max(1,Math.min(4,s.fx.items||1));b=bait(s,L)||newest(L.filter(function(x){return weigh(s,"CUTS",x)>0;}));
      for(var j=0;j<c;j++)acts.push(act_(FOE,"CUTS",j===1&&b?T_(b):ME,n));
      break;
    case "parrot":
      if(s.fx.last){acts=[{x:swap(s.fx.last)}];}post=["HELLO.","PRETTY BOY.","WHO SAID THAT? YOU DID.","AGAIN. AGAIN."][(t+s.fx.salt)%4];
      acts.push(act_(FOE,"CUTS",ME,n));
      break;
  }
  return {acts:acts,pre:pre,post:post,see:see};
}
/* the same sentence out of the other mouth */
function swap(x){
  function f(n){var r={r:n.r==="me"?"foe":n.r==="foe"?"me":"thing",w:n.w,adj:n.adj||n.call,my:n.my};return r;}
  return {c:x.c.map(function(c){return {s:c.s.map(f),v:c.v,o:c.o.map(f),same:c.same};}),j:x.j,t:x.t?{k:x.t.k,v:x.t.v}:null,g:x.g?clone(x.g):null};
}
/* ---- the four that used to have one line. They all read what you said last (s.fx.last) and what stands here ---- */
function called(s,n){ /* how a foe calls it: YOUR MOTHER, THE ANGRY KNIFE, YOU, ME */
  if(n.r==="me")return "YOU";if(n.r==="foe")return "ME";
  return (WORDS[n.w].my||n.my?"YOUR ":"THE ")+(n.adj||n.call?(n.adj||n.call)+" ":"")+n.w;}
function parts(x){ /* a sentence taken to pieces, the way a clerk does it */
  var L=[];x.c.forEach(function(c,i){if(i)L.push("AND");if(!c.same)c.s.forEach(function(n,j){if(j)L.push("AND");L.push(called(null,n));});L.push(c.v);c.o.forEach(function(n){L.push(called(null,n));});});
  if(x.j==="WHENEVER"||x.j==="BECAUSE")L.push(x.j);return L;}
function aThing(t){
  if(WORDS[t.w].my||t.mine)return "YOUR "+(t.adj?t.adj+" ":"")+t.w;
  if(t.w==="MOON")return "THE "+(t.adj?t.adj+" ":"")+"MOON";
  var r=(t.adj?t.adj+" ":"")+t.w;return t.w==="RAIN"||t.w==="BREAD"?r:(/^[AEIOU]/.test(r)?"AN ":"A ")+r;}
function anded(L){return L.length>1?L.slice(0,-1).join(", ")+" AND "+L[L.length-1]:L[0];}
function voice(s,p){
  var f=s.foe,x=s.fx.last,L=mine(s),c=x&&x.c[0],v=c?c.v:"",t=f.turn,hisN=L.length?L[(t+s.fx.salt)%L.length]:null;
  function alt(a){return a[(t+s.fx.salt)%a.length];}
  if(f.fid==="clerk"){
    var P=x?parts(x):[],n=p.acts.length,k=P.length>n*2?t%2:0;
    return p.acts.map(function(a,i){var w=P.length?P[Math.min(P.length-1,k+Math.floor(i*P.length/n))]:"";
      return "ITEM "+["ONE","TWO","THREE","FOUR"][i]+", "+(w||(x===null||!P.length?"NOTHING":"SUNDRIES"))+": "+text(s,{c:[{s:[a.s],v:a.v,o:[a.o]}],j:""},"foe")+".";}).join(" ")+" "+
      (n>2?alt(["A LONG BILL.","YOU DO GO ON.","TALK IS NOT CHEAP."]):alt(["SIGN HERE.","INITIAL HERE.","NO REFUNDS.","IN TRIPLICATE.","KEEP THE RECEIPT."]));}
  if(f.fid==="watcher"&&p.see){
    var d=c&&c.s[0].r==="thing"?c.s[0]:null,dead=s.fx.lost.length?s.fx.lost[s.fx.lost.length-1].w:"";
    var end=[];if(L.length>1)end.push("THAT MAKES "+["","","TWO","THREE","FOUR"][L.length]+" WITNESSES.");if(hisN&&!sky(s,hisN))end.push((WORDS[hisN.w].my||hisN.mine?"YOUR ":"THE ")+hisN.w+(WORDS[hisN.w].plural?" MAY":" MAY")+" WATCH.");
    if(d)end.push("I SAW WHAT "+called(s,d)+" DID.");if(dead&&!ent(s,dead))end.push("THERE WAS ALSO "+aThing({w:dead})+".");if(!L.length)end=["NOBODY ELSE DID.","SAY SOMETHING. I DARE YOU.","I DO NOT BLINK."];
    return "I SEE "+(L.length?anded(L.map(aThing)):alt(["ONLY YOU","YOU","NOBODY WITH YOU"]))+". I BURY YOU. "+end[(t+s.fx.salt)%end.length];}
  if(f.fid==="censor"&&!p.acts[0].cut){
    if(!v)return "I CUT YOU. "+alt(["FOR LENGTH.","FOR TONE.","FOR SILENCE."]);
    var W=[ "WE DO NOT SAY "+v+". I CUT YOU.","I CUT YOU. THAT WAS FOR "+v+".",v+" IS NOT A NICE WORD. I CUT YOU."];
    if(hisN&&!sky(s,hisN))W.push("YOU SAID "+v+" IN FRONT OF "+called(s,{r:"thing",w:hisN.w,my:hisN.mine})+". I CUT YOU.");
    if(x.j)W.push({AND:"ONE THOUGHT PER PERSON",BECAUSE:"BECAUSE IS NOT AN ARGUMENT",WHENEVER:"WHENEVER IS A THREAT, NOT A WORD"}[x.j]+". I CUT YOU.");
    return alt(W);}
  if(f.fid==="censor"){
    var b=ent(s,p.acts[0].cut),w=b.w,many=WORDS[w].plural;
    return alt([(many?"THERE ARE NO ":"THERE IS NO ")+w+". THERE NEVER "+(many?"WERE.":"WAS."),"WHO "+(many?"ARE ":"IS ")+called(s,{r:"thing",w:w,my:b.mine})+"? NOBODY.",called(s,{r:"thing",w:w,my:b.mine})+(many?" DO":" DOES")+" NOT APPEAR IN THIS EDITION."]);}
  if(f.fid==="boulder"){
    if(p.acts[0].no!==undefined){
      var h=p.acts[0].no;
      if(!h||c&&!isHarm(v)&&c.o[0]&&c.o[0].r==="foe"){var q={LOVES:"NOBODY LOVES A BOULDER.",HATES:"HATE ME. THERE IS A QUEUE.",KISSES:"NO KISSING.",MARRIES:"I AM MARRIED TO THE FLOOR.",STEALS:"NOBODY LIFTS ME.",BECOMES:"I AM WHAT I AM."}[v];
        if(!h)return q||alt(["NO.","STILL NO.","I DID NOT MOVE. I WILL NOT."]);if(q)return q+" AND NOBODY "+h+" ME.";}
      var d2=c&&c.s[0].r==="thing"&&v===h?called(s,c.s[0]):"";
      return alt({BURNS:["I WAS LAVA ONCE.","I HAVE BEEN IN A VOLCANO."],DROWNS:["I HAVE SAT IN BETTER RIVERS.","I SINK. THEN WHAT?"],EATS:["I AM NOT BREAD.","MIND YOUR TEETH."],CUTS:["THAT TICKLED.","I BLUNT THINGS."],BREAKS:["TWO SMALL BOULDERS? NO.","CRACKS ARE CHARACTER."],BURIES:["I LIVE DOWN THERE.","I AM MOSTLY UNDERGROUND."]}[h].concat(d2?["TELL "+d2+" TO STOP."]:[]))+" NOBODY "+h+" ME.";}
    var g=L.filter(function(o){return o.love&&o.love.to==="me";})[0];
    return "I BREAK YOU. "+(g?called(s,{r:"thing",w:g.w,my:g.mine})+(WORDS[g.w].plural?" ARE":" IS")+" NOT A WALL.":s.foe.fire?"I AM ON FIRE AND I AM COMING.":alt(["IT IS NOTHING PERSONAL.","YOU ARE DOWNHILL.","I WAS ALREADY ROLLING.","YOU COULD HAVE MOVED."].concat(hisN&&!sky(s,hisN)?["TELL "+called(s,{r:"thing",w:hisN.w,my:hisN.mine})+" TO STAND BACK."]:[])));}
  return "";
}
/* who says what, in its own voice */
function speech(s,p){
  var f=s.foe,F=FOES[f.fid],parts=[];
  if(f.isIt)return p.lines.map(function(l){return text(s,l.x,"it");}).join(". ")+".";
  var own=voice(s,p);if(own)return own;
  function one(a){return text(s,{c:[{s:[a.s],v:a.v,o:[a.o]}],j:""},"foe");}
  if(p.pre)parts.push(p.pre);
  if(f.fid==="bats"){parts.push("WE EAT "+p.acts.map(function(a){return one(a).replace(/^WE EAT /,"");}).join(" AND ")+".");}
  else p.acts.forEach(function(a){if(a.x)parts.push(text(s,a.x,"it")+".");else if(a.v)parts.push(one(a)+".");});
  if(p.post)parts.push(p.post);
  return parts.join(" ");
}

/* ---------- IT ---------- */
var PLAIN=["CANDLE BURNS","KNIFE CUTS","WOLF EATS","SHADOW BURIES","RIVER DROWNS","HAMMER BREAKS","CROW CUTS"].map(function(t){t=t.split(" ");return {x:{c:[{s:[{r:"thing",w:t[0],adj:null,my:false}],v:t[1],o:[{r:"foe"}]}],j:""},at:""};});
function planIt(s){return {acts:s.foe.next?[{x:s.foe.next.x}].concat(s.foe.next2?[{x:s.foe.next2.x}]:[]):[],lines:[s.foe.next,s.foe.next2].filter(Boolean),pre:"",post:""};}
/* how much a line of ITS would cost me in this room */
function itWorth(s,x){
  var c=box(s),ev=[];c.dry=true;c.cx={who:"foe",deep:0};run(c,ev,x,"foe",{plus:TUNE.it.plus[s.floor],n:TUNE.it.n[s.floor]});
  var v=(s.me.hp-c.me.hp)*2-(s.foe.hp-c.foe.hp)*2+(c.me.fire?1:0)+(mine(s).length-mine(c).length)*1.2;
  c.room.forEach(function(t){if(t.owner==="foe"&&t.love&&t.love.to==="foe")v+=2;if(t.line&&t.line.by==="foe")v+=3;if(t.love&&t.love.to==="me")v-=2;});
  return v;
}
/* "you never finished that one. IT has." */
function finish(s,x){
  x=clone(x);var c=x.c[0];
  if(x.j||c.s.length>1||c.o.length>1)return {x:x,done:false};
  if(isHarm(c.v)){x.j="BECAUSE";x.g={v:c.v,w:"",my:false,lie:undefined};delete x.g.lie;return {x:x,done:true};}
  x.j="AND";x.c.push({s:[{r:"foe"}],v:"EATS",o:[{r:"me"}],same:c.s[0].r==="foe"});return {x:x,done:true};
}
function itReady(s,h){ /* a remembered sentence, fitted to its mouth */
  var x=swap(h.x);
  if(x.j==="WHENEVER"&&x.t&&x.t.k==="act")x.t={k:"act",v:""};
  if(x.j==="BECAUSE"&&x.g)x.g.good=x.g.lie!==undefined?s.char==="liar":!!s.fx.did[x.g.v];
  return x;
}
function itThinks(s){
  var f=s.foe,two=f.turn+1>=TUNE.it.two[s.floor];
  f.next2=null;
  if(f.saved&&f.saved.in<=0){var sv=f.saved;f.next={x:clone(sv.x),at:sv.at,saved:true,done:sv.done};f.saved.said=true;}
  else f.next=itPick(s);
  if(two)f.next2=itPick(s);
}
function itPick(s){
  var f=s.foe,best=-1,bv=-1e9;
  if(!f.pool.length)f.pool=f.lines.map(function(_,i){return i;}).filter(function(i){return !(f.saved&&f.saved.i===i);});
  f.pool.forEach(function(i){var x=itReady(s,f.lines[i]),v=itWorth(s,x);if(v>0&&f.lines[i].at)v+=f.turn?1.5:9; /* it opens with something you really said */if(v>bv){bv=v;best=i;}});
  if(bv<=0){ /* nothing of yours is any use: IT still has a mouth */
    return {x:{c:[{s:[{r:"foe"}],v:"EATS",o:[{r:"me"}]}],j:""},at:"",plain:true};}
  f.pool.splice(f.pool.indexOf(best),1);
  return {x:itReady(s,f.lines[best]),at:f.lines[best].at};
}
function madeOf(s){
  var c={},L=s.heard.concat(s.floor===2?s.past:[]);
  L.forEach(function(h){h.x.c.forEach(function(q){q.s.concat(q.o).forEach(function(n){if(n.r==="thing")c[n.w]=(c[n.w]||0)+1;});});});
  return Object.keys(c).sort(function(a,b){return c[b]-c[a]||(a<b?-1:1);}).slice(0,3);
}

/* ===================== a round ===================== */
/* who was hated gives as good as it gets, even if it was the last thing it did */
function strike(s,ev,X){
  var f=s.foe,v=HARM.filter(function(v){return can(s,X,v)&&weigh(s,v,f)>0;}).sort(function(b,c){return power(s,X,c,f)*weigh(s,c,f)-power(s,X,b,f)*weigh(s,b,f);})[0];
  if(!v||over(s))return;
  ev.push({e:"back2",id:X.id,to:"foe",text:nm(s,X,1)+" "+vb(s,X,"gives")+" as good as "+(X.id==="me"?"you get":plural(s,X)?"they get":"it gets")+"."});
  var c0=s.cx;s.cx={who:"me",deep:0};harm(s,ev,X,v,f,{back:true});s.cx=c0;
}
function strikeOut(s,ev,q){
  var f=s.foe,g=guardOf(s,q,f);s.cx={who:"foe",deep:0};
  if(f.love&&f.love.to===q.id){f.love=null;ev.push({e:"refuse",id:"foe",text:nm(s,f,1)+" "+vb(s,f,"will")+" not touch "+nm(s,q)+"."});return;}
  if(g){
    ev.push({e:"guard",id:g.id,to:q.id,text:nm(s,g,1)+" "+vb(s,g,"steps")+" in front."});if(--g.love.n<=0)g.love=null;
    if(person(g)){hit(s,ev,g,TUNE.foes[f.fid].n,{v:"CUTS",by:"foe",foe:true});return;}
    if(g.love){ev.push({e:"stands",id:g.id,text:nm(s,g,1)+" "+vb(s,g,"does","do")+" not move."});return;}
    q=g;
  }
  lose(s,ev,q,"struck out",f,{v:"CUTS"});
}
function foeActs(s,ev){
  var f=s.foe,p,i,a,q;
  if(f.stop){
    ev.push({e:"skip",how:f.stop,text:fp(s,{tied:"{It} {is} still in the rope.",shut:"Something knocks, inside the coffin.",toad:"Ribbit.",robbed:"{It} {opens} {its} mouth. The word is not there."}[f.stop]||"{It} {says} nothing.")});
    f.stop="";f.wary=true;f.turn++;return;}
  f.wary=false;
  p=plan(s);
  var hater=null;[s.me].concat(s.room).forEach(function(x){if(!hater&&x.hate==="foe")hater=x;});if(!hater&&f.hate)hater=ent(s,f.hate);
  ev.push({e:"say",who:"foe",text:speech(s,p),at:f.isIt&&f.next?f.next.at:"",saved:!!(f.isIt&&f.next&&f.next.saved),done:!!(f.isIt&&f.next&&f.next.done)});
  for(i=0;i<p.acts.length;i++){
    if(over(s))return;a=p.acts[i];
    if(a.no!==undefined){f.no=a.no;if(a.no)ev.push({e:"note",id:"foe",text:"It will not be "+how(a.no)+" again. Not yet."});else ev.push({e:"note",id:"foe",text:"That was the whole sentence."});continue;}
    if(a.cut){q=ent(s,a.cut);if(q)strikeOut(s,ev,q);if(!over(s))fire(s,ev,"act","foe","CUTS");continue;}
    if(a.x){run(s,ev,a.x,"foe",{plus:f.isIt?TUNE.it.plus[s.floor]:0,n:f.isIt?2+s.floor+f.rage:2});continue;}
    var S=ent(s,a.s.r==="thing"?a.s.w:a.s.r),O=ent(s,a.o.r==="thing"?a.o.w:a.o.r);
    if(!S||!O)continue;
    s.cx={who:"foe",deep:0,n:a.n,pocket:a.pocket};
    if(hater&&isHarm(a.v)&&S===f){
      var X=hater;hater=null;f.hate=null;X.hate=null;
      if(X!==O)ev.push({e:"instead",id:X.id,text:nm(s,f,1)+" "+vb(s,f,"goes","go")+" for "+nm(s,X)+" instead."});
      harm(s,ev,f,a.v,X,{});strike(s,ev,X);
    }else if(isHarm(a.v))harm(s,ev,S,a.v,O,{plus:a.plus||0});
    else{bond(s,ev,S,a.v,O,{});if(a.v==="MARRIES")grudge(s,"wed","MARRIES",O.id==="me"?"":O.w,O.id!=="me"&&(WORDS[O.w].my||O.mine));}
    if(!over(s))fire(s,ev,"act","foe",a.v);
  }
  if(f.isIt&&f.saved){if(f.saved.said)f.saved=null;else f.saved.in--;}
  f.turn++;
  if(f.turn>=TUNE.patience){f.rage++;ev.push({e:"rage",n:f.rage,text:nm(s,f,1)+" "+vb(s,f,"is")+" losing patience. Hits 1 harder."});}
}
/* everything that ticks by itself. Each of these is visible on the thing that does it */
function upkeep(s,ev,p){
  if(p.fire&&p.hp>0){p.fire--;hit(s,ev,p,1,{v:"",why:"fire",text:nm(s,p,1)+" "+vb(s,p,"burns")+". "+loses(s,p,1)});fire(s,ev,"burn","");}
}
function round(s,x,ev){
  var f=s.foe;s.fx.broke=[];
  if(x){
    ev.push({e:"say",who:"me",text:text(s,x,"me")});
    run(s,ev,x,"me");
    x.c.forEach(function(c){s.fx.did[c.v]=true;});
    s.fx.last=swap(swap(x));s.fx.items=Math.max(1,Math.floor(x.n/3));
    if(!over(s)){fire(s,ev,"speak","me");}
  }
  s.cx={who:"me",deep:0};
  if(!over(s))upkeep(s,ev,f);
  if(!over(s)){var w=ent(s,"WIDOW");if(w&&w.wed){var h=ent(s,w.wed);if(h&&person(h)&&w.wed==="foe"&&!w.fresh)hit(s,ev,h,TUNE.widow,{wed:true,why:"the widow",text:"The widow's husbands do not last. "+loses(s,h,TUNE.widow)});}}
  if(!over(s))foeActs(s,ev);
  s.cx={who:"me",deep:0};
  if(!over(s)&&f.isIt)fire(s,ev,"speak","foe");
  if(!over(s))upkeep(s,ev,s.me);
  if(!over(s)){var q=ent(s,"HEART");if(q&&q.owner==="me")heal(s,ev,s.me,TUNE.heart,"Your heart beats. You heal "+TUNE.heart+".");}
  /* what wears off */
  if(f.as&&--f.asLeft<=0)f.as=null;if(s.me.as&&--s.me.asLeft<=0)s.me.as=null;
  if(s.me.adj&&--s.me.adjLeft<=0)s.me.adj=null;
  s.me.hidden=s.me.hidden&&!s.me.hid2?(s.me.hid2=true):false;if(!s.me.hidden)s.me.hid2=false;
  s.room.forEach(function(t){if(t.line)t.line.used=false;});
  s.fx.lastVerb=x?x.c[0].v:"";s.fx.broke=[];
}

/* ===================== composing =====================
   ids, in reading order: hand tiles, standing things by NOUN, "me", "foe", chips "c:.." after WHENEVER, "g.." after BECAUSE */
function triggers(s){
  var f=s.foe,L=[],p=plan(s),v="",i;
  if(f.isIt)v="";else for(i=0;i<p.acts.length&&!v;i++)if(p.acts[i].v&&p.acts[i].s.r==="foe")v=p.acts[i].v;
  if(!v&&!f.isIt)v=FOES[f.fid].verb;
  if(f.isIt&&f.next)v=f.next.x.c[0].v;
  var seen={};[v].concat(f.isIt?[]:[FOES[f.fid].verb]).forEach(function(w){if(w&&!seen[w]){seen[w]=1;L.push({id:"c:act:"+w,k:"act",v:w});}});
  L.push({id:"c:hurt",k:"hurt"});
  if(anyFire(s)||s.hand.some(function(h){return h.w==="BURNS";}))L.push({id:"c:burn",k:"burn"});
  L.push({id:"c:lost",k:"lost"});L.push({id:"c:speak",k:"speak"});
  return L.slice(0,4);
}
function reasons(s){
  var L=s.why.filter(function(g){return !g.used;}).slice(0,3);
  if(s.char==="liar")L=L.slice(0,2).concat(s.fx.lies.map(function(i){return {id:"g:lie:"+i,lie:i,v:"",w:""};}).slice(0,2));
  return L;
}
function tile(s,id){for(var i=0;i<s.hand.length;i++)if(s.hand[i].id===id)return s.hand[i];return null;}
/* read the ids. Returns {st, x, ok} or null when an id does not belong there */
function read(s,ids){
  var x={c:[{s:[],v:"",o:[]}],j:"",n:0},c=x.c[0],st="who",call=null,used={},i,id,h,k,w,np,back;
  function fresh(q){return !used[q];}
  for(i=0;i<ids.length;i++){
    id=ids[i];h=tile(s,id);np=null;
    if(h){if(!fresh(id)||h.black)return null;used[id]=1;w=h.w;k=K(w);}
    else if(id==="me"||id==="foe"){k="noun";np={r:id,id:id};}
    else if(typeof id==="string"&&id.indexOf("c:")===0)k="trig";
    else if(typeof id==="string"&&id.charAt(0)==="g")k="why";
    else if(ent(s,id)){k="noun";np={r:"thing",w:id,id:id,adj:ent(s,id).adj,my:ent(s,id).mine};}
    else return null;
    if(!call||h&&k==="adj")x.n++;
    if(h&&k==="noun"){var t0=ent(s,w);np={r:"thing",w:w,id:id,tile:id,word:h.was||w,adj:t0?t0.adj:null,my:t0?t0.mine:false};}
    if(k==="adj"){if(call||["who","whom","who2","and"].indexOf(st)<0)return null;call={w:w,id:id};back=st;st="adj";continue;}
    if(np&&call){if(np.r==="me"||np.r==="foe"&&!foeAdj(call.w))return null;np.call=call.w;np.callId=call.id;call=null;st=back;}
    if(np&&!nounOk(s,x,c,st,np))return null;
    switch(st){
      case "who":if(!np)return null;c.s.push(np);st="verb";break;
      case "verb":
        if(k==="verb"){c.v=w;c.vid=id;st="whom";}
        else if(k==="joint"&&w==="AND"&&x.c.length===1&&c.s.length===1&&!x.j&&c.s[0].r==="thing"){c.andId=id;x.used=true;st="who2";}
        else return null;break;
      case "who2":if(!np||np.r!=="thing")return null;c.s.push(np);st="verb";break;
      case "whom":if(!np)return null;c.o.push(np);st=x.c.length>1||x.used?"end":"joint";break;
      case "joint":
        if(k!=="joint"||!jointOk(s,x,w))return null;x.j=w;x.jid=id;st=w==="AND"?"and":w==="WHENEVER"?"trig":"why";break;
      case "and": /* same doer goes on, or somebody else does */
        if(k==="verb"){c={s:x.c[0].s.slice(),v:w,vid:id,o:[],same:true};x.c.push(c);st="whom";}
        else if(np){x.maybe=np;st="maybe";}
        else return null;break;
      case "maybe":
        if(k!=="verb")return null;c={s:[x.maybe],v:w,vid:id,o:[]};delete x.maybe;x.c.push(c);st="whom";break;
      case "trig":if(k!=="trig")return null;x.t=triggers(s).filter(function(t){return t.id===id;})[0];if(!x.t)return null;x.t={k:x.t.k,v:x.t.v||""};x.tid=id;st="end";break;
      case "why":if(k!=="why")return null;x.g=reasons(s).filter(function(g){return g.id===id;})[0];if(!x.g)return null;x.g=clone(x.g);x.gid=id;st="end";break;
      default:return null;
    }
    delete x.open;if(st==="and")x.open="AND";
  }
  if(st==="adj"){x.call=call;}
  var ok=st==="joint"||st==="end";
  if(st==="maybe"){ /* THE RIVER DROWNS THE CANDLE AND THE MOTH */
    if(whomOk(s,x.c[0],x.maybe)&&["LOVES","KISSES"].concat(HARM).indexOf(x.c[0].v)>=0){x.two=x.maybe;ok=true;}
  }
  return {st:st,x:x,ok:ok,back:back};
}
/* the sentence as it would be said now: a pending second object counts */
function settled(r){var x=r.x;if(!r.ok)return x;if(x.two){x=clone(x);x.c[0].o.push(x.two);delete x.two;delete x.maybe;}if(x.c[0].andId&&!x.j){x=clone(x);x.j="AND";x.jid=x.c[0].andId;}return x;}
function foeAdj(w){return !!WORDS[w].nat&&w!=="HUNGRY";}
function same(a,b){return a.r===b.r&&(a.r!=="thing"||a.w===b.w);}
function nounOk(s,x,c,st,np){
  var t=np.r==="thing"?ent(s,np.w):null;
  if(np.tile&&t&&t.tile!==np.tile&&t.owner==="me")return false; /* it is standing right there */
  if(np.r==="me"&&s.char==="mute")return false;
  if(st==="who"||st==="who2"){if(t&&t.owner==="foe")return false;return !c.s.some(function(q){return same(q,np);})&&(st==="who"||np.r==="thing");}
  if(st==="whom")return whomOk(s,c,np);
  if(st==="and"&&x.c[0].s.length===1&&same(x.c[0].s[0],np))return false; /* the same doer just goes on: tap the verb */
  if(st==="and"){ /* a new doer, or one more victim */
    return !(t&&t.owner==="foe"&&!whomOk(s,x.c[0],np));}
  return true;
}
function whomOk(s,c,np){
  var v=c.v,S=c.s,t=np.r==="thing"?ent(s,np.w):null,his=t&&t.owner==="foe",self=S.some(function(q){return same(q,np);}),P=function(q){return q.r!=="thing";};
  if(c.o.some(function(q){return same(q,np);}))return false;
  if(self)return S.length===1&&S[0].r==="foe"&&isHarm(v);
  if(isHarm(v)||v==="STEALS"){
    if(!S.some(function(q){return can2(s,q,v);}))return np.r==="foe"&&S[0].r!=="foe"; /* one dud is a joke, five are a chore */
    if(v==="STEALS")return S[0].r!=="foe"&&(np.r==="foe"||his);
    return np.r!=="thing"||his||weigh(s,v,ghostEnt(s,np))>0;
  }
  if(his)return v==="KISSES"||v==="BECOMES";
  if(v==="HATES")return np.r==="foe"&&S.every(function(q){return q.r!=="foe";})||S[0].r==="foe"&&S.length===1;
  if(v==="KISSES"&&np.r==="thing"&&!kissable(s,S,np))return false;
  if(v==="MARRIES")return S.length===1&&(P(np)||P(S[0]));
  return true;
}
/* a kiss leaves something behind only if the one has it and the other does not */
function kissable(s,S,np){
  var O=ghostEnt(s,np);if(sky(s,O))return false;
  return S.some(function(q){var e=ghostEnt(s,q),n=e.adj&&WORDS[e.adj].nat||natures(s,e)[0];return !!n&&!isA(s,O,n);});}
function jointOk(s,x,w){
  var c=x.c[0];if(x.used)return false;
  if(w==="AND")return true;
  if(isHarm(c.v)&&!c.s.some(function(q){return can2(s,q,c.v);}))return false; /* a promise or a reason needs somebody who can */
  if(w==="WHENEVER"){var o=c.o[0],t=o.r==="thing"?ent(s,o.w):null;
    return c.s.length===1&&c.s[0].r==="thing"&&c.v!=="BECOMES"&&c.v!=="STEALS"&&c.v!=="MARRIES"&&(o.r==="foe"||o.r==="me"&&!isHarm(c.v)||!!t&&t.owner==="foe");}
  return reasons(s).length>0&&(isHarm(c.v)||c.v==="LOVES"||c.v==="KISSES");
}
/* the doer as it would be once it is here */
function ghostEnt(s,np){
  if(np.r!=="thing")return np.r==="foe"&&np.call?Object.assign({},s.foe,{adj:np.call}):ent(s,np.r);
  var t=ent(s,np.w);t=t?Object.assign({},t):{id:np.w,w:np.w,adj:null,as:null,owner:"me"};if(np.call)t.adj=np.call;return t;
}
/* which taps make sense next. {id:{fizzle,twice,none}} : fizzle = it cannot do that, twice = a soft spot, none = nothing would come of it */
function next(s,ids){
  if(s.phase!=="fight")return {};
  var r=read(s,ids),out={},c,i;if(!r)return {};
  c=r.x.c[r.x.c.length-1];
  var cand=s.hand.map(function(h){return h.id;}).concat(s.room.map(function(t){return t.id;}),["me","foe"]);
  if(r.st==="trig")cand=triggers(s).map(function(t){return t.id;});
  if(r.st==="why")cand=reasons(s).map(function(g){return g.id;});
  cand.forEach(function(id){
    var q=read(s,ids.concat([id]));if(!q||ids.indexOf(id)>=0&&tile(s,id))return;
    if(!alive(s,ids.concat([id]),q))return;
    var o={},h=tile(s,id),k=h?K(h.w):"";
    if(k==="verb"){var S=r.st==="and"?r.x.c[0].s:r.st==="maybe"?[r.x.maybe]:c.s;if(!S.some(function(n){return can2(s,n,h.w);}))o.fizzle=true;}
    if(r.st==="whom"&&c.v==="LOVES"&&k!=="adj"){var lo=q.x.c[q.x.c.length-1].o[0],wants=lo&&lo.r==="thing"?wanted(s):[];if(lo&&wants.indexOf(lo.w)>=0)o.saves=true;}
    if(r.st==="whom"&&c.v&&isHarm(c.v)&&k!=="adj"){
      var np=q.x.c[q.x.c.length-1].o[0];if(np){var T=ghostEnt(s,np),m=weigh(s,c.v,T);if(m===0)o.none=true;if(m===2)o.twice=true;
      if(T.id==="me")o.hurts=true;else if(T.id!=="foe"&&T.owner==="me")o.mine=true;}}
    out[id]=o;
  });
  return out;
}
/* what the foe is after, right now */
function wanted(s){return plan(s).acts.map(function(a){return a.cut||(a.x?"":a.o&&a.o.r==="thing"?a.o.w:"");}).filter(Boolean);}
function can2(s,np,v){var e=ghostEnt(s,np);if(np.r==="thing"&&!ent(s,np.w)){var L=s.room;s.room=L.concat([e]);var y=can(s,e,v);s.room=L;return y;}return can(s,e,v);}
/* never light a tile that leads into a dead end */
function alive(s,ids,q){
  if(q.ok||q.st==="trig"||q.st==="why")return true;
  var verbs=q.st==="verb"||q.st==="maybe",seen={},L=s.hand.filter(function(h){if(ids.indexOf(h.id)>=0||h.black||seen[h.w]||verbs&&K(h.w)!=="verb")return false;return seen[h.w]=true;}).map(function(h){return h.id;});
  if(!verbs)L=["foe","me"].concat(s.room.map(function(t){return t.id;}),L);
  return L.some(function(id){var a=ids.concat([id]),z=read(s,a);return !!z&&alive(s,a,z);});
}

/* ===================== what will happen, in twelve words ===================== */
function words(t){return t?t.split(/\s+/).filter(Boolean).length:0;}
function minus(n){return "\u2212"+n;}
/* One half of a round as pieces. Each piece has a weight and one to four ways to say it, longest first.
   A thing of mine that is lost is always named: weight 20 and up is never left out. s is the room afterwards */
function pieces(s,s0,ev,then,rest){
  var out=[],net={me:0,foe:0},why={me:[],foe:[]},gone=[],H=then?1:0,F=foeName(s),its=s.foe.isIt?"IT":FOES[s.foe.fid].plural?"they":FOES[s.foe.fid].his==="HIS"?"he":"it";
  function add(w,i,f){f=(Array.isArray(f)?f:[f]).filter(Boolean);if(f.length)out.push({w:w,i:i,f:f,half:H});}
  function own(id){var t=ent(s,id)||ent(s0,id);return WORDS[id]&&(WORDS[id].my||s0.mine&&s0.mine.w===id)?"your ":t&&t.owner==="foe"&&!t.took?low(FOES[s.foe.fid].his)+" ":"the ";}
  function who(id){return id==="me"?"you":id==="foe"?F:WORDS[id]?own(id)+low(id):F;}
  function many(id){return id==="me"||(id==="foe"?!!FOES[s.foe.fid].plural:!!(WORDS[id]||{}).plural);}
  function wasMine(id){return ev.some(function(e){return e.e==="gone"&&e.id===id&&e.owner==="me";});}
  function here(k,id,L){return (L||ev).some(function(e){return e.e===k&&(e.id===id||e.to===id);});}
  var guards={},pawn={};ev.forEach(function(e){if(e.e==="guard"){guards[e.id]=e.to;if(e.to==="KING")pawn[e.id]=1;}});
  ev.forEach(function(e,i){
    switch(e.e){
      case "hurt":net[e.to]-=e.n;if(e.why&&why[e.to].indexOf(e.why)<0)why[e.to].push(e.why);break;
      case "heal":net[e.to]+=e.n;break;
      case "gone":
        if(e.owner!=="me"){add(6,i,[e.text,Cap(who(e.id))+(many(e.id)?" go.":" goes.")]);break;}
        gone.push({id:e.id,i:i,how:e.how,t:guards[e.id]?e.text.replace(/\.$/,guards[e.id]==="me"?", not you.":", not "+who(guards[e.id])+"."):e.text});break;
      case "leave":if(/Full pockets/.test(e.text))add(5,i,e.text.replace(/ Full pockets\.$/,""));else gone.push({id:e.id,i:i,how:"leaves",t:e.text.replace(". No room.",", no room.")});break;
      case "steal":if(e.to==="foe")gone.push({id:e.id,i:i,how:"taken",t:e.text});else add(e.out?14:9,i,e.out?e.text:[e.text,"You have "+who(e.id)+"."]);break;
      case "come":if(e.out)add(14,i,[e.text,Cap(who(e.id))+(many(e.id)?" climb out.":" climbs out.")]);break;
      case "fizzle":add(/^It was nice/.test(e.text)?3:13,i,[e.text,"Nothing happens."]);if(!then&&out.length)out[out.length-1].joke=1;break;
      case "refuse":add(10,i,[e.text.replace(/ will not\.$/," will not obey."),e.text]);break;
      case "miss":add(10,i,e.text);break;
      case "stop":add(ev.some(function(q){return q.e==="word"&&q.to==="me";})?5:9,i,e.text);break; /* which word it was is the news */
      case "immune":add(9,i,[e.text,/ breaks? a tooth/.test(e.text)?e.text.replace(/ on .*$/,"."):e.id==="foe"?"Nothing happens.":Cap(who(e.id))+(many(e.id)?" feel":" feels")+" nothing."]);break;
      case "skip":add(9,i,e.how==="toad"?"ribbit.":fp(s,"{it} {says} nothing."));break;
      case "guard":if(e.id==="me"||e.id==="foe"||!ev.some(function(q){return (q.e==="gone"||q.e==="return"||q.e==="stands"||q.e==="hurt"&&q.to===e.id)&&(q.id===e.id||q.to===e.id);}))add(8,i,e.text);break;
      case "instead":if(!wasMine(e.id))add(8,i,e.text.replace(" instead",""));break;
      case "return":add(9,i,"The mirror sends it back.");break;
      case "stands":add(8,i,[e.text,Cap(who(e.id))+" holds."].slice(0,many(e.id)?1:2));break;
      case "ring":add(6,i,"The bell rings.");break;
      case "fire":add(e.on?4:3,i,e.text);break;
      case "adj":
        var p=e.id==="foe"||e.id==="me",a=e.adj?low(NATURES[e.adj]?NATURES[e.adj].adj:e.adj):"",sh=!a||e.id==="me"?"":(e.id==="foe"?fp(s,"{It} {is} "):Cap(who(e.id))+(many(e.id)?" are ":" is "))+a+".";
        if(here("gone",e.id)||here("gone",e.id,rest)||!p&&/^(The|Your|Its|His|Their|\S+) \S+ \S+\.$/.test(e.text))break;
        if(then&&e.id==="foe"&&gone.length){add(5,i,e.text.replace(/^(It|They|He) /,Cap(F)+" "));break;} /* "it" would be the thing that just went */
        add(p?7:6,i,[e.text,e.text.replace(/^([^.]*\.) .*$/,"$1"),sh].map(function(t,k){return k?t.replace(/\bdead( now)?\.$/,"undead."):t;}));break; /* "the moth is dead" would read as a loss */
      case "love":
        if(here("guard",e.id,rest)||here("gone",e.id,rest)||here("refuse",e.id,rest))break;
        add(e.to==="foe"&&!then?5:7,i,e.id==="foe"?(e.to==="me"?fp(s,"{It} will spare you once."):fp(s,"{It} {guards} ")+who(e.to)+"."):
          [Cap(who(e.id))+(many(e.id)?" guard ":" guards ")+who(e.to)+(e.id==="MOTHER"&&!then?", twice.":"."),Cap(who(e.id))+(many(e.id)?" guard ":" guards ")+who(e.to)+"."]);break;
      case "hate":
        if((rest||[]).some(function(q){return q.e==="instead"&&(q.id===e.id||q.id===e.to);}))break;
        var x=e.id==="foe"?e.to:e.to==="foe"?e.id:"";
        add(7,i,x?[fp(s,"{It} {goes} for ")+who(x)+" next."]:[Cap(who(e.id))+" and "+who(e.to)+" fight next."]);break;
      case "wed":if(rest&&ev.concat(rest).some(function(q){return q.why==="married";}))break;var yo=e.id==="me"?e.to:e.to==="me"?e.id:"";
        add(7,i,yo?["You are married. What hurts one hurts both.","You are married to "+who(yo)+".","You are married."]:then?[Cap(who(e.id))+" and "+who(e.to)+" are married.","They are married."]:["Married: what hurts one hurts both.","They are married."]);break;
      case "become":add(7,i,e.text);break;
      case "line":if((rest||[]).some(function(q){return q.e==="goes"&&q.id===e.id;}))break;add(7,i,then?[lineLong(e.id),Cap(who(e.id))+(many(e.id)?" wait.":" waits.")]:["Not "+until(e.id)+".","Not now."]);break;
      case "word":add(8,i,e.text);break;
      case "slip":case "mark":if(e.id==="star"&&e.burn){add(19,i,["The footnote burns. You live, at 1.","You live, at 1."]);net.me=0;}if(e.e==="slip"||e.id==="semi")add(6,i,e.text);break;
      case "note":if(/Next blow|toad|ready|rolling|answers|not take no|feels/.test(e.text))add(/ready/.test(e.text)?9:6,i,[e.text,/Next blow/.test(e.text)?e.text.replace(/^.*(Next blow.*)$/,"$1"):""]);break;
      case "goes":add(9,i,[Cap(who(e.id))+(many(e.id)?" keep":" keeps")+" "+low((WORDS[e.id]||{his:"its"}).his)+" promise.",Cap(who(e.id))+(many(e.id)?" do":" does")+" it."]);break;
    }
  });
  function when(L){var mineL=L.by==="me",w=L.when;
    return {act:mineL?F+" "+(FOES[s.foe.fid].plural?low((WORDS[w.v]||{base:"act"}).base):low(w.v||"acts")):"you speak",hurt:mineL?"you are hurt":"IT is hurt",burn:"something burns",lost:mineL?"you lose something":"IT loses something",speak:mineL?"you speak":"IT speaks"}[w.k];}
  function lineOf(id){var t=ent(s,id);return t&&t.line;}
  function until(id){var L=lineOf(id);return L?"until "+when(L):"now";}
  function lineLong(id){var L=lineOf(id);return L?Cap(who(id))+(many(id)?" wait":" waits")+" until "+when(L)+".":"";}
  if(gone.length){
    var N=gone.map(function(g){return who(g.id);}),bare=gone.map(function(g){return low(g.id);}),one=gone.length===1,g0=gone[0],pl=!one||many(g0.id),same_=gone.every(function(g){return g.how===g0.how;});
    var be=g0.how==="leaves"?(pl?"leave":"leaves"):(pl?"are ":"is ")+g0.how,J=function(L){return Cap(L.length>1?L.slice(0,-1).join(", ")+" and "+L[L.length-1]:L[0]);};
    add(20,g0.i,[gone.map(function(g){return g.t;}).join(" "),same_?J(N)+" "+be+".":gone.map(function(g){return Cap(who(g.id))+(many(g.id)?" go.":" goes.");}).join(" "),J(N)+(pl?" go.":" goes."),J(bare)+(pl?" go.":" goes.")]);
  }
  [["foe",F],["me","you"]].forEach(function(q){
    var k=q[0],n=net[k],t;if(!n)return;t=Cap(then&&k==="foe"?its:q[1])+" "+(n<0?minus(-n):"+"+n);var full=then&&k==="foe"&&gone.length&&its!=="IT"?Cap(F)+" "+(n<0?minus(-n):"+"+n):""; /* after "the candle is eaten" a bare "it" could be the candle */
    out.push({num:k,n:n,w:Math.abs(n)>1?12+Math.min(.9,Math.abs(n)/15)+(k==="me"?.05:0):7,i:then?1e6+(k==="me"?1:0):-2+(k==="me"?1:0),half:H,late:(full?1:0)+(full&&why[k].length?1:0),f:[full&&why[k].length?full+" ("+why[k].slice(0,2).join(", ")+").":"",full?full+".":"",n<0&&k==="foe"&&why[k].length?t+" ("+why[k].slice(0,2).join(", ")+").":"",n<0&&k==="foe"&&/^(twice|four times):/.test(why[k][0]||"")?t+" ("+why[k][0].split(":")[0]+").":"",t+"."].filter(Boolean)});
  });
  return out;
}
/* the heaviest pieces that fit, each as long as there is room for, in the order they happen */
function compose(L,max){
  var both=L.some(function(p){return p.half;})&&L.some(function(p){return !p.half;}),room=max-(both?1:0),seen={},keep=[];
  L=L.slice().sort(function(a,b){return b.w-a.w||a.half-b.half||a.i-b.i;});
  var must=L.filter(function(p){return p.w>=20&&!p.num;}),tight=must.reduce(function(a,p){return a+words(p.f[Math.max(0,p.f.length-2)]);},0)>room;
  L.forEach(function(p){
    var last=p.f.length-1;if(must.indexOf(p)>=0&&!tight&&last>0)last--;
    if(p.joke&&words(p.f[0])<=room)last=0; /* why it failed is the point */
    var k=words(p.f[last]);if(p.w<20&&seen[p.f[0]]||k>room)return;
    seen[p.f[0]]=1;p.at=last;room-=k;keep.push(p);});
  /* a longer way to say it, if there is room; the name of the foe in front of its number comes last */
  [1,0].forEach(function(n){keep.forEach(function(p){for(var j=n?p.late||0:0;j<p.at;j++){var d=words(p.f[j])-words(p.f[p.at]);if(d<=room){room-=d;p.at=j;break;}}});});
  function half(h){return keep.filter(function(p){return p.half===h;}).sort(function(a,b){return a.i-b.i;}).map(function(p){return p.f[p.at];}).join(" ");}
  return [half(0),half(1)];
}
function preview(s,ids){
  if(s.phase!=="fight")return null;
  var r=read(s,ids||[]);if(!r)return null;
  var x=settled(r),tk=ids.length?partial(s,r,x):[],p={ok:r.ok,words:tk,text:tk.map(function(t){return t.t;}).join(" "),next:next(s,ids),need:{who:"who",who2:"who",adj:"whom",verb:"verb",whom:"whom",joint:"",end:"",and:"more",maybe:"",trig:"when",why:"why"}[r.st],
    now:"",then:"",result:"",fizzle:false,wins:false,dies:false,heard:0,effects:null,events:null};
  if(!r.ok)return p;
  var b=box(s),ev=[];b.dry=true;take(b,ids);round(b,x,ev);
  var cut=ev.length,i;for(i=1;i<ev.length;i++)if(ev[i].e==="skip"||ev[i].e==="say"&&ev[i].who==="foe"){cut=i;break;}
  var A=ev.slice(0,cut),B=ev.slice(cut);
  p.wins=b.foe.hp<=0&&b.me.hp>0;p.dies=b.me.hp<=0;
  var end=p.dies?(b.foe.hp<=0?"This kills you. Both of you.":"This kills you."):p.wins?"That ends it.":"",L=pieces(b,s,A,false,B).concat(pieces(b,s,B,true));
  if(p.dies){L=L.filter(function(q){return q.w<20;});L.forEach(function(q){if(q.num)q.w=q.num==="foe"?30:25;});} /* how close it was is all you want to know */
  if(p.wins)L.forEach(function(q){if(q.num==="foe")q.w=30;});
  var mineBest=L.filter(function(q){return !q.half;}).sort(function(a,b){return b.w-a.w;})[0];if(mineBest&&mineBest.w<11&&!p.dies)mineBest.w=11; /* what my sentence does comes first */
  var h=compose(L,12-words(end));p.now=h[0];p.then=h[1];
  if(!p.now){ /* nothing to tell about my half: that it came, or that nothing came of it */
    var came=A.filter(function(e){return e.e==="come";})[0],left=12-words(end)-words(p.then)-1,o=[came?came.text:"","It is here now.","Nothing much."].filter(function(t){return t&&(came||t!=="It is here now.")&&words(t)<=left;})[0];
    if(o&&!p.dies&&(came||!p.then)&&!(o==="Nothing much."&&p.then&&A.some(function(e){return /^(hate|love|line|wed|adj|hurt)$/.test(e.e);})))p.now=o;}
  p.result=(p.now?p.now+(p.then?" Then: "+lcf(p.then):""):Cap(p.then))+(end?" "+end:"");
  p.result=p.result.trim();
  p.fizzle=A.some(function(e){return e.e==="fizzle"&&e.v!=="";})&&!A.some(function(e){return e.e==="hurt"&&e.to==="foe";});
  p.heard=hears(s,x)?1:0;
  var th={};
  b.room.forEach(function(t){var o=ent(s,t.id);if(!o)th[t.id]={comes:true,owner:t.owner};else if(o.owner!==t.owner)th[t.id]={taken:t.owner};
    var q=th[t.id]||{};if(t.love&&(!o||!o.love))q.loves=t.love.to;if(t.hate&&(!o||!o.hate))q.hates=t.hate;if(t.wed&&(!o||!o.wed))q.weds=t.wed;if(t.line&&(!o||!o.line))q.line=t.line.text;if(t.adj&&(!o||o.adj!==t.adj))q.adj=t.adj;if(Object.keys(q).length)th[t.id]=q;});
  ev.forEach(function(e){if((e.e==="gone"||e.e==="leave")&&!ent(b,e.id))th[e.id]=Object.assign(th[e.id]||{},e.e==="gone"?{gone:e.how}:{leaves:true});});
  function P(o,n){return {hp:n.hp,d:n.hp-o.hp,fire:n.fire,adj:n.adj||"",stopped:!!n.stop};}
  p.effects={foe:P(s.foe,b.foe),me:P(s.me,b.me),things:th};
  p.effects.foe.stopped=B.some(function(e){return e.e==="skip";})||p.effects.foe.stopped;
  p.events=ev;p.after=b.room.map(function(t){return t.id;});
  return p;
}
function lcf(t){return /^IT\b/.test(t)?t:t.charAt(0).toLowerCase()+t.slice(1);}
/* an unfinished sentence reads as far as it goes */
function partial(s,r,x){
  var y=x;
  if(!r.ok){y=clone(r.x);if(!y.c[0].s.length){var c=y.call;return c?[{t:"THE",id:c.id,small:true},{t:c.w,id:c.id,small:false}]:[];}}
  var t=tokens(s,y,"me");
  if(!r.ok&&r.x.c[0].andId&&r.x.c[0].s.length<2)t.push({t:"AND",id:r.x.c[0].andId,small:false});
  if(!r.ok&&r.x.maybe){t.push({t:"AND",id:r.x.jid,small:false});var m={c:[{s:[r.x.maybe],v:"",o:[]}],j:""};t=t.filter(function(q,i){return !(q.t==="AND"&&q.id===r.x.jid&&i<t.length-1);}).concat(tokens(s,m,"me"));}
  if(!r.ok&&r.x.call){if(r.st==="adj"&&!(r.x.call.w==="x"))t.push({t:r.x.call.w,id:r.x.call.id,small:false});}
  return t;
}
function hears(s,x){
  if(s.foe.isIt)return false;
  if(has(s,"paren")&&!s.fx.said)return false;
  if(s.char==="mute"&&s.fx.spoke%2===1)return false;
  return !x.c.some(function(c){return c.s.concat(c.o).some(function(n){return (n.call||n.adj)==="SECRET";});});
}

/* ===================== the hand ===================== */
function handSize(s){return (s.char==="drunk"?TUNE.drunkHand:TUNE.hand)+(has(s,"comma")?1:0)+(s.phase==="fight"&&ent(s,"TONGUE")&&ent(s,"TONGUE").owner==="me"?1:0);}
/* spend the tiles of a sentence: nouns stay with the thing they called, the rest is discarded */
function take(s,ids){
  var nouns=[];
  ids.forEach(function(id){var h=tile(s,id);if(!h)return;s.hand=s.hand.filter(function(x){return x!==h;});if(K(h.w)==="noun")nouns.push(h);else if(!h.loan)s.disc=s.disc.concat([{id:h.id,w:h.was||h.w}]);});
}
function pairs(s,hand){ /* doers here or in hand that suit a verb in hand and would really hurt it */
  var D=mine(s).slice(),n=0;
  hand.forEach(function(h){if(K(h.w)==="noun"&&!ent(s,h.w))D.push({id:h.w,w:h.w,adj:null,as:null,owner:"me"});});
  var vs={};hand.forEach(function(h){if(K(h.w)==="verb"&&isHarm(h.w)&&!h.black)vs[h.w]=1;});
  Object.keys(vs).forEach(function(v){if(weigh(s,v,s.foe)>0)D.forEach(function(d){if(can(s,d,v))n++;});});
  return n;
}
function handScore(s,H){
  var c={noun:0,verb:0,adj:0,joint:0},harm=0,soft=0,dup={},d=0;
  H.forEach(function(h){c[K(h.w)]++;if(K(h.w)==="verb"){if(isHarm(h.w))harm++;else soft++;}if(dup[h.w])d++;dup[h.w]=1;});
  var here=mine(s).length,noun=c.noun+Math.min(2,here);
  return Math.min(3,pairs(s,H))*10+Math.min(2,harm)*6+Math.min(1,soft)*6+Math.min(3,noun)*4+Math.min(1,c.noun)*3+Math.min(1,c.joint)*(s.fx.turn>1?6:0)-Math.max(0,c.joint-2)*3-Math.max(0,c.adj-1)*3-Math.max(0,c.verb-4)*3-d*4;
}
function refill(s,got){
  var size=handSize(s),h;
  while(s.hand.filter(function(x){return !x.loan;}).length<size){
    if(!s.draw.length){if(!s.disc.length)break;s.draw=shuffle(s,s.disc);s.disc=[];}
    h=s.draw.pop();h={id:h.id,w:h.w};s.hand.push(h);got.push(h.id);
  }
  /* the deal is on your side: swap new words for better company, never one you kept */
  if(!s.fx.leadDone)for(var k=0;k<3;k++){
    var base=handScore(s,s.hand),best=null,bs=base,i,j,P;
    for(i=0;i<s.hand.length;i++){if(got.indexOf(s.hand[i].id)<0)continue;
      [s.draw,s.disc].forEach(function(pile,pi){for(j=0;j<pile.length;j++){P=s.hand.slice();P[i]=pile[j];var q=handScore(s,P)-pi*.5;if(q>bs+(pi?3:5)){bs=q;best=[i,pile,j];}}});}
    if(!best)break;
    var a=s.hand[best[0]],b=best[1][best[2]];best[1][best[2]]={id:a.id,w:a.w};s.hand[best[0]]={id:b.id,w:b.w};got[got.indexOf(a.id)]=b.id;
  }
  s.fx.leadDone=false;
}

/* ===================== fights ===================== */
function setPhase(s,p,ev){s.phase=p;ev.push({e:"phase",phase:p,text:""});}
function startFight(s,node,ev){
  var id=node.foe,F=FOES[id],D=TUNE.foes[id],isIt=!!F.isIt,life,i;
  s.fx={turn:0,said:0,spoke:0,gid:0,lost:[],did:{},last:null,items:1,lastHit:"",lastVerb:"",banged:false,semi:false,lies:shuffle(s,LIES.map(function(_,i){return i;})).slice(0,4),leadDone:false,swallowed:false,broke:[],salt:ri(s,997)};
  s.why=[];s.room=[];s.hand=[];s.disc=[];
  s.draw=shuffle(s,s.vocab.map(function(v){return {id:v.id,w:v.w};}));
  s.me.fire=0;s.me.adj=null;s.me.as=null;s.me.love=null;s.me.hate=null;s.me.wed=null;s.me.hidden=false;s.me.hid2=false;
  life=isIt?TUNE.it.life[s.floor]:Math.round(D.life*(node.type==="hard"?TUNE.hardLife:1));
  s.foe={id:"foe",fid:id,name:F.name,trick:F.trick,floor:s.floor,hard:node.type==="hard",isIt:isIt,hp:life,max:life,nat:F.nat.slice(),adj:null,as:null,asLeft:0,fire:0,love:null,hate:null,wed:null,
    turn:0,shy:[],rage:0,weak:0,calm:0,stop:"",wary:false,no:"",belly:[],words:[],eyes:"",note:""};
  if(isIt){
    var f=s.foe;f.made=madeOf(s);f.lines=s.heard.concat(s.floor===2?s.past:[]).map(function(h){return clone(h);});
    i=0;while(f.lines.length<TUNE.it.min)f.lines.push(clone(PLAIN[i++]));
    var ns={};f.made.forEach(function(w){WORDS[w].nat.forEach(function(n){ns[n]=(ns[n]||0)+1;});});
    f.nat=NAT_ORDER.filter(function(n){return ns[n];}).slice(0,2);if(f.nat.indexOf("FIRE")>=0&&f.nat.indexOf("PAPER")>=0)f.nat=["FIRE"];if(f.nat.indexOf("WATER")>=0)f.nat=f.nat.filter(function(n){return n!=="FIRE"&&n!=="PAPER";});
    f.pool=[];f.next=null;f.next2=null;f.saved=null;
  }
  if(s.mine){ /* the one that came home is already here */
    var m=s.mine;for(i=0;i<s.draw.length;i++)if(s.draw[i].id===m.tile)s.draw.splice(i,1);
    s.room.push({id:m.w,w:m.w,adj:m.adj,as:null,owner:"me",mine:true,love:null,hate:null,wed:null,line:null,slip:m.w==="RAT"||m.adj==="ENORMOUS",tile:m.tile,word:m.w});
  }
  if(s.stats.rooms===1){ /* the first hand of a run is dealt, not drawn: an opening, and a joint right behind it */
    var C=CHARS[s.char],top=C.open[s.open]||C.open[0],jo=C.words.filter(function(w){return K(w)==="joint";});
    top=top.concat(s.open?[pick(s,jo)]:C.then).reverse();
    top.forEach(function(w){for(i=0;i<s.draw.length;i++)if(s.draw[i].w===w&&!s.draw[i].top){var h=s.draw.splice(i,1)[0];h.top=1;s.draw.push(h);break;}});
    s.draw.forEach(function(h){delete h.top;});s.fx.leadDone=true;
  }
  setPhase(s,"fight",ev);
  if(isIt){
    var b=-1e9;f.lines.forEach(function(h,i){var q=finish(s,swap(h.x)),y=q.x;if(y.j==="WHENEVER"&&!q.done)return;if(y.g)y.g.good=true;var v=itWorth(s,y);if(v>0&&h.at)v+=2;if(v>b){b=v;f.saved={i:i,x:y,at:h.at,done:q.done,in:TUNE.it.save[s.floor]-1};}});
  }
  startMe(s,ev);
}
function startMe(s,ev){
  var f=s.foe,got=[],fx=s.fx,h;
  fx.turn++;s.stats.turns++;fx.swallowed=false;
  ev.push({e:"turn",who:"me",n:fx.turn,text:""});
  if(f.isIt)itThinks(s);
  s.hand.forEach(function(x){delete x.black;});
  refill(s,got);
  if(s.char==="drunk"&&fx.turn>1){
    var L=s.hand.filter(function(x){var t=SLUR[x.w];return !x.was&&t&&!ent(s,t)&&!s.hand.some(function(y){return y.w===t;});});
    if(L.length){h=pick(s,L);h.was=h.w;h.w=SLUR[h.w];ev.push({e:"slur",id:h.id,from:h.was,to:h.w,text:h.was+". No. "+h.w+"."});}
  }
  if(f.fid==="censor"&&fx.lastVerb){var o=s.hand.filter(function(x){return K(x.w)==="verb"&&isHarm(x.w)&&x.w!==fx.lastVerb;});
    if(o.length)s.hand.forEach(function(x){if(x.w===fx.lastVerb){x.black=true;ev.push({e:"black",id:x.id,text:x.w+" is not suitable this turn."});}});}
  if(f.fid==="imp"){var z=s.hand.filter(function(x){return !x.loan&&(K(x.w)!=="verb"||s.hand.filter(function(y){return K(y.w)==="verb";}).length>2);});f.eyes=z.length?pick(s,z).id:"";}
  ev.push({e:"draw",ids:got,text:""});
  note(s);
}
function note(s){
  var f=s.foe;if(!f)return;
  f.note=f.fid==="bats"?["","ONE BAT","TWO BATS","THREE BATS","FOUR BATS","FIVE BATS"][Math.min(5,Math.ceil(f.hp/3))]:f.fid==="boulder"&&f.no?"NOBODY "+f.no+" IT":
    f.fid==="slime"&&f.belly.length?"INSIDE: "+f.belly.map(function(b){return b.w;}).join(", "):f.words.length?"HAS YOUR WORD "+f.words.map(function(h){return h.w;}).join(", "):
    f.fid==="clerk"?"ITEMS NEXT: "+Math.max(1,Math.min(4,s.fx.items)):f.isIt&&f.made.length?"MADE OF "+f.made.join(", "):"";
  if(!f.note&&f.shy.length)f.note="ONCE BITTEN: NO MORE "+f.shy.map(function(n){return n==="BLADE"?"BLADES":n;}).join(", ");
}
function ended(s,ev){
  if(s.me.hp<=0){ev.push({e:"die",who:"me",text:"You are out of words."});closeFight(s);setPhase(s,"lost",ev);return true;}
  if(s.foe.hp<=0){
    var f=s.foe,type=f.isIt?"it":f.hard?"hard":"fight",home=mine(s).filter(function(t){return !WORDS[t.w].sky;}).map(function(t){return {w:t.w,adj:t.adj,tile:t.tile,mine:t.mine};}).filter(function(h){return h.tile&&String(h.tile).charAt(0)!=="x";});
    ev.push({e:"die",who:"foe",text:FOES[f.fid].bye});
    var still=home.filter(function(h){return h.mine;})[0];
    if(s.mine&&!still){ev.push({e:"note",id:s.mine.w,text:"Your "+low(s.mine.w)+" did not make it."});s.mine=null;}
    else if(still){s.mine.adj=still.adj;}
    closeFight(s);
    if(f.isIt&&s.floor===2){setPhase(s,"won",ev);return true;}
    if(!f.isIt){var g=Math.min(TUNE.heal.fight[s.floor],s.me.max-s.me.hp);if(g){s.me.hp+=g;ev.push({e:"heal",to:"me",n:g,hp:s.me.hp,text:"You catch your breath."});}}
    s.reward=offer(s,type);s.reward.home=home.filter(function(h){return !h.mine;}).map(function(h){return {w:h.w,adj:h.adj,tile:h.tile};});
    setPhase(s,"reward",ev);
    return true;
  }
  return false;
}
function closeFight(s){
  if(!s.foe)return;var f=s.foe;
  s.lastFoe={id:f.fid,name:f.name,hp:f.hp,made:f.made||[]};
  s.foe=null;s.room=[];s.hand=[];s.draw=[];s.disc=[];s.why=[];
  s.me.fire=0;s.me.adj=null;s.me.as=null;s.me.love=null;s.me.hate=null;s.me.wed=null;s.me.hidden=false;
}

/* ===================== rewards and rooms ===================== */
function offer(s,from){
  var n=(from==="word"?TUNE.wordRoom:TUNE.offer)+(has(s,"query")?1:0),R=TUNE.rarity[s.floor],out=[],kinds={},marks=[];
  var own={};s.vocab.forEach(function(v){own[v.w]=(own[v.w]||0)+1;});
  var pool=Object.keys(WORDS).filter(function(w){return !(K(w)==="noun"&&own[w])&&!(own[w]>1);});
  while(out.length<n&&pool.length){
    var w=weighted(s,pool,function(w){var k=K(w);return R[WORDS[w].rarity-1]*(k==="noun"?1:k==="verb"?1.5:k==="adj"?1.2:2.2)*(kinds[k]>1?.1:kinds[k]?.5:1)*(own[w]?.5:1);});
    pool.splice(pool.indexOf(w),1);kinds[K(w)]=(kinds[K(w)]||0)+1;out.push(w);
  }
  if((from==="hard"||from==="it")&&s.marks.length<TUNE.maxMarks){
    var free=Object.keys(MARKS).filter(function(m){return !has(s,m)&&s.burnt.indexOf(m)<0&&!(m==="dots"&&s.char==="mute");});
    marks=shuffle(s,free).slice(0,from==="it"?TUNE.itMarks:TUNE.hardMarks);
  }
  return {words:out,marks:marks,home:[],from:from};
}
function rewardLeft(s){var r=s.reward;return r.words.length+r.marks.length+r.home.length;}
function closeReward(s,ev){
  var it=s.reward.from==="it";s.reward=null;
  if(!it)return setPhase(s,"map",ev);
  /* IT keeps the two worst things you said on every floor, for the last fight */
  s.heard.slice().sort(function(a,b){return b.v-a.v;}).slice(0,2).forEach(function(h){s.past.push(clone(h));});
  s.heard=[];s.floor++;
  s.me.max+=TUNE.stairs[s.char];var g=Math.ceil((s.me.max-s.me.hp)*TUNE.heal.floor);s.me.hp+=g;
  s.map=makeMap(s);
  ev.push({e:"heal",to:"me",n:g,hp:s.me.hp,text:"The stairs give you time to breathe."});ev.push({e:"floor",floor:s.floor,text:""});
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
  var nx=[0];
  for(var r=rows.length-2;r>=0;r--)nx=rows[r].map(function(n){return (isFight(n.type)?1:0)+Math.min.apply(null,n.links.map(function(j){return nx[j];}));});
  return Math.min.apply(null,nx);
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
  var ids=Object.keys(FOES).filter(function(f){return FOES[f].floor===s.floor&&!FOES[f].isIt;});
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
  var s={v:3,seed:seed,rng:hashSeed(seed+"/"+c),char:c,phase:"map",floor:0,map:null,me:{id:"me",hp:L,max:L,fire:0,adj:null,adjLeft:0,as:null,asLeft:0,love:null,hate:null,wed:null,hidden:false,hid2:false},foe:null,room:[],why:[],
    vocab:[],nid:1,hand:[],draw:[],disc:[],heard:[],past:[],mine:null,marks:[],burnt:[],reward:null,left:0,fx:null,cx:{who:"me",deep:0},
    lastFoe:null,stats:{turns:0,said:0,best:{text:"",amount:0},rooms:0}};
  var C=CHARS[c],own=C.words.slice(),lead;
  s.open=0;
  if(!o.first){s.open=1+ri(s,C.open.length-1);if(s.open===o.last)s.open=1+s.open%(C.open.length-1);}
  lead=C.open[s.open];
  lead.forEach(function(w){ /* a guest takes the place of the last of its kind that this opening does not need */
    if(own.indexOf(w)>=0)return;
    for(var i=own.length-1;i>=0;i--)if(K(own[i])===K(w)&&lead.indexOf(own[i])<0&&!(K(w)==="verb"&&isHarm(own[i])!==isHarm(w))){own[i]=w;return;}
    own.push(w);
  });
  own.forEach(function(w){s.vocab.push({id:"w"+s.nid++,w:w});});
  s.map=makeMap(s);
  return s;
}
/* what the foe will do if nothing changes, in its own words */
function intent(s){
  if(s.phase!=="fight")return null;
  var f=s.foe,p=plan(s),b=box(s),ev=[],h=s.me.hp;b.dry=true;round(b,null,ev);
  var o={text:f.stop?"\u2026":speech(s,p),stopped:f.stop,cost:h-b.me.hp,dies:b.me.hp<=0,targets:p.acts.map(function(a){return a.x?targetOf(a.x):a.cut||(a.o?a.o.r==="thing"?a.o.w:a.o.r:"");}).filter(Boolean),
    caption:"",saved:null,after:""};
  if(f.isIt){
    o.lines=p.lines.map(function(l){return {text:text(s,l.x,"it"),at:l.at,caption:caption(l),words:tokens(s,l.x,"it")};});o.caption=o.lines.length?o.lines[0].caption:"";
    if(f.saved&&!f.saved.said)o.saved={text:text(s,f.saved.x,"it"),in:f.saved.in,caption:caption(f.saved)};
  }
  if(ent(s,"EYE")&&ent(s,"EYE").owner==="me"&&!f.isIt&&b.foe.hp>0&&b.me.hp>0)o.after=speech(b,plan(b));
  return o;
}
function targetOf(x){var n=x.c[0].o[0];return n.r==="thing"?n.w:n.r;}
function caption(l){return l.plain?"IT has a mouth of its own.":!l.at?"You never said that. You would have.":l.done?"You never finished that one. IT has.":"You said that to the "+low(FOES[l.at].name)+".";}
function buriable(s,id){
  var v=s.vocab.filter(function(x){return x.id===id;})[0];if(!v||s.vocab.length<=TUNE.minVocab)return false;
  if(s.mine&&s.mine.tile===id)return false;
  var rest=s.vocab.filter(function(x){return x.id!==id;});
  return rest.filter(function(x){return K(x.w)==="verb"&&isHarm(x.w);}).length>=3&&rest.filter(function(x){return K(x.w)==="verb";}).length>=5&&rest.filter(function(x){return K(x.w)==="noun";}).length>=5;
}
function int(i,n){return typeof i==="number"&&i===Math.floor(i)&&i>=0&&i<n;}
function handIds(s,ids){return Array.isArray(ids)&&ids.length>0&&ids.every(function(id,i){return ids.indexOf(id)===i&&!!tile(s,id);});}
function canAct(s,a){
  if(!s||!a||typeof a!=="object")return false;
  var p=s.phase,r;
  switch(a.t){
    case "enter":return p==="map"&&reachable(s).indexOf(a.node)>=0;
    case "say":if(p!=="fight"||!Array.isArray(a.ids)||!a.ids.length)return false;r=read(s,a.ids);return !!r&&r.ok;
    case "hush":return p==="fight";
    case "swallow":return p==="fight"&&!s.fx.swallowed&&handIds(s,a.ids);
    case "take":return p==="reward"&&int(a.i,s.reward.words.length);
    case "takeMark":return p==="reward"&&int(a.i,s.reward.marks.length)&&s.marks.length<TUNE.maxMarks;
    case "home":return p==="reward"&&int(a.i,s.reward.home.length);
    case "skipWord":return p==="reward"&&s.reward.words.length>0;
    case "skipHome":return p==="reward"&&s.reward.home.length>0;
    case "skip":return p==="reward";
    case "bury":return p==="grave"&&s.left>0&&buriable(s,a.id);
    case "unsay":return p==="booth"&&s.left>0&&int(a.i,s.heard.length);
    case "heal":case "grow":return p==="well";
    case "leave":return p==="well"||p==="grave"||p==="booth";
  }
  return false;
}
function after(s,ev){delete s.dry;if(!ended(s,ev))startMe(s,ev);}
function act(s,a){
  var ev=[];if(!canAct(s,a))return ev;
  var n,x,h,got;
  switch(a.t){
    case "enter":
      s.map.row++;s.map.col=a.node;n=s.map.rows[s.map.row][a.node];n.done=true;s.stats.rooms++;
      if(n.type==="it"||isFight(n.type))startFight(s,n,ev);
      else if(n.type==="word"){s.reward=offer(s,"word");setPhase(s,"reward",ev);}
      else{s.left=n.type==="grave"?TUNE.bury:n.type==="booth"?TUNE.unsay:0;setPhase(s,n.type,ev);}
      break;
    case "say":
      x=settled(read(s,a.ids));h=hears(s,x);n=s.foe.hp;var txt=text(s,x,"me"),at=s.foe.fid;
      take(s,a.ids);round(s,x,ev);
      s.fx.said++;s.fx.spoke++;s.stats.said++;
      if(x.g&&x.g.lie===undefined)s.why.forEach(function(g){if(g.id===x.g.id){if(has(s,"hash")&&!g.twice)g.twice=true;else g.used=true;}});
      if(x.g&&x.g.lie!==undefined)s.fx.lies=s.fx.lies.filter(function(i){return i!==x.g.lie;});
      n-=s.foe.hp;if(n>s.stats.best.amount)s.stats.best={text:txt,amount:n};
      if(h){s.heard.push({x:lean(x),at:at,text:txt,v:n});ev.push({e:"heard",n:s.heard.length,text:""});}
      after(s,ev);break;
    case "hush":
      s.disc=s.disc.concat(s.hand.filter(function(q){return !q.loan;}).map(function(q){return {id:q.id,w:q.was||q.w};}));s.hand=[];
      round(s,null,ev);after(s,ev);break;
    case "swallow":
      a.ids.forEach(function(id){h=tile(s,id);s.hand.splice(s.hand.indexOf(h),1);if(!h.loan)s.disc.push({id:h.id,w:h.was||h.w});});
      s.fx.swallowed=true;got=[];refill(s,got);ev.push({e:"draw",ids:got,text:""});break;
    case "take":n=s.reward.words[a.i];s.vocab.push({id:"w"+s.nid++,w:n});ev.push({e:"take",w:n,text:n+(WORDS[n].plural?" are":" is")+" yours."});s.reward.words=[];if(!rewardLeft(s))closeReward(s,ev);break;
    case "takeMark":
      n=s.reward.marks[a.i];s.marks.push(n);s.reward.marks=[];ev.push({e:"mark",id:n,gain:true,text:MARKS[n].text});
      if(n==="amp")s.vocab.push({id:"w"+s.nid++,w:"AND"});
      if(!rewardLeft(s))closeReward(s,ev);break;
    case "home":h=s.reward.home[a.i];s.mine={w:h.w,adj:h.adj,tile:h.tile};s.reward.home=[];ev.push({e:"home",w:h.w,text:"MY "+(h.adj?h.adj+" ":"")+h.w+"."});if(!rewardLeft(s))closeReward(s,ev);break;
    case "skipWord":s.reward.words=[];ev.push({e:"skipped",what:"word",text:""});if(!rewardLeft(s))closeReward(s,ev);break;
    case "skipHome":s.reward.home=[];ev.push({e:"skipped",what:"home",text:""});if(!rewardLeft(s))closeReward(s,ev);break;
    case "skip":closeReward(s,ev);break;
    case "bury":s.vocab=s.vocab.filter(function(v){return v.id!==a.id;});s.left--;ev.push({e:"bury",id:a.id,text:""});break;
    case "unsay":s.heard.splice(a.i,1);s.left--;ev.push({e:"unsay",i:a.i,text:""});break;
    case "heal":n=Math.min(s.me.max-s.me.hp,Math.ceil(s.me.max*TUNE.heal.well));s.me.hp+=n;ev.push({e:"heal",to:"me",n:n,hp:s.me.hp,text:""});setPhase(s,"map",ev);break;
    case "grow":s.me.max+=TUNE.grow;s.me.hp+=TUNE.grow;ev.push({e:"grow",n:TUNE.grow,hp:s.me.hp,max:s.me.max,text:""});setPhase(s,"map",ev);break;
    case "leave":s.left=0;setPhase(s,"map",ev);break;
  }
  return ev;
}
/* what IT keeps of a sentence: no tile ids */
function lean(x){var y=swap(swap(x));return y;}
/* how a remembered sentence will sound from ITS mouth */
function back(s,h){var f=s.foe;s.foe=s.foe&&s.foe.isIt?s.foe:{fid:"it1",isIt:true};var r=s.room;s.room=[];var t=text(s,itReadyQuiet(s,h),"it");s.foe=f;s.room=r;return t;}
function itReadyQuiet(s,h){var x=swap(h.x);if(x.j==="WHENEVER"&&x.t&&x.t.k==="act")x.t={k:"act",v:""};return x;}
function chips(s,ids){ /* the words behind WHENEVER and BECAUSE, as they read in this sentence */
  var r=read(s,ids);if(!r||r.st!=="trig"&&r.st!=="why")return [];
  var L=r.st==="trig"?triggers(s):reasons(s);
  return L.map(function(q){var x=clone(r.x);if(r.st==="trig"){x.t=q;x.tid=q.id;}else{x.g=q;x.gid=q.id;}
    return {id:q.id,text:tokens(s,x,"me").filter(function(t){return t.id===q.id;}).map(function(t){return t.t;}).join(" "),lie:q.lie!==undefined};});
}

return {TUNE:TUNE,WORDS:WORDS,KINDS:KINDS,NATURES:NATURES,CHARS:CHARS,MARKS:MARKS,FOES:FOES,HINTS:HINTS,
  newRun:newRun,act:act,canAct:canAct,preview:preview,next:next,chips:chips,intent:intent,reachable:reachable,handSize:handSize,kindOf:K,back:back,
  natures:function(s,id){return natures(s,ent(s,id));},can:function(s,id,v){return can(s,ent(s,id),v);},name:function(s,id){return nm(s,ent(s,id));},
  _:{box:box,round:round,read:read,settled:settled,plan:plan,text:text,tokens:tokens,ent:ent,weigh:weigh,minFights:minFights,pairs:pairs,swap:swap,itWorth:itWorth,words:words,startFight:startFight}};
});
