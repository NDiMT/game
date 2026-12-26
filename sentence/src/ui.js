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
var ROOM=["crypt","cistern","archive"],FNAME=["The crypt","The cistern","The archive"];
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
 /* the marks */
 m_bang:"....xxx....|....xxx....|....xxx....|....xxx....|....xxx....|....xxx....|.....x.....|...........|....xxx....|....xxx....|....xxx....",
 m_query:"...xxxxx...|..xxx.xxx..|..xx...xx..|.......xx..|......xxx..|.....xxx...|....xxx....|....xxx....|...........|....xxx....|....xxx....",
 m_comma:"...........|...xxxxx...|..xxxxxxx..|..xxxxxxx..|..xxxxxxx..|...xxxxxx..|......xxx..|.....xxx...|....xxx....|...xxx.....|...........",
 m_dots:"...........|...........|...........|...........|xxx.xxx.xxx|xxx.xxx.xxx|xxx.xxx.xxx|...........|...........|...........|...........",
 m_paren:"..xx...xx..|.xx.....xx.|.xx.....xx.|xx.......xx|xx.......xx|xx.......xx|xx.......xx|xx.......xx|.xx.....xx.|.xx.....xx.|..xx...xx..",
 m_amp:"..xxxx.....|.xx..xx....|.xx..xx....|..xxxx.....|..xxx......|.xxxx..xx..|xx..xx.xx..|xx...xxx...|xx...xxx...|.xx.xxxxx..|..xxx...xx.",
 m_star:"....xxx....|....xxx....|.x..xxx..x.|xxxxxxxxxxx|.xxxxxxxxx.|...xxxxx...|..xxxxxxx..|..xxx.xxx..|.xxx...xxx.|..x.....x..|...........",
 m_semi:"....xxx....|....xxx....|....xxx....|...........|...........|....xxx....|....xxx....|....xxx....|.....xx....|....xx.....|...xx......",
 m_quote:"...........|...........|...xx...xx.|..xx...xx..|.xxxx.xxxx.|.xxxx.xxxx.|.xxxx.xxxx.|.xxxx.xxxx.|...........|...........|...........",
 m_hash:"...xx..xx..|...xx..xx..|xxxxxxxxxxx|xxxxxxxxxxx|..xx..xx...|..xx..xx...|..xx..xx...|xxxxxxxxxxx|xxxxxxxxxxx|.xx..xx....|.xx..xx....",
 lock:"...xxxxx...|..xx...xx..|..x.....x..|..x.....x..|.xxxxxxxxx.|.xxxx.xxxx.|.xxx...xxx.|.xxxx.xxxx.|.xxxx.xxxx.|.xxxxxxxxx.|..........."};
var icC={};
function icUrl(n,t,o){var k=palI+n+t+(o===undefined?"":o);if(icC[k])return icC[k];var a=(ICONS[n]||ICONS.close).split("|"),P=Px(11,11);
  a.forEach(function(r,y){for(var x=0;x<11;x++){if(r[x]==="x")P.r(x,y,1,1,t);else if(r[x]==="o")P.r(x,y,1,1,o===undefined?(t===3?2:t===0?1:0):o);}});return icC[k]=P.url();}
