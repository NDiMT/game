// The folk of Eaves, sculpted (tools/bake/sdf.mjs). node folk/bake/folk.mjs [name ...]  ->  folk/mesh/<name>.bin     front = +z, feet at 0; heads, arms and hats stand at their own joint (folk/figures.gd puts them there)
import * as s from "../../tools/bake/sdf.mjs";import path from "node:path";import {fileURLToPath} from "node:url";
const {ball,egg,limb,box,drum,ring,tube,bez,plate,spin,all,blend,cut,both,shell,fat,plane,warp,bump,M,mul,put,aim,seg2,poly2,curve2,Body,ss,lin,mixc}=s;
const H=Math.hypot,sin=Math.sin,cos=Math.cos,ab=Math.abs,mx=Math.max,mn=Math.min,PI=Math.PI,at2=Math.atan2;
const dir=path.join(path.dirname(fileURLToPath(import.meta.url)),"../mesh");
const m=(c,o={})=>({c:typeof c==="string"?lin(c):c,tr:0,tau:.06,gl:.4,code:0,...o});
export const gy=(a,b,y0,y1)=>{a=lin(a);b=lin(b);return (x,y,z)=>mixc(a,b,ss(y0,y1,y));};
export const K={navy:m(gy("#2A3F86","#3A5BB8",.5,1.5),{tr:.25,tau:.05,gl:.35}),navyd:m("#1F2C66",{tr:.15,gl:.35}),brass:m("#E6A43C",{gl:.9,code:2}),brassd:m("#A8662E",{gl:.75,code:2}),glove:m("#F7EAD2",{tr:.55,tau:.05,gl:.3}),
 dark:m("#2C1838",{gl:.25,code:1}),hole:m("#170C22",{gl:.1,code:1}),post:m("#8A5A52",{gl:.3,code:1}),postd:m("#5A3650",{gl:.3,code:1}),white:m("#F6EBD8",{tr:.35,tau:.05,gl:.35}),soup:m("#E2703A",{tr:.4,gl:.8}),
 plum:m(gy("#4A1E5C","#6E2F86",.2,1.5),{tr:.5,tau:.05,gl:.5}),velvet:m("#8E2A4E",{tr:.35,tau:.04,gl:.45}),black:m("#33264E",{tr:.1,gl:.6}),red:m("#D8323A",{tr:.3,tau:.03,gl:.5}),paper:m("#F4E2BE",{tr:.45,tau:.03,gl:.2}),
 sage:m(gy("#5E9C9A","#8CC7BC",.1,1.2),{tr:.5,tau:.06,gl:.3}),apron:m("#F7EEDC",{tr:.75,tau:.045,gl:.22}),bonnet:m("#F2DDC6",{tr:.8,tau:.05,gl:.25}),rib:m("#E8745E",{tr:.5,tau:.03,gl:.45}),shawl:m("#B65A78",{tr:.55,tau:.045,gl:.25}),boot:m("#6A3440",{gl:.6,code:1}),
 oil:m((x,y,z)=>mixc(mixc(lin("#B8791C"),lin("#F2B632"),ss(.0,1.2,y)),lin("#7A4A1C"),.35*ss(.2,1,sin(at2(x,z)*7+.6)*.5+.5)),{tr:.45,tau:.05,gl:.92}),hatoil:m("#F6BE38",{tr:.5,tau:.045,gl:.95}),hatin:m("#5A3420",{gl:.6}),sleeve:m("#E0A028",{tr:.4,tau:.05,gl:.9}),hand:m("#EFC6A2",{tr:.5,tau:.06,gl:.35}),
 lead:m("#6C7496",{gl:.7,code:2}),cord:m("#F0CD8E",{tr:.3,tau:.03,gl:.2}),lamp:m("#FFC878",{code:4}),wood:m("#B5713F",{tr:.1,gl:.45}),cloth:m("#F8EFE0",{tr:.6,tau:.04,gl:.25}),china:m("#F4F4F8",{gl:.9,code:1,tr:.15}),tea:m("#9A4A28",{gl:.95,tr:.3}),feather:m("#3AA6A0",{tr:.7,tau:.03,gl:.5}),steel:m("#C4D0E4",{gl:.95,code:2})};
