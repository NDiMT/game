// node build.mjs  -> ../sentence2.html (one self-contained page)
import fs from "node:fs";import path from "node:path";import {fileURLToPath} from "node:url";
const d=path.dirname(fileURLToPath(import.meta.url)),r=f=>fs.readFileSync(path.join(d,"src",f),"utf8");
let h=r("index.html");
h=h.replace(/<link rel="stylesheet" href="([\w-]+\.css)">/g,(_,f)=>"<style>\n"+r(f)+"</style>");
h=h.replace(/<script src="([\w-]+\.js)"><\/script>/g,(_,f)=>{const s=r(f);if(/<\/script/i.test(s))throw Error(f+" contains </script");return "<script>\n"+s+"</script>";});
if(/(src|href)="[\w-]+\.(js|css)"/.test(h))throw Error("something was not inlined");
fs.writeFileSync(path.join(d,"..","sentence2.html"),h);console.log("sentence2.html",h.length);
