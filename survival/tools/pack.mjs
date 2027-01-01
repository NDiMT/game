// What goes into the web page. import {pack, fold, unfold, settle} from "./pack.mjs"
//   pack() -> [{path, data: Buffer}]        fold(files) -> text of game.json: {files: [[path, length], ...], d: base64 of the deflated bytes of all, one behind the other}        unfold(text) -> files
// Every folder a part lives in goes in, except what no player needs (OUT). A new folder: add it to DIRS.
import fs from "node:fs";import path from "node:path";import zlib from "node:zlib";import {fileURLToPath} from "node:url";
export const root=path.join(path.dirname(fileURLToPath(import.meta.url)),"..");
const TOP=["main.gd","main.tscn","project.godot"],DIRS=["core","net","play","save","data","country","picture","people","creatures","face","sound","mystery","folk"],KIND=/\.(gd|tscn|tres|gdshader|gdshaderinc|json|txt|bin)$/;
const OUT=[/(^|\/)(tools|bake|sdf|try|tests)\//,/_(test|stage|try)\.(gd|tscn)$/];
export function pack(){const l=[],walk=d=>{if(fs.existsSync(path.join(root,d)))for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true}).sort((a,b)=>a.name<b.name?-1:1)){const p=path.posix.join(d,f.name);if(f.isDirectory())walk(p);else if(KIND.test(p)&&!OUT.some(r=>r.test(p)))l.push({path:p,data:fs.readFileSync(path.join(root,p))});}};
  for(const f of TOP)l.push({path:f,data:fs.readFileSync(path.join(root,f))});DIRS.forEach(walk);l.push({path:".godot/global_script_class_cache.cfg",data:Buffer.from("list=[]\n")});return l;}      // the engine asks for the last one and complains
export const fold=l=>JSON.stringify({files:l.map(f=>[f.path,f.data.length]),d:zlib.deflateSync(Buffer.concat(l.map(f=>f.data)),{level:9}).toString("base64")});
export function unfold(t){const g=JSON.parse(t),b=zlib.inflateSync(Buffer.from(g.d,"base64"));let at=0;return g.files.map(([p,n])=>({path:p,data:b.subarray(at,at+=n)}));}
export function settle(l,o){                                               // relay=wss://... into the packed project.godot (for a page outside claude.ai or an app)
  if(o.relay===undefined)return;if(o.relay!==""&&!/^wss?:\/\/[\w.:\/-]+$/.test(o.relay))throw Error("relay= wants ws://... or wss://...");
  const f=l.find(x=>x.path==="project.godot"),t=f.data.toString();if(!/^relay=".*"$/m.test(t))throw Error("project.godot has no relay=");f.data=Buffer.from(t.replace(/^relay=".*"$/m,`relay="${o.relay}"`));}