/* an icon straight into a painting, z times as big */
function glyph(P,n,x,y,z,t){(ICONS[n]||ICONS.close).split("|").forEach(function(r,j){for(var i=0;i<11;i++)if(r[i]==="x")P.r(x+i*z,y+j*z,z,z,t);});}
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
  tile:function(P,k,st,x){var w=P.w-2,h=P.h-1,f=h-4,y,i,c=CUT[k]||CUT.amt;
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
    /* the Censor: the sort is dead paper, everything after the initial is one torn black bar */
    if(st==="struck"){for(y=1;y<f-1;y++){i=c(y,f);P.d(i[0]+1,y,w-i[0]-i[1]-2,1,.5,1,2);}var b0=+x||16,b1=w-(k==="whom"?6:3);for(y=0;y<f-8;y++){var q0=(y*5+(y>>1))%3,q1=(y*7+3)%4;P.r(b0+q0,4+y,b1-b0-q0-q1,1,0);}
      P.d(b0+3,6,b1-b0-8,f-14,.1,1);}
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
  tag:function(P,a){var w=P.w,h=P.h,m=w/2|0;
    if(a==="hot"){ /* an angry one: a black card with fire along the foot */
      P.r(m-14,0,1,5,3);P.r(m+13,0,1,5,3);step(P,0,3,w,h-3,3,0);step(P,1,4,w-2,h-6,3,3);step(P,2,5,w-4,h-8,3,0);
      for(var x=3;x<w-3;x++){var q=4+((x*5+((x/3)|0)*7)%6)+(x%9===4?4:0);P.d(x,h-4-q,1,q,function(_,y){return .35+y;},2);if(x%3===0)P.r(x,h-5-(q>>1),1,q>>1,3);}
      P.r(m-15,5,3,3,3);P.r(m+12,5,3,3,3);return;}P.r(m-14,0,1,5,3);P.r(m+13,0,1,5,3);step(P,0,3,w,h-3,3,0);step(P,1,3,w-2,h-5,3,3);P.d(2,h-9,w-4,6,function(x,y){return y*.45;},2);
    P.r(m-15,5,3,3,0);P.r(m+12,5,3,3,0);P.r(m-14,0,1,6,3);P.r(m+13,0,1,6,3);},
  bubble:function(P){var w=P.w,h=P.h,f=h-8,i,m=w/2|0;step(P,0,0,w,f+1,4,0);step(P,1,1,w-2,f-1,4,3);
    for(i=0;i<7;i++){P.r(m-2,f-1+i,9-i,1,0);P.r(m-1,f-2+i,7-i,1,3);}P.d(3,f-7,w-6,6,function(x,y){return y*.4;},2);},
  slip:function(P){var w=P.w,h=P.h;P.r(0,1,w,h-2,0);P.r(1,1,w-2,h-3,3);for(var x=1;x<w-1;x+=2)P.r(x,h-3,1,1,0);P.d(1,h-8,w-2,5,function(x,y){return y*.4;},2);},
  /* a scrap of paper torn out of somebody's book */
  scrap:function(P,n){var w=P.w,h=P.h,y,x;n=+n||0;for(y=0;y<h-3;y++){var a=((y*7+n*5+((y/3)|0)*5)%7)>>1,b=((y*5+n*3+((y/4)|0)*3)%9)>>1;P.r(a,y+2,w-a-b,1,0);P.r(a,y,w-a-b,2,3);}
    P.d(4,h-9,w-8,5,function(x,y){return y*.35;},2);P.d(w-16,2,12,h-6,function(x){return x*.4;},2);if(n<9){for(y=3;y<h-6;y+=3)P.r(72,y,1,2,2);}},
  /* a mark: black type on a stamp. Big ones get a notched rim like a postage stamp */
  seal:function(P,id){var w=P.w,h=P.h,z=Math.max(1,Math.floor((w-6)/11)),i;
    if(w<24){step(P,0,0,w,h,2,0);step(P,1,1,w-2,h-2,1,3);P.d(1,h-4,w-2,3,function(x,y){return .2+y*.4;},2);}
    else{P.r(0,0,w,h-1,3);for(i=1;i<w;i+=4){P.r(i,0,2,1,0);P.r(i,h-2,2,1,0);}for(i=1;i<h-1;i+=4){P.r(0,i,1,2,0);P.r(w-1,i,1,2,0);}P.d(1,h-1,w-2,1,.5,2);
      P.r(3,3,w-6,1,2);P.r(3,h-5,w-6,1,2);P.r(3,3,1,h-7,2);P.r(w-4,3,1,h-7,2);P.d(4,h-13,w-8,8,function(x,y){return y*.5;},2);}
    glyph(P,"m_"+id,Math.round((w-11*z)/2),Math.round((h-(w<24?0:1)-11*z)/2),z,0);},
  /* where the words lie: a compositor's shelf. rows = height of one row and the gap, in drawn pixels */
  shelf:function(P,rh,gap){var w=P.w,h=P.h;for(var y=h-2;y>10;y-=+rh+ +gap){P.d(0,y-14,w,14,function(x,q){return q*q*.6;},1);P.r(0,y,w,1,2);P.r(0,y+1,w,1,1);}},
  /* the sum so far is worked out on a slate */
  slate:function(P){var w=P.w,h=P.h;step(P,0,0,w,h,3,1);step(P,1,1,w-2,h-2,3,0);P.d(2,2,w-4,9,function(x,y){return (1-y)*.45;},1);P.d(2,h-8,w-4,6,function(x,y){return y*.3;},1);
    [[3,3],[w-5,3],[3,h-5],[w-5,h-5]].forEach(function(q){P.r(q[0],q[1],2,2,1);});},
  /* a wooden shelf in the type cabinet */
  plank:function(P){var w=P.w,h=P.h;P.r(0,0,w,1,3);P.r(0,1,w,h-3,1);for(var y=3;y<h-3;y+=2)for(var x=(y*37)%19;x<w;x+=23+(y*x)%17)P.r(x,y,5+(x*y)%9,1,0);P.r(0,h-3,w,1,2);P.d(0,h-2,w,2,.5,1);P.r(0,0,1,1,0);P.r(w-1,0,1,1,0);},
  back:function(P){P.d(0,0,P.w,P.h,function(x,y){return y*y*.6;},1);},
  sorts:function(P,n){var w=P.w,h=P.h,i,y;for(i=0;i<n;i++){y=h-4-i*4;P.r(0,y-1,w,5,0);P.r(1,y,w-2,3,i%2?1:2);P.r(1,y,w-2,1,3);P.r(w-2,y+1,1,2,1);}y=h-n*4-13;P.r(0,y,w,14,0);P.r(1,y+1,w-2,12,3);P.d(1,y+9,w-2,4,function(_,q){return .2+q*.5;},2);},
  window:function(P){var w=P.w,h=P.h,k=[6,4,3,2,1,1],i;for(i=0;i<h;i++){var c=k[i]||0;P.r(c,i,w-2*c,1,0);}},
  ear:function(P){var w=P.w,h=P.h;step(P,0,0,w,h,2,1);step(P,1,1,w-2,h-2,2,0);P.d(1,1,w-2,h-2,function(x,y){return .3*x;},1);},
  edge:function(P){var w=P.w,h=P.h;for(var x=0;x<w;x++){var t=x%12;P.r(x,t<6?Math.abs(3-t)>>1:2,1,h,t===5||t===11?0:2);}P.d(0,3,w,h-3,function(x,y){return y;},1);P.r(0,h-2,w,2,0);},
  thumb:function(P,on){var w=P.w,h=P.h;step(P,0,0,w,h,3,on?3:1);step(P,1,1,w-2,h-2,3,0);P.d(2,2,w-4,h-4,function(x,y){return y*(on?.9:.4);},1);if(on)P.r(3,h-3,w-6,2,3);}
};
function step(P,x,y,w,h,n,t){for(var i=0;i<n;i++){var c=n-i;P.r(x+c,y+i,w-2*c,1,t);P.r(x+c,y+h-1-i,w-2*c,1,t);}P.r(x,y+n,w,h-2*n,t);}
var paintC={},paintN=0;
function paint(el){var d=el.getAttribute("data-p");if(!d)return;var w=Math.round(el.offsetWidth/U),h=Math.round(el.offsetHeight/U);if(!w||!h)return;
  var k=palI+d+"|"+w+"|"+h;if(el._pk===k)return;el._pk=k;
  if(!paintC[k]){if(++paintN>900){paintC={};paintN=0;}var a=d.split(":"),P=Px(w,h);try{(PAINT[a[0]]||PAINT.frame)(P,a[1],a[2],a[3]);}catch(e){console.error(e);}paintC[k]=P.url();}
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
function nameTag(f){return f.hard?'<small class="ang">Angry</small>'+esc(String(f.name).toLowerCase()):esc(fname(f));}
/* names are written like sentences, everywhere */
function title(s){s=String(s||"").toLowerCase();return s.charAt(0).toUpperCase()+s.slice(1);}
function bl(s){return title(s);}
/* a blackletter I looks like a J when it stands first, so the imp gets an article */
function fname(f){f=f||{};var n=title(f.name||"It");return f.hard?"Angry "+n.toLowerCase():f.id==="imp"?"The imp":n;} /* .hard only in plain type, see nameTag */
/* a sentence as a person would say it: "Strike them for seven if hurt". The "for" is not a word you own, it says itself */
var AMTS="(one|two|three|four|five|six|seven|eight|nine|my wounds|their armour|my breath)";
function low(ws){var s=(ws||[]).join(" ").toLowerCase().replace(new RegExp(" "+AMTS+" (me|them|both)\\b")," $2 $1").replace(new RegExp(" (me|them|both) "+AMTS+"\\b")," $1 for $2");return s.charAt(0).toUpperCase()+s.slice(1);}
/* storage can be blocked (private windows, sandboxed frames): then the page itself remembers until it closes */
var mem={},stored=true;try{localStorage.setItem("sen_try","1");localStorage.removeItem("sen_try");}catch(e){stored=false;}
function ls(k,v){if(v===undefined){try{var q=localStorage.getItem(k);if(q!==null)return q;}catch(e){}return k in mem?mem[k]:null;}
  if(v===null)delete mem[k];else mem[k]=String(v);try{if(v===null)localStorage.removeItem(k);else localStorage.setItem(k,v);}catch(e){}return null;}
function word(t){return W[t]||{w:t,kind:"amt",letter:String(t||"?").charAt(0),text:"",rarity:1};}
function split(t){var p=String(t).split(" "),l=p[p.length-1];return {pre:p.length>1?p.slice(0,-1).join(" "):"",ini:l.charAt(0),rest:l.slice(1)};}
var KIND={verb:"verb",amt:"number",whom:"target",how:"how",when:"if",and:"and"};
function tile(t,o){o=o||{};var d=word(t),s=split(t),k=d.kind,tag=o.tag||"span";
  var st=o.st==="struck"?"struck:"+Math.round(((k==="how"?(o.s?11:13):k==="when"?(o.s?9:11):k==="and"?8:o.s?4:5)+(s.pre?mw(s.pre,20)+6:0)+(k==="and"?0:Math.max(o.s?20:26,mw(s.ini,o.s?30:40)+(o.s?7:9))+3))/2):o.st;
  return "<"+tag+' class="w '+(o.cls||"")+'" data-k="'+k+'" data-w="'+esc(t)+'"'+(o.id!==undefined?' data-id="'+o.id+'"':"")+(o.a?' data-a="'+o.a+'"':"")+
    ' data-p="'+(o.p||"tile")+":"+k+(st?":"+st:"")+'"'+(tag==="button"?' type="button" aria-label="'+esc(t+", "+KIND[k]+(o.lab?", "+o.lab:""))+'"':"")+">"+
    (s.pre?'<span class="pre">'+esc(s.pre)+"</span>":"")+(k==="and"?'<span class="rest">AND</span>':'<span class="ini">'+esc(s.ini)+'</span><span class="rest">'+esc(s.rest)+"</span>")+
    (o.cnt>1?'<span class="cnt">'+o.cnt+"</span>":"")+(o.st==="stuck"?ic("glue",3):"")+"</"+tag+">";}
function btn(a,t,o){o=o||{};return '<button type="button" class="btn '+(o.c||"")+'" data-a="'+a+'" data-p="'+(/big/.test(o.c||"")?"big":"btn")+(o.off?":off":"")+'"'+(o.off?" disabled":"")+">"+t+"</button>";}
function ibtn(a,i,lab){return '<button type="button" class="ibtn" data-a="'+a+'" aria-label="'+esc(lab)+'">'+ic(i)+"</button>";}
function box(){return {w:app.clientWidth||390,h:app.clientHeight||844};}
/* one drawn pixel (2 css px) is always a whole number of screen pixels: 2.625 dpr gives 5, not 5.25 */
var ZF=1;function snap(){var d=2*(window.devicePixelRatio||1),k=Math.max(1,Math.floor(d+.3)),z;while(k>2&&k>d*.6&&innerHeight*d/k<600)k--;z=k/d;
  if(innerHeight/z<590)z=Math.max(.5,innerHeight/600); /* a low window on a coarse screen: better uneven pixels than no foe */
  app.style.zoom=Math.abs(z-1)<.002?"":z;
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
function stageH(h){h=Math.round(h);if(h!==stH){stH=h;if(ST.ok&&ST.height)ST.height(h);else cvs.style.height=h+"px";}}
function pixel(){var b=box(),p=b.w*b.h>1100000?4:b.w>700?3:2;ST.pixel(p);}
var fTop=0;
/* the creature always stands clear of whatever the interface puts above and below it */
ST.frame(function(w,h){var p=cvs._px||2,H=h*p,W3=w*p,t=fTop=Math.abs(frameO.top-fTop)<3||screen!=="fight"||still?frameO.top:fTop+(frameO.top-fTop)*.3,b=frameO.bot,free=Math.max(80,H-t-b),tall=frameO.tall||2.45,wide=frameO.wide||2.5;
  var wpp=Math.max(tall/free,wide/W3);var spare=free-tall/wpp;return [wpp*H,-(b+spare*(frameO.mid===undefined?0:frameO.mid))*wpp+(frameO.y0||0),-(frameO.x||0)*wpp,0];});
function floorPal(i){i=Math.max(0,Math.min(2,i|0));if(i===palI)return;palI=i;pal=PALS[i];var r=document.documentElement.style;
  pal.forEach(function(c,j){r.setProperty("--c"+j,c);});
  function sw(n,w,f){var P=Px(w,w);f(P);r.setProperty(n,P.url());}
  sw("--d1",2,function(P){P.r(0,0,1,1,1);});sw("--d2",8,function(P){P.d(0,0,8,8,.2,2);});sw("--d3",2,function(P){P.r(0,0,2,2,1);P.r(0,0,1,1,2);P.r(1,1,1,1,2);});
  sw("--d12",2,function(P){P.r(0,0,1,1,1);P.r(1,1,1,1,2);});
  var FD=Px(8,12);FD.d(0,0,8,12,function(x,y){return y*1.05;},0);r.setProperty("--fade",FD.url());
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
var S=null,D=null,screen="",line=[],lastWord="",busy=false,fast=false,learnedBefore=[],sel=-1,picked=-1,queued=[],acting="",relay=false,rowsMax=2,foeSeen="",lastPrev=null;
var SAVE="sen_save";
function save(){if(!S)return;if(S.phase==="won"||S.phase==="lost")ls(SAVE,null);else ls(SAVE,JSON.stringify(S));}
function load(){try{var s=JSON.parse(ls(SAVE)||"null");if(!s||s.v!==2||!CH[s.char]||!s.me||!(s.me.hp>0)||!s.map||!Array.isArray(s.map.rows)||s.map.rows.length!==6)return null;
  if(["map","fight","reward","well","grave","booth"].indexOf(s.phase)<0)return null;
  if(!Array.isArray(s.vocab)||!s.vocab.length||s.vocab.some(function(v){return !W[v.w];}))return null;
  function num(o,l){return l.split(" ").every(function(k){return typeof o[k]==="number"&&isFinite(o[k]);});}
  if(typeof s.map.row!=="number"||!s.fx||!num(s.me,"hp max arm bleed curse")||[0,1,2].indexOf(s.floor)<0)return null;
  if(!Array.isArray(s.marks)||s.marks.some(function(m){return !MK[m];})||!Array.isArray(s.said)||!s.stats||!s.stats.best)return null;
  if(s.phase==="fight"){if(!s.foe||!num(s.foe,"hp max arm bleed curse")||!s.foe.isIt&&!num(s.foe,"rage")||!Array.isArray(s.hand)||s.hand.some(function(h){return !W[h.w];}))return null;if(!E.intent(s))return null;E.preview(s,s.hand.slice(0,2).map(function(h){return h.id;}));E.act(JSON.parse(JSON.stringify(s)),{t:"end"});}
  if(s.phase==="reward"&&(!s.reward||!Array.isArray(s.reward.words)||!Array.isArray(s.reward.marks)))return null;
  return s;}catch(e){return null;}}
function sync(){if(!S)return;D={me:copy(S.me),foe:S.foe?copy(S.foe):D&&D.foe||null};}
function copy(o){var r={},k;for(k in o)r[k]=o[k];return r;}

/* ================= 4 screens ================= */
var FULL={map:1};
function show(name){if(name!==screen)queued=[];screen=name;app.setAttribute("data-screen",name);app.classList.toggle("still",relay);fx.innerHTML="";hint(null);
  var H=box().h;frameO={top:0,bot:0};
  if(name!=="fight"){stageH(H);}
  if(SCREEN[name])SCREEN[name]();
  fitHuge();
  if(name==="won"||name==="lost"||name==="clear"){var q=$(".moment>p",ui);if(q)frameO.bot=Math.max(120,H-rel(q).y-(name==="lost"?0:name==="won"?10:40));}
  paintAll();fillPortraits();gate();}
/* the stage sleeps under anything opaque */
function gate(){if(FULL[screen]||$(".sheet:not(.lo)",over))ST.pause();else ST.resume();}
async function go(name){busy=true;picked=-1;
  try{await wipe(true);queued=[];
    try{show(name);}catch(e){console.error(e);S=null;D=null;line=[];if(resumed)ls(SAVE,null);show("title");} /* never leave the player behind a black wipe */
    resumed=false;await wipe(false);}finally{busy=false;wipeEl.style.display="none";}
  settle(name==="won"||name==="lost"?1300:name==="reward"||name==="clear"?600:300);after();}
var resumed=false;
async function wipe(on){if(still)return;wipeEl.style.display="block";for(var i=0;i<6;i++){wipeEl.style.backgroundImage=wipes[on?i:5-i];await sleep(24);}if(!on)wipeEl.style.display="none";}
function sleep(ms){return new Promise(function(r){setTimeout(r,ms);});}

function seals(cls){return S.marks.map(function(m){return '<span class="mk" data-m="'+m+'" data-p="seal:'+m+'"></span>';}).join("");}
function selfbar(){var n=S.said.length;return '<div class="selfbar"><span class="hp">'+ic("heart")+S.me.hp+"<small>/"+S.me.max+"</small></span>"+
  '<button type="button" data-a="marks" aria-label="Your marks: '+(S.marks.map(function(m){return MK[m].name.toLowerCase();}).join(", ")||"none")+'"'+(S.marks.length>3?' class="pack"':"")+">"+(S.marks.length?seals():'<span class="dim nomk">no marks</span>')+"</button>"+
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
    fitLogo();music("title");if(!relay)setTimeout(function(){if(screen==="title"){ST.speak(1400);snd("voice",3);}},900);},
  choose:function(){floorPal(0);if(!CH[pick])pick="orator";var ids=Object.keys(CH),c=CH[pick],i=ids.indexOf(pick);
    ui.innerHTML='<section class="choose"><div class="hd"><h1><span class="cap bl">Who speaks?</span></h1>'+ibtn("title","close","Back")+"</div>"+
      '<button type="button" class="arr l" data-a="ch:'+ids[(i+3)%4]+'" aria-label="Previous speaker">'+ic("left",3,"x2")+'</button><button type="button" class="arr r" data-a="ch:'+ids[(i+1)%4]+'" aria-label="Next speaker">'+ic("right",3,"x2")+"</button>"+
      '<div class="card"><h2 class="nm">'+esc(bl(c.name))+'</h2><p class="q">\u201C'+esc(c.line)+'\u201D <span class="lf" aria-label="'+c.life+' life">'+ic("heart",2)+c.life+'</span></p><p class="rule" data-p="frame:hot">'+esc(c.rule)+"</p>"+
      '<div class="facts S">'+worked(pick)+"</div>"+
      '<div class="thumbs">'+ids.map(function(k){return '<button type="button" data-a="ch:'+k+'" data-p="thumb'+(k===pick?":on":"")+'" aria-label="'+esc(title(CH[k].name))+'" aria-pressed="'+(k===pick)+'"><canvas data-por="'+k+',38,38"></canvas></button>';}).join("")+"</div>"+
      btn("begin","Speak",{c:"big"})+"</div></section>";
    var y=rel($(".card",ui)).y;$$(".arr",ui).forEach(function(a){a.style.height=y-40+"px";a.style.top="40px";});
    stageH(y+10);frameO={top:58,bot:44};stage("title",pick);},
  map:function(){floorPal(S.floor);var R=E.reachable(S);if(R.indexOf(sel)<0)sel=R[0];drawMap(R);music("map",S.floor);
    var row=S.map.rows[S.map.row+1]||[];row.forEach(function(n,i){if(R.indexOf(i)>=0){if(n.foe){ST.preload(ROOM[S.floor],n.foe);ST.preload(ROOM[S.floor],S.char);}else ST.preload(n.type==="word"?"wordroom":n.type,"");}});
    if(R.some(function(i){return row[i]&&row[i].foe;}))ST.preload(ROOM[S.floor],"");},
  fight:fightScreen,reward:rewardScreen,well:wellScreen,grave:graveScreen,booth:boothScreen,intro:introScreen,clear:clearScreen,won:wonScreen,lost:lostScreen
};
/* the biggest crisp size of the blackletter at which a name still stands on one line */
function fitHuge(){$$(".huge.one",ui).concat($$(".slain b",fx)).forEach(function(e){var z=[120,96,72,60,48,42],i=box().w<700?box().h<720?2:1:0,m=box().w-36;for(;i<z.length;i++){e.style.fontSize=z[i]+"px";e.style.lineHeight=Math.round(z[i]*.86)+"px";if(e.scrollWidth<=m)break;}});}
/* a wider fallback font must not push the name off the screen */
function fitLogo(){var l=$(".logo",ui);if(!l)return;l.style.fontSize="";var w=Math.max(l.offsetWidth,l.scrollWidth),m=box().w-12;if(w>m)l.style.fontSize=Math.floor(parseFloat(getComputedStyle(l).fontSize)*m/w)+"px";}
var pick=ls("sen_char")||"orator";
/* the rule, shown on one real sentence. The engine does the sum, so it cannot drift */
function worked(id){if(id==="drunk")return tile("SIX")+ic("right",2)+tile("NINE");
  try{var s=E.newRun({char:id,seed:1});E.act(s,{t:"enter",node:0});var ws=id==="liar"?["STRIKE","THEM","SIX","IF HURT"]:["STRIKE","THEM","SIX"];s.hand=ws.map(function(w,i){return {id:900+i,w:w};});s.marks=[];
    var p=E.preview(s,[900,901,902,903].slice(0,ws.length)),L=(p.letters||[]).map(function(l){return l.l;});
    return ws.map(function(w){return (word(w).kind==="amt"?'<span class="for">for</span>':"")+tile(w,{cls:L.indexOf(word(w).letter)>=0?"m":""});}).join("")+'<b class="eq">'+p.amount+"</b>";}catch(e){return "";}}

/* ---- the tower ---- */
var ROOMT={word:["Lectern","Four words. Take one."],well:["Well","Drink, or grow."],grave:["Grave","Bury up to two words for good."],booth:["Confession","Unsay up to four things IT has heard."]};
function roomText(n){if(n.type==="it")return ["IT",S.said.length?"It has "+S.said.length+" of your sentences.":"It has heard nothing. It will manage."];
  if(n.type==="fight"||n.type==="hard"){var f=FO[n.foe]||{name:"Something",trick:""};return [fname({name:f.name,id:"",hard:n.type==="hard"}),(n.type==="hard"?"Pays a mark. ":"")+f.trick];}
  return ROOMT[n.type]||["Room",""];}
function drawMap(R){var b=box(),w=b.w>>1,sb=parseInt(getComputedStyle(app).getPropertyValue("--x"),10)||0,m=S.map;
  ui.innerHTML='<section class="map"><div class="scr"><div class="twr"><canvas></canvas><div class="nodes"></div></div></div><header class="hd"><h1>'+bl(FNAME[S.floor])+"</h1>"+ibtn("pause","pause","Pause")+"</header>"+
    '<div class="ft"><div class="room" data-p="card"></div>'+selfbar()+"</div></section>";
  roomCard();var ft=rel($(".ft",ui)),top=rel($(".hd",ui)),av=Math.floor((ft.y-top.y-top.h)/2),y0=1,H=av>=280?av:336,y1=H-2,sc=$(".scr",ui);sc.style.top=top.y+top.h+"px";sc.style.height=av*2+"px";
  var P=Px(w,H),tw=Math.min(w-8,w>350&&av>250?300:236),tx=(w-tw)>>1,base=26,RH=Math.floor((y1-y0-base-6)/6),i,j,x,y;
  /* night outside */
  P.r(0,0,w,H,0);P.d(0,0,w,H,function(a,c){return .02+.16*c;},1);
  for(i=0;i<(w>330?170:40);i++){x=(i*97+(i*i*7)%31)%w;y=(i*53+(i*i*3)%17)%(y1-10);P.r(x,y,1,1,i%3?1:2);if(i%23===5){P.r(x-1,y,3,1,2);P.r(x,y-1,1,3,2);P.r(x,y,1,1,3);}}
  if(w>330){var mx=w-70,my=56,mr=30;for(y=-mr;y<=mr;y++){var q0=Math.round(Math.sqrt(mr*mr-y*y));P.r(mx-q0,my+y,q0*2,1,3);P.d(mx-q0,my+y,q0*2,1,function(a){return a*.8;},2);}[[-10,-8,6],[8,4,8],[-6,14,4]].forEach(function(c){for(var v=-c[2];v<=c[2];v++){var u=Math.round(Math.sqrt(c[2]*c[2]-v*v));P.d(mx+c[0]-u,my+c[1]+v,u*2,1,v<0?1:.75,2);if(v===c[2]-1)P.d(mx+c[0]-u,my+c[1]+v+2,u*2,1,1,3);}});}
  var ty=y0+RH*1-4; /* where the walls begin; IT sits in the turret above them */
  function wall(x,y,w,h){P.r(x-1,y-1,w+2,h+2,0);P.r(x,y,w,h,1);
    for(var r=0;r*7<h;r++){P.r(x,y+r*7,w,1,0);for(var q=(r%2?6:0);q<w;q+=12){P.r(x+q,y+r*7,1,Math.min(7,h-r*7),0);if((q*7+r*5)%11===0)P.d(x+q+1,y+r*7+1,Math.min(11,w-q-1),6,.35,2);}}
    P.d(x,y,9,h,function(a){return (1-a)*.6;},2);P.d(x+w-14,y,14,h,function(a){return a*.95;},0);P.r(x,y,1,h,2);}
  var tur=Math.round(tw*.56),turx=(w-tur)>>1;
  wall(turx,y0+8,tur,RH-8);for(x=0;x<tur-3;x+=10){P.r(turx+x-1,y0+2,8,8,0);P.r(turx+x,y0+3,6,8,1);P.r(turx+x,y0+3,6,1,2);}
  wall(tx,ty+6,tw,y1-ty-10);for(x=0;x<tw-3;x+=12){if(turx-4<tx+x+6&&tx+x<turx+tur+3)continue;P.r(tx+x-1,ty-1,9,8,0);P.r(tx+x,ty,7,8,1);P.r(tx+x,ty,7,1,2);}
  P.r(0,y1-5,w,H-y1+5,0);P.r(0,y1-5,w,1,2);P.d(0,y1-4,w,10,function(a,c){return (1-c)*.8;},1);
  /* geometry of chambers */
  function pos(r,c){var n=m.rows[r].length,cw=r===5?Math.min(84,tur-14):Math.min(w>350?82:60,Math.floor(tw/3)-8),ch=RH-(r===5?12:14);
    var cx=r===5?w/2:tx+Math.round(tw*(n===2?(c?.72:.28):(c+.5)/n)*(1)),by=y1-base-r*RH-(r===5?1:4);return {x:Math.round(cx-cw/2),y:by-ch,w:cw,h:ch,cx:Math.round(cx),by:by};}
  var cur=m.row>=0?pos(m.row,m.col):{cx:w>>1,by:y1-5,y:y1-26,start:true};
  /* ways between rooms */
  function way(a,b2,st){var ya=a.y+3,yb=b2.by+1,mid=Math.round((ya+yb)/2),pts=[[a.cx,ya],[a.cx,mid],[b2.cx,mid],[b2.cx,yb]],k;
    if(a.start){ya=y1-5;pts=[[a.cx,ya],[a.cx,mid=y1-base+9],[b2.cx,mid],[b2.cx,yb]];}
    for(k=0;k<3;k++)P.line(pts[k][0],pts[k][1],pts[k+1][0],pts[k+1][1],7,0);
    return function(){var d=0;for(k=0;k<3;k++){var p=pts[k],q=pts[k+1],n=Math.max(Math.abs(q[0]-p[0]),Math.abs(q[1]-p[1]));
      for(var s=0;s<n;s++,d++){var X=p[0]+(q[0]-p[0])*s/n,Y=p[1]+(q[1]-p[1])*s/n;if(st===2){P.r(X-1,Y-1,3,3,d%6<4?3:0);}else if(st===1){P.r(X-1,Y-1,2,2,2);}else if(d%5<2)P.r(X-1,Y-1,2,2,2);}}};}
  if(R)(m.rows[m.row+1]||[]).forEach(function(n,c){if(R.indexOf(c)>=0)halo(P,pos(m.row+1,c),c===sel,tx+1,tx+tw);});
  var later=[];
  for(i=0;i<5;i++)for(j=0;j<m.rows[i].length;j++)m.rows[i][j].links.forEach(function(l){var st=i===m.row&&j===m.col?2:m.rows[i][j].done&&m.rows[i+1][l].done?1:0;later.push([st,way(pos(i,j),pos(i+1,l),st)]);});
  if(m.row<0)m.rows[0].forEach(function(_,l){later.push([2,way(cur,pos(0,l),2)]);});
  later.sort(function(a,c){return a[0]-c[0];}).forEach(function(f){f[1]();});
  var html="",near=function(r){return r===m.row+1?0:r===m.row?1:r===5?2:3;}; /* pictures come one by one: the rooms you can enter first, then IT */
  [0,1,2,3,4,5].sort(function(a,c){return near(a)-near(c)||a-c;}).forEach(function(r){m.rows[r].forEach(function(n,c){var p=pos(r,c),on=r===m.row+1&&R.indexOf(c)>=0,me=r===m.row&&c===m.col,gone=r<=m.row&&!me,pk=on&&c===sel;chamber(P,p,n,on,me,gone,pk,r);
    if(on||n.type==="it"||!gone)html+='<button type="button" data-a="node:'+r+":"+c+'" aria-label="'+esc(roomText(n)[0]+(on?"":", not yet reachable"))+'" style="left:'+(p.x*2-4)+"px;top:"+(p.y*2-6)+"px;width:"+(p.w*2+8)+"px;height:"+(p.h*2+10)+'px"></button>';
    if(pk)html+='<i class="cur" style="left:'+(p.cx*2-11)+"px;top:"+(p.y*2-26)+'px;background-image:'+icUrl("down",3,0)+'"></i>';});});
  if(cur.start){hero(P,w>>1,y1-5,28);}
  var cv=$("canvas",ui);cv.width=w;cv.height=H;cv.style.width=w*2+"px";cv.style.height=H*2+"px";var g=cv.getContext("2d");
  P.c._live=true;function flush(){if(cv.isConnected)g.drawImage(P.c,0,0);}P.flush=flush;flush();mapP=P;
  $(".nodes",ui).innerHTML=html;$(".twr",ui).style.height=H*2+"px";var ny=pos(Math.min(5,m.row+1),0);sc.scrollTop=Math.max(0,(ny.y+ny.h/2)*2-av*1.25);}
var mapP=null;
/* where to look a creature in the face: height of the picture in the world, its lower edge, sideways */
var FACE={slime:[1.75,.62,-.05],bats:[1.4,1.02,-.34],imp:[1.55,.78,-.12],boulder:[1.7,.78,0],watcher:[1.6,.8,0],hound:[1.6,.8,.32],censor:[1.5,.86,-.05],clerk:[1.5,.8,0],parrot:[1.5,.9,.05],it1:[2.1,.4,0],it2:[2.1,.45,0],it3:[2.4,.1,0],orator:[1.5,.95,0],liar:[1.5,.95,.12],drunk:[1.6,.95,0],mute:[1.5,.95,0]};
function face(id,w,h,p,grow,cb){var f=FACE[id]||[2.5,-.02,0],k=Math.max(1,34/h*.72);portrait(id,w,h,{palette:p,frame:[f[0]*k,f[1]-(k-1)*.3,f[2],0],grow:grow||0},cb);}
function hero(P,cx,by,s){portrait(S.char,s,s,{frame:[2.5,-.02,0,0]},function(c){if(c){P.g.drawImage(c,Math.round(cx-s/2),by-s);if(P.flush)P.flush();}else{P.r(cx-4,by-14,8,14,3);if(P.flush)P.flush();}});}
var ARCH=[8,6,5,4,3,2,2,1,1,0];
/* lamplight on the wall around a door you can walk through now */
function halo(P,p,pk,l,r){var R=pk?24:17,x0=p.x-R,y0=p.y-R,w=p.w+2*R,h=p.h+R+6;P.d(x0,y0,w,h,function(a,b,i,j){var X=x0+i,Y=y0+j,cx=Math.max(p.x+10-X,X-p.x-p.w+10,0),cy=Math.max(p.y+10-Y,0),d=Math.sqrt(cx*cx+cy*cy)-10;if(X<l||X>=r)return 0;if(X>=p.x&&X<p.x+p.w)d=Math.min(d,Math.max(p.y-Y,Y-p.by));else d=Math.max(d,p.x-X,X-p.x-p.w);return d>R?0:Math.pow(1-d/R,.8)*(pk?1:.7);},2);}
function chamber(P,p,n,on,me,gone,pk,r){var x=p.x,y=p.y,w=p.w,h=p.h,i,fr=on||me?3:gone?1:2;
  function arch(x,y,w,h,t){for(var i=0;i<10;i++)P.r(x+ARCH[i],y+i,w-2*ARCH[i],1,t);P.r(x,y+10,w,h-10,t);}
  function inside(f){P.g.save();P.g.beginPath();for(var i=0;i<10;i++)P.g.rect(x+ARCH[i],y+i,w-2*ARCH[i],1);P.g.rect(x,y+10,w,h-10);P.g.clip();f();P.g.restore();}
  if(pk){arch(x-5,y-5,w+10,h+8,0);arch(x-4,y-4,w+8,h+7,3);}
  arch(x-3,y-3,w+6,h+5,0);arch(x-2,y-2,w+4,h+3,fr);arch(x-1,y-1,w+2,h+1,0);arch(x,y,w,h,0);
  /* a lit room has a lamp in it, a far one only its shapes, one you have left is dark */
  if(on)inside(function(){P.d(x,y,w,h,function(a,b){var u=a-.5,v=b-.42;return (pk?.95:.55)-(u*u+v*v)*(pk?1.5:1.1);},2);if(pk)P.d(x,y,w,h,function(a,b){var u=a-.5,v=b-.42;return .42-(u*u+v*v)*2.4;},3);});
  else if(!gone)P.d(x+1,y+h/2,w-2,h/2,function(a,b){return b*.5;},1);
  P.r(x-2,p.by,w+4,2,fr);P.r(x-2,p.by+2,w+4,1,0);if(pk)P.r(x-4,p.by+2,w+8,2,3);
  var A=on?3:gone?1:2,B=on?2:1,cx=p.cx,by=p.by;
  if(me){inside(function(){P.d(x,y,w,h,function(a,b){return .2+b*.6;},1);});face(S.char,w,h,pal,0,function(c){inside(function(){if(c)P.g.drawImage(c,x,y);else P.r(cx-4,by-14,8,14,3);});if(P.flush)P.flush();});return;}
  if(gone&&n.done){if(n.type==="fight"||n.type==="hard"){P.r(cx-6,by-3,12,2,2);P.r(cx-8,by-4,3,2,2);P.r(cx+5,by-4,3,2,2);P.r(cx-3,by-7,6,4,2);P.r(cx-2,by-6,1,2,0);P.r(cx+1,by-6,1,2,0);return;}}
  else if(gone){ /* boarded up: you went another way */
    inside(function(){[[.1,.24,.96,.4],[.02,.66,.92,.56],[.08,.98,.98,.84]].forEach(function(q){for(i=0;i<w;i++){var f=i/w;if(f<q[0]-.06||f>q[2]+.06)continue;var Y=Math.round(y+h*(q[1]+(q[3]-q[1])*f));P.r(x+i,Y-5,1,10,0);P.r(x+i,Y-4,1,8,1);P.r(x+i,Y-4,1,1,2);if((i+Y)%9<4)P.r(x+i,Y-(i%2),1,1,0);}
      [q[0]+.05,q[2]-.05].forEach(function(f){P.r(x+Math.round(w*f),Math.round(y+h*(q[1]+(q[3]-q[1])*f))-1,2,2,2);});});});return;}
  if(n.type==="fight"||n.type==="hard"||n.type==="it"){
    /* until its picture is ready there are only two eyes in the dark */
    var bg=document.createElement("canvas"),ey=by-Math.round(h*.5);bg.width=w;bg.height=h;bg.getContext("2d").drawImage(P.c,x,y,w,h,0,0,w,h);
    [cx-8,cx+3].forEach(function(q,i){P.r(q-1,ey-1,7,5,0);P.r(q,ey,5,3,A);P.r(q+(i?0:4),ey,1,1,0);P.r(q+2,ey+1,1,2,0);});
    face(n.foe,w,h,on?pal:[pal[0],pal[1],pal[1],pal[2]],n.type==="it"?Math.min(1,S.said.length/12):n.type==="hard"?1:0,function(c){inside(function(){P.g.drawImage(bg,x,y);
      if(c){if(on){/* a dark edge, so the face stands off the lamplight */var k=ink(c);[[-1,0],[1,0],[0,-1],[0,1]].forEach(function(q){P.g.drawImage(k,x+q[0],y+q[1]);});}P.g.drawImage(c,x,y);}
      else{P.r(cx-8,by-16,16,16,B);P.r(cx-5,by-11,3,3,0);P.r(cx+2,by-11,3,3,0);}});
      if(n.type==="hard")[x+3,x+w-8].forEach(function(q){P.r(q-1,by-13,7,13,0);P.r(q+1,by-6,3,6,B);P.r(q,by-7,5,1,A);P.r(q+1,by-11,3,4,A);P.r(q+2,by-13,1,2,A);});
      if(P.flush)P.flush();});}
  else{if(on)inside(function(){thing({r:function(x,y,w,h){P.r(x-1,y-1,w+2,h+2,0);},d:noop},n.type,cx,by,A,B);});inside(function(){thing(P,n.type,cx,by,A,B);});}
}
/* the outline of a cut-out picture, in the darkest tone */
function ink(c){var k=document.createElement("canvas");k.width=c.width;k.height=c.height;var g=k.getContext("2d");g.drawImage(c,0,0);g.globalCompositeOperation="source-in";g.fillStyle=pal[0];g.fillRect(0,0,k.width,k.height);return k;}
/* what stands in the rooms without a foe */
function thing(P,t,cx,by,A,B){var i;
  if(t==="well"){P.r(cx-11,by-10,22,10,B);P.r(cx-12,by-11,24,3,A);P.r(cx-9,by-10,18,1,0);for(i=0;i<3;i++)P.r(cx-10+i*7+(i%2),by-6,6,1,0);P.r(cx-11,by-26,2,16,A);P.r(cx+9,by-26,2,16,A);for(i=0;i<6;i++)P.r(cx-14+i*2,by-26-i,28-i*4,1,A);P.r(cx,by-25,1,10,B);P.r(cx-2,by-17,5,4,A);}
  else if(t==="grave"){P.r(cx-8,by-20,16,20,A);P.r(cx-7,by-22,14,2,A);P.r(cx-5,by-23,10,1,A);P.d(cx+2,by-20,6,20,.5,B);P.r(cx-1,by-18,2,8,0);P.r(cx-3,by-16,6,2,0);P.r(cx-4,by-7,8,1,0);P.d(cx-15,by-3,30,3,.7,B);P.r(cx-14,by-2,28,2,B);}
  else if(t==="booth"){P.r(cx-13,by-24,26,24,B);P.r(cx-14,by-26,28,3,A);P.r(cx-11,by-21,10,21,0);P.d(cx-11,by-21,10,15,function(a){return Math.floor(a*5)%2?.9:.3;},A);P.r(cx+2,by-20,9,11,0);for(i=0;i<3;i++){P.r(cx+3+i*3,by-20,1,11,A);P.r(cx+2,by-18+i*4,9,1,A);}P.r(cx-1,by-30,2,5,A);P.r(cx-2,by-29,4,1,A);}
  else if(t==="word"){P.r(cx-2,by-12,4,12,B);P.r(cx-7,by-2,14,2,B);P.r(cx-12,by-17,24,3,B);P.r(cx-12,by-25,11,9,A);P.r(cx+1,by-25,11,9,A);P.r(cx-1,by-24,2,9,B);for(i=0;i<3;i++){P.r(cx-10,by-23+i*2,7,1,0);P.r(cx+3,by-23+i*2,6+(i%2),1,0);}P.r(cx-1,by-31,3,4,A);P.r(cx-3,by-30,7,1,A);}
}
function roomCard(){var n=(S.map.rows[S.map.row+1]||[])[sel],c=$(".room",ui);if(!n||!c)return;var t=roomText(n);
  var hard=n.type==="hard",win=!short();
  c.innerHTML=(win?'<span class="win" data-p="window"><canvas width="36" height="38"></canvas>'+(hard?'<span class="stamp">+ mark</span>':"")+"</span>":"")+'<div class="t"><h2>'+esc(t[0])+"</h2><p>"+esc(win?t[1].replace("Pays a mark. ",""):t[1])+"</p></div>"+btn("enter","Enter");paintAll(c);
  if(!win)return;var cv=$(".win canvas",c),g=cv.getContext("2d");
  function put(k){if(k&&cv.isConnected)g.drawImage(k,0,0);}
  if(n.foe)face(n.foe,36,38,pal,n.type==="it"?Math.min(1,S.said.length/12):hard?1:0,put);else{var P=Px(36,38);P.d(0,0,36,38,function(a,b){return b*.8;},1);thing(P,n.type,18,35,3,2);P.r(0,35,36,1,2);put(P.c);}}

/* ---- rooms with a choice ---- */
function place(room,cre,o){o=o||{};floorPal(S.floor);
  ui.innerHTML='<section class="place '+(o.c||"")+'"><div class="top">'+(o.bar?"":ibtn("vocab","book","Your vocabulary"))+ibtn("pause","pause","Pause")+'</div><div class="panel"><div class="edge" data-p="edge"></div>'+o.html+"</div></section>";
  var op=$(".opts",ui);if(op)op.classList.toggle("ov",op.scrollHeight>op.clientHeight+3);
  var y=rel($(".panel",ui)).y;stageH(Math.max(180,y+8));frameO={top:o.top||20,bot:24,tall:o.tall||2.45,wide:o.tall?2.1:2.5,y0:o.y0||0};stage(room,cre||"",o.grow);}
function rewardScreen(){floorPal(S.floor);var r=S.reward,wordsUp=r.words.length>0,f=r.from,word1=f==="word",foe=S.lastFoe||{},h="";
  var head=word1?["Lectern","Somebody left words here. Take one."]:f==="it"?[title(foe.name)+" is silent","Take what it leaves."]:[fname({id:foe.id,name:foe.name})+(foe.id==="bats"?" stop":" stops"),"Take one word. The rest are lost."];
  if(wordsUp)h+=r.words.map(function(w,i){var d=word(w);return '<button type="button" class="opt scrap" data-p="scrap:'+i+'" data-a="take:'+i+'"><span class="side">'+tile(w,{cls:split(w).pre?"S":""})+'</span><span class="tx">'+esc(d.text)+"</span></button>";}).join("");
  else h+=r.marks.map(function(m,i){var d=MK[m];return '<button type="button" class="opt" data-p="frame:hot" data-a="mark:'+i+'"><span class="side"><span class="mk big" data-p="seal:'+m+'"></span></span><span class="tx"><h3>'+esc(title(d.name))+"</h3>"+esc(d.text)+"</span></button>";}).join("");
  place(word1?"wordroom":ROOM[S.floor],word1?"":S.char,{y0:word1?0:.32,tall:word1?2.8:2.12,top:word1?6:20,html:'<h1>'+esc(head[0])+'</h1><p class="lead">'+esc(!wordsUp?"Now a mark. It changes how you say everything.":r.marks.length?"Take a word. A mark comes after.":head[1])+'</p><div class="opts">'+h+'</div><div class="foot">'+btn(wordsUp&&r.marks.length?"skipw":"skip","No, thank you")+"</div>"+selfbar(),bar:1,c:"rew"});
  music(word1?"room":"map",S.floor);if(!word1&&!relay)ST.speak(700);}
function wellScreen(){floorPal(S.floor);var n=Math.min(S.me.max-S.me.hp,Math.ceil(S.me.max*((E.TUNE&&E.TUNE.heal.well)||.35))),g=(E.TUNE&&E.TUNE.grow)||4;
  place("well","",{html:'<h1>The well</h1><p class="lead">It answers in your voice. You have '+S.me.hp+" of "+S.me.max+' life.</p><div class="opts">'+
    '<button type="button" class="opt" data-p="frame" data-a="heal"><span class="side gl">+'+n+'</span><span class="tx"><h3>Drink</h3>'+(n?"Life back, now.":"You are not thirsty.")+"</span></button>"+
    '<button type="button" class="opt" data-p="frame" data-a="grow"><span class="side gl">'+'+'+g+'</span><span class="tx"><h3>Grow a tooth</h3>Your life can reach '+(S.me.max+g)+". For good.</span></button></div>"+'<div class="foot">'+btn("leave","Walk on")+"</div>"});music("room",S.floor);}
function graveScreen(){floorPal(S.floor);var v=sorted(S.vocab);
  place("grave","",{html:"<h1>The grave</h1>"+'<p class="lead">'+(S.left>0?"Bury a word and never say it again. "+S.left+" left.":"That is enough digging.")+'</p><div class="opts"><div class="wgrid S">'+
    v.map(function(x){var ok=E.canAct(S,{t:"bury",id:x.id});return tile(x.w,{tag:"button",id:x.id,a:ok?"bury:"+x.id:"nob",cls:graveSel===x.id?"on m":"",p:ok?"tile":"sock"}).replace("sock:","tile:").replace('class="w ','class="w '+(ok?"":"dimt "));}).join("")+"</div></div>"+
    '<div class="foot">'+(graveSel&&S.left>0?btn("dig","Bury "+esc(title(wOf(graveSel))),{c:""}):"")+btn("leave",S.left>0?"Leave":"Walk on")+"</div>"});music("room",S.floor);}
var graveSel=0;function wOf(id){var h=S.vocab.concat(S.hand||[]).filter(function(x){return x.id===id;})[0];return h?h.w:"";}
var ORD={verb:0,and:1,amt:2,whom:3,how:4,when:5};
function sorted(a){return a.slice().sort(function(x,y){var p=word(x.w),q=word(y.w);return ORD[p.kind]-ORD[q.kind]||(p.kind==="amt"?numOf(x.w)-numOf(y.w):x.w<y.w?-1:x.w>y.w?1:0);});}
function numOf(w){var i=(E.KINDS&&E.KINDS.amt||[]).indexOf(w);return i<0?99:i;}
function backText(ws){try{return E.back?E.back(S,ws):{text:"",threat:0};}catch(e){return {text:"",threat:0};}}
function boothScreen(){floorPal(S.floor);place("booth","",{html:'<h1>Confession</h1><p class="lead">'+(!S.said.length?"You have said nothing. Admirable.":S.left>0?"Unsay it, and IT never heard it. "+S.left+" left.":"You are forgiven. Mostly.")+'</p><div class="opts">'+
    S.said.map(function(x,i){var b=backText(x.words);return '<button type="button" class="opt scrap sent" data-p="scrap:'+(9+i%5)+'" '+(S.left>0?'data-a="unsay:'+i+'"':"disabled")+'><span class="tx"><h3>'+esc(low(x.words))+'</h3><span class="dim">'+esc(b.text)+(b.threat<0?" Let it.":"")+"</span></span>"+ic("close",S.left>0?0:2)+"</button>";}).join("")+"</div>"+
    '<div class="foot">'+btn("leave",S.left>0&&S.said.length?"Leave":"Walk on")+"</div>"});music("room",S.floor);}

/* ---- big moments ---- */
function introScreen(){floorPal(S.floor);var f=S.foe,said=learnedBefore.length?learnedBefore:f.deck?f.deck.map(function(w){return {words:w};}):[],b=box();
  frameO={top:56,bot:short()?210:236,tall:2.45,wide:2.5,mid:.3};stKey="";
  ui.innerHTML='<section class="moment"><div class="rise"></div><p class="note" style="top:calc(var(--st) + 24px)"><span class="cap">'+(learnedBefore.length?"Everything you said here":"You said almost nothing. IT made do.")+'</span></p><p class="tally" aria-hidden="true"></p></section>';
  stage(ROOM[S.floor],"");music("none");}
async function intro(){busy=true;fast=false;
  var r=$(".rise",ui),f=S.foe,b=box(),l=(learnedBefore.length?learnedBefore:f.deck.map(function(w){return {words:w};})).slice(-14),cy=Math.round(b.h*.46),cnt=$(".tally",ui),i;
  /* every sentence of the floor comes out of the dark and is counted */
  if(!still)for(i=0;i<l.length&&!fast;i++){var s=document.createElement("span");s.setAttribute("data-p","slip");s.textContent=low(l[i].words);
    var side=i%2?1:-1,y=[.86,.7,.94,.78][i%4]*b.h;s.style.top=y+"px";s.style.setProperty("--dy",(cy-y)+"px");r.appendChild(s);s.style.setProperty("--dx",side*Math.max(0,Math.min(b.w*(.14+.09*(i%3)),b.w/2-8-s.offsetWidth/2))+"px");paintAll(r);snd("learn");if(cnt){cnt.textContent=i+1;cnt.classList.remove("tick");void cnt.offsetWidth;cnt.classList.add("tick");}
    if(i>2)ST.shake(.15+i*.05);await wait(Math.max(110,1900/l.length*(1.25-.5*i/l.length)));}
  await wait(620);if(cnt)cnt.textContent=l.length;
  /* the lights go out */
  try{if(!still&&!fast&&ST.ok){snd("steal");$$(".note,.tally",ui).forEach(function(q){q.remove();});r.innerHTML="";ST.palette([pal[0],pal[0],pal[0],pal[1]]);await wait(520);}
    stKey="";stage(ROOM[S.floor],f.id,Math.min(1,learnedBefore.length/12));snd("rise");
    if(!still&&!fast&&ST.ok){await wait(260);for(i=0;i<2&&!fast;i++){ST.palette([pal[3],pal[2],pal[1],pal[0]]);shake(i+2);await wait(60);ST.palette(i<1?[pal[0],pal[0],pal[1],pal[2]]:pal);await wait(90);}}
  }finally{ST.palette(pal);}
  star(b.w/2,cy,Math.min(b.w,700)*.62,200);ST.shake(1);
  await wait(ST.ok?650:200);
  var sec=$(".moment",ui);if(!sec){busy=false;return;}
  var all=f.deck?f.deck.length:l.length,mine=learnedBefore.length+(S.floor===2&&S.past?S.past.length:0),nm=bl(f.name);
  sec.innerHTML='<div class="grow"></div><h1 class="huge one name" aria-label="'+esc(nm)+'">'+nm.split("").map(function(c,j){return c===" "?" ":'<span aria-hidden="true" style="animation-delay:'+j*55+'ms">'+esc(c)+"</span>";}).join("")+'</h1><p class="quote"><span class="cap">'+esc((FO[f.id]||{}).hello||"It knows you.")+'</span></p><p style="margin:12px 0 14px"><span class="cap dim">Made of '+all+" sentences. "+(!mine?"":mine>=all?"All of them yours.":mine===1?"One of them yours.":mine*2>all?"Most of them yours.":mine+" of them yours.")+"</span></p>"+btn("face","Talk back",{c:"big"});
  fitHuge();paintAll(sec);snd("slam");ST.speak(1300);shake(2);fast=false;busy=false;settle(500);}
function clearScreen(){floorPal(S.floor);frameO={top:20,bot:330,tall:2.45,wide:2.6,mid:.3};stage(ROOM[S.floor],S.char);
  ui.innerHTML='<section class="moment"><div class="grow"></div><p><span class="cap">Floor '+(S.floor+1)+' of 3</span></p><h1 class="huge one in">'+bl(FNAME[S.floor])+'</h1><p class="quote"><span class="cap">'+["","It is quiet up here. It has never heard you.","Last floor. The best of what you said is waiting."][S.floor]+'</span></p><ul class="stats" data-p="frame"><li>Life<b>'+S.me.hp+" / "+S.me.max+"</b></li><li>Words you own<b>"+S.vocab.length+"</b></li><li>What IT knows<b>"+(S.past&&S.past.length?S.past.length+" old favourite"+(S.past.length===1?"":"s"):"nothing, yet")+"</b></li></ul>"+btn("climb","Climb",{c:"big"})+"</section>";music("map",S.floor);}
function runStats(){var t=S.stats;return '<ul class="stats" data-p="frame"><li>Floor<b>'+(S.floor+1)+" of 3</b></li>"+(short()?"":"<li>Rooms<b>"+t.rooms+"</b></li>")+"<li>Sentences said<b>"+t.said+"</b></li>"+(t.best&&t.best.text?'<li class="best"><span class="dim">Best sentence</span><br>\u201C'+esc(low([t.best.text]))+'.\u201D <span style="font-size:30px">'+t.best.amount+"</span></li>":"")+"</ul>";}
var DEAD=["You had a way with words. It has it now.","Last words are only words. I collect them.","I would say something kind. You used up the words.","It was a short sentence. They usually are."];
function lostScreen(){floorPal(S.floor);frameO={top:14,bot:540,tall:2.08,wide:1.9,y0:.08,mid:0};stKey="";stage("title","skull");var f=S.lastFoe||{},n=(S.stats.turns+S.stats.said)%DEAD.length;
  ui.innerHTML='<section class="moment end"><div class="grow"></div><p class="quote" style="margin-bottom:10px"><span class="cap">'+DEAD[n]+'</span></p><h1 class="huge in">Silenced</h1><p style="margin-top:8px"><span class="cap dim">by '+esc((/^IT|^THE/.test(f.name||"")?"":"the ")+title(f.name||"something").toLowerCase())+(f.hp?", who had "+f.hp+" life left":"")+"</span></p>"+runStats()+btn("again","Speak again",{c:"big"})+'<div style="height:8px"></div>'+btn("title","Say nothing")+"</section>";
  music("lost");if(relay)return;snd("lose");setTimeout(function(){if(screen==="lost")ST.speak(1800);},600);}
function wonScreen(){floorPal(2);frameO={top:20,bot:430,tall:1.8,wide:2.1,y0:.6,mid:0};stKey="";stage("title",S.char);
  ui.innerHTML='<section class="moment end"><div class="grow"></div><p class="quote" style="margin-bottom:10px"><span class="cap">'+esc((FO.it3||{}).bye||"Nobody left to repeat you.")+'</span></p><h1 class="huge one in">The last word</h1><p style="margin-top:8px"><span class="cap dim">'+esc(title(CH[S.char].name))+" walked out, talking.</span></p>"+runStats()+btn("again","Speak again",{c:"big"})+'<div style="height:8px"></div>'+btn("title","Leave it there")+"</section>";
  music("won");if(!relay)snd("win");}

/* ================= 5 fight ================= */
var VI={STRIKE:"sword",SHIELD:"shield",BLEED:"blood",MEND:"heart",DRAIN:"blood",CURSE:"curse"},EI={dmg:"sword",blocked:"shield",arm:"shield",bleed:"blood",heal:"heart",curse:"curse"};
function fightScreen(){floorPal(S.floor);var f=S.foe;if(!D||!D.foe||D.foe.id!==f.id)sync();
  ui.innerHTML='<section class="fight"><canvas class="teeth up"></canvas>'+
   '<div class="nmrow"><button type="button" class="nm cap" data-a="ex:foe" aria-label="'+esc(fname(f)+", "+f.trick)+'">'+nameTag(f)+'</button><span class="hpn cap"></span>'+ibtn("pause","pause","Pause").replace("ibtn","ibtn cap")+"</div>"+
   '<div class="sub"></div><div class="stat foestat"></div>'+
   '<div class="mid"><button type="button" class="mks" data-a="marks" aria-label="Your marks"></button><div class="stat mestat"></div></div><canvas class="teeth low"></canvas>'+
   '<div class="panel"><div class="bar"></div><div class="mouth" data-p="paper"><div class="line"></div></div><div class="read" data-p="slate"></div><div class="hand"></div><div class="acts"></div></div></section>';
  rowsMax=box().w>=700?1:2;drawFight();music(f.isIt?"it":"fight",S.floor);
  if(f.isIt)stage(ROOM[S.floor],f.id,Math.min(1,(S.said||[]).length/12));else stage(ROOM[S.floor],f.id,f.hard?1:0);
  ST.preload(ROOM[S.floor],S.char);if(f.isIt&&S.floor<2)ST.preload(ROOM[S.floor+1],S.char);if(f.isIt&&S.floor===2)ST.preload("title",S.char);ST.preload("title","skull"); /* what can come next is ready before it is needed */
  if(foeSeen!==f.id+S.map.row+S.floor&&!f.isIt&&FO[f.id]&&FO[f.id].hello){foeSeen=f.id+S.map.row+S.floor;note(FO[f.id].hello,1900);}}
function drawFight(){line=line.filter(function(id){return S.hand.some(function(h){return h.id===id&&!h.stuck&&!h.struck;});});
  drawHand();drawLine();drawBar();drawActs();drawFoe();paintAll();layout();drawFoe();drawTeeth();paintAll();thread();}
function layout(){var b=box(),p=rel($(".panel",ui)),low2=$(".teeth.low",ui),mid=$(".mid",ui);low2.style.top=p.y-34+"px";mid.style.top=p.y-34-46+"px";mid.style.height="44px";
  stageH(p.y);fitName();
  /* short phones: the foe stands to one side and what it will do hangs on the other. Low wide windows do the same with IT */
  var it=S.foe&&S.foe.isIt,nm=$(".nmrow",ui),sub=$(".sub",ui),fi=$(".fight",ui),side=sideways(),wd=it&&b.w>=1000&&b.h<900,n=rel(nm),y=n.y+n.h,fs=$(".foestat",ui);
  fi.classList.toggle("side",side);fi.classList.toggle("vast",!!wd);
  var top=side?y+2:wd?64:it?rel(sub).y+rel(sub).h-20:y+6+($(".trick .cap",ui)?30:0)+($(".trick br",ui)?16:0)+(fs&&fs.firstChild?30:0);
  frameO={top:Math.max(60,top),bot:30,tall:2.4,wide:side&&it?3.4:2.45,x:side?b.w*(it?.31:-.2):wd?b.w*.2:it||b.w>=700?0:(LEAN[S.foe.id]||0)*(S.foe.hard&&S.foe.id==="hound"?.55:1)};}
/* on a phone everyone leans a little out of the way of the sign at the upper right */
var LEAN={slime:-14,bats:0,imp:-16,boulder:-12,watcher:-28,hound:-38,censor:-10,clerk:-8,parrot:-38};
/* the whole name, whatever it takes: first the maximum life goes, then the size */
function fitName(){var r=$(".nmrow",ui),n=$(".nm",ui);if(!r||!n)return;r.classList.remove("t1","t2");["t1","t2"].forEach(function(c){if(r.scrollWidth>r.clientWidth+1||n.scrollWidth>n.clientWidth+1)r.classList.add(c);});}
function short(){return box().h<720;}
function sideways(){return short()&&box().w<700;}
function handWords(){return S.hand;}
/* how many rows a set of widths needs */
function packs(ws,wd,g){var r=1,x=0;ws.forEach(function(w){if(x&&x+g+w>wd){r++;x=w;}else x+=(x?g:0)+w;});return r;}
var mz=document.createElement("canvas").getContext("2d"),mzC={};
function mw(t,s){var k=s+t;if(!mzC[k]){mz.font=s+"px "+getComputedStyle(document.body).fontFamily;mzC[k]=mz.measureText(t).width;}return mzC[k];}
function tileW(t,S2){var d=word(t),s=split(t),k=d.kind,big=S2?30:40,re=S2?20:30,pad=k==="whom"?(S2?18:22):k==="how"?(S2?26:31):k==="when"?(S2?19:24):k==="and"?(S2?22:26):(S2?11:14);
  if(k==="and")return mw("AND",re)+pad;return (s.pre?mw(s.pre,20)+(S2?5:6):0)+Math.max(S2?20:26,mw(s.ini,big)+(S2?7:9))+(k==="when"?5:S2?2:3)+mw(s.rest,re)+pad;}
function drawHand(){var el=$(".hand",ui);if(!el)return;var b=box(),wide=b.w>=700,wd=Math.min(b.w,860)-12,g=wide?8:5,hs=handWords();
  var small=short()&&!wide,maxR=2,ws=function(s){return hs.map(function(h){return tileW(h.w,s);});};
  if(!small&&packs(ws(false),wd,g)>maxR)small=true;
  var need=Math.min(3,packs(ws(small),wd,g));rowsMax=Math.max(rowsMax,need,wide?1:2);
  if(wide&&rowsMax<2)rowsMax=1;
  var rh=wide||!short()?50:44;el.className="hand"+(small?" S":"");el.setAttribute("data-p","shelf:"+rh/2+":"+(wide?4:2));el.style.height=4+rowsMax*rh+(rowsMax-1)*(wide?8:4)+"px";
  var letters={};line.forEach(function(id){var h=byId(id);if(h&&word(h.w).kind!=="and")letters[word(h.w).letter]=1;});
  el.innerHTML=hs.map(function(h,i){var on=line.indexOf(h.id)>=0,st=h.stuck?"stuck":h.struck?"struck":"",k=word(h.w).kind;
    return tile(h.w,{tag:"button",id:h.id,a:"w:"+h.id,p:on?"sock":"tile",st:on?"":st,s:small,lab:st==="stuck"?"stuck this turn":st==="struck"?"blacked out":on?"placed":"key "+(i+1),
      cls:(on?"sock ":"")+st+(!on&&!st&&k!=="and"&&letters[word(h.w).letter]?" rime":"")});}).join("");}
function byId(id){for(var i=0;i<S.hand.length;i++)if(S.hand[i].id===id)return S.hand[i];return null;}
function kindOf(id){var h=byId(id);return h?word(h.w).kind:"";}
function ordered(){var by={how:[],verb:[],and:[],amt:[],whom:[],when:[]};line.forEach(function(id){var k=kindOf(id);if(by[k])by[k].push(id);});return by;}
function drawLine(){var el=$(".line",ui);if(!el)return;var by=ordered(),p=S.phase==="fight"?E.preview(S,line):null,L={};lastPrev=p;(p&&p.letters||[]).forEach(function(l){L[l.l]=l.k;});
  var cells=[];function t(id){var h=byId(id);cells.push({w:h.w,h:tile(h.w,{tag:"button",id:id,a:"w:"+id,lab:"tap to take back",cls:(L[word(h.w).letter]&&word(h.w).kind!=="and"?"m":"")})});}
  function s(k,l){cells.push({slot:1,h:'<span class="slot" data-k="'+k+'" data-p="slot:'+k+'">'+l+"</span>"});}
  by.how.forEach(t);if(by.verb[0])t(by.verb[0]);else s("verb","verb");
  if(by.and.length){t(by.and[0]);if(by.verb[1])t(by.verb[1]);else s("verb","verb");}
  if(by.whom[0])t(by.whom[0]);else s("whom","whom");cells.push({slot:1,wd:18,h:'<span class="for">for</span>'});if(by.amt[0])t(by.amt[0]);else s("amt","how much");by.when.forEach(t);
  var wd=Math.min(box().w-12,848),g=5;function sum(sm){return cells.map(function(c){return c.slot?c.wd||(sm?74:100):tileW(c.w,sm)+(L[word(c.w).letter]?8:0);});}
  var small=short()&&box().w<700||packs(sum(false),wd,g)>1,two=packs(sum(small),wd,g)>1;
  el.className="line"+(small?" S":"");el.innerHTML=cells.map(function(c){return c.h;}).join("");
  drawRead(p,two);}
function effIcons(e){var a=[];["me","foe"].forEach(function(k){var f=e&&e[k];if(!f)return;["dmg","bleed","curse","arm","heal"].forEach(function(q){if(f[q])a.push([q,f[q],k]);});if(f.blocked&&!f.dmg)a.push(["blocked",f.blocked,k]);});return a;}
function slipIcons(e){var l=effIcons(e),k=function(w){return l.filter(function(x){return x[2]===w;});},s=function(w){return k(w).map(function(x){return x[0]+x[1];}).join();};
  return s("me")&&s("me")===s("foe")?k("me").map(function(x){return [x[0],x[1],"both"];}):l;}
/* who gets what, as counters: "them [sword]8  you [shield]5" */
function tally(e,a,b,t,num){var l=effIcons(e);if(!l.length)return "";
  var X=function(k){return l.filter(function(x){return x[2]===k;}).map(function(x){return x[0]+x[1];}).join();};if(X("me")&&X("me")===X("foe")){l=l.filter(function(x){return x[2]==="me";});a="both";}l.sort(function(x,y){return x[2]===y[2]?0:x[2]===(b==="IT"?"me":"foe")?-1:1;});
  return '<span class="ty">'+l.map(function(x,i){return (!i||l[i-1][2]!==x[2]?"<small>"+(x[2]==="me"?a:b)+"</small>":"")+ic(EI[x[0]],t===undefined?3:t)+(num?num(x[1]):x[1]);}).join(" ")+"</span>";}
/* the same in short for ITS side. Numbers that are not known yet say so: 4+ grows with its wounds, ? is the armour you will wear */
function backTally(b,ws,tail){var arm=ws.indexOf("THEIR ARMOUR")>=0,wo=ws.indexOf("MY WOUNDS")>=0,d=(/, (double .*)\.$/.exec(b.text)||[])[1],
  h=tally(b.effects,"you","IT",3,arm?function(){return "?";}:wo?function(n){return n+"+";}:null);return h&&h+(tail&&arm?", by your armour":"")+(tail&&d?", "+esc(d):"");}
/* where every point of the number comes from. tight 1: short labels, 2: only the letters */
function stamps(p,tight,ht){var T=E.TUNE||{},ws=p.words||[],mu=function(t){return '<span class="stamp mu">'+t+"</span>";},has=function(w){return ws.indexOf(w)>=0;};
  var o=(p.letters||[]).map(function(l){return '<span class="stamp">'+new Array(l.k+1).join("<i>"+esc(l.l)+"</i>")+"+"+l.k*(S.char==="orator"?1+(T.orator||1):1)+"</span>";});
  if(p.ok&&p.dies)o.unshift('<span class="stamp last">'+(tight?"":ic("skull",0))+""+(p.kills?"YOU TOO":"YOU DIE")+"</span>");
  else if(p.ok&&p.kills)o.unshift('<span class="stamp last">'+(tight?"":ic("skull",0))+"LAST WORD</span>");
  if(tight>1)return tight>2?"":o.join("");
  var loud=p.loud===undefined?(has("LOUDLY")?T.loud:0):p.loud===true?T.loud:p.loud;if(loud)o.push(mu((tight?"LOUD":"LOUDLY")+" +"+loud));
  var adds=p.markAdds||(p.marks||[]).filter(function(m){return m!=="dots";}).map(function(m){return {id:m,n:{bang:T.bang,amp:T.amp,quote:T.quote,hash:1}[m]};});
  adds.forEach(function(m){if(MK[m.id])o.push(mu(esc(MK[m.id].glyph.replace(/ /g,""))+(m.n?" +"+m.n:"")));});
  if((p.mults||[]).length)o.push(tight?mu(p.mults.map(function(m){return esc(m.replace(/^.* /,""));}).join(" ")):p.mults.map(function(m){return mu(esc(m));}).join(""));
  if(p.bleedHalf===undefined?has("BLEED"):p.bleedHalf)o.push(mu(tight?"BLEED":"BLEED: HALF"));
  if(p.when&&!p.met)o.push('<span class="stamp off">'+(tight?"IF":esc(p.when))+": "+(S.char==="liar"?"TOO TRUE":"NOT NOW")+"</span>");
  if(p.cursed)o.push(mu(ic("curse")+"-"+p.cursed));if(p.half)o.push(mu("READ: HALF"));
  if(ht&&p.ok&&p.effects.foe.blocked&&p.effects.foe.dmg)o.push(mu(ic("shield")+"-"+p.effects.foe.blocked));
  return o.join("");}
/* what to do when the hand is all there is to look at */
function advice(){var can=function(f){return S.hand.some(function(h){return !h.stuck&&!h.struck&&f(h.w);});},sw=S.swallows>0;
  if(S.says<=0)return "End your turn when you are ready.";
  if(S.stats.said>1){
    if(!can(function(w){return w==="THEM"||w==="BOTH";})){
      if(can(function(w){return w==="ME";})&&can(function(w){return w==="SHIELD"||w==="MEND";}))return "Nothing here reaches them. Shield ME"+(sw?", or swallow words for new ones.":", then end your turn.");
      return sw?"Nobody to aim at. Swallow the words you can spare, or the whole hand.":"Nobody to aim at, and nothing left to swallow. End your turn.";}
    }
  return S.foe&&!S.foe.isIt?S.foe.trick:"IT says both of those when you end your turn.";}
/* letters that more than one word in this hand could bring to the same sentence */
function alike(){var m={},two=S.hand.some(function(h){return h.w==="AND"&&!h.struck&&!h.stuck;});
  S.hand.forEach(function(h){var d=word(h.w);if(h.stuck||h.struck||d.kind==="and")return;var q=m[d.letter]=m[d.letter]||{};q[d.kind]=Math.min((q[d.kind]||0)+1,d.kind==="verb"&&two?2:1);});
  return Object.keys(m).map(function(l){var n=0,k;for(k in m[l])n+=m[l][k];return {l:l,k:n};}).filter(function(x){return x.k>1;}).sort(function(a,b){return b.k-a.k;}).slice(0,4);}
function drawRead(p,two){var el=$(".read",ui);if(!el)return;var sh=short(),n=line.length;el.className="read"+(two||sh&&box().w<700?" two":"");el.style.height=(box().w>=700?116:sh?(two?82:94):(two?86:114))+"px";
  if(!n){var ad=esc(advice()).replace(/^([A-Z][A-Z ]+[.])/,"<b>$1</b>").replace(/^([A-Z][A-Z]+(?: OUT)?)(?= [a-z0-9])/,"<b>$1</b>"),al=S.says>0?alike():[];
    el.innerHTML='<div class="r idle"><p class="h">'+(S.says<=0?"You have said enough.":S.stats.said?"Say something.":"Build a sentence.")+'</p><p class="dim ad">'+ad+"</p>"+(sideways()&&S.foe&&S.foe.note?'<p class="nt">'+esc(S.foe.note)+"</p>":"")+(al.length?'<p class="st"><span class="dim">Alike</span>'+al.map(function(x){return '<span class="stamp">'+new Array(x.k+1).join("<i>"+esc(x.l)+"</i>")+"</span>";}).join("")+"</p>":"")+"</div>";
    if(el.scrollHeight>el.clientHeight+1){var q0=$(".st",el);if(q0)q0.remove();}return;}
  if(!p){el.innerHTML="";return;}
  var last=byId(lastWord),vs=line.filter(function(id){return kindOf(id)==="verb";}).map(function(id){return byId(id).w;}),num=line.some(function(id){return kindOf(id)==="amt";}),bump=num&&p.amount!==shown;
  /* in words while it fits, in icons when it does not: nothing on this panel is ever cut off */
  function html(ht,bt,tight){var st=stamps(p,tight,ht),h='<div class="n'+(bump?" bump":"")+'">'+(num?(two||!vs[0]?"":ic(VI[vs[0]]||"sword"))+p.amount:'<span class="dim">?</span>')+'</div><div class="r">',row=st?'<p class="st">'+st+"</p>":"";
    if(!p.ok)return h+'<p class="h">'+esc(p.why)+"</p>"+row+(last?'<p class="dim">'+esc(title(last.w))+": "+esc(word(last.w).text)+"</p>":"")+"</div>";
    h+='<p class="h'+(ht>1?" s":"")+'">'+(ht&&tally(p.effects,"you","them")||esc(p.text))+"</p>"+row;
    if(!S.foe.isIt){var b=p.back||{text:""},gift=p.gift===undefined?p.learned&&b.threat<0:p.gift;
      h+='<p class="later">'+ic("ear",p.learned?3:1)+"<span>"+(p.learned?(bt>2?"":bt?"Later: ":"Later, from IT: ")+"<b>"+(bt&&backTally(b,p.words,bt<2)||esc(b.text))+"</b>"+(p.learned>1?(bt?" x2":" Two times over."):"")+(gift&&bt<2?" <b>A gift.</b>":""):"IT won't hear this.")+"</span></p>";}
    return h+"</div>";}
  var t0=two?1:0,L=p.ok?[[0,0,t0],[1,0,t0],[0,1,t0],[1,1,t0],[1,1,1],[1,2,1],[1,2,2],[1,3,2],[2,1,1],[2,2,2],[2,3,2],[1,1,3],[2,3,3]]:[[0,0,t0],[0,0,1],[0,0,2],[0,0,3]];
  for(var i=0;i<L.length;i++){el.innerHTML=html.apply(null,L[i]);var q=$(".st",el);if(el.scrollHeight<=el.clientHeight+1&&(!q||q.scrollWidth<=q.clientWidth+1))break;}
  shown=num?p.amount:-1;}
var shown=-1;
function drawBar(){var el=$(".bar",ui);if(!el)return;var n=S.said.length,l=S.said[n-1];
  el.innerHTML='<span class="hp">'+D.me.hp+"<small>/"+D.me.max+"</small></span>"+
    '<button type="button" class="ear" data-p="ear" data-a="said">'+ic("ear")+"<b>"+n+"</b><span>"+(short()&&S.marks.length>1?"":S.foe&&S.foe.isIt?"IT is done listening":n?esc(low(l.words)):"IT is listening")+"</span></button>"+(short()&&S.marks.length?'<button type="button" class="mks" data-a="marks" aria-label="Your marks"></button>':"")+ibtn("vocab","book","Your vocabulary");
  drawStats();}
function pip(k,i,n){return '<button type="button" class="s" data-a="ex:'+k+'" aria-label="'+k+" "+n+'">'+ic(i)+n+"</button>";}
function drawStats(){var f=D.foe||{},m=D.me,a=$(".foestat",ui),b=$(".mestat",ui),k=$(".bar .mks",ui)||$(".mks",ui);if(!a)return;if(short())$(".mid .mks",ui).style.display="none";
  function l(o){return (o.arm?pip("armour","shield",o.arm):"")+(o.bleed?pip("bleed","blood",o.bleed):"")+(o.curse?pip("weak","curse",o.curse):"");}
  function own(h,w){return h?"<small>"+w+"</small>"+h:"";}a.innerHTML=own(l(f),f.isIt?"IT":"it");b.innerHTML=own(l(m)+(S.slow&&S.slow.some(function(x){return x.who==="me";})?'<button type="button" class="s" data-a="ex:slow" aria-label="slow sentence waiting">'+ic("again")+"</button>":""),"you");
  if(S.marks.length){k.style.display="";k.classList.toggle("pack",S.marks.length>3);k.innerHTML=seals();paintAll(k);}else k.style.display="none";}
function drawFoe(){var f=D.foe||S.foe;if(!f||!$(".hpn",ui))return;$(".hpn",ui).innerHTML=Math.max(0,f.hp)+"<small>/"+f.max+"</small>";
  var s=$(".sub",ui),i=S.phase==="fight"?E.intent(S):null,h="";
  if(i&&i.kind==="say"){h='<ul class="itsays">'+(i.due||[]).map(function(x){x.due=1;return x;}).concat(i.says).map(function(x){var wait=!x.due&&x.words[0]==="SLOWLY"&&!x.never;return '<li'+(slipIcons(x.effects).length>3?' class="long"':"")+' data-p="slip"><b>'+esc(low(x.words))+(x.due?" <small>lands now</small>":"")+"</b>"+(x.never?"<i class=\"e\">...</i>":wait?'<i class="e lt">next turn</i>':(slipIcons(x.effects).map(function(e,i,l){return (!i||l[i-1][2]!==e[2]?"<small>"+{me:"you",foe:"IT",both:"both"}[e[2]]+"</small>":"")+'<i class="e">'+ic(EI[e[0]],0)+e[1]+"</i>";}).join("")||'<i class="e">0</i>'))+"</li>";}).join("")+(i.hoarse?'<li data-p="slip"><b>Its throat is going</b><i class="e">-'+i.hoarse+"</i></li>":"")+"</ul>";}
  /* only what changes from turn to turn hangs in front of the foe. Its trick is on the slate */
  else{var nt=!sideways()&&S.foe&&S.foe.note||"",hot=f.hard;h='<p class="trick">'+(nt?'<span class="cap">'+nt.split(/ (?=NEXT:)/).map(esc).join('</span><br><span class="cap">')+"</span>":"")+"</p>";
    if(i)h+='<button type="button" class="tag'+(hot?" hot":"")+'" data-a="ex:next" data-p="tag'+(hot?":hot":"")+'"><small>Next, it</small>'+ic(i.kind==="hit"?"sword":i.kind==="block"?"shield":i.does==="curse"?"curse":"bolt",hot?3:0)+(i.times>1?esc(i.label.replace(/, TWICE$/,""))+" x"+i.times:esc(i.label))+"</button>";}
  if(s._h!==h){s._h=h;s.innerHTML=h;paintAll(s);}
  /* its numbers hang under its name, under the note if there is one, never on its face */
  var fs=$(".foestat",ui),tg=$(".trick .cap",ui)||$(".itsays",ui),nr=$(".nmrow",ui);if(fs&&nr){var sd=sideways(),tag=$(".tag",ui),r=rel(sd&&tag||tg||nr);fs.style.top=(sd&&!tag?r.y:r.y+r.h+(tg?4:2))+"px";fs.classList.toggle("rt",sd);}}
function drawTeeth(){if(!D||!D.foe||!$(".teeth.up",ui))return;var p=lastPrev,loss=p&&p.ok&&p.effects&&!p.slow&&!busy?p.effects.foe.dmg:0,f=S.phase==="fight"&&!busy&&E.forecast?E.forecast(S):null;
  teeth($(".teeth.up",ui),{hp:D.foe.hp,max:D.foe.max,loss:loss,arm:D.foe.arm,up:1});teeth($(".teeth.low",ui),{hp:D.me.hp,max:D.me.max,loss:f?Math.max(0,f.lost):0,arm:D.me.arm});}
/* what Swallow would throw away: the placed words, or with nothing placed the whole hand */
function gulp(){return line.length?line.slice():S.hand.filter(function(h){return !h.stuck&&!h.struck;}).map(function(h){return h.id;});}
function drawActs(){var el=$(".acts",ui);if(!el)return;var p=lastPrev,ok=!!(p&&p.ok),f=E.forecast?E.forecast(S):null,L=f?f.lost:0,g=gulp().length,can=S.swallows>0&&g>0;
  el.innerHTML=btn("swallow",'<span>Swallow<br><span class="dim">'+(!can?"next turn":line.length?"draw "+g:"all "+g)+"</span></span>",{off:!can})+
    btn("say",'<span>Say it</span><small class="left">'+S.says+"<br>left</small>",{c:"big",off:!ok})+
    btn("end",'<span>End turn<br>'+(f&&f.dies?ic("skull"):L>0?ic("heart")+"-"+L:L<0?ic("heart")+"+"+(-L):'<span class="dim">safe</span>')+"</span>");}
/* thread the matching initials together, straight across the paper */
function thread(){var el=$(".line",ui);if(!el)return;var old=$(".thread",el);if(old)old.remove();var p=lastPrev;if(!p||!p.letters||!p.letters.length)return;
  var r0=el.getBoundingClientRect(),w=Math.ceil(r0.width/(U*ZF)),h=Math.ceil(r0.height/(U*ZF))+6,P=Px(w,h);
  p.letters.forEach(function(l,gi){var pts=$$(".w .ini",el).filter(function(e){return e.textContent===l.l;}).map(function(e){var r=e.getBoundingClientRect(),o=e.offsetParent;return {x:(r.left-r0.left+r.width/2)/(U*ZF),y:(o.getBoundingClientRect().top-r0.top)/(U*ZF)+o.offsetHeight/U-6,t:(o.getBoundingClientRect().top-r0.top)/(U*ZF)};});
    for(var i=1;i<pts.length;i++){var a=pts[i-1],b=pts[i],y=a.y+5+gi*3,seg=Math.abs(a.y-b.y)<4?[[a.x,a.y-1],[a.x,y],[b.x,y],[b.x,b.y-1]]:[[a.x,a.y-1],[a.x,y],[b.x,y],[b.x,b.t+1]];
      [[5,3],[3,0]].forEach(function(q){for(var k=0;k<3;k++)P.line(seg[k][0],seg[k][1],seg[k+1][0],seg[k+1][1],q[0],q[1]);});}});
  var c=P.c;c.className="thread";c.style.cssText="left:0;top:0;width:"+w*U+"px;height:"+h*U+"px";el.appendChild(c);}

/* a tile on its way somewhere is only a picture: taps go to what is under it, and to where it will land (see hit) */
function flyIn(e,k,o,then){e.style.pointerEvents="none";var a=e.animate(k,o);a.onfinish=a.oncancel=function(){e.style.pointerEvents="";if(then)then();};}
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
    e.style.zIndex=5;flyIn(e,[{transform:"translate("+dx+"px,"+dy+"px)"},{transform:"translate("+dx*.25+"px,"+(dy*.25-14)+"px)",offset:.7},{transform:"none"}],{duration:170,easing:"steps(6)"},function(){e.style.zIndex="";if(e.isConnected)thread();});});
  thread();
  var now=(lastPrev&&lastPrev.letters||[]).reduce(function(a,l){return a+l.k;},0);
  if(now>was){snd("match",now);setTimeout(function(){var m=$(".line .w.m",ui);if(m&&line.indexOf(id)>=0){var t=$('.line [data-id="'+id+'"]',ui)||m,q=rel($(".line",ui));float({x:q.x+t.offsetLeft,y:q.y+t.offsetTop,w:30,h:30},"+"+(now-was)*(S.char==="orator"?2:1),"");}},still?0:170);}
  if(lastPrev&&lastPrev.ok)say2(lastPrev.text);hints();}

