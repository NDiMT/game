/* node tools/things/bake.js [name ...]     bakes the named things (or all) and writes src/things.js
   Each art-*.js models a thing as a signed distance field in the creature format of src/stage.js. The page below runs
   the stage's own GLSL (light, shadow, rim, materials) at four times the size, asks for brightness and depth instead of
   colours, and this script shrinks, inks, dithers and packs the result. baked.json keeps the tones, so one thing can be
   redone without the others. "--pack" only writes src/things.js again from baked.json and runtime.js. */
"use strict";
const fs=require("fs"),path=require("path"),{chromium}=require("playwright");
const D=__dirname,SRC=path.join(D,"..","..","src"),S=4,N=56,NI=20;
const ART={};global.THING=(n,o)=>{ART[n]=o;};global.ICON=(n,o)=>{if(o)ART[n].icon=o;};
fs.readdirSync(D).filter(f=>/^art-.*\.js$/.test(f)).sort().forEach(f=>require(path.join(D,f)));
const FILE=path.join(D,"baked.json");let baked={};try{baked=JSON.parse(fs.readFileSync(FILE,"utf8"));}catch(e){}

const TAIL=`
 }else{a=0.;v=0.;}
 v=pow(clamp(v,0.,1.2),.82);
 gl_FragColor=vec4(v/1.2,clamp((t-4.5)/4.,0.,1.),h.y/8.,a);}`;
