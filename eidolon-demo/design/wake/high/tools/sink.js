const {chromium}=require('playwright');const http=require('http'),fs=require('fs'),path=require('path');const D=__dirname+'/'+process.argv[2]+'/';
const T={'.webp':'image/webp','.png':'image/png','.jpg':'image/jpeg','.html':'text/html'};
const s=http.createServer((q,r)=>{const f=D+(q.url=='/'?'index.html':q.url.slice(1));if(!fs.existsSync(f)){r.writeHead(404);return r.end()}let b=fs.readFileSync(f);if(f.endsWith('.html'))b='<!doctype html><html><head><meta charset=utf-8><style>body{margin:0}</style></head><body>'+b;r.writeHead(200,{'content-type':T[path.extname(f)]});r.end(b)}).listen(0,async()=>{
 const b=await chromium.launch();const p=await b.newPage({viewport:{width:390,height:780},deviceScaleFactor:+process.argv[3]||1.6});await p.goto('http://localhost:'+s.address().port+'/');await p.waitForFunction(()=>window.LOOK);
 await p.evaluate(()=>{window.N=0;const f=()=>{N++;requestAnimationFrame(f)};f()});
 await p.mouse.move(200,700);await p.mouse.down();await p.mouse.move(200,300,{steps:5});await p.waitForTimeout(4000);const out=[];
 await p.mouse.up();const t0=Date.now();let n0=await p.evaluate(()=>N);
 for(let i=0;i<7;i++){const [x,n,w]=await p.evaluate(()=>[LOOK.s,N,document.getElementById('c').width]);out.push(`${((Date.now()-t0)/1000).toFixed(1)}s s=${Math.round(x)} fr=${n-n0} w=${w}`);await p.waitForTimeout(1500)}
 console.log(process.argv[2],out.join(' | '));await b.close();s.close()});