const prof=(P,n=8)=>{const c=curve2(P,n),ys=c.map(q=>q[1]),y=(mx(...ys)+mn(...ys))/2;const q=spin(poly2(c),1);q.b=[0,y,0,mx(...c.map(p=>H(mx(0,p[0]),p[1]-y)))+.02];return q;};            // a closed smooth outline turned round y (x >= 0 side; points left of the axis close it)
const fold=(a,n,amp,y0,y1)=>warp(a,(x,y,z)=>{const t=1-ss(y0,y1,y),k=1+amp*t*cos(at2(x,z)*n+.6);return [x/k,y,z/k];},.12,.8);
const flat=(a,kx,kz)=>({f:(x,y,z)=>a.f(x/kx,y,z/kz)*mn(kx,kz),b:[a.b[0],a.b[1],a.b[2],a.b[3]*mx(kx,kz)]});
const glove=(at,rot,k=1,mat=K.glove)=>put(blend(.022,egg(0,-.05,0,.052,.066,.032),...[0,1,2].map(i=>tube([[(i-1)*.032,-.09,0],[(i-1)*.036,-.15,.006],[(i-1)*.037,-.20,.02]],t=>.021-.005*t)),tube([[.045,-.03,.01],[.082,-.07,.022],[.088,-.11,.03]],t=>.021-.004*t)),at,rot,k);
const Z={};
// ------------------------------------------------ Captain Speaking
Z.captain_body=()=>{const b=new Body();
  b.add(flat(prof([[-.2,.60],[.20,.57,1],[.335,.60],[.30,.78],[.235,1.02],[.265,1.22],[.285,1.36],[.20,1.50],[.085,1.55],[-.1,1.56]]),1,.80),K.navy);
  b.add(flat(ring(0,.605,0,.318,.022,.03),1,.8),K.brass);b.add(flat(ring(0,1.02,0,.238,.02,.045),1,.8),K.dark);b.add(box(0,1.02,.205,.045,.045,.018,.012),K.brass);
  b.add(blend(.03,drum(0,.28,0,.105,.34,.02,.125),ball(0,-.02,0,.16)),K.post);for(const y of[.20,.24,.46])b.add(ring(0,y,0,.112+y*.02,.012,.014),y===.46?K.brassd:K.postd);      // below the knees he is a post
  for(const k of[-1,1]){b.add(ball(k*.275,1.40,0,.115),K.navy,{k:.09});b.add(put(drum(0,0,0,.125,.018,.012),[k*.285,1.485,0],[0,0,k*-16]),K.brass,{k:.012});for(let i=0;i<9;i++){const a=(i/8-.5)*PI*1.05+(k>0?0:PI),X=k*.285+cos(a)*.125*.98,Zz=sin(a)*.125;b.add(limb([X,1.475-.28*ab(X-k*.285)*.3,Zz],[X+cos(a)*.018,1.405,Zz*1.08],.013,.011),K.brass);}}
  for(const k of[-1,1])for(let i=0;i<4;i++)b.add(egg(k*(.075+i*.014),1.13+i*.088,.215+.012*i-(i===3?.035:0),.021,.021,.014),K.brass);
  b.add(put(blend(.02,egg(0,0,0,.055,.035,.012),egg(.03,-.045,0,.026,.05,.010)),[-.215,1.41,.155],[-24,-34,0]),K.soup);                                       // the soup on the epaulette's side
  b.add(tube(bez([-.30,1.38,0],[-.42,1.16,-.08],[-.36,1.0,-.20],[-.08,1.02,-.245],8),t=>.082-.02*t),K.navy,{k:.03});b.add(put(ring(0,0,0,.066,.018,.03),[-.15,1.008,-.245],[0,0,86]),K.brass);b.add(glove([-.13,1.01,-.25],[0,0,80],.95),K.glove);
  b.add(ring(0,1.555,0,.088,.026,.035),K.brass);return [b,{cell:.016,tris:1900,lo:420,floor:1}];};