/* ================= 6 animation ================= */
var waits=[];
function wait(ms){if(fast||still)ms=Math.min(ms,fast?10:120);return new Promise(function(r){var o={r:r};o.t=setTimeout(function(){waits.splice(waits.indexOf(o),1);r();},ms);waits.push(o);});}
function hurry(){fast=true;waits.splice(0).forEach(function(o){clearTimeout(o.t);o.r();});}
/* k 1..3: how hard the whole table is hit */
function shake(k){if(still)return;k=k||1;app.classList.remove("shake");void app.offsetWidth;app.style.setProperty("--k",[0,3,5,8][k]);app.classList.add("shake");clearTimeout(shake.t);shake.t=setTimeout(function(){app.classList.remove("shake");},k>2?560:k>1?420:300);}
function float(el,t,c,icon){if(!el)return;var r=el.getBoundingClientRect?rel(el):el,d=document.createElement("div");d.className="fl "+(c||"");d.innerHTML=(icon?ic(icon):"")+esc(t);d.style.left=Math.max(50,Math.min(box().w-50,r.x+r.w/2))+"px";d.style.top=Math.max(40,r.y-(r.w?64:34))+"px";fx.appendChild(d);setTimeout(function(){d.remove();},/^b/.test(c||"")?1000:800);return d;}
/* the size of a number is part of the news */
function sizeOf(n){return n>=40?"b4":n>=25?"b3":n>=14?"b2":n>=8?"b1":"";}
function force(n){return n>=25?3:n>=14?2:n>=8?1:0;}
/* a jagged flash of light where a blow lands */
var starC={};
function star(x,y,r,ms){if(still||!r)return;r=Math.round(r/U);var k=palI+"|"+r,c=starC[k];
  if(!c){var P=Px(r*2+4,r*2+4),m=r+2,N=13,X,Y;function cut(a){var q=((a/(2*Math.PI)+1)%1)*N,i=Math.floor(q),t=Math.abs(q-i-.5)*2;return .42+(.58-((i*7)%5)*.07)*(1-t);}
    [[1,0],[.93,3]].forEach(function(l){for(Y=0;Y<P.h;Y++){var x0=-1;for(X=0;X<=P.w;X++){var dx=X-m,dy=Y-m,d=Math.sqrt(dx*dx+dy*dy),on=X<P.w&&d<r*l[0]*cut(Math.atan2(dy,dx))-(l[1]?1:0);if(on&&x0<0)x0=X;if(!on&&x0>=0){P.r(x0,Y,X-x0,1,l[1]);x0=-1;}}}});
    P.d(m-r*.34,m-r*.34,r*.68,r*.68,function(a,b){var u=a-.5,v=b-.5;return .9-(u*u+v*v)*4;},2);c=starC[k]=P.url();}
  var d=document.createElement("i"),z=(r*2+4)*U;d.className="starf";d.style.cssText="left:"+(x-z/2)+"px;top:"+(y-z/2)+"px;width:"+z+"px;height:"+z+"px;background-image:"+c;fx.appendChild(d);
  if(d.animate)d.animate([{transform:"scale(.4)"},{transform:"scale(1)",offset:.4},{transform:"scale(1)"}],{duration:ms||170,easing:"steps(3)"});setTimeout(function(){d.remove();},ms||170);}
