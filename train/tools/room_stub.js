/* A stand-in for the page's claude object, for tests: use("room") as the real one describes it, between pages of one browser (BroadcastChannel).
   window.__line={lag,jitter,loss} (ms, ms, 0..1) before it loads. Messages are coalesced to 30 a second and refused above 4 KiB, like the real one. */
(function(){
var L=Object.assign({lag:60,jitter:40,loss:.03},window.__line||{}),me=Math.random().toString(36).slice(2,18),bytes=0,sent=0;window.__room={sent:0,bytes:0,refused:0,biggest:0};
function room(name){
  var ch=new BroadcastChannel("stub:"+name),peers=new Map(),fns=[],mine={},dirty=false,off=false,snap=[],ch0={joined:new Map(),updated:new Map(),left:new Map()},due=false;
  var mk=function(id,pr){return Object.freeze({peer:id,by:null,isMe:id===me,sameTab:id===me,kind:"viewer",guest:false,presence:Object.freeze(pr||{}),updatedAt:Date.now()});};
  peers.set(me,mk(me));var fresh=function(){snap=Object.freeze([...peers.values()]);};fresh();
  var flush=function(){due=false;fresh();var c={peers:snap,joined:[...ch0.joined.values()],updated:[...ch0.updated.values()],left:[...ch0.left.values()]};ch0={joined:new Map(),updated:new Map(),left:new Map()};
    if(c.joined.length+c.updated.length+c.left.length)fns.forEach(function(f){if(f.first){f.first=false;f({peers:snap,joined:snap,updated:[],left:[]});}else f(c);});};
  var soon=function(){if(!due){due=true;requestAnimationFrame(flush);}};
  var hear=function(m){if(off)return;if(m.k==="bye"){var p=peers.get(m.p);if(p){peers.delete(m.p);ch0.left.set(m.p,p);ch0.joined.delete(m.p);soon();}return;}
    if(m.k==="hi")post({k:"me",p:me,d:mine},true);
    if(m.p===me)return;var was=peers.has(m.p),q=mk(m.p,m.d);if(m.k==="hi"&&was)return;peers.set(m.p,q);(was?ch0.updated:ch0.joined).set(m.p,q);soon();};
  ch.onmessage=function(e){var m=e.data,sure=m.sure;if(!sure&&Math.random()<L.loss)return;setTimeout(hear,L.lag+Math.random()*L.jitter,m);};
  var post=function(m,sure){m.sure=!!sure;ch.postMessage(m);};
  var beat=setInterval(function(){if(dirty){dirty=false;var n=JSON.stringify(mine).length;__room.sent++;__room.bytes+=n;__room.biggest=Math.max(__room.biggest,n);post({k:"me",p:me,d:mine});}},33);
  var bye=function(){if(!off){off=true;ch.postMessage({k:"bye",p:me,sure:true});clearInterval(beat);setTimeout(function(){ch.close();},50);}};addEventListener("pagehide",bye);
  setTimeout(function(){post({k:"hi",p:me,d:{}},true);},5);
  return {name:name,peers:function(){return snap;},connected:function(){return !off;},onConnection:function(f){Promise.resolve().then(function(){f(true);});return function(){};},on:function(){return function(){};},emit:function(){return Promise.reject({code:"not_permitted"});},
    presence:function(d){var n=Object.assign({},mine,d);if(new TextEncoder().encode(JSON.stringify(n)).length>4096){__room.refused++;return Promise.reject({code:"invalid_argument"});}mine=n;peers.set(me,mk(me,mine));dirty=true;return Promise.resolve();},
    onPeers:function(f){var g=function(c){f(c);};g.first=true;fns.push(g);Promise.resolve().then(function(){if(g.first){g.first=false;f({peers:snap,joined:snap,updated:[],left:[]});}});return function(){fns=fns.filter(function(x){return x!==g;});};},
    leave:function(){bye();return Promise.resolve();}};}
window.claude={use:function(n){return new Promise(function(r){setTimeout(function(){r(n==="room"?{join:function(x){return /^[a-z0-9][a-z0-9_.-]{0,47}$/.test(x)?new Promise(function(q){setTimeout(function(){q(room(x));},L.lag*2);}):Promise.reject({code:"invalid_argument"});}}:null);},120);});}};
})();