Z.captain_horn=()=>{const b=new Body();                                            // joint: the neck
  const P=bez([0,-.05,0],[0,.22,-.09],[0,.46,-.08],[0,.315,.10],14);b.add(tube(P,t=>.062+.010*sin(t*3)),K.brass);
  const e=[0,.315,.10],ax=[9,0,0];const bell=put(spin(poly2(curve2([[-.1,-.02],[.066,-.02],[.07,.05],[.10,.115],[.185,.165],[.225,.175],[.222,.185],[.16,.178],[-.1,.178]],8)),.3),e,[90+ax[0],0,0]);b.add(bell,K.brass,{k:.01});
  b.sub(put(spin(poly2(curve2([[-.1,.04],[.045,.05],[.075,.115],[.175,.20],[.2,.26],[-.1,.26]],8)),.3),e,[90+ax[0],0,0]));b.add(put(drum(0,.055,0,.06,.012),e,[90+ax[0],0,0]),K.hole);
  b.add(put(ring(0,0,0,.224,.013),[0,.315+.18*-sin(ax[0]*PI/180),.10+.18*cos(ax[0]*PI/180)],[90+ax[0],0,0]),K.brassd);for(const t of[3,9])b.add(put(ring(0,0,0,.070,.013,.016),P[t],aim(P[t],P[t+1])),K.brassd);return [b,{cell:.010,tris:900,lo:260}];};
Z.captain_hat=()=>{const b=new Body();                                             // joint: the middle of the band, 0 at its lower edge
  b.add(flat(prof([[-.2,.0],[.20,.0,1],[.212,.05],[.215,.10],[.30,.165],[.50,.215],[.555,.262],[.50,.30],[.30,.312],[-.2,.325]]),1,.94),K.navy);b.add(ring(0,.052,0,.212,.012,.05),K.brass);b.add(flat(ring(0,.258,0,.545,.016),1,.94),K.brass);
  b.add({f:(x,y,z)=>{const r=H(x*.96,z-.06),d=mx(r-.335,-(z-.12)),yy=ab(y+.005+.55*(z-.15)*(z-.15)+.10*(z-.15)+x*x*.55)-.014;return (H(mx(d+.01,0),mx(yy+.006,0))+mn(mx(d+.01,yy+.006),0)-.006)*.75;},b:[0,-.03,.2,.36]},K.dark);
  for(const k of[-1,1])for(let i=0;i<4;i++){const a=(.28+i*.22)*k,r=.305;b.add(put(egg(0,0,0,.012,.034,.008),[sin(a)*r*.98,-.055+.02*i*i*.3+.012,.06+cos(a)*r],[-70,a*57,k*34]),K.brass);}
  b.add(put(blend(.02,ball(0,.03,0,.042),egg(0,-.02,0,.055,.03,.02)),[0,.15,.235],[24,0,0]),K.brass);b.add(ball(0,.327,0,.022),K.brass);return [b,{cell:.014,tris:900,lo:220}];};
