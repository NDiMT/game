// What goes into a package (web page, app), and in which form. import {pack} from "./pack.mjs"; tools/web.mjs and tools/stage.mjs use it, so both ship the same.
//   pack() -> {files: [{path, data (Buffer), text (true: readable)}], folded (Buffer for web/mesh.js)}      the bodies of dark/*/mesh/*.json are in `folded` (see dark/pack.gd, tools/mesh.mjs)
// The dark look only: nothing of art/old, art/mesh, art/monsters and the old fonts; no tools, stages, tests, sources of meshes or pictures.
import fs from "node:fs";import os from "node:os";import path from "node:path";import crypto from "node:crypto";import {fileURLToPath} from "node:url";import {execFileSync} from "node:child_process";
import {fold,compare} from "./mesh.mjs";
export const root=path.join(path.dirname(fileURLToPath(import.meta.url)),"..");
const TOP=["main.gd","main.tscn","project.godot"],DIRS=["core","net","game","world","ui","art","dark","sound","rpg","rules","people","places","story"],KIND=/\.(gd|tscn|tres|gdshader|gdshaderinc|json|txt|bin)$/;
const OUT=[/(^|\/)(tools|bake|sdf)\//,/_test\.(gd|tscn)$/,                                                      // sources and tools
  /^dark\/(.*\/)?\w*(stage|scene|try|proof|portraits|survey)\.(gd|tscn)$/,/^dark\/nave\/(nave|build|sky|air)\.(gd|tscn)$/,/^dark\/rooms\/bake\.gd$/,/^dark\/pack\.(bin|raw)$/,   // stages of the dark look
  /^art\/(old|mesh|monsters|fonts)\//,/^art\/signs\.png\.bin$/,/^art\/\w+\.gdshader(inc)?$/,/^core\/screen\.gdshader$/,/^dark\/nave\/mesh\//,/^dark\/things\/stage_view\.gd$/];      // the old look
if(fs.existsSync(path.join(root,"places/graveyard.gd")))OUT.push(/^places\/test_/);      // until the first place of the story stands, the page begins in the test yard
const godot=(...a)=>execFileSync(process.env.GODOT||"godot",["--headless","--path",root,...a],{stdio:"pipe",timeout:300000,maxBuffer:1<<26}).toString();
export function pack(){
  const files=[],walk=d=>{if(fs.existsSync(path.join(root,d)))for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true})){const p=path.posix.join(d,f.name);if(f.isDirectory())walk(p);else if(KIND.test(p)&&!OUT.some(r=>r.test(p)))files.push({path:p,data:fs.readFileSync(path.join(root,p)),text:!p.endsWith(".bin")});}};
  const raw=path.join(os.tmpdir(),`unburied-${process.pid}.raw`);let said=godot("-s","dark/tools/pack.gd","--","out="+raw);
  if(/KIT old/.test(said)){console.log("dark/rooms/kit.bin is old: baking it");godot("-s","dark/rooms/bake.gd");said=godot("-s","dark/tools/pack.gd","--","out="+raw);if(/KIT old/.test(said))throw Error("dark/rooms/kit.bin does not come out right");}
  if(!fs.existsSync(raw))throw Error("dark/tools/pack.gd wrote nothing:\n"+said.slice(-2000));
  const b=fs.readFileSync(raw);fs.unlinkSync(raw);
  for(const f of TOP)files.push({path:f,data:fs.readFileSync(path.join(root,f)),text:true});DIRS.forEach(walk);
  // folding takes some ten seconds: what has not changed is taken from the last time
  const key=crypto.createHash("sha1").update(b).update(fs.readFileSync(path.join(root,"tools/mesh.mjs"))).update(fs.readFileSync(path.join(root,"web/mesh.js"))).digest("hex"),keep=path.join(root,"build/cache"),at=path.join(keep,key+".folded");let folded;
  if(fs.existsSync(at))folded=fs.readFileSync(at);
  else{const r=fold(b),bad=compare(b,r.full);if(bad)throw Error(bad+" triangles did not survive tools/mesh.mjs");folded=r.small;fs.mkdirSync(keep,{recursive:true});for(const f of fs.readdirSync(keep))fs.unlinkSync(path.join(keep,f));fs.writeFileSync(at,folded);}
  for(const f of files)if(/^dark\/(?!nave|rooms)\w+\/mesh\/\w+\.json$/.test(f.path))f.data=Buffer.from(JSON.stringify(JSON.parse(f.data),(k,v)=>k==="d"&&typeof v==="string"?undefined:v));
  return {files,folded};}
// name=value of the command line into the packed project.godot: relay=wss://... (a server/relay.js for the app; "" none)
export function settle(files,o){
  if(o.relay===undefined)return;if(o.relay!==""&&!/^wss?:\/\/[\w.:\/-]+$/.test(o.relay))throw Error("relay= wants ws://... or wss://...");
  const f=files.find(x=>x.path==="project.godot"),t=f.data.toString();if(!/^relay=".*"$/m.test(t))throw Error("project.godot has no relay=");f.data=Buffer.from(t.replace(/^relay=".*"$/m,`relay="${o.relay}"`));}
