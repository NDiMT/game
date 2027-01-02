#!/usr/bin/env node
// node tools/shaders.mjs [page folder=build/web] [secs=1.8] [say=1]     which programs the graphics chip needs, written down from real runs of the built page: web/glsl.json, which tools/web.mjs puts beside the page and web/shaders.js gives to the driver while the game is on its way.
// tools/web.mjs runs it by itself when a shader has changed (key() below); it takes one to three minutes. Nothing is drawn (tools/driver.js), so it goes fast.
//   runs:   UNBURIED: the title until dark/warm.gd is done, the first place, then round all places there are. And Dead Party beside it (tools/old.gd, put into the page for this only): two heroes hop from room to room, every kind, all floors, the forge, IT and the King, for all that can be fought, thrown and spoken
//   kept:   only programs with which something was drawn (and the tiny one with which the engine's outer script turns the picture over: it asks for it at once and would wait behind all others). Each .gdshader gets a constant with its name while this runs, so it is known whose a program is; the line is taken out again.
//   form:   {build, d: deflated {lines, texts: [[first line, how many, ...]], programs: [{h: number of the engine's text (web/shaders.js hash), n: "beasts/flesh", i: 1 as MultiMesh, p: pass, g: 0 title | 1 class page and first room | 2 later, x: how many at once, v f: texts, tf}]}}
//   The texts are shortened: conditions of the preprocessor carried out, comments and functions nobody calls left out. Each pair is made here in both forms and must have the same uniforms, blocks and inputs, else the long one is kept.
import fs from "node:fs";import path from "node:path";import os from "node:os";import zlib from "node:zlib";import crypto from "node:crypto";import {serve,browser,root} from "./lib.mjs";
const walk=(d,l=[])=>{for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true})){const p=d+"/"+f.name;if(f.isDirectory()){if(!/tools|bake|sdf/.test(f.name))walk(p,l);}else if(/\.gdshader(inc)?$/.test(p))l.push(p);}return l;};
export function key(){const h=crypto.createHash("sha1");for(const f of [...walk("dark").sort(),...["people","places"].filter(d=>fs.existsSync(path.join(root,d))).flatMap(d=>[...walk(d),...fs.readdirSync(path.join(root,d)).filter(f=>f.endsWith(".gd")).map(f=>d+"/"+f)]).sort(),"dark/warm.gd","project.godot","tools/shaders.mjs","web/shaders.js"])h.update(f).update(fs.readFileSync(path.join(root,f)));return h.digest("hex").slice(0,16);}
export const at=path.join(root,"web/glsl.json");
export const fresh=()=>fs.existsSync(at)&&JSON.parse(fs.readFileSync(at,"utf8")).build===key();
/* ---- shorter */
export function short(t){
  const def={GL_ES:"1",__VERSION__:"300",GL_FRAGMENT_PRECISION_HIGH:"1"},on=[true],took=[true],out=[];
  const test=x=>{x=x.replace(/defined\s*\(?\s*(\w+)\s*\)?/g,(_,a)=>a in def?"1":"0").replace(/\b[A-Za-z_]\w*/g,a=>{let g=0;while(a in def&&g++<8)a=def[a].trim()||"0";return /^\d+u?$/.test(a)?parseInt(a):/^[A-Za-z_]/.test(a)?"0":`(${a})`;}).replace(/\b(\d+)u\b/g,"$1");return !!Function(`return (${x})`)();};
  t=t.replace(/\/\*[\s\S]*?\*\//g," ").replace(/\/\/[^\n]*/g,"").replace(/\\\n/g," ");
  for(let l of t.split("\n")){l=l.trim().replace(/\s+/g," ");const m=l.match(/^# ?(\w+) ?(.*)$/),n=on.length-1;
    if(!m){if(on[n]&&l)out.push(l);continue;}const [,k,r]=m;
    if(/^if/.test(k)){const v=on[n]&&(k==="if"?test(r):(r.split(" ")[0] in def)===(k==="ifdef"));on.push(v);took.push(v||!on[n]);}
    else if(k==="elif"){const v=on[n-1]&&!took[n]&&test(r);on[n]=v;took[n]||=v;}else if(k==="else"){on[n]=on[n-1]&&!took[n];took[n]=true;}else if(k==="endif"){on.pop();took.pop();}
    else if(on[n]){if(k==="define"){const q=r.match(/^(\w+)(\()?(.*)$/);def[q[1]]=q[2]?"0":q[3];}else if(k==="undef")delete def[r.trim()];out.push(l);}}
  let chunks=[],b=[],deep=0;const flush=()=>{if(b.length)chunks.push(b.join("\n"));b=[];};
  for(const l of out){if(deep===0&&l[0]==="#"){flush();chunks.push(l);continue;}b.push(l);for(const c of l)deep+=c==="{"?1:c==="}"?-1:0;if(deep===0&&/[;}]$/.test(l))flush();}flush();
  const name=c=>{if(c[0]==="#"){const m=c.match(/^# ?define (\w+)/);return m?m[1]:null;}const m=c.match(/^(?:(?:highp|mediump|lowp) )?\w+ (\w+) ?\([^{;]*\) ?[{;]/);return m&&m[1]!=="main"&&!/^(layout|precision|uniform|in|out|flat)\b/.test(c)?m[1]:null;};
  for(let more=true;more;){const n=new Map();for(const c of chunks)for(const w of new Set(c.match(/[A-Za-z_]\w*/g)||[]))n.set(w,(n.get(w)||0)+1);const own=new Map();for(const c of chunks){const k=name(c);if(k)own.set(k,(own.get(k)||0)+1);}
    const k=chunks.filter(c=>{const w=name(c);return !w||n.get(w)>own.get(w);});more=k.length<chunks.length;chunks=k;}
  return chunks.join("\n");}
/* ---- the runs */
const TOUR=`
var _hops: Array = []; var _hop := 0.0
func _tour(dt: float) -> void:
	if not args.has("tour"): return
	if _hops.is_empty(): _hops = Array(str(args.tour).split(";")); _hop = 2.0
	_hop -= dt; play.me.life = play.me.most
	if _hop > 0.0: return
	if _hops.size() == 1: print("TOUR done"); args.erase("tour"); return
	_hop = float(args.get("hop", "2.5")); var p := []; for x in str(_hops.pop_front()).split(","): p.append(int(x))
	print("TOUR ", p); play._enter(p, false); play.host.enter()
`;
const ROUND=`
var _all_: Array = []; var _hop := 0.0; var _went := false
func _sign(b: Node) -> void:                                      # the book of the dead is looked at and then signed by nobody in particular
	await get_tree().create_timer(6.0).timeout
	if is_instance_valid(b): var m: Dictionary = b._made_(); b._leave(); b.done.emit(m)
func _round(dt: float) -> void:
	if not args.has("round") or play.room.is_empty(): return
	play.me.life = play.me.most; play.me.yaw += dt * 2.6; if play.talk: play.talk.tap()
	if play.scene: play.scene.leave()
	if _all_.is_empty() and not _went: _went = true; _all_ = play.Place.names(); _hop = float(args.round)
	_hop -= dt; if _hop > 0.0: return
	if _all_.is_empty(): print("ROUND done"); args.erase("round"); return
	_hop = 3.0; var n: String = _all_.pop_back(); print("ROUND ", n); if n != play.here: play.go_now(n + ".")
`;
const BOTH=`extends Node
func _ready() -> void: var n: Node = load("res://old.gd" if "alone=" in str(JavaScriptBridge.get_interface("Net").args) else "res://main.gd").new(); n.name = "Main"; get_parent().add_child.call_deferred(n)
`;
async function main(){
  const o=Object.fromEntries(process.argv.slice(2).filter(a=>/^\w+=/.test(a)).map(a=>a.split(/=(.*)/s).slice(0,2))),dir=path.resolve(process.argv.slice(2).find(a=>!/^\w+=/.test(a))||path.join(root,"build/web")),tmp=fs.mkdtempSync(path.join(os.tmpdir(),"glsl-")),K=key();
  for(const f of fs.readdirSync(dir))if(f!=="game.json"&&f!=="glsl.json")fs.symlinkSync(path.join(dir,f),path.join(tmp,f));
  const g=JSON.parse(fs.readFileSync(path.join(dir,"game.json"),"utf8"));let marked=0;
  for(const f of g.files){if(f.path.endsWith(".gdshader")&&f.path.startsWith("dark/")){f.text=f.text.replace(/shader_type\s+\w+\s*;/,m=>m+" const float zz_"+f.path.slice(5,-9).replace(/\//g,"_SL_")+" = 1.0;");marked++;}
    if(f.path==="dark/warm.gd"){f.text=f.text.replace(/^const DEAR := \d+/m,"const DEAR := 1000000");if(!f.text.includes("1000000"))throw Error("dark/warm.gd has no DEAR");}      // here all is drawn at once, nothing is kept for a later door
    if(f.path==="main.gd"){f.text=f.text.replace(/^\tplay\.tick\(dt\)$/m,"\tplay.tick(dt); if play: _round(dt)")+ROUND;const b=`_ahead("new"); return\n`;if(!f.text.includes(b))throw Error("main.gd opens no book");f.text=f.text.replace(b,()=>`_ahead("new"); _sign(menu); return\n`);if(!f.text.includes("_round(dt)\n"))throw Error("main.gd has no play.tick(dt)");}
    if(f.path==="main.tscn")f.text=f.text.replace("res://main.gd","res://both.gd");}
  {const t=fs.readFileSync(path.join(root,"tools/old.gd"),"utf8").replace(/^\tplay\.tick\(dt\)$/m,"\tplay.tick(dt); if play: _tour(dt)")+TOUR;if(!t.includes("_tour(dt)\n"))throw Error("tools/old.gd has no play.tick(dt)");g.files.push({path:"old.gd",text:t},{path:"both.gd",text:BOTH});}
  fs.writeFileSync(path.join(tmp,"game.json"),JSON.stringify(g));
  const s=await serve(tmp),b=await browser(),wait=ms=>new Promise(k=>setTimeout(k,ms)),all=new Map(),runs=[],wrong=[];
  const rnd=(n=>()=>(n=(n*16807)%2147483647)/2147483647)(77),ways=(from,to)=>{const l=[];for(let n=from;n<=to;n++)for(let k=0;k<(n<10?2:1);k++)l.push(Array.from({length:n},()=>1+Math.floor(rnd()*3)).join(","));return l.sort(()=>rnd()-.5).join(";");};
  async function run(hash,first){
    const c=await b.newContext({viewport:{width:640,height:300},deviceScaleFactor:1,hasTouch:true,isMobile:true});await c.addInitScript("window.__glslOff=true;window.__slow={cost:0,parallel:false,workers:1,size:30000,keep:true,draw:false}");await c.addInitScript({path:path.join(root,"tools/driver.js")});
    const p=await c.newPage();p.on("crash",()=>console.log("  the page has crashed:",hash.slice(0,40)));let sp={},belief=0,warm=false,done=false,round=false;p.on("console",m=>{const t=m.text(),q=t.match(/^SPOTS (\w+) (.*)/);if(q)sp[q[1]]=Object.fromEntries(JSON.parse(q[2]).map(z=>[z[0],z.slice(1)]));else if(t.startsWith("BELIEF "))belief++;else if(t.startsWith("ROUND done"))round=true;else if(t.startsWith("WARM ")&&/frames/.test(t))warm=true;else if(t==="TOUR done")done=true;else if(/ERROR/.test(t))console.log("  LOG",t.slice(0,300));if(o.say&&/WARM|TOUR/.test(t))console.log("  ",t);});
    const till=async(q,ms)=>{const e=Date.now()+ms;while(Date.now()<e){if(q())return true;await wait(50);}return false;},stage=n=>p.evaluate(n=>{window.__stage=n;},n),tap=async(n)=>{const q=sp.front?.[n];if(q)await p.touchscreen.tap(q[0],q[1]);};
    await p.goto(s.url+"/#info=1&spots=1&report=1&life=99999&bot=walk&"+hash,{waitUntil:"commit"});await p.waitForFunction(()=>window.__up,undefined,{timeout:120000});
    if(first){if(!await till(()=>warm,120000))wrong.push("dark/warm.gd was not done after 120 s");await till(()=>sp.front?.new,20000);await stage(1);await tap("new");
      if(!await till(()=>belief,60000))wrong.push("no game began");await wait(3000);await stage(2);if(!await till(()=>round,200000))wrong.push("not all places were seen");}
    else if(!await till(()=>done,200000))wrong.push("a tour was not done: "+hash.slice(0,40));
    const made=await p.evaluate(()=>window.__drv.src.length),l=await p.evaluate(()=>window.__drv.src.filter(q=>q.drawn||q.s.join("").length<400).map(q=>({...q,first:q.first||[q.t,false,0]}))),n=new Map();
    for(const q of l){let who="";const [x,y]=q.s.map(t=>t.replace(/^.*\bm_zz_(\w+).*\n/gm,(_,w)=>{who=w.replace(/_SL_/g,"/");return "";})),vs=/gl_Position/.test(x)?x:y,fs_=vs===x?y:x,k=vs+"\0"+fs_+"\0"+(q.tf||"");(n.get(k)||n.set(k,[]).get(k)).push([q.first[0],q.gone||1e12]);
      const a=all.get(k)||{v:vs,f:fs_,tf:q.tf,n:who,x:1,g:2,o:1e9};if(first)a.g=Math.min(a.g,q.first[1]?q.first[2]:0);a.o=Math.min(a.o,(first?0:1e7)+q.first[0]);all.set(k,a);}
    for(const [k,l] of n)all.get(k).x=Math.max(all.get(k).x,...l.map(([t])=>l.filter(([a,b])=>a<=t&&t<b).length));                          // so many of them alive at once
    runs.push(made);console.log(`  ${hash.slice(0,40)}: ${made} programs asked for, ${l.length} drawn with, ${all.size} different so far`);await c.close();}
  const tours=[["ranger",1,9,5],["knight",9,27,8]].map(([c,a,z,sd])=>`alone=1&cls=${c}&seed=${sd}&hop=${o.secs||1.8}&tour=${ways(a,z)}`);
  if(o.only)await run(o.only==="0"?"round=8":tours[o.only-1],o.only==="0");else{await run("round=8",true);for(const t of tours)await run(t,false);}          // the first one says what comes when. One after the other: three at once have crashed the browser. only=0|1|2: one of them, for looking for a fault, nothing is written
  if(o.only){console.log(wrong.join("\n"));await b.close();s.close();return;}
  /* ---- the same in short? */
  const src=fs.readFileSync(path.join(root,"web/shaders.js"),"utf8"),pg=await b.newPage();await pg.goto(s.url+"/mesh.js");await pg.evaluate(src);
  for(const [,n,,w] of fs.readFileSync(path.join(root,"dark/warm.gd"),"utf8").matchAll(/"([\w\/]+)": \[(\d), (\d)\]/g))for(const q of all.values())if(q.n===n)q.g=+w;      // everything is warmed before the title here, so the list of dark/warm.gd (DRAWN) says what is needed when
  for(const [,n,w] of fs.readFileSync(path.join(root,"dark/warm.gd"),"utf8").matchAll(/"([\w\/]+)": \[(\d), (\d)\]/g))for(const [bit,many] of [[1,false],[2,true]])if(+w&bit&&![...all.values()].some(q=>q.n===n&&/#define USE_INSTANCING/.test(q.f)===many))wrong.push(n+(many?" as a MultiMesh":" alone")+" is in DRAWN of dark/warm.gd and was never drawn");
  if(wrong.length){await b.close();s.close();fs.rmSync(tmp,{recursive:true});throw Error("the list would not be whole, web/glsl.json stays as it was:\n  "+wrong.join("\n  "));}
  const list=[...all.values()].sort((a,b)=>a.g-b.g||a.o-b.o);let long=0,was=0,is=0;
  for(const q of list){q.h=await pg.evaluate(([a,b,c])=>window.__glsl.hash(a,b,c),[q.v,q.f,q.tf?q.tf.join():""]);let t;try{t=[short(q.v),short(q.f)];}catch(e){t=null;console.log("  not shortened:",q.n,e.message);}
    const say=t&&await pg.evaluate(([l,tf])=>{const g=window.__g||=document.createElement("canvas").getContext("webgl2"),r=l.map(([v,f])=>{const p=g.createProgram();for(const [k,t] of [[g.VERTEX_SHADER,v],[g.FRAGMENT_SHADER,f]]){const s=g.createShader(k);g.shaderSource(s,t);g.compileShader(s);if(!g.getShaderParameter(s,g.COMPILE_STATUS))return "shader: "+g.getShaderInfoLog(s).slice(0,300);g.attachShader(p,s);}
        if(tf)g.transformFeedbackVaryings(p,tf[1],tf[0]);g.linkProgram(p);if(!g.getProgramParameter(p,g.LINK_STATUS))return "link: "+g.getProgramInfoLog(p).slice(0,300);const o=[],n=k=>g.getProgramParameter(p,k);for(let i=0;i<n(g.ACTIVE_UNIFORMS);i++){const u=g.getActiveUniform(p,i);o.push(u.name+u.size+"t"+u.type);}for(let i=0;i<n(g.ACTIVE_ATTRIBUTES);i++){const u=g.getActiveAttrib(p,i);o.push(u.name+u.type+"@"+g.getAttribLocation(p,u.name));}
        for(let i=0;i<n(g.ACTIVE_UNIFORM_BLOCKS);i++)o.push(g.getActiveUniformBlockName(p,i)+g.getActiveUniformBlockParameter(p,i,g.UNIFORM_BLOCK_DATA_SIZE));g.deleteProgram(p);return o.sort().join();});return r[0]===r[1]?"":r;},[[[q.v,q.f],t],q.tf]);
    if(!t||say){long++;if(say)console.log("  other in short:",q.n,JSON.stringify(say).slice(0,700));t=[q.v,q.f];}was+=q.v.length+q.f.length;is+=t[0].length+t[1].length;q.t=t;}
  await b.close();s.close();fs.rmSync(tmp,{recursive:true});
  /* ---- small: every line once, a text = runs of lines */
  const lines=[],no=new Map(),texts=[],tn=new Map(),text=t=>{if(tn.has(t))return tn.get(t);const r=[];for(const l of t.split("\n")){let i=no.get(l);if(i===undefined){i=lines.length;no.set(l,i);lines.push(l);}const n=r.length;if(n&&r[n-2]+r[n-1]===i)r[n-1]++;else r.push(i,1);}texts.push(r);tn.set(t,texts.length-1);return texts.length-1;};
  const programs=list.map(q=>({h:q.h,n:q.n||undefined,i:/#define USE_INSTANCING/.test(q.f)?1:undefined,p:/#define MODE_RENDER_DEPTH/.test(q.f)?"depth":/#define USE_ADDITIVE_LIGHTING/.test(q.f)?"add":undefined,g:q.g,x:q.x>1?q.x:undefined,v:text(q.t[0]),f:text(q.t[1]),tf:q.tf||undefined}));
  const d=zlib.deflateSync(JSON.stringify({build:K,lines,texts,programs}),{level:9});fs.writeFileSync(at,JSON.stringify({build:K,d:d.toString("base64")}));
  console.log(`web/glsl.json ${(fs.statSync(at).size/1024).toFixed(0)}K: ${list.length} programs (${[0,1,2].map(g=>list.filter(q=>q.g===g).length+[" title"," first room"," later"][g]).join(", ")}), ${(was/1e6).toFixed(1)} MB of text shortened to ${(is/1e6).toFixed(2)}, ${long} kept long; ${marked} shaders marked`);}
if(process.argv[1]&&path.resolve(process.argv[1])===path.join(root,"tools/shaders.mjs"))main().then(()=>process.exit(0),e=>{console.error(e);process.exit(1);});