const sleeve=(cm,r0,r1,L)=>{const b=new Body();b.add(limb([0,.0,0],[0,-L,0],r0,r1),cm);return b;};
Z.captain_upper=()=>[sleeve(K.navy,.088,.072,.28),{cell:.014,tris:120,lo:50}];
Z.captain_fore=()=>{const b=sleeve(K.navy,.072,.060,.22);b.add(ring(0,-.20,0,.062,.016,.028),K.brass);b.add(glove([0,-.22,0],[0,0,0],1.05),K.glove);return [b,{cell:.010,tris:420,lo:110}];};
// ------------------------------------------------ The Sevens
Z.sevens_body=()=>{const b=new Body(),W=.36;
  const coat=warp(blend(.16,...[-1,1].map(k=>put(prof([[-.2,.0],[.42,.0,1],[.44,.06],[.37,.5],[.28,.95],[.285,1.22],[.17,1.40],[.085,1.45],[-.1,1.46]]),[k*W,0,0])),egg(0,.62,0,.5,.62,.27)),(x,y,z)=>{const k=1+.035*(1-ss(.1,.9,y))*cos(at2(x*.7,z)*13);return [x/k,y,z/(k*.80)];},.1,.72);b.add(coat,K.plum);
  for(const k of[-1,1]){const X=k*W;b.add(put(egg(0,0,0,.105,.21,.03),[X,1.14,.215],[-7,k*6,0]),K.white,{k:.012});for(let i=0;i<3;i++)b.add(ball(X,1.02+i*.09,.246-.008*i,.012),K.brass);
    for(const q of[-1,1])b.add(put(blend(.02,egg(0,0,0,.05,.16,.022),egg(q*.03,.07,0,.055,.06,.02)),[X+q*.125,1.17,.205],[-9,k*6+q*18,q*-17]),k<0?K.black:K.velvet);
    b.add(ring(X,1.435,0,.088,.022,.05),K.white);b.add(drum(X,1.455,0,.07,.03),K.hole);
    if(k<0)for(const q of[-1,1])b.add(put(egg(q*.045,0,0,.045,.032,.02),[X,1.385,.145],[0,0,q*8]),K.red,{k:.01});else{for(let i=0;i<7;i++){const a=i/7*2*PI;b.add(ball(X+cos(a)*.024,1.37+sin(a)*.024,.15,.019),K.feather);}b.add(ball(X,1.37,.163,.016),K.brass);}}
  return [b,{cell:.018,tris:2000,lo:420,floor:1}];};
Z.sevens_bowler=()=>{const b=new Body();b.add(prof([[-.2,.0],[.20,.0],[.285,.015],[.33,.055],[.325,.075],[.27,.045],[.212,.05],[.205,.14],[.16,.235],[.08,.268],[-.2,.275]]),K.black);b.add(ring(0,.066,0,.208,.013,.032),K.velvet);b.add(put(egg(0,0,0,.05,.028,.012),[.20,.07,.06],[0,70,0]),K.velvet);return [b,{cell:.012,tris:640,lo:160}];};

Z.sevens_storm=()=>{const b=new Body();                                            // hers: a wide brim that has been through weather
  const brim={f:(x,y,z)=>{const r=H(x,z),a=at2(z,x),w=.05*sin(a*3+.8)*ss(.15,.44,r)+.022*sin(a*7)*ss(.2,.44,r),R=.43+.03*sin(a*5);const d=r-R,q=ab(y-.03-w)-.017;return (H(mx(d+.01,0),mx(q+.008,0))+mn(mx(d+.01,q+.008),0)-.008)*.7;},b:[0,.03,0,.5]};b.add(brim,K.velvet);
  b.add(prof([[-.2,.0],[.19,.0],[.20,.10],[.165,.19],[.08,.225],[-.2,.23]]),K.velvet,{k:.03});b.add(ring(0,.06,0,.196,.014,.03),K.brass);
  for(const[a,l,t]of[[200,.42,.9],[232,.36,.7],[170,.33,1.05]]){const q=a*PI/180,c=[cos(q)*.17,.10,sin(q)*.17],e=[cos(q+.5)*.40,.10+l,sin(q+.5)*.34],g=[cos(q+1.1)*.50*t,.05+l*.95,sin(q+1.1)*.46*t];b.add(tube(bez(c,[c[0],c[1]+.2,c[2]],e,g,9),t=>.018+.040*sin(t*PI)**.8),K.feather);}
  for(const[a,r,c]of[[60,.052,K.red],[20,.04,K.rib],[95,.036,K.paper]]){const q=a*PI/180;for(let i=0;i<5;i++){const e=i/5*2*PI;b.add(put(egg(cos(e)*r*.8,sin(e)*r*.8,0,r*.72,r*.6,r*.4),[cos(q)*.205,.085,sin(q)*.205],[0,90-a,0]),c,{k:.01});}b.add(ball(cos(q)*.235,.085,sin(q)*.235,r*.4),K.brass);}
  b.add(limb([-.42,.20,.14],[.44,.10,.10],.008,.006),K.steel);b.add(ball(-.43,.201,.141,.030),K.brass);return [b,{cell:.012,tris:1100,lo:220}];};
