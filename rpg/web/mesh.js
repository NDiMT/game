/* The figures of the game travel small and stand up here, before the engine starts, so that no GDScript has to do it in a fight. tools/mesh.mjs folds them (and describes how), this unfolds them.
   unfoldMeshes(Uint8Array) -> Uint8Array: dark/pack.bin as dark/pack.gd reads it: u32 length, JSON [{file var key part bones n m box, v a i: [from, length], lods: [[edge, from, length]]}], then the bytes the engine wants. */
"use strict";
function unfoldMeshes(src){
  var dv=new DataView(src.buffer,src.byteOffset,src.byteLength),hl=dv.getUint32(0,true),head=JSON.parse(new TextDecoder().decode(src.subarray(4,4+hl))),S={},at=4+hl;
  head.streams.forEach(function(s){S[s[0]]={b:src.subarray(at,at+s[1]),i:0};at+=s[1];});
  function u8(s){return s.b[s.i++];}
  function wide(lo,hi){var v=u8(lo),h=u8(hi);if(h===255){h=u8(hi);h|=u8(hi)<<8;}return v|h<<8;}                // most are below 65280
  function signed(v){return v&1?-(v+1)/2:v/2;}
  var P=[0,1,2].map(function(c){return [S["p"+c],S["q"+c]];}),A=[];for(var c=0;c<10;c++)A.push(S["a"+c]);
  // a normal in 8+8 bits -> a half turn that carries +z there, as the engine keeps it (axis in 16+16 bits)
  var half=new Uint32Array(65536);
  (function(){for(var i=0;i<65536;i++){var x=(i&255)/127.5-1,y=(i>>8)/127.5-1,z=1-Math.abs(x)-Math.abs(y),t=Math.max(-z,0);x+=x>=0?-t:t;y+=y>=0?-t:t;var l=Math.sqrt(x*x+y*y+z*z);x/=l;y/=l;z=z/l+1;
    if(z<1e-4){x=1;y=0;z=0;}l=Math.abs(x)+Math.abs(y)+Math.abs(z);x/=l;y/=l;z/=l;half[i]=(Math.round((x*.5+.5)*65535)|Math.round((y*.5+.5)*65535)<<16)>>>0;}})();
  // ---------------------------------------------------------------- the pieces: n corners with places on a grid, and lists of triangles over them
  var chunks=head.chunks.map(function(k){
    var n=k[0],lists=k.slice(1),pos=new Int32Array(n*3),att=new Uint8Array(n*10),made=0,spots=0,spot=new Int32Array(n*3),kin=[],out=[];       // spot: places without doubles; kin[p]: corners at p, the last one used first
    function put(p,like){var v=made++,j=v*3,l=p*3;pos[j]=spot[l];pos[j+1]=spot[l+1];pos[j+2]=spot[l+2];for(var c=0,x=v*10,y=like*10;c<10;c++)att[x+c]=(like<0?0:att[y+c])+u8(A[c]);kin[p].unshift(v);return v;}
    function fresh(x,y,z){var j=spots*3;spot[j]=x+signed(wide(P[0][0],P[0][1]));spot[j+1]=y+signed(wide(P[1][0],P[1][1]));spot[j+2]=z+signed(wide(P[2][0],P[2][1]));kin.push([]);return spots++;}
    function pick(p,near){                                      // which corner at a known place: 0 the same as beside, 1 a new one, else the (k-2)th of the others
      var l=kin[p],s=u8(S.pick);if(s===0){var w=near<0?l[0]:near,i=l.indexOf(w);if(i>0){l.splice(i,1);l.unshift(w);}return w;}
      if(s===1)return put(p,near<0?l[0]:near);var i=s-2;if(near>=0){var o=l.indexOf(near);if(i>=o)i++;}else i++;var w=l[i];l.splice(i,1);l.unshift(w);return w;}
    lists.forEach(function(m){
      var ix=new Uint32Array(m),i=0,stack=[],of=[];                                          // stack: edges whose other side is not known yet [from, to, third place, corner at from, corner at to]
      function side(a,b,c,va,vb){var l=of[b]||(of[b]=[]);for(var k=l.length-1;k>=0;k--){var o=l[k];if(!o.on)l.splice(k,1);else if(o.a===b&&o.b===a){o.on=false;return;}}
        var e={a:a,b:b,c:c,va:va,vb:vb,on:true};stack.push(e);l.push(e);(of[a]||(of[a]=[])).push(e);}
      function other(p,q,first){var l=of[p]||[];for(var k=l.length-1;k>=0;k--){var e=l[k];if(!e.on){l.splice(k,1);continue;}if(first?(e.b===p&&e.a!==q):(e.a===p&&e.b!==q))return first?e.a:e.b;}return -1;}
      while(i<m){
        var e=null;while(stack.length&&!(e=stack.pop()).on)e=null;
        if(!e){                                                    // begin somewhere
          var p=[],v=[];for(var q=0;q<3;q++){if(u8(S.op)===1){var l=spots-1;p[q]=l<0?fresh(0,0,0):fresh(spot[l*3],spot[l*3+1],spot[l*3+2]);v[q]=put(p[q],made-1);}else{p[q]=spots-1-wide(S.r0,S.r1);v[q]=pick(p[q],-1);}}
          ix[i++]=v[0];ix[i++]=v[1];ix[i++]=v[2];side(p[0],p[1],p[2],v[0],v[1]);side(p[1],p[2],p[0],v[1],v[2]);side(p[2],p[0],p[1],v[2],v[0]);continue;}
        e.on=false;var s=u8(S.op);if(s===0)continue;                          // nothing on the other side
        var a=e.b,b=e.a,c,va,vb,vc;va=pick(a,e.vb);vb=pick(b,e.va);
        if(s===1){var x=a*3,y=b*3,z=e.c*3;c=fresh(spot[x]+spot[y]-spot[z],spot[x+1]+spot[y+1]-spot[z+1],spot[x+2]+spot[y+2]-spot[z+2]);vc=put(c,va);}
        else{c=s===2?other(a,b,false):s===3?other(b,a,true):spots-1-wide(S.r0,S.r1);vc=pick(c,-1);}
        ix[i++]=va;ix[i++]=vb;ix[i++]=vc;side(c,a,b,vc,va);side(b,c,a,vb,vc);}
      out.push(ix);});
    return {n:n,pos:pos,att:att,lists:out};});
  // ---------------------------------------------------------------- as the engine keeps them
  var size=0,list=head.meshes.map(function(m){var n=0,o={file:m.file,"var":m["var"],key:m.key,part:m.part,bones:m.bones,lods:[]};m.lists.forEach(function(l,j){l.push(n);if(m.lists.findIndex(function(q){return q[0]===l[0];})===j)n+=chunks[l[0]].n;else l[3]=m.lists[m.lists.findIndex(function(q){return q[0]===l[0];})][3];});
    o.n=n;var w=n>65535?4:2;function take(b){var r=[size,b];size+=b+3&~3;return r;}o.v=take(n*12);o.a=take(n*(m.two?8:4));
    m.lists.forEach(function(l,j){var c=chunks[l[0]].lists[l[1]].length;if(j===0){o.m=c;o.i=take(c*w);}else o.lods.push([l[2]].concat(take(c*w)));});return o;});
  var body=new Uint8Array(size),b32=new Uint32Array(body.buffer);
  list.forEach(function(o,t){
    var m=head.meshes[t],w=o.n>65535?4:2,done={},lo=[1e9,1e9,1e9],hi=[-1e9,-1e9,-1e9],b16=new Uint16Array(body.buffer),g=m.grid;
    m.lists.forEach(function(l){var p=chunks[l[0]].pos;for(var i=0;i<p.length;i++){var c=i%3;if(p[i]<lo[c])lo[c]=p[i];if(p[i]>hi[c])hi[c]=p[i];}});
    var k=[0,1,2].map(function(c){return hi[c]>lo[c]?65535/(hi[c]-lo[c]):0;});o.box=lo.map(function(x){return x/g;}).concat(hi.map(function(x,c){return Math.max(x-lo[c],1e-3)/g;}));
    m.lists.forEach(function(l,j){
      var c=chunks[l[0]],off=l[3];
      if(!done[l[0]]){done[l[0]]=1;for(var i=0;i<c.n;i++){var q=(o.v[0]>>1)+(off+i)*4;b16[q]=Math.round((c.pos[i*3]-lo[0])*k[0]);b16[q+1]=Math.round((c.pos[i*3+1]-lo[1])*k[1]);b16[q+2]=Math.round((c.pos[i*3+2]-lo[2])*k[2]);b16[q+3]=65535;
        b32[(o.v[0]+o.n*8>>2)+off+i]=half[c.att[i*10]|c.att[i*10+1]<<8];var f=o.a[0]+(off+i)*(m.two?8:4),x=i*10+2;for(var z=0;z<(m.two?8:4);z++)body[f+z]=c.att[x+z];}}
      var ix=c.lists[l[1]],to=j===0?o.i[0]:o.lods[j-1][1];if(w===2)for(var i=0;i<ix.length;i++)b16[(to>>1)+i]=ix[i]+off;else for(i=0;i<ix.length;i++)b32[(to>>2)+i]=ix[i]+off;});});
  var h=new TextEncoder().encode(JSON.stringify(list)),out=new Uint8Array(4+h.length+size);new DataView(out.buffer).setUint32(0,h.length,true);out.set(h,4);out.set(body,4+h.length);return out;
}
if(typeof module!=="undefined")module.exports=unfoldMeshes;