/* things that fly off: letters out of a foe, teeth out of a mouth */
function toss(html,cls,x,y,dx,dy,ms,p){var e=document.createElement("i");e.className="bit "+cls;e.innerHTML=html;if(p)e.style.backgroundImage=p;e.style.left=x+"px";e.style.top=y+"px";fx.appendChild(e);if(!e.animate)return e.remove();
  var g=dy<0?-dy*1.3+90:dy;e.animate([{transform:"translate(-50%,-50%)"},{transform:"translate(calc(-50% + "+dx*.45+"px),calc(-50% + "+dy+"px))",offset:.38,easing:"steps(5)"},{transform:"translate(calc(-50% + "+dx+"px),calc(-50% + "+(dy+g)+"px))"}],{duration:ms,easing:"steps(6)"}).onfinish=function(){e.remove();};}
function bits(words,x,y,n){if(still||fast)return;var L=(words||[]).filter(function(w){return w!=="AND";}).map(function(w){return word(w).letter;});if(!L.length)L=["!"];
  for(var i=0;i<n;i++)toss(L[i%L.length],"",x+((i*37)%50)-25,y+((i*23)%30)-15,(i%2?1:-1)*(40+(i*53)%130),-30-(i*41)%90,420+(i*67)%260);}
var toothC={};
function tooth(up){var k=palI+(up?"u":"d");if(!toothC[k]){var P=Px(12,14),i;P.r(0,0,12,14,0);P.r(1,1,10,9,3);P.r(2,10,3,3,3);P.r(7,10,3,3,3);P.r(5,10,2,3,0);P.d(7,2,4,8,.5,2);P.r(0,0,1,1,0);if(!up){P.g.globalCompositeOperation="copy";P.g.setTransform(1,0,0,-1,0,14);P.g.drawImage(P.c,0,0);}toothC[k]=P.url();}return toothC[k];}
/* a mouth that has lost loses its teeth */
function teethFall(up){if(still)return;var w=box().w,n=Math.min(22,Math.round(w/30)),y=up?28:stH-6,H=up?stH-60:Math.min(260,box().h-stH-40);
  for(var i=0;i<n;i++)(function(i){setTimeout(function(){if(fast)return;toss("","tooth",(i+.5)*w/n,y,((i*29)%60)-30,H*(.72+((i*31)%10)/36),520+(i*83)%300,tooth(up));},(i*37)%11*34);})(i);}
