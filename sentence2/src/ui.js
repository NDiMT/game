/* UI: everything on top of the stage. Objects are painted pixel by pixel in the floor's four tones; the rules live in engine.js,
   the figures in things.js.   1 pixels  2 painters  3 helpers  4 screens  5 fight  6 cast  7 the show  8 sheets  9 input  10 start */
(function(){
"use strict";
var $=function(s,r){return (r||document).querySelector(s);},$$=function(s,r){return [].slice.call((r||document).querySelectorAll(s));};
var app=$("#app"),ui=$("#ui"),fx=$("#fx"),over=$("#over"),wipeEl=$("#wipe"),cvs=$("#stage"),live=$("#live");
var E=window.Engine||{},W=E.WORDS||{},CH=E.CHARS||{},MK=E.MARKS||{},FO=E.FOES||{},TH=window.Things||{};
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
 heart:"...........|.xxx...xxx.|xxxxx.xxxxx|xxooxxxxxxx|xxoxxxxxxxx|xxxxxxxxxxx|.xxxxxxxxx.|..xxxxxxx..|...xxxxx...|....xxx....|.....x.....",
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
 m_hash:"...xx..xx..|...xx..xx..|xxxxxxxxxxx|xxxxxxxxxxx|..xx..xx...|..xx..xx...|..xx..xx...|xxxxxxxxxxx|xxxxxxxxxxx|.xx..xx....|.xx..xx...."};
var icC={};
function icUrl(n,t,o){var k=palI+n+t+(o===undefined?"":o);if(icC[k])return icC[k];var a=(ICONS[n]||ICONS.close).split("|"),P=Px(11,11);
  a.forEach(function(r,y){for(var x=0;x<11;x++){if(r[x]==="x")P.r(x,y,1,1,t);else if(r[x]==="o")P.r(x,y,1,1,o===undefined?(t===3?2:t===0?1:0):o);}});return icC[k]=P.url();}
/* an icon straight into a painting, z times as big */
function glyph(P,n,x,y,z,t){(ICONS[n]||ICONS.close).split("|").forEach(function(r,j){for(var i=0;i<11;i++)if(r[i]==="x")P.r(x+i*z,y+j*z,z,z,t);});}
function ic(n,t,c){return '<i class="ic '+(c||"")+'" style="background-image:'+icUrl(n,t===undefined?3:t)+'"></i>';}

/* ================= 2 painters: size in drawn pixels -> picture ================= */
/* silhouettes of the five kinds: how far row y of a face of height f is cut in from the left and right */
/* silhouettes of the four kinds: how far row y of a face of height f is cut in from the left and right */
var CUT={
  noun:function(y,f){return [y===0||y===f-1?1:0,y===0||y===f-1?1:0];},
  verb:function(y,f){var a=[3,2,1],e=f-1-y,c=Math.max(a[y]||0,a[e]||0);return [c,c];},
  adj:function(y,f){var a=[1,0],c=Math.max(a[y]||0,a[f-1-y]||0);return [c+Math.round((f-1-y)*.1),c+Math.round(y*.1)];},
  joint:function(y,f){var a=[6,5,4,3,2,1],e=f-1-y,c=Math.max(a[y]||0,a[e]||0);return [c,c];}
};
var FACE_={noun:3,verb:2,adj:1,joint:0},RIM={noun:3,verb:3,adj:2,joint:3};
function sil(P,k,w,f,dx,dy,t,grow){var c=CUT[k];grow=grow||0;for(var y=0;y<f;y++){var i=c(y,f);P.r(i[0]+dx-grow,y+dy-grow,w-i[0]-i[1]+grow*2,1+grow*2,t);}}
var PAINT={
  /* a word. off: not now. limp: this doer cannot do that, the sort hangs like a wet cloth. struck: the censor was here */
  tile:function(P,k,st){var w=P.w-2,h=P.h-1,f=h-4,y,i,c=CUT[k]||CUT.noun,face=FACE_[k],rim=RIM[k];
    if(st==="limp"){var T=Px(P.w,P.h),x,d;PAINT.tile(T,k,"weak");for(x=0;x<P.w;x++){d=Math.round(Math.pow(x/P.w,1.6)*5)-1;P.g.drawImage(T.c,x,0,1,P.h-5,x,Math.max(0,d),1,P.h-5);}return;}
    P.g.save();P.g.translate(1,1);
    if(st==="off"){sil(P,k,w,f,0,2,0,1);sil(P,k,w,f,0,2,1);for(y=1;y<f-1;y++){i=c(y,f);P.d(i[0]+1,y+2,w-i[0]-i[1]-2,1,1-y/f*.35,1,0);}for(y=f-11;y<f-1;y++){i=c(y,f);P.r(i[0]+1,y+2,w-i[0]-i[1]-2,1,0);}i=c(0,f);P.r(i[0]+1,2,w-i[0]-i[1]-2,1,2);P.g.restore();return;}
    sil(P,k,w,f,0,0,0,1);sil(P,k,w,f,0,1,0,1);sil(P,k,w,f,0,2,0,1);
    for(y=0;y<f;y++){i=c(y,f);P.d(i[0],y+3,w-i[0]-i[1],1,.5,face>1?2:1,face>1?1:0);}
    sil(P,k,w,f,0,0,st==="weak"?1:rim);
    for(y=1;y<f-1;y++){i=c(y,f);var j0=Math.max(i[0],c(y-1,f)[0],c(y+1,f)[0]),j1=Math.max(i[1],c(y-1,f)[1],c(y+1,f)[1]);P.r(j0+1,y,w-j0-j1-2,1,st==="weak"?0:face);}
    if(st==="weak"){P.d(3,3,w-6,f-6,.4,1);P.g.restore();return;}
    if(k==="noun")P.d(2,f-7,w-4,6,function(x,y){return y*.4;},2);
    if(k==="verb"){P.r(4,1,w-8,1,3);P.d(3,f-7,w-6,6,function(x,y){return y*.5;},1);}
    if(k==="adj")for(y=2;y<f-2;y+=2){i=c(y,f);P.r(i[0]+2,y,2,1,2);P.r(w-i[1]-4,y,2,1,2);}
    if(k==="joint"){P.d(7,4,w-14,f-8,.18,1);P.r(0,f/2-3,3,6,3);P.r(w-3,f/2-3,3,6,3);}
    if(st==="struck"){for(y=2;y<f-2;y++){i=c(y,f);P.d(i[0]+2,y,w-i[0]-i[1]-4,1,.5,1,2);}var m=Math.round(f*.62);for(y=0;y<11;y++){var q0=(y*5+(y>>1))%3,q1=(y*7+3)%4;P.r(3+q0,m-5+y,w-6-q0-q1,1,0);}}
    P.g.restore();},
  /* the hole a word leaves in the case */
  sock:function(P,k){var w=P.w-2,f=P.h-5;P.g.save();P.g.translate(1,1);sil(P,k,w,f,0,2,1);P.g.translate(1,1);sil(P,k,w-2,f-2,0,2,0);P.d(3,f-5,w-8,3,.3,1);P.g.restore();},
  /* the corners round somebody who can be tapped */
  brk:function(P){var w=P.w,h=P.h;[[0,0,1,1],[w,0,-1,1],[0,h,1,-1],[w,h,-1,-1]].forEach(function(q){[[3,0],[1,3]].forEach(function(z,i){var L=13;for(var a=0;a<L;a++){var s=i?1:3,o=i?1:0;if(i&&(a<1||a>L-2))continue;P.r(q[0]+(q[2]>0?a:-a-1),q[1]+(q[3]>0?o:-o-s),1,s,z[1]);P.r(q[0]+(q[2]>0?o:-o-s),q[1]+(q[3]>0?a:-a-1),s,1,z[1]);}});});},
  /* the note a promise is written on, pinned over the head of whoever made it */
  pin:function(P,a){var w=P.w,h=P.h,m=a?Math.max(9,Math.min(w-9,Math.round(w*a/100))):w>>1,c=w>>1,i;step(P,0,3,w,h-8,1,0);step(P,1,4,w-2,h-10,1,3);for(i=0;i<5;i++){P.r(m-4+i,h-6+i,9-2*i,1,0);if(i<4)P.r(m-3+i,h-7+i,7-2*i,1,3);}P.r(c-2,0,5,6,0);P.r(c-1,1,3,4,2);P.r(c-1,1,2,1,3);},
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
  /* what somebody says out loud. ITS own is black */
  bubble:function(P,a){var w=P.w,h=P.h,f=h-8,i,m=w/2|0,F=a==="it"?0:3,R=a==="it"?3:0;step(P,0,0,w,f+1,4,0);step(P,1,1,w-2,f-1,4,R||F);if(R)step(P,2,2,w-4,f-3,3,F);
    for(i=0;i<7;i++){P.r(m-2,f-1+i,9-i,1,0);P.r(m-1,f-2+i,7-i,1,R||3);if(R&&i<6)P.r(m,f-3+i,5-i,1,F);}P.d(3,f-7,w-6,6,function(x,y){return y*.4;},F?2:1);},
  slip:function(P){var w=P.w,h=P.h;P.r(0,1,w,h-2,0);P.r(1,1,w-2,h-3,3);for(var x=1;x<w-1;x+=2)P.r(x,h-3,1,1,0);P.d(1,h-8,w-2,5,function(x,y){return y*.4;},2);},
  /* a scrap of paper torn out of somebody's book */
  scrap:function(P,n){var w=P.w,h=P.h,y,x;n=+n||0;for(y=0;y<h-3;y++){var a=((y*7+n*5+((y/3)|0)*5)%7)>>1,b=((y*5+n*3+((y/4)|0)*3)%9)>>1;P.r(a,y+2,w-a-b,1,0);P.r(a,y,w-a-b,2,3);}
    P.d(4,h-9,w-8,5,function(x,y){return y*.35;},2);P.d(w-16,2,12,h-6,function(x){return x*.4;},2);if(n<9){for(y=3;y<h-6;y+=3)P.r(58,y,1,2,2);}},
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

/* a row of teeth is a life bar. Whole teeth, one chipped tooth, bare gum. Hatched = about to go. */
function teeth(cv,o){if(!cv)return;var W2=Math.ceil(cv.offsetWidth/U),H=Math.ceil(cv.offsetHeight/U);if(!W2)return;
  var key=[palI,W2,H,o.hp,o.max,o.loss].join();if(cv._k===key)return;cv._k=key;
  var P=Px(W2,H),N=Math.max(8,Math.min(o.max,Math.round(W2/14)))*Math.max(1,Math.round(W2/Math.max(8,o.max)/26)),gum=o.up?Math.max(5,H-16):6,L=Math.min(14,H-gum),i,x;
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
  cv.width=P.c.width;cv.height=P.c.height;cv.getContext("2d").drawImage(P.c,0,0);}

/* ================= 3 helpers ================= */
function esc(s){return String(s===undefined||s===null?"":s).replace(/[&<>"']/g,function(c){return {"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c];});}
/* in a fight against IT the word IT is always the boss, and looks it */
function boss(){return !!(S&&S.foe&&S.foe.isIt);}
function itx(t,on){var h=esc(t);return on===false||on===undefined&&!boss()?h:h.replace(/\bIT\b/g,'<i class="it">IT</i>');}
/* names are written like sentences, everywhere */
function title(s){s=String(s||"").toLowerCase();return s.charAt(0).toUpperCase()+s.slice(1);}
function low(s){return String(s||"").toLowerCase();}
/* a blackletter I looks like a J when it stands first, so the imp gets an article */
function fname(f){f=f||{};var id=f.fid||f.id;if(/^it/.test(id||""))return "it";var n=title(f.name||"It");return f.hard?"Angry "+low(n):id==="imp"?"The imp":n;}
function nameTag(f){return f.hard?'<small class="ang">Angry</small>'+esc(low(f.name)):esc(fname(f));}
/* storage can be blocked (private windows, sandboxed frames): then the page itself remembers until it closes */
var mem={},stored=true;try{localStorage.setItem("sen_try","1");localStorage.removeItem("sen_try");}catch(e){stored=false;}
function ls(k,v){if(v===undefined){try{var q=localStorage.getItem(k);if(q!==null)return q;}catch(e){}return k in mem?mem[k]:null;}
  if(v===null)delete mem[k];else mem[k]=String(v);try{if(v===null)localStorage.removeItem(k);else localStorage.setItem(k,v);}catch(e){}return null;}
function word(t){return W[t]||{w:t,kind:"noun",text:"",rarity:1};}
/* the little pictures. kind: icon (a noun, 20 x 20) or glyph (a sign, 13 x 13). gone: every other pixel is missing */
var picC={};
function pic(kind,n,z,tone,gone,back){if(!TH[kind])return "";var k=[palI,kind,n,z,tone,gone,back].join();if(k in picC)return picC[k];
  var o={scale:1};if(tone!==undefined)o.tone=tone;if(back!==undefined&&back!==null)o.edge=back;var c=null;try{c=TH[kind](n,o);}catch(e){}if(!c)return picC[k]="";
  var q=document.createElement("canvas"),g=q.getContext("2d"),x,y;q.width=c.width;q.height=c.height;g.drawImage(c,0,0);
  if(gone)for(y=0;y<q.height;y++)for(x=y&1;x<q.width;x+=2)g.clearRect(x,y,1,1);
  return picC[k]='<i class="pic" style="width:'+q.width*z+"px;height:"+q.height*z+"px;background-image:url("+q.toDataURL()+')"></i>';}
function sign(n,z,tone,gone,back){return pic("glyph",n,z||2,tone===undefined?3:tone,gone,back);}
/* what is printed on a tile above the word */
var SIGN={ENORMOUS:"soft",AND:"quote",SECRET:"secret",ANGRY:"angry"};
function pict(t,z,st){var d=word(t),k=d.kind,off=st==="limp"||st==="struck";if(k==="noun")return st==="off"?dimIcon(t,z):pic("icon",t,z,undefined,off);
  return sign(SIGN[t]||d.nat||t,z,off||st==="off"?2:FACE_[k]>1?0:3,off);}
/* a noun that does not fit just now: the same picture, one tone down */
var dimC={};
function dimIcon(t,z){var k=palI+t+z;if(k in dimC)return dimC[k];var o=null;try{o=TH.icon(t,{scale:1});}catch(e){}if(!o)return dimC[k]="";
  var q=document.createElement("canvas"),g=q.getContext("2d"),i,j,d,m=pal.map(function(h){return [1,3,5].map(function(n){return parseInt(h.substr(n,2),16);});});q.width=o.width;q.height=o.height;g.drawImage(o,0,0);d=g.getImageData(0,0,q.width,q.height);
  for(i=0;i<d.data.length;i+=4){if(!d.data[i+3])continue;for(j=3;j>0;j--)if(d.data[i]===m[j][0]&&d.data[i+1]===m[j][1])break;j=j===3?2:j===2?1:0;d.data[i]=m[j][0];d.data[i+1]=m[j][1];d.data[i+2]=m[j][2];}
  g.putImageData(d,0,0);return dimC[k]='<i class="pic" style="width:'+q.width*z+"px;height:"+q.height*z+"px;background-image:url("+q.toDataURL()+')"></i>';}
var KIND={noun:"thing",verb:"verb",adj:"adjective",joint:"joint"};
/* one word as a sort. o: tag id a lab cls st(off limp struck) p(sock) cnt badge z */
function tile(t,o){o=o||{};var d=word(t),tag=o.tag||"span",st=o.st||"";
  return "<"+tag+' class="w '+(o.cls||"")+(st?" "+st:"")+'" data-k="'+d.kind+'" data-w="'+esc(t)+'"'+(o.id!==undefined?' data-id="'+o.id+'"':"")+(o.a?' data-a="'+o.a+'"':"")+
    ' data-p="'+(o.p||"tile")+":"+d.kind+(st?":"+st:"")+'"'+(tag==="button"?' type="button" aria-label="'+esc(low(t)+", "+KIND[d.kind]+(o.lab?", "+o.lab:""))+'"':"")+(st==="off"?' aria-disabled="true"':"")+">"+
    pict(t,o.z||2,st)+'<span class="rest">'+esc(t)+"</span>"+(o.cnt>1?'<span class="cnt">'+o.cnt+"</span>":"")+(o.badge||"")+"</"+tag+">";}
function btn(a,t,o){o=o||{};return '<button type="button" class="btn '+(o.c||"")+'" data-a="'+a+'" data-p="'+(/big/.test(o.c||"")?"big":"btn")+(o.off?":off":"")+'"'+(o.off?" disabled":"")+(o.lab?' aria-label="'+esc(o.lab)+'"':"")+">"+t+"</button>";}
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
var SN={lift:"unplace",hurt:"hit",grown:"armor",guard:"armor",clank:"armor",die:"bighit",mark:"reward",take:"reward",home:"love",slam:"bighit",rise:"itrise",step:"door",bury:"dig",unsay:"strike",open:"tap",close:"tap",slur:"swallow",swallowing:"tap",deny:"stuck",voice:"say",it:"itsay",draw:"",
  burns:"burn",drowns:"drown",eats:"chomp",cuts:"cut",breaks:"snap",buries:"dig",loves:"love",hates:"hate",marries:"wed",kisses:"kiss",become:"turn",becomes:"turn",steals:"steal"};
function au(){return window.Sfx||null;}
function snd(n,x){var a=au();if(!a||!opt.sound)return;n=SN[n]===undefined?n:SN[n];if(n==="hit"&&x>=7)n="bighit";if(n)try{a.play(n,x);}catch(e){}}
var track=null;
function music(n,i){track=n==="map"||n==="fight"||n==="room"?ROOM[i||0]:n==="it"?"it":n==="title"||n==="won"?"title":null;var a=au();if(a)try{a.music(opt.music?track:null);}catch(e){}}
function audioOpt(){var a=au();if(a)try{a.mute(!opt.sound&&!opt.music);a.music(opt.music?track:null);}catch(e){}}

/* stage */
var ST=window.Stage?Stage.create(cvs,{pixel:2,palette:pal}):{ok:false},noop=function(){};
["set","preload","hit","attack","speak","die","shake","palette","frame","pixel","pause","resume"].forEach(function(k){if(!ST[k])ST[k]=noop;});
if(!ST.ok)cvs.className="off";
var stKey="",stH=0,frameO={top:0,bot:0};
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
  sw("--d0",2,function(P){P.r(0,0,1,1,0);P.r(1,1,1,1,0);});sw("--d1",2,function(P){P.r(0,0,1,1,1);});sw("--d2",8,function(P){P.d(0,0,8,8,.2,2);});sw("--d3",2,function(P){P.r(0,0,2,2,1);P.r(0,0,1,1,2);P.r(1,1,1,1,2);});
  sw("--d12",2,function(P){P.r(0,0,1,1,1);P.r(1,1,1,1,2);});
  var FD=Px(8,12);FD.d(0,0,8,12,function(x,y){return y*1.05;},0);r.setProperty("--fade",FD.url());
  if(!ST.ok)r.setProperty("--sk",icUrl("skull",2,0));
  if(TH.palette)TH.palette(pal);ST.palette(pal);wipes=[1,2,3,4,5,6].map(function(k){var P=Px(8,8);P.d(0,0,8,8,k/6,0);return P.url();});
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
var S=null,D=null,screen="",line=[],busy=false,fast=false,sel=-1,picked=-1,queued=[],acting="",relay=false,foeSeen="",pv=null,best=null,learned=[];
var SAVE="sen_save3";
function save(){if(!S)return;if(S.phase==="won"||S.phase==="lost")ls(SAVE,null);else ls(SAVE,JSON.stringify(S));}
function load(){try{var s=JSON.parse(ls(SAVE)||"null");if(!s||s.v!==3||!CH[s.char]||!s.me||!(s.me.hp>0)||!s.map||!Array.isArray(s.map.rows)||s.map.rows.length!==6)return null;
  if(["map","fight","reward","well","grave","booth"].indexOf(s.phase)<0)return null;
  function words(a){return Array.isArray(a)&&a.every(function(v){return v&&W[v.w];});}
  function num(o,l){return l.split(" ").every(function(k){return typeof o[k]==="number"&&isFinite(o[k]);});}
  if(!words(s.vocab)||!s.vocab.length||!words(s.hand)||!words(s.draw)||!words(s.disc)||typeof s.map.row!=="number"||(s.phase==="fight"&&!s.fx)||!num(s.me,"hp max fire")||[0,1,2].indexOf(s.floor)<0)return null;
  if(!Array.isArray(s.marks)||s.marks.some(function(m){return !MK[m];})||!Array.isArray(s.heard)||!Array.isArray(s.past)||!s.stats||!s.stats.best)return null;
  s.heard.concat(s.past).forEach(function(h){E.back(s,h);});
  if(s.phase==="fight"){if(!s.foe||!num(s.foe,"hp max fire turn")||!words(s.room))return null;if(!E.intent(s))return null;E.next(s,[]);E.act(JSON.parse(JSON.stringify(s)),{t:"hush"});}
  if(s.phase==="reward"&&(!s.reward||!Array.isArray(s.reward.words)||!Array.isArray(s.reward.marks)||!Array.isArray(s.reward.home)))return null;
  return s;}catch(e){return null;}}
/* what is on the table right now. S is already in the future while an act is being played */
function sync(){if(!S)return;D={me:copy(S.me),foe:S.foe?copy(S.foe):D&&D.foe||null,hand:S.hand.slice(),heard:S.heard.length};}
function copy(o){var r={},k;for(k in o)r[k]=o[k];return r;}

/* ================= 4 screens ================= */
var FULL={map:1};
function show(name){if(name!==screen)queued=[];screen=name;app.setAttribute("data-screen",name);app.classList.toggle("still",relay);fx.innerHTML="";
  var H=box().h;frameO={top:0,bot:0};
  if(name!=="fight"){stageH(H);castOff();}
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

function seals(max){var L=S.marks,n=max&&L.length>max?max-1:L.length;return L.slice(0,n).map(function(m){return '<span class="mk" data-m="'+m+'" data-p="seal:'+m+'"></span>';}).join("")+(n<L.length?'<b class="more">+'+(L.length-n)+"</b>":"");}
function mineTx(m){return m?"MY "+(m.adj?m.adj+" ":"")+m.w:"";}
function selfbar(){var n=S.heard.length;return '<div class="selfbar"><span class="hp">'+ic("heart")+S.me.hp+"<small>/"+S.me.max+"</small></span>"+
  (S.mine?'<button type="button" class="mineb" data-a="mine" aria-label="With you: '+esc(low(mineTx(S.mine)))+'">'+pic("icon",S.mine.w,2)+"</button>":"")+
  '<button type="button" data-a="marks" aria-label="Your marks: '+(S.marks.map(function(m){return low(MK[m].name);}).join(", ")||"none")+'"'+(S.marks.length>2?' class="pack"':"")+">"+(S.marks.length?seals(box().w<560?5:0):'<span class="dim nomk">no marks</span>')+"</button>"+
  '<button type="button" data-a="said" aria-label="What IT has heard: '+n+' sentences">'+ic("ear")+n+"</button>"+
  '<button type="button" data-a="vocab" aria-label="Your vocabulary: '+S.vocab.length+' words">'+ic("book")+S.vocab.length+"</button></div>";}
var LINES=["Careful. It listens.","Say something. I will.","Mind your words. I do.","Go on. I am all ears. Somebody has to be.","You again. In your own words, please."];
/* what each of them would say, on a scrap of paper */
var SAMPLE={orator:"THE RIVER DROWNS THE BATS AND KISSES ME.",liar:"THE CROW EATS THE IMP BECAUSE IT OWES ME MONEY.",drunk:"THE WIDOW No. THE WITCH KISSES THE HOUND.",mute:"THE WOLF EATS THE SLIME WHENEVER IT EATS."};
var SCREEN={
  title:function(){floorPal(0);var sv=load(),n=parseInt(ls("sen_runs")||"0",10)||0,b=box();stage("title","skull");
    var logo=b.w>=700?(b.h<760?136:180):b.w<375?100:120;
    frameO={top:logo+42,bot:(sv?296:232)+(b.h<700?-10:0),tall:2.0,wide:b.w<700?1.95:2.2,y0:.12,mid:.35};
    ui.innerHTML='<section class="title'+(b.w>=700&&b.h<900?" short":"")+'"><h1 class="logo" aria-label="Sentence">'+"Sentence".split("").map(function(c,i){return '<span aria-hidden="true" style="animation-delay:'+(i*60+(i%3)*30)+'ms">'+c+"</span>";}).join("")+"</h1>"+
      '<p class="sub"><span class="cap">Whatever you say comes true.</span></p><div class="grow"></div>'+
      '<p class="say"><span class="cap">'+esc(LINES[n?(n%(LINES.length-1))+1:0])+'</span></p><div class="go">'+
      (sv?btn("continue","Continue",{c:"big"})+btn("new","Speak from the beginning"):btn("new","Speak",{c:"big"}))+
      '<div class="row">'+btn("how","How it works")+btn("pause","Settings")+"</div></div>"+
      '<p class="runs"><span class="cap dim">'+(n?(n===1?"You have been heard once.":"You have been heard "+n+" times."):"Nobody has heard you yet.")+"</span></p></section>";
    fitLogo();music("title");if(!relay)setTimeout(function(){if(screen==="title"){ST.speak(1400);snd("voice",3);}},900);},
  choose:function(){floorPal(0);if(!CH[pick])pick="orator";var ids=Object.keys(CH),c=CH[pick],i=ids.indexOf(pick);
    ui.innerHTML='<section class="choose"><div class="hd"><h1><span class="cap bl">Who speaks?</span></h1>'+ibtn("title","close","Back")+"</div>"+
      '<button type="button" class="arr l" data-a="ch:'+ids[(i+3)%4]+'" aria-label="Previous speaker">'+ic("left",3,"x2")+'</button><button type="button" class="arr r" data-a="ch:'+ids[(i+1)%4]+'" aria-label="Next speaker">'+ic("right",3,"x2")+"</button>"+
      '<div class="card"><h2 class="nm">'+esc(title(c.name))+'</h2><p class="q">\u201C'+esc(c.line)+'\u201D <span class="lf" aria-label="'+c.life+' life">'+ic("heart",2)+c.life+'</span></p><p class="rule" data-p="frame:hot">'+esc(c.rule)+"</p>"+
      '<p class="sample" data-p="paper">'+inked(SAMPLE[pick])+"</p>"+
      '<div class="thumbs">'+ids.map(function(k){return '<button type="button" data-a="ch:'+k+'" data-p="thumb'+(k===pick?":on":"")+'" aria-label="'+esc(title(CH[k].name))+'" aria-pressed="'+(k===pick)+'"><canvas data-por="'+k+',38,38"></canvas></button>';}).join("")+"</div>"+
      btn("begin","Speak",{c:"big"})+"</div></section>";
    var y=rel($(".card",ui)).y;$$(".arr",ui).forEach(function(a){a.style.height=y-40+"px";a.style.top="40px";});
    stageH(y+10);frameO={top:58,bot:44};stage("title",pick);},
  map:function(){floorPal(S.floor);var R=E.reachable(S);if(R.indexOf(sel)<0)sel=R[0];drawMap(R);music("map",S.floor);
    var row=S.map.rows[S.map.row+1]||[];row.forEach(function(n,i){if(R.indexOf(i)>=0){if(n.foe){ST.preload(ROOM[S.floor],n.foe);ST.preload(ROOM[S.floor],S.char);}else ST.preload(n.type==="word"?"wordroom":n.type,"");}});
    if(R.some(function(i){return row[i]&&row[i].foe;}))ST.preload(ROOM[S.floor],"");},
  fight:fightScreen,reward:rewardScreen,well:wellScreen,grave:graveScreen,booth:boothScreen,intro:introScreen,clear:clearScreen,won:wonScreen,lost:lostScreen
};
/* a sentence as the paper prints it: the words you own are type, the small ones print themselves */
var SMALL=/^(THE|A|AN|MY|ITS|HIS|HER|THEIR|YOUR|FROM|IT|ME|I|YOU|HIM|THEM|WE|US|No)\.?$/;
function inked(t){return String(t).split(" ").map(function(w){var m=/^(.*?)([.,]*)$/.exec(w);return SMALL.test(w)?'<span class="sm">'+esc(w)+"</span>":'<span class="pw">'+esc(m[1])+"</span>"+(m[2]?'<span class="sm">'+m[2]+"</span>":"");}).join(" ");}
/* the biggest crisp size of the blackletter at which a name still stands on one line */
function fitHuge(){$$(".huge.one",ui).concat($$(".slain b",fx)).forEach(function(e){var z=[120,96,72,60,48,42],i=box().w<700?box().h<720?2:1:0,m=box().w-36;for(;i<z.length;i++){e.style.fontSize=z[i]+"px";e.style.lineHeight=Math.round(z[i]*.86)+"px";if(e.scrollWidth<=m)break;}});}
/* a wider fallback font must not push the name off the screen */
function fitLogo(){var l=$(".logo",ui);if(!l)return;l.style.fontSize="";var w=Math.max(l.offsetWidth,l.scrollWidth),m=box().w-12;if(w>m)l.style.fontSize=Math.floor(parseFloat(getComputedStyle(l).fontSize)*m/w)+"px";}
var pick=ls("sen_char")||"orator";

/* ---- the tower ---- */
var ROOMT={word:["Lectern","Four words. Take one."],well:["Well","Drink, or grow."],grave:["Grave","Bury up to two words for good."],booth:["Confession","Unsay up to three things IT has heard."]};
function roomText(n){if(n.type==="it")return ["IT",S.heard.length?"It has "+S.heard.length+" of your sentences.":"It has heard nothing. It will manage."];
  if(n.type==="fight"||n.type==="hard"){var f=FO[n.foe]||{name:"Something",trick:""};return [fname({name:f.name,id:"",hard:n.type==="hard"}),(n.type==="hard"?"Pays a mark. ":"")+f.trick];}
  return ROOMT[n.type]||["Room",""];}
function drawMap(R){var b=box(),w=b.w>>1,sb=parseInt(getComputedStyle(app).getPropertyValue("--x"),10)||0,m=S.map;
  ui.innerHTML='<section class="map"><div class="scr"><div class="twr"><canvas></canvas><div class="nodes"></div></div></div><header class="hd"><h1>'+esc(FNAME[S.floor])+"</h1>"+ibtn("pause","pause","Pause")+"</header>"+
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
    face(n.foe,w,h,on?pal:[pal[0],pal[1],pal[1],pal[2]],n.type==="it"?Math.min(1,S.heard.length/12):n.type==="hard"?1:0,function(c){inside(function(){P.g.drawImage(bg,x,y);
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
  if(n.foe)face(n.foe,36,38,pal,n.type==="it"?Math.min(1,S.heard.length/12):hard?1:0,put);else{var P=Px(36,38);P.d(0,0,36,38,function(a,b){return b*.8;},1);thing(P,n.type,18,35,3,2);P.r(0,35,36,1,2);put(P.c);}}


/* ---- rooms with a choice ---- */
function place(room,cre,o){o=o||{};floorPal(S.floor);
  ui.innerHTML='<section class="place '+(o.c||"")+'"><div class="top">'+(o.bar?"":ibtn("vocab","book","Your vocabulary"))+ibtn("pause","pause","Pause")+'</div><div class="panel"><div class="edge" data-p="edge"></div>'+o.html+"</div></section>";
  var op=$(".opts",ui);if(op)op.classList.toggle("ov",op.scrollHeight>op.clientHeight+3);
  var y=rel($(".panel",ui)).y;stageH(Math.max(180,y+8));frameO={top:o.top||20,bot:24,tall:o.tall||2.45,wide:o.tall?2.1:2.5,y0:o.y0||0};stage(room,cre||"",o.grow);}
/* a figure on its own little stand, for lists */
function figure(w,adj,z){z=z||2;var c=TH.canvas&&TH.canvas(w,{state:NATST[adj]||"",scale:1,halo:true}),q=TH.size&&TH.size(w);if(!c||!q)return "";
  var k=document.createElement("canvas"),W0=Math.min(c.width,q.w+16),H0=q.h+q.up+14,C=TH.CELL||{x:c.width/2,y:c.height-4};k.width=W0;k.height=H0;k.getContext("2d").drawImage(c,Math.round(W0/2-C.x),H0-C.y-3);
  return '<i class="pic fig" style="width:'+W0*z+"px;height:"+H0*z+"px;background-image:url("+k.toDataURL()+')"></i>';}
/* words first, then who comes along, then the mark */
function rewardScreen(){floorPal(S.floor);var r=S.reward,f=r.from,word1=f==="word",foe=S.lastFoe||{},step=r.words.length?"w":r.home.length?"h":"m",h="",lead,skip,name=fname({id:foe.id,name:foe.name});
  var head=word1?"Lectern":step==="h"?(r.home.length>1?"Who follows you home?":"Somebody follows you home"):step==="m"?"Take a mark":f==="it"?"Silence, at last":name+(foe.id==="bats"?" stop":" stops");
  if(step==="w"){lead=word1?"Somebody left words here. Take one.":f==="it"?"Take a word of its own.":"Take one word. The rest are lost.";skip=["skipw","No, thank you"];
    h=r.words.map(function(w,i){return '<button type="button" class="opt scrap" data-p="scrap:'+i+'" data-a="take:'+i+'"><span class="side">'+tile(w)+'</span><span class="tx">'+esc(word(w).text)+"</span></button>";}).join("");}
  else if(step==="h"){lead=S.mine?"Instead of "+low(mineTx(S.mine)).replace(/^my/,"your")+".":"It will stand by you in every fight, for as long as it lasts.";skip=["skiph",S.mine?"Keep "+low(S.mine.w):"Go alone"];
    h='<div class="homes n'+r.home.length+'">'+r.home.map(function(q,i){return '<button type="button" class="opt home" data-p="frame:hot" data-a="home:'+i+'"><span class="figb">'+(short()&&r.home.length>2?pic("icon",q.w,4):figure(q.w,q.adj))+"</span><h3>"+esc(mineTx({w:q.w,adj:q.adj}))+"</h3><small>"+esc(word(q.w).text)+"</small></button>";}).join("")+"</div>";}
  else{lead="It changes how you say everything.";skip=["skip","No, thank you"];
    h=r.marks.map(function(m,i){var d=MK[m];return '<button type="button" class="opt" data-p="frame:hot" data-a="mark:'+i+'"><span class="side"><span class="mk big" data-p="seal:'+m+'"></span></span><span class="tx"><h3>'+esc(title(d.name))+"</h3>"+esc(d.text)+"</span></button>";}).join("");}
  if(!best){try{var b0=JSON.parse(ls("sen_best")||"null");if(b0&&b0.seed===S.seed)best=b0;}catch(e){}}
  var q=!word1&&step==="w"&&best&&best.text?'<button type="button" class="best" data-a="poster" data-p="slip"><small>'+(best.kill?"Its last words were yours":"You really said that")+"</small><b>\u201C"+esc(best.text)+".\u201D</b></button>":"";
  place(word1?"wordroom":ROOM[S.floor],word1?"":S.char,{y0:word1?0:.32,tall:word1?2.8:2.12,top:word1?6:20,html:'<h1 class="'+(head.length>18?"long":"")+'">'+esc(head)+'</h1><p class="lead">'+esc(lead)+"</p>"+q+'<div class="opts">'+h+'</div><div class="foot">'+btn(skip[0],skip[1])+"</div>"+selfbar(),bar:1,c:"rew"});
  music(word1?"room":"map",S.floor);if(!word1&&!relay&&step==="w")ST.speak(700);}
/* the line of the fight, big enough to keep */
function posterSheet(o){o=o||best;if(!o)return;openT=performance.now();var t=o.text+".",ns=[];o.text.split(" ").forEach(function(w){var n=Object.keys(W).filter(function(k){return W[k].kind==="noun"&&w===k;})[0];if(n&&ns.indexOf(n)<0)ns.push(n);});
  over.innerHTML='<div class="poster" data-a="close" role="dialog" aria-label="'+esc(o.text)+'"><canvas class="por"></canvas><div class="figs">'+ns.slice(0,4).map(function(n){return figure(n,(o.adj||{})[n],(ns.length<2?4:3)-(short()&&!wide()?1:0));}).join("")+'</div><p class="txt">\u201C'+itx(t,/^it/.test(o.at||""))+'\u201D</p><p class="to">'+esc((/^it/.test(o.at||"")?"Said to IT":"Said to the "+low((FO[o.at]||{}).name))+". "+FNAME[o.floor||0]+".")+'</p><p class="by">Sentence</p></div>';
  app.classList.add("postered");var c=$(".por",over),b=box(),w=Math.min(b.w,700)>>1,h=Math.round(b.h*.46)>>1;c.width=w;c.height=h;c.style.width=w*2+"px";c.style.height=h*2+"px";
  var P=Px(w,h);P.d(0,0,w,h,function(x,y){var u=x-.5,v=y-.55;return .6-(u*u*1.2+v*v)*2.4;},1);c.getContext("2d").drawImage(P.c,0,0);portrait(S&&S.char||pick,w,h,{frame:[2.35,.12,0,0]},function(s){if(s&&c.isConnected)c.getContext("2d").drawImage(s,0,0);});
  fitText($(".txt",over),[80,60,40,30],b.h*.36);paintAll(over);gate();snd("slam");}
/* the largest of these sizes at which a text still fits its height */
function fitText(e,z,h){for(var i=0;i<z.length;i++){e.style.fontSize=z[i]+"px";e.style.lineHeight=Math.round(z[i]*.92)+"px";if(e.scrollHeight<=h+1&&e.scrollWidth<=e.clientWidth+1)return z[i];}return z[z.length-1];}
function wellScreen(){floorPal(S.floor);var T=E.TUNE||{},n=Math.min(S.me.max-S.me.hp,Math.ceil(S.me.max*(T.heal&&T.heal.well||.4))),g=T.grow||3;
  place("well","",{html:'<h1>The well</h1><p class="lead">It answers in your voice. You have '+S.me.hp+" of "+S.me.max+' life.</p><div class="opts">'+
    '<button type="button" class="opt" data-p="frame" data-a="heal"><span class="side gl">+'+n+'</span><span class="tx"><h3>Drink</h3>'+(n?"Life back, now.":"You are not thirsty.")+"</span></button>"+
    '<button type="button" class="opt" data-p="frame" data-a="grow"><span class="side gl">+'+g+'</span><span class="tx"><h3>Grow a tooth</h3>Your life can reach '+(S.me.max+g)+". For good.</span></button></div>"+'<div class="foot">'+btn("leave","Walk on")+"</div>"});music("room",S.floor);}
function graveScreen(){floorPal(S.floor);var v=sorted(S.vocab);
  place("grave","",{html:"<h1>The grave</h1>"+'<p class="lead">'+(S.left>0?"Bury a word and never say it again. "+S.left+" left.":"That is enough digging.")+'</p><div class="opts"><div class="wgrid">'+
    v.map(function(x){var ok=E.canAct(S,{t:"bury",id:x.id});return tile(x.w,{tag:"button",id:x.id,a:ok?"bury:"+x.id:"nob",cls:graveSel===x.id?"on":"",st:ok?"":"off"});}).join("")+"</div></div>"+
    '<div class="foot">'+(graveSel&&S.left>0?btn("dig","Bury "+esc(wOf(graveSel))):"")+btn("leave",S.left>0?"Leave":"Walk on")+"</div>"});music("room",S.floor);}
var graveSel="";function wOf(id){var h=S.vocab.filter(function(x){return x.id===id;})[0];return h?h.w:"";}
var ORD={noun:0,verb:1,adj:2,joint:3};
function sorted(a){return a.slice().sort(function(x,y){return ORD[word(x.w).kind]-ORD[word(y.w).kind]||(x.w<y.w?-1:x.w>y.w?1:0);});}
/* how a sentence of mine will sound when IT says it */
function backText(h){try{return E.back(S,h);}catch(e){return h.text||"";}}
function boothScreen(){floorPal(S.floor);place("booth","",{html:'<h1>Confession</h1><p class="lead">'+(!S.heard.length?"You have said nothing. Admirable.":S.left>0?"Unsay it, and IT never heard it. "+S.left+" left.":"You are forgiven. Mostly.")+'</p><div class="opts">'+
    S.heard.map(function(x,i){return '<button type="button" class="opt scrap sent" data-p="scrap:'+(9+i%5)+'" '+(S.left>0?'data-a="unsay:'+i+'"':"disabled")+'><span class="tx"><span class="dim">You said that to the '+esc(low((FO[x.at]||{}).name))+". IT will say:</span><h3>"+edited(x.text,backText(x))+"</h3></span>"+ic("close",S.left>0?0:2)+"</button>";}).join("")+"</div>"+
    '<div class="foot">'+btn("leave",S.left>0&&S.heard.length?"Leave":"Walk on")+"</div>"});music("room",S.floor);}
/* my sentence with ITS corrections: what it changed is struck through and written over. big: every part can be shown on its own */
function edited(a,b,big){var A=String(a||"").replace(/\.$/,"").split(" ").filter(Boolean),B=String(b).replace(/\.$/,"").split(" ").filter(Boolean),n=A.length,m=B.length,i,j,L=[],out=[],o=[],w=[];
  function q(t,c){return big?'<span class="'+(c||"k")+'">'+esc(t)+"</span>":esc(t);}
  for(i=0;i<=n;i++){L.push([]);for(j=0;j<=m;j++)L[i][j]=0;}
  for(i=n-1;i>=0;i--)for(j=m-1;j>=0;j--)L[i][j]=A[i]===B[j]?L[i+1][j+1]+1:Math.max(L[i+1][j],L[i][j+1]);
  function flush(){if(o.length)out.push(big?o.map(function(t){return "<s>"+esc(t)+"</s>";}).join(" "):"<s>"+esc(o.join(" "))+"</s>");if(w.length)out.push('<b class="ov">'+esc(big?written(w.join(" "),out.length):w.join(" "))+"</b>");o=[];w=[];}
  i=j=0;while(i<n||j<m){if(i<n&&j<m&&A[i]===B[j]){flush();out.push(q(A[i]));i++;j++;}else if(j>=m||i<n&&L[i+1][j]>=L[i][j+1])o.push(A[i++]);else w.push(B[j++]);}
  flush();return out.join(" ");}

/* blackletter capitals are pretty, but nobody can read a row of them */
function written(t,mid){t=t.toLowerCase().replace(/\bi\b/g,"I").replace(/\bit\b/g,"IT");return mid&&t!=="you"?t:t.charAt(0).toUpperCase()+t.slice(1);}

/* ---- big moments ---- */
function lastWords(){return learned.length?learned:(S.foe.lines||[]).map(function(l){return l.text;});}
function introScreen(){floorPal(S.floor);frameO={top:56,bot:short()?[210,220,250][S.floor]:[240,270,310][S.floor],tall:2.45,wide:2.5,mid:.3};stKey="";
  ui.innerHTML='<section class="moment"><div class="rise"></div><p class="note" style="top:calc(var(--st) + 24px)"><span class="cap">'+(learned.length?"Everything you said here":"You said almost nothing. IT made do.")+'</span></p><p class="tally" aria-hidden="true"></p></section>';
  stage(ROOM[S.floor],"");music("none");}
async function intro(){busy=true;fast=false;
  var r=$(".rise",ui),f=S.foe,b=box(),l=lastWords().slice(-14),cy=Math.round(b.h*.46),cnt=$(".tally",ui),i;
  /* every sentence of the floor comes out of the dark and is counted */
  if(!still)for(i=0;i<l.length&&!fast;i++){var s=document.createElement("span");s.setAttribute("data-p","slip");s.textContent=l[i];if(l[i].length>34)s.className="lg";
    var side=i%2?1:-1,y=[.86,.7,.94,.78][i%4]*b.h;s.style.top=y+"px";s.style.setProperty("--dy",(cy-y)+"px");r.appendChild(s);s.style.setProperty("--dx",side*Math.max(0,Math.min(b.w*(.14+.09*(i%3)),b.w/2-8-s.offsetWidth/2))+"px");paintAll(r);snd("learn");if(cnt){cnt.textContent=i+1;cnt.classList.remove("tick");void cnt.offsetWidth;cnt.classList.add("tick");}
    if(i>2)ST.shake(.15+i*.05);await wait(Math.max(150,2300/l.length*(1.25-.5*i/l.length)));}
  await wait(620);if(cnt)cnt.textContent=learned.length||l.length;
  /* the lights go out */
  try{if(!still&&!fast&&ST.ok){snd("steal");$$(".note,.tally",ui).forEach(function(q){q.remove();});r.innerHTML="";ST.palette([pal[0],pal[0],pal[0],pal[1]]);await wait(520);}
    stKey="";stage(ROOM[S.floor],f.fid,growIt());snd("rise");
    if(!still&&!fast&&ST.ok){await wait(260);for(i=0;i<2&&!fast;i++){ST.palette([pal[3],pal[2],pal[1],pal[0]]);shake(i+2);await wait(60);ST.palette(i<1?[pal[0],pal[0],pal[1],pal[2]]:pal);await wait(90);}}
  }finally{ST.palette(pal);}
  star(b.w/2,cy,Math.min(b.w,700)*.62,200);ST.shake(1);
  await wait(ST.ok?650:200);
  var sec=$(".moment",ui);if(!sec){busy=false;return;}
  var made=f.made||[],n=learned.length;
  sec.innerHTML='<div class="grow"></div><h1 class="huge one name" aria-label="It">'+"it".split("").map(function(c,j){return '<span aria-hidden="true" style="animation-delay:'+j*90+'ms">'+c+"</span>";}).join("")+'</h1><p class="quote"><span class="cap">'+esc((FO[f.fid]||{}).hello||"It knows you.")+"</span></p>"+
    (made.length?'<div class="made">'+made.map(function(w){return '<span>'+figure(w,"",2)+"</span>";}).join("")+'</div><p style="margin:0 0 14px"><span class="cap dim">'+(n?"Heard "+n+(n===1?" sentence":" sentences")+". ":"")+"Made of what you kept saying: "+esc(low(made.join(", ")))+".</span></p>":'<p style="margin:12px 0 14px"></p>')+btn("face","Talk back",{c:"big"});
  fitHuge();paintAll(sec);snd("slam");ST.speak(1300);shake(2);fast=false;busy=false;settle(500);}
function growIt(){return Math.min(1,(S.heard||[]).length/12);}
function clearScreen(){floorPal(S.floor);frameO={top:20,bot:330,tall:2.45,wide:2.6,mid:.3};stage(ROOM[S.floor],S.char);
  ui.innerHTML='<section class="moment"><div class="grow"></div><p><span class="cap">Floor '+(S.floor+1)+' of 3</span></p><h1 class="huge one in">'+esc(FNAME[S.floor])+'</h1><p class="quote"><span class="cap">'+["","It is quiet up here. It has never heard you.","Last floor. The best of what you said is waiting."][S.floor]+'</span></p><ul class="stats" data-p="frame"><li>Life<b>'+S.me.hp+" / "+S.me.max+"</b></li><li>Words you own<b>"+S.vocab.length+"</b></li>"+(S.mine?"<li>With you<b>"+esc(low(mineTx(S.mine)))+"</b></li>":"")+"<li>What IT knows<b>"+(S.past&&S.past.length?S.past.length+" old favourite"+(S.past.length===1?"":"s"):"nothing, yet")+"</b></li></ul>"+btn("climb","Climb",{c:"big"})+"</section>";music("map",S.floor);}
function runStats(){var t=S.stats;return '<ul class="stats" data-p="frame"><li>Floor<b>'+(S.floor+1)+" of 3</b></li>"+(short()?"":"<li>Rooms<b>"+t.rooms+"</b></li>")+"<li>Sentences said<b>"+t.said+"</b></li>"+(t.best&&t.best.text?'<li class="best"><span class="dim">Best sentence, '+t.best.amount+' life</span><br>\u201C'+esc(t.best.text)+".\u201D</li>":"")+"</ul>";}
var DEAD=["You had a way with words. It has it now.","Last words are only words. I collect them.","I would say something kind. You used up the words.","It was a short sentence. They usually are."];
function lostScreen(){floorPal(S.floor);frameO={top:14,bot:540,tall:2.08,wide:1.9,y0:.08,mid:0};stKey="";stage("title","skull");var f=S.lastFoe||{},n=(S.stats.turns+S.stats.said)%DEAD.length;
  ui.innerHTML='<section class="moment end"><div class="grow"></div><p class="quote" style="margin-bottom:10px"><span class="cap">'+DEAD[n]+'</span></p><h1 class="huge in">Silenced</h1><p style="margin-top:8px"><span class="cap dim">by '+(/^it/.test(f.id||"")?"IT":"the "+esc(low(f.name||"something")))+(f.hp?", who had "+f.hp+" life left":"")+"</span></p>"+runStats()+btn("again","Speak again",{c:"big"})+'<div style="height:8px"></div>'+btn("title","Say nothing")+"</section>";
  music("lost");if(relay)return;snd("lose");setTimeout(function(){if(screen==="lost")ST.speak(1800);},600);}
function wonScreen(){floorPal(2);frameO={top:20,bot:430,tall:1.8,wide:2.1,y0:.6,mid:0};stKey="";stage("title",S.char);
  ui.innerHTML='<section class="moment end"><div class="grow"></div><p class="quote" style="margin-bottom:10px"><span class="cap">'+esc((FO.it3||{}).bye||"Nobody left to repeat you.")+'</span></p><h1 class="huge one in">The last word</h1><p style="margin-top:8px"><span class="cap dim">'+esc(title(CH[S.char].name))+" walked out, talking.</span></p>"+runStats()+btn("again","Speak again",{c:"big"})+'<div style="height:8px"></div>'+btn("title","Leave it there")+"</section>";
  music("won");if(!relay)snd("win");}

/* ================= 5 fight ================= */
var lit={},gulping=null,seats=[],chipsNow=[];
/* three hints, one line each, in the first minute, and never again */
var hs=parseInt(ls("sen_hints3")||"0",10)||0;
function hinted(b){if(!(hs&b)){hs|=b;ls("sen_hints3",String(hs));}}
function hintNow(){if(hs>=7||!S||S.phase!=="fight")return "";var n=S.stats.said,H=E.HINTS||[];
  if(!(hs&1)&&!n&&!line.length)return H[0];
  if(!(hs&2)&&!n&&line.length&&pv&&!pv.ok)return H[1];
  if(!(hs&4)&&n&&!line.length&&S.heard.length)return H[2];return "";}
/* the very first screen shows a creature and seven words. What the creature has to say can wait for one tap */
function quiet(){return !(hs&1)&&S.stats.said===0&&!line.length;}
function short(){return box().h<720;}
function wide(){return box().w>=700;}
function byId(id){for(var i=0;i<S.hand.length;i++)if(S.hand[i].id===id)return S.hand[i];return null;}
function here(id){for(var i=0;i<S.room.length;i++)if(S.room[i].id===id)return S.room[i];return null;}
function fightScreen(){floorPal(S.floor);var f=S.foe;if(!D||!D.foe||D.foe.fid!==f.fid)sync();gulping=null;seats=[];castOff();
  ui.innerHTML='<section class="fight'+(short()&&!wide()?" lowh":"")+(f.isIt?" vsit":"")+'"><canvas class="teeth up"></canvas>'+
   '<button type="button" class="foehit" data-a="p:foe" data-h="foe"><i class="brk" data-p="brk"></i></button>'+
   '<div class="nmrow"><button type="button" class="nm cap" data-a="ex:foe" aria-label="'+esc(fname(f)+", "+f.trick)+'">'+nameTag(f)+'</button><span class="nats cap"></span><span class="hpn cap"></span>'+ibtn("pause","pause","Pause").replace("ibtn","ibtn cap")+"</div>"+
   '<div class="sub"></div><div class="room"></div><canvas class="teeth low"></canvas>'+
   '<div class="panel"><div class="bar"><button type="button" class="meb" data-a="p:me" data-h="me" aria-label="Me"><canvas></canvas><span class="pl">ME</span></button><span class="hp"></span><span class="nats"></span>'+
     '<button type="button" class="mks" data-a="marks" aria-label="Your marks"></button><button type="button" class="ear" data-a="said"></button>'+ibtn("vocab","book","Your vocabulary")+"</div>"+
   '<div class="mouth" data-p="paper"><div class="line"></div></div><div class="read"></div><div class="hand"></div><div class="acts"></div></div>'+
   '<canvas class="cast" aria-hidden="true"></canvas><div class="pins"></div></section>';
  var c=$(".meb canvas",ui);c.width=c.height=short()&&!wide()?24:29;portrait(S.char,c.width,c.width,{frame:[2.12,.28,S.char==="liar"?.16:0,0]},function(s){if(c.isConnected){if(s)c.getContext("2d").drawImage(s,0,0);else glyph({r:function(x,y,w,h,t){var g=c.getContext("2d");g.fillStyle=pal[t];g.fillRect(x,y,w,h);}},"skull",3,6,2,3);}});
  drawFight();music(f.isIt?"it":"fight",S.floor);
  stage(ROOM[S.floor],f.fid,f.isIt?growIt():f.hard?1:0);
  ST.preload(ROOM[S.floor],S.char);if(f.isIt&&S.floor<2)ST.preload(ROOM[S.floor+1],S.char);if(f.isIt&&S.floor===2)ST.preload("title",S.char);ST.preload("title","skull"); /* what can come next is ready before it is needed */
  var k=f.fid+S.map.row+S.floor;if(foeSeen!==k){foeSeen=k;if(!relay&&S.fx.turn===1){best=null;ls("sen_best",null);if(!f.isIt&&FO[f.fid]&&FO[f.fid].hello&&!quiet())note(FO[f.fid].hello,1700);}}
  castOn();}
var topF=0;
function drawFight(){topF=0;var L=[];line.every(function(id){var q=L.concat([id]);if(!E.preview(S,q))return false;L=q;return true;});line=L;look();
  drawHand();drawPaper();drawRead();drawBar();drawActs();drawFoe();paintAll();layout();drawRoom();drawTeeth();paintAll();}
/* ask the engine once per change: what may be tapped, and what would come of it */
function look(){if(acting||!S||S.phase!=="fight"){lit={};chipsNow=[];if(!acting)pv=null;return;}
  pv=line.length?E.preview(S,line):null;lit=gulping?{}:pv?pv.next:E.next(S,[]);chipsNow=line.length?E.chips(S,line):[];}
/* after a tap: everything that depends on the sentence */
function refresh(){look();drawHand();drawPaper();drawRead();drawBar();drawActs();drawFoe();headroom();drawRoom();drawTeeth();paintAll();}
function layout(){var b=box(),p=rel($(".panel",ui)),lo=$(".teeth.low",ui),sm=short()&&!wide();lo.style.top=p.y-34+"px";stageH(p.y);fitName();
  CS.floor=p.y-34-(sm?16:24);CS.back=CS.floor-(sm?40:66);
  var fh=$(".foehit",ui),su=rel($(".sub",ui)),t=su.y+Math.min(su.h,b.h*.22);fh.style.top=Math.min(t,p.y-200)+"px";fh.style.height=p.y-34-Math.min(t,p.y-200)+"px";
  headroom();}
/* the creature ducks under what it says; within a turn it never bobs back up */
function headroom(){var su=$(".said",ui)||$(".sub",ui),sm=short()&&!wide(),r=rel(su),n=crowd();topF=Math.max(topF,quiet()?0:r.y+Math.max(sm?34:46,Math.min(r.h,box().h*.24))-(boss()?sm?0:16:6));
  frameO={top:Math.min(Math.max(70,topF+(sm&&boss()&&S.floor<2?20:0)),CS.floor-(sm&&boss()?[136,144,162][S.floor]:n>2?150:190)),bot:(sm?32:42)+(n>2?sm?16:26:n?8:0),tall:2.4,wide:2.45,x:S.foe.fid==="hound"&&n>1&&!wide()?-34:0};}
function crowd(){return S&&S.room?S.room.length:0;}
/* the whole name, whatever it takes: first the maximum life goes, then the size */
function fitName(){var r=$(".nmrow",ui),n=$(".nm",ui);if(!r||!n)return;r.classList.remove("t1","t2");["t1","t2"].forEach(function(c){if(r.scrollWidth>r.clientWidth+1||n.scrollWidth>n.clientWidth+1)r.classList.add(c);});}

/* ---- the hand: two rows of sorts. A word keeps its place until it is used ---- */
function shape(){var n=Math.max(D.hand.length,E.handSize(S),7),r=wide()&&(n<=9||short())?1:2;return {rows:r,cols:Math.max(4,Math.ceil(n/r))};}
function sit(){var g=shape(),N=g.rows*g.cols,ids=D.hand.map(function(h){return h.id;}),k;if(seats.cols!==g.cols||seats.rows!==g.rows||!seats.some(function(x){return ids.indexOf(x)>=0;})){seats=[];seats.cols=g.cols;seats.rows=g.rows;}
  for(k=0;k<N;k++)if(ids.indexOf(seats[k])<0)seats[k]="";
  var up=[],down=[];for(k=0;k<g.cols;k++)up.push(k);if(g.rows>1){for(k=g.cols;k<N;k++)down.push(k);}else down=up;
  D.hand.filter(function(h){return seats.indexOf(h.id)<0;}).sort(function(a,b){return ORD[word(a.w).kind]-ORD[word(b.w).kind];}).forEach(function(h){
    var o=word(h.w).kind==="noun"?up.concat(down):down.concat(up.slice().reverse()),i;for(i=0;i<o.length;i++)if(!seats[o[i]]){seats[o[i]]=h.id;return;}});return g;}
function badge(f){return f.twice?'<span class="bdg">x2</span>':f.saves?'<span class="bdg g">'+sign("guard",1,0)+"</span>":"";}
function drawHand(){var el=$(".hand",ui);if(!el)return;var g=sit(),sm=short()&&!wide(),H={};D.hand.forEach(function(h){H[h.id]=h;});
  el.className="hand"+(chipsNow.length?" ch":"");el.style.gridTemplateColumns="repeat("+g.cols+",minmax(0,1fr))";el.setAttribute("data-rows",g.rows);el.setAttribute("data-p",sm?"shelf:21:2":"shelf:35:2");
  var h="";for(var i=0;i<g.rows*g.cols;i++){var w=H[seats[i]];if(!w){h+='<i class="hole"></i>';continue;}
    var on=line.indexOf(w.id)>=0,f=lit[w.id],gl=gulping&&!w.black,dn=gl&&gulping.indexOf(w.id)>=0,st=w.black?"struck":gl||on?"":!f?"off":f.fizzle||f.none?"limp":"";
    h+=tile(w.w,{tag:"button",id:w.id,a:"p:"+w.id,p:on&&!gl?"sock":"tile",st:on&&!gl?"":st,z:sm?1:2,cls:(on&&!gl?"sock ":"")+(dn?"down ":"")+(w.was?"slurred ":"")+(w.loan?"loan":""),badge:!on&&f?badge(f):"",
      lab:w.black?"struck out this turn":on?"in the sentence":st==="limp"?"cannot do that":st==="off"?"does not fit here":"key "+(i+1)});}
  el.innerHTML=h;
  if(sm)$$(".w",el).forEach(function(e){var p=$(".pic",e),r=$(".rest",e);if(p&&r&&p.offsetWidth+r.offsetWidth+(/joint|adj/.test(e.getAttribute("data-k"))?20:8)>e.clientWidth)p.style.display="none";}); /* no room for the picture */
  if(chipsNow.length){var c=document.createElement("div");c.className="chips n"+chipsNow.length;c.innerHTML=chipsNow.map(function(q,i){return '<button type="button" class="chip" style="animation-delay:'+i*25+'ms" data-a="p:'+esc(q.id)+'" data-p="card"><span>'+itx(q.text)+"</span>"+(q.lie?"<small>never happened</small>":"")+"</button>";}).join("");el.appendChild(c);
    $$(".chip span",c).forEach(function(s){if(s.offsetHeight>(s.nextSibling?30:sm?46:58))s.className="lg";});}}

/* ---- the sentence ---- */
var NEED={who:"who",verb:"does what",whom:"to whom",when:"whenever what",why:"because of what",more:"and what"};
function blocks(ws){var o=[],n={};(ws||[]).forEach(function(w){var l=o[o.length-1];if(l&&!l.small&&!w.small&&l.id===w.id&&w.id!==""&&w.id!=="foe"&&w.id!=="me"){l.t+=" "+w.t;return;}o.push({t:w.t,id:w.id,small:w.small});});
  o.forEach(function(b){if(b.small||b.id==="")return;var k=n[b.id]=(n[b.id]===undefined?-1:n[b.id])+1,i=-1,c=-1;for(i=0;i<line.length;i++)if(line[i]===b.id&&++c===k)break;b.i=i<line.length?i:line.lastIndexOf(b.id);});return o;}
function phrase(ws,on){var fz={};((pv&&pv.events)||[]).some(function(e){if(e.e==="fizzle"&&e.v)fz[e.v]=1;return e.e==="say"&&e.who==="foe";});return blocks(ws).map(function(b){if(b.small)return '<span class="sm">'+esc(b.t)+"</span>";
  var h=byId(b.id),k=h?word(h.w).kind:"",c="pw"+(b.id==="foe"&&boss()?" it":"")+(h&&k==="verb"&&fz[h.w]?" limp":"");
  return on?'<button type="button" class="'+c+'" data-a="u:'+b.i+'" data-id="'+esc(b.id)+'"'+(h?' data-w="'+h.w+'"':"")+' aria-label="'+esc(low(b.t))+', take back">'+esc(b.t)+"</button>":'<span class="'+c+'">'+esc(b.t)+"</span>";}).join(" ");}
function drawPaper(){var el=$(".line",ui);if(!el||acting)return;
  if(gulping)el.innerHTML='<span class="sm">'+(gulping.length?"Down "+(gulping.length>1?"they go":"it goes")+". New ones come up.":"Tap the words you want to swallow.")+"</span>";
  else if(!line.length)el.innerHTML=["who","verb","whom"].map(function(k){return '<span class="slot'+(k==="who"&&!acting?" now":"")+'">'+NEED[k]+"</span>";}).join(" ");
  else el.innerHTML=phrase(pv.words,true)+(pv.ok?'<span class="sm dot">.</span>':' <span class="slot now">'+(NEED[pv.need]||"...")+"</span>");
  fitPaper(el);}
function fitPaper(el){el=el||$(".line",ui);var m=el.parentNode.clientHeight-(short()?14:20);fitText(el,wide()?[50,40,30,20]:short()?[40,30,24,20]:[40,30,24,20],m);}
/* one line under the sentence: what will happen. Never more than twelve words */
function drawRead(){var el=$(".read",ui);if(!el||acting)return;var h=hintNow(),c="",t;
  if(gulping)t='<span class="dim">Costs no turn. Once a turn.</span>';
  else if(h){c="hint";t=itx(h,true);}
  else if(!line.length){t='<span class="dim">'+(/^I MARRY YOU\b/.test(foeLine().t)?"Married, what hurts one hurts both.":trick())+"</span>";}
  else if(!pv.ok){var l=line[line.length-1],q=byId(l),d=q?word(q.w):null;t=chipsNow.length?'<span class="dim">'+(pv.need==="when"?"Pick what it waits for.":"Pick a reason. True ones hit twice as hard.")+"</span>":d?"<b>"+esc(d.w)+'</b> <span class="dim">'+esc(d.text)+"</span>":'<span class="dim">'+(l==="me"?"You. Go on.":l==="foe"?itx(S.foe.trick):W[l]?esc(W[l].text):"")+"</span>";}
  else{c=pv.dies?"dies":pv.wins?"wins":pv.fizzle?"fizz":"";t=(pv.dies?ic("skull",0)+" ":"")+results(pv.result);}
  el.className="read "+c;el.innerHTML="<p>"+t+"</p>";fitText(el.firstChild,[30,24,20],short()?44:54);}
/* what this one is like, in a line. IT: which of your verbs are lost on it */
function trick(){var f=S.foe,L=[];if(!f.isIt||f.adj||!f.made||!f.made.length)return itx(f.trick);E.natures(S,"foe").forEach(function(n){var v=(E.NATURES[n]||{}).verb;if(v)L.push("<b>"+esc(v)+"</b>");});
  return L.length?"Made of what you said most. "+(L.length>1?L.slice(0,-1).join(", ")+" and "+L[L.length-1]+" do":L[0]+" does")+" nothing to "+itx("IT")+".":itx(f.trick);}
/* numbers stand out, and the turn of the sentence with them */
function results(t){return itx(t).replace(/(\u2212\d+|\+\d+)/g,"<b>$1</b>").replace(/\bThen: /,"<u>Then:</u> ");}

/* ---- who stands where ---- */
function sigs(id,o){if(!o)return "";var L=[],n=[];try{n=E.natures(S,id);}catch(e){}L=n.slice();if(o.fire)L.push("burning");if(o.adj==="ANGRY")L.push("angry");if(o.adj==="SECRET")L.push("secret");
  return L.filter(function(x,i){return L.indexOf(x)===i&&!(x==="burning"&&L.indexOf("FIRE")>=0);});}
function drawBar(){var b=$(".bar",ui);if(!b)return;var m=acting?D.me:S.me,me=$(".meb",b),f=lit.me;
  $(".hp",b).innerHTML=Math.max(0,m.hp)+"<small>/"+m.max+"</small>";
  me.className="meb"+(acting?"":f?f.hurts?" lit hurts":" lit":"")+(line.indexOf("me")>=0?" in":"")+(aimed("me")?" aim":"");$(".pl",me).textContent=S.char==="mute"?"...":m.adj?m.adj:"ME";
  if(S.phase==="fight")$(".nats",b).innerHTML=sigs("me",S.me).map(function(n){return sign(n,short()?1:2,3);}).join("");
  var e=$(".ear",b),n=acting?D.heard:S.heard.length;e.innerHTML=ic("ear")+"<b>"+n+"</b>";e.setAttribute("aria-label","What IT has heard: "+n+" sentences");
  var k=$(".mks",b);k.style.display=S.marks.length?"":"none";var ks=S.marks.join();if(k._k!==ks+palI){k._k=ks+palI;k.classList.toggle("pack",S.marks.length>2);k.innerHTML=seals(box().w<560?4:0);}
  b.classList.toggle("bare",quiet());}
function aimed(id){if(acting||line.length||gulping||quiet())return false;var i=E.intent(S);return !!(i&&!i.stopped&&i.targets&&i.targets.indexOf(id)>=0);}
/* what the foe answers. It may change its mind while you are still composing */
function foeLine(){var i=E.intent(S),t=i?i.text:"",e;if(pv&&pv.ok){e=(pv.events||[]).filter(function(x){return x.e==="say"&&x.who==="foe";})[0];t=e?e.text:"\u2026";if(!e)return {t:t,none:true,i:i};}return {t:t,i:i};}
function origin(l){var f=S.foe,bestO=null,bs=0;if(!l.at)return "";(f.lines||[]).concat(S.heard).forEach(function(h){if(h.at!==l.at)return;var a=backText(h).split(" "),b=l.text.split(" "),n=a.filter(function(w){return b.indexOf(w)>=0;}).length/Math.max(a.length,l.caption.indexOf("finished")>=0?1:b.length);if(n>bs){bs=n;bestO=h.text;}});return bs>.5?bestO:"";}
function drawFoe(){var s=$(".sub",ui);if(!s||acting)return;drawFoeHp();var f=S.foe,q=foeLine(),i=q.i,h="",it=boss();
  if(!quiet()){
    if(it&&i&&i.lines&&i.lines.length&&!q.none&&!i.stopped)h='<button type="button" class="said itb" data-a="ex:next" data-p="bubble:it">'+i.lines.map(function(l,n){return (l.caption?"<small>"+itx(l.caption)+"</small>":"")+'<span class="tx">'+edited(origin(l)||l.text,l.text)+".</span>";}).join("")+"</button>";
    else h='<button type="button" class="said'+(it?" itb":"")+'" data-a="ex:next" data-p="bubble'+(it?":it":"")+'"><span class="tx">'+(it?itx(q.t):esc(q.t))+"</span></button>";
    if(i&&i.after&&!(short()&&!wide()))h+='<button type="button" class="after one" data-a="ex:after"><span class="cap dim">After that: '+itx(i.after)+"</span></button>";
    if(i&&i.saved)h+='<button type="button" class="after sv" data-a="ex:saved"><span class="cap">'+(short()&&!wide()?'<b class="ov" aria-label="Saved for last, in '+i.saved.in+'">'+(i.saved.in>0?i.saved.in:"!")+"</b> ":"<i>Saved for last, "+(i.saved.in>0?"in "+i.saved.in:"now")+":</i><br>")+esc(i.saved.text)+"</span></button>";}
  if(f.note&&!it&&!quiet()&&!(short()&&!wide()&&crowd()>2))h+='<p class="after nt"><span class="cap">'+esc(f.note)+"</span></p>";
  var nt=$(".nmrow .nats",ui),sg=quiet()?"":sigs("foe",f).map(function(n){return sign(n,2,3);}).join("");if(nt._h!==sg){nt._h=sg;nt.innerHTML=sg;nt.style.display=sg?"":"none";fitName();}
  if(s._h!==h){var was=s._t;s._h=h;s._t=q.t;s.innerHTML=h;$$(".said",s).forEach(function(e){var tx=$$(".tx",e),m=short()?64:it?(tx.length>1?120:96):100,z=it&&tx.length>1?[20]:short()&&!wide()?crowd()>1?[20]:[24,20]:crowd()>2?[24,20]:[30,24,20];tx.forEach(function(x){fitText(x,z,m);});});paintAll(s);
    if(was&&was!==q.t&&!still){var sd=$(".said",s);if(sd){sd.classList.add("chg");}}}
  var fh=$(".foehit",ui),l=lit.foe;fh.className="foehit"+(l&&line.length?" lit":"")+(line.indexOf("foe")>=0?" in":"");fh.setAttribute("aria-label",fname(f)+(l?"":", not now"));
  var bd=$(".bdgf",fh);if(bd)bd.remove();if(l&&l.twice&&line.length)fh.insertAdjacentHTML("beforeend",'<span class="bdg bdgf">x2</span>');}
function drawFoeHp(){var f=D&&D.foe||S.foe,h=$(".hpn",ui);if(f&&h)h.innerHTML=Math.max(0,f.hp)+"<small>/"+f.max+"</small>";}
function drawTeeth(){if(!D||!D.foe||!$(".teeth.up",ui))return;var p=!acting&&pv&&pv.ok?pv.effects:null,i=!acting&&!p&&S.phase==="fight"?E.intent(S):null;
  teeth($(".teeth.up",ui),{hp:D.foe.hp,max:D.foe.max,loss:p?Math.max(0,-p.foe.d):0,up:1});teeth($(".teeth.low",ui),{hp:D.me.hp,max:D.me.max,loss:p?Math.max(0,-p.me.d):i&&!quiet()?Math.max(0,i.cost||0):0});}
/* things, their names and the promises over their heads */
function drawRoom(){castSync();var el=$(".room",ui),pn=$(".pins",ui),h="",ph="",fx2=pv&&pv.ok&&!acting?pv.effects.things:{},sm=short()&&!wide();if(!el)return;
  var su=rel($(".sub",ui)),sb=su.y+su.h+2;Object.keys(CS.a).forEach(function(id){var a=CS.a[id],t=a.t,z=TH.size?TH.size(a.w):{w:40,h:45,up:0},p=seatPos(a),px=CS.px,H=(z.h+(z.up||0))*px+8,its=a.owner==="foe"?20:0,Wd=Math.floor(Math.min(112,Math.max(76,box().w/4-2))),up=its?Math.max(0,Math.min(H-10,sb-(p.y-H-its))):0,l=lit[id],e=fx2[id]||{},g=!acting&&!a.ghost&&t?sigs(id,t):[],lost=e.gone||e.leaves||e.taken;
    /* the table is full and this shadow stands where a thing still to be picked stands: the thing keeps its name and its taps */
    if(a.ghost&&!acting&&Object.keys(CS.a).some(function(k){var o=CS.a[k];return !o.ghost&&o.owner===a.owner&&o.seat===a.seat&&lit[k];}))return;
    var nm=esc((a.owner==="foe"?(FO[(D.foe||{}).fid]||{his:"ITS"}).his+" ":"")+a.id);if(boss()&&a.owner==="foe")nm=nm.replace("ITS",'<i class="it">ITS</i>');
    var many=g.length>1||g.length&&nm.length>7;
    h+='<button type="button" class="th '+(a.owner==="foe"?"its":"mine")+(acting?"":l?" lit"+(l.fizzle||l.none?" limp":""):"")+(line.indexOf(id)>=0?" in":"")+(a.ghost?" gh":"")+(lost?" lost":"")+(aimed(id)?" aim":"")+'" data-a="p:'+id+'" data-h="t:'+id+'" aria-label="'+esc(low((t&&t.adj?t.adj+" ":"")+id)+(a.owner==="foe"?", held by the foe":""))+'" style="left:'+edge(p.x,Wd)+"px;top:"+Math.round(p.y-H-its+up)+"px;width:"+Wd+"px;height:"+(H-up+(its||(sm?14:22)))+'px">'+
      (many?'<span class="sg">'+g.map(function(n){return sign(n,sm?1:2,3,false,0);}).join("")+"</span>":"")+'<span class="pl">'+(g.length&&!many?sign(g[0],1,l||acting?0:3):"")+"<b>"+nm+"</b></span>"+(l&&line.length?badge(l):"")+(lost?'<span class="x">'+esc(e.gone||(e.leaves?"no room":"stolen"))+"</span>":"")+"</button>";
    var L=t&&t.line||e.line&&{text:e.line,left:0};if(L&&a.owner){var txt=String(L.text).replace(/\.$/,""),at=txt.indexOf(a.id+" "),wh;if(at>=0)txt=txt.slice(at+a.id.length+1);wh=txt.indexOf("WHENEVER");
      ph+='<button type="button" class="pin'+(t&&t.line?"":" gh")+(t&&t.line&&t.line.by==="foe"?" bad":"")+'" data-id="'+id+'" data-a="ex:t:'+id+'" data-x="'+Math.round(p.x)+'" data-y="'+Math.round(p.y-H-its+(sm?44:16))+'" data-p="pin"><span>'+(wh>0?'<b class="wh">'+itx(txt.slice(0,wh))+"</b>"+itx(txt.slice(wh)):itx(txt))+"</span>"+(L.left?'<em aria-label="'+L.left+' more times">'+(L.left>=99?"for good":new Array(Math.min(6,L.left)+1).join("<i></i>"))+"</em>":"")+"</button>";}});
  if(el._h!==h){el._h=h;el.innerHTML=h;}pn.classList.toggle("thru",line.length>0);ph+="<!--"+Math.round(sb)+"-->";if(pn._h!==ph){pn._h=ph;pn.innerHTML=ph;layPins(pn,sb);paintAll(pn);}}
/* promises hang side by side, never over what the foe says. From three on only what they wait for is written; a tap tells the rest */
function layPins(pn,top){var L=$$(".pin",pn),n=L.length,W0=box().w,pw=Math.min(170,n<3?W0*.44:(W0-8)/n-2),i,x=[];if(!n)return;pn.classList.toggle("many",n>2);
  L.sort(function(a,b){return a.getAttribute("data-x")-b.getAttribute("data-x");});
  L.forEach(function(e,k){e.style.width=Math.round(pw)+"px";x[k]=Math.max(4+pw/2,Math.min(W0-4-pw/2,+e.getAttribute("data-x")));if(k)x[k]=Math.max(x[k],x[k-1]+pw+2);});
  for(i=n-1;i>=0;i--)x[i]=Math.min(x[i],i<n-1?x[i+1]-pw-2:W0-4-pw/2);
  L.forEach(function(e,k){e.style.left=Math.round(x[k]-pw/2)+"px";e.style.top=Math.round(Math.max(top,+e.getAttribute("data-y")-e.offsetHeight))+"px";e.setAttribute("data-p","pin:"+Math.max(1,Math.round((+e.getAttribute("data-x")-x[k]+pw/2)/pw*100)));});}

/* ---- three buttons ---- */
function drawActs(){var el=$(".acts",ui);if(!el)return;var ok=!!(pv&&pv.ok)&&!acting,i=!acting&&S.phase==="fight"?E.intent(S):null,c=i?i.cost:0,can=!acting&&E.canAct(S,{t:"swallow",ids:S.hand.filter(function(h){return !h.black;}).slice(0,1).map(function(h){return h.id;})}),h;
  if(gulping)h=btn("nogulp","Keep them")+btn("swallow","Swallow"+(gulping.length?" "+gulping.length:""),{c:"big gu",off:!gulping.length})+btn("allgulp","All of<br>them");
  else h=btn("gulp",'<span>Swallow<br><span class="dim">'+(can?"swap":"later")+"</span></span>",{off:!can||quiet()})+btn("say","Say it",{c:"big",off:!ok})+
    (line.length&&!acting?btn("clear","Take it<br>back",{off:acting}):btn("hush","<span>Hush<br>"+(acting?'<span class="dim">...</span>':i&&i.dies?ic("skull"):c>0?ic("heart")+"-"+c:'<span class="dim">new hand</span>')+"</span>",{off:acting||quiet(),lab:"Say nothing, throw the hand away. "+(c>0?"You lose "+c+".":"")}));
  if(el._h!==h){el._h=h;el.innerHTML=h;}}

/* ---- composing ---- */
function flyIn(e,k,o,then){e.style.pointerEvents="none";var a=e.animate(k,o);a.onfinish=a.oncancel=function(){e.style.pointerEvents="";if(then)then();};}
function allowed(L){return !L.length||!!E.preview(S,L);}
function put(id){if(busy||!S||S.phase!=="fight")return;
  var h=byId(id),e0=h&&$('.hand [data-id="'+id+'"]',ui),i=line.indexOf(id);
  if(gulping){if(!h||h.black){snd("deny");return;}i=gulping.indexOf(id);if(i>=0)gulping.splice(i,1);else gulping.push(id);snd(i>=0?"lift":"swallowing");refresh();return;}
  var L=null;
  if(lit[id])L=line.concat([id]);
  else if(i>=0&&(h||id.charAt(0)!=="c"))return unplace(i);
  else if(line.length&&!h||h&&!h.black&&line.length){var q=line.slice(0,-1),n=E.next(S,q);if(n[id])L=q.concat([id]);} /* second thoughts: the last word makes way for this one */
  if(!L){snd("deny");if(e0){e0.classList.remove("no");void e0.offsetWidth;e0.classList.add("no");if(h.black)float(e0,"Struck out","sm");}return;}
  var from=e0?rel(e0):id==="foe"?foeBox():id==="me"?rel($(".meb",ui)):CS.a[id]?{x:CS.a[id].x-30,y:CS.a[id].y-60,w:60,h:40}:rel($(".hand",ui));
  var hn=(E.HINTS||[]).indexOf(hintNow());if(!S.stats.said)hinted(1);if(hn>0)hinted(hn<2?2:4); /* each one goes with the tap that follows it, for good */
  line=L;snd(lit[id]&&(lit[id].fizzle||lit[id].none)?"limp":"place",h?word(h.w).kind:id.indexOf(":")>=0||/^g/.test(id)?"chip":"noun");refresh();landing(id,from);
  if(pv&&pv.ok)say2(pv.text+". "+pv.result);}
function landing(id,d){if(still)return;var L=$$('.line .pw[data-id="'+id+'"]',ui),e=L[L.length-1];if(!e||!e.animate)return;var r=rel(e),dx=d.x+d.w/2-r.x-r.w/2,dy=d.y+d.h/2-r.y-r.h/2;e.style.zIndex=5;
  flyIn(e,[{transform:"translate("+dx+"px,"+dy+"px)"},{transform:"translate("+dx*.2+"px,"+(dy*.2-12)+"px) scale(1.15)",offset:.7},{transform:"none"}],{duration:170,easing:"steps(6)"},function(){e.style.zIndex="";});}
function unplace(i){if(busy||i<0||i>=line.length)return;var q=line.slice();q.splice(i,1);if(!q.length||!allowed(q))q=line.slice(0,i);while(q.length&&!allowed(q))q.pop();line=q;snd("lift");refresh();}
function clearLine(){if(busy)return;line=[];snd("lift");refresh();}
function gulp(on){if(busy)return;gulping=on?[]:null;line=[];snd(on?"open":"lift");refresh();}

/* ================= 6 cast: everything that was named, standing on the floor line ================= */
/* one actor: id, w (what it is drawn as), owner, x y (where its feet are), seat, t (its entry in the room), and what it is doing (mv, st, k) */
var CS={a:{},px:2,cv:null,g:null,raf:0,last:0,floor:300,back:220,seat:{}};
var MSEAT=[0,3,1,2],NATST={BURNING:"burning",DROWNED:"wet",HUNGRY:"hungry",SHARP:"sharp",IRON:"iron",DEAD:"dead",PAPER:"paper",ANGRY:"angry",ENORMOUS:"enormous",SECRET:"secret"};
/* tap boxes stay on the screen: one that sticks out lets the page scroll, and a scroll swallows the next tap */
function edge(x,w){return Math.round(Math.max(0,Math.min(box().w-w,x-w/2)));}
function seatPos(a){var b=box(),w,x0,i=a.seat;if(a.owner==="foe"){w=Math.min(b.w,640);x0=(b.w-w)/2;return {x:x0+w*[.76,.24,.93,.07][i%4],y:CS.back-(i>1?14:0)};}
  w=b.w<700?b.w:Math.min(b.w-20,860);x0=(b.w-w)/2;return {x:x0+w*(b.w<700?[.115,.325,.675,.885]:[.1,.3,.7,.9])[i%4],y:CS.floor};}
function freeSeat(owner,not){var L=owner==="foe"?[0,1,2,3]:MSEAT;for(var i=0;i<4;i++)if(!Object.keys(CS.a).some(function(k){var a=CS.a[k];return a!==not&&a.owner===owner&&a.seat===L[i]&&!a.gone;}))return L[i];return -1;}
function actor(id,owner,w){var a=CS.a[id];if(a)return a;a=CS.a[id]={id:id,w:w||id,owner:owner,x:0,y:0,seat:0,t:null,st:"",ph:(id.length*777+id.charCodeAt(0)*131)%4000};
  a.seat=freeSeat(owner,a);if(a.seat<0)a.seat=MSEAT[0];var p=seatPos(a);a.x=p.x;a.y=p.y;return a;}
/* bring the figures in line with the room, and add the shadows of what the sentence is about to call */
function castSync(){if(acting||!S||S.phase!=="fight")return;var keep={};
  S.room.forEach(function(t){var a=CS.a[t.id];if(a&&(a.ghost||a.owner!==t.owner)){delete CS.a[t.id];a=null;}a=a||actor(t.id,t.owner);keep[t.id]=1;a.ghost=false;a.gone=false;a.mv=null;a.t=t;a.k=undefined;a.vs="";a.w=t.as&&TH.has&&TH.has(t.as)?t.as:t.w;a.st=NATST[t.adj]||"";var p=seatPos(a);a.x=p.x;a.y=p.y;});
  line.forEach(function(id){var h=byId(id);if(!h||word(h.w).kind!=="noun"||here(h.w))return;keep[h.w]=1;var a=CS.a[h.w];if(!a){var n=freeSeat("me");if(n<0){var old=S.room.filter(function(t){return t.owner==="me";})[0];n=old&&CS.a[old.id]?CS.a[old.id].seat:0;}a=actor(h.w,"me");a.seat=n;}
    a.ghost=true;a.t=null;a.st="";var i=line.indexOf(id),q=i>0&&byId(line[i-1]);if(q&&word(q.w).kind==="adj")a.st=NATST[q.w]||"";var p=seatPos(a);a.x=p.x;a.y=p.y;});
  /* whoever else walks in because of it (the key lets them out) is a shadow too */
  var fx3=pv&&pv.ok?pv.effects.things:{};Object.keys(fx3).forEach(function(k){if(!fx3[k].comes||fx3[k].owner==="foe"||keep[k]||here(k))return;keep[k]=1;var a=CS.a[k];if(!a){var n=freeSeat("me");if(n<0){delete keep[k];return;}a=actor(k,"me");a.seat=n;}a.ghost=true;a.t=null;a.st="";var p=seatPos(a);a.x=p.x;a.y=p.y;});
  Object.keys(CS.a).forEach(function(k){if(!keep[k])delete CS.a[k];});bonds();}
function castOn(){CS.cv=$(".cast",ui);if(!CS.cv||!TH.draw)return;var b=box();CS.px=cvs._px&&b.w>=700?Math.max(2,b.w*b.h>1100000?4:3):2;CS.cv.width=Math.ceil(b.w/CS.px);CS.cv.height=Math.ceil(b.h/CS.px);CS.cv.style.width=CS.cv.width*CS.px+"px";CS.cv.style.height=CS.cv.height*CS.px+"px";CS.g=CS.cv.getContext("2d");if(!CS.raf)CS.raf=requestAnimationFrame(castTick);}
function castOff(){CS.cv=null;CS.a={};CS.links=[];if(CS.raf)cancelAnimationFrame(CS.raf);CS.raf=0;}
function castTick(now){CS.raf=0;if(!CS.cv||!CS.cv.isConnected)return;CS.raf=requestAnimationFrame(castTick);var hot=busy||Object.keys(CS.a).some(function(k){return CS.a[k].mv;});if(now-CS.last<(still?240:hot?30:90))return;CS.last=now;
  if(document.hidden||over.firstChild&&!$(".pop",over))return;try{castDraw(now);}catch(e){console.error(e);CS.cv=null;}}
function where(a,now){var m=a.mv;if(!m)return {x:a.x,y:a.y};var k=Math.max(0,Math.min(1,(now-m.t)/m.ms));if(k>=1){a.x=m.x1;a.y=m.y1;a.mv=null;return {x:a.x,y:a.y};}
  return {x:m.x0+(m.x1-m.x0)*k,y:m.y0+(m.y1-m.y0)*k-(m.h||0)*4*k*(1-k)};}
function castDraw(now){var g=CS.g,px=CS.px,L=Object.keys(CS.a).map(function(k){return CS.a[k];});g.clearRect(0,0,CS.cv.width,CS.cv.height);
  drawLinks(g,now,0);
  L.forEach(function(a){a.p=where(a,now);});
  L.sort(function(a,b){return (a.mv||a.front?1:0)-(b.mv||b.front?1:0)||a.p.y-b.p.y;}).forEach(function(a){
    var o={scale:1,halo:true,shadow:!a.mv&&!a.air,phase:a.ph,state:(a.st+" "+(a.fs||"")+" "+(a.vs||"")).trim(),flip:a.owner==="foe"?a.seat%2===0:a.seat>1};
    if(a.k!==undefined)o.k=typeof a.k==="function"?a.k(now):a.k;if(a.ghost){o.state+=" vanish";o.k=.52+(still?0:.1*Math.sin(now/260));o.halo=false;o.shadow=false;}if(a.bites)o.bites=a.bites;
    var y=a.p.y+(a.sink?Math.min(1,(now-a.sink)/260)*60:0);
    if(a.sink){g.save();g.beginPath();g.rect(0,0,CS.cv.width,Math.round(a.p.y/px)+1);g.clip();}
    TH.draw(g,a.w,Math.round(a.p.x/px),Math.round(y/px),o);if(a.sink)g.restore();});
  drawLinks(g,now,1);}
/* hearts, knives and rings between those who feel something */
function bonds(){var L=[],all=[S.me].concat(S.foe?[S.foe]:[],S.room);function id(o){return o===S.me?"me":o===S.foe?"foe":o.id;}
  all.forEach(function(o){var a=id(o);if(o.love)L.push({a:a,b:o.love.to,g:"heart",n:o.love.n});if(o.hate)L.push({a:a,b:o.hate,g:"knife"});if(o.wed&&!L.some(function(l){return l.g==="rings"&&l.b===a&&l.a===o.wed;}))L.push({a:a,b:o.wed,g:"rings"});});CS.links=L;}
function anchor(id,now){var b=box();if(id==="me"){var m=$(".meb",ui);if(!m)return null;var r=CS.mr||(CS.mr=rel(m));return {x:r.x+r.w/2,y:r.y+8};}if(id==="foe")return {x:b.w/2+(frameO.x||0),y:CS.floor-Math.min(190,stH*.42)};
  var a=CS.a[id];if(!a)return null;var p=a.p||a,z=TH.size(a.w);return {x:p.x,y:p.y-(z.h*.62+(z.up||0))*CS.px};}
function drawLinks(g,now,top){var px=CS.px;(CS.links||[]).forEach(function(l,i){var A=anchor(l.a,now),B=anchor(l.b,now);if(!A||!B)return;A={x:A.x/px,y:A.y/px};B={x:B.x/px,y:B.y/px};var d=Math.max(1,Math.sqrt((A.x-B.x)*(A.x-B.x)+(A.y-B.y)*(A.y-B.y))),bow=Math.min(26,d*.22)*(l.b==="me"||l.a==="me"?0:1),n=Math.max(2,Math.round(d/4)),off=still?0:(now/90|0)%2,k;
  if(!top){for(k=0;k<=n;k++){var t=k/n,x=Math.round(A.x+(B.x-A.x)*t),y=Math.round(A.y+(B.y-A.y)*t-bow*4*t*(1-t));g.fillStyle=pal[0];g.fillRect(x-1,y-1,4,4);}
    for(k=0;k<=n;k++){if((k+off)%2)continue;t=k/n;x=Math.round(A.x+(B.x-A.x)*t);y=Math.round(A.y+(B.y-A.y)*t-bow*4*t*(1-t));g.fillStyle=pal[3];g.fillRect(x,y,2,2);}return;}
  t=l.b==="me"?.3:l.a==="me"?.7:.5;var c=TH.glyph(l.g,{scale:1,tone:3,edge:0});if(!c)return;x=Math.round(A.x+(B.x-A.x)*t);y=Math.round(A.y+(B.y-A.y)*t-bow*4*t*(1-t))-(still?0:(now/300|0)%2);
  for(k=0;k<Math.min(2,l.n||1);k++)g.drawImage(c,x-7+k*9,y-7-k*3);});}
/* ---- moving about ---- */
function hop(a,x,y,ms,h){if(!a)return;var p=where(a,performance.now());if(still||fast){a.mv=null;a.x=x;a.y=y;return;}a.mv={x0:p.x,y0:p.y,x1:x,y1:y,t:performance.now(),ms:ms,h:h===undefined?26:h};}
function goHome(a,ms){var p=seatPos(a);a.front=false;hop(a,p.x,p.y,ms||150,18);}
function allHome(){Object.keys(CS.a).forEach(function(k){var a=CS.a[k];if(!a.gone)goHome(a);});}
function ramp(ms,up){var t0=performance.now();return function(n){var k=Math.max(0,Math.min(1,(n-t0)/ms));return up?k:k;};}
/* where somebody is, for whoever wants to hit them */
function spot(id){var b=box();if(id==="foe"){FN++;return {x:b.w/2+(frameO.x||0)+((FN%3)-1)*26,y:CS.floor-Math.min(150,stH*.34)};}if(id==="me")return {x:Math.min(b.w*.22,150),y:CS.floor+14};
  var a=CS.a[id];if(!a)return {x:b.w/2,y:CS.floor-60};var p=where(a,performance.now()),z=TH.size?TH.size(a.w):{h:44};return {x:p.x,y:p.y-z.h*CS.px*.5};}
function foeBox(){return {x:box().w/2-40,y:CS.floor-190,w:80,h:60};}

/* ================= 7 the show ================= */
var waits=[],hurries=0;
function wait(ms){if(fast||still)ms=Math.min(ms,fast?10:170);return new Promise(function(r){var o={r:r};o.t=setTimeout(function(){waits.splice(waits.indexOf(o),1);r();},ms);waits.push(o);});}
function hurry(){fast=true;hurries++;waits.splice(0).forEach(function(o){clearTimeout(o.t);o.r();});}
/* k 1..3: how hard the whole table is hit */
function shake(k){if(still)return;k=k||1;app.classList.remove("shake");void app.offsetWidth;app.style.setProperty("--k",[0,3,5,8][k]);app.classList.add("shake");clearTimeout(shake.t);shake.t=setTimeout(function(){app.classList.remove("shake");},k>2?560:k>1?420:300);}
function float(el,t,c,g){if(!el)return;var r=el.getBoundingClientRect?rel(el):el,d=document.createElement("div");d.className="fl "+(c||"");d.innerHTML=(g||"")+esc(t);d.style.left=Math.max(50,Math.min(box().w-50,r.x+(r.w||0)/2))+"px";d.style.top=Math.max(40,r.y-(r.w?64:34))+"px";fx.appendChild(d);setTimeout(function(){d.remove();},/^b/.test(c||"")?1000:800);return d;}
/* the size of a number is part of the news */
function sizeOf(n){return n>=12?"b4":n>=8?"b3":n>=5?"b2":n>=3?"b1":"";}
function force(n){return n>=9?3:n>=5?2:n>=3?1:0;}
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
/* letters fly out of whoever is hit with a sentence */
function bits(t,x,y,n){if(still||fast)return;var L=String(t||"!").replace(/[^A-Z]/g,"")||"!";for(var i=0;i<n;i++)toss(L.charAt((i*5)%L.length),"",x+((i*37)%50)-25,y+((i*23)%30)-15,(i%2?1:-1)*(40+(i*53)%130),-30-(i*41)%90,420+(i*67)%260);}
var toothC={};
function tooth(up){var k=palI+(up?"u":"d");if(!toothC[k]){var P=Px(12,14),i;P.r(0,0,12,14,0);P.r(1,1,10,9,3);P.r(2,10,3,3,3);P.r(7,10,3,3,3);P.r(5,10,2,3,0);P.d(7,2,4,8,.5,2);P.r(0,0,1,1,0);if(!up){P.g.globalCompositeOperation="copy";P.g.setTransform(1,0,0,-1,0,14);P.g.drawImage(P.c,0,0);}toothC[k]=P.url();}return toothC[k];}
/* a mouth that has lost loses its teeth */
function teethFall(up){if(still)return;var w=box().w,n=Math.min(22,Math.round(w/30)),y=up?28:stH-6,H=up?stH-60:Math.min(260,box().h-stH-40);
  for(var i=0;i<n;i++)(function(i){setTimeout(function(){if(fast)return;toss("","tooth",(i+.5)*w/n,y,((i*29)%60)-30,H*(.72+((i*31)%10)/36),520+(i*83)%300,tooth(up));},(i*37)%11*34);})(i);}
/* the picture turns over for a blink, then time stands still. Bigger blows hold longer */
async function stop(ms,neg){if(still||fast||!ST.ok)return;try{if(neg)ST.palette([pal[3],pal[2],pal[1],pal[0]]);await wait(45);ST.pause();await wait(ms);}finally{ST.palette(pal);gate();}}
var FN=0;
/* the paper is the score: the words that are happening light up, those that have happened go grey */
var bt=0,BV={love:"LOVE",hate:"HATE",wed:"MARRY",kiss:"KISS",become:"BECOME",steal:"STEAL"};
function root(v){return String(v||"").toUpperCase().replace(/IES$/,"Y").replace(/SSES$/,"SS").replace(/([^S])S$/,"$1");}
function spent(all){$$(".line .pw",ui).forEach(function(e,i){e.classList.remove("hot");if(all||i<bt)e.classList.add("spent");});}
function beat(v,id){var L=$$(".line .pw",ui),i,j;if(!L.length)return;for(i=bt;i<L.length;i++)if(v?root(L[i].textContent)===root(v):L[i].getAttribute("data-id")===id||L[i].textContent===id)break;if(i>=L.length)return;
  if(v){bt=Math.max(0,i-1);spent();bt=i+1;for(j=Math.max(0,i-1);j<Math.min(L.length,i+2);j++)L[j].classList.add("hot");}else{L.forEach(function(e){e.classList.remove("hot");});L[i].classList.add("hot");}}
function note(t,ms){$$(".note",fx).forEach(function(n){n.remove();});var d=document.createElement("p");d.className="note";d.innerHTML='<span class="cap">'+itx(t)+"</span>";fx.appendChild(d);d.style.top=Math.max(150,(screen==="fight"?CS.floor-170:stH-118))+"px";setTimeout(function(){d.remove();},ms||1100);return d;}
/* a big sign where a verb lands */
function pow(x,y,v,z){if(still||fast)return;var h=sign(v,z||5,3,false,0);if(!h)return;var d=document.createElement("div");d.className="pow";d.innerHTML=h;d.style.left=x+"px";d.style.top=y+"px";fx.appendChild(d);setTimeout(function(){d.remove();},300);}
/* the running commentary: the last line and the one before it */
function tell(t){var el=$(".read",ui);if(!t||!el)return;var o=$(".now",el);el.className="read tell";el.innerHTML=(o?'<p class="was">'+o.innerHTML+"</p>":"")+'<p class="now">'+results(t)+"</p>";fitText($(".now",el),[30,24,20],32);}

async function act(a){if(busy||!S||!E.canAct(S,a))return false;
  var before=S.phase,fl=S.floor,ev,c={words:pv&&pv.words,text:pv&&pv.text,i:before==="fight"?E.intent(S):null,room:copy(CS.a)};
  if(c.i&&c.i.lines)c.i.lines.forEach(function(l){l.orig=origin(l);});
  busy=true;fast=false;hurries=0;acting=a.t;if(a.t==="enter")learned=S.heard.map(function(h){return h.text;});
  var adj={};S.room.forEach(function(t){if(t.adj)adj[t.id]=t.adj;});var at=S.foe&&S.foe.fid,hp0=S.foe&&S.foe.hp;
  if(before==="fight")sync();
  try{ev=E.act(S,a);}catch(e){console.error(e);busy=false;acting="";return false;}
  if(a.t==="say")remember(ev,c,at,hp0,adj,fl);
  save();
  try{if(before==="fight")await play(ev,a,c);else{
      if(a.t==="bury"||a.t==="unsay"||a.t==="take"||a.t==="home")snd(a.t==="take"?"take":a.t);
      if(a.t==="heal")snd("heal");if(a.t==="grow")snd("grown");if(a.t==="takeMark")snd("mark");if(a.t==="enter")snd("step");
      if(a.t==="home"){var hb=$('[data-a="home:'+a.i+'"]',ui);if(hb)hb.classList.add("yes");await wait(520);}
      if(a.t==="unsay"){var cu=$('[data-a="unsay:'+a.i+'"]',ui);if(cu)cu.classList.add("cut");await wait(260);}}
  }catch(e){console.error(e);}
  busy=false;fast=false;acting="";line=[];gulping=null;pv=null;
  if(S.phase!==before||S.phase!=="fight"&&screen!==S.phase){D=S.phase==="fight"||!S.foe?null:D;graveSel="";sel=-1;
    if(S.phase==="fight"){sync();await go(S.foe.isIt?"intro":"fight");if(S.foe&&S.foe.isIt)intro();}
    else if(S.floor!==fl)await go("clear");
    else await go(S.phase);
  }else if(S.phase==="fight"){old={t:performance.now()+280,l:$$(".hand .w",ui).map(rest)};sync();var sb=$(".sub",ui);if(sb){sb._h=sb._t="";sb.style.visibility="";}drawFight();animHand(ev);settle(a.t==="swallow"?0:120);}
  else{var sc=$(".opts",ui),y=sc?sc.scrollTop:0;show(S.phase);sc=$(".opts",ui);if(sc)sc.scrollTop=y;settle(S.phase==="reward"?600:300);}
  after();return true;}
/* the best line of the fight is the one people would repeat: harm, a second thought, the last word */
function remember(ev,c,at,hp0,adj,fl){var n=0,k=false,fz=false,mine=true;ev.forEach(function(e){if(e.e==="say"&&e.who==="foe")mine=false;if(e.e==="hurt"&&e.to==="foe")n+=e.n*(mine?1:.7);if(e.e==="gone"&&e.owner==="foe")n+=2;if(e.e==="die"&&e.who==="foe")k=true;if(e.e==="fizzle"&&mine)fz=true;});
  var t=c.text||"",w=(c.words||[]).filter(function(x){return !x.small;}).length,v=n+(/ (AND|BECAUSE|WHENEVER) /.test(t)?4:0)+Math.min(5,w*.7)+(k?3:0)+(/\bMY\b/.test(t)?1.5:0)-(fz?3:0);
  if(!best||v>best.v){ev.forEach(function(e){if(e.e==="adj"&&W[e.id])adj[e.id]=e.adj;});best={text:t,v:v,at:at,kill:k,adj:adj,floor:fl,seed:S.seed};ls("sen_best",JSON.stringify(best));}}
/* taps made during an animation are carried out in order as soon as the table is ready */
function after(){while(queued.length&&!busy&&!over.firstChild){var q=queued.shift(),e=$('[data-a="'+q+'"]',ui);if(e&&!e.disabled)run(q,e);}
  if(over.firstChild)queued=[];}
function animHand(ev){var ids=[];ev.forEach(function(e){if(e.e==="draw")ids=ids.concat(e.ids);});if(still)return;
  ids.forEach(function(id,i){var e=$('.hand [data-id="'+id+'"]',ui);if(e&&e.animate)flyIn(e,[{transform:"translateY("+(140+i*10)+"px)"},{transform:"translateY(-8px)",offset:.8},{transform:"none"}],{duration:160+i*30,easing:"steps(6)"});});if(ids.length)snd("draw");}
function setD(e){var t=D[e.to];if(!t)return;if(e.hp!==undefined)t.hp=e.hp;drawFoeHp();drawBar();drawTeeth();}

/* how each verb looks when it arrives */
var LEAVE={eaten:"bite",burned:"burn",burnt:"burn",drowned:"wet",buried:"sink","cut to pieces":"cut",cut:"cut","struck out":"strike"};
async function leaveBy(a,how,by){if(!a)return;a.gone=true;a.front=true;var k=LEAVE[how]||"gone",b=by&&(by==="foe"||CS.a[by]),q=by==="foe"?spot("foe"):null,th=$('.th[data-a="p:'+a.id+'"]',ui);if(th)th.style.visibility="hidden";var pn=$('.pin[data-id="'+a.id+'"]',ui);if(pn)pn.style.visibility="hidden";
  if(k==="bite"){if(q){ST.attack();snd("chomp");hop(a,q.x,q.y+30,190,30);await wait(170);}else snd("chomp");for(var i=1;i<=3&&!still;i++){a.vs="bitten";a.bites=i;await wait(60);}}
  else if(k==="burn"){a.fs="burning";pow(spot(a.id).x,spot(a.id).y,"burning",4);snd("burn");await wait(170);}
  else if(k==="wet"){a.fs="wet";snd("drown");await wait(130);}
  else if(k==="sink"){snd("dig");a.sink=performance.now();await wait(230);delete CS.a[a.id];return;}
  else if(k==="cut"){a.vs="hurt";snd("cut");await wait(90);}
  else if(k==="strike"){snd("strike");var s=spot(a.id),d=document.createElement("i");d.className="bar0";d.style.left=s.x-54+"px";d.style.top=s.y-10+"px";fx.appendChild(d);await wait(220);d.remove();}
  else snd("poof");
  if(!still&&!fast){a.vs="vanish"+(a.bites?" bitten":"");a.k=ramp(200);await wait(190);}delete CS.a[a.id];}
/* things make their own entrance */
var RUNS=/^(DOG|WOLF|RAT|KING|WITCH|WIDOW|MOTHER|TEETH|HAND|NAME)$/,FADES=/^(SHADOW|GHOST|RAIN|MOON|FIRE|STORM|RIVER|GRAVE)$/,FLIES=/^(MOTH|CROW)$/;
async function enter(id,owner,adj){var a=CS.a[id];if(a)delete CS.a[id];a=actor(id,owner);a.st=NATST[adj]||"";var p=seatPos(a),L=a.seat<2&&owner!=="foe"||owner==="foe"&&a.seat%2;a.x=p.x;a.y=p.y;
  if(still||fast)return a;a.front=true;
  if(RUNS.test(id)){snd("come",1);a.x=L?-60:box().w+60;hop(a,p.x+(L?-1:1)*Math.abs(p.x-a.x)*.4,p.y,110,20);await wait(105);hop(a,p.x,p.y,110,20);await wait(120);}
  else if(FADES.test(id)){snd("come",2);a.vs="appear";a.k=ramp(230);await wait(235);a.vs="";a.k=undefined;}
  else if(FLIES.test(id)){snd("come",1);a.x=L?-50:box().w+50;a.y=p.y-190;hop(a,p.x,p.y,220,-24);await wait(225);}
  else{snd("come",3);a.y=-10;hop(a,p.x,p.y,130,0);await wait(125);ST.shake(.25);hop(a,p.x,p.y,90,12);await wait(80);}
  a.front=false;return a;}
/* somebody goes for somebody */
async function lunge(by,to,v){var a=CS.a[by],p=spot(to);if(by==="foe"){ST.attack();snd("whoosh");if(CS.a[to])await wait(110);else await wait(120);}
  else if(by==="me"){var m=$(".meb",ui);if(m&&m.animate&&!still&&!fast)m.animate([{transform:"none"},{transform:"translateY(-34px)"},{transform:"none"}],{duration:200,easing:"steps(5)"});snd("whoosh");await wait(90);}
  else if(a){a.front=true;snd("hop");hop(a,p.x+(a.x<p.x?-22:22),p.y+34,150,to==="foe"?34:22);await wait(145);}
  if(v)pow(p.x,p.y-10,v,to==="foe"?6:5);return p;}
function floatPt(id){var p=spot(id),b=id==="foe"&&$(".sub .said",ui),q=b&&$(".sub",ui).style.visibility!=="hidden"?rel(b):null;return {x:p.x,y:Math.max(q?q.y+q.h+74:130,p.y-(id==="foe"?56:id==="me"?40:30)),w:0,h:0};}

async function play(ev,a,c){var i,e,IT=D.foe.isIt,f=D.foe,said="",half="me",p,q,n,near="";fx.innerHTML="";
  if(a.t==="swallow"){snd("swallow");(a.ids||[]).forEach(function(id){var w=$('.hand [data-id="'+id+'"]',ui);if(w&&w.animate&&!still)w.animate([{transform:"none"},{transform:"translateY(60px) scale(.2)"}],{duration:160,easing:"steps(5)",fill:"forwards"});});await wait(170);return;}
  $(".fight",ui).classList.add("play");$(".sub",ui).style.visibility="hidden";lit={};chipsNow=[];gulping=null;
  if(a.t==="hush"){snd("swallow");D.hand=[];$(".line",ui).innerHTML='<span class="sm">...</span>';}else D.hand=D.hand.filter(function(h){return a.ids.indexOf(h.id)<0||h.w==="";});
  /* the shadows of what was named wait outside until they are called */
  Object.keys(CS.a).forEach(function(k){if(CS.a[k].ghost)delete CS.a[k];});CS.links=[];drawHand();drawActs();drawBar();drawRoomBusy();$(".read",ui).className="read tell";$(".read",ui).innerHTML="";paintAll();
  for(i=0;i<ev.length;i++){e=ev[i];
    if(e.text&&!/^(say|goes|die|heal|hurt|draw)$/.test(e.e))tell(e.text);
    if(half==="me"&&said){if(e.e==="come")beat("",e.id);else if(e.v&&/^(hurt|fizzle|immune)$/.test(e.e)||BV[e.e])beat(e.v||BV[e.e]);else if(e.e==="gone"&&e.by)beat(verbOf(e.how));else if(e.e==="reason")$$(".line .pw",ui).slice(-2).forEach(function(q){q.classList.add("hot");});}
    switch(e.e){
      case "say":said=e.text;half=e.who;allHome();near="";
        if(e.who==="me")await sayMine(c,ev);else{if(hurries<2)fast=false;spent(true);$$(".fl",fx).forEach(function(q){q.remove();});$(".read",ui).innerHTML="";await sayFoe(e,c,IT);}break;
      case "come":await enter(e.id,e.owner,(ev.slice(i+1,i+3).filter(function(x){return x.e==="adj"&&x.id===e.id;})[0]||{}).adj);drawRoomBusy();await wait(e.owner==="foe"?160:70);break;
      case "leave":q=CS.a[e.id];if(q){q.gone=true;snd("hop");p=where(q,performance.now());hop(q,p.x<box().w/2?-70:box().w+70,p.y,220,16);await wait(215);delete CS.a[e.id];drawRoomBusy();}break;
      case "adj":q=CS.a[e.id];p=floatPt(e.id);if(q){q.st=NATST[e.adj]||"";q.vs="hurt";await wait(60);q.vs="";}if(e.adj)pow(p.x,p.y,(word(e.adj).nat||e.adj),4);snd("become");await wait(150);break;
      case "hurt":
        q=e.by&&e.by!==e.to?e.by:"";if(q&&e.v){if(near!==q+e.to){p=await lunge(q,e.to,e.v);near=q+e.to;}else{p=spot(e.to);pow(p.x,p.y-10,e.v,6);await wait(70);}}else p=spot(e.to);
        setD(e);n=e.n;tell(e.text);
        if(e.to==="foe"){var F=force(n),last=e.hp<=0,pt=floatPt("foe");$$(".fl.why",fx).forEach(function(q){q.remove();});if($(".fl",fx))pt.x+=box().w*.2*((FN%2)*2-1);ST.hit(Math.min(1,.45+n/9));star(p.x,p.y+6,n>=5?70+Math.min(n,18)*6:50,n>=5?230:150);float(pt,n,sizeOf(n));if(e.why)float({x:pt.x,y:pt.y+(n>=8?120:n>=5?86:62),w:0,h:0},e.why,"why");snd("hurt",n);if(e.v)snd(e.v.toLowerCase());
          if(F||last){shake(last?3:F);bits(said,p.x,p.y,Math.min(12,2+n));await stop(last?190:[0,40,90,170][F],F>1||last);}await wait(e.why?380:n>=5?300:230);}
        else if(e.to==="me"){var hk=Math.max(1,force(n));shake(hk);ST.shake(.6+hk*.2);star(p.x,p.y,44+Math.min(n,16)*6,170);if(!still&&!fast)for(var tq=0;tq<Math.min(6,Math.ceil(n/2));tq++)toss("","tooth",box().w*(.12+.09*tq),stH-10,(tq%2?1:-1)*(20+tq*14),-46-(tq*31)%50,460+tq*40,tooth(false));
          float(floatPt("me"),"\u2212"+n,sizeOf(n));if(e.why)float({x:p.x+20,y:p.y-(n>=12?150:n>=8?132:n>=5?114:n>=3?84:72),w:0,h:0},e.why,"why");snd("hurt",n);if(hk>1)await stop(hk>2?130:70,hk>2);await wait(e.why?360:260);}
        if(CS.a[q]){goHome(CS.a[q]);if(e.v&&!nextBy(ev,i,q))near="";}break;
      case "heal":if(e.n){setD(e);tell(e.text);float(floatPt(e.to),"+"+e.n,"",sign("heart",2,3,false,0));snd("heal",e.n);await wait(230);}break;
      case "fire":p=floatPt(e.to);if(CS.a[e.to])CS.a[e.to].fs=e.on?"burning":"";if(D[e.to])D[e.to].fire=e.on?2:0;pow(p.x,p.y+20,e.on?"burning":"wet",5);snd(e.on?"burns":"drowns");await wait(230);break;
      case "gone":q=CS.a[e.id];if(e.by&&CS.a[e.by]&&e.by!==e.id&&q){await lunge(e.by,e.id,verbOf(e.how));}
        if(q){await leaveBy(q,e.how,e.by);drawRoomBusy();}if(CS.a[e.by])goHome(CS.a[e.by]);near="";await wait(200);break;
      case "fizzle":q=CS.a[e.id];p=spot(e.id);snd("fizzle");if(q&&!still&&!fast){hop(q,q.x+(q.x<box().w/2?26:-26),q.y,110,22);await wait(110);q.vs="fallen";await wait(240);q.vs="";goHome(q);}else if(e.id==="foe")ST.shake(.4);if(!fast&&!still)toss("...","dots",p.x,p.y-40,10,-20,700);await wait(420);break;
      case "immune":p=await lunge(e.by,e.id,e.v);snd("clank");float(floatPt(e.id),"0","");if(CS.a[e.by])goHome(CS.a[e.by]);await wait(360);break;
      case "refuse":case "miss":q=CS.a[e.id];snd("deny");if(q&&!still&&!fast)for(n=0;n<4;n++){q.x+=n%2?8:-8;await wait(40);}else if(e.id==="foe")ST.shake(.5);await wait(430);break;
      case "guard":case "instead":q=CS.a[e.id];p=spot(e.to&&e.e==="guard"?e.to:e.id);if(q&&e.e==="guard"){q.front=true;snd("hop");hop(q,e.to==="me"?box().w*.3:p.x+18,e.to==="me"?CS.floor+8:CS.floor+4,170,40);await wait(175);snd("guard");pow(spot(e.id).x,spot(e.id).y-30,"guard",4);}else snd("hates");await wait(210);break;
      case "stands":snd("guard");await wait(200);break;
      case "slip":q=CS.a[e.id];if(q){snd("hop");hop(q,q.x+(q.x<box().w/2?46:-46),q.y,120,30);await wait(220);goHome(q);}await wait(150);break;
      case "back2":case "return":near="";snd(e.e==="return"?"clank":"hates");await wait(190);break;
      case "ring":q=CS.a[e.id];snd("ring");if(q&&!still&&!fast)for(n=0;n<4;n++){q.x+=n%2?6:-6;await wait(45);}await wait(260);break;
      case "love":case "hate":case "wed":case "kiss":case "become":await bond(e);break;
      case "steal":q=CS.a[e.id];snd("steal");if(q){q.owner=e.to;q.seat=freeSeat(e.to,q);if(q.seat<0)q.seat=0;goHome(q,240);await wait(260);drawRoomBusy();}await wait(170);break;
      case "word":snd("steal");p=e.to==="me"?spot("foe"):{x:box().w*.5,y:stH+200};q=document.createElement("div");q.className="flyw";q.innerHTML=tile(e.w);fx.appendChild(q);paintAll(q);q.style.left=p.x-46+"px";q.style.top=p.y-30+"px";n=e.to==="me"?box().h-stH-60:-(stH*.5+200);if(q.animate&&!still&&!fast)q.animate([{transform:"none"},{transform:"translateY("+n+"px) scale("+(e.to==="me"?1:.4)+")"}],{duration:300,easing:"steps(8)",fill:"forwards"});await wait(320);q.remove();await wait(120);break;
      case "line":snd("pin");drawPin(e.id,c,a);await wait(430);break;
      case "goes":tell(e.text);q=$('.pin[data-id="'+e.id+'"]',ui);snd("goes");if(q){q.classList.add("on");var dt=$$("em i",q).pop();if(dt)dt.remove();}near="";await wait(360);if(q)q.classList.remove("on");break;
      case "lineEnd":q=$('.pin[data-id="'+e.id+'"]',ui);if(q){snd("lift");if(q.animate&&!still)q.animate([{transform:"none"},{transform:"translateY(80px)",visibility:"hidden"}],{duration:200,easing:"steps(5)",fill:"forwards"});}await wait(230);break;
      case "reason":snd(e.good?"because":"fizzle");await wait(e.good?300:380);break;
      case "turned":q=CS.a[e.id];snd("hates");if(q){q.fs="angry";}await wait(420);if(q)q.fs="";break;
      case "stop":snd("clank");await wait(330);break;
      case "skip":allHome();$(".line",ui).innerHTML="";await wait(520);break;
      case "rage":snd("hates");ST.shake(.7);await wait(330);break;
      case "note":if(e.text)await wait(360);break;
      case "mark":var mk=$('.mks [data-m="'+e.id+'"]',ui);snd("mark");if(mk)float(mk,"","",ic("m_"+e.id,3,"x2"));await wait(e.burn?620:240);break;
      case "heard":await learnFly(c.text,e.n);break;
      case "turn":allHome();await wait(120);break;
      case "slur":snd("slur");note(e.text,1700);await wait(120);break;
      case "black":snd("strike");note(e.text,1700);break;
      case "die":if(e.who==="foe")await foeDies(IT,e.text);
        else{tell(e.text);snd("die");shake(3);ST.shake(1);D.me.hp=0;drawTeeth();teethFall(false);if(!still)app.classList.add("neg");await wait(110);app.classList.remove("neg");await wait(900);}break;
    }}
  var fi=$(".fight",ui);if(fi)fi.classList.remove("play");}
/* does the same doer strike again right away */
function nextBy(ev,i,by){var n=ev[i+1];return n&&n.e==="hurt"&&n.by===by;}
function verbOf(how){return {eaten:"EATS",burned:"BURNS",drowned:"DROWNS",buried:"BURIES",broken:"BREAKS","cut to pieces":"CUTS"}[how]||"";}
/* names under the figures while the show runs: only who is there */
function Z(a){var z=TH.size?TH.size(a.w):{h:44,up:0};return (z.h+(z.up||0))*CS.px+28;}
function drawRoomBusy(){var el=$(".room",ui),pn=$(".pins",ui);if(!el)return;el._h="";var keep={};el.innerHTML=Object.keys(CS.a).filter(function(k){return !CS.a[k].gone;}).map(function(id){var a=CS.a[id],p=seatPos(a);keep[id]=1;return '<span class="th '+(a.owner==="foe"?"its":"mine")+'" data-a="p:'+id+'" style="left:'+edge(p.x,112)+"px;top:"+(p.y-(a.owner==="foe"?Z(a):90))+'px;width:112px;height:'+(short()&&!wide()?104:112)+'px"><span class="pl"><b>'+esc((a.owner==="foe"?(FO[(D.foe||{}).fid]||{his:"ITS"}).his+" ":"")+id)+"</b></span></span>";}).join("");
  $$(".pin",pn).forEach(function(q){if(!keep[q.getAttribute("data-id")]||q.classList.contains("gh")){q.remove();pn._h="";}});}
function drawPin(id,c,a){var pn=$(".pins",ui),t=here(id);if(!pn)return;if($('.pin[data-id="'+id+'"]',pn))$('.pin[data-id="'+id+'"]',pn).remove();var A=CS.a[id];if(!A)return;var txt=(t&&t.line&&t.line.text||c.text||"").replace(/\.$/,""),at=txt.indexOf(id+" "),p=seatPos(A),pw=Math.min(170,box().w*.44),x=Math.max(pw/2+4,Math.min(box().w-pw/2-4,p.x)),z=TH.size(A.w);if(at>=0)txt=txt.slice(at+id.length+1);
  pn.insertAdjacentHTML("beforeend",'<span class="pin new" data-id="'+id+'" data-p="pin" style="left:'+Math.round(x-pw/2)+"px;width:"+Math.round(pw)+"px;bottom:"+Math.round(box().h-(p.y-(z.h+(z.up||0))*CS.px-8)-16)+'px"><span>'+itx(txt)+"</span><em>"+new Array(4).join("<i></i>")+"</em></span>");pn._h="";paintAll(pn);}
/* a feeling travels from one to the other */
async function bond(e){var g={love:"heart",hate:"knife",wed:"rings",kiss:"kiss",become:"become"}[e.e],A=e.id&&spot(e.id),B=e.to&&spot(e.to);snd({love:"loves",hate:"hates",wed:"marries",kiss:"kisses",become:"become"}[e.e]);
  if(CS.a[e.id]&&e.to&&e.e!=="become"){hop(CS.a[e.id],CS.a[e.id].x,CS.a[e.id].y,150,16);}
  if(A&&B&&!still&&!fast){var d=document.createElement("div");d.className="pow";d.innerHTML=sign(g,4,3,false,0);d.style.left=A.x+"px";d.style.top=A.y+"px";fx.appendChild(d);d.style.animation="none";if(d.animate)d.animate([{transform:"translate(-50%,-50%) scale(.5)"},{transform:"translate(calc(-50% + "+(B.x-A.x)*.5+"px),calc(-50% + "+((B.y-A.y)*.5-40)+"px))"},{transform:"translate(calc(-50% + "+(B.x-A.x)+"px),calc(-50% + "+(B.y-A.y)+"px))"}],{duration:300,easing:"steps(9)"});await wait(290);d.remove();if(CS.a[e.to])hop(CS.a[e.to],CS.a[e.to].x,CS.a[e.to].y,120,12);}
  if(!CS.links.some(function(l){return l.a===e.id&&l.b===e.to&&l.g===g;})&&/^(heart|knife|rings)$/.test(g))CS.links.push({a:e.id,b:e.to,g:g});
  await wait(220);}

/* ---- speaking ---- */
/* my sentence leaves the paper and is said out loud, one word at a time */
async function sayMine(c,ev){var s=document.createElement("div"),ws=blocks(c.words),n=ws.length,el=$(".line",ui),m=$(".meb",ui);s.className="slam";
  s.innerHTML=ws.map(function(b){return '<span class="'+(b.small?"sm":"pw"+(b.id==="foe"&&boss2()?" it":""))+'" style="visibility:hidden">'+esc(b.t)+"</span>";}).join(" ")+'<span class="sm" style="visibility:hidden">.</span>';
  s.style.top=Math.max(96,CS.floor-(short()?170:230))+"px";fx.appendChild(s);fitText(s,wide()?[80,60]:short()?[50,40,30]:[60,50,40,30],short()?110:180);
  if(m)m.classList.add("talk");snd("say",{n:Math.min(8,Math.ceil(n*.7)),amount:n*2});bt=0;if(el)el.innerHTML=ws.map(function(b){return '<span class="'+(b.small?"sm":"pw"+(b.id==="foe"&&boss2()?" it":""))+'" data-id="'+esc(b.id)+'">'+esc(b.t)+"</span>";}).join(" ")+'<span class="sm dot">.</span>';
  var k=Math.min(95,Math.max(45,700/n));for(var q=0;q<s.children.length;q++){var w=s.children[q];w.style.visibility="";if(!w.classList.contains("sm"))w.style.animation="slam .12s steps(3)";if(q%2===0)await wait(k);}
  say2("You say: "+low(c.text)+".");await wait(260+Math.min(300,n*22));if(m)m.classList.remove("talk");
  if(s.animate&&!still&&!fast){s.animate([{transform:"none"},{transform:"translateY(-30px) scale(.5)"}],{duration:100,easing:"steps(4)",fill:"forwards"});await wait(95);}s.remove();}
function boss2(){return !!(D&&D.foe&&D.foe.isIt);}
var PITCH={slime:62,bats:250,imp:170,boulder:44,watcher:92,hound:74,censor:128,clerk:140,parrot:270};
async function sayFoe(e,c,IT){var s=$(".sub",ui),n=e.text.split(" ").length;
  if(IT)return sayIt(e,c);
  if(s){s._h="";s.style.visibility="";$$(".after",s).forEach(function(q){q.remove();});var b=$(".said",s);if(!b){s.insertAdjacentHTML("afterbegin",'<button type="button" class="said" data-p="bubble"><span class="tx"></span></button>');b=$(".said",s);}
    b.className="said now";b.innerHTML='<span class="tx">'+e.text.split(" ").map(function(w){return '<span style="visibility:hidden">'+esc(w)+"</span>";}).join(" ")+"</span>";fitText($(".tx",b),wide()?[50,40,30,24]:short()?[24,20]:[40,30,24,20],short()?50:112);paintAll(s);
    snd("foesay",{n:Math.min(8,Math.ceil(n*.6)),f0:PITCH[D.foe.fid]||90});ST.speak(Math.min(1500,n*95));
    var L=$$(".tx span",b),k=Math.min(85,Math.max(24,900/n));for(var i=0;i<L.length;i++){L[i].style.visibility="";if(!still)L[i].style.animation="slam .1s steps(2)";if(k>40||i%2)await wait(k>40?k:k*2);}}
  say2("It says: "+low(e.text));await wait(200+Math.min(650,n*42));}
/* IT opens its mouth, and what comes out is yours: first exactly as you said it and where, then with ITS corrections */
async function sayIt(e,c){var s=$(".sub",ui),lines=c.i&&c.i.lines&&c.i.lines.length?c.i.lines:[{text:e.text.replace(/\.$/,""),caption:"",orig:""}],d=document.createElement("div");d.className="itsay";if(s){s._h="";s.style.visibility="hidden";}
  /* the room may have changed since: what is said now is what counts */
  var now=lines.length>1?e.text.replace(/\.$/,"").split(". "):[e.text.replace(/\.$/,"")];if(now.length!==lines.length)now=lines.map(function(l){return l.text;});
  if(ST.ok)ST.palette([pal[0],pal[0],pal[1],pal[2]]);app.classList.add("dark");snd("hushed");var fr=frameO;if(!still)frameO={top:short()?40:60,bot:short()?26:34,tall:1.72,wide:1.7,x:0,y0:S.floor===2?.12:.5};
  try{for(var i=0;i<lines.length;i++){var l=lines[i],o=l.orig,k,w;d.innerHTML='<p class="cp"><span class="cap">'+itx(l.caption||"IT has a mouth of its own.",true)+'</span></p><p class="tx">'+edited(o||now[i],now[i],true)+'<span class="k">.</span></p>';d.style.top=(short()?84:92)+"px";fx.appendChild(d);var tx=$(".tx",d);fitText(tx,wide()?[60,50,40]:short()?[40,30,24]:[50,40,30],short()?120:190);
      w=tx.children;for(k=0;k<w.length;k++)w[k].style.visibility="hidden";$$(".ov",tx).forEach(function(q){q.classList.add("wait");});
      await wait(o?520:260);snd("it",{n:Math.min(9,w.length),amount:16});ST.speak(2400);
      for(k=0;k<w.length;k++){if(w[k].classList.contains("wait"))continue;w[k].style.visibility="";if(!still)w[k].style.animation="slam .1s steps(2)";await wait(Math.min(110,900/w.length));}
      var ov=$$("s,.ov",tx);if(ov.length){await wait(o?300:80);for(k=0;k<ov.length;k++){if(ov[k].tagName==="S"){ov[k].classList.add("cut");snd("strike");shake(1);await wait(110);}else{ov[k].style.visibility="";ov[k].classList.remove("wait");if(!still)ov[k].style.animation="slam .16s steps(4)";snd("itword");ST.hit(.25);shake(2);await wait(190);}}}
      say2((l.caption||"")+" IT says: "+low(now[i]));await wait(420+Math.min(700,now[i].split(" ").length*45));}
  }finally{ST.palette(pal);app.classList.remove("dark");frameO=fr;}
  ST.attack();if(s){s.style.visibility="";s.innerHTML='<div class="said itb now" data-p="bubble:it"><span class="tx">'+now.map(function(t){return esc(t)+".";}).join(" ")+"</span></div>";fitText($(".tx",s),[24,20],60);paintAll(s);}d.remove();}
/* the end of a foe: its teeth drop out, it falls apart, and its name is crossed out */
async function foeDies(IT,bye){var f=D.foe,d=document.createElement("div"),su=$(".sub",ui);f.hp=0;drawFoeHp();allHome();
  if(su)su.style.visibility="hidden";$$(".fl",fx).forEach(function(q){q.remove();});var nb=$(".nm",ui);if(nb)nb.style.visibility="hidden";
  drawTeeth();ST.hit(1);ST.die();shake(IT?3:2);snd("die");teethFall(true);
  Object.keys(CS.a).forEach(function(k){var a=CS.a[k];if(a.owner==="foe"){a.vs="vanish";a.k=ramp(300);a.gone=true;}else if(!still)hop(a,a.x,a.y,220,24);});
  if(IT&&!still)lastWords().concat((S.lastFoe&&S.lastFoe.made)||[]).slice(-12).forEach(function(w,i){setTimeout(function(){if(fast)return;var s=document.createElement("div"),b=box(),t=i/12*6.283+.4;s.className="fly";s.setAttribute("data-p","slip");s.textContent=w;fx.appendChild(s);paintAll(fx);s.style.left=b.w/2-s.offsetWidth/2+"px";s.style.top=stH*.5+"px";
    s.animate([{transform:"scale(.2)"},{transform:"translate("+Math.cos(t)*b.w*.9+"px,"+Math.sin(t)*stH*.9+"px) scale(1)"}],{duration:620,easing:"steps(12)"}).onfinish=function(){s.remove();};},120+i*70);});
  await wait(IT?620:240);
  d.className="slain";d.innerHTML="<b>"+nameTag(f)+"</b><i></i>";d.style.top=Math.round(stH*(IT?.4:.38))+"px";fx.appendChild(d);fitHuge();
  await wait(260);d.classList.add("cut");snd("slam");shake(1);await wait(120);
  if(bye)note(bye,2600).style.top=rel(d).y+rel(d).h+10+"px";
  await wait(IT?1500:950);}
/* the sentence leaves the paper and goes where IT keeps things */
async function learnFly(t,n){var ear=$(".ear",ui);D.heard=n;if(!ear)return;snd("learn");
  if(!still&&!fast){var d=document.createElement("div");$(".line",ui).innerHTML="";d.className="fly";d.setAttribute("data-p","slip");d.textContent=t.length>38?t.slice(0,36)+"...":t;fx.appendChild(d);paintAll(fx);var p=rel($(".mouth",ui)),r=rel(ear);d.style.left=(box().w-d.offsetWidth)/2+"px";d.style.top=p.y+20+"px";
    var dx=r.x+20-box().w/2,dy=r.y-p.y-10;d.animate([{transform:"none"},{transform:"none",offset:.3},{transform:"translate("+dx+"px,"+dy+"px) scale(.15)"}],{duration:300,easing:"steps(8)",fill:"forwards"});await wait(300);d.remove();}
  drawBar();float($(".ear .ic",ui),"+1","sm");ear.classList.add("tick");setTimeout(function(){ear.classList.remove("tick");},400);}

/* ================= 8 sheets ================= */
var openT=0;
function sheet(t,h,lo){if(!over.firstChild)openT=performance.now();over.innerHTML='<section class="sheet'+(lo?" lo":"")+'" role="dialog" aria-label="'+esc(t)+'">'+(lo?'<div class="edge" data-p="edge"></div>':"")+'<div class="hd"><h1>'+esc(t)+"</h1>"+ibtn("close","close","Close")+'</div><div class="bd">'+h+"</div></section>";app.classList.remove("postered");paintAll(over);fillPortraits(over);gate();snd("open");var c=$(".sheet .hd button",over);if(c)c.focus({preventScroll:true});}
function closeOver(){if(!over.firstChild)return false;over.innerHTML="";app.classList.remove("postered");gate();snd("close");return true;}
function explain(html){if(!over.firstChild)openT=performance.now();over.innerHTML='<div class="pop" data-a="close"><div class="in" data-p="card" role="dialog">'+html+"</div></div>";paintAll(over);snd("open");}
/* what a noun is able to do, in words */
function abilities(t){var d=word(t),L=[];Object.keys(E.NATURES||{}).forEach(function(k){var n=E.NATURES[k];if((d.nat||[]).indexOf&&(d.nat||[]).indexOf(k)>=0&&n.verb)L.push(low((W[n.verb]||{}).base));});(d.can||[]).forEach(function(v){L.push(low((W[v]||{}).base));});return L.filter(function(x,i){return L.indexOf(x)===i&&!((d.cant||[]).some(function(c){return low((W[c]||{}).base)===x;}));});}
function wordCard(t){var d=word(t),a=d.kind==="noun"?abilities(t):[],p=d.kind==="noun"&&d.nat.indexOf("PAPER")>=0;
  var k=d.kind==="noun"?(a.length?"Can "+a.join(", ")+". ":"Cannot harm a thing. ")+"Hits for "+d.n+"."+(p?" Made of paper.":""):d.kind==="verb"?({BURNS:"For things on fire.",DROWNS:"For things that are wet.",EATS:"For things with a mouth.",CUTS:"For things with an edge.",BREAKS:"For things of iron.",BURIES:"For the dead."}[t]||"Anybody can.")+(d.fam==="harm"?" The wrong doer fizzles.":""):d.kind==="adj"?"Goes before a thing, and stays true.":t==="AND"?"Goes after a finished sentence.":"Goes after a finished sentence. Then pick from what is offered.";
  return '<div class="wc">'+(d.kind==="noun"?'<span class="figb">'+figure(t,"",2)+"</span>":"")+"<div>"+tile(t)+"</div></div><div>"+esc(d.text)+"</div><small>"+esc(k)+"</small>";}
function explainWord(t){explain(wordCard(t));}
/* anybody in the room, held down */
function explainWho(k){if(!S)return;var o,h,id;if(k==="foe"){o=S.foe;if(!o)return;id="foe";h="<b>"+esc(o.isIt?"IT":fname(o))+"</b>"+itx(o.trick);}else if(k==="me"){o=S.me;id="me";h="<b>"+esc(title(CH[S.char].name))+"</b>"+esc(CH[S.char].rule);}
  else{id=k.slice(2);o=here(id);if(!o){var g=W[id];return g?explainWord(id):undefined;}h="<b>"+esc((o.owner==="foe"?(FO[S.foe.fid]||{his:"ITS"}).his+" ":"MY ")+(o.adj?o.adj+" ":"")+id)+"</b>"+esc(word(id).text);}
  var L=[],n=[];try{n=E.natures(S,id);}catch(e){}n.forEach(function(x){if(E.NATURES[x])L.push(E.NATURES[x].text);});if(o.fire)L.push("On fire for "+o.fire+(o.fire===1?" more turn.":" more turns."));
  if(o.love)L.push("Loves "+whom(o.love.to)+": steps in front of the next "+(o.love.n>1?o.love.n+" blows.":"blow."));if(o.hate)L.push("Hates "+whom(o.hate)+": they go for each other next.");if(o.wed)L.push("Married to "+whom(o.wed)+": what hurts one next hurts both.");if(o.line)L.push(itText(o.line.text)+" "+(o.line.left>=99?"For good.":o.line.left+(o.line.left===1?" more time.":" more times.")));if(o.note)L.push(o.note);
  explain(h+(L.length?"<small>"+itx(L.join(" "))+"</small>":""));}
function itText(t){return title(t).replace(/\bit\b/g,boss()?"IT":"it")+(/\.$/.test(t)?"":".");}
function whom(id){return id==="me"?"you":id==="foe"?(boss()?"IT":"the "+low(S.foe.name)):"the "+low(id);}
function count(a){var m={},o=[];a.forEach(function(x){if(!m[x.w]){m[x.w]={w:x.w,n:0};o.push(m[x.w]);}m[x.w].n++;});return o;}
/* the vocabulary is a type cabinet: things first, one shelf for every row */
function vocabSheet(){var g=[["noun","Things"],["verb","Verbs"],["adj","What they are like"],["joint","Joints"]],all=count(sorted(S.vocab)),wd=Math.min(box().w,760)-28,h='<p class="dim">'+S.vocab.length+" words. Hold one, or tap it, to read it.</p>";
  if(S.mine)h+='<div class="opt mineo" data-p="frame"><span class="figb">'+figure(S.mine.w,S.mine.adj,2)+'</span><span class="tx"><h3>'+esc(mineTx(S.mine))+"</h3>Follows you. Stands next to you when a fight starts.</span></div>";
  g.forEach(function(k){var l=all.filter(function(x){return word(x.w).kind===k[0];}),n=Math.max(3,Math.floor(wd/112)),i;if(!l.length)return;
    for(i=0;i<l.length;i+=n)h+='<div class="shf" style="grid-template-columns:repeat('+n+',1fr)">'+l.slice(i,i+n).map(function(q){return tile(q.w,{tag:"button",a:"xw:"+q.w,cnt:q.n});}).join("")+'</div><div class="plank" data-p="plank">'+(i?"":"<span>"+k[1]+"</span><span>"+l.reduce(function(a,q){return a+q.n;},0)+"</span>")+"</div>";});
  sheet("Your words",h);}
function marksSheet(){sheet("Your marks",S.marks.length?S.marks.map(function(m){var d=MK[m];return '<div class="opt" data-p="frame"><span class="side"><span class="mk big" data-p="seal:'+m+'"></span></span><span class="tx"><h3>'+esc(title(d.name))+"</h3>"+itx(d.text,true)+"</span></div>";}).join(""):"<p>None yet. Angry things carry them. So does IT.</p>",1);}
function mineSheet(){if(!S.mine)return;explain('<div class="wc"><span class="figb">'+figure(S.mine.w,S.mine.adj,2)+"</span></div><b>"+esc(mineTx(S.mine))+"</b>"+esc(word(S.mine.w).text)+"<small>It stands next to you when a fight starts.</small>");}
function saidSheet(){var it=boss();function one(x,i){return '<div class="opt scrap sent" data-p="scrap:'+(9+i%5)+'"><span class="tx"><span class="dim">'+(/^it/.test(x.at)?"Said to IT":"Said to the "+esc(low((FO[x.at]||{}).name)))+"</span><h3>"+edited(x.text,backText(x))+".</h3></span></div>";}
  sheet("What it knows",(S.heard.length?"<p>"+(it?"This is what you are fighting.":"At the top of this floor IT stands up and says these back to you, with a few corrections.")+"</p>"+S.heard.map(one).reverse().join(""):"<p>Nothing yet. It is listening, though.</p>")+(S.past&&S.past.length?"<h2>From before</h2>"+S.past.map(one).join(""):""));}
/* a little scene for the manual: who is there, and the sentence */
function scene(t,L){return '<div class="demo" data-p="paper"><p class="line">'+inked(t)+'<span class="sm">.</span></p></div>'+(L?'<div class="figs">'+L.map(function(x){return x.por?'<canvas class="porc" data-por="'+x.por+',44,44"></canvas>':Array.isArray(x)?figure(x[0],x[1],2):'<i class="op">'+sign(x,3,3)+"</i>";}).join("")+"</div>":"");}
function howSheet(){sheet("How it works","<h2>Say it and it happens</h2><p>Name a thing and it stands there. Then it does what you said.</p>"+scene("THE CANDLE BURNS THE SLIME",[["CANDLE"],"BURNS",{por:"slime"}])+
  "<h2>What it is decides what it can do</h2><p>A candle can burn. A dog can eat. A candle cannot eat, and you will both be embarrassed.</p><ul class=\"natl\">"+Object.keys(E.NATURES||{}).filter(function(k){return E.NATURES[k].verb;}).map(function(k){var n=E.NATURES[k];return "<li>"+sign(k,2,3)+"<b>"+esc({FIRE:"Fire",WATER:"Water",MOUTH:"A mouth",BLADE:"An edge",IRON:"Iron",DEAD:"The dead"}[k]||title(k))+"</b><span>"+esc(low(n.verb))+"</span></li>";}).join("")+"</ul>"+
  "<h2>They stay</h2><p>Things stand in front of you until something happens to them, and it will. Four at most. Tap one to put it in a sentence without using a word.</p>"+
  "<h2>Say more</h2><p>AND adds a second thing. BECAUSE wants a reason: a true one hits twice as hard. WHENEVER hangs a promise over somebody's head.</p>"+scene("THE DOG EATS THE SLIME WHENEVER IT EATS")+
  "<h2>The teeth</h2><p>Yours are at the bottom, theirs at the top. Hatched teeth are about to go. What the foe will say is already on the screen, and changes when you change the room.</p>"+
  "<h2>Hush and swallow</h2><p>Swallow trades words you do not want, once a turn, for free. Hush says nothing, costs the turn and brings a new hand.</p>"+
  "<h2>IT hears every word</h2><p>Your sentences are kept. At the top of the floor IT says them back to you, corrected.</p>");}
function pauseSheet(ask){if(ask)settle();var run=S&&screen!=="title"&&screen!=="choose"&&screen!=="won"&&screen!=="lost";sheet(run?"Hush":"Settings",'<div class="menu">'+(ask?"<p>Give up this run? What you said stays said.</p>"+btn("restart!","Yes, start again")+btn("close","No, go on"):
  btn("snd","<span>Sound</span><span>"+(opt.sound?"on":"off")+"</span>",{c:"sw"})+btn("mus","<span>Music</span><span>"+(opt.music?"on":"off")+"</span>",{c:"sw"})+btn("how","How it works")+(run?btn("restart","Start again")+btn("title",stored?"Leave. It keeps your place.":"Leave. It keeps your place until you close this."):"")+btn("close",run?"Go on":"Done",{c:"big"}))+"</div>",1);}
/* a word inside a sheet: keep the sheet underneath */
function explainOver(t){var keep=over.firstChild,n=document.createElement("div");n.className="pop";n.setAttribute("data-a","xpop");n.innerHTML='<div class="in" data-p="card">'+wordCard(t)+"</div>";$$(".pop",over).forEach(function(p){p.remove();});if(keep)over.appendChild(n);paintAll(over);snd("tap");}

/* ================= 9 input ================= */
function newRun(){pick=CH[pick]?pick:"orator";ls("sen_char",pick);var n=(parseInt(ls("sen_runs")||"0",10)||0)+1,open=JSON.parse(ls("sen_open")||"{}")||{};ls("sen_runs",String(n));
  /* the first run in this version has a hand that explains itself; after that nobody gets the same opening twice */
  var first=ls("sen_seen3")===null;S=E.newRun({char:pick,seed:(Date.now()^Math.floor(Math.random()*1e9))>>>0,first:first,last:open[pick]});ls("sen_seen3","1");open[pick]=S.open;ls("sen_open",JSON.stringify(open));
  line=[];D=null;sel=-1;foeSeen="";best=null;learned=[];save();return go("map");}
function run(a,el){var i=a.indexOf(":"),k=i<0?a:a.slice(0,i),x=i<0?undefined:a.slice(i+1),p=a.split(":");
  switch(k){
    case "p":put(x);break;
    case "u":unplace(+x);break;
    case "say":act({t:"say",ids:line.slice()});break;
    case "clear":clearLine();break;
    case "gulp":gulp(true);break;case "nogulp":gulp(false);break;
    case "allgulp":act({t:"swallow",ids:S.hand.filter(function(h){return !h.black;}).map(function(h){return h.id;})});break;
    case "swallow":act({t:"swallow",ids:gulping.slice()});break;
    case "hush":act({t:"hush"});break;
    case "new":snd("tap");closeOver();go("choose");break;
    case "xpop":var xp=$('[data-a="xpop"]',over);if(xp)xp.remove();break;
    case "continue":S=load();if(!S){go("choose");break;}resumed=true;snd("tap");D=null;sync();line=[];sel=-1;foeSeen="";best=null;learned=[];go(S.phase);break;
    case "ch":if(x!==pick){pick=x;snd("tap");show("choose");}break;
    case "begin":snd("slam");newRun();break;
    case "node":var r=+p[1],c=+p[2];if(r===S.map.row+1&&E.reachable(S).indexOf(c)>=0){if(sel===c&&picked===c){act({t:"enter",node:c});}else{sel=picked=c;snd("tap");var k0=$(".scr",ui).scrollTop;show("map");$(".scr",ui).scrollTop=k0;}}else{var n=S.map.rows[r][c],t=roomText(n);snd("tap");explain("<b>"+esc(t[0])+"</b><small>"+esc(t[1])+" You cannot get there from here in one step.</small>");}break;
    case "enter":act({t:"enter",node:sel});break;
    case "face":snd("tap");go("fight");break;
    case "climb":snd("step");go("map");break;
    case "take":act({t:"take",i:+x});break;
    case "home":act({t:"home",i:+x});break;
    case "mark":act({t:"takeMark",i:+x});break;
    case "skipw":snd("tap");act({t:"skipWord"});break;
    case "skiph":snd("tap");act({t:"skipHome"});break;
    case "skip":case "heal":case "grow":case "leave":snd("tap");act({t:k});break;
    case "bury":graveSel=graveSel===x?"":x;snd("tap");var sc=$(".opts",ui),y=sc?sc.scrollTop:0;show("grave");$(".opts",ui).scrollTop=y;break;
    case "nob":snd("deny");explain("<b>"+(S.left>0?"That one stays":"The grave is full")+"</b><small>"+(S.left>0?"You need enough words left to say something.":"Two burials a visit.")+"</small>");break;
    case "dig":var g=graveSel;graveSel="";act({t:"bury",id:g});break;
    case "unsay":act({t:"unsay",i:+x});break;
    case "poster":posterSheet();break;
    case "mine":mineSheet();break;
    case "vocab":if(S)vocabSheet();break;case "marks":marksSheet();break;case "said":saidSheet();break;case "how":howSheet();break;
    case "pause":snd("tap");pauseSheet();break;case "restart":pauseSheet(true);break;
    case "restart!":over.innerHTML="";ls(SAVE,null);S=null;D=null;line=[];go("choose");break;
    case "snd":opt.sound=!opt.sound;ls("sen_sound",opt.sound?"1":"0");audioOpt();pauseSheet();break;
    case "mus":opt.music=!opt.music;ls("sen_music",opt.music?"1":"0");audioOpt();pauseSheet();break;
    case "title":over.innerHTML="";snd("tap");go("title");break;
    case "again":go("choose");break;
    case "close":closeOver();break;
    case "xw":explainOver(x);break;
    case "ex":if(x==="foe")explainWho("foe");else if(x.slice(0,2)==="t:")explainWho(x);else if(x==="saved"){var v=E.intent(S);if(v&&v.saved)explain((v.saved.caption?"<small>"+itx(v.saved.caption)+"</small>":"")+"<b>"+itx(v.saved.text)+".</b><small>The best thing you said on this floor. IT is keeping it for last.</small>");}
      else if(x==="after"){var af=E.intent(S);if(af&&af.after)explain("<b>"+itx(af.after)+"</b><small>What it says the turn after this one.</small>");}
      else explain("<b>"+itx(foeLine().t)+"</b><small>What "+(boss()?"IT":"the "+esc(low(S.foe.name)))+" says next. It changes when the room does. Hatched teeth show what it costs you.</small>");break;
  }}
/* ---- taps. One door for fingers, mouse and keys.
   A tap belongs to what was under the finger when it came down, so a redraw in between cannot lose it or hand it to a neighbour.
   A screen that just changed does not let a drumming finger decide anything: the streak has to pause, or move, first. */
var woke=false,downs={},heldT=0,tapT=-1e9,lastT=-1e9,lastX=0,lastY=0,fresh=0,scrT=-1e9,scrEl=null;
var HAND=/^p:[wx]\d+$/,HEAVY=/^(hush|swallow|take:.*|home:.*|mark:.*|skip[wh]?|heal|grow|leave|enter|face|climb|title|again|begin|unsay:.*|dig|restart!|continue|new)$/,FIGHT=/^(p:.*|u:.*|say|hush|swallow|gulp|pause|vocab|said|marks|ex:.*)$/;
function wake(){if(woke)return;woke=true;var a=au();try{if(a){a.unlock();audioOpt();}}catch(e){}}
function settle(ms){fresh=performance.now()+(ms||300);}
function inside(o){return o&&o.closest?o.closest("[data-a]"):null;}
/* where a tile rests, whatever it is doing at the moment */
function rest(e){var l=0,q=0,o=e;while(o&&o!==app){l+=o.offsetLeft;q+=o.offsetTop;o=o.offsetParent;}return {id:e.getAttribute("data-id"),x:l,y:q,w:e.offsetWidth,h:e.offsetHeight};}
function off(r,px,py){return Math.max(r.x-px,px-r.x-r.w,r.y-py,py-r.y-r.h,0);}
/* the hand closes up when words leave it. Nobody can see that and aim anew within a blink, so a finger
   that comes down right after still means the word that stood there before */
var old={t:0,l:[]};
function hit(x,y,t){var el=inside(t),a,px,py,best=null,bd=6;if(screen!=="fight"||over.firstChild)return el;
  a=app.getBoundingClientRect();px=(x-a.left)/ZF;py=(y-a.top)/ZF;
  if(!busy&&performance.now()<old.t&&(!el||el.closest(".hand"))){var was=old.l.filter(function(r){return off(r,px,py)<2;})[0],e0=was&&byId(was.id)&&$('.hand [data-id="'+was.id+'"]',ui);if(e0){old.t=performance.now()+280;return e0;}}
  if(el)return el;
  /* nothing under the finger: a tile still flying to this place, or a near miss between two tiles */
  $$(".hand .w",ui).forEach(function(e){var d=off(rest(e),px,py);if(d<bd){bd=d;best=e;}});return best;}
function press(a,el,x,y,t){var gap=t-lastT,same=Math.abs(x-lastX)+Math.abs(y-lastY)<48;lastT=t;lastX=x;lastY=y;
  if(busy){hurry();if(a)keep(a,gap);return;}
  if(fresh){var w=/^[pu]:/.test(a||"");if(!w&&same&&(gap<600||t<fresh)||HEAVY.test(a||"")&&(gap<350||t<fresh)){
      /* one calm tap on a button that only leads on is early, not careless: it counts as soon as the screen has settled */
      if(ONWARD.test(a||"")&&gap>=600&&el)setTimeout(function(){if(el.isConnected&&!busy&&!over.firstChild){fresh=0;run(a,el);}},Math.max(0,fresh-performance.now())+16);
      return;}if(a)fresh=0;}
  if(a&&!(el&&el.disabled))run(a,el);}
var ONWARD=/^(new|begin|continue|enter|face)$/;
function keep(a,gap){if(ONWARD.test(a)&&!acting&&gap>=600){queued=[a];return;}if(/^ch:/.test(a)&&screen==="choose"){queued=queued.filter(function(q){return !/^ch:/.test(q);});queued.push(a);return;}if(queued.length>11)return;var w=function(q){return HAND.test(q);},had=queued.indexOf(a)>=0;
  if(w(a)&&S&&S.phase==="fight"||!had&&acting&&/^(pause|vocab|said|marks)$/.test(a))queued.push(a);}
app.addEventListener("scroll",function(e){scrT=e.timeStamp;scrEl=e.target;},true);
app.addEventListener("pointerdown",function(ev){wake();clearTimeout(heldT);if(ev.button>0)return;
  var el=hit(ev.clientX,ev.clientY,ev.target),d=downs[ev.pointerId]={x:ev.clientX,y:ev.clientY,el:el,a:el&&el.getAttribute("data-a"),scr:screen,out:!!over.firstChild&&!over.contains(ev.target)};
  if(ev.timeStamp-scrT<80&&scrEl&&scrEl.contains&&scrEl.contains(ev.target))d.dead=true; /* this finger only stops a moving list */
  var c=ev.target.closest?ev.target:null,w=el&&el.closest("[data-w]")||c&&c.closest("[data-w]"),who=!w&&el&&el.closest("[data-h]");
  if((w||who)&&!busy){var t=w?w.getAttribute("data-w"):who.getAttribute("data-h");heldT=setTimeout(function(){d.dead=true;if(who)explainWho(t);else if(over.firstChild)explainOver(t);else explainWord(t);},420);}});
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
    if(/^[0-9]$/.test(k)){var L=chipsNow.length?$$(".chip",ui):$$(".hand .w",ui),h=L[k==="0"?9:+k-1];if(h)key(h.getAttribute("data-a"));e.preventDefault();return;}
    if(k==="Enter"&&!busy){var f=document.activeElement,fa=f&&f.getAttribute&&f.getAttribute("data-a")||"";if((pv&&pv.ok||gulping&&gulping.length)&&!/^(hush|clear|gulp|nogulp|allgulp|pause|vocab|said|marks|ex)/.test(fa)){e.preventDefault();key(gulping?"swallow":"say");}return;}
    if(/^[mftg]$/i.test(k)&&!busy){var q=k.toLowerCase(),T=Object.keys(CS.a).filter(function(x){return !CS.a[x].ghost;});if(q==="m")key("p:me");else if(q==="f")key("p:foe");else for(var ti=0;ti<T.length;ti++)if(lit[T[ti]]){key("p:"+T[ti]);break;}return;}
    if(k==="h"||k==="H"){key("hush");return;}
    if(k==="s"||k==="S"){key(gulping?"nogulp":"gulp");return;}
    if(k==="Backspace"&&line.length&&!busy){e.preventDefault();unplace(line.length-1);return;}
  }
  if(busy){if(k==="Enter"||k===" "){e.preventDefault();hurry();}return;}
  if(screen==="map"&&/^Arrow(Left|Right)$/.test(k)){var R=E.reachable(S),i=R.indexOf(sel);sel=R[(i+(k==="ArrowRight"?1:R.length-1))%R.length];show("map");return;}
  if(screen==="choose"&&/^Arrow(Left|Right)$/.test(k)){var c=Object.keys(CH),j=c.indexOf(pick);run("ch:"+c[(j+(k==="ArrowRight"?1:3))%4]);return;}
  if(k==="Enter"&&(document.activeElement===document.body||!document.activeElement)){var b=$(".btn.big:not([disabled])",ui)||$(".btn[data-a=enter]",ui);if(b){e.preventDefault();key(b.getAttribute("data-a"));}}
});
var rz=0,lw=0,lh=0;function resized(){snap();var b=box();if(b.w===lw&&b.h===lh)return;lw=b.w;lh=b.h;pixel();if(!screen)return;clearTimeout(rz);rz=setTimeout(function re(){if(busy){rz=setTimeout(re,200);return;}if(screen==="intro"){stageH(box().h);return;}relayout();},120);}
/* the same screen again in a new size or a new font: no entrance, no jingle */
function relayout(){var y=($(".opts",ui)||{}).scrollTop;relay=true;try{show(screen);}finally{relay=false;}var o=$(".opts",ui);if(o&&y)o.scrollTop=y;}
window.addEventListener("resize",resized);

/* ================= 10 start ================= */
window.__sen={get state(){return S;},act:act,get busy(){return busy;},get screen(){return screen;},get line(){return line.slice();},get shown(){return D;},get lit(){return Object.keys(lit);},get best(){return best;},cast:CS,load:function(s){S=s;D=null;sync();line=[];sel=-1;foeSeen="";return go(s.phase);},go:go,stage:ST};
function boot(){snap();lw=box().w;lh=box().h;pixel();floorPal(0);if(!E.newRun){ui.innerHTML='<section class="moment"><p class="quote">The words have not arrived.</p><div class="grow"></div></section>';return;}show("title");}
boot();
if(document.fonts&&document.fonts.ready){var fw=function(){if(!screen||screen==="intro")return;if(busy){setTimeout(fw,200);return;}if(screen==="title"){fitLogo();paintAll();}else if(screen==="fight"&&$(".fight",ui))drawFight();else relayout();};document.fonts.ready.then(fw);
  /* the faces come late or never; the game does not wait for them */
  var gf=$("#gf"),lf=function(){gf.media="all";try{Promise.all([document.fonts.load('30px "Jersey 10"'),document.fonts.load('48px "Jacquard 24"')]).then(fw,noop);}catch(e){}};if(gf){gf.onload=lf;try{if(gf.sheet)lf();}catch(e){}}}
window.addEventListener("pagehide",function(){if(S&&screen!=="title"&&screen!=="choose")save();});
})();
