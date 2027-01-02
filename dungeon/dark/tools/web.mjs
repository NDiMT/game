// node dark/tools/web.mjs <folder>   the proof of the dark look as a web page, made as tools/web.mjs makes the game: untouched engine + the project as readable files in game.json.
// Only dark/, core/files.gd and project.godot go in; the page is web/index.html as it is. dark/proof.tscn is the first scene.
import fs from "node:fs";import path from "node:path";import os from "node:os";import {fileURLToPath} from "node:url";import {execFileSync} from "node:child_process";
const root=path.join(path.dirname(fileURLToPath(import.meta.url)),"../.."),out=path.resolve(process.argv[2]);
const tpl=process.env.GODOT_TPL||path.join(os.homedir(),".local/share/godot/export_templates/4.8.stable/web_nothreads_release.zip");
const TEXT=/\.(gd|tscn|gdshader|gdshaderinc|json)$/,BIN=/\.bin$/,SKIP=/(^|\/)(tools|bake|sdf)$|(^|\/)(stage|try)\./,files=[];
const add=(p,t)=>files.push(BIN.test(p)?{path:p,b64:fs.readFileSync(path.join(root,p)).toString("base64")}:{path:p,text:t??fs.readFileSync(path.join(root,p),"utf8")});
(function walk(d){for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true})){const p=path.posix.join(d,f.name);if(SKIP.test(p))continue;if(f.isDirectory())walk(p);else if(TEXT.test(p)||BIN.test(p))add(p);}})("dark");
add("core/files.gd");add("project.godot",fs.readFileSync(path.join(root,"project.godot"),"utf8").replace(/^run\/main_scene=.*$/m,'run/main_scene="res://dark/proof.tscn"'));
fs.mkdirSync(out,{recursive:true});
for(const [a,b] of Object.entries({"godot.wasm":"index.wasm","godot.js":"index.js","godot.audio.worklet.js":"index.audio.worklet.js","godot.audio.position.worklet.js":"index.audio.position.worklet.js"}))if(!fs.existsSync(path.join(out,b)))fs.writeFileSync(path.join(out,b),execFileSync("unzip",["-p",tpl,a],{maxBuffer:1<<27}));
fs.writeFileSync(path.join(out,"game.json"),JSON.stringify({wasm:fs.statSync(path.join(out,"index.wasm")).size,files}));fs.copyFileSync(path.join(root,"web/index.html"),path.join(out,"index.html"));
console.log(`${out}: ${files.length} files, game.json ${(fs.statSync(path.join(out,"game.json")).size/1024).toFixed(0)}K, engine ${(fs.statSync(path.join(out,"index.wasm")).size/1048576).toFixed(1)}M`);
