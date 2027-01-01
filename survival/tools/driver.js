/* A phone's graphics driver, imitated: put into the page before anything else (tools/slowphone.mjs, tools/shaders.mjs). window.__slow = {cost ms a program, parallel, workers, size}.
   Every program linked costs `cost` ms times (what is left of its GLSL after the preprocessor / size). Offered in parallel: four workers take one after another; asking for the result, a uniform or drawing before it is ready stops the page until it is. Without: one worker, and no picture comes while it is at work.
   window.__drv = {links: [[t, ms, letters]], waits: [[t, ms, what, number of the program]], frames: [[begin, length]], src (keep): [{s: [vertex, fragment], tf, drawn, first, gone}]} */
(function(){
  var O=window.__slow||{cost:600,parallel:true,workers:4,size:30000},D=window.__drv={links:[],waits:[],frames:[],src:[],marks:[]},P=window.WebGL2RenderingContext&&WebGL2RenderingContext.prototype;if(!P)return;
  var now=function(){return performance.now();},o={},free=[],text=new WeakMap(),of=new WeakMap(),info=new WeakMap(),DONE=0x91B1,busy=0,seen={};for(var i=0;i<(O.parallel?O.workers:1);i++)free.push(0);
  Object.getOwnPropertyNames(P).forEach(function(k){var d=Object.getOwnPropertyDescriptor(P,k);if(typeof d.value==="function")o[k]=d.value;});
  /* letters left after the preprocessor, without comments and blanks */
  function left(src){
    var def={},on=[true],took=[true],n=0,test=function(x){
      x=x.replace(/\/\/.*$|\/\*.*?\*\//g,"").replace(/defined\s*\(?\s*(\w+)\s*\)?/g,function(_,a){return a in def?"1":"0";}).replace(/[A-Za-z_]\w*/g,function(a){var g=0;while(a in def&&g++<5)a=def[a].trim()||"0";return /^\d+$/.test(a)?a:"0";});
      try{return !!Function("return ("+x+")")();}catch(e){return false;}};
    src=src.replace(/\/\*[\s\S]*?\*\//g,"");
    src.split("\n").forEach(function(l){var m=l.match(/^\s*#\s*(\w+)\s*(.*)$/),t=on.length-1;
      if(!m){if(on[t])n+=l.replace(/\/\/.*$/,"").replace(/\s+/g,"").length;return;}
      var k=m[1],r=m[2];
      if(k==="ifdef"||k==="ifndef"||k==="if"){var v=on[t]&&(k==="if"?test(r):(r.trim().split(/\s/)[0] in def)===(k==="ifdef"));on.push(v);took.push(v||!on[t]);}
      else if(k==="elif"){var u=on[t-1]&&!took[t]&&test(r);on[t]=u;if(u)took[t]=true;}
      else if(k==="else"){on[t]=on[t-1]&&!took[t];took[t]=true;}else if(k==="endif"){on.pop();took.pop();}
      else if(on[t]){var q;if(k==="define"&&(q=r.match(/^(\w+)(\(?)(.*)$/))){def[q[1]]=q[2]?"0":q[3].replace(/\/\/.*$/,"");n+=q[3].length;}else if(k==="undef")delete def[r.trim()];}});
    return n;}
  window.__left=left;
  function stop(gl,p,why){var q=info.get(p);if(!q||q.done)return;var t=now();q.done=true;if(q.ready<=t)return;while(now()<q.ready);busy=t;D.waits.push([Math.round(t),Math.round(now()-t),why,q.i]);}
  P.shaderSource=function(s,t){text.set(s,t);return o.shaderSource.call(this,s,t);};
  P.attachShader=function(p,s){var l=of.get(p)||[];l.push(text.get(s)||"");of.set(p,l);return o.attachShader.call(this,p,s);};
  P.linkProgram=function(p){var l=of.get(p)||[],key=l.join("\0"),n=seen[key];if(n===undefined){n=seen[key]=left(l[0]||"")+left(l[1]||"");}
    var ms=O.cost*n/O.size,t=now(),w=free.indexOf(Math.min.apply(null,free)),b=Math.max(t,free[w]);free[w]=b+ms;info.set(p,{ready:b+ms,i:D.links.length});D.links.push([Math.round(t),Math.round(ms),n]);if(O.keep){var K=info.get(p).k={s:l,tf:tf.get(p)||null,t:Math.round(t),drawn:0,up:!!window.__up};D.src.push(K);}return o.linkProgram.call(this,p);};
  var tf=new WeakMap();P.transformFeedbackVaryings=function(p,v,m){tf.set(p,[m,v.slice()]);return o.transformFeedbackVaryings.call(this,p,v,m);};
  P.getProgramParameter=function(p,k){if(k===DONE){var q=info.get(p);if(q&&now()<q.ready)return false;return real?o.getProgramParameter.call(this,p,k):true;}
    if(k!==0x8B80)stop(this,p,"parameter "+k);return o.getProgramParameter.call(this,p,k);};
  ["getUniformLocation","getUniformBlockIndex","getActiveUniform","getAttribLocation","useProgram","getProgramInfoLog","uniformBlockBinding","getActiveAttrib"].forEach(function(k){P[k]=function(p){if(p)stop(this,p,k);return o[k].apply(this,arguments);};});
  P.getProgramParameter=(function(f){return function(p,k){if(k===0x8B82||k===0x8B84)stop(this,p,"LINK_STATUS");return f.call(this,p,k);};})(P.getProgramParameter);
  var real=true;
  P.getExtension=function(n){if(n==="KHR_parallel_shader_compile"){if(!O.parallel)return null;var e=o.getExtension.call(this,n);if(!e){real=false;e={COMPLETION_STATUS_KHR:DONE};}return e;}return o.getExtension.call(this,n);};
  P.getSupportedExtensions=function(){var l=o.getSupportedExtensions.call(this)||[];return O.parallel?l:l.filter(function(x){return x!=="KHR_parallel_shader_compile";});};
  if(!O.parallel)["texImage2D","texSubImage2D","finish","readPixels","getError","getParameter"].forEach(function(k){if(o[k]&&(k==="readPixels"||k==="finish"))P[k]=function(){var t=now();while(now()<free[0]);return o[k].apply(this,arguments);};});
  if(!O.draw)["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced","drawRangeElements"].forEach(function(k){P[k]=function(){D.draws=(D.draws||0)+1;};});      // the time is wanted, not the picture: software needs half a second for one
  if(O.keep){var cur=null,U=P.useProgram,X=P.deleteProgram;P.deleteProgram=function(p){var q=p&&info.get(p);if(q&&q.k)q.k.gone=Math.round(now());return X.call(this,p);};P.useProgram=function(p){cur=p?info.get(p):null;return U.call(this,p);};      // which programs are really drawn with, and when first
    ["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced","drawRangeElements"].forEach(function(k){var f=P[k];P[k]=function(){if(cur&&cur.k&&!cur.k.drawn++)cur.k.first=[Math.round(now()),!!window.__up,window.__stage||0];return f.apply(this,arguments);};});}
  var R=window.requestAnimationFrame,last=0;
  window.requestAnimationFrame=function(g){return R.call(window,function(t){if(!O.parallel&&now()<free[0]){var a=now();while(now()<free[0]);D.waits.push([Math.round(a),Math.round(now()-a),"picture",-1]);}g(performance.now());});};
  (function tick(){R.call(window,function(){var n=now();if(last)D.frames.push([Math.round(last),Math.round(n-last)]);last=n;tick();});})();
})();
