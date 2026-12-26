/* SFX: everything the game says out loud. WebAudio only, nothing loaded, nothing heard until the player touches the screen.
   Sfx.unlock() Sfx.mute(bool) Sfx.muted() Sfx.play(name,opt) Sfx.music(name|null)
   play("place","verb") or {kind}; play("say",5) or {n:5,amount:12}; play("foesay",{n:5,f0:120}); hits and heal take {amount}. */
(function(root){
"use strict";
var KINDS={noun:62,verb:65,adj:60,joint:69,chip:74};             /* a plain sentence climbs a D minor chord */
var VOWEL=[[730,1090,2440],[530,1700,2480],[570,840,2410],[320,900,2240],[400,1900,2550],[640,1190,2390]];
function hz(m){return 440*Math.pow(2,(m-69)/12);}
function clamp(x,a,b){return x<a?a:x>b?b:x;}

/* one engine per AudioContext, so the same code can be rendered offline for tests */
function Engine(ctx){
  var master=ctx.createGain(),comp=ctx.createDynamicsCompressor(),lim=ctx.createWaveShaper(),lp=ctx.createBiquadFilter(),
    sfx=ctx.createGain(),mus=ctx.createGain(),send=ctx.createGain(),conv=ctx.createConvolver(),wet=ctx.createGain(),i;
  comp.threshold.value=-16;comp.knee.value=12;comp.ratio.value=5;comp.attack.value=.003;comp.release.value=.16;
  var curve=new Float32Array(1025);for(i=0;i<1025;i++){var x=i/512-1;curve[i]=Math.tanh(x*1.15)*.82;}
  lim.curve=curve;lp.type="lowpass";lp.frequency.value=9000;
  sfx.gain.value=.9;mus.gain.value=.42;wet.gain.value=.5;
  sfx.connect(comp);mus.connect(comp);send.connect(conv);conv.connect(wet);wet.connect(comp);
  comp.connect(lim);lim.connect(lp);lp.connect(master);master.connect(ctx.destination);
  /* a stone room, 1.5 s */
  var sr=ctx.sampleRate,n=Math.floor(sr*1.5),ir=ctx.createBuffer(2,n,sr),ch,d,s=0;
  for(ch=0;ch<2;ch++){d=ir.getChannelData(ch);s=0;for(i=0;i<n;i++){var k=i/n;s+=((Math.random()*2-1)-s)*(.55-.45*k);d[i]=s*Math.pow(1-k,3.2)*(i<sr*.012?0:1);}}
  conv.buffer=ir;
  /* crunchy noise: each value held for a few samples */
  function hiss(hold){var b=ctx.createBuffer(1,sr,sr),q=b.getChannelData(0),v=0;for(var j=0;j<sr;j++){if(j%hold===0)v=Math.random()*2-1;q[j]=v;}return b;}
  var FINE=hiss(2),ROUGH=hiss(14);

  function out(g,o){g.connect(o.to||sfx);if(o.rev){var r=ctx.createGain();r.gain.value=o.rev;g.connect(r);r.connect(o.send||send);}}
  function env(p,t,g,a,d){p.setValueAtTime(0,t);p.linearRampToValueAtTime(g,t+a);p.exponentialRampToValueAtTime(.0008,t+a+d);p.linearRampToValueAtTime(0,t+a+d+.01);}
  /* tone: f -> f1 over d seconds */
  function tone(t,o){
    var a=o.a||.004,d=o.d||.15,os=ctx.createOscillator(),g=ctx.createGain(),last=g;
    os.type=o.type||"square";os.frequency.setValueAtTime(o.f,t);if(o.f1)os.frequency.exponentialRampToValueAtTime(Math.max(12,o.f1),t+a+d*(o.bend||1));
    if(o.det)os.detune.value=o.det;
    env(g.gain,t,o.g,a,d);os.connect(g);
    if(o.lp){last=ctx.createBiquadFilter();last.type="lowpass";last.frequency.value=o.lp;last.Q.value=o.q||.7;g.connect(last);}
    out(last,o);os.start(t);os.stop(t+a+d+.03);
  }
  function noise(t,o){
    var a=o.a||.002,d=o.d||.1,b=ctx.createBufferSource(),f=ctx.createBiquadFilter(),g=ctx.createGain();
    b.buffer=o.rough?ROUGH:FINE;b.loop=true;f.type=o.type||"lowpass";f.frequency.setValueAtTime(o.f||2000,t);
    if(o.f1)f.frequency.exponentialRampToValueAtTime(o.f1,t+a+d);f.Q.value=o.q||.8;
    env(g.gain,t,o.g,a,d);b.connect(f);f.connect(g);out(g,o);b.start(t,Math.random()*.8);b.stop(t+a+d+.03);
  }
  /* a mouth: buzzing source, three resonances that move, one bump of loudness per word */
  function mouth(t,o){
    var os=ctx.createOscillator(),sum=ctx.createGain(),lp2=ctx.createBiquadFilter(),F=[],j,w,len=0;
    os.type="sawtooth";lp2.type="lowpass";lp2.frequency.value=o.lp||2600;sum.gain.value=0;
    for(j=0;j<3;j++){var f=ctx.createBiquadFilter(),g=ctx.createGain();f.type="bandpass";f.Q.value=[5,8,9][j];g.gain.value=[1.5,1,.45][j];os.connect(f);f.connect(g);g.connect(lp2);F.push(f);}
    lp2.connect(sum);out(sum,o);
    var n=clamp(o.n|0,1,9),v=(Math.random()*6)|0,step=o.step;
    sum.gain.setValueAtTime(0,t);
    for(w=0;w<n;w++){
      var at=t+w*step,dur=step*(w===n-1?1.25:.8),k=n>1?w/(n-1):1,loud=o.g*(.75+.25*k)*(w===n-1?1.15:1),p=o.f0*(1.12-.22*k+(w%2?.06:-.02)+Math.random()*.05);
      v=(v+1+((Math.random()*5)|0))%6;var u=(v+2)%6;
      for(j=0;j<3;j++){F[j].frequency.setValueAtTime(VOWEL[v][j]*o.size,at);F[j].frequency.linearRampToValueAtTime(VOWEL[u][j]*o.size,at+dur);}
      os.frequency.setValueAtTime(p,at);os.frequency.linearRampToValueAtTime(p*(o.back?1.12:w===n-1?.72:.93),at+dur);
      sum.gain.setValueAtTime(0,at);
      if(o.back){sum.gain.linearRampToValueAtTime(loud*.25,at+dur*.5);sum.gain.linearRampToValueAtTime(loud,at+dur*.9);sum.gain.linearRampToValueAtTime(0,at+dur*.97);}   /* swells, then is cut: speech played the wrong way */
      else{sum.gain.linearRampToValueAtTime(loud,at+.022);sum.gain.linearRampToValueAtTime(loud*.65,at+dur*.6);sum.gain.linearRampToValueAtTime(0,at+dur*.96);
        noise(at,{f:1400+Math.random()*2200,type:"bandpass",q:1.5,d:.03,g:o.g*.22,to:o.to,rev:o.rev});}
      len=w*step+dur;
    }
    os.start(t);os.stop(t+len+.05);return len;
  }
  function chord(t,ms,o){ms.forEach(function(m,j){var q={};for(var k in o)q[k]=o[k];q.f=hz(m);tone(t+j*(o.gap||0),q);});}
  function amt(o,d){var a=o&&o.amount;return clamp(a===undefined?d:+a||0,0,40);}

  var P={
    tap:function(t){tone(t,{f:920,f1:620,d:.03,g:.14,type:"square",lp:3000});},
    step:function(t){noise(t,{f:320,f1:120,d:.09,g:.5,rough:1,rev:.35});noise(t+.17,{f:260,f1:100,d:.09,g:.36,rough:1,rev:.35});},
    place:function(t,o){var m=KINDS[o.kind]||62;
      noise(t,{f:2600,type:"bandpass",q:1,d:.02,g:.22});
      tone(t,{f:hz(m),d:.2,g:.2,type:"square",lp:1900,rev:.2});tone(t,{f:hz(m-12),d:.26,g:.3,type:"triangle"});
      if(o.kind==="joint"||o.kind==="chip")tone(t+.07,{f:hz(m+5),d:.16,g:.1,type:"square",lp:2200,rev:.3});},
    unplace:function(t){tone(t,{f:hz(65),f1:hz(57),d:.1,g:.17,type:"square",lp:1500});noise(t,{f:1500,type:"bandpass",d:.02,g:.14});},
    say:function(t,o){var a=amt(o,6);mouth(t,{n:o.n||4,f0:112,step:.135,size:1,g:.5+.4*Math.min(1,a/20),rev:.12+.2*Math.min(1,a/20)});},
    itsay:function(t,o){var a=amt(o,8),q={n:o.n||4,f0:58,step:.17,size:.8,g:.62+.36*Math.min(1,a/20),rev:.7,back:1,lp:2000};
      mouth(t,q);q.f0=61.5;q.g*=.7;q.size=.72;mouth(t+.045,q);
      tone(t,{f:46,f1:38,a:.15,d:.17*(o.n||4),g:.3,type:"triangle"});},
    /* a foe says its sentence in its own voice: small ones squeak, big ones grind */
    foesay:function(t,o){var f=o.f0||90;mouth(t,{n:o.n||4,f0:f,step:f>200?.1:f<80?.16:.13,size:f>200?1.35:f<80?.8:.95,g:f>200?.42:.62,rev:.3,lp:f>200?3200:2200});if(f<80)noise(t,{f:180,f1:90,a:.05,d:.13*(o.n||4),g:.2,rough:1,rev:.3});},
    /* somebody steps into the room. 1 runs in, 2 was there all along, 3 drops from the ceiling */
    come:function(t,o){var k=o.n||3;if(k===1){[0,.08,.16].forEach(function(d,j){tone(t+d,{f:210+j*50,f1:120+j*30,d:.05,g:.34,type:"triangle"});noise(t+d,{f:900,f1:300,d:.03,g:.2,rough:1});});}
      else if(k===2){noise(t,{f:300,f1:2400,a:.16,d:.12,g:.2,type:"bandpass",q:3,rev:.7});tone(t,{f:hz(62),f1:hz(69),a:.12,d:.16,g:.12,type:"triangle",rev:.6});}
      else{tone(t,{f:900,f1:240,d:.11,g:.12,type:"triangle"});tone(t+.12,{f:150,f1:52,d:.12,g:.6,type:"triangle"});noise(t+.12,{f:1200,f1:200,d:.07,g:.4,rough:1,rev:.25});}},
    hop:function(t){tone(t,{f:190,f1:430,d:.07,g:.24,type:"triangle"});},
    whoosh:function(t){noise(t,{f:400,f1:2600,a:.06,d:.08,g:.26,type:"bandpass",q:1.4});},
    burn:function(t){noise(t,{f:900,f1:4200,a:.05,d:.3,g:.42,type:"bandpass",q:.8,rev:.3});[0,.07,.12,.2,.27].forEach(function(d,j){noise(t+d,{f:3000+j*500,type:"bandpass",q:4,d:.018,g:.4});});tone(t,{f:70,f1:120,a:.05,d:.24,g:.3,type:"sawtooth",lp:300});},
    drown:function(t){noise(t,{f:2200,f1:260,d:.34,g:.42,rev:.4});[0,.08,.15,.24,.3].forEach(function(d,j){var f=[420,560,380,640,500][j];tone(t+d,{f:f*.7,f1:f*1.5,d:.05,g:.2,type:"triangle",rev:.4});});},
    chomp:function(t){[0,.1,.19].forEach(function(d,j){noise(t+d,{f:2600-j*500,f1:500,d:.045,g:.5,rough:1});tone(t+d,{f:170-j*20,f1:70,d:.05,g:.42,type:"triangle"});});tone(t+.3,{f:180,f1:62,d:.13,g:.4,type:"triangle",rev:.2});},
    cut:function(t){noise(t,{f:7000,f1:2200,type:"bandpass",q:3,d:.09,g:.5,rev:.2});tone(t,{f:2400,f1:1500,d:.08,g:.1,type:"square",lp:6000,rev:.4});tone(t+.05,{f:190,f1:70,d:.07,g:.4,type:"triangle"});},
    snap:function(t){noise(t,{f:4200,f1:300,d:.08,g:.6,rough:1,rev:.3});tone(t,{f:260,f1:50,d:.14,g:.6,type:"triangle"});[.05,.1,.17].forEach(function(d,j){noise(t+d,{f:2400-j*500,type:"bandpass",q:3,d:.025,g:.26,rough:1,rev:.3});});},
    dig:function(t){[0,.13].forEach(function(d){noise(t+d,{f:1300,f1:260,a:.02,d:.09,g:.42,rough:1,rev:.2});});tone(t+.24,{f:84,f1:40,d:.2,g:.6,type:"triangle",rev:.4});noise(t+.24,{f:420,f1:100,d:.14,g:.35,rough:1,rev:.4});},
    love:function(t){[69,74,78].forEach(function(m,j){tone(t+j*.08,{f:hz(m),a:.01,d:.22,g:.14,type:"triangle",rev:.4});});},
    kiss:function(t){tone(t,{f:500,f1:1500,d:.05,g:.26,type:"triangle"});noise(t+.05,{f:2600,type:"bandpass",q:2,d:.03,g:.3});tone(t+.08,{f:hz(77),d:.2,g:.1,type:"triangle",rev:.5});},
    hate:function(t){[0,.09].forEach(function(d){tone(t+d,{f:hz(50),f1:hz(49),d:.1,g:.26,type:"sawtooth",lp:900,q:4,rev:.2});tone(t+d,{f:hz(51),d:.1,g:.2,type:"sawtooth",lp:900});});},
    wed:function(t){[62,69,74,69,74].forEach(function(m,j){tone(t+j*.1,{f:hz(m+12),d:.5,g:.09,type:"square",lp:2200,rev:.6});});},
    ring:function(t){tone(t,{f:hz(74),d:1.1,g:.2,type:"square",lp:1800,rev:.7});tone(t,{f:hz(74)*2.76,d:.4,g:.07,type:"triangle",rev:.6});tone(t+.22,{f:hz(74),d:.9,g:.13,type:"square",lp:1800,rev:.7});},
    turn:function(t){[57,62,60,66,64,70].forEach(function(m,j){tone(t+j*.045,{f:hz(m),f1:hz(m+3),d:.05,g:.18,type:"square",lp:2400,rev:.2});});},
    poof:function(t){noise(t,{f:1800,f1:240,a:.01,d:.18,g:.34,rev:.4});tone(t,{f:300,f1:90,d:.12,g:.2,type:"triangle"});},
    /* it cannot do that, and knows it */
    fizzle:function(t){[60,59,56].forEach(function(m,j){tone(t+j*.13,{f:hz(m),f1:hz(m-1.5),d:.13,g:.2,type:"square",lp:900});});noise(t+.42,{f:700,f1:200,d:.12,g:.2,rough:1});},
    limp:function(t){tone(t,{f:hz(58),f1:hz(53),d:.16,g:.24,type:"square",lp:900});noise(t,{f:1500,type:"bandpass",d:.02,g:.14});},
    pin:function(t){noise(t,{f:3200,type:"bandpass",q:2,d:.02,g:.4});tone(t,{f:240,f1:110,d:.07,g:.5,type:"triangle"});tone(t+.12,{f:hz(74),d:.4,g:.1,type:"square",lp:2000,rev:.6});},
    /* a promise goes off */
    goes:function(t){tone(t,{f:hz(74),d:.1,g:.16,type:"square",lp:2600,rev:.4});tone(t+.1,{f:hz(81),d:.24,g:.18,type:"square",lp:2600,rev:.5});tone(t+.1,{f:hz(69),d:.24,g:.2,type:"triangle"});},
    because:function(t){[62,66,69].forEach(function(m,j){tone(t+j*.03,{f:hz(m),d:.26,g:.15,type:"square",lp:2200,rev:.3});});tone(t,{f:hz(50),d:.3,g:.3,type:"triangle"});},
    /* a word is crossed out: a nib dragged over dry paper */
    strike:function(t){noise(t,{f:1500,f1:5200,a:.02,d:.15,g:.55,type:"bandpass",q:2.5,rough:1,rev:.3});tone(t,{f:120,f1:60,d:.12,g:.4,type:"sawtooth",lp:600});},
    /* and overwritten */
    itword:function(t){tone(t,{f:196,f1:34,d:.42,bend:.6,g:.7,type:"triangle",rev:.5});noise(t,{f:3600,f1:160,d:.2,g:.5,rough:1,rev:.7});chord(t,[38,39,44],{d:.5,g:.1,type:"sawtooth",lp:900,rev:.7});},
    /* the air goes out of the room */
    hushed:function(t){tone(t,{f:90,f1:33,a:.05,d:.9,g:.5,type:"triangle",rev:.6});noise(t,{f:2600,f1:90,a:.02,d:.6,g:.24,rev:.8});tone(t+.1,{f:hz(62),f1:hz(56),a:.3,d:.7,g:.06,type:"sawtooth",lp:900,rev:1});},
    hit:function(t,o){var k=clamp(amt(o,6)/18,.25,1);
      tone(t,{f:240+80*k,f1:46,d:.1+.08*k,bend:.7,g:.62,type:"triangle"});noise(t,{f:3600,f1:300,d:.07+.07*k,g:.42+.2*k,rough:1,rev:.18});
      tone(t,{f:150,f1:60,d:.06,g:.22,type:"square",lp:1400});},
    bighit:function(t){
      tone(t,{f:330,f1:30,d:.5,bend:.6,g:.85,type:"triangle"});noise(t,{f:5200,f1:140,d:.34,g:.7,rough:1,rev:.6});
      tone(t,{f:98,f1:41,d:.22,g:.32,type:"square",lp:900,rev:.4});noise(t+.09,{f:900,f1:120,d:.5,g:.3,rough:1,rev:.5});
      chord(t+.02,[38,39,45],{d:.5,g:.09,type:"sawtooth",lp:700,rev:.5});},
    armor:function(t){[[1250,.16],[1873,.1],[2710,.06]].forEach(function(q){tone(t,{f:q[0],f1:q[0]*.985,d:.22,g:q[1],type:"square",lp:5000,rev:.35});});
      noise(t,{f:4200,type:"bandpass",q:2,d:.05,g:.35});tone(t,{f:196,f1:180,d:.12,g:.3,type:"triangle"});},
    heal:function(t){[62,65,69,74].forEach(function(m,j){tone(t+j*.07,{f:hz(m),a:.02,d:.3,g:.15,type:"triangle",rev:.45});tone(t+j*.07,{f:hz(m+12),a:.02,d:.18,g:.045,type:"square",lp:2600,rev:.5});});},
    steal:function(t){[0,.045,.09,.135].forEach(function(d,j){tone(t+d,{f:hz(72+j*3),f1:hz(74+j*3),d:.035,g:.17,type:"square",lp:3600});});noise(t+.17,{f:700,f1:4200,d:.12,g:.24,type:"bandpass",q:1.5});},
    stuck:function(t){tone(t,{f:170,f1:92,d:.16,g:.32,type:"sawtooth",lp:700,q:7});noise(t,{f:500,f1:240,d:.13,g:.3,rough:1});tone(t+.1,{f:120,f1:210,d:.09,g:.22,type:"triangle"});},
    swallow:function(t){tone(t,{f:210,f1:88,d:.13,g:.5,type:"triangle",rev:.15});tone(t+.13,{f:110,f1:240,d:.07,g:.4,type:"triangle"});tone(t+.21,{f:190,f1:52,d:.2,g:.5,type:"triangle",rev:.3});noise(t+.12,{f:420,f1:180,d:.1,g:.22,rough:1});},
    learn:function(t){[74,69,65,62].forEach(function(m,j){tone(t+j*.1,{f:hz(m-12),f1:hz(m-12)*.98,d:.12,g:.13,type:"square",lp:1200,rev:.8});});noise(t,{f:3000,type:"bandpass",q:3,a:.05,d:.25,g:.1,rev:.4});},
    reward:function(t){[62,65,69,74,77].forEach(function(m,j){tone(t+j*.075,{f:hz(m),d:.22,g:.16,type:"square",lp:2800,rev:.3});tone(t+j*.075,{f:hz(m-12),d:.2,g:.18,type:"triangle"});});},
    door:function(t){noise(t,{f:240,f1:90,a:.05,d:.55,g:.55,rough:1,rev:.6});[0,.06,.13,.22,.33].forEach(function(d,j){tone(t+d,{f:300+j*34,f1:270+j*46,d:.045,g:.08,type:"sawtooth",lp:1500,q:8,rev:.4});});
      tone(t+.55,{f:95,f1:42,d:.22,g:.6,type:"triangle",rev:.6});noise(t+.55,{f:700,f1:120,d:.12,g:.4,rough:1,rev:.6});},
    win:function(t){[[62,0],[65,.12],[69,.24],[74,.36],[73,.6],[74,.78]].forEach(function(q){tone(t+q[1],{f:hz(q[0]),d:.3,g:.17,type:"square",lp:2600,rev:.4});tone(t+q[1],{f:hz(q[0]-12),d:.32,g:.2,type:"triangle"});});
      chord(t+.78,[50,57,66,69],{d:1.3,g:.1,type:"triangle",rev:.6});},
    lose:function(t){[62,61,57,53,50].forEach(function(m,j){tone(t+j*.24,{f:hz(m),f1:hz(m)*.96,d:.42,g:.17,type:"square",lp:1300,rev:.6});tone(t+j*.24,{f:hz(m-12),d:.4,g:.22,type:"triangle"});});
      tone(t+1.2,{f:73,f1:34,d:1.3,g:.5,type:"triangle",rev:.6});noise(t+1.2,{f:500,f1:80,d:1,g:.25,rough:1,rev:.5});},
    itrise:function(t){
      tone(t,{f:36,f1:147,a:1.25,d:.3,g:.42,type:"sawtooth",lp:620,q:3,rev:.4});tone(t,{f:38,f1:155,a:1.25,d:.3,g:.3,type:"square",lp:500,rev:.4});
      noise(t,{f:140,f1:3200,a:1.3,d:.14,g:.4,rough:1,rev:.5});
      [0,.42,.78,1.06].forEach(function(d){tone(t+d,{f:110,f1:38,d:.14,g:.5,type:"triangle"});});
      tone(t+1.45,{f:260,f1:29,d:.9,bend:.5,g:.8,type:"triangle",rev:.4});noise(t+1.45,{f:4200,f1:120,d:.6,g:.5,rough:1,rev:.7});
      chord(t+1.45,[38,44,50,51],{d:1.1,g:.1,type:"sawtooth",lp:950,rev:.7});}
  };

  /* ---------- music: each track is a tempo, a bed that hums, and a function called once per step ---------- */
  function pick(a){return a[(Math.random()*a.length)|0];}
  function bed(M,t,list){list.forEach(function(b){
    var o=ctx.createOscillator(),g=ctx.createGain(),f=ctx.createBiquadFilter(),l=ctx.createOscillator(),lg=ctx.createGain();
    o.type=b[1];o.frequency.value=hz(b[0]);o.detune.value=b[4]||0;f.type="lowpass";f.frequency.value=b[3];g.gain.value=b[2]*.42;
    l.frequency.value=.05+Math.random()*.07;lg.gain.value=b[2]*.23;l.connect(lg);lg.connect(g.gain);
    o.connect(f);f.connect(g);g.connect(M.g);o.start(t);l.start(t);M.live.push(o,l);});}
  function air(M,t,freq,q,g){var b=ctx.createBufferSource(),f=ctx.createBiquadFilter(),v=ctx.createGain(),l=ctx.createOscillator(),lg=ctx.createGain();
    b.buffer=ROUGH;b.loop=true;f.type="bandpass";f.frequency.value=freq;f.Q.value=q;v.gain.value=g;l.frequency.value=.07;lg.gain.value=freq*.35;l.connect(lg);lg.connect(f.frequency);
    b.connect(f);f.connect(v);v.connect(M.g);b.start(t);l.start(t);M.live.push(b,l);}
  function bell(M,t,m,g){tone(t,{f:hz(m),d:1.1,g:g,type:"square",lp:1500,to:M.g,send:M.g2,rev:.9});tone(t,{f:hz(m)*2.76,d:.25,g:g*.22,type:"triangle",to:M.g,send:M.g2,rev:.6});}
  function low(M,t,m,d,g){tone(t,{f:hz(m),d:d,g:g,type:"triangle",to:M.g});tone(t,{f:hz(m+12),d:d*.7,g:g*.28,type:"square",lp:520,to:M.g});}
  var T={
    /* footsteps you are not making, a cracked bell */
    crypt:{step:.52,open:function(M,t){bed(M,t,[[38,"triangle",.2,400],[50,"square",.035,330,6],[57,"square",.022,420,-7]]);air(M,t,420,1.2,.05);},
      tick:function(M,t,i){var b=i%16,sc=[62,63,65,69,70,74];
        if(b===0||b===10)low(M,t,b?37:38,.9,.36);if(b===3&&i%32>16)low(M,t,45,.5,.2);
        if(b===6||b===7&&Math.random()<.5)noise(t,{f:260,d:.07,g:.2,rough:1,to:M.g,send:M.g2,rev:.5});
        if(b===4||b===12&&Math.random()<.6||Math.random()<.07){M.m=clamp((M.m===undefined?3:M.m)+pick([-2,-1,-1,1,1,2]),0,5);bell(M,t,sc[M.m],.11);}}},
    /* water, long breaths */
    cistern:{step:.62,open:function(M,t){bed(M,t,[[35,"triangle",.22,380],[47,"triangle",.07,500,5],[54,"square",.02,500,-6]]);air(M,t,700,2.5,.045);},
      tick:function(M,t,i){var b=i%12,sc=[59,62,66,69,71,73];
        if(b===0)[47,54,pick([57,62])].forEach(function(m,j){tone(t+j*.03,{f:hz(m),a:1.6,d:3.6,g:.06,type:j?"triangle":"square",lp:700,det:j*5,to:M.g,send:M.g2,rev:.5});});
        if(b===8)low(M,t,i%24>12?42:35,1.4,.26);
        if(Math.random()<.34){var f=hz(pick(sc)+12),d=Math.random()*.3,k;for(k=0;k<3;k++)tone(t+d+k*.23,{f:f*.8,f1:f*1.35,d:.05,g:.13*Math.pow(.45,k),type:"triangle",to:M.g,send:M.g2,rev:.8});}
        if(b===5&&Math.random()<.6)bell(M,t,pick(sc),.06);}},
    /* a clock, a clerk, a low argument */
    archive:{step:.21,open:function(M,t){bed(M,t,[[36,"triangle",.17,360],[43,"square",.025,300,4]]);air(M,t,1500,3,.02);},
      tick:function(M,t,i){var b=i%16,bar=(i>>4)%4;
        if(i%4===0)noise(t,{f:i%8?2300:3100,type:"bandpass",q:6,d:.025,g:.32,to:M.g,send:M.g2,rev:.25});
        var line=[36,0,0,43,0,0,42,0,36,0,0,39,0,41,0,0][b];if(line&&(bar<3||b<8))low(M,t,line+(bar===2?1:0),.24,.27);
        if(bar%2&&b>5&&Math.random()<.45)noise(t,{f:1500+Math.random()*900,type:"bandpass",q:3,d:.018,g:.16,to:M.g,send:M.g2,rev:.2});
        if(b===2&&Math.random()<.7){var m=pick([60,63,66,67]);bell(M,t,m,.08);if(Math.random()<.5)bell(M,t+.63,m-1,.06);}}},
    /* the sentence motif, played as if at a funeral */
    title:{step:.46,open:function(M,t){bed(M,t,[[38,"triangle",.16,420],[45,"triangle",.06,420,5]]);air(M,t,520,1.5,.035);},
      tick:function(M,t,i){var b=i%16,c=[[50,57,65],[46,58,65],[43,58,62],[45,57,61]][(i>>4)%4];
        if(b===0){c.forEach(function(m,j){tone(t,{f:hz(m),a:.5,d:5.8,g:j?.05:.09,type:j?"square":"triangle",lp:j?850:500,det:j*4,to:M.g,send:M.g2,rev:.5});});low(M,t,c[0]-12,1.6,.3);}
        if(b===8)low(M,t,c[0]-12,.8,.18);
        var mel=[[62,0,65,0,69,0,0,74],[0,0,74,0,70,0,69,0],[67,0,0,65,0,62,0,0],[64,0,61,0,0,0,57,0]][(i>>4)%4][b>>1];
        if(!(b&1)&&mel&&(i%128<64||Math.random()<.6))bell(M,t,mel,.12);}},
    /* it says your motif back, falling */
    it:{step:.115,open:function(M,t){bed(M,t,[[38,"sawtooth",.05,260],[39,"sawtooth",.035,240,9]]);air(M,t,300,1.2,.06);},
      tick:function(M,t,i){var b=i%16,bar=(i>>4)%8,r=[38,38,38,41,38,38,39,37][bar];
        if(b===0||b===3||b===8||b===14&&bar%2)tone(t,{f:150,f1:40,d:.13,g:b===0?.8:.6,type:"triangle",to:M.g});
        if(b%2===0)tone(t,{f:hz(r+(b%8===6?12:0)),d:.11,g:.27,type:"square",lp:b%8?600:1000,q:3,to:M.g});
        if(b===4||b===12)noise(t,{f:1800,f1:500,d:.09,g:.32,rough:1,to:M.g,send:M.g2,rev:.3});
        if(b%4===2)noise(t,{f:6000,type:"highpass",d:.02,g:.1,to:M.g});
        if(bar%4===1&&b%4===0)bell(M,t,[74,69,65,62][b>>2]-(bar>4?1:0),.13);
        if(bar%4===3&&b===0)[62,63,68].forEach(function(m){tone(t,{f:hz(m),a:.01,d:.5,g:.06,type:"sawtooth",lp:1300,to:M.g,send:M.g2,rev:.6});});}}
  };
  var cur=null;
  function start(name,t){var g=ctx.createGain(),g2=ctx.createGain();g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(1,t+1.4);g2.gain.setValueAtTime(0,t);g2.gain.linearRampToValueAtTime(.5,t+1.4);
    g.connect(mus);g2.connect(send);var M={name:name,g:g,g2:g2,live:[],i:0,next:t+.12};T[name].open(M,t);return M;}
  function stop(M,t){[M.g,M.g2].forEach(function(g){var v=g.gain;if(v.cancelAndHoldAtTime)v.cancelAndHoldAtTime(t);else{v.cancelScheduledValues(t);v.setValueAtTime(M.t0&&t-M.t0<1.4?v.value:g===M.g?1:.5,t);}v.linearRampToValueAtTime(0,t+1.2);});
    M.live.forEach(function(o){try{o.stop(t+1.3);}catch(e){}});setTimeout(function(){try{M.g.disconnect();M.g2.disconnect();}catch(e){}},2600);}
  return {
    ctx:ctx,master:master,names:Object.keys(P),tracks:Object.keys(T),
    play:function(name,o,t){if(P[name])P[name](t===undefined?ctx.currentTime+.006:t,o||{});},
    music:function(name,t){t=t===undefined?ctx.currentTime+.02:t;if(name&&!T[name])name=null;if((cur&&cur.name)===(name||undefined)&&cur)return;if(cur){stop(cur,t);cur=null;}if(name){cur=start(name,t);cur.t0=t;}},
    fill:function(until){if(!cur)return;var st=T[cur.name].step,now=ctx.currentTime;if(cur.next<now-.05)cur.next=now+.05;
      for(var k=0;cur.next<until&&k<20000;k++){T[cur.name].tick(cur,cur.next,cur.i++);cur.next+=st;}}
  };
}

/* ---------- the live side: lazy, silent on any failure ---------- */
var E=null,dead=false,quiet=false,want=null,timer=0,last={};
function attempt(f){try{return f();}catch(e){return undefined;}}
function pulse(){attempt(function(){if(E&&E.ctx.state==="running")E.fill(E.ctx.currentTime+.45);});}
function sync(){
  if(!E)return;var on=!quiet&&!document.hidden;
  attempt(function(){E.music(on||document.hidden?(quiet?null:want):null);});
  if(on&&!timer)timer=setInterval(pulse,120);
  if(!on&&timer){clearInterval(timer);timer=0;}
  if(on)pulse();
}
function wake(){if(!E||document.hidden)return;attempt(function(){if(E.ctx.state!=="running"&&E.ctx.state!=="closed"){var p=E.ctx.resume();if(p&&p.then)p.then(pulse,function(){});}});}
function unlock(){
  if(dead)return;
  if(!E){try{var C=root.AudioContext||root.webkitAudioContext;if(!C){dead=true;return;}
      E=Engine(new C());E.master.gain.value=quiet?0:1;}catch(e){dead=true;E=null;return;}
    sync();}
  wake();
}
function norm(o){if(typeof o==="string")return {kind:o};if(typeof o==="number")return {n:o,amount:o};return o||{};}
root.Sfx={
  unlock:unlock,
  mute:function(b){quiet=!!b;if(E){attempt(function(){E.master.gain.setTargetAtTime(quiet?0:1,E.ctx.currentTime,.02);});sync();}},
  muted:function(){return quiet;},
  play:function(name,o){
    if(!E||quiet||document.hidden||E.ctx.state!=="running")return;
    var now=E.ctx.currentTime;if(last[name]!==undefined&&now-last[name]<.03)return;last[name]=now;   /* the same sound twice in one frame is just louder */
    attempt(function(){E.play(name,norm(o));});
  },
  music:function(name){want=name||null;sync();},
  _engine:Engine
};
if(root.document&&document.addEventListener){
  ["pointerup","touchend","click","keydown"].forEach(function(n){document.addEventListener(n,function(){if(!E||E.ctx.state!=="running")unlock();},{capture:true,passive:true});});
  document.addEventListener("visibilitychange",function(){if(!E)return;
    if(document.hidden){sync();attempt(function(){E.ctx.suspend();});}else{wake();sync();}});
}
})(typeof window!=="undefined"?window:globalThis);
