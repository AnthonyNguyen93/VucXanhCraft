import { clamp, dist, shore } from './world.js';

// The diver is local to an anchored boat or the stretch of beach we left.
// Distances here are 24 units per metre. Land and boat positions stay intact.
export const sitesBelow=[
  {name:'Bãi Vỏ Ốc',key:'shell',marker:'Vỏ ốc ba vạch',depth:4,voice:'An',story:'Mẹ khắc dấu này lên chiếc tù và của hai mẹ con. Trong lòng ốc còn mẩu giấy vẽ một con tàu gãy cột buồm.'},
  {name:'Xác tàu kéo',key:'wreckLog',marker:'Hộp tín hiệu',depth:14,voice:'Mẹ',boss:'Cá mập Sẹo',hp:19,story:'“An, mẹ chuyển mọi người sang Phù Sa rồi. Mẹ để lại cuộn băng này để con biết cả hai mươi ba người đều còn sống.”'},
  {name:'Động Vệt Lam',key:'abyss',marker:'Nhật trình',depth:26,voice:'Mẹ',boss:'Mực Đèn',hp:27,story:'Trang cuối vẽ một ngôi nhà có ba cửa sổ. Bên cạnh là dòng chữ “đường về nhà, con tự vẽ lấy nhé”.'},
  {name:'Rạn Nguyệt',key:'moon',marker:'Trai ngọc',depth:19,voice:'An',story:'Một viên trắng ngà, một viên lam đậm. Đặt cạnh nhau mới thấy hình trăng tròn. Mình sẽ ghép chúng vào đôi nhẫn.'},
  {name:'Đèo Trúc',key:'panther',marker:'Lối lên đồi',voice:'Mai',boss:'Báo Gai',hp:21,story:'Báo Gai rút vào rừng sâu. Trên đường mòn vừa mở lại, em nhặt được một dải vải đỏ từ trạm gió.'},
];
// The shark's return strike can begin within contact range. Cue the dodge
// before movement starts and cover the full sweep even on a slow frame.
const chargeSeconds=.52, dodgeLead=.5;
export const dodgeSpan=dodgeLead+chargeSeconds+.13;
export function dodgeNow(foe){
  return foe.phase==='charge'||foe.phase==='warn'&&foe.left<=dodgeLead;
}
export const diveGear=['mask','fins','air','speargun'];
export function maxDepth(g){return g.stat('mask')?(g.stat('air')?32:16):6;}
export function diveNeed(g,i){
  if(i===4)return g.weapon?'':'Trang bị vũ khí trong mục Vũ khí.';
  if(i===0)return '';
  if(!g.stat('mask'))return 'Cần kính lặn ở mục Chế tạo.';
  if(i>1&&!g.stat('air'))return 'Cần bình dưỡng khí ở lò luyện.';
  if(i<3&&!g.stat('speargun')&&!g.stat('spear')&&!g.stat('harpoon'))return 'Cần lao tre, đinh ba hoặc súng phóng lao.';
  return '';
}
export function diveSpot(g){
  const i=sitesBelow.findIndex(s=>s.key===g.goal?.[0]);
  if(i>0&&i<4)return i;
  const b=g.s.voyage;
  if(!b)return g.stat('speargun')?1:0;
  const type=(Math.floor(b.x/525)+Math.floor(b.y/525)*3+b.i)%4;
  return diveNeed(g,type)?0:type;
}
export function anchor(g,down){
  const b=g.s.voyage;
  if(!b||g.s.explore)return false;
  b.anchored=down;b.moving=false;b.guard=3;
  g.emit('sound','drink');g.emit('save');return true;
}
export const entryX=250;
export function diveTargets(i){
  const main={x:935,y:sitesBelow[i].depth*24,id:'story',name:sitesBelow[i].marker};
  if(i===4)return [];
  const y=Math.min(main.y+35,125);
  const list=[main,{x:505,y,id:'kelp',name:'Rong biển'},{x:92,y:y-20,id:'coral',name:'San hô trôi'},
    {x:1270,y:main.y+4,id:'cache',name:'Rương chìm'},{x:715,y:Math.min(250,main.y),id:'fish',name:'Đàn cá'}];
  if(i===3)list.push({x:655,y:337,id:'mate',name:'Trai ngọc'});
  return list;
}
export function enterWild(g,i){
  const s=g.s,b=s.voyage;
  if(s.explore||g.fishing||g.work||!Number.isInteger(i)||!sitesBelow[i])return false;
  const forest=i===4;
  if(forest){
    if(b||!g.closeTo(g.site('hill'))||!g.stat('spear'))return false;
  }else if(b?!b.anchored:i!==0||shore(g.p.x,g.p.y)>140)return false;
  const need=diveNeed(g,i);if(need)return g.say(need);
  const info=sitesBelow[i],cleared=g.stat(info.key);
  const hp=forest||!cleared?info.hp||0:0;
  const assisted=Math.min(3,g.stat('retry:'+i));
  const air=g.stat('air')?100:45;
  const cell=b?i+'-'+Math.floor(b.x/525)+'-'+Math.floor(b.y/525):'coast';
  s.explore={i,x:entryX,y:0,dir:1,time:0,air,life:100,assisted,auto:'',move:false,
    cool:0,dodge:0,evade:0,hit:0,flash:0,fx:0,shot:null,cell,loot:b?.cell===cell?[...b.salvage]:[],message:'',until:0,
    foe:{x:forest?735:1090,y:forest?0:info.depth*24-24,hp,max:hp,dir:-1,
      phase:forest?'watch':'idle',left:2.2,turn:0,from:0,to:0,ty:0,sy:0,blink:0}};
  g.pose=null;g.dash=0;g.emit('sound',forest?'swing':'drink');g.emit('save');return true;
}
export function restoreWild(s){
  s.avatar??='woman';s.family??={};s.explore??=null;
  const f=s.family;
  if(!['woman','man'].includes(s.avatar)||!f||Object.getPrototypeOf(f)!==Object.prototype||
    Object.keys(f).some(k=>!['date','venue','proposal','vow','baby'].includes(k)||typeof f[k]!=='string'||!/^[\p{L} ]{1,36}$/u.test(f[k])))throw Error('Gia đình không hợp lệ');
  const d=s.explore,b=s.voyage;
  if(b&&((b.anchored!=null&&typeof b.anchored!=='boolean')||
    (b.route!=null&&(!Number.isInteger(b.route)||b.route<0||b.route>3))))throw Error('Neo lỗi');
  if(b&&b.cell!=null&&(typeof b.cell!=='string'||!Array.isArray(b.salvage)||b.salvage.some(k=>typeof k!=='string')))throw Error('Khoang thuyền lỗi');
  if(!d)return;
  const a=d.foe;
  const finite=(o,keys)=>!!o&&keys.split(' ').every(k=>Number.isFinite(o[k])&&Math.abs(o[k])<1e8);
  if(!finite(d,'i x y dir time air life assisted cool dodge evade hit flash fx until')||
    !Number.isInteger(d.i)||!sitesBelow[d.i]||d.x<0||d.x>1400||d.y<0||d.y>800||
    !finite(a,'x y dir hp max left turn from to ty sy blink')||!['idle','watch','warn','charge','rest'].includes(a.phase)||
    !Array.isArray(d.loot)||d.loot.some(k=>!diveTargets(d.i).some(o=>o.id===k))||
    (d.shot&&!finite(d.shot,'x y tx ty t span damage'))||
    (d.i===4?!!b:b?!b.anchored:d.i!==0)||!['','target','exit','air'].includes(d.auto))throw Error('Vị trí thám hiểm lỗi');
  d.message='';d.until=0;d.move=false;
}
function tell(d,text){d.message=text;d.until=d.time+2;}
export function wildExit(g,failed=false){
  const {explore:d,voyage:b}=g.s;if(!d)return false;
  if(failed){
    g.bump('retry:'+d.i);
    g.say(d.i===4?'Bác Bảy đã kéo bạn ra. Thử lại với thêm giáp.':'Dây cứu hộ đã kéo bạn lên. Đồ nhặt được vẫn còn. Có thể thử lại ngay.');
  }
  if(b){b.cell=d.cell;b.salvage=d.loot.slice();b.guard=3;}
  g.s.explore=null;
  g.emit('sound','drink');g.checkStory();g.emit('save');return true;
}
export function targetBelow(g){
  const d=g.s.explore;if(!d||d.i===4)return;
  const open=diveTargets(d.i).filter(o=>!d.loot.includes(o.id));
  return open.find(o=>o.id==='mate')||open.find(o=>o.id==='story')||open.find(o=>o.id==='cache')||open[0];
}
export function lootNear(d){
  return diveTargets(d.i).filter(o=>!d.loot.includes(o.id)&&dist(d,o)<=73).sort((a,b)=>dist(d,a)-dist(d,b))[0];
}
function completeWild(g,d){
  const info=sitesBelow[d.i],first=!g.stat(info.key);
  if(first){
    g.bump(info.key);
    if(d.i===4)g.give({herb:3,meat:2});
    if(d.i===1)g.give({wire:3,gear:1});
    if(d.i===2)g.give({bar:3,oil:2});
    g.panel('discovery',{id:String(d.i)});
  }
  g.emit('save');
}
export function gatherBelow(g){
  const d=g.s.explore;if(!d||d.i===4||d.time<.8)return;
  const o=lootNear(d);
  if(!o){tell(d,'Bơi tới gần vật phát sáng.');return;}
  if((o.id==='story'||o.id==='cache')&&d.foe.hp){tell(d,'Hạ quái canh giữ trước.');return;}
  if(o.id==='fish'&&!g.stat('spear')&&!g.stat('speargun')&&!g.stat('harpoon')){tell(d,'Cần lao tre để săn cá.');return;}
  d.loot.push(o.id);d.fx=.55;d.auto='';
  const reward=({kelp:{kelp:2,herb:1},coral:{coral:1,stone:2},fish:{fish:3},cache:{relic:1,ore:2,pearl:1},
    story:d.i===3?{pearl:1}:null,mate:{pearl:1}})[o.id];
  if(reward)g.give(reward);
  if(o.id==='story'&&(d.i!==3||d.loot.includes('mate'))||
    o.id==='mate'&&d.loot.includes('story'))completeWild(g,d);
  tell(d,'Đã lấy '+o.name.toLowerCase());g.emit('sound','craft');g.emit('save');return true;
}
export function wildAction(g,action){
  const d=g.s.explore;if(!d)return;
  const land=d.i===4,a=d.foe;
  if(action==='retry'){return wildExit(g);}
  if(action==='exit'||action==='air'||action==='target'){
    if(land)return;
    d.auto=d.auto===action?'':action;return;
  }
  if(action==='take'){
    if(land)return;
    if(lootNear(d))return gatherBelow(g);
    if(Math.hypot(d.x-entryX,d.y)<76)return wildExit(g);
    d.auto='target';return;
  }
  if(action==='dash'&&d.evade<=0){
    d.evade=1.38;d.dodge=dodgeSpan;d.auto='';g.emit('sound','swing');return true;
  }
  if(action!=='fire'||d.cool>0||d.time<.8)return;
  const ranged=land?g.s.weapon==='bow':g.stat('speargun');
  const damage=land?g.weapon.damage:ranged?4:g.stat('harpoon')?5:3;
  const reach=land?(ranged?500:g.weapon.reach+54):ranged?415:194;
  if(!a.hp){
    const fish=diveTargets(d.i).find(o=>o.id==='fish'&&!d.loot.includes('fish'));
    if(fish&&dist(fish,d)<reach&&(g.stat('spear')||g.stat('harpoon')||ranged)){
      d.loot.push('fish');g.give({fish:3});d.flash=.32;g.emit('sound','swing');tell(d,'Săn được 3 cá');return true;
    }
    tell(d,'Chưa có mục tiêu trong tầm.');return;
  }
  d.dir=a.x<d.x?-1:1;
  if(dist(a,d)>reach){tell(d,'Ngoài tầm · Lại gần hơn');return;}
  d.cool=ranged?.81:.58;d.flash=.38;g.emit('sound','swing');
  d.shot={x:d.x,y:d.y,tx:a.x,ty:a.y,t:0,span:ranged?.23:.13,damage:damage+(a.phase==='rest'?2:0)};
  return true;
}
function combatTick(g,d,dt){
  const a=d.foe,land=d.i===4;
  if(!a.hp)return;
  if(d.shot){
    const s=d.shot;s.t+=dt;
    if(s.t>=s.span){
      if(Math.hypot(s.tx-a.x,s.ty-a.y)<112){
        a.hp=Math.max(0,a.hp-s.damage);a.blink=.22;g.emit('sound','chop');
      }
      d.shot=null;
      if(!a.hp){
        if(land){completeWild(g,d);wildExit(g);return;}
        tell(d,'Lối đã mở · Bơi đến '+sitesBelow[d.i].marker);return;
      }
    }
  }
  a.blink=Math.max(0,a.blink-dt);
  if(a.phase==='idle'){
    if(dist(a,d)<420)a.phase='watch';
    return;
  }
  a.left-=dt;
  if(a.phase==='watch'){
    a.dir=d.x<a.x?-1:1;
    const dx=d.x-a.x,dy=d.y-a.y;
    if(Math.abs(dx)>147)a.x+=a.dir*dt*(land?142:103);
    if(!land)a.y+=clamp(dy,-85,85)*dt;
    if(a.left<0&&dist(a,d)<(d.i===2?420:340)){
      a.phase='warn';a.left=1.12+.11*d.assisted;
      a.from=a.x;a.sy=a.y;a.to=clamp(d.x+a.dir*(d.i===2?0:70),64,1340);a.ty=d.y;
      d.auto='';a.turn++;
    }
  }else if(a.phase==='warn'&&a.left<=0){
    a.phase='charge';a.left=chargeSeconds;
  }else if(a.phase==='charge'){
    const f=1-Math.max(0,a.left)/chargeSeconds;
    const u=d.i===1?Math.sin(f*Math.PI/2):f;
    a.x=a.from+(a.to-a.from)*u;a.y=a.sy+(a.ty-a.sy)*u;
    if((dist(a,d)<87||d.i===2&&u>.68&&Math.hypot(a.to-d.x,a.ty-d.y)<114)&&d.dodge<=0&&d.hit<=0){
      d.hit=1;d.life-=32-5*d.assisted;g.emit('hurt');
    }
    if(u>=1){
      if(d.i===1&&a.turn%2){
        a.turn++;a.phase='warn';a.left=1.35;a.dir*=-1;a.from=a.x;a.sy=a.y;
        a.to=clamp(d.x+a.dir*104,60,1340);a.ty=d.y;
      }else {a.phase='rest';a.left=1.7;}
    }
  }else if(a.phase==='rest'&&a.left<=0){a.phase='watch';a.left=1.8;}
}
export function wildTick(g,dt,input){
  const d=g.s.explore,land=d.i===4;
  d.time+=dt;
  if(d.time<.8)return;
  for(const k of ['cool','evade','hit','dodge','flash','fx'])d[k]=Math.max(0,d[k]-dt);
  let dx=input.x||0,dy=land?0:input.y||0;
  if(dx||dy)d.auto='';
  if(d.auto){
    const target=d.auto==='exit'?{x:entryX,y:0}:d.auto==='air'?{x:d.x,y:0}:targetBelow(g);
    if(!target||dist(target,d)<14)d.auto='';
    else {dx=target.x-d.x;dy=target.y-d.y;}
  }
  const length=Math.hypot(dx,dy);
  d.move=length>0;
  if(d.move){
    const speed=(land?183:g.stat('fins')?167:115)*(d.dodge>dodgeSpan-.29?2:1);
    if(dx)d.dir=dx>0?1:-1;
    d.x=clamp(d.x+dx*speed*dt/length,56,1350);
    d.y=clamp(d.y+dy*speed*dt/length,0,Math.min(maxDepth(g)*24,24*(sitesBelow[d.i].depth||0)+96));
  }
  if(!land){
    const max=g.stat('air')?100:45;
    d.air=clamp(d.air+dt*(d.y<19?22:-(1+d.y/1400)),0,max);
    if(!d.air)return wildExit(g,true);
  }
  combatTick(g,d,dt);
  if(d.life<=0)wildExit(g,true);
}
