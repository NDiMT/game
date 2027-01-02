/* node tools/things/glyphsheet.js out.png   the signs at 1, 2 and 4 times, on dark and on light */
const fs=require("fs"),path=require("path"),{chromium}=require("playwright");
(async()=>{const b=await chromium.launch(),p=await b.newPage();await p.setContent("<body style='margin:0'></body>");await p.evaluate(fs.readFileSync(path.join(__dirname,"../../src/things.js"),"utf8"));
await p.evaluate(()=>{Things.palette(["#0b0a10","#2b2838","#8d8699","#ece5d5"]);const g=Things.glyphs,k=document.createElement("canvas"),x=k.getContext("2d");k.width=13*64;k.height=Math.ceil(g.length/13)*150;x.fillStyle="#2b2838";x.fillRect(0,0,k.width,k.height);
g.forEach((n,i)=>{const X=i%13*64+4,Y=(i/13|0)*150+4;x.drawImage(Things.glyph(n,{scale:4}),X,Y);x.drawImage(Things.glyph(n,{scale:2,edge:0}),X,Y+56);x.fillStyle="#ece5d5";x.fillRect(X-4,Y+90,64,50);x.drawImage(Things.glyph(n,{scale:2,tone:0}),X,Y+100);x.drawImage(Things.glyph(n,{tone:0}),X+34,Y+106);x.fillStyle="#2b2838";});k.style.display="block";document.body.append(k);});
await p.locator("canvas").screenshot({path:process.argv[2]});await b.close();})();