Z.sevens_menu=()=>{const b=new Body();for(const k of[-1,1])b.add(put(box(k*.145,0,0,.145,.20,.008,.006),[0,0,0],[0,k*-20,0]),K.paper);for(const k of[-1,1]){b.add(put(all(...[0,1,2,3,4].map(i=>box(k*.145,.07-i*.045,.010,.05+.03*((i*7)%3),.006,.003,.002))),[0,0,0],[0,k*-20,0]),K.velvet);b.add(put(all(box(k*.145,.185,.009,.14,.004,.003,.002),box(k*.145,-.185,.009,.14,.004,.003,.002)),[0,0,0],[0,k*-20,0]),K.brass);}b.add(put(ball(.145,.14,.006,.022),[0,0,0],[0,-20,0]),K.red);return [b,{cell:.007,tris:420,lo:60}];};
Z.sevens_arm_h=()=>{const b=sleeve(K.black,.082,.066,.20);b.add(limb([0,-.20,0],[0,-.38,.13],.066,.058),K.black,{k:.03});b.add(put(ring(0,0,0,.055,.014,.025),[0,-.385,.135],[-36,0,0]),K.white);b.add(ball(.045,-.37,.165,.014),K.brass);b.add(glove([0,-.395,.14],[-60,0,0],1),K.glove);return [b,{cell:.011,tris:480,lo:120}];};
Z.sevens_arm_i=()=>{const b=sleeve(K.velvet,.09,.075,.13);b.add(ring(0,-.14,0,.074,.02,.03),K.feather);b.add(limb([0,-.14,0],[0,-.20,0],.058,.055),K.white,{k:.02});b.add(limb([0,-.20,0],[0,-.38,.13],.055,.042),K.white,{k:.03});for(let i=0;i<3;i++)b.add(put(ring(0,0,0,.047-.002*i,.009),[0,-.33-.02*i,.095+.014*i],[-36,0,0]),K.brass);b.add(glove([0,-.385,.135],[-60,0,0],.94),K.glove);return [b,{cell:.011,tris:480,lo:120}];};
Z.sevens_table=()=>{const b=new Body();                                            // foot at 0, top at .74; the cloth hangs
  b.add({f:(x,y,z)=>{const a=at2(z*1.9,x),w=(.030*sin(a*11)+.018*sin(a*5+1))*(1-ss(.25,.72,y)),q=H(x/1.0,z/.52)-1,d=q*.52*(1-.1)-w-.06*(1-ss(0,.74,y));return mx(mx(d,y-.74),.12+.04*sin(a*11)-y)*.62;},b:[0,.42,0,1.2]},K.cloth);b.add({f:(x,y,z)=>{const q=(H(x/1.0,z/.52)-1)*.50;return (H(mx(q+.02,0),mx(ab(y-.735)-.01,0))-.012)*.8;},b:[0,.735,0,1.1]},K.cloth);
  for(const k of[-1,1])for(const q of[-1,1])b.add(limb([k*.55,.02,q*.22],[k*.5,.3,q*.2],.035,.045),K.wood);
  for(const[i,p]of[[-.62,.10],[-.34,.27],[0,.33],[.34,.27],[.62,.10]].entries()){const[x,z]=p;b.add(drum(x,.762,z,.085,.008,.006,.10),K.china);if(i!==2){b.add(put(prof([[-.1,.0],[.036,.0],[.060,.035],[.070,.088],[-.1,.088]]),[x,.77,z]),K.china);b.add(drum(x,.858,z,.056,.006,.003),K.tea);b.add(put(ring(0,0,0,.024,.011),[x+.076,.815,z],[90,20,0]),K.china);}}
  b.add(limb([-.12,.768,-.12],[.13,.772,-.20],.011,.010),K.wood);for(const k of[-1,0,1])b.add(tube([[.13,.772,-.20],[.17+.005*k,.775,-.212+k*.028],[.27,.785,-.245+k*.030]],.006),K.steel);
  b.add(blend(.02,ball(-.38,.80,-.16,.055),egg(-.30,.785,-.14,.05,.035,.045)),K.red);b.add(box(.44,.79,-.18,.09,.035,.06,.01),K.wood);b.add(box(.44,.828,-.18,.094,.006,.064,.004),K.brass);b.add(limb([.0,.75,.02],[.0,.95,.02],.03,.02),K.brass);b.add(ball(0,.985,.02,.028),K.lamp);
  return [b,{cell:.0125,tris:2600,lo:300,floor:1}];};
