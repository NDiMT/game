// node dark/things/bake/relief.mjs [name ...]   pictures of flat sculpture (doors, slabs): seen straight from +z, one texel = one pixel of the thing.
// sdf/reliefs.json: {name: {src, fn, box [x0,y0,x1,y1], top (z where the eye is), deep, grain (texels a metre)}} -> dark/things/tex/<name>.png.bin, two pictures side by side:
// left: normal x y, occlusion; right: material * 16, edge (.5 flat), paint. Material 15 = nothing there. Read by dark/things/relief.gdshader.
import fs from "node:fs";import path from "node:path";import zlib from "node:zlib";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),dir=path.join(here,".."),dark=path.join(dir,".."),want=process.argv.slice(2);
const {chromium}=createRequire(path.join(dark,"..","..","x.js"))("playwright"),all=JSON.parse(fs.readFileSync(path.join(dir,"sdf/reliefs.json"),"utf8")),lib=fs.readFileSync(path.join(dark,"arms/bake/lib.glsl"),"utf8");
const crcT=Array.from({length:256},(_,n)=>{for(let k=0;k<8;k++)n=n&1?0xedb88320^(n>>>1):n>>>1;return n>>>0;}),crc=b=>{let c=~0>>>0;for(const x of b)c=crcT[(c^x)&255]^(c>>>8);return ~c>>>0;};
const chunk=(t,d)=>{const h=Buffer.alloc(4);h.writeUInt32BE(d.length);const b=Buffer.concat([Buffer.from(t),d]),e=Buffer.alloc(4);e.writeUInt32BE(crc(b));return Buffer.concat([h,b,e]);};
const png=(w,h,rgb)=>{const raw=Buffer.alloc(h*(w*3+1));for(let y=0;y<h;y++)rgb.copy(raw,y*(w*3+1)+1,y*w*3,(y+1)*w*3);const i=Buffer.alloc(13);i.writeUInt32BE(w);i.writeUInt32BE(h,4);i[8]=8;i[9]=2;return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk("IHDR",i),chunk("IDAT",zlib.deflateSync(raw,{level:9})),chunk("IEND",Buffer.alloc(0))]);};
const b=await chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader"]}),p=await b.newPage();p.on("console",m=>/GL Driver/.test(m.text())||console.log("  "+m.text().slice(0,1500)));await p.setContent("<canvas></canvas>");
for(const n of Object.keys(all).filter(n=>!want.length||want.includes(n))){const e=all[n],W=Math.round((e.box[2]-e.box[0])*e.grain),H=Math.round((e.box[3]-e.box[1])*e.grain),src=e.src.map(f=>fs.readFileSync(path.join(dir,"sdf",f),"utf8")).join("\n");
  const r=await p.evaluate(({lib,src,e,W,H})=>{const cv=document.querySelector("canvas");cv.width=W;cv.height=H;const gl=cv.getContext("webgl2",{preserveDrawingBuffer:true,alpha:true,premultipliedAlpha:false});
    const sh=(t,s)=>{const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(o));return o;};
    const fs_="#version 300 es\nprecision highp float;precision highp int;uniform int uMode;out vec4 oC;\n"+lib+src+`
    const float T=${(1/e.grain).toFixed(6)};const vec2 O=vec2(${e.box[0].toFixed(4)},${e.box[1].toFixed(4)});const float TOP=${e.top.toFixed(4)},DEEP=${e.deep.toFixed(4)};
    vec3 F(vec3 p){return ${e.fn}(p);}
    float march(vec2 q){float z=TOP;for(int i=0;i<60;i++){float d=F(vec3(q,z)).x;if(d<.0006)break;z-=max(d*.8,.0005);if(z<DEEP)return DEEP-1.;}return z;}
    void main(){vec2 c=O+gl_FragCoord.xy*T;float h=0.,m=0.,pa=0.;vec3 nn=vec3(0.);int n=0;float hc=march(c);
      for(int i=0;i<9;i++){vec2 q=c+(vec2(float(i%3),float(i/3))-1.)*T*.33;float z=march(q);if(z<DEEP-.5)continue;vec3 p=vec3(q,z);vec2 g=vec2(.0015,0.);vec3 k=vec3(F(p+g.xyy).x-F(p-g.xyy).x,F(p+g.yxy).x-F(p-g.yxy).x,F(p+g.yyx).x-F(p-g.yyx).x);nn+=normalize(k+1e-9);h+=z;n++;}
      if(n<5){oC=vec4(.5,.5,1.,1.);if(uMode==1)oC=vec4(15.*16./255.,.5,0.,1.);return;}h/=float(n);nn=normalize(nn);vec3 f=F(vec3(c,hc<DEEP-.5?h:hc));
      float ao=0.;for(int i=0;i<16;i++){float a=float(i)*2.4,r=T*(1.2+.55*float(i));float z=march(c+vec2(cos(a),sin(a))*r);ao+=clamp((z-h)/r*1.1-.05,0.,1.);}ao=clamp(1.-ao/16.*2.1,0.,1.);
      float l=0.;for(int i=0;i<4;i++){vec2 s=i==0?vec2(1.,0.):i==1?vec2(-1.,0.):i==2?vec2(0.,1.):vec2(0.,-1.);float z=march(c+s*T);l+=z<DEEP-.5?-.02:clamp(z-h,-.02,.02);}
      oC=uMode==0?vec4(nn.xy*.5+.5,ao,1.):vec4((f.y*16.+1.)/255.,clamp(.5-l/T*.35,0.,1.),f.z,1.);}`;
    const pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,"#version 300 es\nin vec2 a;void main(){gl_Position=vec4(a,0.,1.);}"));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,fs_));gl.linkProgram(pr);gl.useProgram(pr);gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,2,gl.FLOAT,false,0,0);gl.viewport(0,0,W,H);
    const o=[];for(const m of [0,1]){gl.uniform1i(gl.getUniformLocation(pr,"uMode"),m);gl.drawArrays(gl.TRIANGLES,0,3);const px=new Uint8Array(W*H*4);gl.readPixels(0,0,W,H,gl.RGBA,gl.UNSIGNED_BYTE,px);o.push(Array.from(px));}return o;},{lib,src,e,W,H}).catch(x=>({error:x.message}));
  if(r.error){console.log("FAIL",n,r.error.slice(0,900));process.exit(1);}
  const rgb=Buffer.alloc(W*2*H*3);for(let s=0;s<2;s++)for(let y=0;y<H;y++)for(let x=0;x<W;x++)for(let j=0;j<3;j++)rgb[(y*W*2+s*W+x)*3+j]=r[s][((H-1-y)*W+x)*4+j];
  const out=png(W*2,H,rgb);fs.writeFileSync(path.join(dir,"tex",n+".png.bin"),out);console.log(n,W+"x"+H,(out.length/1024).toFixed(0)+"K");}
await b.close();
