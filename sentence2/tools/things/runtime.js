/* THINGS: the 36 nouns as little dithered figures, baked from the stage's own renderer. No shader, no images, no alpha.
   Written by tools/things (bake.js, runtime.js). Do not edit src/things.js by hand.

   Things.names                       ["NAME","TEETH","MOTHER",...]; Things.has(name)
   Things.palette([c0,c1,c2,c3])      the four current colours. Not called: read from the CSS variables --c0..--c3 of the page
                                      (looked up again when Things.palette() is called with nothing). Call it on every change of floor.
   Things.draw(ctx,name,x,y,o)        x,y = the middle of the floor under its feet. Draws at whole pixels, nothing smoothed.
     o.scale  size of an art pixel (2, like the stage)      o.flip   look the other way
     o.t      clock in ms (default performance.now());      o.phase  ms added to it, so that two of a kind do not blink together
     o.frame  fix the idle frame instead (0..Things.frames(name)-1)
     o.state  one or more of the words below, "burning angry" or ["burning","angry"]
     o.k      0..1 for vanish / appear                      o.bites  1..3 for bitten (default 1)
     o.shadow true: a flat dithered shadow on the floor
     o.halo   true: a dark dithered ring round the figure, for a busy or bright background
   Things with writing on them (NAME, GRAVE) ignore flip.
   Things.canvas(name,o)              the same picture as a canvas (shared and cached: copy it, do not paint on it). CELL.w x CELL.h art
                                      pixels times o.scale (default 1). The floor point is CELL.x, CELL.y. Without o.frame: frame 0.
   Things.size(name)                  {w,h,up} of the figure in art pixels (h from the floor to its top); up = how high it hovers
   Things.icon(name,o)                20 x 20 art pixels for word tiles, as a cached canvas; o.scale, o.state also work here
   Things.glyph(name,o)               13 x 13 signs as a cached canvas: o.scale, o.tone (0..3, default 3), o.back (tone behind, default none),
                                      o.edge (tone of a one pixel outline: the canvas is then 15 x 15). Names: Things.glyphs
                                      The engine's words work too, in any case: FIRE WATER MOUTH BLADE IRON DEAD PAPER, EATS LOVES HATES ...
   Things.still = true                no idle motion (reduced motion). It is set from the system setting at the start.

   States. What it is:  burning wet dead angry paper iron hungry sharp soft secret enormous     What happens to it:  hurt bitten vanish appear fallen asleep
   (enormous only makes draw() half as large again.) The names of natures work as states: "FIRE" is "burning", "WATER" is "wet" and so on.
   They combine: first what it is made of (paper, iron), then harm, then fire, water and temper on top.
   Everything moving in a state follows the same clock as the idle frames. */
