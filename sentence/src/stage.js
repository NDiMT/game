/* STAGE: raymarched signed-distance scenes, lit, then ordered-dithered to four tones.
   One pass, one low-resolution canvas; CSS blows the pixels up.
   Creatures register in STAGE_CREATURES, rooms in STAGE_ROOMS (GLSL source strings). */
(function(root){
"use strict";
root.STAGE_CREATURES=root.STAGE_CREATURES||{};
root.STAGE_ROOMS=root.STAGE_ROOMS||{};

var VERT="attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}";

/* ---------- shared GLSL: everything creatures and rooms may call ---------- */
var LIB=[
"precision highp float;",
"uniform vec2 uRes;uniform float uTime,uHit,uAtk,uDie,uIn,uSpeak,uGrow,uSeed,uFlick;",
"uniform vec3 uCam;uniform vec4 uFrame;uniform vec3 uP0,uP1,uP2,uP3;uniform float uSolo;",
"#define PI 3.14159265",
"mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}",
"float h11(float n){return fract(sin(n*127.1)*43758.5453);}",
"float h21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}",
"float h31(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}",
"float vnoise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);",
" return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),",
" mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}",
"float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}",
"float smax(float a,float b,float k){return -smin(-a,-b,k);}",
"float sdSphere(vec3 p,float r){return length(p)-r;}",
"float sdEll(vec3 p,vec3 r){float k0=length(p/r),k1=length(p/(r*r));return k0*(k0-1.)/max(k1,1e-4);}",
"float sdBox(vec3 p,vec3 b){vec3 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.);}",
"float sdRBox(vec3 p,vec3 b,float r){return sdBox(p,b-r)-r;}",
/* a row of human teeth along a shallow arc: w = pitch, n = teeth on each side of the middle, l = half their length */
"float skTeeth(vec3 q,float w,float n,float l){q.z+=q.x*q.x*.8;float i=clamp(floor(q.x/w)+.5,.5-n,n-.5);q.x-=i*w;l*=1.06-.09*abs(i);vec3 a=abs(q)-vec3(w*.5-.007,l,.07)+w*.26;return length(max(a,0.))+min(max(a.x,max(a.y,a.z)),0.)-w*.26;}",
"float sdCaps(vec3 p,vec3 a,vec3 b,float r){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*h)-r;}",
"float sdCone(vec3 p,vec3 a,vec3 b,float ra,float rb){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return (length(pa-ba*h)-mix(ra,rb,h))*.85;}",
"float sdCyl(vec3 p,float r,float h){vec2 d=vec2(length(p.xz)-r,abs(p.y)-h);return min(max(d.x,d.y),0.)+length(max(d,0.));}",
"float sdTorus(vec3 p,float R,float r){return length(vec2(length(p.xz)-R,p.y))-r;}",
"vec2 U(vec2 a,vec2 b){return a.x<b.x?a:b;}",
"#define M_DARK 0.",   /* cloth, stone in shadow */
"#define M_MID 1.",    /* flesh, stone */
"#define M_LIGHT 2.",  /* bone, paper */
"#define M_GLOW 3.",   /* unlit white: eyes, flame */
"#define M_VOID 4.",   /* unlit black: pupils, open mouths */
"#define M_WET 5.",    /* mid tone with a hard highlight */
"#define M_METAL 6.",  /* dark with a hard highlight */
/* the built-in is undefined when its edges are reversed, and half the art reverses them */
"float sst(float a,float b,float x){x=clamp((x-a)/(b-a),0.,1.);return x*x*(3.-2.*x);}",
"#define smoothstep sst"
].join("\n")+"\n";

var MAIN=[
"vec2 mapC(vec3 p){",
" vec3 q=p;q.y/=mix(.02,1.,uIn);",
" float b=length(q-vec3(0.,1.15,0.))-1.9;",
" if(b>.35)return vec2(b,1.);",
" q.x+=sin(uTime*70.)*.07*uHit;q.z+=.28*uHit-.75*uAtk;q.y+=-.0*uAtk;",
" vec2 r=creature(q);",
" if(uDie>0.)r.x=max(r.x,(vnoise(q*5.)-1.05+uDie*1.15)*.35);",
" r.x*=mix(.35,1.,uIn);return r;}",
"vec2 map(vec3 p){vec2 c=mapC(p);if(uSolo>.5)return c;return U(c,room(p));}",
"vec3 nrm(vec3 p){vec2 e=vec2(.004,-.004);return normalize(e.xyy*map(p+e.xyy).x+e.yyx*map(p+e.yyx).x+e.yxy*map(p+e.yxy).x+e.xxx*map(p+e.xxx).x);}",
"float shadow(vec3 ro,vec3 rd,float mx){float r=1.,t=.06;for(int i=0;i<18;i++){float h=mapC(ro+rd*t).x;r=min(r,9.*h/t);t+=clamp(h,.05,.45);if(r<.02||t>mx)break;}return clamp(r,0.,1.);}",
"float ao(vec3 p,vec3 n){float o=0.,s=1.;for(int i=1;i<5;i++){float h=.09*float(i);o+=(h-map(p+n*h).x)*s;s*=.7;}return clamp(1.-1.9*o,0.,1.);}",
"float bayer(vec2 p){p=floor(mod(p,8.));float v=0.,s=32.;for(int i=0;i<3;i++){vec2 b=mod(p,2.);v+=s*(b.x==b.y?(b.x>.5?.25:0.):(b.x>.5?.5:.75))*2.;p=floor(p/2.);s*=.25;}return (v+.5)/64.;}",
"void main(){",
" vec2 px=floor(gl_FragCoord.xy);",
/* uFrame: x = height of visible world at the creature, y = world y at the bottom edge, z = extra x offset */
" float wpp=uFrame.x/uRes.y;",
" vec2 w=vec2((px.x+.5-uRes.x*.5)*wpp+uFrame.z,(px.y+.5)*wpp+uFrame.y);",
" vec3 ro=uCam;vec3 rd=normalize(vec3(w,0.)-ro);",
" float t=length(ro)*.0+1.2,tm=uSolo>.5?9.:20.;vec2 h=vec2(1.);float edge=9.;bool hit=false;",
" for(int i=0;i<84;i++){vec3 p=ro+rd*t;vec2 c=mapC(p);h=uSolo>.5?c:U(c,room(p));if(h.x<.0016*t){hit=true;break;}",
"  edge=min(edge,c.x/(t*wpp*.22));t+=h.x*.86;if(t>tm)break;}",
" float v=0.,a=1.;",
" if(hit){vec3 p=ro+rd*t;vec3 n=nrm(p);float m=h.y;",
"  bool isC=mapC(p).x<h.x+.002;",
"  vec3 kp=vec3(-3.,4.2,4.2);vec3 L=kp-p;float ld=length(L);L/=ld;",
"  float sh=shadow(p+n*.02,L,ld);",
"  float dif=max(dot(n,L),0.)*sh;",
"  float o=ao(p,n);",
"  vec3 L2=normalize(vec3(3.2,1.6,-1.5));float rim=pow(max(1.+dot(rd,n),0.),2.6)*max(dot(n,L2)*.6+.5,0.);",
"  float fill=.5+.5*n.y;",
"  float al=m<.5?.26:m<1.5?.56:m<2.5?1.:m<4.5?0.:m<5.5?.5:.24;",
"  float fall=isC?1.:1./(1.+.035*ld*ld);",
"  v=al*(dif*1.12*fall*(.93+.07*uFlick)+.17*fill*o+.06*o);",
"  if(isC)v+=rim*.55*o;",
"  if(m>4.5||(m>1.5&&m<2.5)){float sp=pow(max(dot(reflect(rd,n),L),0.),m>4.5?22.:36.);v+=sp*sh*(m>4.5?1.1:.25);}",
"  if(!isC)v+=roomLight(p,n)*(al+.1)*o;",
"  if(m>2.5&&m<3.5)v=1.25;if(m>3.5&&m<4.5)v=isC?.0:0.;",
"  if(isC)v=mix(v,1.25,uHit*.55);",
"  else v*=exp(-max(t-7.,0.)*.11);",
" }else{a=1.-uSolo;v=0.;}",
" if(edge<1.15&&!(hit&&mapC(ro+rd*t).x<.02)){v=0.;a=1.;}",
" v+=uSolo>.5?0.:air(w/uFrame.x,ro+rd*min(t,tm));",
" v=pow(clamp(v,0.,1.2),.82);",
" float k=floor(clamp(v*3.+bayer(px)-.5+.0,0.,3.)+.5);",
" vec3 col=k<.5?uP0:k<1.5?uP1:k<2.5?uP2:uP3;",
" gl_FragColor=vec4(col*a,a);}"
].join("\n");

var EMPTY_ROOM="vec2 room(vec3 p){return vec2(p.y+.0,1.);}\nfloat roomLight(vec3 p,vec3 n){return 0.;}\nfloat air(vec2 uv,vec3 p){return 0.;}\n";
var NO_CREATURE="vec2 creature(vec3 p){return vec2(9.,1.);}\n";
var UNI=["uRes","uTime","uHit","uAtk","uDie","uIn","uSpeak","uGrow","uSeed","uFlick","uCam","uFrame","uP0","uP1","uP2","uP3","uSolo"];
function rgb(h){h=h.replace("#","");return [0,2,4].map(function(i){return parseInt(h.substr(i,2),16)/255;});}

function Renderer(canvas,two){
  var at={alpha:true,premultipliedAlpha:true,antialias:false,depth:false,stencil:false,preserveDrawingBuffer:true,powerPreference:"high-performance"},gl=two&&canvas.getContext("webgl2",at)||canvas.getContext("webgl",at);
  if(!gl)return null;
  var par,cache={},buf,gen=0,warm=[],wt=0;
  function setup(){gen++;par=gl.getExtension("KHR_parallel_shader_compile");cache={};warm=[];buf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,buf);
    gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);}
  setup();
  canvas.addEventListener("webglcontextlost",function(e){e.preventDefault();});
  canvas.addEventListener("webglcontextrestored",setup);
  function sh(t,s){var o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);return o;}
  function program(room,cre){
    if(gl.isContextLost())return {ok:null,gen:-1};
    var key=room+"|"+cre,e=cache[key];
    if(e)return e;
    var src=LIB+(STAGE_CREATURES[cre]||NO_CREATURE)+"\n"+(STAGE_ROOMS[room]||EMPTY_ROOM)+"\n"+MAIN;
    var vs=sh(gl.VERTEX_SHADER,VERT),fs=sh(gl.FRAGMENT_SHADER,src),p=gl.createProgram();
    gl.attachShader(p,vs);gl.attachShader(p,fs);gl.bindAttribLocation(p,0,"a");gl.linkProgram(p);
    return cache[key]={p:p,fs:fs,vs:vs,u:null,ok:null,gen:gen};
  }
  function ready(e){
    if(gl.isContextLost()||e.gen!==gen)return false;
    if(e.ok!==null)return true;
    if(par&&!gl.getProgramParameter(e.p,par.COMPLETION_STATUS_KHR))return false;
    e.ok=!!gl.getProgramParameter(e.p,gl.LINK_STATUS);
    if(!e.ok)console.error("STAGE shader: "+(gl.getShaderInfoLog(e.fs)||gl.getProgramInfoLog(e.p)));
    e.u={};if(e.ok)UNI.forEach(function(n){e.u[n]=gl.getUniformLocation(e.p,n);});
    return true;
  }
  function draw(e,s){
    if(!e.ok||e.gen!==gen||gl.isContextLost())return;
    var u=e.u,W=canvas.width,H=canvas.height;
    gl.viewport(0,0,W,H);gl.useProgram(e.p);gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,2,gl.FLOAT,false,0,0);
    gl.uniform2f(u.uRes,W,H);
    ["uTime","uHit","uAtk","uDie","uIn","uSpeak","uGrow","uSeed","uFlick","uSolo"].forEach(function(n){gl.uniform1f(u[n],s[n]||0);});
    gl.uniform3fv(u.uCam,s.uCam);gl.uniform4fv(u.uFrame,s.uFrame);
    for(var i=0;i<4;i++)gl.uniform3fv(u["uP"+i],s.pal[i]);
    gl.drawArrays(gl.TRIANGLES,0,3);
  }
  /* linking is not enough: drivers build the real pipeline at the first draw. Do that on one hidden pixel, ahead of need */
  function heat(){wt=0;var e=warm[0];if(!e)return;if(!ready(e)){wt=setTimeout(heat,60);return;}warm.shift();
    if(e.ok&&!e.hot){e.hot=true;gl.enable(gl.SCISSOR_TEST);gl.scissor(0,0,1,1);
      draw(e,{uIn:1,uCam:[0,1.75,6.6],uFrame:[3,-.4,0,0],pal:[[0,0,0],[0,0,0],[0,0,0],[0,0,0]]});gl.disable(gl.SCISSOR_TEST);gl.flush();}
    if(warm.length)wt=setTimeout(heat,60);}
  return {program:program,ready:ready,draw:draw,gl:gl,gen:function(){return gen;},heat:function(e){if(e.gen===gen&&!e.hot){warm.push(e);if(!wt)wt=setTimeout(heat,60);}}};
}

