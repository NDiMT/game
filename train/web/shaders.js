/* The game's programs for the graphics chip, begun while the game is still on its way.
   A phone's driver needs half a second and more for each of the engine's programs, and the engine asks for each at once and waits. So this file takes the engine's own picture (the same canvas), gives the driver every program the game is known to need (glsl.json, written down by tools/shaders.mjs from real runs) without waiting for any, and when the engine later brings the same text it gets the finished program in its place. glsl.json holds a shortened text (what the preprocessor leaves, without functions nobody calls) under the number (hash) of the engine's own. What is not known goes the usual way and is remembered on the machine for the next visit.
   window.__glsl:  parallel    the driver can work beside the game (else each program stops the page while it is made: one by one while the engine is on its way, afterwards when something is drawn with it)
     total  left(k)  ready(k)  known(k)       k = nothing: all; "@0" the title, "@1" the class page and the first room, "@2" the rest; "beasts/flesh" one shader of dark/ (all that is known of it), "beasts/flesh|one" drawn alone, "beasts/flesh|many" as a MultiMesh. What is unknown counts as ready (the engine makes it).
     want(k)     k is needed next        hold  true: begin nothing new        told()  what happened, for tools */
window.__glsl=(function(){
  "use strict";
  var LINK=0x8B82,COMPILE=0x8B81,DONE=0x91B1,VERT=0x8B31,FRAG=0x8B30;
  var G={total:0,parallel:false,hold:false,failed:0},gl=null,o={},list=[],by=new Map(),names=new Map(),flying=[],keep=null,learnt=[],begun=false,build="";
  var T={asked:0,served:0,waited:0,late:0,unknown:[],names:[],ms:0,skipped:0},src=new WeakMap(),prog=new WeakMap(),asked=[];
  /* The one line that differs from machine to machine: how many lamps the engine's flat pictures may have hangs on the size of a block. It does not count in the number; the text gets this machine's. */
  var MANY=/#define MAX_LIGHTS (\d+)/,many=0;
  function plain(t){return MANY.test(t.slice(0,4000))?t.replace(MANY,"#define MAX_LIGHTS 0"):t;}
  /* 53 bits out of a text, four letters at a time: the engine brings 140 KB for each of some 270 programs */
  var letters=new TextEncoder(),room=new Uint8Array(1<<19);
  function hash(a,b,c){var x=0xdeadbeef,y=0x41c6ce57;[plain(a),plain(b),c].forEach(function(s){if(s.length*3+8>room.length)room=new Uint8Array(s.length*3+8);
      var n=letters.encodeInto(s,room).written,i,w,q;while(n&3)room[n++]=0;w=new Uint32Array(room.buffer,0,n>>2);for(i=0,n=w.length;i<n;i++){q=w[i];x=Math.imul(x^q,2654435761);x^=x>>>15;y=Math.imul(y^q,1597334677);y^=y>>>13;}x=Math.imul(x^n,2246822507);y=Math.imul(y^n,3266489909);});
    x=Math.imul(x^(x>>>16),2246822507)^Math.imul(y^(y>>>13),3266489909);y=Math.imul(y^(y>>>16),2246822507)^Math.imul(x^(x>>>13),3266489909);return 4294967296*(2097151&y)+(x>>>0);}
  G.hash=hash;
  /* ---- the driver's side: begin, look after, finish */
  function begin(e){                                                       // hands one program to the driver, asks nothing
    var s=e.text();if(!e.full)s=s.map(function(t){return t.replace(MANY,"#define MAX_LIGHTS "+many);});var v=o.createShader.call(gl,VERT),f=o.createShader.call(gl,FRAG),p=o.createProgram.call(gl);if(!p||!v||!f){e.state=4;return;}
    o.shaderSource.call(gl,v,s[0]);o.compileShader.call(gl,v);o.shaderSource.call(gl,f,s[1]);o.compileShader.call(gl,f);o.attachShader.call(gl,p,v);o.attachShader.call(gl,p,f);if(e.tf)o.transformFeedbackVaryings.call(gl,p,e.tf[1],e.tf[0]);
    o.linkProgram.call(gl,p);e.t=performance.now();e.p=p;e.v=v;e.f=f;e.state=1;}                       // 0 waiting its turn, 1 with the driver, 2 ready, 3 the engine has it, 4 does not work here
  function end(e){if(e.state!==1)return;var ok=o.getProgramParameter.call(gl,e.p,LINK);if(e.v){o.deleteShader.call(gl,e.v);o.deleteShader.call(gl,e.f);e.v=e.f=null;}if(ok)e.state=2;else{e.state=4;G.failed++;if(!gl.isContextLost())console.warn("GLSL "+e.n+" does not work here: "+o.getProgramInfoLog.call(gl,e.p));o.deleteProgram.call(gl,e.p);e.p=null;}}
  function look(){flying=flying.filter(function(e){if(e.state!==1)return false;if(!done(e))return true;end(e);return false;});}
  var clock=0;function pumping(ms){clearTimeout(clock);clock=setTimeout(pump,ms);}
  function pump(){
    if(!gl)return;if(gl.isContextLost()){gl=null;return;}
    var next=function(){for(var i=0;i<list.length;i++)if(list[i].state===0)return list[i];return null;},e;
    if(G.parallel){look();var most=begun?4:8;var some=false;while(!G.hold&&flying.length<most&&(e=next())){begin(e);some=true;if(e.state===1)flying.push(e);}if(some)o.flush.call(gl);
      if(flying.length||next()&&G.hold)pumping(flying.length?16:80);}
    else{                                                                  // one at a time, each stops the page: only while the engine is still on its way, then picture.gd leads
      if(flying.length)end(flying.pop());else if(!begun&&!G.hold&&(e=next())){begin(e);if(e.state===1)flying.push(e);}
      if(!begun&&next()||flying.length)pumping(4);}
  }
  /* ---- the engine's side: its calls are answered at once. A program is made in earnest only when something is drawn with it (the engine makes four of every shader it never draws). Until it is ready what was said to it (uniforms, blocks) is written down and said again to the finished one.
     What of the world is drawn meanwhile is left out of the picture (parallel) instead of stopping it. The engine's own programs and the lamps' shadows, drawn once, are waited for. */
  var cur=null;                                                            // q: {s: shaders, tf, e: its entry, real: finished program, on: finished, u: uniforms said, b: blocks said, d: what its text declares, soft: may be left out}
  function ours(p){var q=prog.get(p);if(!q){q={s:[],tf:null,e:null,real:null,on:false,dead:false,u:new Map(),b:new Map(),d:null,soft:false};prog.set(p,q);}return q;}
  function says(t){                                                        // names, lengths and blocks a pair of texts declares; more than the driver keeps does no harm
    var a=t[0]+"\n"+t[1],r={u:[],b:[]},had={},m,x=/^[ \t]*(?:layout\s*\([^)]*\)\s*)?uniform\s+(?:(?:highp|mediump|lowp)\s+)?(\w+)\s*(?:\[\s*(\w+)\s*\])?\s*(\w+)?\s*(?:\[\s*(\w+)\s*\])?\s*([;{])/gm;
    while((m=x.exec(a))){if(m[5]==="{"){if(!had[m[1]]){had[m[1]]=1;r.b.push(m[1]);}continue;}if(!m[3]||had[m[3]])continue;had[m[3]]=1;var n=m[2]||m[4],k=1;if(n){k=parseInt(n,10);if(!k){var z=a.match(RegExp("#define\\s+"+n+"\\s+(\\d+)"));k=z?+z[1]:64;}}r.u.push({name:m[3]+(n?"[0]":""),size:k,type:0x1406});}
    return r;}
  function tell(q){if(!q.d){if(q.e.d)q.d=q.e.d;else q.d=q.e.d=says(q.e.text());}return q.d;}
  function live(q){                                                        // the finished one takes its place and hears all that was said
    var e=q.e,p=e.p;e.state=3;q.real=p;q.on=true;o.useProgram.call(gl,p);
    q.b.forEach(function(n,k){var i=o.getUniformBlockIndex.call(gl,p,k);if(i!==4294967295)o.uniformBlockBinding.call(gl,p,i,n);});
    q.u.forEach(function(a,k){var l=o.getUniformLocation.call(gl,p,k);if(l)a[0].apply(gl,[l].concat(a[1]));});q.u.clear();if(cur!==q)o.useProgram.call(gl,cur&&cur.on?cur.real:null);T.served++;}
  function done(e){return G.parallel&&(!!o.getProgramParameter.call(gl,e.p,DONE)||performance.now()-e.t>45000);}      // a driver that never says so is asked in earnest at last
  function get(q,now){                                                     // is it ready to draw with? now: wait for it
    if(q.on)return true;var e=q.e;if(q.dead||!e||!gl)return false;
    if(e.state===0){T.late++;if(T.names.length<40)T.names.push(e.n||e.h);begin(e);if(e.state===1&&!now){flying.push(e);if(list.indexOf(e)<0)loose.push(e);pumping(16);}}
    if(e.state===1){if(!now&&!done(e))return false;if(now&&!done(e)){T.waited++;var t=performance.now();end(e);T.ms+=performance.now()-t;}else end(e);}
    if(e.state===2){live(q);return true;}
    if(e.state===4&&q.full&&!e.full){q.e={h:e.h,n:e.n,g:e.g,tf:q.tf,state:0,text:q.full,full:true,d:null};return get(q,now);}                  // the shortened text does not work here: the engine's own
    q.dead=true;return false;}
  function wrap(g){
    Object.getOwnPropertyNames(WebGL2RenderingContext.prototype).forEach(function(k){var d=Object.getOwnPropertyDescriptor(WebGL2RenderingContext.prototype,k);if(d&&typeof d.value==="function")o[k]=d.value;});
    var W={
      shaderSource:function(s,t){src.set(s,t);},compileShader:function(){},getShaderSource:function(s){return src.get(s)||"";},
      getShaderParameter:function(s,k){return k===COMPILE?true:o.getShaderParameter.call(g,s,k);},getShaderInfoLog:function(){return "";},
      attachShader:function(p,s){ours(p).s.push(s);},detachShader:function(){},transformFeedbackVaryings:function(p,v,m){ours(p).tf=[m,v.slice()];},
      linkProgram:function(p){
        var q=ours(p),x=src.get(q.s[0])||"",y=src.get(q.s[1])||"",a=x.indexOf("gl_Position")>=0||y.indexOf("gl_Position")<0?x:y,b=a===x?y:x;begun=true;T.asked++;
        var h=hash(a,b,q.tf?q.tf.join():""),l=by.get(h),e=null,z=MANY.exec(b.slice(0,4000));if(z&&+z[1]!==many)l=null;q.h=h;q.full=function(){return [a,b];};q.soft=!q.tf&&/#define (BASE_PASS|MODE_RENDER_DEPTH)/.test(b);
        if(l)for(var i=0;i<l.length;i++)if(!l[i].mine&&l[i].state!==4&&(!e||l[i].state>e.state))e=l[i];
        if(!e)e={h:h,n:l?l[0].n:"",g:2,tf:q.tf,state:0,text:q.full,full:true,strange:!l};
        if(e.n==="shadow")q.soft=false;e.mine=true;q.e=e;if(e.state===2||e.state===1&&done(e)){end(e);if(e.state===2)live(q);}},
      useProgram:function(p){var q=p?ours(p):null;cur=q;if(!q)o.useProgram.call(g,p);else if(q.on)o.useProgram.call(g,q.real);else if(q.tf)get(q,true);},
      deleteProgram:function(p){var q=p&&prog.get(p);if(q){if(cur===q)cur=null;if(q.real)o.deleteProgram.call(g,q.real);if(q.e){q.e.mine=false;if(q.real){q.e.p=null;q.e.state=list.indexOf(q.e)<0?5:0;if(q.e.state===0&&G.parallel)pumping(500);}}q.real=null;q.on=false;q.dead=true;prog.delete(p);}o.deleteProgram.call(g,p);},
      getProgramParameter:function(p,k){var q=ours(p);if(q.on)return o.getProgramParameter.call(g,q.real,k);if(k===LINK||k===DONE)return !q.dead;if(k===0x8B86)return tell(q).u.length;if(k===0x8A36)return tell(q).b.length;return get(q,true)?o.getProgramParameter.call(g,q.real,k):null;},
      getProgramInfoLog:function(p){var q=ours(p);return q.on?o.getProgramInfoLog.call(g,q.real):"";},
      getActiveUniform:function(p,i){var q=ours(p);return q.on?o.getActiveUniform.call(g,q.real,i):tell(q).u[i]||null;},
      getUniformLocation:function(p,n){var q=ours(p);if(q.on)return o.getUniformLocation.call(g,q.real,n);var b=n.replace(/\[\d+\]$/,"");return tell(q).u.some(function(u){return u.name===b||u.name===b+"[0]";})?{q:q,n:n,r:undefined}:null;},
      getUniformBlockIndex:function(p,n){var q=ours(p);if(q.on)return o.getUniformBlockIndex.call(g,q.real,n);var i=tell(q).b.indexOf(n);return i<0?4294967295:i;},
      uniformBlockBinding:function(p,i,n){var q=ours(p);if(q.on)o.uniformBlockBinding.call(g,q.real,i,n);else if(tell(q).b[i])q.b.set(q.d.b[i],n);}};
    ["getActiveUniforms","getActiveUniformBlockName","getActiveUniformBlockParameter","getUniformIndices","getActiveAttrib","getAttribLocation","getFragDataLocation","getTransformFeedbackVarying","validateProgram"].forEach(function(k){
      var f=o[k];if(f)W[k]=function(p){var q=ours(p);if(!get(q,true))return null;arguments[0]=q.real;return f.apply(g,arguments);};});
    Object.keys(o).forEach(function(k){if(!/^uniform(\d|Matrix)/.test(k))return;var f=o[k],mat=/Matrix/.test(k);
      W[k]=function(l,a,b,c,d){
        if(!l)return;if(l.q===undefined)return f.call(g,l,a,b,c,d);var q=l.q;
        if(q.on){if(l.r===undefined)l.r=o.getUniformLocation.call(g,q.real,l.n);if(l.r)f.call(g,l.r,a,b,c,d);return;}
        var v=mat?b:a,from=mat?c:b,n=mat?d:c;if(ArrayBuffer.isView(v)||Array.isArray(v)){from=from||0;v=v.slice(from,n?from+n:undefined);q.u.set(l.n,[f,mat?[a,v]:[v]]);}else q.u.set(l.n,[f,[a,b,c,d]]);};});
    ["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced","drawRangeElements"].forEach(function(k){var f=o[k];W[k]=function(a,b,c,d,e,h){if(cur!==null&&!cur.on&&!get(cur,!cur.soft||!G.parallel)){T.skipped++;return;}
        if(!count.has(cur)&&cur){count.add(cur);first(cur);}return k==="drawArrays"?f.call(g,a,b,c):k==="drawElements"||k==="drawArraysInstanced"?f.call(g,a,b,c,d):k==="drawElementsInstanced"?f.call(g,a,b,c,d,e):f.call(g,a,b,c,d,e,h);};});
    for(var k in W)g[k]=W[k];
  }
  var count=new WeakSet(),loose=[];
  function first(q){asked.push(q.h);if(q.e.strange){T.unknown.push([Math.round(performance.now()),q.h]);var t=q.full();learn(q.h,t[0],t[1],q.tf);}else later();q.full=null;q.s=[];}      // drawn with for the first time: that is what is worth knowing next time
  /* ---- what the machine remembers: programs it was asked for and did not know (a driver with other limits gets other texts), and the order of the asking */
  function store(way,f){return new Promise(function(ok){try{var r=indexedDB.open("mind-the-gulp-glsl",1);r.onupgradeneeded=function(){r.result.createObjectStore("s");};r.onerror=function(){ok(null);};r.onsuccess=function(){try{var d=r.result,t=d.transaction("s",way),q=f(t.objectStore("s"));t.oncomplete=function(){ok(q&&q.result);d.close();};t.onerror=t.onabort=function(){ok(null);d.close();};}catch(e){ok(null);}};}catch(e){ok(null);}});}
  var due=0;
  function learn(h,a,b,tf){if(learnt.length<80&&!learnt.some(function(x){return x.h===h;}))learnt.push({h:h,v:a,f:b,tf:tf});later();}
  function later(){clearTimeout(due);due=setTimeout(function(){store("readwrite",function(s){return s.put({build:build,learnt:learnt,order:asked.filter(function(h,i){return asked.indexOf(h)===i;}).slice(0,400)},"k");});},4000);}
  function add(e){list.push(e);var l=by.get(e.h);if(l)l.push(e);else by.set(e.h,[e]);if(e.n)[e.n,e.n+(e.many?"|many":"|one")].forEach(function(k){var m=names.get(k);if(m)m.push(e);else names.set(k,[e]);});}
  function of(k){if(!k)return list;if(k[0]==="@"){var n=+k.slice(1);return list.filter(function(e){return e.g<=n;});}return names.get(k)||[];}
  function open(e){return e.state<2;}                                       // still on its way
  G.known=function(k){return of(k).length>0;};
  G.ready=function(k){if(G.off)return true;var l=of(k).filter(open);if(l.length&&G.sure&&!G.parallel&&gl&&!gl.isContextLost()){var e=l[0];if(e.state===0)begin(e);if(e.state===1)end(e);l=l.filter(open);}return G.sure&&!l.length;};      // a browser that cannot do it beside: whoever waits here makes one each time he asks
  G.left=function(k){return G.off?0:of(k).filter(open).length+(k?0:loose.filter(open).length);};
  G.count=function(k){return of(k).length;};
  G.want=function(k){var l=of(k).filter(function(e){return e.state===0;});if(l.length)list=l.concat(list.filter(function(e){return l.indexOf(e)<0;}));};
  G.told=function(){return {total:G.total,left:G.left(),failed:G.failed,parallel:G.parallel,off:G.off||"",asked:T.asked,served:T.served,waited:T.waited,late:T.late,unknown:T.unknown.length,which:T.unknown.slice(0,20),skipped:T.skipped,ms:Math.round(T.ms),names:T.names};};
  G.off="not begun";G.sure=false;
  /* ---- the beginning: canvas = the engine's; its settings are the engine's own (what a canvas is first asked for counts) */
  G.start=async function(canvas,url){
    try{
      if(window.__glslOff){G.off="told so";G.parallel=true;return;}               // tools/shaders.mjs: the engine as it is, and nobody holds anything back
      var g=canvas.getContext("webgl2",{alpha:false,depth:true,stencil:false,antialias:false,premultipliedAlpha:true,preserveDrawingBuffer:true,powerPreference:"default",failIfMajorPerformanceCaveat:false,desynchronized:false});if(!g||typeof DecompressionStream==="undefined")return;
      many=Math.min(256,Math.floor(g.getParameter(0x8A30)/256));wrap(g);G.parallel=!!g.getExtension("KHR_parallel_shader_compile");gl=g;G.off="";
      canvas.addEventListener("webglcontextlost",function(){gl=null;G.off="lost";});
      var both=await Promise.all([fetch(url).then(function(r){if(!r.ok)throw Error(url+" "+r.status);return r.json();}),store("readonly",function(s){return s.get("k");})]),was=both[1];
      var small=Uint8Array.from(atob(both[0].d),function(c){return c.charCodeAt(0);}),d=JSON.parse(await new Response(new Blob([small]).stream().pipeThrough(new DecompressionStream("deflate"))).text());build=d.build;
      var full=function(r){var s="";for(var i=0;i<r.length;i+=2)for(var j=0;j<r[i+1];j++)s+=d.lines[r[i]+j]+"\n";return s;},rank=new Map();
      if(was&&was.build===build&&was.order)was.order.forEach(function(h,i){rank.set(h,i);});
      d.programs.forEach(function(q){for(var i=0;i<(q.x||1);i++)add({h:q.h,n:q.n,many:!!q.i,g:q.g,tf:q.tf||null,state:0,text:function(){return [full(d.texts[q.v]),full(d.texts[q.f])];}});});
      if(was&&was.build===build)(was.learnt||[]).forEach(function(q){if(by.has(q.h))return;learnt.push(q);add({h:q.h,n:"",g:(rank.get(q.h)||0)<60?0:2,tf:q.tf,state:0,text:function(){return [q.v,q.f];}});});
      if(rank.size){var at=function(e){return rank.has(e.h)?rank.get(e.h):e.n?1e4:-1;};list=list.map(function(e,i){return [at(e),i,e];}).sort(function(a,b){return a[0]-b[0]||a[1]-b[1];}).map(function(x){return x[2];});}
      if(!G.parallel)list=list.filter(function(e){return !e.n;}).concat(list.filter(function(e){return e.n;}));      // each stops the page: picture.gd draws those with a name under the loading screen, nobody the others
      G.total=list.length;G.sure=true;pump();
    }catch(e){G.off=G.off||"failed: "+e;console.warn("GLSL",e);}
  };
  return G;
})();