/* the picture turns over for a blink, then time stands still. Bigger blows hold longer */
async function stop(ms,neg){if(still||fast||!ST.ok)return;try{if(neg)ST.palette([pal[3],pal[2],pal[1],pal[0]]);await wait(45);ST.pause();await wait(ms);}finally{ST.palette(pal);gate();}}
var FN=0;
function foePt(){var b=stH;FN++;return {x:box().w/2+(frameO.x||0)+((FN%3)-1)*40,y:Math.max(150,b*.5)-(FN%2)*24,w:0,h:0};}
function mePt(){FN++;return {x:box().w*.3+((FN%3)-1)*40,y:stH-30,w:0,h:0};}
function note(t,ms){$$(".note",fx).forEach(function(n){n.remove();});var d=document.createElement("p");d.className="note";d.innerHTML='<span class="cap">'+esc(t)+"</span>";d.style.top=Math.max(150,stH-118)+"px";fx.appendChild(d);setTimeout(function(){d.remove();},ms||1100);return d;}
function bubble(words,y){var d=document.createElement("div");d.className="bub";d.setAttribute("data-p","bubble");d.innerHTML=words.map(function(w){return '<span style="visibility:hidden">'+esc(w)+"</span>";}).join("");d.style.top=y+"px";fx.appendChild(d);paintAll(fx);return d;}

