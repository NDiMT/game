// The one law: what the sea covers lives and floats; what it leaves is stone, as it was. The sea stops at the small one's feet.
// Everything the game knows about where things are; the page draws it, the solver walks it.
const RULES=(()=>{
const clamp=(x,a,b)=>Math.min(b,Math.max(a,x)),mix=(a,b,k)=>a+(b-a)*k,ss=(a,b,x)=>{x=clamp((x-a)/(b-a),0,1);return x*x*(3-2*x)};
const REST=2330;                                     // where the sea lies when no one holds it
const S0=[405,905],E0=[436,1478],W0=[925,1556],PALM=[190,34];      // shoulder, elbow, wrist as painted; the palm from the wrist
// the arm in one number: 0 on her lap, 1 as high as the elbow alone can take it, 1.25 at her neck, 2 beside her eyes
const KEY=[[0,E0,W0],[.34,[436,1478],[925,1360]],[.62,[436,1478],[880,1158]],[1,[436,1478],[808,880]],
           [1.25,[418,1400],[588,808]],[1.5,[600,1290],[880,745]],[1.7,[760,1210],[1075,650]],[2,[866,1150],[1140,468]]];
function arm(q){let i=0;while(i<KEY.length-2&&q>KEY[i+1][0])i++;const a=KEY[i],b=KEY[i+1],k=clamp((q-a[0])/(b[0]-a[0]),0,1);
 const E=[mix(a[1][0],b[1][0],k),mix(a[1][1],b[1][1],k)],W=[mix(a[2][0],b[2][0],k),mix(a[2][1],b[2][1],k)];return{E,W,P:[W[0]+PALM[0],W[1]+PALM[1]]}}
function qOf(y,lo,hi){let a=lo,b=hi;for(let i=0;i<24;i++){const m=(a+b)/2;arm(m).P[1]>y?a=m:b=m}return (a+b)/2}     // where the palm lies at height y
const ELBOW=1440,SHOULDER=882;                       // the joint must be under water for the arm to move from it
const LOCK={x:905,y:742,len:712,tip:1452,clear:985}; // the lock of hair: hangs before the sash; swept up past 'clear' the way is open
const ROAD=[[1012,1190],[920,1116],[850,1058],[760,985],[668,909],[572,832]];        // along the top of the sash, from its low end to her neck
const FEET={T:832},LEN=[0];for(let i=1;i<ROAD.length;i++)LEN.push(LEN[i-1]+Math.hypot(ROAD[i][0]-ROAD[i-1][0],ROAD[i][1]-ROAD[i-1][1]));
const L=LEN[LEN.length-1],BAR=34;                    // the lock stands at this much along the sash
const road=d=>{d=clamp(d,0,L);let i=0;while(i<ROAD.length-2&&d>LEN[i+1])i++;const k=(d-LEN[i])/(LEN[i+1]-LEN[i]);return[mix(ROAD[i][0],ROAD[i+1][0],k),mix(ROAD[i][1],ROAD[i+1][1],k)]};
const level=q=>q<=1&&Math.abs(arm(q).P[1]-1192)<=46; // the palm level with the sash's low end
const hairFor=s=>clamp(s+42,870,LOCK.tip);           // how high the hair lies when it floats
return{clamp,mix,ss,REST,S0,E0,W0,PALM,arm,qOf,ELBOW,SHOULDER,LOCK,ROAD,L,BAR,FEET,road,level,hairFor,EYES:512};
})();
if(typeof module!=='undefined')module.exports=RULES;
