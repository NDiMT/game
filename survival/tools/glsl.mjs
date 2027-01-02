#!/usr/bin/env node
// node tools/glsl.mjs <capture.json> [all=1] [sort=ops|name]     how heavy the shaders of the page are for a driver. Needs cpp, glslangValidator and spirv-opt (apt: glslang-tools spirv-tools).
// The capture: {p: [{src: [fragment, vertex], drawn, ms, first}]} from node tools/glsl.mjs run <built page> <out.json> [seconds] ["&new=1&bot=day&seed=5"]
//   text   letters left behind the preprocessor (both halves)      ops   instructions left when an optimiser has put every function in its place and thrown away what is not used: near to what a phone's driver chews on
//   Four programs of every spatial shader are made and never drawn (the engine's own first set: no "#define DISABLE_LIGHT_OMNI"): they are counted, not listed.
import fs from "node:fs";import path from "node:path";import os from "node:os";import {execFileSync} from "node:child_process";
const root=path.resolve(import.meta.dirname,"..");
if(process.argv[2]==="run"){
	const {serve,browser}=await import("./lib.mjs"),[,,,dir,out,secs="45",url="&new=1&bot=day&seed=5"]=process.argv;
	const s=await serve(path.resolve(dir)),b=await browser(),c=await b.newContext({viewport:{width:844,height:390},deviceScaleFactor:1,hasTouch:true,isMobile:true}),p=await c.newPage();
	await p.addInitScript(()=>{const L=window.__D={n:0,p:[]},P=WebGL2RenderingContext.prototype,o={};for(const k of["shaderSource","attachShader","useProgram","drawElements","drawArrays","drawElementsInstanced","drawArraysInstanced","getProgramParameter"])o[k]=P[k];
		const sh=new WeakMap(),pr=new WeakMap();let cur=null;
		P.shaderSource=function(a,t){sh.set(a,t);return o.shaderSource.call(this,a,t);};P.attachShader=function(a,x){let l=pr.get(a);if(!l){l={i:L.n++,src:[],drawn:0,ms:0,t:Math.round(performance.now())};pr.set(a,l);L.p.push(l);}l.src.push(sh.get(x)||"");return o.attachShader.call(this,a,x);};
		P.getProgramParameter=function(a,k){const t=performance.now(),r=o.getProgramParameter.call(this,a,k),l=pr.get(a);if(l&&k===this.LINK_STATUS)l.ms+=performance.now()-t;return r;};
		P.useProgram=function(a){cur=a?pr.get(a):null;return o.useProgram.call(this,a);};
		for(const k of["drawElements","drawArrays","drawElementsInstanced","drawArraysInstanced"])P[k]=function(...a){if(cur){cur.drawn++;cur.first??=Math.round(performance.now());}return o[k].apply(this,a);};});
	p.on("console",m=>{if(/WARM|SCRIPT|ERR|SHADER/.test(m.text()))console.log("LOG",m.text().slice(0,300));});
	await p.goto(s.url+"/?x#info=1"+url);await p.waitForFunction(()=>window.__up,undefined,{timeout:120000});console.log("title after",await p.evaluate(()=>Math.round(performance.now())),"ms");
	await p.waitForTimeout(secs*1000);fs.writeFileSync(out,JSON.stringify(await p.evaluate(()=>window.__D)));await p.screenshot({path:out+".png"});await b.close();s.close();process.argv[2]=out;
}
// node tools/glsl.mjs lone [only=thing,water]     every 3D shader of the game drawn once by the engine in a window (tools/lone.gd): 20 s, no page to build
if(process.argv[2]==="lone"){
	const t=fs.mkdtempSync(path.join(os.tmpdir(),"lone")),only=process.argv.find(a=>a.startsWith("only="))||"",p=[];fs.mkdirSync(t+"/x");
	try{execFileSync(path.join(root,"tools/shot.sh"),["tools/lone.tscn","200x100",only].filter(Boolean),{env:{...process.env,TIME:"100",XDG_DATA_HOME:t,XDG_CONFIG_HOME:t,XDG_CACHE_HOME:t,MESA_SHADER_CACHE_DISABLE:"true",MESA_SHADER_CAPTURE_PATH:t+"/x"},stdio:["ignore","inherit","inherit"]});}catch{}      // it says nothing when all is well, and grep takes that for a fault
	for(const f of fs.readdirSync(t+"/x")){const s=fs.readFileSync(path.join(t,"x",f),"utf8"),at=k=>(s.split(`[${k} shader]\n`)[1]||"").split(/^\[(?:vertex|fragment|test)/m)[0],F=at("fragment");if(/#define DISABLE_LIGHT_OMNI/.test(F)&&/#define BASE_PASS/.test(F))p.push({src:[F,at("vertex")],drawn:1,ms:0});}
	process.argv[2]=path.join(t,"lone.json");fs.writeFileSync(process.argv[2],JSON.stringify({p}));console.log(process.argv[2]);}
const o=Object.fromEntries(process.argv.slice(3).filter(a=>/^\w+=/.test(a)).map(a=>a.split("="))),D=JSON.parse(fs.readFileSync(process.argv[2],"utf8")),tmp=fs.mkdtempSync(path.join(os.tmpdir(),"glsl"));
// whose program: the file of picture/ (or another part) whose uniforms and varyings it has
const files={},inc=t=>t.replace(/\/\/.*$/gm,"").replace(/^\s*#include "res:\/\/([^"]+)"/gm,(_,f)=>inc(fs.readFileSync(path.join(root,f),"utf8")));(function walk(d){for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true}))if(f.isDirectory())walk(d+"/"+f.name);else if(f.name.endsWith(".gdshader")){
	const t=inc(fs.readFileSync(path.join(root,d,f.name),"utf8")),all=[];for(const m of t.matchAll(/(global )?\b(uniform|varying)\s+((?:flat|highp|lowp|mediump)\s+)*(\w+)\s+(\w+)/g))if(!m[1]&&(m[2]==="varying"||!/sampler/.test(m[4])))all.push((m[2]==="varying"?"v ":"u ")+m[5]);files[f.name.slice(0,-9)]=all.sort().join();}})("picture");
const mine=(F)=>{const u=(F.match(/uniform MaterialUniforms[^{]*\{([^}]*)\}/)||["",""])[1],a=[...u.matchAll(/\bm_(\w+)(?:\[\w+\])?\s*;/g)].map(m=>"u "+m[1]).filter(n=>n!=="u d_time"&&!n.startsWith("u g_")),v=[...F.matchAll(/^(?:flat )?in (?:flat )?(?:highp |mediump |lowp )?\w+ m_(\w+)/gm)].map(m=>"v "+m[1]);return [...new Set([...a,...v])].sort().join();};
const pp=t=>execFileSync("cpp",["-P","-w","-undef","-x","c","-"],{input:t.replace(/^#(version|extension).*$/gm,""),encoding:"utf8",maxBuffer:1<<26}).replace(/[ \t]+/g," ");
const spv=(t,e)=>{const f=path.join(tmp,"a."+e);try{fs.writeFileSync(f,(/^precision/m.test(t)&&!/sampler2D.*2DMS/.test(t)&&process.argv[2].includes("lone.json")?"#version 450":"#version 310 es")+"\n#define gl_VertexID gl_VertexIndex\n#define gl_InstanceID gl_InstanceIndex\n"+t.replace(/^precision highp sampler3D;$/m,m=>m).replace(/layout\(std140\) uniform/g,"layout(std140) uniform"));execFileSync("glslangValidator",["-R","-V","--amb","--aml",f,"-o",f+".spv"],{stdio:"pipe"});execFileSync("spirv-opt",["-O",f+".spv","-o",f+".o"],{stdio:"pipe"});
	return execFileSync("spirv-dis",["--raw-id","--no-header",f+".o"],{encoding:"utf8",maxBuffer:1<<26}).split("\n").filter(l=>!/Op(Name|MemberName|Decorate|MemberDecorate|Type|Constant|Source|Variable|Capability|ExtInst|Memory|Entry|Execution|String|Line)/.test(l)||/OpExtInst /.test(l)).length;}catch(x){return -1-(String(x.stdout||x).split("\n").find(l=>/ERROR/.test(l))||"").length*0;}};
const seen={},rows=[];let engine=0,never=0;
for(const x of D.p){const f=x.src.find(t=>!/gl_Position/.test(t))||"",v=x.src.find(t=>/gl_Position/.test(t))||"",scene=/#define (BASE_PASS|MODE_RENDER_DEPTH)/.test(f);
	if(scene&&!/#define DISABLE_LIGHT_OMNI/.test(f)&&!x.drawn){never++;continue;}
	const F=pp(f),V=pp(v),key=F+"|"+V,me=mine(F),name=me?Object.keys(files).filter(n=>files[n]===me).join("/")||"?"+me.slice(0,20):"engine";
	if(!scene&&name==="engine"){engine++;if(!o.all)continue;}
	rows.push({name:name+(scene?/#define MODE_RENDER_DEPTH/.test(f)?" depth":"":"")+(/#define USE_INSTANCING/.test(f)?" many":""),text:F.length+V.length,fo:spv(F,"frag"),vo:spv(V,"vert"),drawn:x.drawn,ms:Math.round(x.ms),first:x.first,twice:seen[key]});seen[key]=1;}
rows.sort((a,b)=>o.sort==="name"?a.name<b.name?-1:1:b.fo+b.vo-a.fo-a.vo);
console.log("shader".padEnd(28),"  text  ops frag  ops vert  drawn  ms  first");for(const r of rows)console.log(r.name.padEnd(28),String(r.text).padStart(6),String(r.fo).padStart(9),String(r.vo).padStart(9),String(r.drawn).padStart(6),String(r.ms).padStart(4),r.first??"-",r.twice?"twice":"");
const sum=k=>rows.reduce((a,r)=>a+Math.max(0,r[k]),0);console.log(`${D.p.length} programs: ${never} never drawn, ${engine} of the engine, ${rows.length} of ours: text ${sum("text")}, ops ${sum("fo")+sum("vo")}`);fs.rmSync(tmp,{recursive:true});