Z.cup=()=>{const b=new Body();b.add(shell(prof([[-.1,.0],[.03,.0],[.055,.03],[.064,.085],[-.1,.085]]),.010),K.china);b.add(drum(0,.058,0,.054,.003),K.tea);b.add(ring(0,.072,0,.063,.004),K.red);b.add(put(ring(0,0,0,.022,.007),[.072,.04,0],[90,0,0]),K.china);return [b,{cell:.006,tris:260,lo:60}];};
// ------------------------------------------------ Hush
Z.hush_body=()=>{const b=new Body();
  b.add(fold(prof([[-.2,.09],[.46,.09,1],[.475,.13],[.38,.42],[.255,.80],[.20,.98],[.235,1.16],[.17,1.30],[.075,1.36],[-.1,1.37]]),9,.055,.1,.9),K.sage);
  b.add(both(fold(prof([[-.2,.20],[.475,.20,1],[.485,.24],[.395,.44],[.272,.80],[.218,.97],[.2,1.0],[-.1,1.0]]),9,.055,.1,.9),{f:(x,y,z)=>mx(-z+.06,ab(x)-.28-.16*(1-y)),b:null},.03),K.apron);b.add(ring(0,.985,0,.215,.022,.030),K.apron);
  for(const k of[-1,1]){b.add(put(egg(0,0,0,.10,.055,.03),[k*.085,.99,-.23],[0,k*18,k*28]),K.apron);b.add(limb([k*.04,.96,-.24],[k*.10,.62,-.36],.035,.05),K.apron);}
  b.add({f:(x,y,z)=>{const t=ss(1.40,1.0,y),R=.10+.235*t**.8+.012*cos(at2(x,z)*12)*t;const e=mx(H(x,z*1.08)-R,mx(y-1.38,(1.02+.10*ab(x)/.3-(z<0?.16:0))-y));return e*.7;},b:[0,1.2,0,.42]},K.shawl,{k:.01});for(let i=0;i<12;i++){const a=(i+.5)/12*2*PI,R=.318,y0=1.03+.10*ab(sin(a)*R)/.3-(cos(a)<0?.16:0);b.add(limb([sin(a)*R,y0,cos(a)*R*.93],[sin(a)*R*1.05,y0-.06,cos(a)*R*.97],.010,.007),K.shawl);}
  for(const k of[-1,1])b.add(tube(bez([k*.22,1.14,.03],[k*.34,.98,.10],[k*.26,.90,.26],[k*.06,.93,.305],8),t=>.068-.014*t),K.sage,{k:.02});b.add(blend(.02,egg(-.02,.93,.325,.075,.045,.045),egg(.03,.945,.335,.06,.04,.04)),K.hand);b.add(ball(0,1.20,.235,.03),K.rib);
  return [b,{cell:.016,tris:1900,lo:400,floor:1}];};
