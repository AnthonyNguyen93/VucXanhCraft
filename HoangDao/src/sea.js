import { clamp, dist, random } from './world.js';

// Each run is a self-contained section of open water beyond the island map.
// The seed fixes reef positions and guarantees a safe radius around each buoy.
export const VOYAGES=[
  ['Lưới trôi','Bảy','Từ sau bão, lưới ma vướng đầy rạn. Gỡ dây phao trước khi đàn rùa trở về.',{fish:6,rope:4}],
  ['Người giữ bè','An','Có bè nuôi cá đứt neo. Gom những can nước buộc vào phao, mang về cho bác chủ bè.',{water:10,cloth:2}],
  ['Vườn san hô','Mai','Qua các mốc nước xanh, lấy mẫu rong ở mỗi phao. Em muốn thử bón cho luống bí.',{crop:10,seed:9}],
  ['Bầy rùa non','Mai','Dẫn đường cho thuyền thả rùa. Đi theo từng vòng phao ngoài rạn nông.',{herb:6,oil:3}],
  ['Chuyến thư muộn','Bảy','Túi thư người trên tàu gửi lại đang nằm ở các phao tránh bão. Đừng để sóng cuốn mất.',{cloth:6,rope:6}],
  ['Chợ trên sóng','Bảy','Đội ghe chợ đánh rơi mấy thùng hàng trên đường đi tránh gió. Mình giúp họ thu lại.',{wood:24,ore:12}],
  ['Mạch nước sâu','An','Máy đo sâu mắc vào lưới. Gỡ chúng ở từng phao để mình vẽ lại đường đẳng sâu.',{wire:6,bar:5}],
  ['Đêm sao rơi','An','Đánh dấu lại nơi đặt đèn cho đội ghe đêm. Chạm đủ các phao sáng ở luồng nam.',{lens:2,oil:4}],
  ['Dòng chảy xiết','Mai','Có người bị sốt trên ghe. Đưa từng gói lá qua các trạm nổi, họ sẽ chuyển thuốc vào bờ.',{tonic:6,stew:6}],
  ['Ván tàu cũ','Bảy','Những tấm ván trôi từ tàu của cháu đã được buộc lại. Tìm theo dấu phao cuối vịnh.',{wood:45,gear:4}],
  ['Tuyến tránh gió','An','Thử tuyến đi vòng cho Phù Sa. Lần này phải tránh cả rạn ngầm phía ngoài.',{gear:5,cloth:8}],
  ['Con nước về','Mẹ','Cùng mẹ khép vòng hải đồ. Từng cặp tọa độ sẽ là một lối về cho tàu đánh cá.',{bar:12,oil:8,stew:6}],
];
export const WATER_SIZE=4600;
export function chart(i){
  const rng=random(49136+i*4237),size=WATER_SIZE,marks=[],reefs=[],boxes=[];
  const point=()=>({x:215+rng()*(size-430),y:215+rng()*(size-430)});
  let last={x:size/2,y:size/2};
  for(let j=0;j<6+Math.floor(i*.6);j++){
    let p;
    do p=point();while(dist(p,last)<1240||dist(p,last)>3050||marks.some(o=>dist(o,p)<320));
    marks.push(p);last=p;
  }
  marks.push({x:size/2,y:size/2});
  for(let j=0;j<27+i*6;j++){
    let p;
    do p=point();while(marks.some(o=>dist(o,p)<195)||reefs.some(o=>dist(o,p)<185));
    reefs.push({...p,r:41+29*rng()});
  }
  for(let j=0;j<13;j++){
    let p;
    do p=point();while(reefs.some(o=>dist(o,p)<152));
    boxes.push(p);
  }
  return {marks,reefs,boxes,wind:rng()*Math.PI*2};
}
export function launch(g,o,i){
  if(!g.closeTo(o)||o.type!=='pier'||o.damage||!g.stat('boat')||!Number.isInteger(i)
    ||i<0||i>=VOYAGES.length||i>g.s.chapter-2||g.s.voyage)return false;
  g.s.voyage={i,x:WATER_SIZE/2,y:WATER_SIZE/2,a:-Math.PI/2,hull:100,stamina:100,guard:3,index:0,crates:[],seconds:0};
  g.chart=chart(i);g.work=null;g.fishing=null;g.emit('sail');g.emit('save');return true;
}
export function returnToPort(g,won=false){
  const b=g.s.voyage;
  if(!b||g.s.explore)return;
  g.s.voyage=null;g.chart=null;
  if(won){
    const first=!g.s.runs[b.i];
    g.s.runs[b.i]=Math.min(g.s.runs[b.i]||Infinity,Math.ceil(b.seconds));
    const prize={...(first?VOYAGES[b.i][3]:{wood:8,fish:4})};
    if(b.crates.length)prize.fiber=b.crates.length*4;
    g.give(prize);g.emit('land',{i:b.i,prize,time:Math.ceil(b.seconds)});
  }else g.say(b.hull<=0?'Thuyền thủng đáy. Bảy đã kéo bạn về bến.':'Đã trở lại bến.');
  g.emit('save');
}
export function seaTick(g,dt,input) {
  const b=g.s.voyage,{marks,reefs,boxes,wind}=g.chart;
  if(b.anchored)return;
  b.guard=Math.max(0,b.guard-dt);b.seconds+=dt;
  const x=input.x||0,y=input.y||0;
  b.moving=!!(x||y);
  if(b.moving){
    const a=Math.atan2(y,x)-b.a;
    b.a+=Math.atan2(Math.sin(a),Math.cos(a))*Math.min(1,dt*8);
    const surge=input.run&&b.stamina>1;
    const speed=149+(surge?94:0)+Math.cos(b.a-wind)*24;
    b.stamina=clamp(b.stamina+dt*(surge?-23:7),0,100);
    b.x=clamp(b.x+Math.cos(b.a)*speed*dt,12,WATER_SIZE-12);
    b.y=clamp(b.y+Math.sin(b.a)*speed*dt,12,WATER_SIZE-12);
  }else b.stamina=Math.min(100,b.stamina+12*dt);
  if(!b.guard)for(const reef of reefs)if(dist(b,reef)<reef.r+23){
    b.hull-=20;b.guard=2.5;g.emit('hurt');
    if(b.hull<=0)return returnToPort(g);
    break;
  }
  boxes.forEach((o,i)=>{
    if(!b.crates.includes(i)&&dist(b,o)<68){
      b.crates.push(i);b.hull=Math.min(100,b.hull+25);g.emit('sound','craft');
    }
  });
  if(dist(b,marks[b.index])<89){
    b.index++;b.stamina=Math.min(100,b.stamina+30);g.emit('sound','craft');
    if(b.index===marks.length)return returnToPort(g,true);
    g.emit('save');
  }
}