/* ---------- the live stage ---------- */
var LV=[[1,33],[1,50],[2,33],[2,66]];   /* art pixel multiplier, ms per frame */
function create(canvas,opt){
  opt=opt||{};
  var R=Renderer(canvas),pal=(opt.palette||["#0b0a10","#2b2838","#8d8699","#ece5d5"]).map(rgb);
  var st={room:opt.room||"",cre:"",prog:null,next:null,px:opt.pixel||2,t0:performance.now(),run:true,
    raf:0,q:opt.q||0,ds:[],skip:0,hgt:0,hit:0,atk:0,die:0,dying:false,inn:0,speak:0,speakTo:0,grow:0,seed:0,last:0,drawn:0,frame:opt.frame||null,shake:0};
  var still=root.matchMedia&&matchMedia("(prefers-reduced-motion:reduce)").matches;
  function size(){
    var b=canvas.parentNode,cw=b.clientWidth,ch=st.hgt||b.clientHeight;if(!cw||!ch)return;
    var a=st.px*LV[st.q][0],w=Math.max(8,Math.ceil(cw/a)),h=Math.max(8,Math.ceil(ch/a));canvas._px=a;
    if(canvas.width!==w||canvas.height!==h){canvas.width=w;canvas.height=h;canvas.style.width=w*a+"px";canvas.style.height=h*a+"px";}
  }
  /* world window: the creature box (2.6 wide, 2.5 tall) always fits, feet sit a little above the bottom edge */
  function frameOf(){
    if(st.frame)return st.frame(canvas.width,canvas.height);
    var asp=canvas.width/canvas.height,h=Math.max(3.05,2.75/asp);return [h,-.42,0,0];
  }
  function state(now){
    var t=(now-st.t0)/1000,f=frameOf();
    return {uTime:still?1.3:t,uHit:st.hit,uAtk:st.atk,uDie:st.die,uIn:st.inn,uSpeak:st.speak,uGrow:st.grow,uSeed:st.seed,
      uFlick:still?0:Math.sin(t*11)*.5+Math.sin(t*23.7)*.5,uSolo:0,uCam:[still?0:Math.sin(t*.35)*.16+st.shake*Math.sin(t*90)*.08,1.75,6.6],
      uFrame:f,pal:pal};
  }
  /* the GPU is only visible through the clock: if frames keep arriving late, spend less */
  function judge(gap){
    if(st.skip>0){st.skip--;return;}if(gap>400)return;
    st.ds.push(gap);if(st.ds.length<14)return;
    var m=st.ds.sort(function(a,b){return a-b;})[7];st.ds=[];
    if(m>LV[st.q][1]*1.45&&st.q<LV.length-1){st.q+=m>LV[st.q][1]*3&&st.q<2?2:1;st.skip=6;if(opt.onq)opt.onq(st.q);}
  }
  function tick(now){
    st.raf=0;if(!st.run)return;st.raf=requestAnimationFrame(tick);
    if(document.hidden){st.skip=6;return;}
    if(now-st.last<LV[st.q][1]-3)return;
    judge(now-st.last);
    var dt=Math.min(.1,(now-st.last)/1000);st.last=now;
    st.hit=Math.max(0,st.hit-dt*4);st.atk=Math.max(0,st.atk-dt*3.2);st.shake=Math.max(0,st.shake-dt*4);
    st.speak+=((st.speakTo>now?(.5+.5*Math.sin(now/60)):0)-st.speak)*Math.min(1,dt*18);
    if(st.dying)st.die=Math.min(1,st.die+dt*1.15);
    if(!R)return;
    if(st.gen!==R.gen()&&!R.gl.isContextLost()){st.gen=R.gen();st.prog=null;if(st.set)st.next=R.program(st.room,st.cre);}
    if(st.next){if(R.ready(st.next)){st.prog=st.next;st.next=null;st.skip=8;st.ds=[];st.inn=0;st.die=0;st.dying=false;}else return;}
    if(!st.prog)return;size();
    st.inn=Math.min(1,st.inn+dt*2.6);
    if(still&&st.inn===1&&!st.hit&&!st.atk&&!st.dying&&st.speak<.01&&now-st.drawn<250)return;
    st.drawn=now;R.draw(st.prog,state(now));if(gone&&!R.gl.isContextLost()){gone=false;canvas.style.visibility="";}
  }
  /* a canvas without its context can turn white: leave the dark room until there is a picture again */
  var gone=false;canvas.addEventListener("webglcontextlost",function(){gone=true;canvas.style.visibility="hidden";});
  st.raf=requestAnimationFrame(tick);
  if(R)st.gen=R.gen();
  return {
    quality:function(){return st.q;},height:function(h){st.hgt=h;},
    ok:!!R,
    /* set(room, creature, {grow:0..1, seed}) — creature "" for an empty room */
    set:function(room,cre,o){o=o||{};st.room=room;st.cre=cre||"";st.set=true;st.grow=o.grow||0;st.seed=o.seed||0;if(R)st.next=R.program(room,st.cre);},
    preload:function(room,cre){if(R)R.heat(R.program(room,cre||""));},
    hit:function(k){st.hit=Math.min(1,k===undefined?1:k);st.shake=st.hit;},
    attack:function(){st.atk=1;},
    speak:function(ms){st.speakTo=performance.now()+(ms||600);},
    die:function(){st.dying=true;},
    shake:function(k){st.shake=k||1;},
    palette:function(p){pal=p.map(rgb);},
    frame:function(fn){st.frame=fn;},
    pixel:function(n){st.px=n;},
    pause:function(){st.run=false;},
    resume:function(){if(!st.run){st.run=true;st.skip=6;if(!st.raf)st.raf=requestAnimationFrame(tick);}}
  };
}

