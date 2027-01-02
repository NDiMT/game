// What goes into the web page. import {pack, fold, unfold, settle} from "./pack.mjs"
//   pack() -> [{path, data: Buffer}]        fold(files) -> text of game.json: {files: [[path, length, 1 for a mesh folded by tools/mesh.mjs], ...], d: base64 of the deflated bytes of all, one behind the other}        unfold(text) -> files
// Every folder a part lives in goes in, except what no player needs (NOT, OUT).
import fs from "node:fs";import path from "node:path";import zlib from "node:zlib";import {fileURLToPath} from "node:url";import * as mesh from "./mesh.mjs";
export const root=path.join(path.dirname(fileURLToPath(import.meta.url)),"..");
const TOP=["main.gd","main.tscn","project.godot"],NOT=["tools","tests","web","server","build","looks","old"],DIRS=fs.readdirSync(root,{withFileTypes:true}).filter(d=>d.isDirectory()&&d.name[0]!=="."&&!NOT.includes(d.name)).map(d=>d.name).sort(),KIND=/\.(gd|tscn|tres|gdshader|gdshaderinc|json|txt|bin)$/;
const OUT=[/(^|\/)(tools|bake|sdf|try|tests)\//,/_(test|stage|try)\.(gd|tscn)$/];
export function pack(){const l=[],walk=d=>{if(fs.existsSync(path.join(root,d)))for(const f of fs.readdirSync(path.join(root,d),{withFileTypes:true}).sort((a,b)=>a.name<b.name?-1:1)){const p=path.posix.join(d,f.name);if(f.isDirectory())walk(p);else if(KIND.test(p)&&!OUT.some(r=>r.test(p)))l.push({path:p,data:fs.readFileSync(path.join(root,p))});}};
  for(const f of TOP)l.push({path:f,data:fs.readFileSync(path.join(root,f))});DIRS.forEach(walk);l.push({path:".godot/global_script_class_cache.cfg",data:Buffer.from("list=[]\n")});return l;}      // the engine asks for the last one and complains
export const parts=DIRS;
export function fold(l){const q=l.map(f=>{const s=f.path.endsWith(".bin")&&mesh.fold(f.data);return s?{p:[f.path,s.length,1],d:s}:{p:[f.path,f.data.length],d:f.data};});return JSON.stringify({files:q.map(x=>x.p),d:zlib.deflateSync(Buffer.concat(q.map(x=>x.d)),{level:9}).toString("base64")});}
export function unfold(t){const g=JSON.parse(t),b=zlib.inflateSync(Buffer.from(g.d,"base64"));let at=0;return g.files.map(([p,n,m])=>{const d=b.subarray(at,at+=n);return {path:p,data:m?Buffer.from(mesh.unfold(d)):d};});}
export function settle(l,o){                                               // relay=wss://... into the packed project.godot (for a page outside claude.ai or an app)
  if(o.relay===undefined)return;if(o.relay!==""&&!/^wss?:\/\/[\w.:\/-]+$/.test(o.relay))throw Error("relay= wants ws://... or wss://...");
  const f=l.find(x=>x.path==="project.godot"),t=f.data.toString();if(!/^relay=".*"$/m.test(t))throw Error("project.godot has no relay=");f.data=Buffer.from(t.replace(/^relay=".*"$/m,`relay="${o.relay}"`));}
