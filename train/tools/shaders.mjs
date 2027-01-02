#!/usr/bin/env node
// node tools/shaders.mjs [page folder=build/web] [secs=1.8] [say=1]     which programs the graphics chip needs, written down from real runs of the built page: web/glsl.json, which tools/web.mjs puts beside the page and web/shaders.js gives to the driver while the game is on its way.
// tools/web.mjs runs it by itself when a shader has changed (key() below); it takes one to three minutes. Nothing is drawn (tools/driver.js), so it goes fast.
//   kept:   only programs with which something was drawn (and the tiny one with which the engine's outer script turns the picture over: it asks for it at once and would wait behind all others). Each .gdshader gets a constant with its name while this runs, so it is known whose a program is; the line is taken out again.
//   form:   {build, d: deflated {lines, texts: [[first line, how many, ...]], programs: [{h: number of the engine's text (web/shaders.js hash), n: "beasts/flesh", i: 1 as MultiMesh, p: pass, g: 0 title | 2 after it, x: how many at once, v f: texts, tf}]}}
//   The texts are shortened: conditions of the preprocessor carried out, comments and functions nobody calls left out. Each pair is made here in both forms and must have the same uniforms, blocks and inputs, else the long one is kept.
import fs from "node:fs";import path from "node:path";import os from "node:os";import zlib from "node:zlib";import crypto from "node:crypto";import {serve,browser,root} from "./lib.mjs";import {fold,unfold,parts} from "./pack.mjs";
const walk=(d,l=[])=>{for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true})){const p=d+"/"+f.name;if(f.isDirectory()){if(!/tools|bake|sdf/.test(f.name))walk(p,l);}else if(/\.gdshader(inc)?$/.test(p))l.push(p);}return l;};
export function key(){const h=crypto.createHash("sha1");for(const f of [...parts.flatMap(d=>walk(d)).sort(),"picture/picture.gd","project.godot","tools/shaders.mjs","web/shaders.js"])h.update(f).update(fs.readFileSync(path.join(root,f)));return h.digest("hex").slice(0,16);}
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
/* ---- the runs: the whole game goes once past the eye, everything is drawn with that can be: hours, weather, seasons, ghost of a building, the pages. A new shader that is not drawn by this is not in the list: add it to TOUR, and to picture.gd warm_begin() */
const TOUR="wait 1; fill doorknob; to gun0; act; wait .3; aim 90 .3; wait .5; swing; wait .5; x host._hole(Vector3(0,1.2,1), 8.0); x S.fires.append([99,1.0,1.0,5.0]); foe sower l 2; foe badger r; wait 2; say TOURED";
async function main(){
  const o=Object.fromEntries(process.argv.slice(2).filter(a=>/^\w+=/.test(a)).map(a=>a.split(/=(.*)/s).slice(0,2))),dir=path.resolve(process.argv.slice(2).find(a=>!/^\w+=/.test(a))||path.join(root,"build/web")),tmp=fs.mkdtempSync(path.join(os.tmpdir(),"glsl-")),K=key();
  for(const f of fs.readdirSync(dir))if(f!=="game.json"&&f!=="glsl.json")fs.symlinkSync(path.join(dir,f),path.join(tmp,f));
  const g=unfold(fs.readFileSync(path.join(dir,"game.json"),"utf8")),mine=[];
  for(const f of g)if(f.path.endsWith(".gdshader")){mine.push(f.path.slice(0,-9));f.data=Buffer.from(f.data.toString().replace(/shader_type\s+\w+\s*;/,m=>m+" const float zz_"+f.path.slice(0,-9).replace(/\//g,"_SL_")+" = 1.0;"));}const marked=mine.length;
  fs.writeFileSync(path.join(tmp,"game.json"),fold(g));
  const s=await serve(tmp),b=await browser(),wait=ms=>new Promise(k=>setTimeout(k,ms)),all=new Map(),wrong=[];
  async function run(hash,first){
    const c=await b.newContext({viewport:{width:640,height:300},deviceScaleFactor:1,hasTouch:true,isMobile:true});await c.addInitScript("window.__glslOff=true;window.__slow={cost:0,parallel:false,workers:1,size:30000,keep:true,draw:false}");await c.addInitScript({path:path.join(root,"tools/driver.js")});
    const p=await c.newPage();let done=false;p.on("crash",()=>console.log("  the page has crashed"));p.on("console",m=>{const t=m.text();if(t.includes("SAY TOURED"))done=true;else if(/ERROR/.test(t))console.log("  LOG",t.slice(0,300));if(o.say)console.log("  ",t.slice(0,200));});
    await p.goto(s.url+"/#dry=1&mute=1&tier=low&seed=5&"+hash,{waitUntil:"commit"});await p.waitForFunction(()=>window.__up,undefined,{timeout:120000});const e=Date.now()+60000;while(!done&&Date.now()<e)await wait(60);if(!done)wrong.push("the tour was not done: "+hash.slice(0,60));
    const made=await p.evaluate(()=>window.__drv.src.length),l=await p.evaluate(()=>window.__drv.src.filter(q=>q.drawn||q.s.join("").length<400).map(q=>({...q,first:q.first||[q.t,false,0]}))),n=new Map();
    for(const q of l){let who="";const [x,y]=q.s.map(t=>t.replace(/^.*\bm_zz_(\w+).*\n/gm,(_,w)=>{who=w.replace(/_SL_/g,"/");return "";})),vs=/gl_Position/.test(x)?x:y,fs_=vs===x?y:x,k=vs+"\0"+fs_+"\0"+(q.tf||"");(n.get(k)||n.set(k,[]).get(k)).push([q.first[0],q.gone||1e12]);
      const a=all.get(k)||{v:vs,f:fs_,tf:q.tf,n:who,x:1,g:2,o:1e9};a.g=Math.min(a.g,q.first[1]?2:0);a.o=Math.min(a.o,(first?0:1e7)+q.first[0]);all.set(k,a);}
    for(const [k,l] of n)all.get(k).x=Math.max(all.get(k).x,...l.map(([t])=>l.filter(([a,b])=>a<=t&&t<b).length));                          // so many of them alive at once
    console.log(`  ${hash.slice(0,40)}: ${made} programs asked for, ${l.length} drawn with, ${all.size} different so far`);await c.close();}
  await run("new=1&fight=first_furrow&god=1&do="+encodeURIComponent(TOUR),true);for(const [f,t] of [["the_cutting&feat=tunnel",3],["long_bridge&feat=bridge",4],["telegraph_bend&feat=bend",3],["aunt_thresher",5]])await run("new=1&god=1&fight="+f+"&do="+encodeURIComponent("wait "+t+"; say TOURED"),false);
  const late=[...all.values()].filter(q=>q.g===2);if(late.length)console.log("  drawn for the first time AFTER the title (picture.gd warm_begin() should draw them):",late.map(q=>(q.n||"engine")+(/#define USE_INSTANCING/.test(q.f)?" many":" one")).join(", "));
  const code=parts.flatMap(function f(d){return fs.readdirSync(path.join(root,d),{withFileTypes:true}).flatMap(x=>x.isDirectory()?f(d+"/"+x.name):/\.gd$/.test(x.name)?[fs.readFileSync(path.join(root,d,x.name),"utf8")]:[]);}).join("\n"),idle=n=>{const k=n.split("/").pop();return !code.includes(k+".gdshader\"")&&!(n.startsWith("picture/")&&code.includes('"'+k+'"'));};   // a shader that no script names yet: somebody is still at it
  for(const n of mine)if(![...all.values()].some(q=>q.n===n))idle(n)?console.log("  (nobody uses "+n+" yet)"):wrong.push(n+" was never drawn");
  for(const n of mine){const k=[...all.values()].filter(q=>q.n===n).length;if(k>1)console.log("  "+n+" is "+k+" programs: it is drawn in more than one way");}
  const src=fs.readFileSync(path.join(root,"web/shaders.js"),"utf8"),pg=await b.newPage();await pg.goto(s.url+"/keep.js");await pg.evaluate(src);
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
  console.log(`web/glsl.json ${(fs.statSync(at).size/1024).toFixed(0)}K: ${list.length} programs (${[0,1,2].map(g=>list.filter(q=>q.g===g).length+[" title"," -"," later"][g]).join(", ")}), ${(was/1e6).toFixed(1)} MB of text shortened to ${(is/1e6).toFixed(2)}, ${long} kept long; ${marked} shaders marked`);}
if(process.argv[1]&&path.resolve(process.argv[1])===path.join(root,"tools/shaders.mjs"))main().then(()=>process.exit(0),e=>{console.error(e);process.exit(1);});
