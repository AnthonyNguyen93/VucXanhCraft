import { clamp, random, dist } from './world.js';
import { diveTargets, sitesBelow, targetBelow, entryX, dodgeSpan } from './expedition.js';

// Small articulated figures are drawn in local coordinates. Each limb turns
// around a joint, with delayed follow-through at the ankles, wrists and tail.
function inks(c){
  const path=(s,f,l,w=1)=>{
    const p=new Path2D(s);
    if(f){c.fillStyle=f;c.fill(p);}
    if(l){c.strokeStyle=l;c.lineWidth=w;c.stroke(p);}
  };
  const oval=(x,y,rx,ry,f,a=0)=>{
    c.beginPath();c.ellipse(x,y,rx,ry,a,0,Math.PI*2);c.fillStyle=f;c.fill();
  };
  const line=(x,y,u,v,w,f)=>{
    c.beginPath();c.moveTo(x,y);c.lineTo(u,v);c.lineWidth=w;c.strokeStyle=f;c.stroke();
  };
  const fade=(y,h,...colors)=>{
    const a=c.createLinearGradient(0,y,0,h);
    colors.forEach((col,i)=>a.addColorStop(i/(colors.length-1),col));return a;
  };
  const halo=(x,y,r,color)=>{
    const a=c.createRadialGradient(x,y,0,x,y,r);a.addColorStop(0,color);a.addColorStop(1,color.slice(0,7)+'00');oval(x,y,r,r,a);
  };
  return {path,line,oval,fade,halo};
}
function humanFace(c,male,t,mask=false){
  const {oval,path,line}=inks(c);
  const skin='#eba061',edge='#482c2e';
  const wind=Math.sin(t*4);
  if(!male){
    path(`M-6 -7 Q-18 -15 -20 -4 Q-26 ${-2+wind*6} -38 ${6+wind*8} Q-24 ${9+wind*5} -15 3 L-4 1`,'#392331',edge);
    oval(-14,-5,3,4,'#e54e33');
  }
  path('M-10 -3 Q-9 -14 3 -12 Q11 -11 11 -2 L13 2 L11 3 Q10 11 3 11 L-4 9 L-9 5Z',skin,edge,1.1);
  path('M-9 1 Q-1 10 10 6 Q10 11 4 11 L-4 9Z',male?'#af644a':'#d47e4f');
  path('M-9 6 Q-15 3 -13 -7 L-16 -7 L-10 -11 L-12 -15 L-5 -13 Q5 -21 14 -12 L11 -11 L14 -7 Q6 -5 2 -9 L-4 -2 L-6 4Z','#30202b','#281b27',1.4);
  path('M-12 -7 Q-6 -16 7 -13 L-4 -10 L-1 -12Z','#734334');
  oval(-6,2,2.6,3.4,skin);
  if(mask){
    line(-10,-2,10,0,4,'#162f45');
    path('M2 -5 L13 -5 Q18 0 13 4 L4 4 Q0 1 2 -5Z','#55c8dd','#132939',2);
    line(6,-3,11,-3,1.5,'#fff9db');oval(11,7,3,3,'#123346');
  }else{
    line(3,-3,8,-4,1.5,edge);
    oval(6.8,-.5,1.6,Math.sin(t*3)>.99?.3:2.2,'#301b25');oval(7,-1.3,.55,.55,'#fffbe2');
    line(7,6,10,5.5,.9,edge);
  }
}
export function walkFigure(c,x,y,k,male,t,opts={}){
  const {oval,path,line,fade}=inks(c),{stride=0,lean=0,weapon,hit=0,act='',dress=false}=opts;
  const skin='#e99d61',dark='#112b3b',coat=dress?male?'#0f7373':'#c23837':male?'#13777a':'#e4a144';
  c.save();c.translate(x,y);c.scale(k*(opts.dir||1),k);c.lineCap='round';c.lineJoin='round';
  const hip=-39+Math.abs(stride)*3+lean*14;
  for(const side of [-1,1]){
    const bend=side*stride,footX=side*6+bend*15,footY=-6-Math.max(0,-bend)*9;
    const kneeX=side*5+bend*6+lean*15,kneeY=hip*.54;
    line(side*5,hip,kneeX,kneeY,12,side<0?dark:'#314859');
    line(kneeX,kneeY,footX,footY,9,side<0?dark:'#2b4051');
    line(footX,footY-4,footX,footY+2,10,'#4b2c24');line(footX,footY+2,footX+7,footY+3,7,'#422925');
    line(footX-4,footY-4,footX+3,footY-3,1.8,'#c78d49');
  }
  c.translate(0,hip);c.rotate(lean*.87+.04*Math.sin(t*3));
  const swing=act==='chop'?hit*1.9-1:act==='drink'?-1.35:act==='fish'?-.38:act==='lift'?.95:
    weapon?-.18-hit*.27:.96-stride*.59;
  function arm(far){
    c.save();c.translate(far?6:-6,-23);c.rotate(far?.95+stride*.67:swing);
    line(0,0,11,4,9,far?'#184850':coat);
    line(11,4,23,1,6,far?'#ba6845':skin);oval(23,1,4,4,skin);
    if(!far){
      c.translate(23,1);
      if(act==='drink')path('M-3 2L-3 -10L0 -12L0 -17H6V-12L8 -9V2Z','#75c5c8',dark,1.7);
      else if(act==='fish'){
        line(-4,3,44,-18,3,'#774632');line(44,-18,65,45,1,'#ffefdb');
      }else if(act==='chop'){
        line(-6,5,16,-21,4,'#73432b');
        path(weapon==='pick'?'M7 -24Q20 -27 30 -12L18 -18L2 -21Z':'M10 -26L26 -21L29 -11L16 -15L9 -20Z',opts.copper?'#ea7742':'#adc7c9',dark,1.2);
      }else if(weapon){
        c.translate(hit*19,0);
        if(weapon==='bow')path('M0 -28 Q21 0 0 28 L-9 0Z',null,'#f6bb62',2.4);
        const end=weapon==='blade'?19:43;
        line(-14,0,end,0,4,'#8d5231');
        path('M'+(end-7)+' -4L'+(end+11)+' 0L'+(end-7)+' 5Z',weapon==='harpoon'?'#ff9c59':'#e2ffff',dark,1);
        if(weapon==='harpoon')for(const sign of [-1,1])line(end-6,0,end+6,sign*7,2.7,'#ffbd74');
      }
    }
    c.restore();
  }
  arm(true);
  if(!dress)path('M-8 -30Q-19 -31 -20 -20L-18 -5Q-12 0 -6 -4Z','#85512a','#462e2b',1.5);
  path('M-13 1L-13 -22Q-9 -34 8 -30L13 -23L11 2Z',fade(-30,4,coat,coat,dress?'#712d35':'#14505c'),dark,1.5);
  if(dress)path('M-12 -8L11 -8L19 27Q2 36 -19 28Z',coat,'#ffc65f',1.6);
  line(-10,-23,8,-3,4,'#663c2b');line(-11,-1,10,-1,5,'#502b20');line(4,-1,9,-1,4,'#f5be61');
  path(`M-8 -31L10 -31L6 -21L-9 -27Q-20 -22 -32 ${-29+4*Math.sin(5*t)}L-17 -31Z`,dress?'#ffda78':'#d5482b');
  c.save();c.translate(0,-40+Math.sin(t*2)*.8);humanFace(c,male,t);c.restore();
  arm(false);c.restore();
}
function diver(c,g,d,t){
  const {path,line,oval}=inks(c),male=g.s.avatar==='man',suit=male?'#14797d':'#d47b28';
  c.save();c.scale(d.dir,1);c.rotate(d.time<.8?-.92+1.95*d.time:.055*Math.sin(t*3));
  const stroke=t*(d.move?10:4.1);
  for(let j=-1;j<=1;j+=2){
    const a=Math.sin(stroke+j*1.58),knee=7*a,ankle=15*a+5*Math.cos(stroke+j*1.58);
    line(-9,j*3,-29,knee,10,j>0?'#234661':'#112b44');
    line(-29,knee,-45,ankle,7,j>0?'#335d77':'#0a2339');
    c.save();c.translate(-45,ankle);c.rotate(-a*.57);
    if(g.stat('fins')){
      path('M2 -3L-18 -8L-26 -5L-23 1L-27 6L-14 6L3 2Z','#e6ac36','#153142',1.4);
      line(-3,0,-20,-2,1.5,'#ffe88b');
    }else line(0,0,-8,1,7,'#482e2b');
    c.restore();
  }
  line(11,1,32,-4,7,'#ce7241');
  path('M-16 -7Q5 -15 20 -6L18 7Q4 14 -16 6Z',suit,'#0e2940',2);
  line(-8,-7,-8,7,4,'#0b2941');
  if(g.stat('air')){
    line(-11,-11,12,-11,11,'#052838');line(-11,-12,11,-12,8,'#90d1c6');line(3,-16,3,-9,4,'#224457');
    path('M10 -14Q38 -16 37 5',null,'#102438',2);
  }
  c.save();c.translate(26,-2);humanFace(c,male,t,g.stat('mask'));c.restore();
  const aim=g.stat('speargun')||g.stat('spear')||g.stat('harpoon'),arm=d.fx>0?21:aim?13:12+7*Math.sin(stroke);
  if(aim){
    const gun=g.stat('speargun');
    line(9,12,56,12,gun?5:3,gun?'#102234':'#905539');
    if(gun){line(19,11,31,11,4,'#fa933d');line(17,12,15,18,4,'#142939');}
    if(!d.flash)path('M32 11H56V8L66 12L56 16V13H32Z','#eefdf6');
  }
  line(9,3,17,arm,7,suit);line(17,arm,33,arm-1,5,'#f4ac71');
  oval(34,arm-1,4,3,'#ffc38a');c.restore();
}
function beast(c,d,t){
  const {oval,path,line,fade,halo}=inks(c),a=d.foe;
  if(!a.hp)return;
  const warn=a.phase==='warn',rush=a.phase==='charge',rest=a.phase==='rest';
  const breath=Math.sin(t*(warn?13:4)),swing=Math.sin(t*(rush?12:5));
  c.save();c.translate(a.x,a.y);c.scale(a.dir,1);
  if(a.blink>0)c.globalAlpha=.5;
  if(d.i===1){
    c.translate(0,5*breath);
    // The caudal fin follows a travelling wave along the spine.
    c.save();c.translate(-67,1);c.rotate(.38*swing);
    path('M6 -9Q-22 -11 -38 -39Q-42 -18 -33 0Q-46 14 -39 30Q-20 9 7 7Z','#30496b','#142c47',2);
    c.restore();
    path('M-32 -16 Q-21 -38 -27 -53 Q-6 -45 8 -19Z','#386580','#172b47',2);
    path('M-76 -7 Q-8 -37 50 -18 Q99 -2 59 11 L43 21 Q0 31 -75 6Z',fade(-25,22,'#8bc2c4','#406384','#203e5a','#d7ebd6'),'#142943',2);
    path('M-47 10 Q8 14 63 1L41 20Q9 28 -47 10Z','#e9e7ca');
    path(`M36 5 L69 2 L54 ${warn?24:13} L38 9Z`,'#501e31');
    for(let j=0;j<5;j++)path(`M${40+5*j} 4 l3 ${warn?8:4} l3 -5Z`,'#fff7cf');
    for(let j=0;j<3;j++)line(14-j*6,-8,10-j*6,3,2,'#142d43');
    path(`M7 1 Q-12 5 -32 ${42+breath*5} L2 19Z`,'#244862','#132f4c',2);
    line(36,-18,44,-4,2,'#ffc098');line(31,-17,37,-6,1.3,'#efb69b');
    oval(48,-6,5,4,'#152437');oval(49,-6,2,2,'#ffc766');
  }else if(d.i===2){
    c.translate(0,6*breath);halo(0,0,112,'#24e9e362');
    for(let i=0;i<8;i++){
      let x=-19+i*6,y=9;
      for(let j=1;j<16;j++){
        const angle=(i-3.5)*.46+Math.sin(t*3+i*.74-j*.33)*.96+(rush||warn?1.4:0);
        const u=x+Math.sin(angle)*6,v=y+Math.cos(angle)*6;
        line(x,y,u,v,13-j*.72,i%2?'#ac4275':'#602e68');
        if(j%3===0)oval(u,v,2.1,1.6,'#ffb287');
        x=u;y=v;
      }
    }
    path('M-19 16Q-57 -12 -24 -48Q-2 -75 23 -42Q47 -4 20 17Z',fade(-60,24,'#fb875f','#af447d','#47245d'),'#371f52',2);
    for(let i=0;i<6;i++)oval(-20+i*7,-26+6*Math.cos(i),2,3,'#62efda');
    for(const side of [-1,1]){
      oval(15*side,-3,12,14,'#451e4b');oval(15*side,-4,9,10,'#ffd272');oval(15*side+3,-4,3,warn?9:6,'#152647');
    }
    halo(0,-46,25,'#71fff4dd');oval(0,-46,5,6,'#e1fff6');
  }else{
    const lift=rush?20:warn?-7:rest?-5:breath*2;
    c.translate(0,-lift);
    path(`M-41 -9 C-99 -4 -76 ${-68+17*swing} -105 ${-25+8*swing}`,null,'#151b34',10);
    for(const j of [-1,1])for(const k of [-1,1]){
      const step=warn?0:Math.sin(t*8+j*1.5+k*1.5)*(a.phase==='watch'?16:3);
      const knee=j*35-11+step*.55;
      const foot=j*(rush?63:38)+step;
      const y=39+lift-Math.max(0,step*.55);
      const col=k<0?'#0a1727':'#27344a';
      line(j*35,-2,knee,18,14,col);line(knee,18,foot,y,9,col);line(foot,y,foot+8,y,8,col);
      for(let f=3;f<=9;f+=3)line(foot+f,y,foot+f+3,y+4,1.4,'#ffe5bf');
    }
    path('M-54 4 Q-68 -33 -30 -31 L2 -23 Q43 -46 56 -7 Q29 12 1 6 L-40 14Z',fade(-36,18,'#566981','#21283b','#101726'),'#0b1425',2);
    for(let i=0;i<6;i++){
      const x=-23+i*10;
      path(`M${x} -19 l-7 ${-16-i*2} l16 15Z`,'#e89842','#823640',1.4);
      line(x,-17,x-7,-3,3,'#bc6949');
    }
    c.save();c.translate(47,-17+breath*2);
    path('M-22 -7L-30 -34L-8 -23L11 -24L23 -36L21 -10L30 4L23 20L0 24L-20 13Z','#263248','#101322',2);
    path('M-19 -9L2 -2L6 13L-10 4Z M10 -2L23 -8L14 8Z','#d28645');
    path('M-11 -5L1 -2L-5 1Z M11 -1L21 -5L14 1Z','#ffed71');
    oval(14,10,13,8,'#b87550');oval(19,6,6,4,'#180f17');
    if(warn||rush){oval(15,17,12,8,'#50172c');path('M5 11L10 23L12 11M18 11L21 22L25 10','#fff0bb');}
    for(let k=0;k<3;k++)line(8,10+k*3,-20,6+k*8,.8,'#f8d9a4');
    c.restore();
  }
  c.restore();
}
function littleFish(c,x,y,s,t,color){
  const {oval,path}=inks(c);c.save();c.translate(x,y);c.scale(s,Math.abs(s));
  path(`M-9 0L${-17+Math.sin(7*t)*3} -6V6Z`,color);
  oval(0,0,12,6,color);oval(1,-1,2,5,'#fff4c2');oval(7,-2,1.4,1.4,'#172a3c');c.restore();
}
function reef(c,x,y,h,color,t){
  const {path,oval}=inks(c);
  c.save();c.translate(x,y);c.scale(h/60,h/60);c.rotate(Math.sin(t*.8+x)*.074);
  for(let n=-2;n<=2;n++){
    c.save();c.rotate(n*.46);c.scale(1,1-Math.abs(n)*.16);
    path('M0 0 Q-6 -34 2 -58 M-2 -24 Q-17 -27 -16 -39 M0 -38 Q11 -41 10 -54',null,color,6);
    oval(2,-58,3,3,'#ffdfac');oval(10,-54,2,2,'#fbecb6');c.restore();
  }c.restore();
}
function skiff(c,t){
  const {line,path}=inks(c);
  c.save();c.translate(entryX,-6+3*Math.sin(t*2));c.rotate(.035*Math.cos(t));
  path('M-117 -17Q20 -3 120 -28L90 8Q5 28 -98 8Z','#6f3623','#271c28',3);
  path('M-114 -16Q12 -1 118 -28L104 -12Q-10 9 -108 -8Z','#edad52');
  line(-10,-5,-10,-164,6,'#54282a');
  path('M-16 -154Q-94 -77 -92 -30L-15 -39Z','#fa8844','#7e3b2b',2);
  path('M-4 -145Q79 -54 87 -45L-4 -29Z','#fff1bf','#b06833',2);
  path(`M-11 -165Q-40 ${-177+Math.sin(t*4)*12} -63 -161L-10 -148Z`,'#c93e34');
  c.restore();
}
function underWorld(c,g,d,t,l,r,h){
  const {oval,path,line,fade,halo}=inks(c),rng=random(415+d.i),floor=sitesBelow[d.i].depth*24+97;
  const cave=d.i===2;
  c.fillStyle=fade(-300,0,'#4397bb','#98e7ec','#ffde9f');
  c.fillRect(l,-1800,r-l,1800);
  halo(495,-134,135,'#fff1b0ee');oval(495,-134,44,44,'#fff7d8');
  for(let i=0;i<17;i++){
    const x=200*i-600,y=-40-rng()*67;
    path(`M${x-250} 10 Q${x} ${y*1.95} ${x+170} 0Z`,i%2?'#387777':'#578b87');
  }
  if(!g.s.voyage){
    path('M-630 -300 Q-102 -191 158 -59L236 0H-630Z','#366e48');
    path('M-630 -70 Q117 -64 255 0H-630Z','#ebc181');
    path('M-240 -58L207 -19H257V-5L-240 -22Z','#925439');
    for(let j=0;j<4;j++)line(82+j*50,-24,82+j*50,35,10,'#4d3334');
  }
  c.fillStyle=fade(0,Math.max(540,floor+80),'#60e1d6','#10768d',cave?'#172753':'#103d63','#06172c');
  c.fillRect(l,0,r-l,1800);
  for(let i=0;i<24;i++){
    const x=i*126-600+Math.sin(t*.23+i)*45,w=15+rng()*115;
    path(`M${x} 0h${w}l-305 850h${-w*2}Z`,fade(0,780,'#f6ffe41d','#96f9fc00'));
  }
  for(let j=0;j<60;j++){
    const x=(j*37)%2080-390,y=Math.sin(j-t*2)*4;
    line(x,y,x+20+rng()*70,y+1,2.6,'#fdffe89a');
  }
  if(g.s.voyage){
    line(entryX,0,entryX,floor-19,2.5,'#8c8c79');
    path(`M250 ${floor-45}v36m-18 -17q18 31 36 0m-24 -11h12`,null,'#243849',5);skiff(c,t);
  }
  for(let j=0;j<32;j++){
    const x=j*80-530-d.x*.12,y=floor-40-rng()*173;
    path(`M${x-155} ${floor+5} Q${x-60} ${y} ${x} ${y} L${x+100} ${floor+10}Z`,'#0d365452');
  }
  for(let i=0;i<23;i++){
    const x=((t*31+i*317)%1900)-230,y=floor*.23+rng()*floor*.52+12*Math.sin(t+i);
    littleFish(c,x,y,.42+rng()*.46,t+i,i%2?'#9af4ee7d':'#ffe99380');
  }
  if(d.i===1){
    c.save();c.translate(968,floor-58);c.rotate(-.18);
    path('M-251 -56L-80 -37L-58 -10L-46 -41L60 -25L220 -51L177 43L-177 80Z','#653e38','#183942',5);
    for(let i=-3;i<=3;i++){
      line(i*48,-35,i*48+2,-55-rng()*47,8,'#50423b');
      oval(i*48,3,16,16,'#aa7948');oval(i*48,3,12,12,'#152e37');
    }
    line(67,-36,45,-251,12,'#543c31');line(-21,-210,125,-232,9,'#694338');
    path('M44 -211L-128 -49M45 -223L152 -53',null,'#334445',2);
    path('M46 -241L-22 -225L-7 -207L-31 -178L45 -201Z','#ab493a');
    c.restore();
  }
  if(cave){
    for(let j=0;j<24;j++){
      const x=540+j*47,y=246+rng()*127;
      path(`M${x-124} 224 Q${x} ${y} ${x+100} 222 L${x+145} 298 L${x+20} ${y+115} L${x-44} 290Z`,'#101f46aa');
      halo(x+21,y+114,24,'#77ffd885');
    }
  }
  c.fillStyle=fade(floor-40,floor+190,cave?'#404c79':'#6aa695','#153753','#06182b');
  c.fillRect(l,floor,r-l,1600);
  for(let i=0;i<65;i++){
    const x=-260+i*32,y=floor+Math.sin(x/72)*13;
    oval(x,y,29+rng()*36,17+rng()*21,i%2?'#175063':'#205673');
    if(i%3===0)reef(c,x,y,28+rng()*58,['#e37266','#51c9a8','#f5ac6d','#cd6790'][i%4],t);
    if(i%2===0)oval(x,y+27,45,19,'#103053');
  }
  for(const o of diveTargets(d.i)){
    if(d.loot.includes(o.id))continue;
    const x=o.x,y=o.y+Math.sin(2*t+o.x)*3;
    halo(x,y,69,o.id==='cache'?'#ffbf5577':'#63fff690');
    c.save();c.translate(x,y);
    if(o.id==='cache'){
      path('M-29 -14Q0 -33 29 -14V18H-29Z','#833c29','#e9ac51',3);
      line(-29,-5,29,-5,5,'#ffc85f');line(0,-7,0,3,9,'#ffdc90');
    }else if(o.id==='fish'){
      for(let j=-1;j<=1;j++)littleFish(c,j*17,j*14,1.2,t+j,'#f69742');
    }else if(o.id==='kelp'||o.id==='coral')reef(c,0,19,39,o.id==='kelp'?'#7fcb64':'#f2815e',t);
    else if(d.i===1||d.i===2){
      path('M-22 -18H22V18H-22Z','#804c2b','#ffe387',3);
      line(-12,-17,-12,16,4,'#edb159');line(12,-17,12,16,4,'#edb159');oval(0,0,6,6,'#64ffe1');
    }else{
      path('M0 14 Q-47 -5 -24 -22 Q-18 -35 -7 -29 Q1 -39 11 -29 Q28 -31 28 -15 Q43 1 0 14','#eda981','#ffdba8',2);
      for(let m=-2;m<=2;m++)line(0,12,m*11,-23+Math.abs(m)*3,2,'#ac5460');
      oval(0,9,27,8,'#822c4a');oval(0,0,11,11,'#fff4d7');oval(-3,-3,4,4,'#fff');
    }
    c.restore();
  }
  for(let i=0;i<160;i++){
    const x=rng()*1850-170+8*Math.sin(i+t),y=(i*51+1100-t*7%1100)%1100;
    oval(x,y,1.5,1.5,'#cffffa75');
  }
}
function woods(c,t,l,r,trees){
  const {line,path,fade,oval,halo}=inks(c),rng=random(13);
  c.fillStyle=fade(-520,175,'#114747','#9cc797','#fadaa0','#227365','#09273c');c.fillRect(l,-1600,r-l,3300);
  for(let j=0;j<82;j++){
    const x=j*40-900,w=6+rng()*26;
    const col=j%4?'#15504e3c':'#12474289';
    line(x,50,x+Math.cos(j)*135,-620,w,col);
    for(let m=0;m<4;m++)oval(x+Math.cos(j)*100,-335+rng()*226,w*3.6,w*1.8,col);
  }
  for(let j=0;j<16;j++){
    const x=j*207-650;
    path(`M${x} -570 l118 0 -300 630 -187 0Z`,fade(-570,66,'#fff8b200','#fff8b234','#fbb25300'));
    path(`M${x} -360 q-20 176 42 204 t47 -167`,null,'#23594e',3);
  }
  for(let j=0;j<12;j++){
    const x=j*233-515,s=360+rng()*240;
    if(x+s<l||x-s>r)continue;
    c.save();c.translate(x,16);c.rotate(Math.sin(t*.72+j)*.012);
    c.globalAlpha=.45;c.drawImage(trees,trees.width*.5,0,trees.width/4,trees.height/4,-s*.45,-s,s,s);c.restore();
  }
  c.fillStyle=fade(36,166,'#c4a768','#705448','#153630');c.fillRect(l,36,r-l,1400);
  for(let j=0;j<87;j++){
    const x=j*33-700;
    oval(x,27,42,17,'#36653b');oval(x,124,51,28,'#184235');
    for(let k=0;k<6;k++)oval(x+7*k,18,6,14+rng()*25,j%2?'#4c9145':'#488049',k*.42-1);
    halo(x+21*Math.sin(t+j),-60-rng()*180+13*Math.cos(t*2+j),6,'#ffffacbb');
  }
  for(let j=0;j<220;j++){
    const x=l+rng()*(r-l),y=48+rng()*65;
    oval(x,y,rng()*8+2,1.5,j%4?'#71382257':'#ffe48d93',rng()*.32);
    if(j%6===0)oval(x,y+105,48,27,j%12?'#12312d':'#174033');
  }
  for(let j=0;j<45;j++){
    const x=j*61-500,y=154+Math.sin(j*5)*25;
    for(let k=0;k<6;k++){
      const a=k-3+Math.sin(j+t)*.11;
      oval(x+a*9,y,8,23+rng()*25,k%2?'#0d5147':'#286347',a*.41);
    }
  }
}
export function wildFrame(view,g){
  const {c,w,h,dpr,t}=view,d=g.s.explore,land=d.i===4,a=d.foe;
  const {line,path,oval,halo}=inks(c);
  const zoom=clamp(Math.min(w/(w<h?470:900),h/610),.47,1.36);
  const track=land||a.hp>0&&a.phase!=='idle';
  const z=track?Math.min(zoom,w/(Math.abs(d.x-a.x)+206)):zoom;
  const cx=w/2,cy=h*(land?.55:.48),camX=track?(d.x+a.x)*.5:d.x;
  view.wildCam={cx,cy,x:camX,y:d.y,z};
  const left=camX-cx/z,right=camX+cx/z;
  c.setTransform(dpr,0,0,dpr,0,0);c.save();c.lineCap='round';c.lineJoin='round';
  c.translate(cx,cy);c.scale(z,z);c.translate(-camX,-d.y);
  if(land)woods(c,t,left,right,view.art.f);else underWorld(c,g,d,t,left,right,h);
  if(a.hp&&a.phase==='warn'){
    if(d.i===2){
      c.strokeStyle='#ff9870';c.lineWidth=3;
      c.beginPath();c.arc(a.to,a.ty,78+6*Math.sin(15*t),0,7);c.stroke();
    }
    line(a.x,a.y,a.to,a.ty,59,'#ff3c4277');line(a.x,a.y,a.to,a.ty,3,'#fff0a3');
    halo(a.x,a.y,119,'#ff3c2490');
  }
  if(a.hp&&a.phase==='charge'){
    for(let j=0;j<16;j++){
      const u=j/16,x=a.x+(a.from-a.x)*u,y=a.y+(a.sy-a.y)*u+27*Math.sin(j*1.4);
      oval(x,y,2+u*6,1+u*3,land?'#ffed9890':d.i===2?'#7deaf4b5':'#e4ffff9c');
    }
  }
  beast(c,d,t);
  if(a.hp){
    line(a.x-43,a.y-87,a.x+43,a.y-87,9,'#111832');
    line(a.x-43,a.y-87,a.x-43+86*a.hp/a.max,a.y-87,5,'#ff7056');
  }
  c.save();c.translate(d.x,d.y);
  if(d.hit>.67)c.globalAlpha=.58;
  if(d.dodge>0){c.translate(0,-Math.sin(d.dodge/dodgeSpan*Math.PI)*56);halo(0,0,65,'#c5fffe98');}
  if(land)walkFigure(c,0,42,1.09,g.s.avatar==='man',t,{stride:d.move?Math.sin(t*12):0,weapon:g.s.weapon,hit:d.flash*2.6,dir:d.dir});
  else{
    if(d.time<.8){
      const u=d.time/.8;c.translate(-63*(1-u),-76*(1-u)-88*Math.sin(Math.PI*u));c.rotate(u*.54);
    }
    if(g.stat('mask')){
      c.save();c.scale(d.dir,1);
      path('M32 0L287 -95V116Z','#ffeab91f');c.restore();
    }
    for(let j=0;j<9;j++){
      const age=(d.time*.6+j*.113)%1;
      if(d.y<age*98)continue;
      c.strokeStyle='#c4fff8a6';c.lineWidth=1.3;c.beginPath();c.arc(29*d.dir-age*29+Math.sin(t*3+j)*6,-age*98,2+j%4,0,7);c.stroke();
    }
    diver(c,g,d,t);
  }
  c.restore();
  if(d.shot){
    const s=d.shot,u=s.t/s.span;
    const x=s.x+(s.tx-s.x)*u,y=s.y+(s.ty-s.y)*u;
    c.save();c.translate(x,y);c.rotate(Math.atan2(s.ty-s.y,s.tx-s.x));line(-39,0,0,0,3,'#ffe4b0');path('M7 0L-6 -5V5Z','#fdfafa');c.restore();
  }
  const target=d.auto==='exit'?{x:entryX,y:0}:d.auto==='air'?{x:d.x,y:0}:targetBelow(g);
  if(target){
    const x=clamp(target.x,left+48/z,right-48/z),y=clamp(target.y-54,d.y-h*.22/z,d.y+h*.19/z);
    c.save();c.translate(x,y+Math.sin(t*4)*5);
    if(dist(target,d)>200)c.rotate(Math.atan2(target.y-d.y,target.x-d.x)-Math.PI/2);
    path('M-13 -12L0 -7L13 -12L0 8Z','#ffe98a','#664531',2);c.restore();
  }
  if(d.time>.54&&d.time<1.5&&!land){
    const f=d.time-.54;
    for(let j=0;j<22;j++)oval(entryX+f*(j-11)*9,f*(f*310-130-62*Math.sin(j)),3,4,'#cdfff9b0');
  }
  c.restore();
  if(d.hit>.6){c.fillStyle='#fd52442b';c.fillRect(0,0,w,h);}
}
// Story panels use the same cast, costumes and movement as the playable map.
export function vignette(canvas,g,kind){
  const c=canvas.getContext('2d'),{line,path,oval,fade,halo}=inks(c);
  const dawn=kind==='baby',storm=kind==='intro',male=g?.s.avatar==='man';
  c.save();c.scale(2,2);
  c.fillStyle=fade(0,156,storm?'#10253e':dawn?'#2582a2':'#50385f',storm?'#426979':'#ee8970','#ffdb86');
  c.fillRect(0,0,480,200);
  halo(341,90,104,'#ffd484dc');oval(341,90,30,30,'#fff4c3');
  path('M0 100 Q43 32 79 66L118 52L212 102L304 99L395 60L481 23V140H0Z','#27515a');
  c.fillStyle=fade(96,200,'#389394','#173854');c.fillRect(0,96,480,112);
  const rng=random(26);
  for(let i=0;i<156;i++){
    const y=rng()*94,x=rng()*480;
    line(x,97+y,x+rng()*33,97+y,1,Math.abs(x-330)<50?'#ffd586':'#9fe6c596');
  }
  path('M48 81L54 18H69L76 81Z','#f9dbaa');line(52,35,70,35,7,'#b94937');
  path('M46 14L61 4L77 14V18H46Z','#482c36');
  if(!storm){halo(61,21,28,'#ffe68ab3');path('M60 20L350 0V33Z','#ffeda42d');}
  path('M0 72L79 66L158 113H0Z','#133b3b');
  if(storm){
    c.save();c.translate(154,134);c.scale(.6,.6);skiff(c,3);c.restore();
    for(let k=0;k<140;k++){let x=rng()*480,y=rng()*200;line(x,y,x-12,y+22,1,'#caeefe82');}
    path('M105 0L89 28L102 26L85 52L115 21H98L118 0Z','#fffad3');
  }else{
    path('M0 155 Q105 139 254 151L481 132V201H0Z','#322e37');
    for(const side of [-1,1]){
      const x=240+134*side;
      line(x,168,x,15,5,'#61382d');
      for(let j=0;j<10;j++)oval(x+9*Math.sin(j*8),24+j*11,5,13,'#55895a',j*1.2);
    }
    path('M105 15Q239 47 375 15',null,'#4f3735',2);
    for(let i=0;i<11;i++){
      const x=105+i*27,y=22+16*Math.sin(i*.314);
      halo(x,y,17,'#ffc45dbf');oval(x,y,5,7,i%2?'#ffcf65':'#fff1c5');
    }
    walkFigure(c,208,163,1.15,male,0,{dress:true,dir:1});
    walkFigure(c,274,163,1.15,!male,1,{dress:true,dir:-1});
    if(dawn){
      path('M204 134H278Q277 172 243 172Q207 171 204 134Z','#c47138','#fab865',3);
      oval(242,131,28,10,'#ffefbf');oval(226,127,10,10,'#ffc18f');
      line(224,127,227,127,1.6,'#542d33');oval(248,130,18,9,'#f7d66d');
    }
    for(let i=0;i<56;i++)oval(rng()*480,164+rng()*36,3,1.4,i%2?'#ffc858':'#ee7556',i);
  }
  c.restore();
}