/* ---------- portraits: one still creature on transparent ground, as a canvas ---------- */
var shotCanvas=null,shotR=null,queue=[],busy=false;
function pump(){
  if(busy||!queue.length)return;busy=true;var q=queue.shift();
  if(!shotR){shotCanvas=document.createElement("canvas");shotR=Renderer(shotCanvas,1);}
  if(!shotR){busy=false;q.done(null);return pump();}
  var e=shotR.program(q.o.room||"",q.cre),tries=0;
  (function wait(){
    if(!shotR.ready(e)&&tries++<600)return setTimeout(wait,16);
    shotCanvas.width=q.w;shotCanvas.height=q.h;
    shotR.draw(e,{uTime:q.o.time===undefined?1.3:q.o.time,uIn:1,uSolo:q.o.room?0:1,uSpeak:q.o.speak||0,uGrow:q.o.grow||0,uSeed:q.o.seed||0,
      uCam:[0,1.75,6.6],uFrame:q.o.frame||[2.7,-.15,0,0],pal:(q.o.palette||["#0b0a10","#2b2838","#8d8699","#ece5d5"]).map(rgb)});
    var g=shotR.gl,f=g.fenceSync?g.fenceSync(g.SYNC_GPU_COMMANDS_COMPLETE,0):null,n=0;g.flush();
    (function copy(){
      if(f&&g.getSyncParameter(f,g.SYNC_STATUS)!==g.SIGNALED&&n++<400&&!g.isContextLost())return setTimeout(copy,16);
      if(f)g.deleteSync(f);
      var c=document.createElement("canvas");c.width=q.w;c.height=q.h;c.getContext("2d").drawImage(shotCanvas,0,0);
      busy=false;q.done(c);setTimeout(pump,0);
    })();
  })();
}
/* portrait(creature,w,h,{palette,frame:[worldHeight,bottomY,xOffset,0],time,grow,room}) -> Promise<canvas|null> */
function portrait(cre,w,h,o){return new Promise(function(r){queue.push({cre:cre,w:w,h:h,o:o||{},done:r});pump();});}

root.Stage={create:create,portrait:portrait};
})(typeof window!=="undefined"?window:globalThis);
