/* PLAY: the game in a terminal, showing only what the phone would show.
   node tools/play.js new <seed> [char] [savefile] [first]      then      node tools/play.js [-f savefile] <command>
   In a fight, words are typed: say candle burns foe · try mother loves me and candle burns foe · me and foe are always there.
   WHENEVER and BECAUSE: type the number of the chip after it: say dog eats foe whenever 2
   Other: next <words> (what is lit) · hush · swallow word word · options [n] · go n · take n · mark n · home n · skip · bury WORD · unsay n · heal · grow · leave */
"use strict";
var E=require("../src/engine.js"),fs=require("fs"),os=require("os"),path=require("path"),out=console.log;
var a=process.argv.slice(2),file=path.join(os.tmpdir(),"sentence-play.json");
if(a[0]==="-f"){file=a[1];a=a.slice(2);}
function load(){return JSON.parse(fs.readFileSync(file,"utf8"));}
function save(s){fs.writeFileSync(file,JSON.stringify(s));}
function icons(l){return l.length?" ["+l.map(function(n){return n.toLowerCase();}).join(" ")+"]":"";}
function label(s,t){var W=E.WORDS[t.w];return (t.owner==="foe"?"ITS ":W.my||t.mine?"MY ":"THE ")+(t.adj?t.adj+" ":"")+t.w;}
function bonds(s,t){var r=[],n=function(i){return i==="me"?"you":i==="foe"?"it":i;};if(t.love)r.push("loves "+n(t.love.to)+(t.love.n>1?" x"+t.love.n:""));if(t.hate)r.push("hates "+n(t.hate));if(t.wed)r.push("married to "+n(t.wed));if(t.as)r.push("is "+n(t.as)+" now");
  if(t.line)r.push("\u201C"+t.line.text+"\u201D "+(t.line.left>=99?"for good":"x"+t.line.left));return r.length?"  <"+r.join("; ")+">":"";}
