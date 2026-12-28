import { workSites } from './projects.js';

export const SIZE=[5760,4440], STRETCH=.76;
// An's standing figure is about 86 world units tall (roughly 1.7 m).
export const landMetres=units=>Math.round(units/5)/10;
export const START={x:2570,y:3680};
export const ISLANDS=[
  [2310,2200,1880,1760,'Đảo Trăng'],
  [5020,3310,565,685,'Hòn Mầm'],
  [5050,1030,570,695,'Hòn Mắt'],
];
export const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
export const clamp=(n,lo,hi)=>Math.max(lo,Math.min(n,hi));
export function random(seed) {
  return ()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296);
}
export function island(x,y) {
  return x<4360?0:y>2200?1:2;
}
// Signed distance in island units. Positive values are on land.
export function shore(x,y) {
  const id=island(x,y), [cx,cy,rx,ry]=ISLANDS[id];
  const a=(x-cx)/rx,b=(y-cy)/ry,t=Math.atan2(b,a);
  const waviness=.043*Math.sin(5*t+id)+.029*Math.sin(8*t+1.3)+.016*Math.sin(14*t)+.009*Math.cos(21*t);
  return (1+waviness-Math.sqrt(a*a+b*b))*ry;
}
export const zone=(x,y)=>island(x,y)?ISLANDS[island(x,y)][4]:
  y<1550?x<1910?'Vách Đỏ':'Đồi Gió':y<2790?x<2090?'Rừng tre':'Thung Dương':x<1860?'Bãi Lưới':'Bãi Trăng';
export function site(id,name,x,y,sheet,frame,size) {
  return {id,name,x,y,sheet,frame,size,kind:'site'};
}
export const SITES=[
  site('wreck','Xác tàu',2830,3790,'v',15,254),
  site('spring','Suối Lưng Đồi',2200,3080,'well',0,130),
  site('bay','Bác Bảy',1100,2940,'l',6,90),
  site('mai','Mai',5160,3150,'l',7,87),
  site('mine','Vách Đỏ',1440,1320,'f',5,138),
  site('hill','Trạm Đồi Gió',2830,920,'v',14,190),
  site('light','Hải đăng',5180,930,'v',3,304),
  site('boat1','Về bến',4475,3330,'v',10,141),
  site('boat2','Về bến',4530,1120,'v',10,141),
  site('buoy0','Phao rừng tre',990,2080,'buoy',0,66),
  site('buoy1','Phao Hòn Mầm',5310,3580,'buoy',0,66),
  site('buoy2','Phao Hòn Mắt',5230,580,'buoy',0,66),
  site('shoal','Bãi cá',2210,4030,'fish',0,94),
  site('pool','Vũng cá',425,2480,'fish',0,94),
  site('lagoon','Đầm cá',4980,3980,'fish',0,94),
];
export const NOTES_AT=[[2130,3450],[1450,3060],[4960,2830],[1130,1390],
  [3810,2070],[2530,1100],[860,2330],[3150,2930],[5390,3300],[4790,980],[5240,1420],[3260,1500]];