(function(root){
"use strict";
var DATA={/*DATA*/};
/*GLYPHS*/
var N=56,NI=20,W=72,H=78,FX=36,FY=73;       /* the cell: room around the figure for flames and spikes */
var B8=[];(function(){for(var y=0;y<8;y++)for(var x=0;x<8;x++){var v=0,s=32,a=x,b=y;for(var i=0;i<3;i++){var p=a&1,q=b&1;v+=s*(p===q?(p?.25:0):(p?.5:.75))*2;a>>=1;b>>=1;s*=.25;}B8.push((v+.5)/64);}})();
function bay(x,y){return B8[(y&7)*8+(x&7)];}
function rnd(a,b){var s=Math.sin(a*127.1+b*311.7)*43758.5453;return s-Math.floor(s);}

/* ---------- unpacking: an adaptive range decoder, the mirror of tools/things/pack.js ---------- */
function unpack(s,n,count){
  var d=atob(s),at=0,range=0xffffffff,code=0,P=new Uint16Array(4096),out=[],prev=null,i;
  for(i=0;i<P.length;i++)P[i]=1024;
  function next(){return at<d.length?d.charCodeAt(at++):0;}
  next();for(i=0;i<4;i++)code=(code*256+next())>>>0;
  function bit(i){var p=P[i],b=(range>>>11)*p,r;
    if(code<b){range=b;P[i]=p+((2048-p)>>4);r=0;}else{code=(code-b)>>>0;range=(range-b)>>>0;P[i]=p-(p>>4);r=1;}
    while(range<16777216){range=(range*256)>>>0;code=(code*256+next())>>>0;}return r;}
  function g(a,x,y){return x<0||y<0||x>=n?4:a[y*n+x];}
  while(count--){
    var f=new Uint8Array(n*n);
    for(var y=0;y<n;y++)for(var x=0;x<n;x++){
      var c=(prev?125+g(f,x-1,y)+5*g(f,x,y-1)+25*g(prev,x,y)+125*(g(prev,x+1,y)===4?1:0):g(f,x-1,y)+5*g(f,x,y-1)+25*g(f,x-1,y-1))*4,h;
      if(bit(c))f[y*n+x]=4;else{h=bit(c+1);f[y*n+x]=h*2+bit(c+2+h);}}
    out.push(f);prev=f;}
  return out;
}
var books={};
function book(name){
  var b=books[name],d=DATA[name];if(b||!d)return b||null;
  var n=d[5]||N;
  b=books[name]={fr:unpack(d[3],n,d[2]).map(function(f){var a=new Uint8Array(W*H).fill(4);for(var y=0;y<n;y++)a.set(f.subarray(y*n,y*n+n),(y+FY+1-n)*W+FX-n/2);return a;}),ms:[],all:0,ic:null};
  for(var i=0;i<d[2];i++){var m=d[0].length?d[0][i%d[0].length]:d[0];b.ms.push(m);b.all+=m;}
  var x0=W,x1=0,y0=H,y1=0;b.fr.forEach(function(a){for(var i=0;i<a.length;i++)if(a[i]<4){var x=i%W,y=i/W|0;x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y);}});
  b.box=[x0,y0,x1,y1];return b;
}
function frameAt(b,t){if(b.fr.length<2)return 0;t=((t%b.all)+b.all)%b.all;for(var i=0;i<b.ms.length;i++){if(t<b.ms[i])return i;t-=b.ms[i];}return 0;}

/* ---------- treatments: every one works on tones, so on any figure ---------- */
function edge(a,w,h,t){            /* one dark pixel all round */
  var o=a.slice();for(var y=0;y<h;y++)for(var x=0;x<w;x++){var i=y*w+x;if(a[i]!==4)continue;
    if((x&&a[i-1]<4)||(x<w-1&&a[i+1]<4)||(y&&a[i-w]<4)||(y<h-1&&a[i+w]<4))o[i]=t;}return o;
}
function boxOf(a,w,h){var b=[w,h,-1,-1];for(var i=0;i<a.length;i++)if(a[i]<4){var x=i%w,y=i/w|0;if(x<b[0])b[0]=x;if(x>b[2])b[2]=x;if(y<b[1])b[1]=y;if(y>b[3])b[3]=y;}return b;}
/* how deep inside the figure a pixel lies, up to 9 */
function depth(a,w,h){var d=new Uint8Array(w*h),i,k,n=0;for(i=0;i<a.length;i++)d[i]=a[i]<4?9:0;
  for(k=1;k<9;k++)for(i=w;i<a.length-w;i++)if(d[i]===9&&(d[i-1]===k-1||d[i+1]===k-1||d[i-w]===k-1||d[i+w]===k-1))d[i]=k;return d;}
var T={
  paper:function(a,w,h,o){         /* cut out of a ruled page */
    var b=boxOf(a,w,h),s=a.slice(),y,x,i,t;
    for(y=1;y<h-1;y++)for(x=1;x<w-1;x++){i=y*w+x;t=s[i];if(t<4)a[i]=t===0?(bay(x,y)<.8?0:1):t===1?((x+y)&1?1:3):t===2&&(y-b[1])%4===3?2:3;
      else if(s[i-1]<4||s[i+1]<4||s[i-w]<4||s[i+w]<4||s[i-w-1]<4||s[i-w+1]<4||s[i+w-1]<4||s[i+w+1]<4)a[i]=3;}
  },
  iron:function(a,w,h,o){          /* cast, riveted, with a shine that walks over it */
    var d=depth(a,w,h),s=a.slice(),b=boxOf(a,w,h),g=(o.n%16)*9-24,y,x,i,t,q;
    for(y=1;y<h-1;y++)for(x=1;x<w-1;x++){i=y*w+x;t=s[i];if(t>3)continue;q=x+y-b[0]-b[1];
      if(t===3)t=d[i]>2?((q%14+14)%14<3?3:1):2;else if(t===2)t=(q%14+14)%14<2?2:1;else t=0;
      if(d[i]===1)t=s[i-w]>3||s[i-1]>3?3:0;else if(d[i]===2&&t>0&&(s[i+2]>3||s[i+2*w]>3))t=0;
      if(d[i]>1&&q>=g&&q<g+3&&s[i]>0)t=3;a[i]=t;}
    for(y=b[1]+4;y<b[3]-1;y+=7)for(x=b[0];x<=b[2];x++){i=y*w+x;if(d[i]===4&&(d[i-1]===3||d[i+1]===3)&&a[i]!==4){a[i]=3;a[i+w]=0;a[i+1]=a[i+1]<4?0:4;}}
  },
  dead:function(a,w,h,o){          /* the colour has gone, the eyes of light too; flies */
    var b=boxOf(a,w,h);for(var i=0;i<a.length;i++){var t=a[i];if(t<4)a[i]=t===3?(bay(i%w,i/w|0)<.3?3:2):t===2?(bay(i%w,i/w|0)<.25?2:1):t===1?(bay(i%w,i/w|0)<.5?1:0):0;}
    o.over.push(function(z){for(var k=0;k<3;k++){var q=o.n*.7+k*2.1,x=Math.round((b[0]+b[2])/2+Math.cos(q*(k&1?1:-1))*(9+3*k)+k*4-4),y=Math.round(b[1]+2+Math.sin(q*1.7)*5+k*5),l=o.n&1;if(h!==H)return;
      stamp(z,w,h,l?["3...3",".3.3.",".000.","00000",".000."]:["00000","33033",".000.","00000",".000."],x-2,y-2);}});
  },
  soft:function(a,w,h){            /* no hard darks, a bruise */
    var b=boxOf(a,w,h);for(var i=0;i<a.length;i++){var x=i%w,y=i/w|0;if(a[i]===1&&bay(x,y)<.6)a[i]=2;}
    var cx=b[0]+(b[2]-b[0])*.62|0,cy=b[1]+(b[3]-b[1])*.6|0;for(var j=-4;j<5;j++)for(var k=-5;k<6;k++)if(j*j*1.5+k*k<24){var q=(cy+j)*w+cx+k;if(a[q]<4&&(j+k)&1)a[q]=1;}
  },
  secret:function(a,w,h,o){        /* only an outline and eyes: nobody saw it */
    var d=depth(a,w,h);for(var i=0;i<a.length;i++)if(a[i]<4)a[i]=d[i]===1?((i%w+(i/w|0)+o.n)%4<2?2:0):bay(i%w,i/w|0)<.09?1:0;
    var b=boxOf(a,w,h);if(h===H)o.over.push(function(z){stamp(z,w,h,QM,((b[0]+b[2])>>1)-3,((b[1]+b[3])>>1)-8+(o.n%8<4?0:1));});
  },
  hurt:function(a,w,h,o){for(var i=0;i<a.length;i++)if(a[i]<4)a[i]=a[i]===0?1:3;},
  bitten:function(a,w,h,o){        /* out of the edge, with the marks of the teeth */
    var b=boxOf(a,w,h),n=Math.min(3,o.bites||1),at=[[.86,.2],[.1,.52],[.9,.74]],k,i,x,y;
    for(k=0;k<n;k++){var cy=Math.round(b[1]+(b[3]-b[1])*at[k][1]),R=Math.max(6,Math.min(12,(b[2]-b[0])*.27)),l=at[k][0]<.5,cx=-1;
      for(x=0;x<w;x++){i=cy*w+(l?x:w-1-x);if(a[i]<4){cx=l?x:w-1-x;break;}}if(cx<0)continue;cx+=l?1:-1;
      for(y=cy-R-2|0;y<cy+R+3;y++)for(x=cx-R-2|0;x<cx+R+3;x++){if(x<0||y<0||x>=w||y>=h)continue;i=y*w+x;if(a[i]>3)continue;
        var dx=x-cx,dy=y-cy,an=Math.atan2(dy,dx),r=Math.sqrt(dx*dx+dy*dy)+Math.abs(((an*R/4)%1+1)%1-.5)*4-1;
        if(r<R)a[i]=4;else if(r<R+1.5)a[i]=3;}}
  },
  burning:function(a,w,h,o){       /* tongues from every upper edge, embers rising */
    var b=boxOf(a,w,h),s=a.slice(),hot=[],x,y,i,q=o.n%4;
    for(i=0;i<a.length;i++){y=i/w|0;x=i%w;if(a[i]===1&&bay(x,y)<.35)a[i]=2;}
    for(x=b[0]-1;x<=b[2]+1;x++){
      var run=0;for(y=h-2;y>0;y--){i=y*w+x;
        if(s[i]<4){run=0;continue;}
        if(s[i+w]<4||run){run++;var n=.5+.5*Math.sin(x*.9+q*1.571+Math.sin(x*.37+(b[3]-y)*.05)*2.),m=.5+.5*Math.sin(x*.41-q*1.571),L=2+8*n*n*(.4+.6*m)+3*m+(y<b[1]+8?3:0);
          if(run<=L)hot.push([i,run/L]);else run=0;}
      }}
    hot.forEach(function(e){a[e[0]]=e[1]<.62?3:2;});
    /* licks across the body */
    for(var k=0;k<5;k++){var u=b[0]+((b[2]-b[0])*(k+.5)/5|0)+(q&1?1:0),v=b[3]-((k*7+q*2)%((b[3]-b[1])*.6|0)|0),t=5+(k*3+q*2)%4;
      for(y=0;y<t;y++){var wd=y<2?1:y<t-2?2-(y>>2):0;for(x=-wd;x<=wd;x++){i=(v-y)*w+u+x+(y>t-3?(q&1):0);if(s[i]<4)a[i]=Math.abs(x)===wd&&wd?1:3;}}}
    o.over.push(function(z){for(var k=0;k<4;k++){var y=b[1]-4-((o.n*2+k*5)%14),x=b[0]+((b[2]-b[0])*rnd(k,3)|0)+(o.n+k&1);if(at(z,w,h,x,y)===4){put(z,w,h,x,y,3);if(k&1)put(z,w,h,x+1,y,2);}}});
  },
  wet:function(a,w,h,o){           /* running with water: dark streaks with bright heads, drops, a puddle */
    var b=boxOf(a,w,h),s=a.slice(),x,y,i,k,t,L=b[3]-b[1];
    for(i=0;i<a.length;i++){t=a[i];x=i%w;y=i/w|0;if(t===3&&bay(x,y)>.72)a[i]=2;if(t===2&&bay(x,y)>.75)a[i]=1;}
    for(k=0;k<7;k++){x=b[0]+1+((b[2]-b[0]-1)*(k+.5)/7+rnd(k,1)*3|0);var hd=b[1]+((o.n*3+rnd(k,2)*L|0)%(L+8));
      for(y=hd-9;y<=hd;y++){i=y*w+x;if(i<0||s[i]>3)continue;a[i]=y>hd-3?3:0;if(y>hd-2&&s[i+1]<4)a[i+1]=0;if(y<=hd-3&&s[i+1]<4&&(y&1))a[i+1]=3;}}
    o.over.push(function(z){var cx=(b[0]+b[2])>>1,r=Math.max(12,Math.min(30,(b[2]-b[0])*.6|0)),y0=FY;
      if(h===H)for(var x=-r;x<=r;x++){var e=Math.abs(x)>r-3;[0,1,2,3].forEach(function(j){if(Math.abs(x)>r-[4,1,0,4][j])return;var i=(y0+j)*w+cx+x;if(j<2&&z[i]<4&&z[i]>0)return;if(cx+x>=0&&cx+x<w&&y0+j<h)z[i]=j===3||e?0:((x+o.n+j*3)%9+9)%9<3?3:((x+j)&1?1:2);});}
      for(var k=0;k<3;k++){var q=(o.n+k*3)%8,xx=b[0]+((b[2]-b[0])*[.02,.97,.5][k]|0),yy=b[1]+L*[.5,.35,.75][k]+q*q*.7|0;if(yy<b[3]&&at(z,w,h,xx,yy)===4){put(z,w,h,xx,yy,3);put(z,w,h,xx,yy-1,2);put(z,w,h,xx-1,yy,0);put(z,w,h,xx+1,yy,0);put(z,w,h,xx,yy+1,0);}}});
  },
  sharp:function(a,w,h,o){spikes(a,w,h,o,8,4,0);},
  angry:function(a,w,h,o){         /* bristles, and the vein */
    var b=boxOf(a,w,h);if(h!==H)return;
    o.over.push(function(z){var cx=(b[0]+b[2])/2,cy=(b[1]+b[3])/2,k,q;
      for(k=0;k<12;k++){var an=k*.5236+.26,dx=Math.cos(an),dy=Math.sin(an);if(dy>.75)continue;
        for(q=44;q>4;q--){var v=at(z,w,h,Math.round(cx+dx*q),Math.round(cy+dy*q));if(v>=0&&v<4)break;}
        q+=4+((k+(o.n>>1))&1)*2;for(var e=0;e<5;e++){var X=Math.round(cx+dx*(q+e)),Y=Math.round(cy+dy*(q+e));if(at(z,w,h,X,Y)===4)put(z,w,h,X,Y,3);}}
      sign(z,w,h,"angry",Math.min(w-14,b[2]-7),Math.max(1,b[1]-6+(o.n%4<2?0:1)));});
  },
  hungry:function(a,w,h,o){        /* it drools, and a tongue goes round */
    var b=boxOf(a,w,h);if(h!==H)return;o.over.push(function(z){sign(z,w,h,o.n%4<2?"hungry":"chomp",Math.min(w-14,b[2]-7),Math.max(1,b[1]-7));});
  },
  asleep:function(a,w,h,o){if(h!==H)return;var b=boxOf(a,w,h);o.over.push(function(z){for(var k=0;k<2;k++){var q=(o.n+k*4)%8;stamp(z,w,h,k?ZS:ZB,Math.min(w-8,b[2]-3+k*4),Math.max(0,b[1]+4-q-k*4));}});}
};
var QM=[".00000.","0333330","0300330","0000330",".003300",".03300.",".00000.",".03300.",".00000."],
  ZB=["0000000","0333330","0000330","0033000","0330000","0333330","0000000"],ZS=["000000","033330","000300","003000","033330","000000"];
function at(a,w,h,x,y){return x<0||y<0||x>=w||y>=h?-1:a[y*w+x];}
function put(a,w,h,x,y,t){if(x>=0&&y>=0&&x<w&&y<h)a[y*w+x]=t;}
function stamp(a,w,h,s,x,y){s.forEach(function(r,j){for(var i=0;i<r.length;i++)if(r[i]!==".")put(a,w,h,x+i,y+j,+r[i]);});}
/* a glyph as a floating sign, white with a dark edge */
function sign(a,w,h,n,x,y){var g=GLYPHS[n].split("|"),p=function(i,j){return j>=0&&j<13&&i>=0&&g[j][i]==="x";};
  for(var j=-1;j<14;j++)for(var i=-1;i<14;i++)if(p(i,j))put(a,w,h,x+i,y+j,3);else if(p(i-1,j)||p(i+1,j)||p(i,j-1)||p(i,j+1))put(a,w,h,x+i,y+j,0);}
/* short thorns out of the outline, away from the middle; alt makes them jump */
function spikes(a,w,h,o,step,len,alt){
  var b=boxOf(a,w,h),s=a.slice(),cx=(b[0]+b[2])/2,cy=(b[1]+b[3])/2+4,k=0,seen=[];
  for(var y=b[1];y<=b[3]-4;y++)for(var x=b[0];x<=b[2];x++){var i=y*w+x;if(s[i]>3)continue;
    if(s[i-1]<4&&s[i+1]<4&&s[i-w]<4)continue;
    if(seen.some(function(e){return Math.abs(e[0]-x)+Math.abs(e[1]-y)<step;}))continue;seen.push([x,y]);k++;
    var dx=x-cx,dy=y-cy,l=Math.sqrt(dx*dx+dy*dy)||1,m=len+(alt?(k+(o.n>>1))%2*2:k%2);dx/=l;dy/=l;
    for(var q=1;q<=m+1;q++){var X=Math.round(x+dx*q),Y=Math.round(y+dy*q);if(at(s,w,h,X,Y)===4){put(a,w,h,X,Y,q>m?3:2);if(q<3){var X2=Math.abs(dx)>Math.abs(dy)?X:X+1,Y2=Math.abs(dx)>Math.abs(dy)?Y+1:Y;if(at(s,w,h,X2,Y2)===4)put(a,w,h,X2,Y2,1);}}}}
}
var ORDER=["soft","paper","iron","secret","dead","bitten","hurt","sharp","burning","wet","hungry","angry","asleep"],
  ALIAS={water:"wet",mouth:"hungry",blade:"sharp",fire:"burning",drowned:"wet",hard:"iron",dry:"paper",tender:"soft",toothed:"sharp",flash:"hurt",sleeping:"asleep",vanishing:"vanish",appearing:"appear"};
function list(s){s=!s?[]:typeof s==="string"?s.toLowerCase().split(/[\s,+]+/):s;return s.map(function(x){x=x.toLowerCase();return ALIAS[x]||x;});}
var LOOP=8;                         /* the treatments repeat after this many steps of 110 ms */
function treat(a,w,h,st,n,o,name){
  var c={n:n,bites:o.bites,over:[]};
  if(st.indexOf("fallen")>=0&&w===W){var b=boxOf(a,w,h),r=new Uint8Array(w*h).fill(4),hh=b[3]-b[1]+1,ww=b[2]-b[0]+1,x0=Math.max(1,(w-hh)>>1);
    for(var y=0;y<ww;y++)for(var x=0;x<hh;x++){var t=a[(b[1]+x)*w+b[0]+y];put(r,w,h,x0+hh-1-x,FY-(ww-1)+y,t);}a=r;}
  ORDER.forEach(function(k){if(T[k]&&st.indexOf(k)>=0)T[k](a,w,h,c);});
  a=edge(a,w,h,0);c.over.forEach(function(f){f(a);});
  if(o.halo){var s=a.slice(),q0,X,Y,low=/^(RAIN|STORM)$/.test(name)?40:h;   /* not round every drop */
    for(Y=0;Y<h;Y++)for(X=0;X<w;X++){q0=Y*w+X;if(s[q0]!==4)continue;var near=9;for(var j=-3;j<4;j++)for(var i2=-3;i2<4;i2++){var m=at(s,w,h,X+i2,Y+j);if(m>=0&&m<4&&Y+j<low)near=Math.min(near,Math.sqrt(j*j+i2*i2));}if(near<1.6||near<3.2&&(X+Y)&1)a[q0]=0;}}
  var v=st.indexOf("vanish")>=0,p=st.indexOf("appear")>=0;
  if(v||p){var k=o.k===undefined?.5:o.k,q=boxOf(a,w,h);if(p)k=1-k;for(var i=0;i<a.length;i++)if(a[i]<4){var yy=((i/w|0)-q[1])/Math.max(1,q[3]-q[1]);if(bay(i%w,i/w|0)<k*1.7-(v?1-yy:yy)*.7)a[i]=4;}}
  return a;
}

/* ---------- colours and canvases ---------- */
var pal=null,pk="",pool={},poolN=0;
function palette(p){
  if(!p){p=["#0b0a10","#2b2838","#8d8699","#ece5d5"];if(root.getComputedStyle){var s=getComputedStyle(document.documentElement);p=p.map(function(d,i){return s.getPropertyValue("--c"+i).trim()||d;});}}
  pk=p.join();pal=p.slice();return api;
}
var rgbs={};
function rgb(c){if(rgbs[c])return rgbs[c];var k=document.createElement("canvas");k.width=k.height=1;var x=k.getContext("2d");x.fillStyle=c;x.fillRect(0,0,1,1);var d=x.getImageData(0,0,1,1).data;return rgbs[c]=[d[0],d[1],d[2]];}
function paint(a,w,h,z,flip){
  var c=document.createElement("canvas"),x,g,im,i,k;c.width=w;c.height=h;x=c.getContext("2d");im=x.createImageData(w,h);var P=pal.map(rgb);
  for(i=0;i<a.length;i++)if(a[i]<4){k=(flip?(i/w|0)*w+w-1-i%w:i)*4;g=P[a[i]];im.data[k]=g[0];im.data[k+1]=g[1];im.data[k+2]=g[2];im.data[k+3]=255;}
  x.putImageData(im,0,0);if(z===1)return c;
  g=document.createElement("canvas");g.width=w*z;g.height=h*z;x=g.getContext("2d");x.imageSmoothingEnabled=false;x.drawImage(c,0,0,w*z,h*z);return g;
}
function keep(key,make){if(!pal)palette();key+="|"+pk;var c=pool[key];if(!c){if(poolN>360){pool={};poolN=0;}c=pool[key]=make();poolN++;}return c;}
function moving(st){return st.some(function(s){return /^(iron|dead|secret|burning|wet|angry|hungry|asleep|sharp)$/.test(s);});}
function pic(name,f,n,st,o,z){
  var b=book(name);if(!b)return null;if(o.flip&&/^(NAME|GRAVE)$/.test(name)){var c={};for(var i in o)c[i]=o[i];c.flip=false;o=c;}f=((f|0)%b.fr.length+b.fr.length)%b.fr.length;
  var k=o.k===undefined?"":Math.round(o.k*16)/16;if(!moving(st))n=0;
  return keep([name,f,n,st.join("+"),k,o.bites||"",z,o.flip?1:0,o.halo?1:0].join("|"),function(){return paint(treat(b.fr[f].slice(),W,H,st,n,o,name),W,H,z,o.flip);});
}
var api={
  names:Object.keys(DATA),CELL:{w:W,h:H,x:FX,y:FY+1},
  still:!!(root.matchMedia&&matchMedia("(prefers-reduced-motion:reduce)").matches),
  has:function(n){return !!DATA[n];},
  frames:function(n){return DATA[n]?DATA[n][2]:0;},
  size:function(n){var b=book(n);return b?{w:b.box[2]-b.box[0]+1,h:FY-b.box[1]+1,up:DATA[n][1]}:{w:0,h:0,up:0};},
  palette:palette,
  canvas:function(name,o){o=o||{};return pic(name,o.frame||0,(o.step||0)%LOOP,list(o.state),o,o.scale||1);},
  draw:function(ctx,name,x,y,o){
    o=o||{};var b=book(name);if(!b)return false;
    var st=list(o.state),z=o.scale||2;if(st.indexOf("enormous")>=0)z+=Math.ceil(z/2);var t=(o.t===undefined?performance.now():o.t)+(o.phase||0),n=api.still?0:Math.floor(t/110)%LOOP;if(n<0)n+=LOOP;
    var stop=st.indexOf("dead")>=0||st.indexOf("paper")>=0||st.indexOf("fallen")>=0||st.indexOf("asleep")>=0,f=o.frame!==undefined?o.frame:api.still||stop?0:frameAt(b,t);
    var c=pic(name,f,n,st,o,z),dx=st.indexOf("angry")>=0&&!api.still?[0,1,0,-1][n&3]*z:0;
    x=Math.round(x);y=Math.round(y);
    if(o.shadow){if(!pal)palette();ctx.fillStyle=pal[0];var r=Math.round((b.box[2]-b.box[0])*.5)+2;for(var j=-3;j<=3;j++){var l=Math.round(r*Math.sqrt(1-j*j/12));for(var i=-l;i<=l;i++)if((i+j)&1||Math.abs(j)<2&&Math.abs(i)<l-3)ctx.fillRect(x+i*z,y+j*z-z,z,z);}}
    var sm=ctx.imageSmoothingEnabled;ctx.imageSmoothingEnabled=false;ctx.drawImage(c,x-FX*z+dx,y-(FY+1)*z);ctx.imageSmoothingEnabled=sm;return true;
  },
  icon:function(name,o){
    o=o||{};var d=DATA[name];if(!d)return null;var b=book(name),z=o.scale||1,st=list(o.state);if(!b.ic)b.ic=unpack(d[4],NI,1)[0];
    return keep(["i",name,z,st.join("+")].join("|"),function(){return paint(treat(b.ic.slice(),NI,NI,st,0,{}),NI,NI,z,o.flip);});
  },
  glyphs:Object.keys(GLYPHS),
  glyph:function(name,o){
    o=o||{};name=String(name).toLowerCase();if(!GLYPHS[name])name=GALIAS[name];var g=GLYPHS[name];if(!g)return null;var z=o.scale||1,t=o.tone===undefined?3:o.tone,e=o.edge!==undefined,p=e?1:0,n=13+2*p;
    return keep(["g",name,z,t,o.back,o.edge].join("|"),function(){var a=new Uint8Array(n*n).fill(4);
      g.split("|").forEach(function(r,j){for(var i=0;i<13;i++)if(r[i]==="x")a[(j+p)*n+i+p]=t;else if(r[i]==="o")a[(j+p)*n+i+p]=o.back!==undefined?o.back:t>1?t-2:t+2;});
      if(e)a=edge(a,n,n,o.edge);if(o.back!==undefined)for(var i=0;i<a.length;i++)if(a[i]===4)a[i]=o.back;return paint(a,n,n,z);});
  }
};
root.Things=api;
})(typeof window!=="undefined"?window:globalThis);