function screen(s){
  var m=s.map,i;out("");
  if(s.phase==="won"){out("YOU WIN. "+s.stats.said+" sentences. Best: "+s.stats.best.text);return;}
  if(s.phase==="lost"){out("YOU ARE OUT OF WORDS. "+s.stats.said+" sentences. Best: "+s.stats.best.text);return;}
  if(s.phase==="map"){out("MAP  floor "+(s.floor+1)+"  you "+s.me.hp+"/"+s.me.max+(s.mine?"  with you: MY "+(s.mine.adj?s.mine.adj+" ":"")+s.mine.w:"")+(s.marks.length?"  marks "+s.marks.map(function(k){return E.MARKS[k].glyph;}).join(" "):""));
    E.reachable(s).forEach(function(n){var q=m.rows[m.row+1][n];out("  go "+n+"   "+q.type+(q.foe?" "+E.FOES[q.foe].name:""));});return;}
  if(s.phase==="reward"){var r=s.reward;out("TAKE A WORD");r.words.forEach(function(w,i){out("  take "+(i+1)+"  "+w+"   "+E.WORDS[w].text);});r.marks.forEach(function(k,i){out("  mark "+(i+1)+"  "+E.MARKS[k].glyph+"  "+E.MARKS[k].text);});
    if(r.home.length)out("SOMETHING HERE WOULD LIKE TO COME WITH YOU"+(s.mine?" (instead of MY "+s.mine.w+")":""));r.home.forEach(function(h,i){out("  home "+(i+1)+"  MY "+(h.adj?h.adj+" ":"")+h.w);});out("  skip");return;}
  if(s.phase==="well"){out("WELL  you "+s.me.hp+"/"+s.me.max+"   heal | grow");return;}
  if(s.phase==="grave"){out("GRAVE  bury up to "+s.left+": "+s.vocab.map(function(v){return v.w;}).join(" "));return;}
  if(s.phase==="booth"){out("CONFESSION  unsay up to "+s.left);s.heard.forEach(function(h,i){out("  "+(i+1)+"  \u201C"+E.back(s,h)+"\u201D");});return;}
  var f=s.foe,p=E.intent(s);
  out((f.hard?"HARD ":"")+f.name+"  "+f.hp+"/"+f.max+icons(E.natures(s,"foe"))+(f.fire?"  ON FIRE":"")+bonds(s,f)+"      "+f.trick+(f.note?"   ("+f.note+")":""));
  if(p.lines)p.lines.forEach(function(l){out("  \u201C"+l.text+".\u201D   "+l.caption);});else out("  \u201C"+p.text+"\u201D");
  if(p.saved)out("  saving for later ("+p.saved.in+"): \u201C"+p.saved.text+".\u201D  "+p.saved.caption);if(p.after)out("  after that: \u201C"+p.after+"\u201D");
  if(p.cost)out("  as it stands you lose "+p.cost+(p.dies?". THAT IS ALL YOU HAVE":""));
  s.room.forEach(function(t){out("     * "+label(s,t)+icons(E.natures(s,t.id))+bonds(s,t));});
  out("YOU "+s.me.hp+"/"+s.me.max+icons(E.natures(s,"me"))+(s.me.fire?"  ON FIRE":"")+bonds(s,s.me));
  out("  "+s.hand.map(function(h){return h.black?"\u2588\u2588\u2588\u2588":h.w;}).join("   "));
}
function ids(s,ws){
  var L=[],used={};
  ws.forEach(function(w){
    w=String(w).toUpperCase();
    if(w==="ME"||w==="I")return L.push("me");if(w==="FOE"||w==="IT"||s.foe&&w===s.foe.name)return L.push("foe");
    var st=L.length?E.chips(s,L):[];if(st.length&&/^\d+$/.test(w))return L.push((st[w-1]||{}).id||"?");
    var h=s.hand.filter(function(h){return h.w===w&&!used[h.id];})[0],t=s.room.filter(function(t){return t.w===w;})[0];
    if(t&&!(h&&E.WORDS[w].kind!=="noun"))return L.push(t.id);if(h){used[h.id]=1;return L.push(h.id);}L.push("?"+w);
  });return L;
}
function show(s,L){
  var p=E.preview(s,L);if(!p)return out("  (not lit)");
  out("  "+p.text+(p.ok?".":" ..."));if(p.ok)out("      "+p.result+(p.dies?"   !!":""));
  else{var c=E.chips(s,L);if(c.length)c.forEach(function(q,i){out("      "+(i+1)+"  "+q.text);});}
  return p;
}
function name(s,id){var h=s.hand.filter(function(h){return h.id===id;})[0];return h?h.w:id;}
function options(s,n,sd){
  var L=E._all?E._all(s):all(s),seen={},k=0,i;sd=sd||1;
  for(i=0;i<L.length&&k<n;i++){var q=L[(i*7919+sd*104729)%L.length],p=E.preview(s,q);if(!p||!p.ok||seen[p.result])continue;seen[p.result]=1;show(s,q);k++;}
}
/* every sentence the screen would let you build (capped) */
function all(s,cap){
  var out=[];(function go(ids,d){var p=E.next(s,ids);Object.keys(p).forEach(function(id){if(out.length>(cap||4000))return;var q=ids.concat([id]),r=E._.read(s,q);if(r&&r.ok)out.push(q);if(d<9)go(q,d+1);});})([],0);return out;
}
function narrate(ev){ev.forEach(function(e){if(e.e==="say")out((e.who==="me"?"YOU: ":"  -- ")+(e.who==="me"?e.text+".":"\u201C"+e.text+"\u201D"));else if(e.text)out("     "+e.text);});}
module.exports={all:all};
if(require.main!==module)return;
if(!a.length){out(fs.readFileSync(__filename,"utf8").split("*/")[0]);process.exit();}
var s,c=a[0],r=a.slice(1),A=null;
if(c==="new"){if(r[2])file=r[2];s=E.newRun({seed:+r[0]||1,char:r[1],first:r[3]==="first"});save(s);out(E.HINTS.join("\n"));screen(s);process.exit();}
s=load();
if(c==="say")A={t:"say",ids:ids(s,r)};else if(c==="hush")A={t:"hush"};else if(c==="swallow")A={t:"swallow",ids:ids(s,r)};
else if(c==="go")A={t:"enter",node:+r[0]};else if(c==="take")A={t:"take",i:r[0]-1};else if(c==="mark")A={t:"takeMark",i:r[0]-1};else if(c==="home")A={t:"home",i:r[0]-1};
else if(c==="bury")A={t:"bury",id:(s.vocab.filter(function(v){return v.w===r[0].toUpperCase();})[0]||{}).id};else if(c==="unsay")A={t:"unsay",i:r[0]-1};
else if(/^(skip|skipWord|skipHome|heal|grow|leave)$/.test(c))A={t:c};
if(A){if(!E.canAct(s,A)){out("(not lit)");if(c==="say")show(s,A.ids);}else{narrate(E.act(s,A));save(s);screen(s);}}
else if(c==="try")show(s,ids(s,r));
else if(c==="next"){var L=ids(s,r),N=E.next(s,L);out("  "+Object.keys(N).map(function(id){var q=N[id],ch=E.chips(s,L).filter(function(x){return x.id===id;})[0];return (ch?ch.text:name(s,id))+(q.fizzle?" (fizzles)":q.none?" (no use)":q.twice?" (twice)":"");}).join(" | "));}
else if(c==="options")options(s,+r[0]||8,+r[1]||s.stats.turns+1);
else screen(s);