Z.hush_foot=()=>{const b=new Body();b.add(blend(.05,egg(0,.055,.09,.06,.05,.11),egg(0,.09,0,.055,.09,.06)),K.boot);b.add(limb([0,.10,0],[0,.24,-.02],.045,.045),K.white);return [b,{cell:.011,tris:150,lo:60}];};      // joint: the heel
Z.hush_bonnet=()=>{const b=new Body();                                             // joint: the neck. Deep as a cave, opening to +z
  const out=blend(.08,egg(0,.20,-.04,.235,.25,.25),put(drum(0,0,0,.235,.17,.04,.285),[0,.205,.10],[84,0,0])),inn=blend(.06,egg(0,.20,-.02,.185,.20,.20),put(drum(0,.12,0,.19,.20,.03,.25),[0,.205,.10],[84,0,0]));
  b.add(cut(out,inn,.02),{...K.bonnet,c:(x,y,z)=>mixc(lin("#F2DDC6"),lin("#7A3F5C"),H(x,y-.205)<.225-.02*(z<.1)&&z>-.2&&inn.f(x,y,z)<.03?1:0)});
  for(let i=0;i<22;i++){const a=i/22*2*PI;if(ab(a-PI*1.5)<.42)continue;b.add(put(egg(0,0,0,.050,.042,.030),[cos(a)*.285,.205+sin(a)*.285+.012,.275],[0,0,a*57.3]),K.apron,{k:.022});}
  b.add(put(ring(0,0,0,.246,.016,.022),[0,.19,-.045],[84,0,0]),K.rib);b.add(tube(bez([-.20,.02,.08],[-.13,-.07,.13],[-.05,-.09,.16],[0,-.085,.17],6),.018),K.rib);b.add(tube(bez([.20,.02,.08],[.13,-.07,.13],[.05,-.09,.16],[0,-.085,.17],6),.018),K.rib);for(const k of[-1,1]){b.add(put(egg(k*.05,0,0,.055,.035,.018),[0,-.085,.185],[0,0,k*14]),K.rib);b.add(limb([k*.01,-.09,.185],[k*.055,-.22,.20],.014,.02),K.rib);}
  return [b,{cell:.013,tris:1500,lo:300}];};
Z.hush_lamp=()=>{const b=new Body();b.add(egg(0,0,0,.045,.065,.045),K.lamp);b.add(blend(.01,drum(0,-.075,0,.045,.016),drum(0,.072,0,.03,.012)),K.brass);b.add(tube(bez([0,.08,0],[0,.14,0],[0,.15,-.03],[0,.17,-.06],5),.006),K.brass);return [b,{cell:.008,tris:220,lo:60}];};
// ------------------------------------------------ Old Mark
Z.mark_body=()=>{const b=new Body();
  b.add(fold(prof([[-.2,.02],[.56,.02,1],[.585,.06],[.47,.36],[.33,.80],[.22,1.12],[.12,1.26],[-.1,1.28]]),7,.085,.0,1.05),K.oil);b.add(fold(shell(prof([[-.2,.72],[.40,.70,1],[.42,.74],[.335,.92],[.235,1.13],[.13,1.27],[-.1,1.28]]),.03),9,.05,.7,1.1),K.oil,{k:.01});
  for(let i=0;i<4;i++)b.add(put(blend(.012,box(0,0,0,.065,.022,.022,.012),ball(.055,0,.018,.024)),[.0,.86+i*.095-.0,.355-.048*i],[-22,0,-8]),K.brass);b.add(tube(bez([-.36,.60,.20],[-.20,.50,.42],[.18,.48,.44],[.36,.58,.24],8),.026),K.cord);for(let i=0;i<4;i++)b.add(put(ring(0,0,0,.075+.012*i,.020),[.26,.44+.01*i,.37+.012*i],[78,30,0]),K.cord);
  return [b,{cell:.018,tris:1700,lo:380,floor:1}];};
Z.mark_hat=()=>{const b=new Body();                                                // joint: where it sits on the coat; the hat is all there is
  b.add({f:(x,y,z)=>{const r=H(x,z),a=at2(x,z),back=.5-.5*cos(a),R=.36+.17*back,y0=.13-.34*mx(0,r-.16)-.25*back*mx(0,r-.18),d=r-R,q=ab(y-y0)-.018;return (H(mx(d+.012,0),mx(q+.01,0))+mn(mx(d+.012,q+.01),0)-.010)*.68;},b:[0,.08,-.05,.58]},K.hatoil);
  b.add(prof([[-.2,.02],[.225,.02],[.235,.10],[.215,.24],[.15,.35],[.06,.385],[-.2,.39]]),K.hatoil,{k:.05});for(let i=0;i<4;i++){const a=i*PI/2+.5;b.add(tube([0,.35,.7,1].map(t=>[cos(a)*(.055+.18*sin(t*1.45)),.388-.25*t*t,sin(a)*(.055+.18*sin(t*1.45))]),.009),K.sleeve,{k:.01});}
  b.add(ball(0,.392,0,.024),K.brass);b.add(drum(0,.02,0,.20,.02),K.hole);return [b,{cell:.013,tris:900,lo:200}];};