function page(){            /* runs in the browser */
  const c=document.createElement("canvas"),g=c.getContext("webgl",{preserveDrawingBuffer:true,premultipliedAlpha:false,antialias:false});
  const cache={};
  window.shoot=function(q){
    let P=cache[q.key];
    if(!P){
      const m=STAGE_SRC.MAIN,cut=m.indexOf(" }else{a=1.-uSolo;v=0.;}");if(cut<0)throw Error("stage MAIN changed");
      const src=STAGE_SRC.LIB+"#define F (uTime*6.2831853)\n"+q.glsl+"\nvec2 room(vec3 p){return vec2(9.,1.);}\nfloat roomLight(vec3 p,vec3 n){return 0.;}\nfloat air(vec2 u,vec3 p){return 0.;}\n"+m.slice(0,cut)+q.tail;
      const sh=(t,s)=>{const o=g.createShader(t);g.shaderSource(o,s);g.compileShader(o);if(!g.getShaderParameter(o,g.COMPILE_STATUS))throw Error(q.key+": "+g.getShaderInfoLog(o));return o;};
      P=g.createProgram();g.attachShader(P,sh(g.VERTEX_SHADER,STAGE_SRC.VERT));g.attachShader(P,sh(g.FRAGMENT_SHADER,src));g.bindAttribLocation(P,0,"a");g.linkProgram(P);cache[q.key]=P;
      const b=g.createBuffer();g.bindBuffer(g.ARRAY_BUFFER,b);g.bufferData(g.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),g.STATIC_DRAW);
    }
    c.width=q.w;c.height=q.w;g.viewport(0,0,q.w,q.w);g.useProgram(P);g.enableVertexAttribArray(0);g.vertexAttribPointer(0,2,g.FLOAT,false,0,0);
    const u=n=>g.getUniformLocation(P,n),f=(n,v)=>g.uniform1f(u(n),v);
    g.uniform2f(u("uRes"),q.w,q.w);f("uTime",q.t);f("uIn",1);f("uSolo",1);f("uGrow",q.icon?1:0);f("uSpeak",q.speak||0);f("uFlick",0);
    ["uHit","uAtk","uDie","uSeed"].forEach(n=>f(n,0));
    g.uniform3f(u("uCam"),0,1.75,6.6);g.uniform4f(u("uFrame"),q.f[0],q.f[1],q.f[2]||0,0);
    g.clearColor(0,0,0,0);g.clear(g.COLOR_BUFFER_BIT);g.drawArrays(g.TRIANGLES,0,3);
    const d=new Uint8Array(q.w*q.w*4);g.readPixels(0,0,q.w,q.w,g.RGBA,g.UNSIGNED_BYTE,d);
    let s="";for(let i=0;i<d.length;i+=8192)s+=String.fromCharCode.apply(null,d.subarray(i,i+8192));return btoa(s);
  };
}
const BAY=(x,y)=>{x&=7;y&=7;let v=0,s=32;for(let i=0;i<3;i++){const a=x&1,b=y&1;v+=s*(a===b?(a?.25:0):(a?.5:.75))*2;x>>=1;y>>=1;s*=.25;}return (v+.5)/64;};
/* brightness map -> tones: 0..3, 4 = nothing. n x n, top row first */
function ink(buf,n,o){
  const w=n*S,v=new Float32Array(n*n),z=new Float32Array(n*n),on=new Uint8Array(n*n),fix=new Int8Array(n*n).fill(-1);
  for(let y=0;y<n;y++)for(let x=0;x<n;x++){
    let c=0,sv=0,sz=0,gl=0,vo=0;
    for(let j=0;j<S;j++)for(let i=0;i<S;i++){const k=((w-1-(y*S+j))*w+x*S+i)*4;if(buf[k+3]<128)continue;c++;sv+=buf[k]/255*1.2;sz+=buf[k+1]/255*4;const m=buf[k+2]/255*8;if(m>2.5&&m<3.5)gl++;if(m>3.5&&m<4.5)vo++;}
    const q=y*n+x;if(c<(o.cov||7))continue;on[q]=1;v[q]=sv/c;z[q]=sz/c;if(gl>=c*.45)fix[q]=3;else if(vo>=c*.55)fix[q]=0;
  }
  const at=(a,x,y,d)=>x<0||y<0||x>=n||y>=n||!on[y*n+x]?d:a[y*n+x],out=new Uint8Array(n*n).fill(4);
  for(let y=0;y<n;y++)for(let x=0;x<n;x++){const q=y*n+x;if(!on[q])continue;
    let b=0,c=0;for(let j=-1;j<2;j++)for(let i=-1;i<2;i++)if((i||j)){const k=at(v,x+i,y+j,-1);if(k>=0){b+=k;c++;}}
    let k=v[q];if(c)k+=(o.sharp===undefined?.4:o.sharp)*(k-b/c);
    k=k*(o.gain||1.12)+(o.lift||0);
    /* ink where something stands in front of something else */
    let near=0;[[1,0],[-1,0],[0,1],[0,-1]].forEach(e=>{const h=at(z,x+e[0],y+e[1],99);near=Math.max(near,z[q]-h);});
    if(near>(o.line||.17)&&fix[q]!==3)k=Math.min(k*.3,.2);
    out[q]=fix[q]>=0?fix[q]:Math.max(0,Math.min(3,Math.floor(k*3+(BAY(x,n-1-y)-.5)*(o.dith===undefined?.8:o.dith)+.5)));
  }
  return out;
}
/* a small painter for what must be crisp at one pixel */
const FONT={H:"x.x|x.x|xxx|x.x|x.x",E:"xxx|x..|xx.|x..|xxx",L:"x..|x..|x..|x..|xxx",O:"xxx|x.x|x.x|x.x|xxx",R:"xx.|x.x|xx.|x.x|x.x",I:"x|x|x|x|x",P:"xx.|x.x|xx.|x..|x.."};
function painter(a,n){const P={n,get:(x,y)=>x<0||y<0||x>=n||y>=n?4:a[y*n+x],set:(x,y,t)=>{x=Math.round(x);y=Math.round(y);if(x>=0&&y>=0&&x<n&&y<n)a[y*n+x]=t;},
  rect:(x,y,w,h,t)=>{for(let j=0;j<h;j++)for(let i=0;i<w;i++)P.set(x+i,y+j,t);},
  line:(x0,y0,x1,y1,t)=>{const k=Math.max(Math.abs(x1-x0),Math.abs(y1-y0),1);for(let i=0;i<=k;i++)P.set(x0+(x1-x0)*i/k,y0+(y1-y0)*i/k,t);},
  map:(s,x,y,m)=>s.split("|").forEach((r,j)=>{for(let i=0;i<r.length;i++)if(r[i]!=="."&&m[r[i]]!==undefined)P.set(x+i,y+j,m[r[i]]);}),
  text:(s,x,y,t)=>{for(const c of s){P.map(FONT[c],x,y,{x:t});x+=FONT[c].indexOf("|")+1;}}};return P;}