function isGift(p){return !!(p&&p.ok&&p.learned&&(p.gift===undefined?p.back&&p.back.threat<0:p.gift));}
async function act(a){if(busy||!S||!E.canAct(S,a))return false;
  var before=S.phase,fl=S.floor,ev,ids=line.slice(),ord=lastPrev&&lastPrev.order,gift=a.t==="say"&&!S.foe.isIt&&isGift(lastPrev);busy=true;fast=false;acting=a.t;hint(null);
  if(a.t==="enter")learnedBefore=S.said.slice();
  if(a.t==="say"&&ord)ids=ord;
  var saidN=S.said.length;
  try{ev=E.act(S,a);}catch(e){console.error(e);busy=false;acting="";return false;}
  save();
  try{if(before==="fight")await play(ev,a,ids,saidN);else{
      if(a.t==="bury"||a.t==="unsay"||a.t==="take")snd(a.t==="take"?"take":a.t);
      if(a.t==="heal")snd("heal");if(a.t==="grow")snd("arm");if(a.t==="takeMark")snd("mark");if(a.t==="enter")snd("step");
      if(a.t==="unsay"){var cu=$('[data-a="unsay:'+a.i+'"]',ui);if(cu)cu.classList.add("cut");await wait(260);}}
  }catch(e){console.error(e);}
  busy=false;fast=false;acting="";line=line.filter(function(id){return byId(id);});
  if(a.t==="say"||a.t==="swallow"||a.t==="end")if(a.t!=="end")line=[];
  if(S.phase!==before||S.phase!=="fight"&&screen!==S.phase){D=S.phase==="fight"||!S.foe?null:D;line=[];graveSel=0;sel=-1;
    if(S.phase==="fight"){sync();await go(S.foe.isIt?"intro":"fight");if(S.foe&&S.foe.isIt)intro();}
    else if(S.floor!==fl)await go("clear");
    else await go(S.phase);
  }else if(S.phase==="fight"){old={t:performance.now()+280,l:$$(".hand .w",ui).map(rest)};sync();drawFight();$(".hand",ui)&&animHand(ev);if(a.t==="end")settle();}
  else{var sc=$(".opts",ui),y=sc?sc.scrollTop:0;show(S.phase);sc=$(".opts",ui);if(sc)sc.scrollTop=y;settle(S.phase==="reward"?600:300);}
  after();if(gift&&!busy&&hn<0&&S.phase==="fight"&&!ls("sen_gift")){ls("sen_gift","1");note("IT will say that too. Good.",2000);}
  return true;}
/* taps made during an animation are carried out in order as soon as the table is ready */
function after(){while(queued.length&&!busy&&!over.firstChild){var q=queued.shift(),e=$('[data-a="'+q+'"]',ui);if(e&&!e.disabled)run(q,e);}
  if(over.firstChild)queued=[];hints();}
function animHand(ev){var ids=[];ev.forEach(function(e){if(e.e==="draw")ids=ids.concat(e.ids);});if(still)return;
  ids.forEach(function(id,i){var e=$('.hand [data-id="'+id+'"]',ui);if(e&&e.animate)flyIn(e,[{transform:"translateY("+(120+i*10)+"px)"},{transform:"translateY(-8px)",offset:.8},{transform:"none"}],{duration:160+i*30,easing:"steps(6)"});});if(ids.length)snd("draw");}
function setD(e){var t=D[e.to];if(!t)return;if(e.hp!==undefined)t.hp=e.hp;["arm","bleed","curse"].forEach(function(k){if(e[k]!==undefined)t[k]=e[k];});if(e.e==="heal"&&e.hp===undefined)t.hp+=e.n;
  drawFoeHp();drawStats();var h=$(".bar .hp",ui);if(h)h.innerHTML=D.me.hp+"<small>/"+D.me.max+"</small>";drawTeeth();}
function drawFoeHp(){var f=D.foe,h=$(".hpn",ui);if(f&&h)h.innerHTML=Math.max(0,f.hp)+"<small>/"+f.max+"</small>";}

