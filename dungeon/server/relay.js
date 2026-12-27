#!/usr/bin/env node
// A relay for rooms with a four letter code. It forwards, keeps nothing, logs nobody, and needs no packages.
//   node server/relay.js [port]            (or PORT=...; default 7777)
// ws://host:port/CODE?new=1  opens a room (refused when it exists), without ?new=1 joins one (refused when it does not).
// It says, as text: {"me":id,"peers":[ids]} {"in":id} {"out":id} {"no":"reason"}. Everything binary goes to the others as [length of id][id][bytes].
"use strict";
const http=require("http"),crypto=require("crypto");
const MAX_MSG=4096,MAX_PEERS=8,MAX_ROOMS=2000,MAX_PER_ADDRESS=24,RATE=90,IDLE=50000;
const rooms=new Map(),per=new Map();
const frame=(op,b)=>{const n=b.length,h=n<126?Buffer.from([128|op,n]):Buffer.from([128|op,126,n>>8,n&255]);return Buffer.concat([h,b]);};
const server=http.createServer((q,r)=>{r.writeHead(200,{"content-type":"text/plain"});r.end("dungeon relay\n");});
server.on("upgrade",(q,s)=>{
  s.on("error",()=>s.destroy());
  const m=/^\/([A-Z]{4})(\?new=1)?$/.exec(q.url||""),key=q.headers["sec-websocket-key"];
  if(!m||!key||String(q.headers.upgrade).toLowerCase()!=="websocket")return s.end("HTTP/1.1 400 Bad Request\r\n\r\n");
  const ip=s.remoteAddress||"?";
  s.write("HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: "+crypto.createHash("sha1").update(key+"258EAFA5-E914-47DA-95CA-C5AB0DC85B11").digest("base64")+"\r\n\r\n");
  s.setNoDelay(true);
  const say=o=>s.write(frame(1,Buffer.from(JSON.stringify(o)))),no=w=>{say({no:w});s.end(frame(8,Buffer.from([3,232])));};
  const code=m[1];let room=rooms.get(code);
  if((per.get(ip)||0)>=MAX_PER_ADDRESS)return no("busy");
  if(m[2]){if(room)return no("taken");if(rooms.size>=MAX_ROOMS)return no("busy");rooms.set(code,room=new Map());}
  if(!room)return no("nobody");if(room.size>=MAX_PEERS)return no("full");
  const id=crypto.randomBytes(4).toString("hex"),tag=Buffer.concat([Buffer.from([id.length]),Buffer.from(id)]),me={say,s};
  per.set(ip,(per.get(ip)||0)+1);
  say({me:id,peers:[...room.keys()]});for(const [k,p] of room){p.say({in:id});say({in:k});}room.set(id,me);
  let gone=false,buf=Buffer.alloc(0),last=Date.now(),count=0,sec=0;
  const leave=()=>{if(gone)return;gone=true;clearInterval(beat);room.delete(id);const n=per.get(ip)-1;n>0?per.set(ip,n):per.delete(ip);
    for(const p of room.values())p.say({out:id});if(!room.size&&rooms.get(code)===room)rooms.delete(code);s.destroy();};
  const beat=setInterval(()=>{if(Date.now()-last>IDLE)leave();else s.write(frame(9,Buffer.alloc(0)));},5000);
  s.on("close",leave);s.on("end",leave);
  s.on("data",d=>{last=Date.now();buf=buf.length?Buffer.concat([buf,d]):d;
    for(;;){if(buf.length<2)return;const op=buf[0]&15;let n=buf[1]&127,o=2;
      if(!(buf[0]&128)||!(buf[1]&128)||n===127)return leave();                    // whole, masked, small frames only
      if(n===126){if(buf.length<4)return;n=buf.readUInt16BE(2);o=4;}
      if(n>MAX_MSG)return leave();if(buf.length<o+4+n)return;
      const k=buf.subarray(o,o+4),b=Buffer.from(buf.subarray(o+4,o+4+n));for(let i=0;i<n;i++)b[i]^=k[i&3];buf=buf.subarray(o+4+n);
      if(op===8)return leave();if(op===9){s.write(frame(10,b));continue;}if(op!==2)continue;
      const now=Math.floor(Date.now()/1000);if(now!==sec){sec=now;count=0;}if(++count>RATE)continue;
      const f=frame(2,Buffer.concat([tag,b]));for(const [q,p] of room)if(q!==id&&p.s.writableLength<32768)p.s.write(f);}});   // a slow reader misses some: every message is whole
});
server.listen(+(process.argv[2]||process.env.PORT||7777),()=>console.log("relay on "+server.address().port));
