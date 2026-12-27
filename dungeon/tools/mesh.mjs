// The meshes of dark/pack.gd folded small for the web page: import {fold} from "./mesh.mjs"; fold(raw) -> {small: Buffer for web/mesh.js, full: what comes out of it again}. Alone: node tools/mesh.mjs <raw> prints sizes.
// What is thrown away (GRID, SOFT): places go to a grid of 1/1024 m (figures) or 1/4096 m (what one holds before one's eyes), normals to 8+8 bits, soft values (occlusion, blood, dirt, edge, weight) to 32 steps. The rest is exact.
// How: corners at the same place share it; triangles are walked from edge to edge, so most need one sign ("op": 0 nothing beyond this edge, 1 a new place, 2 and 3 the neighbour along the rim, 4 any); a new place is guessed as a parallelogram and only the
// miss is written; normals and paint only as the difference to the corner beside. Every kind of number has its own stream; gzip does the rest.
import fs from "node:fs";import zlib from "node:zlib";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const unfold=createRequire(import.meta.url)("../web/mesh.js");
export const GRID=k=>/^(hands|arms)\//.test(k)?4096:/^(heroes|things|magic)\//.test(k)?2048:1024,SOFT=new Set([1,4,5,6,7]);       // SOFT: of CUSTOM0 (0..3) and CUSTOM1 (4..7)
class Out{constructor(){this.a=[];}u8(v){this.a.push(v&255);}}
export function fold(raw){
  const hl=raw.readUInt32LE(0),meshes=JSON.parse(raw.subarray(4,4+hl).toString()),D=raw.subarray(4+hl),body=D.buffer.slice(D.byteOffset,D.byteOffset+D.length);
  const names=["op","r0","r1","pick","p0","q0","p1","q1","p2","q2",...Array.from({length:10},(_,i)=>"a"+i)],S=Object.fromEntries(names.map(n=>[n,new Out()]));
  const wide=(lo,hi,v)=>{S[lo].u8(v);const h=v>>8;if(h<255)S[hi].u8(h);else{S[hi].u8(255);S[hi].u8(h);S[hi].u8(h>>8);}},zig=v=>v>=0?v*2:-v*2-1;
  const chunks=[],known=new Map(),kept=[];
  const oct=(x,y,z)=>{const l=Math.abs(x)+Math.abs(y)+Math.abs(z)||1;x/=l;y/=l;if(z<0){const t=x;x=(1-Math.abs(y))*(x>=0?1:-1);y=(1-Math.abs(t))*(y>=0?1:-1);}const q=v=>Math.max(0,Math.min(255,Math.round((v+1)*127.5)));return [q(x),q(y)];};
  const list=meshes.map(m=>{
    const n=m.n,g=GRID(m.key.includes("/")?m.key:"beasts/"),V=new Float32Array(body,m.at,n*3),N=new Float32Array(body,m.at+n*12,n*3),C0=new Uint8Array(body,m.at+n*24,n*4),C1=m.two?new Uint8Array(body,m.at+n*28,n*4):null;let at=m.at+n*(m.two?32:28);
    const P=new Int32Array(n*3),A=new Uint8Array(n*10);
    for(let i=0;i<n;i++){for(let c=0;c<3;c++)P[i*3+c]=Math.round(V[i*3+c]*g);const o=oct(N[i*3],N[i*3+1],N[i*3+2]);A[i*10]=o[0];A[i*10+1]=o[1];
      for(let c=0;c<8;c++){let v=c<4?C0[i*4+c]:C1?C1[i*4+c-4]:0;if(SOFT.has(c))v=Math.min(255,Math.round(v/8)*8);A[i*10+2+c]=v;}}
    const lists=m.lists.map(([c,edge])=>{const ix=new Uint32Array(body,at,c);at+=c*4;return {ix,edge};});
    // lists that use the same corners belong into one piece
    const own=lists.map(l=>new Set(l.ix)),group=lists.map((_,i)=>i);for(let i=0;i<lists.length;i++)for(let j=0;j<i;j++)if(group[i]===i)for(const v of own[i])if(own[j].has(v)){group[i]=group[j];break;}
    const out=[];for(const h of new Set(group)){const mine=lists.map((l,i)=>i).filter(i=>group[i]===h),r=piece(P,A,mine.map(i=>lists[i].ix));mine.forEach((i,j)=>out[i]=[r,j,lists[i].edge]);}
    return {file:m.file,var:m.var,key:m.key,part:m.part,bones:m.bones,two:m.two,grid:g,lists:out};});
  function piece(P,A,lists){
    const key=lists.map(l=>{let h=5381n;let a="";for(const v of l)a+=P[v*3]+","+P[v*3+1]+","+P[v*3+2]+","+A.subarray(v*10,v*10+10).join(".")+";";return a;}).join("|");
    if(known.has(key))return known.get(key);
    const spotOf=new Map(),sp=v=>P[v*3]+","+P[v*3+1]+","+P[v*3+2];
    let made=0,spots=0;const spot=[],kin=[],pos=[],att=[];
    const put=(p,v,like)=>{const n=made++;for(let c=0;c<10;c++)S["a"+c].u8(A[v*10+c]-(like<0?0:att[like][c]));att.push(Array.from(A.subarray(v*10,v*10+10)));pos.push(p);kin[p].unshift(n);return n;};
    const fresh=(v,x,y,z)=>{const t=[P[v*3],P[v*3+1],P[v*3+2]];[x,y,z].forEach((q,c)=>wide("p"+c,"q"+c,zig(t[c]-q)));spot.push(t);kin.push([]);spotOf.set(sp(v),spots);return spots++;};
    const same=(n,v)=>{for(let c=0;c<10;c++)if(att[n][c]!==A[v*10+c])return false;return true;};
    const pick=(p,v,near)=>{const l=kin[p],w=near<0?l[0]:near;if(same(w,v)){S.pick.u8(0);const i=l.indexOf(w);l.splice(i,1);l.unshift(w);return w;}
      const others=l.filter(x=>x!==w),i=others.findIndex(x=>same(x,v));if(i<0||i>252){S.pick.u8(1);return put(p,v,w);}
      S.pick.u8(i+2);const q=others[i];l.splice(l.indexOf(q),1);l.unshift(q);return q;};
    const made_=[];
    for(const raw_ of lists){
      // triangles by their directed edges (places), without the ones that have lost their area
      const T=[],E=new Map(),id=v=>{const k=sp(v);let i=ids.get(k);if(i===undefined)ids.set(k,i=ids.size);return i;},ids=new Map(),K=(a,b)=>a*1048576+b;
      for(let i=0;i<raw_.length;i+=3){const v=[raw_[i],raw_[i+1],raw_[i+2]],p=v.map(id);if(p[0]===p[1]||p[1]===p[2]||p[0]===p[2])continue;const t={v,p,done:false};T.push(t);for(let q=0;q<3;q++){const k=K(p[q],p[(q+1)%3]);if(!E.has(k))E.set(k,[]);E.get(k).push([t,q]);}}
      const stack=[],of=[];let i=0,left=T.length;made_.push(T.length*3);
      const side=(a,b,c,va,vb,ia,ib)=>{const l=of[b]||(of[b]=[]);for(let k=l.length-1;k>=0;k--){const o=l[k];if(!o.on)l.splice(k,1);else if(o.a===b&&o.b===a){o.on=false;return;}}const e={a,b,c,va,vb,ia,ib,on:true};stack.push(e);l.push(e);(of[a]||(of[a]=[])).push(e);};
      const other=(p,q,first)=>{const l=of[p]||[];for(let k=l.length-1;k>=0;k--){const e=l[k];if(!e.on){l.splice(k,1);continue;}if(first?(e.b===p&&e.a!==q):(e.a===p&&e.b!==q))return first?e.a:e.b;}return -1;};
      while(left){
        let e=null;while(stack.length&&!(e=stack.pop()).on)e=null;
        if(!e){while(T[i].done)i++;const t=T[i];t.done=true;left--;const p=[],v=[];
          for(let q=0;q<3;q++){const s=spotOf.get(sp(t.v[q]));if(s===undefined){S.op.u8(1);const l=spot[spots-1]||[0,0,0];p[q]=fresh(t.v[q],...l);v[q]=put(p[q],t.v[q],made-1);}else{S.op.u8(0);wide("r0","r1",spots-1-s);p[q]=s;v[q]=pick(s,t.v[q],-1);}}
          side(p[0],p[1],p[2],v[0],v[1],t.p[0],t.p[1]);side(p[1],p[2],p[0],v[1],v[2],t.p[1],t.p[2]);side(p[2],p[0],p[1],v[2],v[0],t.p[2],t.p[0]);continue;}
        e.on=false;const f=(E.get(K(e.ib,e.ia))||[]).find(x=>!x[0].done);if(!f){S.op.u8(0);continue;}
        const [t,q]=f;t.done=true;left--;const a=e.b,b=e.a,v3=t.v[(q+2)%3];const s=spotOf.get(sp(v3));
        let o=1;if(s!==undefined)o=other(a,b,false)===s?2:other(b,a,true)===s?3:4;S.op.u8(o);
        const va=pick(a,t.v[q],e.vb),vb=pick(b,t.v[(q+1)%3],e.va);let c,vc;
        if(o===1){const A_=spot[a],B=spot[b],C=spot[e.c];c=fresh(v3,A_[0]+B[0]-C[0],A_[1]+B[1]-C[1],A_[2]+B[2]-C[2]);vc=put(c,v3,va);}else{c=s;if(o===4)wide("r0","r1",spots-1-s);vc=pick(c,v3,-1);}
        side(c,a,b,vc,va,t.p[(q+2)%3],t.p[q]);side(b,c,a,vb,vc,t.p[(q+1)%3],t.p[(q+2)%3]);}
    }
    const r=chunks.push([made,...made_])-1;kept.push({pos:pos.map(p=>spot[p]),att});known.set(key,r);return r;}
  const bufs=names.map(n=>Buffer.from(S[n].a)),head=Buffer.from(JSON.stringify({meshes:list,chunks,streams:names.map((n,i)=>[n,bufs[i].length])})),len=Buffer.alloc(4);len.writeUInt32LE(head.length);
  const small=Buffer.concat([len,head,...bufs]);return {small,full:Buffer.from(unfold(new Uint8Array(small))),sizes:names.map((n,i)=>[n,bufs[i].length,zlib.gzipSync(bufs[i],{level:9}).length]).concat([["head",head.length,zlib.gzipSync(head).length]]),chunks:kept,list};}
