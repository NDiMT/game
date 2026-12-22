// node shot.js <dir> <out> <s>...   stills of the page with the sea held at s
const {chromium}=require('playwright');const http=require('http'),fs=require('fs'),path=require('path');const D=__dirname+'/'+process.argv[2]+'/',O=process.argv[3];
const T={'.webp':'image/webp','.png':'image/png','.jpg':'image/jpeg','.html':'text/html'};
const s=http.createServer((q,r)=>{const f=D+(q.url=='/'?'index.html':q.url.slice(1).split('?')[0]);if(!fs.existsSync(f)){r.writeHead(404);return r.end()}let b=fs.readFileSync(f);if(f.endsWith('.html'))b='<!doctype html><html><head><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><style>body{margin:0}</style></head><body>'+b+'</body></html>';r.writeHead(200,{'content-type':T[path.extname(f)]||'text/plain'});r.end(b)}).listen(0,async()=>{
 const b=await chromium.launch();const p=await b.newPage({viewport:{width:390,height:780},deviceScaleFactor:1.6});p.on('pageerror',e=>{console.log('ERR',e.message);process.exit(1)});p.on('console',m=>m.type()=='error'&&(console.log('ERR',m.text()),process.exit(1)));
 await p.goto('http://localhost:'+s.address().port+'/');await p.waitForFunction(()=>window.LOOK,{timeout:20000});await p.evaluate(()=>{document.getElementById('t').style.display='none';document.getElementById('h').style.display='none'});
 for(const z of process.argv.slice(4)){await p.evaluate(x=>LOOK.go(x),+z);await p.waitForTimeout(3500);await p.screenshot({path:`${O}_${z}.png`});}
 await b.close();s.close();console.log('done',O)});
