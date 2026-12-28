// node dark/people/bake/clothes.mjs [name ...]   bakes dark/people/sdf/<name>.json -> dark/people/mesh/<name>.json with the baker of the weapons (dark/hands/bake/bake.mjs), which is read and pointed at this folder, not changed
import fs from "node:fs";import path from "node:path";import os from "node:os";import {fileURLToPath,pathToFileURL} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),there=path.join(here,"..","..","hands","bake");let s=fs.readFileSync(path.join(there,"bake.mjs"),"utf8");
s=s.replace("path.dirname(fileURLToPath(import.meta.url))",JSON.stringify(there)).replace('["heroes","hands"]','["people"]');if(!s.includes('["people"]')||s.includes("import.meta.url)),dark"))throw Error("bake.mjs has changed");
const f=path.join(fs.mkdtempSync(path.join(os.tmpdir(),"people-")),"bake.mjs");fs.writeFileSync(f,s);await import(pathToFileURL(f));
