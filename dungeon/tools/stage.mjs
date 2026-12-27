#!/usr/bin/env node
// node tools/stage.mjs <new or old stage folder> [relay=wss://...]   the game as a project folder of its own with nothing in it that a player does not need: what the app is exported from (tools/android.sh). Starts with: godot --path <folder>
import fs from "node:fs";import path from "node:path";import {createRequire} from "node:module";import {pack,root,settle} from "./pack.mjs";
const unfold=createRequire(import.meta.url)("../web/mesh.js"),out=path.resolve(process.argv[2]),o=Object.fromEntries(process.argv.slice(3).map(a=>a.split(/=(.*)/s).slice(0,2)));
if(fs.existsSync(out)&&fs.readdirSync(out).length&&!fs.existsSync(path.join(out,".stage")))throw Error(out+" is not a stage folder: I will not empty it");
fs.rmSync(out,{recursive:true,force:true});const {files,folded}=pack();
files.push({path:"dark/pack.bin",data:Buffer.from(unfold(new Uint8Array(folded)))},{path:"export_presets.cfg",data:fs.readFileSync(path.join(root,"export_presets.cfg"))},...["icon","front","back"].map(n=>({path:`.icon/${n}.png`,data:fs.readFileSync(path.join(root,`tools/android/${n}.png`))})),{path:".stage",data:Buffer.from("made by tools/stage.mjs\n")});
settle(files,o);
for(const f of files){fs.mkdirSync(path.dirname(path.join(out,f.path)),{recursive:true});fs.writeFileSync(path.join(out,f.path),f.data);}
console.log(`${out}: ${files.length} files, ${(files.reduce((a,f)=>a+f.data.length,0)/1048576).toFixed(1)}M`);
