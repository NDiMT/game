// Shared by the tools: a server for the built page with the policy it will live under, and a browser.
import http from "node:http";import fs from "node:fs";import path from "node:path";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
export const root=path.join(path.dirname(fileURLToPath(import.meta.url)),"..");
export const {chromium}=createRequire(path.join(root,"..","x.js"))("playwright");
const T={".html":"text/html",".js":"text/javascript",".wasm":"application/wasm",".json":"application/json"};
export function serve(dir=path.join(root,"build/web")){const s=http.createServer((q,r)=>{const u=q.url.split("?")[0],f=path.join(dir,path.normalize(u==="/"?"/index.html":u));
  fs.readFile(f,(e,d)=>{if(e){r.writeHead(404);return r.end();}r.writeHead(200,{"content-type":T[path.extname(f)]||"application/octet-stream","content-security-policy":"script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval' blob:"});r.end(d);});});
  return new Promise(k=>s.listen(0,()=>k({url:"http://localhost:"+s.address().port,close:()=>s.close()})));}
export const browser=()=>chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required","--disable-background-timer-throttling","--disable-renderer-backgrounding"]});
