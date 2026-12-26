/* UI: everything on top of the stage. Objects are painted pixel by pixel in the floor's four tones; the rules live in engine.js.
   1 pixels  2 painters  3 helpers  4 screens  5 fight  6 animation  7 sheets  8 input  9 start */
(function(){
"use strict";
var $=function(s,r){return (r||document).querySelector(s);},$$=function(s,r){return [].slice.call((r||document).querySelectorAll(s));};
var app=$("#app"),ui=$("#ui"),fx=$("#fx"),over=$("#over"),hintEl=$("#hint"),wipeEl=$("#wipe"),cvs=$("#stage"),live=$("#live");
var E=window.Engine||{},W=E.WORDS||{},CH=E.CHARS||{},MK=E.MARKS||{},FO=E.FOES||{};
var still=window.matchMedia&&matchMedia("(prefers-reduced-motion:reduce)").matches;

/* ================= 1 pixels ================= */
var PALS=[["#0b0a10","#2b2838","#8d8699","#ece5d5"],["#06110f","#143a38","#5fa08f","#e2f3df"],["#120708","#47181c","#c0604a","#f6dfc0"]];
var ROOM=["crypt","cistern","archive"],FNAME=["The Crypt","The Cistern","The Archive"];
var pal=PALS[0],palI=-1,U=2; /* U = css px per drawn pixel */
var B8=(function(){var a=[];for(var y=0;y<8;y++)for(var x=0;x<8;x++){var v=0,s=32,p=x,q=y;for(var i=0;i<3;i++){var bx=p&1,by=q&1;v+=s*(bx===by?(bx?1:0):(bx?2:3));p>>=1;q>>=1;s/=4;}a.push(v/2);}return a;})();
function Px(w,h){w=Math.max(1,Math.round(w));h=Math.max(1,Math.round(h));
  var c=document.createElement("canvas");c.width=w;c.height=h;var g=c.getContext("2d");
  var P={c:c,g:g,w:w,h:h,pal:pal,
    r:function(x,y,w,h,t){if(w>0&&h>0){g.fillStyle=P.pal[t];g.fillRect(Math.round(x),Math.round(y),Math.round(w),Math.round(h));}},
    x:function(x,y,w,h){g.clearRect(x,y,w,h);},
    /* ordered dither: k = share 0..1 (number or function of x,y in the box) of tone t over tone u (u null = leave) */
    d:function(x,y,w,h,k,t,u){x=Math.round(x);y=Math.round(y);w=Math.round(w);h=Math.round(h);var f=typeof k==="function";
      if(u!==null&&u!==undefined)P.r(x,y,w,h,u);g.fillStyle=P.pal[t];
      for(var j=0;j<h;j++)for(var i=0;i<w;i++){var v=f?k(i/w,j/h,i,j):k;if(B8[((y+j)&7)*8+((x+i)&7)]<v*32)g.fillRect(x+i,y+j,1,1);}},
    line:function(x0,y0,x1,y1,s,t){x0=Math.round(x0);y0=Math.round(y0);x1=Math.round(x1);y1=Math.round(y1);var n=Math.max(Math.abs(x1-x0),Math.abs(y1-y0),1);
      for(var i=0;i<=n;i++)P.r(Math.round(x0+(x1-x0)*i/n-(s-1)/2),Math.round(y0+(y1-y0)*i/n-(s-1)/2),s,s,t);},
    url:function(){return "url("+c.toDataURL()+")";}};
  return P;}
/* icons: rows of characters. x = ink, o = second ink, . = nothing */
var ICONS={
 sword:"........xxx|.......xxxx|......xxxx.|.....xxxx..|....xxxx...|.x.xxxx....|.xxxxx.....|..xxx......|.xxxxx.....|xxx..x.....|xx.........",
 shield:"xxxxxxxxxxx|xooooxxxxxx|xooooxxxxxx|xooooxxxxxx|xooooxxxxxx|xxxxxoooooo|xxxxxooooox|.xxxxoooox.|..xxxooox..|...xxoox...|.....x.....",
 blood:".....x.....|.....x.....|....xxx....|....xxx....|...xxxxx...|..xxxxxxx..|..xoxxxxx..|.xxoxxxxxx.|.xxooxxxxx.|..xxxxxxx..|...xxxxx...",
 heart:"...........|.xxx...xxx.|xxxxx.xxxxx|xxooxxxxxxx|xxoxxxxxxxx|xxxxxxxxxxx|.xxxxxxxxx.|..xxxxxxx..|...xxxxx...|....xxx....|.....x.....",
 curse:"..xxxxxxx..|.x.......x.|x..xxxxx..x|x.x.....x.x|x.x.xxx.x.x|x.x.x.x.x.x|x.x...x.x.x|x..xxx..x.x|.x......x.x|..xxxxxx..x|.........x.",
 ear:"...xxxxx...|..xx...xx..|.xx.....xx.|.x..xxx..x.|.x.x...x.x.|.x.....x.x.|..xx.xx.xx.|...x.x..x..|...xx..xx..|....xxxx...|...........",
 book:"...........|.xxxx.xxxx.|xooooxoooox|xoxxoxoxxox|xooooxoooox|xoxxoxoxxox|xooooxoooox|xoxxoxoxxox|xooooxoooox|.xxxxxxxxx.|.....x.....",
 pause:"...........|..xxx.xxx..|..xxx.xxx..|..xxx.xxx..|..xxx.xxx..|..xxx.xxx..|..xxx.xxx..|..xxx.xxx..|..xxx.xxx..|..xxx.xxx..|...........",
 close:"xx.......xx|xxx.....xxx|.xxx...xxx.|..xxx.xxx..|...xxxxx...|....xxx....|...xxxxx...|..xxx.xxx..|.xxx...xxx.|xxx.....xxx|xx.......xx",
 left:"......xx...|.....xxx...|....xxxx...|...xxxxx...|..xxxxxx...|.xxxxxxx...|..xxxxxx...|...xxxxx...|....xxxx...|.....xxx...|......xx...",
 right:"...xx......|...xxx.....|...xxxx....|...xxxxx...|...xxxxxx..|...xxxxxxx.|...xxxxxx..|...xxxxx...|...xxxx....|...xxx.....|...xx......",
 down:"...........|...........|xxxxxxxxxxx|oxxxxxxxxxo|.oxxxxxxxo.|..oxxxxxo..|...oxxxo...|....oxo....|.....o.....|...........|...........",
 up:"...........|...........|.....o.....|....oxo....|...oxxxo...|..oxxxxxo..|.oxxxxxxxo.|oxxxxxxxxxo|xxxxxxxxxxx|...........|...........",
 skull:"..xxxxxxx..|.xxxxxxxxx.|xxxxxxxxxxx|xx..xxx..xx|xx..xxx..xx|xxxxx.xxxxx|.xxxx.xxxx.|..xxxxxxx..|..x.x.x.x..|..x.x.x.x..|...........",
 bolt:"......xxxx.|.....xxxx..|....xxxx...|...xxxx....|..xxxxxxxx.|.....xxxx..|....xxxx...|...xxx.....|..xxx......|.xx........|x..........",
 glue:".xxxxxxxxx.|xxxxxxxxxxx|xoxxxxxxxxx|xxxxxxxxxxx|x.xxx.xxx.x|x.xx..xx..x|..xx..x...x|...x..x....|...x.......|...x.......|...........",
 hand:"....x......|..x.x.x....|..x.x.x.x..|..x.x.x.x..|..xxxxxxx..|x.xxxxxxx..|xxxxxxxxx..|.xxxxxxxx..|..xxxxxxx..|...xxxxx...|...xxxxx...",
 again:"...xxxxx.x.|..xx...xxx.|.xx....xxx.|.x....xxxx.|.x.........|.x.......x.|.x.......x.|.xx.....xx.|..xx...xx..|...xxxxx...|...........",
 lock:"...xxxxx...|..xx...xx..|..x.....x..|..x.....x..|.xxxxxxxxx.|.xxxx.xxxx.|.xxx...xxx.|.xxxx.xxxx.|.xxxx.xxxx.|.xxxxxxxxx.|..........."};
var icC={};
function icUrl(n,t,o){var k=palI+n+t+(o===undefined?"":o);if(icC[k])return icC[k];var a=(ICONS[n]||ICONS.close).split("|"),P=Px(11,11);
  a.forEach(function(r,y){for(var x=0;x<11;x++){if(r[x]==="x")P.r(x,y,1,1,t);else if(r[x]==="o")P.r(x,y,1,1,o===undefined?(t===3?2:t===0?1:0):o);}});return icC[k]=P.url();}
function ic(n,t,c){return '<i class="ic '+(c||"")+'" style="background-image:'+icUrl(n,t===undefined?3:t)+'"></i>';}

/* ================= 2 painters: size in drawn pixels -> picture ================= */
/* silhouettes of the five kinds: how far row y of a face of height f is cut in from the left and right */
var CUT={
  verb:function(y,f){var a=[2,1,0],e=f-1-y,c=Math.max(a[y]||0,a[e]||0);return [c,c];},
  amt:function(y,f){return [y===0||y===f-1?1:0,y===0||y===f-1?1:0];},
  whom:function(y,f){var m=(f-1)/2;return [y===0||y===f-1?1:0,Math.round(Math.abs(y-m)*.62)];},
  how:function(y,f){return [Math.round((f-1-y)*.26),Math.round(y*.26)];},
  when:function(y,f){var m=Math.abs(y-(f-1)/2),n=m<3?3:m<4?2:0;return [n,n];},
  and:function(y,f){var a=[4,3,2,1],e=f-1-y,c=Math.max(a[y]||0,a[e]||0);return [c,c];}
};
function sil(P,k,w,f,dx,dy,t,grow){var c=CUT[k];grow=grow||0;for(var y=0;y<f;y++){var i=c(y,f);P.r(i[0]+dx-grow,y+dy-grow,w-i[0]-i[1]+grow*2,1+grow*2,t);}}
var PAINT={
  tile:function(P,k,st){var w=P.w-2,h=P.h-1,f=h-4,y,i,c=CUT[k]||CUT.amt;
    P.g.save();P.g.translate(1,1);
    sil(P,k,w,f,0,0,0,1);sil(P,k,w,f,0,1,0,1);sil(P,k,w,f,0,2,0,1);
    /* the body of the sort under its face */
    for(y=0;y<f;y++){i=c(y,f);P.d(i[0],y+3,w-i[0]-i[1],1,.5,k==="verb"||k==="amt"?2:1,k==="verb"||k==="amt"?1:0);}
    var face=k==="verb"?3:k==="amt"?2:k==="whom"?1:0,rim=k==="verb"?3:k==="amt"?3:k==="whom"?2:3;
    sil(P,k,w,f,0,0,rim);
    for(y=1;y<f-1;y++){i=c(y,f);var j0=Math.max(i[0],c(y-1,f)[0],c(y+1,f)[0]),j1=Math.max(i[1],c(y-1,f)[1],c(y+1,f)[1]);P.r(j0+1,y,w-j0-j1-2,1,face);}
    if(k==="verb"){P.d(3,f-6,w-6,5,function(x,y){return y*.45*(x*.7+.3);},2);P.x(w/2-2,f,4,3);P.r(w/2-3,f-2,6,2,0);P.r(w/2-2,f-4,4,2,0);P.r(w/2-3,f,6,3,0);}
    if(k==="amt"){for(i=4;i<w-2;i+=4)P.r(i,f-(i%16===4?4:3),1,i%16===4?3:2,0);P.r(1,f-1,w-2,1,1);}
    if(k==="whom"){P.r(w-9,f/2-1,2,2,0);P.d(1,f-5,w-10,4,function(x,y){return y*.5;},0);}
    if(k==="how"){for(y=1;y<f-1;y++){i=c(y,f);if(y%4<2){P.r(i[0]+1,y,3,1,2);P.r(w-i[1]-4,y,3,1,2);}}}
    if(k==="when"){P.d(1,1,w-2,f-2,function(x,y,a,b){var q=c(b+1,f);return a<q[0]||a>=w-2-q[1]?0:.36;},2);}
    if(k==="and"){P.d(4,4,w-8,f-8,.25,1);P.r(0,f/2-3,3,6,3);P.r(w-3,f/2-3,3,6,3);}
    if(st==="stuck"){for(i=0;i<w;i++){var l=3+((i*7+((i/5)|0)*11)%9);P.r(i,0,1,l,2);P.r(i,l,1,1,3);if(i%5===1)P.r(i,1,2,2,3);}}
    P.g.restore();},
  sock:function(P,k){var w=P.w-2,f=P.h-5;P.g.save();P.g.translate(1,1);sil(P,k,w,f,0,2,1);P.g.translate(1,1);sil(P,k,w-2,f-2,0,2,0);P.d(3,f-5,w-8,3,.3,1);P.g.restore();},
  /* an empty place on the paper: dashes in the silhouette of the kind that belongs there */
  slot:function(P,k){var w=P.w-2,f=P.h-5,c=CUT[k],y,i;P.d(4,3,w-6,f-4,.12,2);
    for(y=0;y<f;y++){i=c(y,f);if(y<1||y>f-2){for(var x=i[0];x<w-i[1];x++)if(x%6<4)P.r(x+1,y+1,1,1,1);}else if(y%6<4){P.r(i[0]+1,y+1,1,1,1);P.r(w-i[1],y+1,1,1,1);}}},
  big:function(P,off){var w=P.w,h=P.h,f=h-5;
    if(off){step(P,0,0,w,f+1,3,1);step(P,1,1,w-2,f-1,3,0);P.d(2,2,w-4,f-3,.18,1);step(P,8,5,w-16,f-9,2,0);return;}
    step(P,0,4,w,h-4,3,1);P.d(1,h-6,w-2,5,.5,2);step(P,0,0,w,f+1,3,0);step(P,0,0,w,f,3,3);
    P.d(2,f-8,w-4,7,function(x,y){return y*.6;},2);
    [[4,3],[w-7,3],[4,f-6],[w-7,f-6]].forEach(function(q){P.r(q[0],q[1]+1,3,1,0);P.r(q[0]+1,q[1],1,3,0);});},
  btn:function(P,off){var w=P.w,h=P.h,f=h-4;
    step(P,0,3,w,h-3,2,1);P.d(1,h-4,w-2,3,.5,2);step(P,0,0,w,f+1,2,0);step(P,0,0,w,f,2,off?1:2);step(P,1,1,w-2,f-2,2,off?0:1);
    if(!off){P.d(2,f-7,w-4,5,function(x,y){return y*.7;},0);P.r(3,1,w-6,1,3);}},
  frame:function(P,a){var w=P.w,h=P.h;step(P,0,0,w,h-2,3,a==="hot"?3:2);step(P,1,1,w-2,h-4,3,0);P.d(3,h-2,w-6,2,.5,1);
    P.r(3,3,2,1,2);P.r(3,3,1,2,2);P.r(w-5,3,2,1,2);P.r(w-4,3,1,2,2);P.r(3,h-6,2,1,2);P.r(3,h-7,1,2,2);P.r(w-5,h-6,2,1,2);P.r(w-4,h-7,1,2,2);
    if(a==="hot")P.d(2,h-12,w-4,8,function(x,y){return y*.5;},1);},
  paper:function(P){var w=P.w,h=P.h,x;P.r(0,1,w,h-4,3);
    for(x=0;x<w;x++){var a=(x*5+((x/7)|0)*3)%11<4?1:0,b=(x*3+((x/5)|0)*7)%9<4?1:0;P.r(x,0,1,1,a?3:0);P.r(x,h-3-b,1,b+1,0);P.r(x,h-4-b,1,1,2);}
    for(x=5;x<w-3;x+=9){P.r(x,2,2,1,2);}
    P.d(0,h-9,w,5,function(x,y){return y*.3;},2);P.d(0,1,8,h-5,function(x){return (1-x)*.5;},2);P.d(w-8,1,8,h-5,function(x){return x*.5;},2);P.d(0,h-2,w,1,.5,1);},
  card:function(P){var w=P.w,h=P.h;step(P,0,2,w,h-2,3,0);step(P,0,0,w,h-3,3,3);P.d(3,h-3,w-4,2,.5,2);P.d(1,h-11,w-2,7,function(x,y){return y*.35;},2);
    P.r(4,3,w-8,1,2);P.r(4,h-7,w-8,1,2);},
  tag:function(P){var w=P.w,h=P.h,m=w/2|0;P.r(m-14,0,1,5,3);P.r(m+13,0,1,5,3);step(P,0,3,w,h-3,3,0);step(P,1,3,w-2,h-5,3,3);P.d(2,h-9,w-4,6,function(x,y){return y*.45;},2);
    P.r(m-15,5,3,3,0);P.r(m+12,5,3,3,0);P.r(m-14,0,1,6,3);P.r(m+13,0,1,6,3);},
  bubble:function(P){var w=P.w,h=P.h,f=h-8,i,m=w/2|0;step(P,0,0,w,f+1,4,0);step(P,1,1,w-2,f-1,4,3);
    for(i=0;i<7;i++){P.r(m-2,f-1+i,9-i,1,0);P.r(m-1,f-2+i,7-i,1,3);}P.d(3,f-7,w-6,6,function(x,y){return y*.4;},2);},
  slip:function(P){var w=P.w,h=P.h;P.r(0,1,w,h-2,0);P.r(1,1,w-2,h-3,3);for(var x=1;x<w-1;x+=2)P.r(x,h-3,1,1,0);P.d(1,h-8,w-2,5,function(x,y){return y*.4;},2);},
  /* a scrap of paper torn out of somebody's book */
  scrap:function(P,n){var w=P.w,h=P.h,y,x;n=+n||0;for(y=0;y<h-3;y++){var a=((y*7+n*5+((y/3)|0)*5)%7)>>1,b=((y*5+n*3+((y/4)|0)*3)%9)>>1;P.r(a,y+2,w-a-b,1,0);P.r(a,y,w-a-b,2,3);}
    P.d(4,h-9,w-8,5,function(x,y){return y*.35;},2);P.d(w-16,2,12,h-6,function(x){return x*.4;},2);if(n<9){for(y=3;y<h-6;y+=3)P.r(72,y,1,2,2);}},
  ear:function(P){var w=P.w,h=P.h;step(P,0,0,w,h,2,1);step(P,1,1,w-2,h-2,2,0);P.d(1,1,w-2,h-2,function(x,y){return .3*x;},1);},
  edge:function(P){var w=P.w,h=P.h;for(var x=0;x<w;x++){var t=x%12;P.r(x,t<6?Math.abs(3-t)>>1:2,1,h,t===5||t===11?0:2);}P.d(0,3,w,h-3,function(x,y){return y;},1);P.r(0,h-2,w,2,0);},
  thumb:function(P,on){var w=P.w,h=P.h;step(P,0,0,w,h,3,on?3:1);step(P,1,1,w-2,h-2,3,0);P.d(2,2,w-4,h-4,function(x,y){return y*(on?.9:.4);},1);if(on)P.r(3,h-3,w-6,2,3);}
};
function step(P,x,y,w,h,n,t){for(var i=0;i<n;i++){var c=n-i;P.r(x+c,y+i,w-2*c,1,t);P.r(x+c,y+h-1-i,w-2*c,1,t);}P.r(x,y+n,w,h-2*n,t);}
var paintC={},paintN=0;
function paint(el){var d=el.getAttribute("data-p");if(!d)return;var w=Math.round(el.offsetWidth/U),h=Math.round(el.offsetHeight/U);if(!w||!h)return;
  var k=palI+d+"|"+w+"|"+h;if(el._pk===k)return;el._pk=k;
  if(!paintC[k]){if(++paintN>900){paintC={};paintN=0;}var a=d.split(":"),P=Px(w,h);try{(PAINT[a[0]]||PAINT.frame)(P,a[1],a[2]);}catch(e){console.error(e);}paintC[k]=P.url();}
  el.style.backgroundImage=paintC[k];}
var RO=window.ResizeObserver?new ResizeObserver(function(l){l.forEach(function(e){paint(e.target);});}):null;
function paintAll(r){$$("[data-p]",r||app).forEach(function(e){paint(e);if(RO&&!e._ro){e._ro=1;RO.observe(e);}});}

/* a row of teeth is a life bar. Whole teeth, one chipped tooth, bare gum. Hatched = about to go. Armour is a brace. */
function teeth(cv,o){if(!cv)return;var W2=Math.ceil(cv.offsetWidth/U),H=Math.ceil(cv.offsetHeight/U);if(!W2)return;
  var key=[palI,W2,H,o.hp,o.max,o.loss,o.arm>0].join();if(cv._k===key)return;cv._k=key;
  var P=Px(W2,H),N=Math.max(8,Math.min(o.max,Math.round(W2/14))),gum=o.up?Math.max(5,H-16):6,L=Math.min(14,H-gum),i,x;
  if(o.up){P.g.translate(0,H);P.g.scale(1,-1);}
  var base=H-gum;
  for(i=0;i<N;i++){
    var x0=Math.round(i*W2/N),x1=Math.round((i+1)*W2/N),w=x1-x0-1,u=Math.abs((i+.5)/N-.5)*2,ty=u<.3?0:u<.5?1:2;
    var len=L-(ty===2?3:ty===1?0:1)-((i*7)%3===0?1:0),per=o.max/N,fr=Math.max(0,Math.min(1,(o.hp-i*per)/per)),after=Math.max(0,Math.min(1,(o.hp-(o.loss||0)-i*per)/per));
    if(o.hp>0&&i===0)fr=Math.max(fr,.2);
    if(fr<=0){P.r(x0+2,base-1,w-3,2,0);P.r(x0+3,base-2,Math.max(1,w-6),1,0);continue;}
    var ln=fr<.999?Math.max(4,Math.round(len*(.3+.6*fr))):len,broke=fr<.999;
    P.r(x0,base-ln+1,w+1,ln+2,0);
    for(x=0;x<w;x++){var e=Math.min(x,w-1-x),t=broke?((x*5)%4):ty===0?(e<1?1:0):ty===1?Math.round(Math.max(0,(w/2-e-1)*.7)):(e<1?2:Math.abs(x-w/2)<1.6?2:0);
      P.r(x0+x,base-ln+t-1,1,1,0);P.r(x0+x,base-ln+t,1,ln-t+2,3);}
    P.d(x0+w-3,base-ln+3,3,ln-2,.5,2);P.d(x0,base-3,w,3,function(a,b){return .3+b*.6;},2);
    if(!o.up&&ln>7)P.r(x0+2,base-ln+3,1,3,3);
    if(o.loss&&after<fr){var keep=Math.round(ln*(after<=0?0:after/fr));for(var y=0;y<ln-keep-1;y++)for(x=1;x<w-1;x++)if(((x+y)&3)<2)P.r(x0+x,base-ln+y+2,1,1,0);}
  }
  P.r(0,base+1,W2,gum,1);
  for(i=0;i<N;i++){x=Math.round(i*W2/N);P.r(x-1,base-1,2,2,1);P.r(x+3,base+1,Math.round(W2/N)-6,1,2);}
  P.d(0,base+3,W2,gum-3,function(a,b){return .4+b*.7;},0);
  if(o.arm>0){var by=base-7;for(i=0;i<N;i++){if((o.hp-i*o.max/N)<=0)break;x=Math.round((i+.5)*W2/N);P.r(x-7,by+1,15,3,0);P.r(x-7,by+2,15,1,2);P.r(x-3,by-1,6,7,0);P.r(x-2,by,4,5,3);P.r(x-1,by+2,2,1,0);}}
  cv.width=P.c.width;cv.height=P.c.height;cv.getContext("2d").drawImage(P.c,0,0);}

/* ================= 3 helpers ================= */
function esc(s){return String(s===undefined||s===null?"":s).replace(/[&<>"']/g,function(c){return {"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c];});}
function title(s){return String(s||"").toLowerCase().replace(/(^|\s)([a-z])/g,function(m,a,b){return a+b.toUpperCase();});}
function bl(s){return title(s).replace(/O/g,"o").replace(/^I/,"i").replace(/(^| )A/g,"$1a");}
function low(ws){var s=(ws||[]).join(" ").toLowerCase();return s.charAt(0).toUpperCase()+s.slice(1);}
function ls(k,v){try{if(v===undefined)return localStorage.getItem(k);if(v===null)localStorage.removeItem(k);else localStorage.setItem(k,v);}catch(e){}return null;}
function word(t){return W[t]||{w:t,kind:"amt",letter:String(t||"?").charAt(0),text:"",rarity:1};}
function split(t){var p=String(t).split(" "),l=p[p.length-1];return {pre:p.length>1?p.slice(0,-1).join(" "):"",ini:l.charAt(0),rest:l.slice(1)};}
var KIND={verb:"verb",amt:"number",whom:"target",how:"how",when:"if",and:"and"};
function tile(t,o){o=o||{};var d=word(t),s=split(t),k=d.kind,tag=o.tag||"span";
  return "<"+tag+' class="w '+(o.cls||"")+'" data-k="'+k+'" data-w="'+esc(t)+'"'+(o.id!==undefined?' data-id="'+o.id+'"':"")+(o.a?' data-a="'+o.a+'"':"")+
    ' data-p="'+(o.p||"tile")+":"+k+(o.st?":"+o.st:"")+'"'+(tag==="button"?' type="button" aria-label="'+esc(t+", "+KIND[k]+(o.lab?", "+o.lab:""))+'"':"")+">"+
    (s.pre?'<span class="pre">'+esc(s.pre)+"</span>":"")+(k==="and"?'<span class="rest">AND</span>':'<span class="ini">'+esc(s.ini)+'</span><span class="rest">'+esc(s.rest)+"</span>")+
    (o.cnt>1?'<span class="cnt">'+o.cnt+"</span>":"")+(o.st==="stuck"?ic("glue",3):"")+"</"+tag+">";}
function btn(a,t,o){o=o||{};return '<button type="button" class="btn '+(o.c||"")+'" data-a="'+a+'" data-p="'+(/big/.test(o.c||"")?"big":"btn")+(o.off?":off":"")+'"'+(o.off?" disabled":"")+">"+t+"</button>";}
function ibtn(a,i,lab){return '<button type="button" class="ibtn" data-a="'+a+'" aria-label="'+esc(lab)+'">'+ic(i)+"</button>";}
function box(){return {w:app.clientWidth||390,h:app.clientHeight||844};}
/* one drawn pixel (2 css px) is always a whole number of screen pixels: 2.625 dpr gives 5, not 5.25 */
var ZF=1;function snap(){var d=2*(window.devicePixelRatio||1),k=Math.max(1,Math.floor(d+.3)),z;while(k>2&&k>d*.6&&innerHeight*d/k<600)k--;z=k/d;app.style.zoom=Math.abs(z-1)<.002?"":z;
  var p=document.createElement("i");p.style.cssText="position:absolute;width:100px;height:1px;visibility:hidden";app.appendChild(p);ZF=p.getBoundingClientRect().width/100||1;p.remove();}
function rel(el){var a=app.getBoundingClientRect(),r=el.getBoundingClientRect();return {x:(r.left-a.left)/ZF,y:(r.top-a.top)/ZF,w:r.width/ZF,h:r.height/ZF};}
function say2(t){live.textContent=t;}

/* sound: audio.js may be missing or call things differently; never let it break the game */
var opt={sound:ls("sen_sound")!=="0",music:ls("sen_music")!=="0"};
var SN={lift:"unplace",hurt:"hit",arm:"armor",block:"armor",die:"bighit",mark:"reward",slam:"bighit",rise:"itrise",step:"door",bury:"door",unsay:"swallow",open:"tap",close:"tap",slur:"swallow",attack:"",trick:"stuck",deny:"stuck",voice:"say",end:"tap",draw:"",take:"reward",it:"itsay"};
function au(){return window.Sfx||null;}
function snd(n,x){var a=au();if(!a||!opt.sound)return;n=SN[n]===undefined?n:SN[n];if(n==="hit"&&x>=15)n="bighit";if(n==="match"){n="place";x="when";}if(n)try{a.play(n,x);}catch(e){}}
var track=null;
function music(n,i){track=n==="map"||n==="fight"||n==="room"?ROOM[i||0]:n==="it"?"it":n==="title"||n==="won"?"title":null;var a=au();if(a)try{a.music(opt.music?track:null);}catch(e){}}
function audioOpt(){var a=au();if(a)try{a.mute(!opt.sound&&!opt.music);a.music(opt.music?track:null);}catch(e){}}

/* stage */
var ST=window.Stage?Stage.create(cvs,{pixel:2,palette:pal}):{ok:false},noop=function(){};
["set","preload","hit","attack","speak","die","shake","palette","frame","pixel","pause","resume"].forEach(function(k){if(!ST[k])ST[k]=noop;});
if(!ST.ok)cvs.className="off";
var stKey="",stH=0,frameM="full",frameO={top:0,bot:0};
function stage(room,cre,grow){var k=room+"|"+cre+"|"+(grow||0);if(k===stKey)return;stKey=k;ST.set(room,cre||"",{grow:grow||0,seed:1});}
function stageH(h){h=Math.round(h);if(h!==stH){stH=h;if(ST.height)ST.height(h);else cvs.style.height=h+"px";}}
function pixel(){var b=box(),p=b.w*b.h>1100000?4:b.w>700?3:2;ST.pixel(p);}
/* the creature always stands clear of whatever the interface puts above and below it */
ST.frame(function(w,h){var p=cvs._px||2,H=h*p,W3=w*p,t=frameO.top,b=frameO.bot,free=Math.max(80,H-t-b),tall=frameO.tall||2.45,wide=frameO.wide||2.5;
  var wpp=Math.max(tall/free,wide/W3);var spare=free-tall/wpp;return [wpp*H,-(b+spare*(frameO.mid===undefined?0:frameO.mid))*wpp+(frameO.y0||0),-(frameO.x||0)*wpp,0];});
function floorPal(i){i=Math.max(0,Math.min(2,i|0));if(i===palI)return;palI=i;pal=PALS[i];var r=document.documentElement.style;
  pal.forEach(function(c,j){r.setProperty("--c"+j,c);});
  function sw(n,w,f){var P=Px(w,w);f(P);r.setProperty(n,P.url());}
  sw("--d1",2,function(P){P.r(0,0,1,1,1);});sw("--d2",8,function(P){P.d(0,0,8,8,.2,2);});sw("--d3",2,function(P){P.r(0,0,2,2,1);P.r(0,0,1,1,2);P.r(1,1,1,1,2);});
  sw("--d12",2,function(P){P.r(0,0,1,1,1);P.r(1,1,1,1,2);});
  if(!ST.ok)r.setProperty("--sk",icUrl("skull",2,0));
  ST.palette(pal);wipes=[1,2,3,4,5,6].map(function(k){var P=Px(8,8);P.d(0,0,8,8,k/6,0);return P.url();});
  var m=$("meta[name=theme-color]");if(m)m.content=pal[0];
  $$("[data-p]").forEach(function(e){e._pk="";});}
var wipes=[];
var porC={};
function portrait(id,w,h,o,cb){if(!window.Stage||!Stage.portrait||!ST.ok)return cb(null);var k=[palI,id,w,h,JSON.stringify(o||{})].join();
  if(porC[k])return porC[k].then(cb);o=o||{};o.palette=o.palette||pal;porC[k]=Stage.portrait(id,w,h,o).catch(function(){return null;});porC[k].then(cb);}
function fillPortraits(r){$$("canvas[data-por]",r||app).forEach(function(c){var a=c.getAttribute("data-por").split(",");c.width=+a[1];c.height=+a[2];
  portrait(a[0],+a[1],+a[2],{frame:[2.5,-.02,0,0]},function(s){if(s)c.getContext("2d").drawImage(s,0,0);else fallback(c);});});}
function fallback(c){var P=Px(c.width,c.height),g=c.getContext("2d");var I=new Image();P.d(0,0,P.w,P.h,.2,2);g.drawImage(P.c,0,0);}

/* ================= state ================= */
var S=null,D=null,screen="",line=[],lastWord="",busy=false,fast=false,learnedBefore=[],sel=-1,queued=null,rowsMax=2,foeSeen="",lastPrev=null;
var SAVE="sen_save";
function save(){if(!S)return;if(S.phase==="won"||S.phase==="lost")ls(SAVE,null);else ls(SAVE,JSON.stringify(S));}
function load(){try{var s=JSON.parse(ls(SAVE)||"null");if(!s||s.v!==2||!CH[s.char]||!s.me||!(s.me.hp>0)||!s.map||!Array.isArray(s.map.rows)||s.map.rows.length!==6)return null;
  if(["map","fight","reward","well","grave","booth"].indexOf(s.phase)<0)return null;
  if(!Array.isArray(s.vocab)||!s.vocab.length||s.vocab.some(function(v){return !W[v.w];}))return null;
  if(!Array.isArray(s.marks)||s.marks.some(function(m){return !MK[m];})||!Array.isArray(s.said)||!s.stats||!s.stats.best)return null;
  if(s.phase==="fight"){if(!s.foe||!Array.isArray(s.hand)||s.hand.some(function(h){return !W[h.w];}))return null;if(!E.intent(s))return null;E.preview(s,s.hand.slice(0,2).map(function(h){return h.id;}));E.act(JSON.parse(JSON.stringify(s)),{t:"end"});}
  if(s.phase==="reward"&&(!s.reward||!Array.isArray(s.reward.words)||!Array.isArray(s.reward.marks)))return null;
  return s;}catch(e){return null;}}
function sync(){if(!S)return;D={me:copy(S.me),foe:S.foe?copy(S.foe):D&&D.foe||null};}
function copy(o){var r={},k;for(k in o)r[k]=o[k];return r;}

/* ================= 4 screens ================= */
var FULL={map:1};
function show(name){screen=name;app.setAttribute("data-screen",name);fx.innerHTML="";hint(null);
  var H=box().h;frameO={top:0,bot:0};
  if(name!=="fight"){stageH(H);}
  if(SCREEN[name])SCREEN[name]();
  if(name==="won"||name==="lost"||name==="clear"){var q=$(".moment>p",ui);if(q)frameO.bot=Math.max(120,H-rel(q).y-(name==="lost"?0:name==="won"?10:40));}
  paintAll();fillPortraits();gate();}
/* the stage sleeps under anything opaque */
function gate(){if(FULL[screen]||$(".sheet:not(.lo)",over))ST.pause();else ST.resume();}
async function go(name){busy=true;try{await wipe(true);show(name);await wipe(false);}finally{busy=false;}after();}
async function wipe(on){if(still){return;}wipeEl.style.display="block";for(var i=0;i<6;i++){wipeEl.style.backgroundImage=wipes[on?i:5-i];await sleep(24);}if(!on)wipeEl.style.display="none";}
function sleep(ms){return new Promise(function(r){setTimeout(r,ms);});}

function selfbar(){var n=S.said.length;return '<div class="selfbar"><span class="hp">'+ic("heart")+S.me.hp+"<small>/"+S.me.max+"</small></span>"+
  '<button type="button" data-a="marks" aria-label="Your marks">'+(S.marks.length?S.marks.map(function(m){return esc(MK[m].glyph.replace(/ /g,""));}).join(" "):'<span class="dim">no marks</span>')+"</button>"+
  '<button type="button" data-a="said" aria-label="What IT has learned: '+n+' sentences">'+ic("ear")+n+"</button>"+
  '<button type="button" data-a="vocab" aria-label="Your vocabulary: '+S.vocab.length+' words">'+ic("book")+S.vocab.length+"</button></div>";}
var LINES=["Careful. It listens.","Say something. I will.","Mind your words. I do.","Go on. I am all ears. Somebody has to be.","You again. In your own words, please."];
var SCREEN={
  title:function(){floorPal(0);var sv=load(),n=parseInt(ls("sen_runs")||"0",10)||0,b=box();stage("title","skull");
    var logo=b.w>=700?(b.h<760?136:180):b.w<375?100:120;
    frameO={top:logo+42,bot:(sv?296:232)+(b.h<700?-10:0),tall:2.0,wide:b.w<700?1.95:2.2,y0:.12,mid:.35};
    ui.innerHTML='<section class="title'+(b.w>=700&&b.h<900?" short":"")+'"><h1 class="logo" aria-label="Sentence">'+"Sentence".split("").map(function(c,i){return '<span aria-hidden="true" style="animation-delay:'+(i*60+(i%3)*30)+'ms">'+c+"</span>";}).join("")+"</h1>"+
      '<p class="sub"><span class="cap">Everything you say will be repeated.</span></p><div class="grow"></div>'+
      '<p class="say"><span class="cap">'+esc(LINES[n?(n%(LINES.length-1))+1:0])+'</span></p><div class="go">'+
      (sv?btn("continue","Continue",{c:"big"})+btn("new","Speak from the beginning"):btn("new","Speak",{c:"big"}))+
      '<div class="row">'+btn("how","How it works")+btn("pause","Settings")+"</div></div>"+
      '<p class="runs"><span class="cap dim">'+(n?(n===1?"You have been heard once.":"You have been heard "+n+" times."):"Nobody has heard you yet.")+"</span></p></section>";
    music("title");setTimeout(function(){if(screen==="title"){ST.speak(1400);snd("voice",3);}},900);},
  choose:function(){floorPal(0);if(!CH[pick])pick="orator";var ids=Object.keys(CH),c=CH[pick],i=ids.indexOf(pick);
    ui.innerHTML='<section class="choose"><div class="hd"><h1><span class="cap bl">Who speaks?</span></h1>'+ibtn("title","close","Back")+"</div>"+
      '<button type="button" class="arr l" data-a="ch:'+ids[(i+3)%4]+'" aria-label="Previous speaker">'+ic("left",3,"x2")+'</button><button type="button" class="arr r" data-a="ch:'+ids[(i+1)%4]+'" aria-label="Next speaker">'+ic("right",3,"x2")+"</button>"+
      '<div class="card"><h2 class="nm">'+esc(bl(c.name))+'</h2><p class="q">\u201C'+esc(c.line)+'\u201D</p><p class="rule" data-p="frame:hot">'+esc(c.rule)+"</p>"+
      '<div class="facts S"><span style="display:flex;gap:6px;align-items:center;font-size:30px;margin-right:8px">'+ic("heart")+c.life+"</span>"+sample(c).map(function(w){return tile(w);}).join("")+"</div>"+
      '<div class="thumbs">'+ids.map(function(k){return '<button type="button" data-a="ch:'+k+'" data-p="thumb'+(k===pick?":on":"")+'" aria-label="'+esc(title(CH[k].name))+'" aria-pressed="'+(k===pick)+'"><canvas data-por="'+k+',38,38"></canvas></button>';}).join("")+"</div>"+
      btn("begin","Speak",{c:"big"})+"</div></section>";
    var y=rel($(".card",ui)).y;$$(".arr",ui).forEach(function(a){a.style.height=y-40+"px";a.style.top="40px";});
    stageH(y+10);frameO={top:58,bot:44};stage("title",pick);},
  map:function(){floorPal(S.floor);var R=E.reachable(S);if(R.indexOf(sel)<0)sel=R[0];drawMap(R);music("map",S.floor);
    var row=S.map.rows[S.map.row+1]||[];row.forEach(function(n,i){if(R.indexOf(i)>=0&&n.foe)ST.preload(ROOM[S.floor],n.foe);});},
  fight:fightScreen,reward:rewardScreen,well:wellScreen,grave:graveScreen,booth:boothScreen,intro:introScreen,clear:clearScreen,won:wonScreen,lost:lostScreen
};
var pick=ls("sen_char")||"orator";
function sample(c){var seen={},a=[];c.words.concat().reverse().forEach(function(w){if(!seen[w]&&W[w]&&["how","when","and"].indexOf(W[w].kind)>=0){seen[w]=1;a.push(w);}});return a.slice(0,3);}

/* ---- the tower ---- */
var ROOMT={word:["Lectern","Four words. Take one."],well:["Well","Drink, or grow."],grave:["Grave","Bury up to two words for good."],booth:["Confession","Unsay up to four things IT has heard."]};
function roomText(n){if(n.type==="it")return ["IT",S.said.length?"It has "+S.said.length+" of your sentences.":"It has heard nothing. It will manage."];
  if(n.type==="fight"||n.type==="hard"){var f=FO[n.foe]||{name:"Something",trick:""};return [(n.type==="hard"?"Angry ":"")+title(f.name),(n.type==="hard"?"Pays a mark. ":"")+f.trick];}
  return ROOMT[n.type]||["Room",""];}
function drawMap(R){var b=box(),w=b.w>>1,sb=parseInt(getComputedStyle(app).getPropertyValue("--x"),10)||0,m=S.map;
  ui.innerHTML='<section class="map"><div class="scr"><div class="twr"><canvas></canvas><div class="nodes"></div></div></div><header class="hd"><h1>'+bl(FNAME[S.floor])+"</h1>"+ibtn("pause","pause","Pause")+"</header>"+
    '<div class="ft"><div class="room" data-p="card"></div>'+selfbar()+"</div></section>";
  roomCard();var ft=rel($(".ft",ui)),top=rel($(".hd",ui)),av=Math.floor((ft.y-top.y-top.h)/2),y0=1,H=av>=280?av:336,y1=H-2,sc=$(".scr",ui);sc.style.top=top.y+top.h+"px";sc.style.height=av*2+"px";
  var P=Px(w,H),tw=Math.min(w-8,236),tx=(w-tw)>>1,base=26,RH=Math.floor((y1-y0-base-6)/6),i,j,x,y;
  /* night outside */
  P.r(0,0,w,H,0);P.d(0,0,w,H,function(a,c){return .02+.16*c;},1);
  for(i=0;i<40;i++){x=(i*97)%w;y=(i*53)%(y1-10);P.r(x,y,1,1,i%3?1:2);}
  if(w>330){var mx=w-70,my=56,mr=30;for(y=-mr;y<=mr;y++){var q0=Math.round(Math.sqrt(mr*mr-y*y));P.r(mx-q0,my+y,q0*2,1,3);P.d(mx-q0,my+y,q0*2,1,function(a){return a*.8;},2);}[[-10,-8,6],[8,4,8],[-6,14,4]].forEach(function(c){for(var v=-c[2];v<=c[2];v++){var u=Math.round(Math.sqrt(c[2]*c[2]-v*v));P.d(mx+c[0]-u,my+c[1]+v,u*2,1,.6,2);}});}
  var ty=y0+RH*1-4; /* where the walls begin; IT sits in the turret above them */
  function wall(x,y,w,h){P.r(x-1,y-1,w+2,h+2,0);P.r(x,y,w,h,1);
    for(var r=0;r*7<h;r++){P.r(x,y+r*7,w,1,0);for(var q=(r%2?6:0);q<w;q+=12){P.r(x+q,y+r*7,1,Math.min(7,h-r*7),0);if((q*7+r*5)%11===0)P.d(x+q+1,y+r*7+1,Math.min(11,w-q-1),6,.35,2);}}
    P.d(x,y,9,h,function(a){return (1-a)*.6;},2);P.d(x+w-14,y,14,h,function(a){return a*.95;},0);P.r(x,y,1,h,2);}
  var tur=Math.round(tw*.56),turx=(w-tur)>>1;
  wall(turx,y0+8,tur,RH-8);for(x=0;x<tur-3;x+=10){P.r(turx+x-1,y0+2,8,8,0);P.r(turx+x,y0+3,6,8,1);P.r(turx+x,y0+3,6,1,2);}
  wall(tx,ty+6,tw,y1-ty-10);for(x=0;x<tw-3;x+=12){if(turx-4<tx+x+6&&tx+x<turx+tur+3)continue;P.r(tx+x-1,ty-1,9,8,0);P.r(tx+x,ty,7,8,1);P.r(tx+x,ty,7,1,2);}
  P.r(0,y1-5,w,H-y1+5,0);P.r(0,y1-5,w,1,2);P.d(0,y1-4,w,10,function(a,c){return (1-c)*.8;},1);
  /* geometry of chambers */
  function pos(r,c){var n=m.rows[r].length,cw=r===5?Math.min(84,tur-14):Math.min(58,Math.floor(tw/3)-8),ch=RH-(r===5?14:19);
    var cx=r===5?w/2:tx+Math.round(tw*(n===2?(c?.72:.28):(c+.5)/n)*(1)),by=y1-base-r*RH-(r===5?1:4);return {x:Math.round(cx-cw/2),y:by-ch,w:cw,h:ch,cx:Math.round(cx),by:by};}
  var cur=m.row>=0?pos(m.row,m.col):{cx:w>>1,by:y1-5,y:y1-26,start:true};
  /* ways between rooms */
  function way(a,b2,st){var ya=a.y+3,yb=b2.by+1,mid=Math.round((ya+yb)/2),pts=[[a.cx,ya],[a.cx,mid],[b2.cx,mid],[b2.cx,yb]],k;
    if(a.start){ya=y1-5;pts=[[a.cx,ya],[a.cx,mid=y1-base+9],[b2.cx,mid],[b2.cx,yb]];}
    for(k=0;k<3;k++)P.line(pts[k][0],pts[k][1],pts[k+1][0],pts[k+1][1],7,0);
    return function(){var d=0;for(k=0;k<3;k++){var p=pts[k],q=pts[k+1],n=Math.max(Math.abs(q[0]-p[0]),Math.abs(q[1]-p[1]));
      for(var s=0;s<n;s++,d++){var X=p[0]+(q[0]-p[0])*s/n,Y=p[1]+(q[1]-p[1])*s/n;if(st===2){P.r(X-1,Y-1,3,3,d%6<4?3:0);}else if(st===1){P.r(X-1,Y-1,2,2,2);}else if(d%5<2)P.r(X-1,Y-1,2,2,2);}}};}
  var later=[];
  for(i=0;i<5;i++)for(j=0;j<m.rows[i].length;j++)m.rows[i][j].links.forEach(function(l){var st=i===m.row&&j===m.col?2:m.rows[i][j].done&&m.rows[i+1][l].done?1:0;later.push([st,way(pos(i,j),pos(i+1,l),st)]);});
  if(m.row<0)m.rows[0].forEach(function(_,l){later.push([2,way(cur,pos(0,l),2)]);});
  later.sort(function(a,c){return a[0]-c[0];}).forEach(function(f){f[1]();});
  var html="";
  m.rows.forEach(function(row,r){row.forEach(function(n,c){var p=pos(r,c),on=r===m.row+1&&R.indexOf(c)>=0,me=r===m.row&&c===m.col,gone=r<=m.row&&!me,pk=on&&c===sel;chamber(P,p,n,on,me,gone,pk,r);
    if(on||n.type==="it"||!gone)html+='<button type="button" data-a="node:'+r+":"+c+'" aria-label="'+esc(roomText(n)[0]+(on?"":", not yet reachable"))+'" style="left:'+(p.x*2-4)+"px;top:"+(p.y*2-6)+"px;width:"+(p.w*2+8)+"px;height:"+(p.h*2+10)+'px"></button>';
    if(pk)html+='<i class="cur" style="left:'+(p.cx*2-11)+"px;top:"+(p.y*2-20)+'px;background-image:'+icUrl("down",3,0)+'"></i>';});});
  if(cur.start){hero(P,w>>1,y1-5,28);}
  var cv=$("canvas",ui);cv.width=w;cv.height=H;cv.style.width=w*2+"px";cv.style.height=H*2+"px";var g=cv.getContext("2d");
  P.c._live=true;function flush(){if(cv.isConnected)g.drawImage(P.c,0,0);}P.flush=flush;flush();mapP=P;
  $(".nodes",ui).innerHTML=html;$(".twr",ui).style.height=H*2+"px";var ny=pos(Math.min(5,m.row+1),0);sc.scrollTop=Math.max(0,(ny.y+ny.h/2)*2-av*1.25);}
var mapP=null;
function hero(P,cx,by,s){portrait(S.char,s,s,{frame:[2.5,-.02,0,0]},function(c){if(c){P.g.drawImage(c,Math.round(cx-s/2),by-s);if(P.flush)P.flush();}else{P.r(cx-4,by-14,8,14,3);if(P.flush)P.flush();}});}
function chamber(P,p,n,on,me,gone,pk,r){var x=p.x,y=p.y,w=p.w,h=p.h,i,fr=pk?3:on?3:gone?1:2;
  function arch(x,y,w,h,t){var k=[8,6,5,4,3,2,2,1,1,0];for(var i=0;i<10;i++){P.r(x+k[i],y+i,w-2*k[i],1,t);}P.r(x,y+10,w,h-10,t);}
  arch(x-3,y-3,w+6,h+5,0);arch(x-2,y-2,w+4,h+3,fr);arch(x,y,w,h,0);
  if(pk){arch(x-4,y-4,w+8,h+6,0);arch(x-3,y-3,w+6,h+5,3);arch(x-1,y-1,w+2,h+1,0);arch(x,y,w,h,1);P.d(x,y+h/2,w,h/2,function(a,b){return b*.75;},2);P.d(x,y+10,w,h-10,.12,2);}
  else if(on)P.d(x,y+8,w,h-8,function(a,b){return .15+b*.8;},1);
  else if(!gone)P.d(x+1,y+h/2,w-2,h/2,function(a,b){return b*.4;},1);
  P.r(x-2,p.by,w+4,2,fr);P.r(x-2,p.by+2,w+4,1,0);
  var A=on||pk?3:gone?1:2,B=on||pk?2:1,cx=p.cx,by=p.by;
  if(me){hero(P,cx,by,Math.min(h,34));return;}
  if(gone&&n.done){if(n.type==="fight"||n.type==="hard"){P.r(cx-6,by-3,12,2,2);P.r(cx-8,by-4,3,2,2);P.r(cx+5,by-4,3,2,2);P.r(cx-3,by-7,6,4,2);P.r(cx-2,by-6,1,2,0);P.r(cx+1,by-6,1,2,0);return;}}
  else if(gone)return;
  if(n.type==="fight"||n.type==="hard"||n.type==="it"){var s=n.type==="it"?Math.min(h+2,46):Math.min(h,42);
    var pl=on?pal:[pal[0],pal[1],pal[1],pal[2]];
    portrait(n.foe,s,s,{palette:pl,frame:[2.55,-.04,0,0],grow:n.type==="it"?Math.min(1,S.said.length/12):0},function(c){
      if(c)P.g.drawImage(c,Math.round(cx-s/2),by-s);else{P.r(cx-8,by-16,16,16,B);P.r(cx-5,by-11,3,3,0);P.r(cx+2,by-11,3,3,0);}
      if(n.type==="hard"){[x+4,x+w-9].forEach(function(q){P.r(q-1,by-13,7,14,0);P.r(q+1,by-6,3,6,B);P.r(q,by-7,5,1,A);P.r(q+1,by-11,3,4,A);P.r(q+2,by-13,1,2,A);});}
      if(P.flush)P.flush();});}
  else if(n.type==="well"){P.r(cx-11,by-10,22,10,B);P.r(cx-12,by-11,24,3,A);P.r(cx-9,by-10,18,1,0);for(i=0;i<3;i++)P.r(cx-10+i*7+(i%2),by-6,6,1,0);P.r(cx-11,by-26,2,16,A);P.r(cx+9,by-26,2,16,A);for(i=0;i<6;i++)P.r(cx-14+i*2,by-26-i,28-i*4,1,A);P.r(cx,by-25,1,10,B);P.r(cx-2,by-17,5,4,A);}
  else if(n.type==="grave"){P.r(cx-8,by-20,16,20,A);P.r(cx-7,by-22,14,2,A);P.r(cx-5,by-23,10,1,A);P.d(cx+2,by-20,6,20,.5,B);P.r(cx-1,by-18,2,8,0);P.r(cx-3,by-16,6,2,0);P.r(cx-4,by-7,8,1,0);P.d(cx-15,by-3,30,3,.7,B);P.r(cx-14,by-2,28,2,B);}
  else if(n.type==="booth"){P.r(cx-13,by-28,26,28,B);P.r(cx-14,by-30,28,3,A);P.r(cx-11,by-25,10,25,0);P.d(cx-11,by-25,10,18,function(a){return Math.floor(a*5)%2?.9:.3;},A);P.r(cx+2,by-24,9,11,0);for(i=0;i<3;i++){P.r(cx+3+i*3,by-24,1,11,A);P.r(cx+2,by-22+i*4,9,1,A);}P.r(cx-1,by-34,2,5,A);P.r(cx-2,by-33,4,1,A);}
  else if(n.type==="word"){P.r(cx-2,by-12,4,12,B);P.r(cx-7,by-2,14,2,B);P.r(cx-12,by-17,24,3,B);P.r(cx-12,by-25,11,9,A);P.r(cx+1,by-25,11,9,A);P.r(cx-1,by-24,2,9,B);for(i=0;i<3;i++){P.r(cx-10,by-23+i*2,7,1,0);P.r(cx+3,by-23+i*2,6+(i%2),1,0);}P.r(cx-1,by-33,3,5,A);P.r(cx-3,by-31,7,1,A);}
}
function roomCard(){var n=(S.map.rows[S.map.row+1]||[])[sel],c=$(".room",ui);if(!n||!c)return;var t=roomText(n);
  c.innerHTML='<div class="t"><h2>'+esc(t[0])+"</h2><p>"+esc(t[1])+"</p></div>"+btn("enter","Enter");paintAll(c);}

/* ---- rooms with a choice ---- */
function place(room,cre,o){o=o||{};floorPal(S.floor);
  ui.innerHTML='<section class="place '+(o.c||"")+'"><div class="top">'+ibtn("vocab","book","Your vocabulary")+ibtn("pause","pause","Pause")+'</div><div class="panel"><div class="edge" data-p="edge"></div>'+o.html+"</div></section>";
  var y=rel($(".panel",ui)).y;stageH(Math.max(180,y+8));frameO={top:o.top||20,bot:24,tall:o.tall||2.45,wide:2.5};stage(room,cre||"",o.grow);}
var skipWord=false;
function rewardScreen(){var r=S.reward,wordsUp=r.words.length&&!(skipWord&&r.marks.length),f=r.from,word1=f==="word",foe=S.lastFoe||{},h="";
  var head=word1?["Lectern","Somebody left words here. Take one."]:f==="it"?[title(foe.name)+" is silent","Take what it leaves."]:[title(foe.name||"It")+" stops","Take a word. IT takes the rest."];
  if(wordsUp)h+=r.words.map(function(w,i){var d=word(w);return '<button type="button" class="opt scrap" data-p="scrap:'+i+'" data-a="take:'+i+'"><span class="side">'+tile(w,{cls:split(w).pre?"S":""})+'</span><span class="tx">'+esc(d.text)+"</span></button>";}).join("");
  else h+=r.marks.map(function(m,i){var d=MK[m];return '<button type="button" class="opt" data-p="frame:hot" data-a="mark:'+i+'"><span class="side gl'+(m==="star"?" star":"")+'">'+esc(d.glyph)+'</span><span class="tx"><h3>'+esc(title(d.name))+"</h3>"+esc(d.text)+"</span></button>";}).join("");
  place(word1?"wordroom":ROOM[S.floor],"",{html:'<h1>'+esc(head[0])+'</h1><p class="lead">'+esc(!wordsUp?"Now a mark. It changes how you say everything.":r.marks.length?"Take a word. A mark comes after.":head[1])+'</p><div class="opts">'+h+'</div><div class="foot">'+btn(wordsUp&&r.marks.length?"skipw":"skip","No, thank you")+"</div>"});
  music(word1?"room":"map",S.floor);}
function wellScreen(){var n=Math.min(S.me.max-S.me.hp,Math.ceil(S.me.max*((E.TUNE&&E.TUNE.heal.well)||.35))),g=(E.TUNE&&E.TUNE.grow)||4;
  place("well","",{html:'<h1>The well</h1><p class="lead">It answers in your voice. You have '+S.me.hp+" of "+S.me.max+' life.</p><div class="opts">'+
    '<button type="button" class="opt" data-p="frame" data-a="heal"><span class="side gl">+'+n+'</span><span class="tx"><h3>Drink</h3>'+(n?"Life back, now.":"You are not thirsty.")+"</span></button>"+
    '<button type="button" class="opt" data-p="frame" data-a="grow"><span class="side gl">'+S.me.max+'</span><span class="tx"><h3>Grow a tooth</h3>'+g+" more life for good.</span></button></div>"+'<div class="foot">'+btn("leave","Walk on")+"</div>"});music("room",S.floor);}
function graveScreen(){var v=sorted(S.vocab);
  place("grave","",{html:"<h1>The grave</h1>"+'<p class="lead">'+(S.left>0?"Bury a word and never say it again. "+S.left+" left.":"That is enough digging.")+'</p><div class="opts"><div class="wgrid S">'+
    v.map(function(x){var ok=E.canAct(S,{t:"bury",id:x.id});return tile(x.w,{tag:"button",id:x.id,a:ok?"bury:"+x.id:"nob",cls:graveSel===x.id?"on m":"",p:ok?"tile":"sock"}).replace("sock:","tile:").replace('class="w ','class="w '+(ok?"":"dimt "));}).join("")+"</div></div>"+
    '<div class="foot">'+(graveSel&&S.left>0?btn("dig","Bury "+esc(title(wOf(graveSel))),{c:""}):"")+btn("leave",S.left>0?"Leave":"Walk on")+"</div>"});music("room",S.floor);}
var graveSel=0;function wOf(id){var h=S.vocab.concat(S.hand||[]).filter(function(x){return x.id===id;})[0];return h?h.w:"";}
var ORD={verb:0,and:1,amt:2,whom:3,how:4,when:5};
function sorted(a){return a.slice().sort(function(x,y){var p=word(x.w),q=word(y.w);return ORD[p.kind]-ORD[q.kind]||(p.kind==="amt"?numOf(x.w)-numOf(y.w):x.w<y.w?-1:x.w>y.w?1:0);});}
function numOf(w){var i=(E.KINDS&&E.KINDS.amt||[]).indexOf(w);return i<0?99:i;}
function backText(ws){try{return E.back?E.back(S,ws):{text:"",threat:0};}catch(e){return {text:"",threat:0};}}
function boothScreen(){place("booth","",{html:'<h1>Confession</h1><p class="lead">'+(!S.said.length?"You have said nothing. Admirable.":S.left>0?"Unsay it, and IT never heard it. "+S.left+" left.":"You are forgiven. Mostly.")+'</p><div class="opts">'+
    S.said.map(function(x,i){var b=backText(x.words);return '<button type="button" class="opt scrap sent" data-p="scrap:'+(9+i%5)+'" '+(S.left>0?'data-a="unsay:'+i+'"':"disabled")+'><span class="tx"><h3>'+esc(low(x.words))+'</h3><span class="dim">'+esc(b.text)+(b.threat<0?" Let it.":"")+"</span></span>"+ic("close",S.left>0?0:2)+"</button>";}).join("")+"</div>"+
    '<div class="foot">'+btn("leave",S.left>0&&S.said.length?"Leave":"Walk on")+"</div>"});music("room",S.floor);}

/* ---- big moments ---- */
function introScreen(){floorPal(S.floor);var f=S.foe,said=learnedBefore.length?learnedBefore:f.deck?f.deck.map(function(w){return {words:w};}):[],b=box();
  frameO={top:60,bot:250,tall:2.45,wide:2.7,mid:.3};stKey="";
  ui.innerHTML='<section class="moment"><div class="rise"></div><p class="note" style="top:calc(var(--st) + 24px)"><span class="cap">'+(learnedBefore.length?"Everything you said here":"You said almost nothing. IT made do.")+"</span></p></section>";
  stage(ROOM[S.floor],"");music("none");}
async function intro(){busy=true;fast=false;
  var r=$(".rise",ui),f=S.foe,b=box(),l=(learnedBefore.length?learnedBefore:f.deck.map(function(w){return {words:w};})).slice(-14);
  if(!still)for(var i=0;i<l.length&&!fast;i++){var s=document.createElement("span");s.setAttribute("data-p","slip");s.textContent=low(l[i].words);
    var y=b.h-70-(i%4)*46;s.style.top=y+"px";s.style.setProperty("--dy",(b.h*.42-y)+"px");r.appendChild(s);paintAll(r);snd("learn");if(i%3===0)ST.shake(.3);await wait(Math.max(120,1500/l.length));}
  await wait(500);
  stKey="";stage(ROOM[S.floor],f.id,Math.min(1,learnedBefore.length/12));snd("rise");
  await wait(ST.ok?900:200);
  var sec=$(".moment",ui);if(!sec){busy=false;return;}
  sec.innerHTML='<div class="grow"></div><h1 class="huge in">'+esc(bl(f.name))+'</h1><p class="quote"><span class="cap">'+esc((FO[f.id]||{}).hello||"It knows you.")+'</span></p><p style="margin:12px 0 14px"><span class="cap dim">Made of '+(f.deck?f.deck.length:l.length)+" sentences. "+(learnedBefore.length?"Most of them yours.":"")+"</span></p>"+btn("face","Talk back",{c:"big"});
  paintAll(sec);snd("slam");ST.shake(1);ST.speak(900);shake();fast=false;busy=false;}
function clearScreen(){floorPal(S.floor);frameO={top:20,bot:330,tall:2.45,wide:2.6,mid:.3};stage(ROOM[S.floor],S.char);
  ui.innerHTML='<section class="moment"><div class="grow"></div><p><span class="cap">Floor '+(S.floor+1)+' of 3</span></p><h1 class="huge in">'+bl(FNAME[S.floor])+'</h1><p class="quote"><span class="cap">'+["","It is quiet up here. It has never heard you.","Last floor. The best of what you said is waiting."][S.floor]+'</span></p><ul class="stats" data-p="frame"><li>Life<b>'+S.me.hp+" / "+S.me.max+"</b></li><li>Words you own<b>"+S.vocab.length+"</b></li><li>What IT knows<b>"+(S.past&&S.past.length&&S.floor===2?S.past.length+" old favourites":"nothing, yet")+"</b></li></ul>"+btn("climb","Climb",{c:"big"})+"</section>";music("map",S.floor);}
function runStats(){var t=S.stats;return '<ul class="stats" data-p="frame"><li>Floor<b>'+(S.floor+1)+" of 3</b></li>"+(short()?"":"<li>Rooms<b>"+t.rooms+"</b></li>")+"<li>Sentences said<b>"+t.said+"</b></li>"+(t.best&&t.best.text?'<li class="best"><span class="dim">Best sentence</span><br>\u201C'+esc(low([t.best.text]))+'.\u201D <span style="font-size:30px">'+t.best.amount+"</span></li>":"")+"</ul>";}
var DEAD=["You had a way with words. It has it now.","Last words are only words. I collect them.","I would say something kind. You used up the words.","It was a short sentence. They usually are."];
function lostScreen(){floorPal(S.floor);frameO={top:16,bot:540,tall:1.75,wide:1.8,y0:.3,mid:0};stKey="";stage("title","skull");var f=S.lastFoe||{},n=(S.stats.turns+S.stats.said)%DEAD.length;
  ui.innerHTML='<section class="moment"><div class="grow"></div><p class="quote" style="margin-bottom:10px"><span class="cap">'+DEAD[n]+'</span></p><h1 class="huge in">Silenced</h1><p style="margin-top:8px"><span class="cap dim">by '+esc((/^IT|^THE/.test(f.name||"")?"":"the ")+title(f.name||"something"))+(f.hp?", who had "+f.hp+" life left":"")+"</span></p>"+runStats()+btn("again","Speak again",{c:"big"})+'<div style="height:8px"></div>'+btn("title","Say nothing")+"</section>";
  music("lost");snd("lose");setTimeout(function(){if(screen==="lost")ST.speak(1800);},600);}
function wonScreen(){floorPal(2);frameO={top:30,bot:430,tall:2.45,wide:2.5,mid:.3};stKey="";stage("title",S.char);
  ui.innerHTML='<section class="moment"><div class="grow"></div><p class="quote" style="margin-bottom:10px"><span class="cap">'+esc((FO.it3||{}).bye||"Nobody left to repeat you.")+'</span></p><h1 class="huge in">The last word</h1><p style="margin-top:8px"><span class="cap dim">'+esc(title(CH[S.char].name))+" walked out, talking.</span></p>"+runStats()+btn("again","Speak again",{c:"big"})+'<div style="height:8px"></div>'+btn("title","Leave it there")+"</section>";
  music("won");snd("win");}

/* ================= 5 fight ================= */
var VI={STRIKE:"sword",SHIELD:"shield",BLEED:"blood",MEND:"heart",DRAIN:"blood",CURSE:"curse"},EI={dmg:"sword",blocked:"shield",arm:"shield",bleed:"blood",heal:"heart",curse:"curse"};
function fightScreen(){floorPal(S.floor);var f=S.foe;if(!D||!D.foe||D.foe.id!==f.id)sync();
  ui.innerHTML='<section class="fight"><canvas class="teeth up"></canvas>'+
   '<div class="nmrow"><button type="button" class="nm cap" data-a="ex:foe" aria-label="'+esc(title(f.name)+", "+f.trick)+'">'+esc(bl(f.name))+'</button><span class="hpn cap"></span>'+ibtn("pause","pause","Pause").replace("ibtn","ibtn cap")+"</div>"+
   '<div class="sub"></div><div class="stat foestat"></div>'+
   '<div class="mid"><button type="button" class="mks" data-a="marks" aria-label="Your marks"></button><div class="stat mestat"></div></div><canvas class="teeth low"></canvas>'+
   '<div class="panel"><div class="bar"></div><div class="mouth" data-p="paper"><div class="line"></div></div><div class="read"></div><div class="hand"></div><div class="acts"></div></div></section>';
  rowsMax=2;drawFight();music(f.isIt?"it":"fight",S.floor);
  if(f.isIt)stage(ROOM[S.floor],f.id,Math.min(1,(S.said||[]).length/12));else stage(ROOM[S.floor],f.id);
  if(foeSeen!==f.id+S.map.row+S.floor&&!f.isIt&&FO[f.id]&&FO[f.id].hello){foeSeen=f.id+S.map.row+S.floor;note(FO[f.id].hello,1900);}}
function drawFight(){line=line.filter(function(id){return S.hand.some(function(h){return h.id===id&&!h.stuck&&!h.struck;});});
  drawHand();drawLine();drawBar();drawActs();drawFoe();paintAll();layout();drawFoe();drawTeeth();paintAll();thread();}
function layout(){var b=box(),p=rel($(".panel",ui)),low2=$(".teeth.low",ui),mid=$(".mid",ui);low2.style.top=p.y-34+"px";mid.style.top=p.y-34-46+"px";mid.style.height="44px";
  stageH(p.y);var it=S.foe&&S.foe.isIt,nm=$(".nmrow",ui),sub=$(".sub",ui);var top=it?rel(sub).y+rel(sub).h-20:rel(nm).y+rel(nm).h+6;var side=it&&short()&&b.w<700;$(".fight",ui).classList.toggle("side",!!side);if(side)top=rel(nm).y+rel(nm).h-4;frameO={top:Math.max(60,top),bot:30,tall:2.4,wide:side?4:2.45,x:side?b.w*.24:0};}
function short(){return box().h<720;}
function handWords(){return S.hand;}
/* how many rows a set of widths needs */
function packs(ws,wd,g){var r=1,x=0;ws.forEach(function(w){if(x&&x+g+w>wd){r++;x=w;}else x+=(x?g:0)+w;});return r;}
var mz=document.createElement("canvas").getContext("2d"),mzC={};
function mw(t,s){var k=s+t;if(!mzC[k]){mz.font=s+"px "+getComputedStyle(document.body).fontFamily;mzC[k]=mz.measureText(t).width;}return mzC[k];}
function tileW(t,S2){var d=word(t),s=split(t),k=d.kind,big=S2?30:40,re=S2?20:30,pad=k==="whom"?(S2?18:22):k==="how"?(S2?22:27):k==="when"?(S2?19:24):k==="and"?(S2?22:26):(S2?11:14);
  if(k==="and")return mw("AND",re)+pad;return (s.pre?mw(s.pre,20)+(S2?5:6):0)+Math.max(S2?20:26,mw(s.ini,big)+(S2?7:9))+(k==="when"?5:S2?2:3)+mw(s.rest,re)+pad;}
function drawHand(){var el=$(".hand",ui);if(!el)return;var b=box(),wide=b.w>=700,wd=Math.min(b.w,860)-12,g=wide?8:5,hs=handWords();
  var small=short()&&!wide,maxR=2,ws=function(s){return hs.map(function(h){return tileW(h.w,s);});};
  if(!small&&packs(ws(false),wd,g)>maxR)small=true;
  var need=Math.min(3,packs(ws(small),wd,g));rowsMax=Math.max(rowsMax,need,wide?1:2);
  if(wide&&rowsMax<2)rowsMax=1;
  var rh=wide||!short()?50:44;el.className="hand"+(small?" S":"");el.style.height=(wide?6:2)+rowsMax*rh+(rowsMax-1)*(wide?8:4)+"px";
  var letters={};line.forEach(function(id){var h=byId(id);if(h&&word(h.w).kind!=="and")letters[word(h.w).letter]=1;});
  el.innerHTML=hs.map(function(h,i){var on=line.indexOf(h.id)>=0,st=h.stuck?"stuck":h.struck?"struck":"",k=word(h.w).kind;
    return tile(h.w,{tag:"button",id:h.id,a:"w:"+h.id,p:on?"sock":"tile",st:on?"":st,lab:st==="stuck"?"stuck this turn":st==="struck"?"blacked out":on?"placed":"key "+(i+1),
      cls:(on?"sock ":"")+st+(!on&&!st&&k!=="and"&&letters[word(h.w).letter]?" rime":"")});}).join("");}
function byId(id){for(var i=0;i<S.hand.length;i++)if(S.hand[i].id===id)return S.hand[i];return null;}
function kindOf(id){var h=byId(id);return h?word(h.w).kind:"";}
function ordered(){var by={how:[],verb:[],and:[],amt:[],whom:[],when:[]};line.forEach(function(id){var k=kindOf(id);if(by[k])by[k].push(id);});return by;}
function drawLine(){var el=$(".line",ui);if(!el)return;var by=ordered(),p=S.phase==="fight"?E.preview(S,line):null,L={};lastPrev=p;(p&&p.letters||[]).forEach(function(l){L[l.l]=l.k;});
  var cells=[];function t(id){var h=byId(id);cells.push({w:h.w,h:tile(h.w,{tag:"button",id:id,a:"w:"+id,lab:"tap to take back",cls:(L[word(h.w).letter]&&word(h.w).kind!=="and"?"m":"")})});}
  function s(k,l){cells.push({slot:1,h:'<span class="slot" data-k="'+k+'" data-p="slot:'+k+'">'+l+"</span>"});}
  by.how.forEach(t);if(by.verb[0])t(by.verb[0]);else s("verb","verb");
  if(by.and.length){t(by.and[0]);if(by.verb[1])t(by.verb[1]);else s("verb","verb");}
  if(by.amt[0])t(by.amt[0]);else s("amt","how much");if(by.whom[0])t(by.whom[0]);else s("whom","whom");by.when.forEach(t);
  var wd=Math.min(box().w-12,848),g=5;function sum(sm){return cells.map(function(c){return c.slot?(sm?74:100):tileW(c.w,sm)+(L[word(c.w).letter]?8:0);});}
  var small=short()&&box().w<700||packs(sum(false),wd,g)>1,two=packs(sum(small),wd,g)>1;
  el.className="line"+(small?" S":"");el.innerHTML=cells.map(function(c){return c.h;}).join("");
  drawRead(p,two);}
function effIcons(e){var a=[];["me","foe"].forEach(function(k){var f=e&&e[k];if(!f)return;["dmg","bleed","curse","arm","heal"].forEach(function(q){if(f[q])a.push([q,f[q],k]);});if(f.blocked&&!f.dmg)a.push(["blocked",f.blocked,k]);});return a;}
/* who gets what, as counters: "them [sword]8  you [shield]5" */
function tally(e,a,b,t){var l=effIcons(e);if(!l.length)return "";l.sort(function(x,y){return x[2]===y[2]?0:x[2]===(b==="IT"?"me":"foe")?-1:1;});
  return '<span class="ty">'+l.map(function(x,i){return (!i||l[i-1][2]!==x[2]?"<small>"+(x[2]==="me"?a:b)+"</small>":"")+ic(EI[x[0]],t===undefined?3:t)+x[1];}).join(" ")+"</span>";}
function drawRead(p,two){var el=$(".read",ui);if(!el)return;var h="",sh=short();el.className="read"+(two||sh&&box().w<700?" two":"");el.style.height=(box().w>=700?116:sh?(two?82:98):(two?84:118))+"px";
  var line1=$(".line",ui),n=line.length;
  if(!n){var turn=S.says>0;h='<div class="r" style="text-align:center"><p class="h" style="display:block;margin:0 0 4px">'+(turn?(S.stats.said?"Say something.":"Build a sentence."):"You have said enough.")+'</p><p class="dim">'+(turn?(S.swallows>0&&!S.hand.some(function(h){return (h.w==="THEM"||h.w==="BOTH")&&!h.stuck&&!h.struck;})?"Nobody to aim at. Place words you can spare, then swallow them for new ones.":S.stats.said>1&&S.foe&&!S.foe.isIt&&S.fx&&S.fx.turn>1?esc(S.foe.trick):"Matching first letters make it stronger. Hold a word to read it."):"End your turn when you are ready.")+"</p></div>";}
  else if(!p){h="";}
  else{var last=byId(lastWord),vs=line.filter(function(id){return kindOf(id)==="verb";}).map(function(id){return byId(id).w;}),num=line.some(function(id){return kindOf(id)==="amt";});
    var st=(p.letters||[]).map(function(l){var add=l.k*(S.char==="orator"?1+((E.TUNE&&E.TUNE.orator)||1):1);return '<span class="stamp">'+new Array(l.k+1).join("<i>"+esc(l.l)+"</i>")+"+"+add+"</span>";}).join("")+
      ((p.mults||[]).length?two?'<span class="stamp mu">'+p.mults.map(function(m){return esc(m.replace(/^.* /,""));}).join(" ")+"</span>":p.mults.map(function(m){return '<span class="stamp mu">'+esc(m)+"</span>";}).join(""):"")+
      (function(a){return a.length&&!two?'<span class="stamp mu">'+a.map(function(m){return esc((MK[m]||{}).glyph);}).join(" ")+"</span>":"";})((p.marks||[]).filter(function(m){return m!=="dots";}))+
      (p.cursed?'<span class="stamp mu">'+ic("curse")+"-"+p.cursed+"</span>":"")+(p.half?'<span class="stamp mu">read x\u00BD</span>':"");
    var icn=vs[0]?ic(VI[vs[0]]||"sword"):"";
    h='<div class="n'+(num&&p.amount!==shown?" bump":"")+'">'+(num?(two?"":icn)+p.amount:'<span class="dim">?</span>')+'</div><div class="r">';
    if(p.ok)h+='<p class="h">'+(p.text.length>(two?44:52)&&tally(p.effects,"you","them")||esc(p.text))+"</p>"+(st?'<p class="st">'+st+"</p>":"")+(S.foe.isIt?"":'<p class="later">'+ic("ear",p.learned?3:1)+"<span>"+(p.learned?(two&&p.back.text.length>26?"<b>":two?"Later: <b>":"Later, from IT: <b>")+(p.back.text.length>(two?26:60)&&tally(p.back.effects,"you","IT")||esc(p.back.text))+"</b>"+(p.learned>1?(two?" x2":" Two times over."):""):"IT won't hear this.")+"</span></p>");
    else h+='<p class="h">'+esc(p.why)+"</p>"+(st?'<p class="st">'+st+"</p>":"")+(last?'<p class="dim">'+esc(title(last.w))+": "+esc(word(last.w).text)+"</p>":"");
    h+="</div>";shown=num?p.amount:-1;}
  el.innerHTML=h;}
var shown=-1;
function drawBar(){var el=$(".bar",ui);if(!el)return;var n=S.said.length,l=S.said[n-1];
  el.innerHTML='<span class="hp">'+D.me.hp+"<small>/"+D.me.max+"</small></span>"+
    '<button type="button" class="ear" data-p="ear" data-a="said">'+ic("ear")+"<b>"+n+"</b><span>"+(short()&&S.marks.length>1?"":S.foe&&S.foe.isIt?"IT is done listening":n?esc(low(l.words)):"IT is listening")+"</span></button>"+(short()&&S.marks.length?'<button type="button" class="mks" data-a="marks" aria-label="Your marks"></button>':"")+ibtn("vocab","book","Your vocabulary");
  drawStats();}
function pip(k,i,n){return '<button type="button" class="s" data-a="ex:'+k+'" aria-label="'+k+" "+n+'">'+ic(i)+n+"</button>";}
function drawStats(){var f=D.foe||{},m=D.me,a=$(".foestat",ui),b=$(".mestat",ui),k=$(".bar .mks",ui)||$(".mks",ui);if(!a)return;if(short())$(".mid .mks",ui).style.display="none";
  function l(o){return (o.arm?pip("armour","shield",o.arm):"")+(o.bleed?pip("bleed","blood",o.bleed):"")+(o.curse?pip("weak","curse",o.curse):"");}
  a.innerHTML=l(f);b.innerHTML=l(m)+(S.slow&&S.slow.some(function(x){return x.who==="me";})?'<button type="button" class="s" data-a="ex:slow" aria-label="slow sentence waiting">'+ic("again")+"</button>":"");
  if(S.marks.length){k.style.display="";k.innerHTML=S.marks.map(function(m2){return '<span data-m="'+m2+'">'+esc(MK[m2].glyph.replace(/ /g,""))+"</span>";}).join("");}else k.style.display="none";}
function drawFoe(){var f=D.foe||S.foe;if(!f||!$(".hpn",ui))return;$(".hpn",ui).innerHTML=Math.max(0,f.hp)+"<small>/"+f.max+"</small>";
  var s=$(".sub",ui),i=S.phase==="fight"?E.intent(S):null,h="";
  if(i&&i.kind==="say"){h='<ul class="itsays">'+i.says.map(function(x){return '<li data-p="slip"><b>'+esc(low(x.words))+"</b>"+(x.never?"<i class=\"e\">...</i>":(effIcons(x.effects).map(function(e,i,l){return (!i||l[i-1][2]!==e[2]?"<small>"+(e[2]==="me"?"you":"IT")+"</small>":"")+'<i class="e">'+ic(EI[e[0]],0)+e[1]+"</i>";}).join("")||'<i class="e">0</i>'))+"</li>";}).join("")+(i.hoarse?'<li data-p="slip"><b>Its throat is going</b><i class="e">-'+i.hoarse+"</i></li>":"")+"</ul>";}
  else{var t1=!S.fx||S.fx.turn<2||busy&&s._t1,nt=S.foe&&S.foe.note||"";s._t1=t1;h='<p class="trick">'+(t1||nt?'<span class="cap">'+esc(t1?f.trick||"":nt)+(t1&&nt&&!short()?" <br>"+esc(nt):"")+"</span>":"")+"</p>";
    if(i)h+='<button type="button" class="tag" data-a="ex:next" data-p="tag"><small>Next, it</small>'+ic(i.kind==="hit"?"sword":i.kind==="block"?"shield":i.does==="curse"?"curse":"bolt",0)+esc(i.label)+"</button>";}
  if(s._h!==h){s._h=h;s.innerHTML=h;paintAll(s);}
  var fs=$(".foestat",ui),tg=$(".tag",ui)||$(".itsays",ui);if(fs&&tg){var r=rel(tg);if(short()&&i&&i.kind!=="say"&&!$(".trick .cap",ui)){fs.style.top=r.y+4+"px";fs.style.right="auto";fs.style.left="8px";}else{fs.style.top=($(".fight.side",ui)?r.y:r.y+r.h+4)+"px";fs.style.right="";fs.style.left="";}}}
function drawTeeth(){if(!D||!D.foe||!$(".teeth.up",ui))return;var p=lastPrev,loss=p&&p.ok&&p.effects&&!p.slow&&!busy?p.effects.foe.dmg:0,f=S.phase==="fight"&&!busy&&E.forecast?E.forecast(S):null;
  teeth($(".teeth.up",ui),{hp:D.foe.hp,max:D.foe.max,loss:loss,arm:D.foe.arm,up:1});teeth($(".teeth.low",ui),{hp:D.me.hp,max:D.me.max,loss:f?Math.max(0,f.lost):0,arm:D.me.arm});}
function drawActs(){var el=$(".acts",ui);if(!el)return;var p=lastPrev,ok=!!(p&&p.ok),f=E.forecast?E.forecast(S):null,L=f?f.lost:0,pips="";
  for(var i=0;i<(S.char==="mute"?1:(E.TUNE&&E.TUNE.says)||2);i++)pips+='<i class="'+(i<S.says?"":"u")+'"></i>';
  el.innerHTML=btn("swallow",'<span>Swallow<br><span class="dim">'+(S.swallows>0?"draw new":"tomorrow")+"</span></span>",{off:!(S.swallows>0&&line.length)})+
    btn("say",'<span>Say it</span><span class="pips" aria-label="'+S.says+' left">'+pips+"</span>",{c:"big",off:!ok})+
    btn("end",'<span>End turn<br>'+(f&&f.dies?ic("skull"):L>0?ic("heart")+"-"+L:L<0?ic("heart")+"+"+(-L):'<span class="dim">safe</span>')+"</span>");
  if(!ok)$$(".pips i",el).forEach(function(e){if(!e.className){e.style.background="var(--c2)";}e.style.outlineColor="var(--c2)";});}
/* thread the matching initials together, straight across the paper */
function thread(){var el=$(".line",ui);if(!el)return;var old=$(".thread",el);if(old)old.remove();var p=lastPrev;if(!p||!p.letters||!p.letters.length)return;
  var r0=el.getBoundingClientRect(),w=Math.ceil(r0.width/(U*ZF)),h=Math.ceil(r0.height/(U*ZF))+6,P=Px(w,h);
  p.letters.forEach(function(l,gi){var pts=$$(".w .ini",el).filter(function(e){return e.textContent===l.l;}).map(function(e){var r=e.getBoundingClientRect(),o=e.offsetParent;return {x:(r.left-r0.left+r.width/2)/(U*ZF),y:(o.getBoundingClientRect().top-r0.top)/(U*ZF)+o.offsetHeight/U-6,t:(o.getBoundingClientRect().top-r0.top)/(U*ZF)};});
    for(var i=1;i<pts.length;i++){var a=pts[i-1],b=pts[i],y=a.y+5+gi*3,seg=Math.abs(a.y-b.y)<4?[[a.x,a.y-1],[a.x,y],[b.x,y],[b.x,b.y-1]]:[[a.x,a.y-1],[a.x,y],[b.x,y],[b.x,b.t+1]];
      [[5,3],[3,0]].forEach(function(q){for(var k=0;k<3;k++)P.line(seg[k][0],seg[k][1],seg[k+1][0],seg[k+1][1],q[0],q[1]);});}});
  var c=P.c;c.className="thread";c.style.cssText="left:0;top:0;width:"+w*U+"px;height:"+h*U+"px";el.appendChild(c);}

/* put a word on the paper, or take it back */
function toggle(id){var h=byId(id);if(!h||busy)return;
  if(h.stuck||h.struck){var e0=$('.hand [data-id="'+id+'"]',ui);if(e0){e0.classList.remove("no");void e0.offsetWidth;e0.classList.add("no");}snd("deny");float(e0,h.stuck?"Stuck":"Blacked out","sm");return;}
  if(S.says<=0&&line.indexOf(id)<0&&S.swallows<=0){snd("deny");return;}
  var was=(lastPrev&&lastPrev.letters||[]).reduce(function(a,l){return a+l.k;},0),i=line.indexOf(id),k=word(h.w).kind,from={};
  $$(".fight .w[data-id]",ui).forEach(function(e){if(!e.classList.contains("sock"))from[e.getAttribute("data-id")]=rel(e);});
  if(i>=0){line.splice(i,1);if(k==="and"){var vs=line.filter(function(x){return kindOf(x)==="verb";});if(vs.length>1)line.splice(line.indexOf(vs[1]),1);}snd("lift");}
  else{var same=line.filter(function(x){return kindOf(x)===k;}),cap=k==="verb"&&line.some(function(x){return kindOf(x)==="and";})?2:1;
    if(same.length>=cap)line.splice(line.indexOf(same[same.length-1]),1);line.push(id);lastWord=id;snd("place",k);}
  drawHand();drawLine();drawActs();drawTeeth();paintAll();
  $$(".fight .w[data-id]",ui).forEach(function(e){var d=from[e.getAttribute("data-id")];if(!d||still||e.classList.contains("sock")||!e.animate)return;var r=rel(e),dx=d.x-r.x,dy=d.y-r.y;if(Math.abs(dx)+Math.abs(dy)<2)return;
    e.style.zIndex=5;var a=e.animate([{transform:"translate("+dx+"px,"+dy+"px)"},{transform:"translate("+dx*.25+"px,"+(dy*.25-14)+"px)",offset:.7},{transform:"none"}],{duration:170,easing:"steps(6)"});a.onfinish=function(){e.style.zIndex="";thread();};});
  thread();
  var now=(lastPrev&&lastPrev.letters||[]).reduce(function(a,l){return a+l.k;},0);
  if(now>was){snd("match",now);setTimeout(function(){var m=$(".line .w.m",ui);if(m&&line.indexOf(id)>=0){var t=$('.line [data-id="'+id+'"] .ini',ui);float(t||m,"+"+(now-was)*(S.char==="orator"?2:1),"");}},still?0:170);}
  if(lastPrev&&lastPrev.ok)say2(lastPrev.text);hints();}

/* ================= 6 animation ================= */
var waits=[];
function wait(ms){if(fast||still)ms=Math.min(ms,fast?10:120);return new Promise(function(r){var o={r:r};o.t=setTimeout(function(){waits.splice(waits.indexOf(o),1);r();},ms);waits.push(o);});}
function hurry(){fast=true;waits.splice(0).forEach(function(o){clearTimeout(o.t);o.r();});}
function shake(){if(still)return;app.classList.remove("shake");void app.offsetWidth;app.classList.add("shake");setTimeout(function(){app.classList.remove("shake");},300);}
function float(el,t,c,icon){if(!el)return;var r=el.getBoundingClientRect?rel(el):el,d=document.createElement("div");d.className="fl "+(c||"");d.innerHTML=(icon?ic(icon):"")+esc(t);d.style.left=Math.max(50,Math.min(box().w-50,r.x+r.w/2))+"px";d.style.top=Math.max(40,r.y-(r.w?64:34))+"px";fx.appendChild(d);setTimeout(function(){d.remove();},c==="big"?900:800);}
var FN=0;
function foePt(){var b=stH;FN++;return {x:box().w/2+((FN%3)-1)*46,y:Math.max(150,b*.5)-(FN%2)*24,w:0,h:0};}
function mePt(){FN++;return {x:box().w*.3+((FN%3)-1)*40,y:stH-30,w:0,h:0};}
function note(t,ms){$$(".note",fx).forEach(function(n){n.remove();});var d=document.createElement("p");d.className="note";d.innerHTML='<span class="cap">'+esc(t)+"</span>";d.style.top=Math.max(150,stH-118)+"px";fx.appendChild(d);setTimeout(function(){d.remove();},ms||1100);return d;}
function bubble(words,y){var d=document.createElement("div");d.className="bub";d.setAttribute("data-p","bubble");d.innerHTML=words.map(function(w){return '<span style="visibility:hidden">'+esc(w)+"</span>";}).join("");d.style.top=y+"px";fx.appendChild(d);paintAll(fx);return d;}

async function act(a){if(busy||!S||!E.canAct(S,a))return false;
  var before=S.phase,fl=S.floor,ev,ids=line.slice(),ord=lastPrev&&lastPrev.order;busy=true;fast=false;hint(null);
  if(a.t==="enter")learnedBefore=S.said.slice();
  if(a.t==="say"&&ord)ids=ord;
  var saidN=S.said.length;
  try{ev=E.act(S,a);}catch(e){console.error(e);busy=false;return false;}
  save();
  try{if(before==="fight")await play(ev,a,ids,saidN);else{
      if(a.t==="bury"||a.t==="unsay"||a.t==="take")snd(a.t==="take"?"take":a.t);
      if(a.t==="heal")snd("heal");if(a.t==="grow")snd("arm");if(a.t==="takeMark")snd("mark");if(a.t==="enter")snd("step");}
  }catch(e){console.error(e);}
  busy=false;fast=false;line=line.filter(function(id){return byId(id);});
  if(a.t==="say"||a.t==="swallow"||a.t==="end")if(a.t!=="end")line=[];
  if(S.phase!==before||S.phase!=="fight"&&screen!==S.phase){D=S.phase==="fight"||!S.foe?null:D;line=[];graveSel=0;sel=-1;skipWord=false;
    if(S.phase==="fight"){sync();await go(S.foe.isIt?"intro":"fight");if(S.foe&&S.foe.isIt)intro();}
    else if(S.floor!==fl)await go("clear");
    else await go(S.phase);
  }else if(S.phase==="fight"){sync();drawFight();$(".hand",ui)&&animHand(ev);}
  else{var sc=$(".opts",ui),y=sc?sc.scrollTop:0;show(S.phase);sc=$(".opts",ui);if(sc)sc.scrollTop=y;}
  after();return true;}
function after(){hints();var q=queued;queued=null;if(q&&!busy){var e=$('[data-a="'+q+'"]');if(e&&!e.disabled)run(q,e);}}
function animHand(ev){var ids=[];ev.forEach(function(e){if(e.e==="draw")ids=ids.concat(e.ids);});if(still)return;
  ids.forEach(function(id,i){var e=$('.hand [data-id="'+id+'"]',ui);if(e&&e.animate)e.animate([{transform:"translateY("+(120+i*10)+"px)"},{transform:"translateY(-8px)",offset:.8},{transform:"none"}],{duration:160+i*30,easing:"steps(6)"});});if(ids.length)snd("draw");}
function setD(e){var t=D[e.to];if(!t)return;if(e.hp!==undefined)t.hp=e.hp;["arm","bleed","curse"].forEach(function(k){if(e[k]!==undefined)t[k]=e[k];});if(e.e==="heal"&&e.hp===undefined)t.hp+=e.n;
  drawFoeHp();drawStats();var h=$(".bar .hp",ui);if(h)h.innerHTML=D.me.hp+"<small>/"+D.me.max+"</small>";drawTeeth();}
function drawFoeHp(){var f=D.foe,h=$(".hpn",ui);if(f&&h)h.innerHTML=Math.max(0,f.hp)+"<small>/"+f.max+"</small>";}

async function play(ev,a,ids,saidN){
  var i,e,who="me",end=a.t==="end",IT=D.foe&&D.foe.isIt,bub=null,k=end&&!IT?.8:1;fx.innerHTML="";
  if(end){snd("end");$$(".acts .btn",ui).forEach(function(b){b.disabled=true;});}
  if(a.t==="swallow"){snd("swallow");$$(".line .w",ui).forEach(function(w,j){if(w.animate&&!still)w.animate([{transform:"none"},{transform:"translateY(60px) scale(.2)"}],{duration:160,easing:"steps(5)",fill:"forwards"});});await wait(170);return;}
  for(i=0;i<ev.length;i++){e=ev[i];
    switch(e.e){
      case "turn":who=e.who;if(e.who==="me"&&bub){bub.remove();bub=null;}break;
      case "fade":D[e.to].arm=e.arm;drawStats();drawTeeth();break;
      case "say":
        if(e.who==="me"){var s=document.createElement("div");s.className="slam";s.style.top=Math.max(190,stH-150)+"px";fx.appendChild(s);var big=box().w>=700||e.words.length<5;if(!big)s.className="slam S";
          ST.speak(0);for(var q=0;q<e.words.length;q++){s.insertAdjacentHTML("beforeend",tile(e.words[q]));paintAll(s);if(!q)snd("say",{n:Math.ceil(e.words.length*.7),amount:e.amount});var tl=$('.line [data-id="'+ids[q]+'"]',ui);if(tl)tl.style.visibility="hidden";var th=$(".thread",ui);if(th)th.remove();await wait(e.words.length>4?62:80);}
          await wait(90);if(ev.slice(i).some(function(x){return x.to==="foe"&&x.e==="dmg";})&&!still)$$(".w",s).forEach(function(w,j){w.animate&&w.animate([{transform:"none"},{transform:"translateY(-150px) scale(.4)"}],{duration:110,easing:"steps(4)",fill:"forwards"});});
          await wait(100);s.remove();}
        else{if(bub)bub.remove();var tp=rel($(".sub",ui));bub=bubble(e.words,Math.max(100,tp.y));$(".sub",ui).style.visibility="hidden";
          for(var z=0;z<e.words.length;z++){bub.children[z].style.visibility="";bub.children[z].style.animation="none";void bub.offsetWidth;bub.children[z].style.animation="";ST.speak(200);if(!z)snd("it",{n:e.words.length,amount:e.amount});await wait(120);}
          ST.attack();await wait(130);}
        say2((e.who==="me"?"You say: ":"IT says: ")+e.words.join(" ").toLowerCase()+". "+(e.text||""));break;
      case "attack":ST.attack();snd("attack");await wait(150*k);break;
      case "dmg":
        setD(e);
        if(e.to==="foe"){if(e.n>0){ST.hit(Math.min(1,.45+e.n/20));float(foePt(),e.n,e.n>=15?"big":"",e.src==="bleed"?"blood":null);snd(e.src==="bleed"?"bleed":"hit",e.n);if(e.n>=12)shake();}if(e.blocked)float({x:box().w*.72,y:stH*.45,w:0,h:0},"-"+e.blocked,"sm","shield");if(e.blocked&&!e.n)snd("block");await wait(e.n>=15?230:170);}
        else{if(e.n>0){shake();ST.shake(.8);float(mePt(),"-"+e.n,e.n>=12?"big":"",e.src==="bleed"?"blood":null);snd(e.src==="bleed"?"bleed":"hurt",e.n);await wait(40);}
          if(e.blocked){float({x:box().w*.72,y:stH-30,w:0,h:0},"-"+e.blocked,"sm","shield");snd("block");}await wait(180*k);}
        break;
      case "arm":setD(e);float(e.to==="me"?mePt():foePt(),"+"+e.n,"","shield");snd("arm",e.n);await wait(170*k);break;
      case "bleed":setD(e);float(e.to==="me"?mePt():foePt(),"+"+e.n,"","blood");if(e.to==="foe")ST.hit(.4);snd("bleed",e.n);await wait(170);break;
      case "heal":setD(e);if(e.n){float(e.to==="me"?mePt():foePt(),"+"+e.n,"","heart");snd("heal",e.n);await wait(170);}break;
      case "curse":setD(e);float(e.to==="me"?mePt():foePt(),"-"+e.n,"","curse");snd("curse",e.n);await wait(170);break;
      case "learn":if(e.n>0){await learnFly(S.said.length,e.n);}else if(!IT){note("IT did not hear that.",900);await wait(120);}break;
      case "trick":note(e.text,1500);snd("trick");await wait(end?200:160);break;
      case "slow":note(e.lands?"It lands. "+(e.text||""):e.text,1500);await wait(160);break;
      case "hoarse":note("IT is losing its voice.",1300);await wait(140);break;
      case "steal":var t=$('.hand [data-id="'+e.id+'"]',ui);snd("steal");if(t){float(t,"Stolen","sm");if(t.animate&&!still)t.animate([{transform:"none"},{transform:"translate("+(box().w/2-rel(t).x-40)+"px,"+(stH*.5-rel(t).y)+"px) scale(.4)"}],{duration:220,easing:"steps(7)",fill:"forwards"});}await wait(230);break;
      case "slur":snd("slur");note(title(e.from)+"... "+title(e.to)+".",1500);break;
      case "stuck":snd("stuck");break;
      case "mark":var mk=$('.mks [data-m="'+e.id+'"]',ui);if(mk){float(mk,MK[e.id].glyph,"");}if(e.burn){note("Not yet.",1200);snd("mark");await wait(400);}break;
      case "die":if(e.who==="foe"){await wait(80);ST.die();shake();snd("die");var fo=FO[D.foe.id]||{};note(fo.bye||"",1600);D.foe.hp=0;drawTeeth();if($(".sub",ui))$(".sub",ui).style.visibility="hidden";await wait(IT?1500:900);}
        else{snd("die");shake();ST.shake(1);D.me.hp=0;drawTeeth();if(!still)app.classList.add("neg");await wait(90);app.classList.remove("neg");await wait(700);}break;
    }}
  if(bub){await wait(160);bub.remove();}var su=$(".sub",ui);if(su&&S.phase==="fight")su.style.visibility="";
}
/* the sentence leaves the paper and goes where IT keeps things */
async function learnFly(n,k){var ear=$(".ear",ui),l=S.said[S.said.length-1];if(!ear||!l)return;snd("learn");
  if(!still){var d=document.createElement("div");d.className="fly";d.setAttribute("data-p","slip");d.textContent=low(l.words);fx.appendChild(d);paintAll(fx);var p=rel($(".mouth",ui)),r=rel(ear);d.style.left=(box().w-d.offsetWidth)/2+"px";d.style.top=p.y+6+"px";
    var dx=r.x+20-(box().w)/2,dy=r.y-p.y-4;d.animate([{transform:"none"},{transform:"translate("+dx+"px,"+dy+"px) scale(.15)"}],{duration:200,easing:"steps(6)",fill:"forwards"});await wait(200);d.remove();}
  drawBar();paintAll(ui);float($(".ear .ic",ui),"+"+k,"sm");}

/* ================= 7 sheets ================= */
function sheet(t,h,lo){over.innerHTML='<section class="sheet'+(lo?" lo":"")+'" role="dialog" aria-label="'+esc(t)+'">'+(lo?'<div class="edge" data-p="edge"></div>':"")+'<div class="hd"><h1>'+esc(t)+"</h1>"+ibtn("close","close","Close")+'</div><div class="bd">'+h+"</div></section>";paintAll(over);gate();snd("open");hint(null);var c=$(".sheet .hd button",over);if(c)c.focus({preventScroll:true});}
function closeOver(){if(!over.firstChild)return false;over.innerHTML="";gate();snd("close");if(screen==="fight")hints();return true;}
function explain(html){over.innerHTML='<div class="pop" data-a="close"><div class="in" data-p="card" role="dialog">'+html+"</div></div>";paintAll(over);snd("open");}
function explainWord(t){var d=word(t),n=numOf(t);explain(tile(t)+"<div>"+esc(d.text)+"</div><small>"+({verb:"A verb. What happens.",amt:"A number"+(n<99?": "+(n+1)+".":".")+" How much of it.",whom:"A target. Who it happens to.",how:"Optional. Says how, goes first.",when:"Optional. Goes last. Read from the speaker's side.",and:"Optional. Two verbs, one number."}[d.kind])+(d.kind==="and"?"":" Counts as "+d.letter+".")+"</small>");}
var EX={armour:"<b>Armour</b><small>Takes hits first. Falls off at the start of its owner's turn.</small>",bleed:"<b>Bleeding</b><small>Loses this much life at the start of its turn, then one less each turn.</small>",weak:"<b>Weakened</b><small>The next sentence or hit is this much smaller.</small>",slow:"<b>Said slowly</b><small>One of your sentences is still on its way. It lands at the start of your next turn.</small>"};
function count(a){var m={},o=[];a.forEach(function(x){if(!m[x.w]){m[x.w]={w:x.w,n:0};o.push(m[x.w]);}m[x.w].n++;});return o;}
function vocabSheet(){var g=[["verb","Verbs"],["and","Joiner"],["amt","Numbers"],["whom","Targets"],["how","How"],["when","If"]],all=count(sorted(S.vocab));
  sheet("Your words",'<p class="dim">'+S.vocab.length+" words. Tap one to read it.</p>"+g.map(function(k){var l=all.filter(function(x){return word(x.w).kind===k[0];});return l.length?"<h2>"+k[1]+'</h2><div class="wgrid S">'+l.map(function(x){return tile(x.w,{tag:"button",a:"xw:"+x.w,cnt:x.n});}).join("")+"</div>":"";}).join(""));}
function marksSheet(){sheet("Your marks",S.marks.length?S.marks.map(function(m){var d=MK[m];return '<div class="opt" data-p="frame"><span class="side gl'+(m==="star"?" star":"")+'">'+esc(d.glyph)+'</span><span class="tx"><h3>'+esc(title(d.name))+"</h3>"+esc(d.text)+"</span></div>";}).join(""):"<p>None yet. Angry things carry them. So does IT.</p>",1);}
function saidSheet(){var it=S.foe&&S.foe.isIt;sheet("What it knows",(S.said.length?"<p>"+(it?"This is what you are fighting.":"At the top of this floor IT stands up and says these back to you. ME means IT. THEM means you.")+"</p>"+S.said.map(function(x,i){var b=backText(x.words);return '<div class="opt scrap sent" data-p="scrap:'+(9+i%5)+'"><span class="tx"><h3>'+esc(low(x.words))+'</h3><span class="dim">'+esc(b.text)+"</span></span></div>";}).reverse().join(""):"<p>Nothing yet. It is listening, though.</p>")+(S.past&&S.past.length?"<h2>From before</h2>"+S.past.map(function(x,i){return '<div class="opt scrap sent" data-p="scrap:'+(9+i%5)+'"><span class="tx"><h3>'+esc(low(x.words))+'</h3><span class="dim">'+esc(backText(x.words).text)+"</span></span></div>";}).join(""):""));}
function demo(ws,cls){return '<div class="demo S" data-p="paper">'+ws.map(function(w){return tile(w,{cls:cls&&cls.indexOf(word(w).letter)>=0?"m":""});}).join("")+"</div>";}
function howSheet(){sheet("How it works","<h2>Build a sentence</h2><p>A verb, a number, a target. Any order. Tap to place, tap to take back, hold to read.</p>"+demo(["STRIKE","FIVE","THEM"])+
  "<h2>Match first letters</h2><p>Words that start alike push each other. Two alike add 2, three alike add 3.</p>"+demo(["STRIKE","SIX","THEM"],["S"])+'<p>Six, plus 2 for the two S words. Hits for 8.</p>'+
  "<h2>Say more</h2><p>HOW words go first. IF words go last. AND lets a second verb in.</p>"+demo(["TWICE","STRIKE","AND","SHIELD","TWO","BOTH"],["S","T"])+
  "<h2>IT is listening</h2><p>Every sentence you say is remembered. At the top of the floor IT says them back. There, ME means IT, and THEM means you. So what you shout at others, you will hear.</p>"+
  "<h2>The teeth</h2><p>Yours are at the bottom, theirs hang at the top. A tooth is life. Hatched teeth are about to go. A brace is armour, and it falls off at the start of its owner's turn.</p><h2>The rest</h2><p>Two sentences a turn. Swallow, once a turn, throws the placed words away and draws new ones.</p>");}
function pauseSheet(ask){var run=S&&screen!=="title"&&screen!=="choose"&&screen!=="won"&&screen!=="lost";sheet(run?"Hush":"Settings",'<div class="menu">'+(ask?"<p>Give up this run? What you said stays said.</p>"+btn("restart!","Yes, start again")+btn("pause","No, go on"):
  btn("snd","<span>Sound</span><span>"+(opt.sound?"on":"off")+"</span>",{c:"sw"})+btn("mus","<span>Music</span><span>"+(opt.music?"on":"off")+"</span>",{c:"sw"})+btn("how","How it works")+(run?btn("restart","Start again")+btn("title","Leave. It keeps your place."):"")+btn("close",run?"Go on":"Done",{c:"big"}))+"</div>",1);}

/* ---- four hints, once ---- */
var hs=parseInt(ls("sen_hints")||"0",10)||0,hn=-1;
function hint(n,sel2,t,d){if(n===null){if(hn>=0){hn=-1;hintEl.innerHTML="";var q=$(".read",ui);if(q)q.style.visibility="";}return;}
  var el=$(sel2,ui);if(!el||hn===n)return;hn=n;var r=rel(el),b=box();hs|=1<<n;ls("sen_hints",String(hs));
  hintEl.innerHTML='<button type="button" class="hb" data-a="hintx" data-p="card"><b>'+t+"</b>"+d+'</button><i class="ar"></i>';var h=$(".hb",hintEl),a=$(".ar",hintEl),W2=h.offsetWidth,H=h.offsetHeight,up=r.y-H-24>40;
  var x=Math.max(8,Math.min(b.w-W2-8,r.x+r.w/2-W2/2)),y=up?r.y-H-22:r.y+r.h+22;h.style.left=x+"px";h.style.top=y+"px";a.style.left=r.x+r.w/2-11+"px";a.style.top=(up?r.y-24:r.y+r.h+2)+"px";a.className="ar"+(up?"":" up");a.style.backgroundImage=icUrl(up?"down":"up",3,0);paintAll(hintEl);if(n<2)$(".read",ui).style.visibility="hidden";}
function hints(){if(screen!=="fight"||busy||!S||S.phase!=="fight"||over.firstChild||hs===15)return;
  var n=S.stats.said;
  if(!(hs&1)&&!line.length&&!n)return hint(0,".hand","Build a sentence","Tap a verb, a number and a target. Any order.");
  if(hn===0&&line.length)hint(null);
  if(!(hs&2)&&line.length===1&&$(".hand .w.rime",ui)){var l=word(byId(line[0]).w).letter;return hint(1,".hand .w.rime","Match the letter","Another word in "+l+" makes the number bigger. The nodding ones match.");}
  if(hn===1&&line.length>1)hint(null);
  if(!(hs&8)&&n===1&&!line.length&&S.said.length)return hint(3,".ear","IT heard that","It keeps every sentence. At the top of the floor it says them to you.");
  if(!(hs&4)&&n>=1&&!line.length&&hn<0&&(hs&8||n>1))return hint(2,".tag","This comes next","Exactly this. Shield yourself, or finish it first.");}

/* ================= 8 input ================= */
function newRun(){pick=CH[pick]?pick:"orator";ls("sen_char",pick);var n=(parseInt(ls("sen_runs")||"0",10)||0)+1;ls("sen_runs",String(n));S=E.newRun({char:pick,seed:(Date.now()^Math.floor(Math.random()*1e9))>>>0});line=[];D=null;sel=-1;foeSeen="";save();return go("map");}
function run(a,el){var p=a.split(":"),x=p[1];
  if(a==="hintx"){hint(null);hints();return;}
  switch(p[0]){
    case "w":toggle(+x);break;
    case "say":act({t:"say",ids:line.slice()});break;
    case "swallow":act({t:"swallow",ids:line.slice()});break;
    case "end":act({t:"end"});break;
    case "new":snd("tap");closeOver();go("choose");break;
    case "continue":S=load();if(!S){go("choose");break;}snd("tap");sync();line=[];sel=-1;foeSeen="";learnedBefore=S.said.slice();go(S.phase);break;
    case "ch":if(x!==pick){pick=x;snd("tap");show("choose");}break;
    case "begin":snd("slam");newRun();break;
    case "node":var r=+p[1],c=+p[2];if(r===S.map.row+1&&E.reachable(S).indexOf(c)>=0){if(sel===c){act({t:"enter",node:c});}else{sel=c;snd("tap");var k0=$(".scr",ui).scrollTop;show("map");$(".scr",ui).scrollTop=k0;}}else{var n=S.map.rows[r][c],t=roomText(n);snd("tap");explain("<b>"+esc(t[0])+"</b><small>"+esc(t[1])+" You cannot get there from here in one step.</small>");}break;
    case "enter":act({t:"enter",node:sel});break;
    case "face":snd("tap");go("fight");break;
    case "climb":snd("step");go("map");break;
    case "take":act({t:"take",i:+x});break;
    case "mark":act({t:"takeMark",i:+x});break;
    case "skipw":snd("tap");skipWord=true;show("reward");break;
    case "skip":case "heal":case "grow":case "leave":snd("tap");act({t:p[0]});break;
    case "bury":graveSel=graveSel===+x?0:+x;snd("tap");var sc=$(".opts",ui),y=sc?sc.scrollTop:0;show("grave");$(".opts",ui).scrollTop=y;break;
    case "nob":snd("deny");explain("<b>"+(S.left>0?"That one stays":"The grave is full")+"</b><small>"+(S.left>0?"You need enough verbs, numbers and targets to finish a sentence.":"Two burials a visit.")+"</small>");break;
    case "dig":var g=graveSel;graveSel=0;act({t:"bury",id:g});break;
    case "unsay":act({t:"unsay",i:+x});break;
    case "vocab":if(S)vocabSheet();break;case "marks":marksSheet();break;case "said":saidSheet();break;case "how":howSheet();break;
    case "pause":snd("tap");pauseSheet();break;case "restart":pauseSheet(true);break;
    case "restart!":over.innerHTML="";ls(SAVE,null);go("choose");break;
    case "snd":opt.sound=!opt.sound;ls("sen_sound",opt.sound?"1":"0");audioOpt();pauseSheet();break;
    case "mus":opt.music=!opt.music;ls("sen_music",opt.music?"1":"0");audioOpt();pauseSheet();break;
    case "title":over.innerHTML="";snd("tap");go("title");break;
    case "again":go("choose");break;
    case "close":closeOver();break;
    case "xw":explainOver(x);break;
    case "ex":if(x==="next"){var i=E.intent(S);explain("<b>"+esc(i?i.label:"")+"</b><small>This is exactly what it does when you end your turn. Your hatched teeth show what that costs.</small>");}else if(x==="foe"){var fo=S.foe;if(fo)explain("<b>"+esc(title(fo.name))+"</b><small>"+esc(fo.trick)+(fo.note?"<br>"+esc(fo.note):"")+"</small>");}else explain(EX[x]||"");break;
  }}
/* a word inside the vocabulary sheet: keep the sheet underneath */
function explainOver(t){var keep=over.firstChild,d=word(t),n=document.createElement("div");n.className="pop";n.setAttribute("data-a","xpop");n.innerHTML='<div class="in" data-p="card">'+tile(t)+"<div>"+esc(d.text)+"</div></div>";$$(".pop",over).forEach(function(p){p.remove();});if(keep)over.appendChild(n);paintAll(over);snd("tap");}
var held=null,heldT=0,skipClick=false,woke=false;
function wake(){if(woke)return;woke=true;var a=au();try{if(a){a.unlock();audioOpt();}}catch(e){}}
app.addEventListener("pointerdown",function(ev){wake();skipClick=false;clearTimeout(heldT);var w=ev.target.closest&&ev.target.closest(".w[data-w]");
  if(w&&!busy){var t=w.getAttribute("data-w"),x=ev.clientX,y=ev.clientY;held={x:x,y:y};heldT=setTimeout(function(){skipClick=true;held=null;if(over.firstChild)explainOver(t);else explainWord(t);},420);}});
app.addEventListener("pointermove",function(ev){if(held&&Math.abs(ev.clientX-held.x)+Math.abs(ev.clientY-held.y)>12){clearTimeout(heldT);held=null;}});
["pointerup","pointercancel"].forEach(function(n){app.addEventListener(n,function(){clearTimeout(heldT);held=null;});});
app.addEventListener("contextmenu",function(e){e.preventDefault();});
app.addEventListener("click",function(ev){if(skipClick){skipClick=false;return;}
  var el=ev.target.closest("[data-a]"),a=el&&el.getAttribute("data-a");
  if(busy){hurry();if(a&&/^(w:|end$|say$)/.test(a)&&a.indexOf("w:")===0)queued=a;return;}
  if(a==="xpop"){el.remove();return;}
  if(!el||el.disabled)return;run(a,el);});
/* swipe between speakers */
var sx=null;app.addEventListener("pointerdown",function(e){sx=screen==="choose"&&!over.firstChild?e.clientX:null;});
app.addEventListener("pointerup",function(e){if(sx===null||screen!=="choose")return;var d=e.clientX-sx;sx=null;if(Math.abs(d)<50||busy)return;var k=Object.keys(CH),i=k.indexOf(pick);skipClick=true;setTimeout(function(){skipClick=false;},50);run("ch:"+k[(i+(d<0?1:3))%4]);});
document.addEventListener("keydown",function(e){if(e.ctrlKey||e.metaKey||e.altKey)return;wake();var k=e.key;
  if(k==="Escape"){e.preventDefault();if(over.firstChild)closeOver();else if(!busy)pauseSheet();return;}
  if(over.firstChild)return;
  if(busy){if(k==="Enter"||k===" "){e.preventDefault();hurry();}return;}
  if(screen==="fight"){
    if(/^[1-9]$/.test(k)){var h=S.hand[+k-1];if(h)toggle(h.id);e.preventDefault();return;}
    if(k==="0"&&S.hand[9]){toggle(S.hand[9].id);return;}
    if(k==="Enter"){var f=document.activeElement,fa=f&&f.getAttribute&&f.getAttribute("data-a")||"";if(lastPrev&&lastPrev.ok&&!/^(end|swallow|pause|vocab|said|marks|ex)/.test(fa)){e.preventDefault();run("say");}return;}
    if(k==="e"||k==="E"){run("end");return;}
    if(k==="s"||k==="S"){if(line.length)run("swallow");return;}
    if(k==="Backspace"&&line.length){e.preventDefault();toggle(line[line.length-1]);return;}
  }
  if(screen==="map"&&/^Arrow(Left|Right)$/.test(k)){var R=E.reachable(S),i=R.indexOf(sel);sel=R[(i+(k==="ArrowRight"?1:R.length-1))%R.length];show("map");return;}
  if(screen==="choose"&&/^Arrow(Left|Right)$/.test(k)){var c=Object.keys(CH),j=c.indexOf(pick);run("ch:"+c[(j+(k==="ArrowRight"?1:3))%4]);return;}
  if(k==="Enter"&&(document.activeElement===document.body||!document.activeElement)){var b=$(".btn.big:not([disabled])",ui)||$(".btn[data-a=enter]",ui);if(b){e.preventDefault();b.click();}}
});
var rz=0,lw=0,lh=0;function resized(){snap();var b=box();if(b.w===lw&&b.h===lh)return;lw=b.w;lh=b.h;pixel();if(!screen)return;clearTimeout(rz);rz=setTimeout(function re(){if(busy){rz=setTimeout(re,200);return;}if(screen==="intro"){stageH(box().h);return;}var f=foeSeen;hn=-1;hintEl.innerHTML="";show(screen);foeSeen=f;hints();},120);}
window.addEventListener("resize",resized);

/* ================= 9 start ================= */
window.__sen={tileW:tileW,get state(){return S;},act:act,get busy(){return busy;},get screen(){return screen;},get line(){return line.slice();},load:function(s){S=s;sync();line=[];sel=-1;return go(s.phase);},stage:ST};
function boot(){snap();lw=box().w;lh=box().h;pixel();floorPal(0);if(!E.newRun){ui.innerHTML='<section class="moment"><p class="quote">The words have not arrived.</p><div class="grow"></div></section>';return;}show("title");}
boot();
if(document.fonts&&document.fonts.ready){var fw=function(){mzC={};if(!busy&&screen&&screen!=="intro"){if(screen==="fight"&&$(".fight",ui))drawFight();else paintAll();}};document.fonts.ready.then(fw);
  try{Promise.all([document.fonts.load('30px "Jersey 10"'),document.fonts.load('48px "Jacquard 24"')]).then(fw,noop);}catch(e){}}
window.addEventListener("pagehide",function(){if(S&&screen!=="title")save();});
})();