Z.mark_arm=()=>{const b=new Body();                                                // joint: the shoulder; reaches out to +z, the hand at z .66
  b.add(tube(bez([0,0,0],[.02,-.02,.22],[.02,.02,.40],[0,.06,.56],9),t=>.095-.018*t),K.sleeve);b.add(put(ring(0,0,0,.082,.02,.03),[0,.062,.56],[90,0,0]),K.sleeve);b.add(put(blend(.022,egg(0,-.05,0,.05,.062,.04),...[0,1,2].map(i=>tube([[(i-1)*.034,-.08,.01],[(i-1)*.035,-.125,.03],[(i-1)*.034,-.12,.075]],.020)),tube([[.045,-.03,.02],[.05,-.06,.06],[.02,-.085,.085]],.019)),[0,.07,.58],[-90,0,0]),K.hand);return [b,{cell:.012,tris:420,lo:110}];};
Z.mark_lead=()=>{const b=new Body();b.add(prof([[-.1,-.16],[.03,-.16],[.046,-.13],[.040,-.02],[.018,.01],[-.1,.012]]),K.lead);b.add(put(ring(0,0,0,.018,.006),[0,.02,0],[90,0,0]),K.brass);for(const y of[-.1,-.05])b.add(ring(0,y,0,.042,.006),K.brass);return [b,{cell:.007,tris:160,lo:50}];};
Z.mark_cord=()=>{const b=new Body();b.add(drum(0,-.5,0,.010,.5,.004),K.cord);return [b,{cell:.006,tris:60,lo:24}];};          // one metre down from 0
Z.place=()=>{const b=new Body();b.add(drum(0,.05,0,.25,.05,.04,.235),K.shawl);b.add(ring(0,.095,0,.20,.010),K.brass);b.add(drum(0,.11,0,.11,.010,.008,.12),K.china);return [b,{cell:.014,tris:260,lo:70,floor:1}];};
// ------------------------------------------------ Deep Roots: one arm out of the ground
Z.root_arm=()=>{const b=new Body(),P=bez([0,-.15,0],[.10,.55,.05],[-.16,.95,-.05],[.20,1.05,.10],14),k=m((x,y,z)=>mixc(lin("#5A3350"),lin("#C98A5E"),ss(.0,1.1,y)),{tr:.3,tau:.04,gl:.5});
  b.add(tube(P,t=>.105*(1-t)**.75+.012),k);b.add(tube(bez([.20,1.05,.10],[.34,1.06,.13],[.36,.92,.14],[.27,.92,.13],8),t=>.018*(1-t)+.008),k);for(const[i,d]of[[3,1],[6,-1],[9,1]]){const p=P[i];b.add(tube(bez(p,[p[0]+d*.10,p[1]+.04,p[2]+.08],[p[0]+d*.18,p[1]+.16,p[2]+.10],[p[0]+d*.15,p[1]+.24,p[2]+.05],7),t=>.034*(1-t)+.008),k,{k:.03});}
  for(const i of[2,5,8])b.add(ball(P[i][0]+.05,P[i][1],P[i][2]+.03,.045),k,{k:.04});return [b,{cell:.014,tris:420,lo:110}];};
// ------------------------------------------------ what comes back to Hush's step: a washed bowl, a red thread in it
Z.bowl=()=>{const b=new Body();b.add(shell(prof([[-.1,.0],[.07,.0],[.085,.02],[.15,.07],[.185,.135],[-.1,.135]],6),.014),K.china);b.add(ring(0,.128,0,.180,.009),K.brass);b.add(tube(bez([-.11,.055,.02],[.02,.02,.14],[.05,.03,-.13],[.10,.12,.05],14),()=>.011),K.red);b.add(tube(bez([.10,.12,.05],[.15,.17,.08],[.19,.16,.09],[.235,.05,.12],8),()=>.010),K.red);return [b,{cell:.009,tris:360,lo:70}];};
const want=process.argv.slice(2);for(const k in Z)if(!want.length||want.includes(k)){const[b,o]=Z[k]();s.bake(k,b,{ao:.45,crease:40,...o},dir);}
