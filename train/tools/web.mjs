#!/usr/bin/env node
// node tools/web.mjs [folder=build/web] [glsl=keep|new] [relay=wss://...]      the web page of the game: engine (two words of its script changed) + the project in game.json. glsl=keep: for trying, 6 s; without it web/glsl.json is written anew when a shader has changed (tools/shaders.mjs, about a minute).
// The engine comes from the export template web_nothreads_release.zip (GODOT_TPL=path to it, else the installed templates).
import fs from "node:fs";import path from "node:path";import os from "node:os";import zlib from "node:zlib";import {execFileSync} from "node:child_process";import {pack,fold,root,settle} from "./pack.mjs";import * as programs from "./shaders.mjs";
const args=process.argv.slice(2),o=Object.fromEntries(args.filter(a=>/^\w+=/.test(a)).map(a=>a.split(/=(.*)/s).slice(0,2))),out=path.resolve(args.find(a=>!/^\w+=/.test(a))||path.join(root,"build/web"));
const tpl=process.env.GODOT_TPL||path.join(os.homedir(),".local/share/godot/export_templates/4.8.stable/web_nothreads_release.zip");
const files=pack();settle(files,o);fs.mkdirSync(out,{recursive:true});fs.writeFileSync(path.join(root,"build/.gdignore"),"");
const names={"godot.wasm":"index.wasm","godot.js":"index.js","godot.audio.worklet.js":"index.audio.worklet.js","godot.audio.position.worklet.js":"index.audio.position.worklet.js"};
for(const [a,b] of Object.entries(names))if(!fs.existsSync(path.join(out,b))||fs.statSync(path.join(out,b)).mtimeMs<fs.statSync(tpl).mtimeMs)fs.writeFileSync(path.join(out,b),execFileSync("unzip",["-p",tpl,a],{maxBuffer:1<<27}));
const game=fold(files);fs.writeFileSync(path.join(out,"game.json"),game);for(const f of ["shaders.js","keep.js","mesh.js"])fs.copyFileSync(path.join(root,"web",f),path.join(out,f));
const put=(s,a,b)=>{if(!s.includes(a))throw Error("nothing to change: "+a);return s.replace(a,()=>b);};
fs.writeFileSync(path.join(out,"index.html"),put(fs.readFileSync(path.join(root,"web/index.html"),"utf8"),"SIZE={wasm:0,game:0};/*SIZES*/",`SIZE={wasm:${fs.statSync(path.join(out,"index.wasm")).size},game:${Buffer.byteLength(game)}};`));
// Two words of the engine's script: where a finger is and how far the mouse went is asked of the page (window.Lie in web/index.html), which may have turned the picture.
const js=path.join(out,"index.js");let eng=fs.readFileSync(js,"utf8");
if(!eng.includes("Lie.at(")){eng=put(eng,"computePosition:function(evt,rect){","computePosition:function(evt,rect){if(window.Lie)return Lie.at(evt,rect,GodotConfig.canvas);");
  eng=put(eng,"const rel_pos_x=evt.movementX*rw;const rel_pos_y=evt.movementY*rh;","const by=window.Lie?Lie.by(evt):[evt.movementX,evt.movementY];const rel_pos_x=by[0]*rw;const rel_pos_y=by[1]*rh;");fs.writeFileSync(js,eng);}
if(o.glsl!=="keep"&&(o.glsl==="new"||!programs.fresh())){console.log("shaders have changed: tools/shaders.mjs writes down the programs");execFileSync(process.execPath,[path.join(root,"tools/shaders.mjs"),out],{stdio:"inherit",timeout:900000});}
const fits=programs.fresh();if(!fits&&o.glsl!=="keep")throw Error("web/glsl.json does not fit the shaders (were they changed while it was written?): build again");
if(fs.existsSync(programs.at))fs.copyFileSync(programs.at,path.join(out,"glsl.json"));
let gz=0;const kb=n=>(n/1024).toFixed(0)+"K";for(const f of ["index.html","shaders.js","keep.js","mesh.js","glsl.json","game.json"].filter(f=>fs.existsSync(path.join(out,f)))){const b=fs.readFileSync(path.join(out,f)),z=zlib.gzipSync(b,{level:9}).length;gz+=z;console.log(`  ${f} ${kb(b.length)}, gzipped ${kb(z)}`);}
const w=fs.readFileSync(path.join(out,"index.wasm"));console.log(`${out}: ${files.length} files in the game; all but the engine gzipped ${kb(gz)}; engine ${kb(w.length)}, gzipped ${kb(zlib.gzipSync(w).length)}`);
if(!fits)console.log("\n  !!! web/glsl.json is OLD (glsl=keep): this page is for trying, not for players.\n");