async function play(ev,a,ids,saidN){
  var i,e,said=[],who="me",end=a.t==="end",IT=D.foe&&D.foe.isIt,bub=null,k=end&&!IT?.8:1;fx.innerHTML="";
  if(end){snd("end");$$(".acts .btn",ui).forEach(function(b){b.disabled=true;});}
  if(a.t==="swallow"){snd("swallow");$$(line.length?".line .w":".hand .w:not(.stuck):not(.struck)",ui).forEach(function(w,j){if(w.animate&&!still)w.animate([{transform:"none"},{transform:"translateY(60px) scale(.2)"}],{duration:160,easing:"steps(5)",fill:"forwards"});});await wait(170);return;}
  for(i=0;i<ev.length;i++){e=ev[i];
    switch(e.e){
      case "turn":who=e.who;if(e.who==="me"&&bub){bub.remove();bub=null;}break;
      case "fade":D[e.to].arm=e.arm;drawStats();drawTeeth();break;
      case "say":
        said=e.words;if(e.who==="me"){var s=document.createElement("div");s.className="slam";s.style.top=Math.max(190,stH-150)+"px";fx.appendChild(s);var big=box().w>=700||e.words.length<5;if(!big)s.className="slam S";
          ST.speak(0);for(var q=0;q<e.words.length;q++){s.insertAdjacentHTML("beforeend",tile(e.words[q]));paintAll(s);if(!q)snd("say",{n:Math.ceil(e.words.length*.7),amount:e.amount});var tl=$('.line [data-id="'+ids[q]+'"]',ui);if(tl)tl.style.visibility="hidden";var th=$(".thread",ui);if(th)th.remove();await wait(e.words.length>4?62:80);}
          await wait(90);if(ev.slice(i).some(function(x){return x.to==="foe"&&x.e==="dmg";})&&!still)$$(".w",s).forEach(function(w,j){w.animate&&w.animate([{transform:"none"},{transform:"translateY(-150px) scale(.4)"}],{duration:110,easing:"steps(4)",fill:"forwards"});});
          await wait(100);s.remove();}
        else{if(bub)bub.remove();var tp=rel($(".sub",ui));bub=bubble(e.words,Math.max(100,tp.y));$(".sub",ui).style.visibility="hidden";
          for(var z=0;z<e.words.length;z++){bub.children[z].style.visibility="";bub.children[z].style.animation="none";void bub.offsetWidth;bub.children[z].style.animation="";ST.speak(200);if(!z)snd("it",{n:e.words.length,amount:e.amount});await wait(120);}
          ST.attack();await wait(130);}
        say2((e.who==="me"?"You say: ":"IT says: ")+low(e.words)+". "+(e.text||""));break;
      case "attack":ST.attack();snd("attack");await wait(150*k);break;
      case "dmg":
        setD(e);
        if(e.to==="foe"){if(e.n>0){var pt=foePt(),fo2=e.src==="bleed"?0:force(e.n),last=e.hp<=0;ST.hit(Math.min(1,.45+e.n/20));if(e.src!=="bleed")star(pt.x,pt.y+20,e.n>=8?70+Math.min(e.n,40)*2.6:44,e.n>=14?230:150);float(pt,e.n,sizeOf(e.n),e.src==="bleed"?"blood":null);snd(e.src==="bleed"?"bleed":"hit",e.n);
            if(fo2||last){shake(last?3:fo2);bits(said,pt.x,pt.y,Math.min(12,2+Math.round(e.n/3)));await stop(last?190:[0,40,90,170][fo2],fo2>1||last);}}if(e.blocked)float({x:box().w*.72,y:stH*.45,w:0,h:0},"-"+e.blocked,"sm","shield");if(e.blocked&&!e.n)snd("block");await wait(e.n>=14?230:170);}
        else{if(e.n>0){var hk=Math.max(1,force(e.n)),mp=mePt();shake(hk);ST.shake(.6+hk*.2);if(e.src!=="bleed"&&e.src!=="fee"){star(mp.x,mp.y+18,50+Math.min(e.n,40)*2.4,170);if(!still&&!fast)for(var tq=0;tq<Math.min(6,Math.floor(e.n/5));tq++)toss("","tooth",box().w*(.3+.1*tq),stH-10,(tq%2?1:-1)*(20+tq*14),-46-(tq*31)%50,460+tq*40,tooth(false));}float(mp,"-"+e.n,sizeOf(e.n),e.src==="bleed"?"blood":null);if(hk>1){snd("hurt",e.n);await stop(hk>2?130:70,hk>2);}else snd(e.src==="bleed"?"bleed":"hurt",e.n);await wait(40);}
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
      case "mark":var mk=$('.mks [data-m="'+e.id+'"]',ui);if(mk){float(mk,"","","m_"+e.id);}if(e.burn){note("Not yet.",1200);snd("mark");await wait(400);}break;
      case "die":if(e.who==="foe"){await foeDies(IT);}
        else{snd("die");shake(3);ST.shake(1);D.me.hp=0;drawTeeth();teethFall(false);if(!still)app.classList.add("neg");await wait(110);app.classList.remove("neg");await wait(900);}break;
    }}
  if(bub){await wait(160);bub.remove();}var su=$(".sub",ui);if(su&&S.phase==="fight")su.style.visibility="";
}
/* the end of a foe: its teeth drop out, it falls apart, and its name is crossed out */
async function foeDies(IT){var f=D.foe,fo=FO[f.id]||{},d=document.createElement("div"),su=$(".sub",ui),fs=$(".foestat",ui);f.hp=0;drawFoeHp();
  if(su)su.style.visibility="hidden";if(fs)fs.innerHTML="";$$(".fl,.bub",fx).forEach(function(q){q.remove();});var nb=$(".nm",ui);if(nb)nb.style.visibility="hidden";
  drawTeeth();ST.hit(1);ST.die();shake(IT?3:2);snd("die");teethFall(true);
  if(IT&&f.deck&&!still)f.deck.slice(0,12).forEach(function(w,i){setTimeout(function(){if(fast)return;var s=document.createElement("div"),b=box(),t=i/12*6.283+.4;s.className="fly";s.setAttribute("data-p","slip");s.textContent=low(w);fx.appendChild(s);paintAll(fx);s.style.left=b.w/2-s.offsetWidth/2+"px";s.style.top=stH*.5+"px";
    s.animate([{transform:"scale(.2)"},{transform:"translate("+Math.cos(t)*b.w*.9+"px,"+Math.sin(t)*stH*.9+"px) scale(1)"}],{duration:620,easing:"steps(12)"}).onfinish=function(){s.remove();};},120+i*70);});
  await wait(IT?620:240);
  d.className="slain";d.innerHTML="<b>"+nameTag(f)+"</b><i></i>";d.style.top=Math.round(stH*(IT?.4:.38))+"px";fx.appendChild(d);fitHuge();
  await wait(260);d.classList.add("cut");snd("slam");shake(1);await wait(120);
  if(fo.bye)note(fo.bye,2600).style.top=rel(d).y+rel(d).h+10+"px";
  await wait(IT?1500:850);}
/* the sentence leaves the paper and goes where IT keeps things */
async function learnFly(n,k){var ear=$(".ear",ui),l=S.said[S.said.length-1];if(!ear||!l)return;snd("learn");
  if(!still){var d=document.createElement("div");d.className="fly";d.setAttribute("data-p","slip");d.textContent=low(l.words);fx.appendChild(d);paintAll(fx);var p=rel($(".mouth",ui)),r=rel(ear);d.style.left=(box().w-d.offsetWidth)/2+"px";d.style.top=p.y+6+"px";
    var dx=r.x+20-(box().w)/2,dy=r.y-p.y-4;d.animate([{transform:"none"},{transform:"translate("+dx+"px,"+dy+"px) scale(.15)"}],{duration:200,easing:"steps(6)",fill:"forwards"});await wait(200);d.remove();}
  drawBar();paintAll(ui);float($(".ear .ic",ui),"+"+k,"sm");}

/* ================= 7 sheets ================= */
function sheet(t,h,lo){if(!over.firstChild)openT=performance.now();over.innerHTML='<section class="sheet'+(lo?" lo":"")+'" role="dialog" aria-label="'+esc(t)+'">'+(lo?'<div class="edge" data-p="edge"></div>':"")+'<div class="hd"><h1>'+esc(t)+"</h1>"+ibtn("close","close","Close")+'</div><div class="bd">'+h+"</div></section>";paintAll(over);gate();snd("open");hint(null);var c=$(".sheet .hd button",over);if(c)c.focus({preventScroll:true});}
var openT=0;
function closeOver(){if(!over.firstChild)return false;over.innerHTML="";gate();snd("close");if(screen==="fight")hints();return true;}
function explain(html){if(!over.firstChild)openT=performance.now();over.innerHTML='<div class="pop" data-a="close"><div class="in" data-p="card" role="dialog">'+html+"</div></div>";paintAll(over);snd("open");hint(null);}
function explainWord(t){var d=word(t),n=numOf(t);explain(tile(t)+"<div>"+esc(d.text)+"</div><small>"+({verb:"A verb. What happens.",amt:"A number"+(n<99?": "+(n+1)+".":".")+" How much of it.",whom:"A target. Who it happens to.",how:"Optional. Says how, goes first.",when:"Optional. Goes last. Read from the speaker's side.",and:"Optional. Two verbs, one number."}[d.kind])+(d.kind==="and"?"":" Counts as "+d.letter+".")+"</small>");}
var EX={armour:"<b>Armour</b><small>Takes hits first. Falls off at the start of its owner's turn.</small>",bleed:"<b>Bleeding</b><small>Loses this much life at the start of its turn, then one less each turn.</small>",weak:"<b>Weakened</b><small>The next sentence or hit is this much smaller.</small>",slow:"<b>Said slowly</b><small>One of your sentences is still on its way. It lands at the start of your next turn.</small>"};
function count(a){var m={},o=[];a.forEach(function(x){if(!m[x.w]){m[x.w]={w:x.w,n:0};o.push(m[x.w]);}m[x.w].n++;});return o;}
/* the vocabulary is a type cabinet: piles of letters on top, then one shelf for every row of words */
function vocabSheet(){var g=[["verb","Verbs"],["amt","Numbers"],["whom","Targets"],["and","Joiner"],["how","How"],["when","If"]],all=count(sorted(S.vocab)),L={},wd=Math.min(box().w,760)-32,h="",piles=[];
  S.vocab.forEach(function(v){var d=word(v.w);if(d.kind!=="and")L[d.letter]=(L[d.letter]||0)+1;});
  Object.keys(L).sort(function(a,b){return L[b]-L[a]||(a<b?-1:1);}).forEach(function(l){piles.push('<button type="button" class="sort" data-a="vl:'+l+'" aria-label="'+l+", "+L[l]+' words" style="height:'+(26+Math.min(9,L[l])*8)+'px" data-p="sorts:'+Math.min(9,L[l])+'"><span>'+l+"</span></button>");});
  h+='<p class="dim">The higher the pile, the easier the match.</p><div class="piles">'+piles.join("")+'</div><div class="plank" data-p="plank"><span>Letters</span><span>'+S.vocab.length+" words</span></div>";
  g.forEach(function(k){var l=all.filter(function(x){return word(x.w).kind===k[0];}),rows=[],x=0;if(!l.length)return;
    l.forEach(function(q){var w=tileW(q.w,false)+3;if(!rows.length||x+w>wd){rows.push([]);x=0;}rows[rows.length-1].push(q);x+=w+8;});
    rows.forEach(function(r,i){h+='<div class="shf" data-p="back">'+r.map(function(q){return tile(q.w,{tag:"button",a:"xw:"+q.w,cnt:q.n});}).join("")+'</div><div class="plank" data-p="plank">'+(i?"":"<span>"+k[1]+"</span><span>"+l.reduce(function(a,q){return a+q.n;},0)+"</span>")+"</div>";});});
  sheet("Your words",h);}
function marksSheet(){sheet("Your marks",S.marks.length?S.marks.map(function(m){var d=MK[m];return '<div class="opt" data-p="frame"><span class="side"><span class="mk big" data-p="seal:'+m+'"></span></span><span class="tx"><h3>'+esc(title(d.name))+"</h3>"+esc(d.text)+"</span></div>";}).join(""):"<p>None yet. Angry things carry them. So does IT.</p>",1);}
function saidSheet(){var it=S.foe&&S.foe.isIt;sheet("What it knows",(S.said.length?"<p>"+(it?"This is what you are fighting.":"At the top of this floor IT stands up and says these back to you. ME means IT. THEM means you.")+"</p>"+S.said.map(function(x,i){var b=backText(x.words);return '<div class="opt scrap sent" data-p="scrap:'+(9+i%5)+'"><span class="tx"><h3>'+esc(low(x.words))+'</h3><span class="dim">'+esc(b.text)+"</span></span></div>";}).reverse().join(""):"<p>Nothing yet. It is listening, though.</p>")+(S.past&&S.past.length?"<h2>From before</h2>"+S.past.map(function(x,i){return '<div class="opt scrap sent" data-p="scrap:'+(9+i%5)+'"><span class="tx"><h3>'+esc(low(x.words))+'</h3><span class="dim">'+esc(backText(x.words).text)+"</span></span></div>";}).join(""):""));}
function demo(ws,cls){return '<div class="demo S" data-p="paper">'+ws.map(function(w){return (word(w).kind==="amt"?'<span class="for">for</span>':"")+tile(w,{cls:cls&&cls.indexOf(word(w).letter)>=0?"m":""});}).join("")+"</div>";}
function howSheet(){var ch=S&&screen!=="title"&&screen!=="choose"?S.char:"";sheet("How it works","<h2>Build a sentence</h2><p>A verb, a target, a number. Any order. Tap to place, tap to take back, hold to read.</p>"+demo(["STRIKE","THEM","FIVE"])+
  "<h2>Match first letters</h2><p>Words that start alike push each other. Two alike add 2, three alike add 3.</p>"+demo(["STRIKE","THEM","SIX"],["S"])+"<p>Six, plus 2 for the two S words. Hits for 8."+(ch==="orator"?" You are the Orator, so matches count twice: 10.":ch==="mute"?" You are the Mute, so it counts double: 16.":ch?"":" The Orator counts matches twice: 10.")+"</p>"+
  "<h2>Say more</h2><p>HOW words go first. IF words go last. AND lets a second verb in.</p>"+demo(["TWICE","STRIKE","AND","SHIELD","BOTH","TWO"],["S","T"])+"<p>Two, plus "+(ch==="orator"?8:4)+" for the letters, all of it twice"+(ch==="mute"?", and double because it is you: 24":ch==="orator"?": 20":": 12")+". Both verbs, both of you. Mind BOTH.</p>"+
  "<h2>IT is listening</h2><p>Every sentence you say is remembered. At the top of the floor IT says them back. There, ME means IT, and THEM means you. So what you shout at others, you will hear.</p>"+
  "<h2>The teeth</h2><p>Yours are at the bottom, theirs hang at the top. A tooth is life. Hatched teeth are about to go. A brace is armour, and it falls off at the start of its owner's turn.</p><h2>The rest</h2><p>"+(ch==="mute"?"One sentence a turn.":ch?"Two sentences a turn.":"Two sentences a turn. The Mute gets one.")+" Swallow, once a turn, throws the placed words away and draws new ones. Nothing placed? It throws the whole hand.</p>");}
function pauseSheet(ask){if(ask)settle();var run=S&&screen!=="title"&&screen!=="choose"&&screen!=="won"&&screen!=="lost";sheet(run?"Hush":"Settings",'<div class="menu">'+(ask?"<p>Give up this run? What you said stays said.</p>"+btn("restart!","Yes, start again")+btn("close","No, go on"):
  btn("snd","<span>Sound</span><span>"+(opt.sound?"on":"off")+"</span>",{c:"sw"})+btn("mus","<span>Music</span><span>"+(opt.music?"on":"off")+"</span>",{c:"sw"})+btn("how","How it works")+(run?btn("restart","Start again")+btn("title",stored?"Leave. It keeps your place.":"Leave. It keeps your place until you close this."):"")+btn("close",run?"Go on":"Done",{c:"big"}))+"</div>",1);}

/* ---- four hints, once ---- */
var hs=parseInt(ls("sen_hints")||"0",10)||0,hn=-1;
function hint(n,sel2,t,d){if(n===null){if(hn>=0){hn=-1;hintEl.innerHTML="";var q=$(".read",ui);if(q)q.style.visibility="";}return;}
  var el=$(sel2,ui);if(!el||hn===n)return;hn=n;var r=rel(el),b=box();hs|=1<<n;ls("sen_hints",String(hs));
  var lo=short()&&b.w<700;hintEl.innerHTML='<i class="ln"></i><button type="button" class="hb'+(lo?" lo":"")+'" data-a="hintx" data-p="card"><b>'+t+"</b>"+d+'</button><i class="ar"></i>';
  /* the card stands in free space (the empty read-out, or the foe's belly) and an arrow goes to the thing itself, which stays uncovered */
  var h=$(".hb",hintEl),a=$(".ar",hintEl),l=$(".ln",hintEl),W2=h.offsetWidth,H=h.offsetHeight,cx=r.x+r.w/2,down=n<2||n===3&&!lo,base=n<2?rel($(".hand",ui)).y:n===3?r.y:stH-26,y=base-H-(n===2?8:lo?16:22);
  if(n===2)y=Math.max(r.y+r.h+22,y);if(n===3&&lo)y=rel($(".read",ui)).y+4;var x=Math.max(8,Math.min(b.w-W2-8,cx-W2/2));
  h.style.left=x+"px";h.style.top=y+"px";a.style.left=cx-11+"px";a.style.top=(down?r.y-(lo?18:24):r.y+r.h+2)+"px";a.className="ar"+(down?"":" up");a.style.backgroundImage=icUrl(down?"down":"up",3,0);
  var l0=down?y+H:r.y+r.h+22,l1=down?r.y-24:y;if(l1-l0>6){l.style.left=cx-3+"px";l.style.top=l0+"px";l.style.height=l1-l0+"px";}else l.style.display="none";
  paintAll(hintEl);if(n<2)$(".read",ui).style.visibility="hidden";}
function hints(){if(screen!=="fight"||busy||!S||S.phase!=="fight"||over.firstChild||hs===15)return;
  var n=S.stats.said;
  if(!(hs&1)&&!line.length&&!n)return hint(0,".hand","Build a sentence","Tap a verb, a target and a number. Any order.");
  if(hn===0&&line.length)hint(null);
  if(!(hs&2)&&line.length===1&&$(".hand .w.rime",ui)){var l=word(byId(line[0]).w).letter;return hint(1,".hand .w.rime","Match the letter","Another word in "+l+" makes the number bigger. The nodding ones match.");}
  if(hn===1&&line.length>1)hint(null);
  if(!(hs&8)&&n===1&&!line.length&&S.said.length)return hint(3,".ear","IT heard that","It keeps every sentence. At the top of the floor it says them to you.");
  if(!(hs&4)&&n>=1&&!line.length&&hn<0&&(hs&8||n>1))return hint(2,".tag","This comes next",(short()&&box().w<700?"Exactly this. ":"Exactly this, when you end your turn. "+(S.char==="mute"?"You have one sentence a turn.":"You have two sentences a turn.")+" ")+"Shield yourself, or finish it first.");}

/* ================= 8 input ================= */
function newRun(){pick=CH[pick]?pick:"orator";ls("sen_char",pick);var n=(parseInt(ls("sen_runs")||"0",10)||0)+1;ls("sen_runs",String(n));S=E.newRun({char:pick,seed:(Date.now()^Math.floor(Math.random()*1e9))>>>0});line=[];D=null;sel=-1;foeSeen="";save();return go("map");}
function run(a,el){var p=a.split(":"),x=p[1];
  if(a==="hintx"){hint(null);hints();return;}
  switch(p[0]){
    case "w":toggle(+x);break;
    case "say":act({t:"say",ids:line.slice()});break;
    case "swallow":act({t:"swallow",ids:gulp()});break;
    case "end":act({t:"end"});break;
    case "new":snd("tap");closeOver();go("choose");break;
    case "xpop":var xp=$('[data-a="xpop"]',over);if(xp)xp.remove();break;
    case "continue":S=load();if(!S){go("choose");break;}resumed=true;snd("tap");sync();line=[];sel=-1;foeSeen="";learnedBefore=S.said.slice();go(S.phase);break;
    case "ch":if(x!==pick){pick=x;snd("tap");show("choose");}break;
    case "begin":snd("slam");newRun();break;
    case "node":var r=+p[1],c=+p[2];if(r===S.map.row+1&&E.reachable(S).indexOf(c)>=0){if(sel===c&&picked===c){act({t:"enter",node:c});}else{sel=picked=c;snd("tap");var k0=$(".scr",ui).scrollTop;show("map");$(".scr",ui).scrollTop=k0;}}else{var n=S.map.rows[r][c],t=roomText(n);snd("tap");explain("<b>"+esc(t[0])+"</b><small>"+esc(t[1])+" You cannot get there from here in one step.</small>");}break;
    case "enter":act({t:"enter",node:sel});break;
    case "face":snd("tap");go("fight");break;
    case "climb":snd("step");go("map");break;
    case "take":act({t:"take",i:+x});break;
    case "mark":act({t:"takeMark",i:+x});break;
    case "skipw":snd("tap");if(E.canAct(S,{t:"skipWord"}))act({t:"skipWord"});else{S.reward.words=[];save();show("reward");settle(600);}break;
    case "skip":case "heal":case "grow":case "leave":snd("tap");act({t:p[0]});break;
    case "bury":graveSel=graveSel===+x?0:+x;snd("tap");var sc=$(".opts",ui),y=sc?sc.scrollTop:0;show("grave");$(".opts",ui).scrollTop=y;break;
    case "nob":snd("deny");explain("<b>"+(S.left>0?"That one stays":"The grave is full")+"</b><small>"+(S.left>0?"You need enough verbs, numbers and targets to finish a sentence.":"Two burials a visit.")+"</small>");break;
    case "dig":var g=graveSel;graveSel=0;act({t:"bury",id:g});break;
    case "unsay":act({t:"unsay",i:+x});break;
    case "vocab":if(S)vocabSheet();break;case "marks":marksSheet();break;case "said":saidSheet();break;case "how":howSheet();break;
    case "pause":snd("tap");pauseSheet();break;case "restart":pauseSheet(true);break;
    case "restart!":over.innerHTML="";ls(SAVE,null);S=null;D=null;line=[];go("choose");break;
    case "snd":opt.sound=!opt.sound;ls("sen_sound",opt.sound?"1":"0");audioOpt();pauseSheet();break;
    case "mus":opt.music=!opt.music;ls("sen_music",opt.music?"1":"0");audioOpt();pauseSheet();break;
    case "title":over.innerHTML="";snd("tap");go("title");break;
    case "again":go("choose");break;
    case "close":closeOver();break;
    case "xw":explainOver(x);break;
    case "vl":var was=el.classList.contains("on");$$(".sort",over).forEach(function(q){q.classList.toggle("on",q===el&&!was);});snd(was?"lift":"place");$$(".shf .w",over).forEach(function(q){q.classList.toggle("m",!was&&word(q.getAttribute("data-w")).letter===x&&word(q.getAttribute("data-w")).kind!=="and");});break;
    case "ex":if(x==="next"){var i=E.intent(S);explain("<b>"+esc(i?i.label:"")+"</b><small>This is exactly what it does when you end your turn. Your hatched teeth show what that costs.</small>");}else if(x==="foe"){var fo=S.foe;if(fo)explain("<b>"+esc(fname(fo))+"</b><small>"+esc(fo.trick)+(fo.note?"<br>"+esc(fo.note):"")+"</small>");}else explain(EX[x]||"");break;
  }}
/* a word inside the vocabulary sheet: keep the sheet underneath */
function explainOver(t){var keep=over.firstChild,d=word(t),n=document.createElement("div");n.className="pop";n.setAttribute("data-a","xpop");n.innerHTML='<div class="in" data-p="card">'+tile(t)+"<div>"+esc(d.text)+"</div></div>";$$(".pop",over).forEach(function(p){p.remove();});if(keep)over.appendChild(n);paintAll(over);snd("tap");}
/* ---- taps. One door for fingers, mouse and keys.
   A tap belongs to what was under the finger when it came down, so a redraw in between cannot lose it or hand it to a neighbour.
   A screen that just changed does not let a drumming finger decide anything: the streak has to pause, or move, first. */
var woke=false,downs={},heldT=0,tapT=-1e9,lastT=-1e9,lastX=0,lastY=0,fresh=0,scrT=-1e9,scrEl=null;
var HEAVY=/^(end|swallow|take:.*|mark:.*|skipw?|heal|grow|leave|enter|face|climb|title|again|begin|unsay:.*|dig|restart!|continue|new)$/,FIGHT=/^(w:.*|say|end|swallow|pause|vocab|said|marks|ex:.*)$/;
function wake(){if(woke)return;woke=true;var a=au();try{if(a){a.unlock();audioOpt();}}catch(e){}}
function settle(ms){fresh=performance.now()+(ms||300);}
function inside(o){return o&&o.closest?o.closest("[data-a]"):null;}
/* where a tile rests, whatever it is doing at the moment */
function rest(e){var l=0,q=0,o=e;while(o&&o!==app){l+=o.offsetLeft;q+=o.offsetTop;o=o.offsetParent;}return {id:+e.getAttribute("data-id"),x:l,y:q,w:e.offsetWidth,h:e.offsetHeight};}
function off(r,px,py){return Math.max(r.x-px,px-r.x-r.w,r.y-py,py-r.y-r.h,0);}
/* the hand closes up when words leave it. Nobody can see that and aim anew within a blink, so a finger
   that comes down right after still means the word that stood there before */
var old={t:0,l:[]};
function hit(x,y,t){var el=inside(t),a,px,py,best=null,bd=6;if(screen!=="fight"||over.firstChild)return el;
  a=app.getBoundingClientRect();px=(x-a.left)/ZF;py=(y-a.top)/ZF;
  if(!busy&&performance.now()<old.t&&(!el||el.closest(".hand"))){var was=old.l.filter(function(r){return off(r,px,py)<2;})[0],e0=was&&byId(was.id)&&$('.hand [data-id="'+was.id+'"]',ui);if(e0){old.t=performance.now()+280;return e0;}}
  if(el)return el;
  /* nothing under the finger: a tile still flying to this place, or a near miss between two tiles */
  $$(".hand .w,.line .w",ui).forEach(function(e){var d=off(rest(e),px,py);if(d<bd){bd=d;best=e;}});return best;}
function press(a,el,x,y,t){var gap=t-lastT,same=Math.abs(x-lastX)+Math.abs(y-lastY)<48;lastT=t;lastX=x;lastY=y;
  if(busy){hurry();if(a)keep(a,gap);return;}
  if(fresh){var w=/^w:/.test(a||"");if(!w&&same&&(gap<600||t<fresh)||HEAVY.test(a||"")&&(gap<350||t<fresh)){
      /* one calm tap on a button that only leads on is early, not careless: it counts as soon as the screen has settled */
      if(ONWARD.test(a||"")&&gap>=600&&el)setTimeout(function(){if(el.isConnected&&!busy&&!over.firstChild){fresh=0;run(a,el);}},Math.max(0,fresh-performance.now())+16);
      return;}if(a)fresh=0;}
  if(a&&!(el&&el.disabled))run(a,el);}
var ONWARD=/^(new|begin|continue|enter|face)$/;
function keep(a,gap){if(ONWARD.test(a)&&!acting&&gap>=600){queued=[a];return;}if(/^ch:/.test(a)&&screen==="choose"){queued=queued.filter(function(q){return !/^ch:/.test(q);});queued.push(a);return;}if(queued.length>11)return;var w=function(q){return /^w:/.test(q);},had=queued.indexOf(a)>=0,mine=acting==="say"||acting==="swallow";
  if(w(a)||!had&&(acting&&/^(pause|vocab|said|marks|ex:.*)$/.test(a)||a==="end"&&mine||a==="say"&&queued.some(w)))queued.push(a);}
app.addEventListener("scroll",function(e){scrT=e.timeStamp;scrEl=e.target;},true);
app.addEventListener("pointerdown",function(ev){wake();clearTimeout(heldT);if(ev.button>0)return;
  var el=hit(ev.clientX,ev.clientY,ev.target),d=downs[ev.pointerId]={x:ev.clientX,y:ev.clientY,el:el,a:el&&el.getAttribute("data-a"),scr:screen,out:!!over.firstChild&&!over.contains(ev.target)};
  if(ev.timeStamp-scrT<80&&scrEl&&scrEl.contains&&scrEl.contains(ev.target))d.dead=true; /* this finger only stops a moving list */
  var w=el&&el.closest(".w[data-w]")||ev.target.closest&&ev.target.closest(".w[data-w]");
  if(w&&!busy){var t=w.getAttribute("data-w");heldT=setTimeout(function(){d.dead=true;if(over.firstChild)explainOver(t);else explainWord(t);},420);}});
window.addEventListener("pointermove",function(ev){var d=downs[ev.pointerId];if(d&&Math.abs(ev.clientX-d.x)+Math.abs(ev.clientY-d.y)>12)clearTimeout(heldT);});
window.addEventListener("pointercancel",function(ev){clearTimeout(heldT);delete downs[ev.pointerId];});
window.addEventListener("pointerup",function(ev){var d=downs[ev.pointerId];clearTimeout(heldT);if(!d)return;delete downs[ev.pointerId];tapT=ev.timeStamp;if(d.dead)return;
  var dx=ev.clientX-d.x,m=Math.abs(dx)+Math.abs(ev.clientY-d.y),a=d.a,el=d.el;
  if(Math.abs(dx)>=50&&screen==="choose"&&d.scr==="choose"&&!over.firstChild){if(!busy){var k=Object.keys(CH),i=k.indexOf(pick);run("ch:"+k[(i+(dx<0?1:3))%4]);}return;} /* swipe between speakers */
  if(m>14&&(m>60||inside(document.elementFromPoint(ev.clientX,ev.clientY))!==el))return;
  if(d.scr!==screen)a=null;else if(a&&!el.isConnected){el=FIGHT.test(a)&&screen==="fight"?$('[data-a="'+a+'"]',ui):null;if(!el)a=null;}
  if(over.firstChild&&ev.timeStamp-openT<250)return;if(over.firstChild&&d.out){closeOver();return;}
  press(a,el,ev.clientX,ev.clientY,ev.timeStamp);});
/* clicks that no finger made: a focused button and Enter, screen readers, scripts */
app.addEventListener("click",function(ev){if(ev.detail!==0&&ev.timeStamp-tapT<600)return;var el=inside(ev.target);press(el&&el.getAttribute("data-a"),el,-99,-99,ev.timeStamp);});
app.addEventListener("contextmenu",function(e){e.preventDefault();});
document.addEventListener("keydown",function(e){if(e.ctrlKey||e.metaKey||e.altKey)return;wake();var k=e.key;
  if(e.repeat&&!/^(Arrow|Page)/.test(k)){if(k==="Enter"||k===" ")e.preventDefault();return;} /* a held key is one key */
  function key(a){var el=$('[data-a="'+a+'"]',ui);press(a,el,-99,-99,e.timeStamp);}
  if(k==="Escape"){e.preventDefault();if($(".sheet",over)&&$(".pop",over))$(".pop",over).remove();else if(over.firstChild)closeOver();else if(busy)press("pause",null,-99,-99,e.timeStamp);else pauseSheet();return;}
  if(over.firstChild)return;
  if(screen==="fight"){
    if(/^[0-9]$/.test(k)){var h=$$(".hand .w",ui)[k==="0"?9:+k-1];if(h)key(h.getAttribute("data-a"));e.preventDefault();return;}
    if(k==="Enter"&&!busy){var f=document.activeElement,fa=f&&f.getAttribute&&f.getAttribute("data-a")||"";if(lastPrev&&lastPrev.ok&&!/^(end|swallow|pause|vocab|said|marks|ex)/.test(fa)){e.preventDefault();key("say");}return;}
    if(k==="e"||k==="E"){key("end");return;}
    if(k==="s"||k==="S"){key("swallow");return;}
    if(k==="Backspace"&&line.length&&!busy){e.preventDefault();toggle(line[line.length-1]);return;}
  }
  if(busy){if(k==="Enter"||k===" "){e.preventDefault();hurry();}return;}
  if(screen==="map"&&/^Arrow(Left|Right)$/.test(k)){var R=E.reachable(S),i=R.indexOf(sel);sel=R[(i+(k==="ArrowRight"?1:R.length-1))%R.length];show("map");return;}
  if(screen==="choose"&&/^Arrow(Left|Right)$/.test(k)){var c=Object.keys(CH),j=c.indexOf(pick);run("ch:"+c[(j+(k==="ArrowRight"?1:3))%4]);return;}
  if(k==="Enter"&&(document.activeElement===document.body||!document.activeElement)){var b=$(".btn.big:not([disabled])",ui)||$(".btn[data-a=enter]",ui);if(b){e.preventDefault();key(b.getAttribute("data-a"));}}
});
var rz=0,lw=0,lh=0;function resized(){snap();var b=box();if(b.w===lw&&b.h===lh)return;lw=b.w;lh=b.h;pixel();if(!screen)return;clearTimeout(rz);rz=setTimeout(function re(){if(busy){rz=setTimeout(re,200);return;}if(screen==="intro"){stageH(box().h);return;}relayout();},120);}
/* the same screen again in a new size or a new font: no entrance, no jingle */
function relayout(){hn=-1;hintEl.innerHTML="";var y=($(".opts",ui)||{}).scrollTop;relay=true;try{show(screen);}finally{relay=false;}var o=$(".opts",ui);if(o&&y)o.scrollTop=y;hints();}
window.addEventListener("resize",resized);

/* ================= 9 start ================= */
window.__sen={tileW:tileW,get state(){return S;},act:act,get busy(){return busy;},get screen(){return screen;},get line(){return line.slice();},load:function(s){S=s;sync();line=[];sel=-1;return go(s.phase);},go:go,stage:ST};
function boot(){snap();lw=box().w;lh=box().h;pixel();floorPal(0);if(!E.newRun){ui.innerHTML='<section class="moment"><p class="quote">The words have not arrived.</p><div class="grow"></div></section>';return;}show("title");}
boot();
if(document.fonts&&document.fonts.ready){var fw=function(){mzC={};if(!screen||screen==="intro")return;if(busy){setTimeout(fw,200);return;}if(screen==="title"){fitLogo();paintAll();}else if(screen==="fight"&&$(".fight",ui))drawFight();else relayout();};document.fonts.ready.then(fw);
  /* the faces come late or never; the game does not wait for them */
  var gf=$("#gf"),lf=function(){gf.media="all";try{Promise.all([document.fonts.load('30px "Jersey 10"'),document.fonts.load('48px "Jacquard 24"')]).then(fw,noop);}catch(e){}};if(gf){gf.onload=lf;try{if(gf.sheet)lf();}catch(e){}}}
window.addEventListener("pagehide",function(){if(S&&screen!=="title"&&screen!=="choose")save();});
})();