export const NODES = {
  palm:['Dừa cao',0,190,2.7,{wood:6,coco:2,fiber:1},'axe',340],
  wood:['Cây rừng',2,208,3,{wood:12,fiber:3},'axe',270],
  bamboo:['Tre',3,166,2.2,{wood:6,fiber:9},'axe',210],
  rock:['Đá tảng',4,117,2.8,{stone:12},'pick',270],
  ore:['Vỉa đồng',5,108,3.3,{ore:4,stone:2},'pick',350],
  fruit:['Quả rừng',6,84,1.2,{fruit:5,seed:1},null,260],
  banana:['Chuối',7,133,1.4,{fruit:4,fiber:2},null,270],
  stick:['Cành khô',8,64,.55,{wood:3},null,105],
  pebble:['Đá cuội',9,57,.55,{stone:3},null,115],
  cotton:['Bông vải',10,69,.8,{fiber:8},null,125],
  herb:['Lá thuốc',11,56,.9,{herb:3},null,175],
  shell:['Vỏ ốc',15,38,.7,{stone:2,fiber:1},null,155],
};
export const FAUNA = {
  boar:['Lợn rừng',8,108,8,49],deer:['Hươu sao',10,109,4,52],
  crab:['Cua đỏ',13,41,1,34],bird:['Cò trắng',14,65,2,41],hen:['Gà rừng',12,56,2,44],
};
export function generate() {
  const rng=random(947022), nodes=[], animals=[], decor=[];
  const sites=SITES.map(s=>({...s}));
  NOTES_AT.forEach(([x,y],i)=>sites.push(site('note'+i,'Thư trong rương',x,y,'v',13,66)));
  function add(type,x,y) {
    const [name,frame,size]=NODES[type];
    nodes.push({kind:'node',id:'n'+nodes.length,type,name,x,y,sheet:'f',
      frame:type==='palm'&&rng()<.35?1:frame,size:size*(.84+.33*rng()),flip:rng()<.5,ready:0});
  }
  for(const [type,dx,dy] of [
    ['stick',-78,24],['pebble',75,69],['cotton',-146,-69],['palm',153,-75],['stick',183,52],
    ['fruit',-292,-117],['pebble',-259,90],['herb',348,-22],['palm',-360,8],
    ['banana',-399,-162],['cotton',-245,18],['wood',325,-218],['palm',-481,98],
    ['bamboo',-315,-316],['rock',380,30],['stick',-20,-187],['cotton',62,-261],
  ]) add(type,START.x+dx,START.y+dy);
  for(let i=0;i<3600;i++) {
    const x=Math.round(240+rng()*5420),y=Math.round(220+rng()*3990);
    const d=shore(x,y);
    if(d<20||dist({x,y},START)<346||sites.some(s=>dist(s,{x,y})<s.size*.45+74))continue;
    const field=Math.sin(x*.009+y*.008)*Math.sin(y*.014);
    if(field<-.35 && d>160) continue;
    const pool=d<119?['shell','stick','pebble','palm','shell']:
      (y<1590&&x<2100)||island(x,y)===2?['rock','ore','rock','ore','pebble','wood','herb','palm']:
      x<1900&&y<2900?['bamboo','bamboo','cotton','wood','herb','stick','fruit','pebble']:
      ['wood','palm','palm','banana','stick','pebble','cotton','cotton','fruit','herb','rock','wood','bamboo'];
    const type=pool[Math.floor(rng()*pool.length)];
    const radius=NODES[type][2]*.31+17;
    if(nodes.some(n=>Math.abs(n.x-x)<154&&dist(n,{x,y})<n.size*.31+radius)) continue;
    add(type,x,y);
  }
  for(let i=0;i<5200;i++) {
    const x=rng()*SIZE[0],y=rng()*SIZE[1],d=shore(x,y);
    if(d<120||dist({x,y},START)<135)continue;
    const large=rng()>.87;
    decor.push({kind:'decor',x,y,sheet:'f',frame:12+Math.floor(rng()*3),size:large?52+rng()*32:12+rng()*29,flip:rng()<.5});
  }
  function fauna(type,x,y) {
    const [name,frame,size,hp]=FAUNA[type];
    animals.push({kind:'animal',id:'a'+animals.length,type,x,y,sx:x,sy:y,name,frame,
      sheet:'l',size,hp,angle:rng()*6,wait:rng()*4,phase:'walk',ready:0});
  }
  fauna('deer',2350,3510);fauna('crab',2700,3810);fauna('bird',2220,3800);
  for(const [type,n] of [['boar',15],['deer',17],['hen',19],['crab',24],['bird',16]]){
    for(let i=0;i<n;) {
      const x=Math.round(320+rng()*5200),y=Math.round(320+rng()*3800),d=shore(x,y);
      if(d<(type==='boar'?240:25)||(type==='crab'||type==='bird'?d>145:d<140)||
        (type==='boar'&&(y>2500||island(x,y)))||dist(START,{x,y})<450)continue;
      fauna(type,x,y); i++;
    }
  }
  // Keep the first foundry supplied before the offshore mine opens.
  const quarry=random(6729);
  for(let i=0,extra=0;i<450&&extra<9;i++){
    const x=Math.round(990+quarry()*951),y=Math.round(900+quarry()*625);
    if(shore(x,y)<100||sites.some(s=>dist(s,{x,y})<145)||nodes.some(n=>dist(n,{x,y})<103))continue;
    add('ore',x,y);extra++;
  }
  for(const o of workSites()){
    const origin={x:o.x,y:o.y};
    for(let n=0;n<180;n++){
      if(shore(o.x,o.y)>75&&!sites.some(s=>dist(o,s)<158)&&!nodes.some(t=>dist(o,t)<(t.size*.22+61)))break;
      o.x=origin.x+Math.cos(n*2.4)*n*1.7;o.y=origin.y+Math.sin(n*2.4)*n*1.7;
    }
    sites.push(o);
  }
  // Thin after generation. V1 stores timers by node ID and wildlife by
  // index, so keep their original random sequence, IDs and site positions.
  const keep=[],starter=new Set([0,1,2,3,5,6,8,11,13]);
  const sorted=nodes.slice().sort((a,b)=>
    Number(b.type==='ore')-Number(a.type==='ore')||Number(+a.id.slice(1)>16)-Number(+b.id.slice(1)>16));
  for(const n of sorted){
    const id=+n.id.slice(1);
    if(id<17&&!starter.has(id))continue;
    const first=id<17;
    const camp=dist(START,n)<645;
    const mineral=n.type==='ore';
    if(!first&&!mineral){
      if(camp&&Math.abs(n.x-START.x)<505&&n.y>3250)continue;
      if(sites.some(o=>dist(o,n)<o.size*.48+n.size*.4+63))continue;
      if(keep.some(o=>Math.abs(o.x-n.x)<315&&
        Math.hypot(o.x-n.x,(o.y-n.y)*.83)<(o.size+n.size)*.37+(camp?113:60)))continue;
    }
    n.size*=n.size>105?.92:1;
    keep.push(n);
  }
  const ground=[];
  for(const d of decor){
    if(d.size<40||dist(START,d)<450||d.frame===13&&d.size<64)continue;
    if(keep.some(n=>dist(d,n)<n.size*.39+51)||sites.some(o=>dist(d,o)<130)||
      ground.some(o=>dist(d,o)<180))continue;
    d.size*=.66;
    ground.push(d);
  }
  return {sites,nodes:keep,animals,decor:ground};
}
