#!/usr/bin/env node
// node tools/web.mjs [folder] [relay=wss://...] [glsl=new|keep]   the web page of the game: the engine (two words of its script changed, see below) + the project in game.json. Default build/web.
// game.json: {files: [{path, text | b64}], meshes: b64 of the deflated stream that web/mesh.js unfolds}. What goes in: tools/pack.mjs. The pictures and letters of the loading page (web/bake.py) go into index.html itself, so that they stand at once.
// The engine comes from the export template web_nothreads_release.zip (GODOT_TPL=path to it, else the installed templates).
import fs from "node:fs";import path from "node:path";import os from "node:os";import zlib from "node:zlib";import {execFileSync} from "node:child_process";import {pack,root,settle} from "./pack.mjs";import * as programs from "./shaders.mjs";
const args=process.argv.slice(2),o=Object.fromEntries(args.filter(a=>/^\w+=/.test(a)).map(a=>a.split(/=(.*)/s).slice(0,2))),out=path.resolve(args.find(a=>!/^\w+=/.test(a))||path.join(root,"build/web"));
const tpl=process.env.GODOT_TPL||path.join(os.homedir(),".local/share/godot/export_templates/4.8.stable/web_nothreads_release.zip");
const {files,folded}=pack();settle(files,o);fs.mkdirSync(out,{recursive:true});
files.push({path:".godot/global_script_class_cache.cfg",data:Buffer.from("list=[]\n"),text:true});      // the engine asks for it and complains
const names={"godot.wasm":"index.wasm","godot.js":"index.js","godot.audio.worklet.js":"index.audio.worklet.js","godot.audio.position.worklet.js":"index.audio.position.worklet.js"};
for(const [a,b] of Object.entries(names))if(!fs.existsSync(path.join(out,b))||fs.statSync(path.join(out,b)).mtimeMs<fs.statSync(tpl).mtimeMs)fs.writeFileSync(path.join(out,b),execFileSync("unzip",["-p",tpl,a],{maxBuffer:1<<27}));
const game=JSON.stringify({files:files.map(f=>f.text?{path:f.path,text:f.data.toString()}:{path:f.path,b64:f.data.toString("base64")}),meshes:zlib.deflateSync(folded,{level:9}).toString("base64")});
fs.writeFileSync(path.join(out,"game.json"),game);for(const f of ["mesh.js","shaders.js","keep.js"])fs.copyFileSync(path.join(root,"web",f),path.join(out,f));
const put=(s,a,b)=>{if(!s.includes(a))throw Error("web/index.html has no "+a);return s.replace(a,()=>b);},uri=(f,t)=>`data:${t};base64,`+fs.readFileSync(path.join(root,"web",f)).toString("base64");
let html=fs.readFileSync(path.join(root,"web/index.html"),"utf8");html=put(html,"SIZE={wasm:0,game:0};/*SIZES*/",`SIZE={wasm:${fs.statSync(path.join(out,"index.wasm")).size},game:${Buffer.byteLength(game)}};`);
html=put(html,"url(room.webp)",`url(${uri("room.webp","image/webp")})`);html=put(html,"url(letters.woff2)",`url(${uri("letters.woff2","font/woff2")})`);html=put(html,'src="title.webp"',`src="${uri("title.webp","image/webp")}"`);
fs.writeFileSync(path.join(out,"index.html"),html);
// Two words of the engine's script: where a finger is and how far the mouse went is asked of the page (window.Lie in web/index.html), which may have turned the picture.
const js=path.join(out,"index.js");let eng=fs.readFileSync(js,"utf8");
if(!eng.includes("Lie.at(")){eng=put(eng,"computePosition:function(evt,rect){","computePosition:function(evt,rect){if(window.Lie)return Lie.at(evt,rect,GodotConfig.canvas);");
  eng=put(eng,"const rel_pos_x=evt.movementX*rw;const rel_pos_y=evt.movementY*rh;","const by=window.Lie?Lie.by(evt):[evt.movementX,evt.movementY];const rel_pos_x=by[0]*rw;const rel_pos_y=by[1]*rh;");fs.writeFileSync(js,eng);}
// The programs for the graphics chip, known beforehand: written down again when a shader has changed (glsl=keep: not now, glsl=new: in any case).
if(o.glsl!=="keep"&&(o.glsl==="new"||!programs.fresh())){console.log("shaders have changed: tools/shaders.mjs writes down the programs");execFileSync(process.execPath,[path.join(root,"tools/shaders.mjs"),out],{stdio:"inherit",timeout:900000});}
const fits=programs.fresh();if(!fits&&o.glsl!=="keep")throw Error("web/glsl.json does not fit the shaders (were they changed while it was written?): build again");
if(fs.existsSync(programs.at))fs.copyFileSync(programs.at,path.join(out,"glsl.json"));
let raw=0,gz=0;const kb=n=>(n/1024).toFixed(0)+"K";for(const f of ["index.html","mesh.js","shaders.js","glsl.json","game.json"].filter(f=>fs.existsSync(path.join(out,f)))){const b=fs.readFileSync(path.join(out,f)),z=zlib.gzipSync(b,{level:9}).length;raw+=b.length;gz+=z;console.log(`  ${f} ${kb(b.length)}, gzipped ${kb(z)}`);}
const w=fs.readFileSync(path.join(out,"index.wasm"));console.log(`${out}: ${files.length+1} files in the game; all but the engine ${kb(raw)}, gzipped ${kb(gz)}; engine ${kb(w.length)}, gzipped ${kb(zlib.gzipSync(w).length)}`);
if(!fits)console.log("\n  !!! web/glsl.json is OLD (glsl=keep): what has changed since freezes the picture or comes late. This page is for trying, not for players: build it again without glsl=keep.\n");