// how many triangles of the raw file are not in what comes out again (places within half a step, everything else as rounded above); 0 or somebody has made a mistake
export function compare(raw,full){
  const read=(b)=>{const h=b.readUInt32LE(0);return [JSON.parse(b.subarray(4,4+h).toString()),b.subarray(4+h)];},[A,a]=read(raw),[B,b]=read(full);let bad=0;
  A.forEach((m,t)=>{const o=B[t],g=GRID(m.key.includes("/")?m.key:"beasts/"),set=new Map(),n=m.n,w=o.n>65535?4:2;let at=m.at+n*(m.two?32:28);
    const say=(P,C)=>P.join(",")+":"+C.join(","),turn=c=>[c.join(";"),[c[1],c[2],c[0]].join(";"),[c[2],c[0],c[1]].join(";")].sort()[0];
    const R=v=>say([0,1,2].map(c=>Math.round(a.readFloatLE(m.at+v*12+c*4)*g)),Array.from({length:m.two?8:4},(_,c)=>{const x=a[m.at+n*24+(c<4?v*4+c:n*4+v*4+c-4)];return SOFT.has(c)?Math.min(255,Math.round(x/8)*8):x;}));
    const F=v=>say([0,1,2].map(c=>Math.round((o.box[c]+o.box[c+3]*b.readUInt16LE(o.v[0]+v*8+c*2)/65535)*g)),Array.from({length:m.two?8:4},(_,c)=>b[o.a[0]+v*(m.two?8:4)+c]));
    const r=[],f=[];for(let v=0;v<n;v++)r.push(R(v));for(let v=0;v<o.n;v++)f.push(F(v));
    m.lists.forEach(([c],j)=>{set.clear();for(let i=0;i<c;i+=3,at+=12){const k=[0,4,8].map(q=>r[a.readUInt32LE(at+q)]),q=k.map(x=>x.split(":")[0]);if(q[0]===q[1]||q[1]===q[2]||q[0]===q[2])continue;const s=turn(k);set.set(s,(set.get(s)||0)+1);}
      const l=j?o.lods[j-1]:[0,o.i[0],o.i[1]];for(let i=0;i<l[2]/w;i+=3){const s=turn([0,1,2].map(q=>f[w===2?b.readUInt16LE(l[1]+(i+q)*2):b.readUInt32LE(l[1]+(i+q)*4)])),x=set.get(s)||0;if(x>0)set.set(s,x-1);else bad++;}
      for(const x of set.values())bad+=x;});});
  return bad;}
if(process.argv[1]===fileURLToPath(import.meta.url)){const t=Date.now(),r=fold(fs.readFileSync(process.argv[2]));console.log("fold ms",Date.now()-t);for(const s of r.sizes)console.log(s.join("\t"));console.log("small",r.small.length,"gz",zlib.gzipSync(r.small,{level:9}).length,"full",r.full.length);
  const bad=compare(fs.readFileSync(process.argv[2]),r.full);console.log("triangles that came back different:",bad);
  const t1=Date.now();unfold(new Uint8Array(r.small));console.log("unfold ms",Date.now()-t1);if(process.argv[3])fs.writeFileSync(process.argv[3],r.full);}
