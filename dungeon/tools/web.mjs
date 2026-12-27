#!/usr/bin/env node
// node tools/web.mjs [folder]   the web page of the game: untouched engine + the project as text in game.json. Default build/web.
// The engine comes from the export template web_nothreads_release.zip (GODOT_TPL=path to it, else the installed templates).
import fs from "node:fs";import path from "node:path";import os from "node:os";import {fileURLToPath} from "node:url";import {execFileSync} from "node:child_process";
const root=path.join(path.dirname(fileURLToPath(import.meta.url)),".."),out=path.resolve(process.argv[2]||path.join(root,"build/web"));
const tpl=process.env.GODOT_TPL||path.join(os.homedir(),".local/share/godot/export_templates/4.8.stable/web_nothreads_release.zip");
const SKIP=new Set([".godot","build","tests","server","web",".git"]),TEXT=/\.(gd|tscn|tres|gdshader|gdshaderinc|json|txt|godot)$/,BIN=/\.(bin|png|wav|ogg)$/;
const DEV=/^dark\/(.*\/)?((tools|bake|sdf)(\/|$)|\w*(stage|try|scene|proof|test)\.(gd|tscn)$)|^dark\/pack\.bin$/;       // what only makes the dark look, not the game
const files=[];
(function walk(d){for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true})){const p=path.posix.join(d,f.name);if(DEV.test(p))continue;
  if(f.isDirectory()){if(!SKIP.has(f.name)&&p!=="art/sdf"&&p!=="tools")walk(p);}
  else if(TEXT.test(p)){let t=fs.readFileSync(path.join(root,p),"utf8");files.push({path:p,text:t});}
  else if(BIN.test(p))files.push({path:p,b64:fs.readFileSync(path.join(root,p)).toString("base64")});}})("");
// the meshes of dark/*/mesh as the engine keeps them (dark/pack.gd): the .json files go without their bodies then. Without a godot at hand they go as they are, and the page reads them slowly
const bin=path.join(os.tmpdir(),`pack-${process.pid}.bin`);
try{execFileSync(process.env.GODOT||"godot",["--headless","--path",root,"-s","dark/tools/pack.gd","--","out="+bin],{stdio:"pipe",timeout:300000});}catch(e){console.log("no dark/pack.bin: "+e.message.split("\n")[0]);}
if(fs.existsSync(bin)){files.push({path:"dark/pack.bin",b64:fs.readFileSync(bin).toString("base64")});fs.unlinkSync(bin);
  for(const f of files)if(/^dark\/(?!nave|rooms)\w+\/mesh\/\w+\.json$/.test(f.path))f.text=JSON.stringify(JSON.parse(f.text),(k,v)=>k==="d"&&typeof v==="string"?undefined:v);}
fs.mkdirSync(out,{recursive:true});
const names={"godot.wasm":"index.wasm","godot.js":"index.js","godot.audio.worklet.js":"index.audio.worklet.js","godot.audio.position.worklet.js":"index.audio.position.worklet.js"};
for(const [a,b] of Object.entries(names))if(!fs.existsSync(path.join(out,b))||fs.statSync(path.join(out,b)).mtimeMs<fs.statSync(tpl).mtimeMs)fs.writeFileSync(path.join(out,b),execFileSync("unzip",["-p",tpl,a],{maxBuffer:1<<27}));
fs.writeFileSync(path.join(out,"game.json"),JSON.stringify({wasm:fs.statSync(path.join(out,"index.wasm")).size,files}));
fs.copyFileSync(path.join(root,"web/index.html"),path.join(out,"index.html"));
console.log(`${out}: ${files.length} files, game.json ${(fs.statSync(path.join(out,"game.json")).size/1024).toFixed(0)}K, engine ${(fs.statSync(path.join(out,"index.wasm")).size/1048576).toFixed(1)}M`);