/* the frame that just holds the figure, with a pixel to spare for the outline */
function fit(s,F,N){let b=[N,N,0,0];for(let i=0;i<N*N;i++)if(s[i]!=="4"){const x=i%N,y=i/N|0;b=[Math.min(b[0],x),Math.min(b[1],y),Math.max(b[2],x),Math.max(b[3],y)];}
  const u=F[0]/N,h=Math.max(b[2]-b[0]+1,b[3]-b[1]+1)*u*NI/(NI-2);return [h,F[1]+(N-1-b[3])*u-h/NI,((b[0]+b[2]+1)/2-N/2)*u+(F[2]||0)];}

(async()=>{
  const only=process.argv.slice(2).filter(a=>a[0]!=="-"),names=only.length?only:Object.keys(ART);
  if(!process.argv.includes("--pack")){
    const b=await chromium.launch(),p=await b.newPage();p.on("console",m=>{if(!/Performance/.test(m.text()))console.log(m.text());});
    await p.setContent("<body></body>");
    await p.evaluate(fs.readFileSync(path.join(SRC,"stage.js"),"utf8").replace("root.Stage={","root.STAGE_SRC={LIB:LIB,MAIN:MAIN,VERT:VERT};root.Stage={"));
    await p.evaluate("("+page+")()");
    for(const n of names){const o=ART[n];if(!o){console.log("no such thing",n);continue;}
      try{
        const fr=o.n||1,F=o.f||[2.5,-.08,0],res=[],Z=o.size||N;
        for(let i=0;i<fr;i++){
          const raw=Buffer.from(await p.evaluate(q=>shoot(q),{key:n,glsl:o.glsl,tail:TAIL,w:Z*S,t:i/fr,f:F}),"base64");
          const a=ink(raw,Z,o);if(o.paint)o.paint(painter(a,Z),i);res.push(Array.from(a).join(""));}
        const io=o.icon||{};let ic;
        if(io.map){ic=new Uint8Array(NI*NI).fill(4);const P=painter(ic,NI),y0=io.y===undefined?1:io.y,T={"#":3,o:2,"-":1,x:0};
          io.map.forEach((r,j)=>{if(r.length!==10&&r.length!==20)console.log("icon row",n,j,r.length);P.map(r.length===10?r+[...r].reverse().join(""):r,0,y0+j,T);});
          if(io.shade)for(let y=io.shade[1];y<=io.shade[2];y++)for(let x=io.shade[0];x<NI;x++)if(P.get(x,y)===3)P.set(x,y,2);
          (io.dots||[]).forEach(e=>P.set(e[0],e[1],e[2]));if(io.paint)io.paint(P);}
        else{const raw=Buffer.from(await p.evaluate(q=>shoot(q),{key:n,glsl:o.glsl,tail:TAIL,w:NI*S,t:io.t||0,f:io.f||fit(res[0],F,Z),icon:1}),"base64");
          ic=ink(raw,NI,Object.assign({dith:.25,sharp:.7,line:.2,gain:1.15},io));if(io.paint)io.paint(painter(ic,NI));}
        baked[n]={n:Z,ms:o.ms||(fr>1?220:0),up:o.up||0,f:res,i:Array.from(ic).join("")};
      }catch(e){console.log("FAILED",String(e.message).slice(0,900));}
    }
    await b.close();
    fs.writeFileSync(FILE,JSON.stringify(baked));
  }
  require("./pack.js")(baked,D,SRC);
})();
