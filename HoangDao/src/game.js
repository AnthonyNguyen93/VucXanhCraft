import { wildTick, restoreWild } from './expedition.js';
import { atEvent } from './family.js';
import { DAY, VERSION, ITEMS, WEAPONS, BUILD, HOUSES, UPGRADES, NO_LIMIT, TOOLS, RECIPES, DEALS, JOBS, NOTES, PUZZLES, CONTRACTS, STORY } from './data.js';
import { START, landMetres, NODES, FAUNA, generate, dist, clamp, island, shore } from './world.js';

import { chart, seaTick, VOYAGES, WATER_SIZE } from './sea.js';
import { WORKS, builtHere } from './projects.js';

const initial=()=>({
  version:VERSION,avatar:'woman',family:{},explore:null,time:0,played:0,chapter:0,after:0,done:false,level:0,ending:null,
  p:{...START,hp:100,food:86,water:81,energy:100,dir:1,look:0},
  inv:{fruit:2},weapon:null,tools:{},count:{},buildings:[],serial:0,
  projects:{},runs:{},voyage:null,jobs:{bay:0,mai:0},orders:[],stock:{},notes:[],rescues:0,seed:9081,
});
export const amount=(obj,k)=>obj[k]||0;
export const totals=(obj,values,mul=1)=>{
  for(const [k,n] of Object.entries(values))obj[k]=amount(obj,k)+n*mul;
};
export const describe=o=>Object.entries(o).map(([k,n])=>n+' '+ITEMS[k][0].toLowerCase()).join(' · ');
export const range=o=>o.kind==='node'?96:o.kind==='animal'?88:Math.max(104,o.size*.54+46);

export class Game {
  constructor(save) {
    this.world=generate();this.s=initial();this.events=[];
    this.cool=0;this.dash=0;this.invul=0;this.breath=0;this.moving=false;
    if(save)this.restore(save);
    this.sync();
  }
  get p(){return this.s.p;}
  get weapon(){return WEAPONS[this.s.weapon];}
  equip(key){
    if(!Object.hasOwn(WEAPONS,key)||!this.s.tools[key]||this.s.voyage)return false;
    this.s.weapon=key;this.say('Đang cầm '+TOOLS[key][0].toLowerCase());
    this.emit('save');return true;
  }
  gesture(kind,duration,target,extra={}){
    if(target&&target.x!==this.p.x)this.p.dir=target.x<this.p.x?-1:1;
    this.pose={kind,duration,t:0,target,dir:this.p.dir,...extra};
  }
  get day(){return 1+Math.floor(this.s.time/DAY);}
  get hour(){return (6+this.s.time/DAY*24)%24;}
  get night(){return this.hour<5.6||this.hour>=19;}
  get weather(){
    if(this.s.chapter===11&&!this.s.done)return 'Bão';
    return (this.day%4===0||this.day%5===2)&&this.s.time%DAY>100&&this.s.time%DAY<310?'Mưa':'Nắng';
  }
  get story(){return STORY[this.s.chapter];}
  get goal(){return this.story.goals.find(([k,n])=>this.stat(k)<n);}
  get objects(){return [...this.world.sites,...this.s.buildings,...this.world.nodes,...this.world.animals];}
  random(){this.s.seed=(Math.imul(1664525,this.s.seed)+1013904223)>>>0;return this.s.seed/4294967296;}
  emit(type,data){this.events.push({type,data});}
  say(text){this.emit('say',text);return false;}
  panel(id,o){this.emit('panel',{id,ref:o?.id});}
  building(type){return this.s.buildings.find(o=>o.type===type);}
  site(id){return this.world.sites.find(o=>o.id===id);}
  byId(id){return this.objects.find(o=>o.id===id);}
  stat(key){
    if(key==='level')return this.s.level;
    if(Object.hasOwn(BUILD,key))return this.s.buildings.filter(o=>o.type===key).length;
    return this.s.tools[key]?1:amount(this.s.count,key);
  }
  bump(key,n=1){this.s.count[key]=amount(this.s.count,key)+n;}
  sync(){
    for(const [i,work] of WORKS.entries())if(builtHere(this,i)){
      const site=this.site('work'+i);
      site.size=118;site.frame=work[3];
    }
    for(const key of ['bay','mai']) {
      const o=this.site(key), home=this.building('home');
      if(home&&this.stat(key)){
        const side=key==='mai'?1:-1;
        for(const [dx,dy] of [[120,80],[90,146],[150,4],[205,95],[55,210],[125,-72],[185,185],[0,0]]){
          o.x=home.x+dx*side;o.y=home.y+dy;
          if(shore(o.x,o.y)>10&&!this.s.buildings.some(b=>dist(b,o)<b.size*.43+34)
            &&!this.world.nodes.some(n=>this.visible(n)&&dist(n,o)<n.size*.25+32))break;
        }
      }
    }
    for(const n of this.world.nodes)if(this.s.buildings.some(b=>dist(n,b)<b.size*.38+n.size*.2))
      n.ready=Math.max(n.ready,this.s.time+8);
  }
  visible(o) {
    if(o.ready>this.s.time)return false;
    if(o.id.startsWith('work'))return o.index<=this.s.chapter;
    if(o.id.startsWith('note'))return !this.s.notes.includes(+o.id.slice(4));
    if(o.id.startsWith('buoy'))return this.s.chapter>=10&&!this.stat(o.id);
    return true;
  }
  prompt(o) {
    if(o.kind==='node')return (NODES[o.type][5]==='axe'?'Chặt ':NODES[o.type][5]==='pick'?'Khai thác ':'Lấy ')+o.name.toLowerCase();
    if(o.kind==='animal')return 'Săn '+o.name.toLowerCase();
    if(o.kind==='building')return o.damage?'Sửa '+o.name.toLowerCase():o.name;
    if(o.id.startsWith('note'))return 'Mở rương';
    if(o.id==='spring')return 'Uống và lấy nước';
    if(o.sheet==='fish')return 'Câu cá';
    return o.name;
  }
  nearby(objective=this.marker()){
    if(objective?.id&&objective.kind!=='animal'&&this.closeTo(objective)&&this.visible(objective))return objective;
    let found,best=Infinity;
    for(const o of this.objects) {
      if(Math.abs(o.x-this.p.x)>220||Math.abs(o.y-this.p.y)>220||!this.visible(o))continue;
      if(o.kind==='animal'&&(o.type!=='crab'||!this.weapon))continue;
      const d=dist(this.p,o);
      if(d>range(o))continue;
      const score=d-(o.kind==='node'?0:15)+(o.id==='wreck'&&this.stat('wreck')?120:0);
      if(score<best){found=o;best=score;}
    }
    return found;
  }
  supply(key) {
    if(key==='water')return this.site('spring');
    if(key==='fish')return this.building('pier')||this.site('shoal');
    if(key==='crop'){
      const plots=this.s.buildings.filter(b=>b.type==='plot');
      return plots.find(b=>b.crop&&b.crop<=this.s.time)||plots.find(b=>b.crop==='dry')||
        plots.find(b=>!b.crop)||plots.sort((a,b)=>a.crop-b.crop)[0];
    }
    const prey=key==='meat';
    const canUse=o=>{
      if(prey)return true;
      const [,,,,items,tool]=NODES[o.type];
      if(!items[key]||tool&&!this.stat(tool)&&!(o.type==='bamboo'&&this.s.weapon==='blade'))return false;
      return true;
    };
    const score=o=>dist(this.p,o)/(prey?1:Math.sqrt(NODES[o.type][4][key]));
    return (prey?this.world.animals:this.world.nodes)
      .filter(o=>canUse(o)&&this.visible(o)&&island(o.x,o.y)===island(this.p.x,this.p.y))
      .sort((a,b)=>score(a)-score(b))[0];
  }
  marker() {
    if(this.stat('child')||this.s.ending&&this.s.chapter<14)return;
    const id=this.s.done?(this.s.chapter===2?'pier':'home'):this.goal?.[3];
    if(this.s.chapter===11&&this.goal?.[0]==='repair')return this.s.buildings.find(b=>b.damage);
    let t=this.site(id)||this.building(id);
    if(id==='mine')t=this.supply('ore')||t;
    if(id==='hill'&&this.goal?.[0]==='boar')t=this.world.animals.filter(a=>a.type==='boar'&&this.visible(a))
      .sort((a,b)=>dist(this.p,a)-dist(this.p,b))[0]||t;
    if(t&&island(t.x,t.y)!==island(this.p.x,this.p.y))
      return this.site('boat'+island(this.p.x,this.p.y))||this.building('pier');
    return t;
  }
  checkStory() {
    const s=this.s;
    if(!s.done&&!this.goal) {
      s.done=true;s.after=this.day;
      this.emit('chapter',s.chapter);this.emit('save');
    }
    if(s.done&&!s.voyage&&this.day>s.after&&s.chapter<STORY.length-1){
      s.chapter++;s.done=false;
      if(s.chapter===11) {
        const candidates=s.buildings.filter(b=>['mill','tower','cabin','tank'].includes(b.type));
        for(const b of candidates.slice(0,4))b.damage=true;
      }
      this.emit('new',s.chapter);this.emit('save');
    }
  }
  can(cost,n=1){return Object.keys(cost).every(k=>amount(this.s.inv,k)>=cost[k]*n);}
  pay(cost,n=1){
    if(!this.can(cost,n))return this.say('Còn thiếu '+describe(Object.fromEntries(Object.entries(cost)
      .filter(([k,v])=>amount(this.s.inv,k)<v*n).map(([k,v])=>[k,v*n-amount(this.s.inv,k)]))));
    totals(this.s.inv,cost,-n);return true;
  }
  give(items,source=this.p){
    totals(this.s.inv,items);this.emit('gain',{x:source.x,y:source.y,items});
  }
  requires(key) {
    if(!key)return '';
    if(key.startsWith('decor'))return WORKS.some((work,i)=>builtHere(this,i)&&BUILD[key][1]===work[3])?'':'Khôi phục '+WORKS.find(work=>BUILD[key][1]===work[3])[0];
    if(!this.stat(key))return 'Cần '+(BUILD[key]?.[0]||TOOLS[key]?.[0]||this.site(key)?.name);
    if(this.building(key)?.damage)return 'Hãy sửa '+BUILD[key][0].toLowerCase();
    return '';
  }
  craft(key,n=1) {
    const tool=TOOLS[key], recipe=RECIPES[key];
    if(!(tool||recipe)||![1,2,3,4,5,10].includes(n))return false;
    if(tool&&(this.stat(key)||n!==1))return false;
    const need=this.requires((tool||recipe)[4]);
    if(need)return this.say(need);
    if(!this.pay(tool?tool[2]:recipe[3],n))return false;
    if(tool){this.s.tools[key]=true;if(WEAPONS[key])this.equip(key);else this.say('Đã trang bị '+tool[0].toLowerCase());}
    else {this.give({[recipe[1]]:recipe[2]*n});this.bump('make:'+key,recipe[2]*n);}
    this.emit('sound','craft');this.checkStory();return true;
  }
  eat(key) {
    const item=ITEMS[key],p=this.p;
    if(!item||item.length<3||!this.pay({[key]:1}))return false;
    p.food=Math.min(100,p.food+(item[2]||0));p.water=Math.min(100,p.water+(item[3]||0));
    p.hp=Math.min(100,p.hp+(item[4]||0));
    if(!this.pose?.strike)this.gesture(['water','tonic'].includes(key)?'drink':'eat',1.18,null,{item:key});
    this.say('Đã dùng '+item[0].toLowerCase());this.emit('sound','drink');return true;
  }
  quick(which) {
    const list={food:['meal','stew','fruit','crop','coco'],water:['water','coco','stew','fruit'],hp:['tonic','herb','stew','meal']}[which];
    const reserve=this.story.cost&&!this.stat(this.story.flag||this.story.receiver)?this.story.cost:{};
    const key=list.find(k=>this.s.inv[k]>amount(reserve,k))||list.find(k=>this.s.inv[k]>0);
    if(key)return this.eat(key);
    return this.say(which==='water'?'Tìm suối trên bản đồ hoặc chặt dừa.':which==='hp'?'Tìm lá thuốc đỏ hoặc sắc cao.':'Hái quả rừng hoặc nướng cá.');
  }
  location(type,x,y,except) {
    if(!BUILD[type]||![x,y].every(Number.isFinite))return 'Vị trí không hợp lệ';
    if(island(x,y))return 'Dựng làng trên Đảo Trăng';
    if(dist(this.p,{x,y})>360)return 'Đến gần điểm xây hơn';
    if(shore(x,y)<(type==='pier'?2:55))return 'Chọn đất khô';
    if(type==='pier'&&shore(x,y)>122)return 'Chọn sát mép biển';
    if(!except&&this.stat(type)&&!NO_LIMIT.includes(type))return 'Đã có công trình này';
    const radius=BUILD[type][2]*.38;
    for(const o of [...this.s.buildings,...this.world.sites,...this.world.nodes]){
      if(o===except||(!this.visible(o)&&o.kind==='node'))continue;
      if(o.kind==='building'&&o.type==='plot'&&type==='plot'&&dist(o,{x,y})>=104)continue;
      if(dist(o,{x,y})<radius+(o.kind==='node'?o.size*.2:o.size*.39+18))return 'Dọn chỗ hoặc chọn vị trí trống';
    }
    return '';
  }
  findSpace(type,move){
    for(let radius=110;radius<=355;radius+=21){
      const count=Math.ceil(radius*.29);
      for(let i=0;i<count;i++){
        const angle=(i%2?1:-1)*Math.ceil(i/2)*2*Math.PI/count;
        const x=Math.round(this.p.x+Math.cos(angle)*radius),y=Math.round(this.p.y+Math.sin(angle)*radius);
        if(!this.location(type,x,y,move))return {x,y};
      }
    }
    return null;
  }
  build(type,x,y,move) {
    const plan=BUILD[type];
    if(!plan||move&&(move.type!==type||!this.s.buildings.includes(move)))return false;
    const fail=this.location(type,x,y,move)||(!move&&this.requires(plan[5]));
    if(fail)return this.say(fail);
    if(!move&&!this.pay(plan[3]))return false;
    const o=move||{type,id:'b'+(++this.s.serial),kind:'building',name:plan[0],frame:plan[1],sheet:type.startsWith('decor')?'s':'v',
      size:plan[2],water:type==='tank'?3:0};
    o.x=x;o.y=y;
    if(!move)this.s.buildings.push(o);
    this.gesture('hammer',1.05,o);this.sync();this.emit('sound','build');this.emit('dust',o);this.checkStory();this.emit('save');return true;
  }
  reach(o){return o.kind==='animal'&&this.weapon?this.weapon.reach:range(o);}
  closeTo(o){return o&&dist(this.p,o)<=this.reach(o)+(o.kind==='animal'?0:3);}
  upgrade() {
    const home=this.building('home');
    if(!this.closeTo(home)||this.s.level>=2||!this.pay(UPGRADES[this.s.level]))return false;
    this.s.level++;home.frame=this.s.level;home.name=HOUSES[home.frame];home.size+=25;
    this.gesture('hammer',1.05,home);this.sync();this.checkStory();this.emit('sound','build');return true;
  }
  repair(o) {
    if(!this.closeTo(o)||!o.damage||!this.pay({wood:4,stone:3,rope:1}))return false;
    this.gesture('hammer',1,o);o.damage=false;this.bump('repair');this.emit('sound','build');this.checkStory();return true;
  }
  sleep(){
    if(!this.closeTo(this.building('home')))return false;
    if(!this.s.done&&!this.night)return this.say('Có thể ngủ sau khi xong chương hoặc từ 19 giờ.');
    const delta=DAY-this.s.time%DAY;
    this.s.time=this.day*DAY;
    this.p.hp=Math.min(100,this.p.hp+30+15*this.s.level);this.p.energy=100;
    this.p.food=Math.max(5,this.p.food-delta*.055);this.p.water=Math.max(5,this.p.water-delta*.069);
    this.sync();this.checkStory();this.emit('save');return true;
  }
  interact(o=this.nearby()){
    if(!o)return this.say('Lại gần rồi nhấn E, hoặc chạm trực tiếp vào vật.');
    if(!this.closeTo(o)||!this.visible(o)||this.fishing||this.work||this.s.voyage)return false;
    if(this.pose?.strike&&!this.pose.hit&&o.kind==='animal')return false;
    if(atEvent(this,this.goal?.[0])&&o===(this.site(this.goal?.[3])||this.building(this.goal?.[3]))){this.panel('family');return true;}
    if(o.kind==='node') {
      const [,,,time,,need]=NODES[o.type];
      if(this.requires(need)&&!(o.type==='bamboo'&&this.s.weapon==='blade'))return this.say(this.requires(need)+' · Mở Chế tạo (C)');
      const blade=o.type==='bamboo'&&this.s.weapon==='blade';
      const boost=blade||(need==='axe'&&this.stat('bronze'))||(need==='pick'&&this.stat('drill'));
      const duration=need?(boost?time*.58:time):Math.max(.86,time);
      const cycles=need?Math.max(2,Math.round(duration/.88)):1;
      this.work={o,time:duration,left:duration,cycles,kind:blade?'blade':need||'lift'};
      this.p.dir=o.x<this.p.x?-1:1;
      this.pose=null;
    } else if(o.kind==='animal')return this.attack(o);
    else if(o.id==='spring'){
      this.gesture('drink',1.2,o);this.p.water=100;this.give({water:3},o);this.bump('spring');this.emit('sound','drink');
    } else if(o.sheet==='fish')return this.cast(o);
    else if(o.id==='wreck'&&!this.stat('wreck')){
      this.gesture('lift',.9,o);this.give({wood:3,fiber:3,water:2,fruit:2},o);this.bump('wreck');
      this.say('Đã nhặt hải đồ. Chạm Hải đồ ở thanh dưới hoặc nhấn M để xem.');
    } else if(o.id.startsWith('note')){
      const i=+o.id.slice(4);this.s.notes.push(i);
      this.give([{rope:2,cloth:1},{herb:3,water:2},{ore:4,wood:5}][i%3],o);this.emit('note',i);
    } else if(o.id.startsWith('buoy')){
      this.bump(o.id);this.say('Đã thu phao đỏ.');this.emit('sound','craft');
    } else this.panel('site',o);
    this.checkStory();return true;
  }
  harvestNode(o,tool){
    const [,,,,base,,delay]=NODES[o.type],items={...base};
    if(tool==='blade')items.fiber+=3;
    else if(base.wood&&base.wood>3&&this.stat('bronze'))items.wood+=3;
    if(this.stat('drill')){
      if(base.ore)items.ore+=2;
      if(o.type==='rock')items.stone+=4;
    }
    this.give(items,o);o.ready=this.s.time+delay;
    this.emit('dust',o);this.emit('sound','leaf');this.bump('gather');
    if(o.type==='ore')this.bump('mine');
    this.checkStory();
  }
  cast(o) {
    if(!this.closeTo(o)||o.damage||!(o.type==='pier'||o.sheet==='fish'))return false;
    if(!this.stat('rod'))return this.say('Chế cần câu tại bàn mộc trước.');
    this.p.dir=o.x<this.p.x?-1:1;this.pose=null;
    this.work=null;this.fishing={t:0,wait:1.3+this.random()*2,center:.24+this.random()*.52,
      width:this.stat('hook')?.21:.14,speed:.63+this.random()*.29};
    this.emit('sound','drink');return true;
  }
  get float(){
    const f=this.fishing;
    return f&&f.t>=f.wait?1-Math.abs(1-((f.t-f.wait)*f.speed)%2):-1;
  }
  reel(){
    const f=this.fishing;if(!f)return false;
    const hit=Math.abs(this.float-f.center)<f.width;
    this.fishing=null;
    if(!hit)return this.say('Cá tuột mất. Đợi phao vào vùng vàng rồi kéo.');
    this.gesture('reel',.92);this.give({fish:2+this.stat('hook')+(this.random()<.3?1:0)});
    this.bump('catch');this.emit('sound','craft');this.checkStory();return true;
  }
  garden(o) {
    if(!this.closeTo(o)||o.type!=='plot')return false;
    if(!o.crop){
      if(!this.pay({seed:1}))return false;
      o.crop='dry';
    }else if(o.crop==='dry'){
      if(!this.pay({water:1}))return false;
      o.crop=this.s.time+69;
    }else if(o.crop<=this.s.time) {
      this.give({crop:5,seed:2});o.crop=null;this.bump('harvest');this.checkStory();
    }else return false;
    this.gesture('lift',.94,o);this.emit('sound','leaf');return true;
  }
  pour(o) {
    if(!this.closeTo(o)||o.type!=='tank'||o.damage||o.water<1)return false;
    const n=Math.floor(o.water);this.give({water:n});o.water-=n;return true;
  }
  receiver(o) {
    const c=this.story;
    return c.receiver===(o?.type||o?.id)&&c.cost&&!this.stat(c.flag||c.receiver)&&!o.damage;
  }
  canDeliverNow() {
    const c=this.story,k=c.flag||c.receiver;
    return ['bay','mai'].includes(k)||this.goal?.[0]===k;
  }
  deliver(o) {
    if(!this.closeTo(o)||!this.receiver(o))return false;
    const c=this.story,k=c.flag||c.receiver;
    if(!this.canDeliverNow())
      return this.say('Hoàn thành việc trước trong nhật ký.');
    if(!this.pay(c.cost))return false;
    this.bump(k);
    if(k==='mai')this.give({seed:5,water:3});
    this.sync();this.emit('sound','build');this.checkStory();
    if(!c.reply&&!this.s.done)this.say('Đã giao đủ vật phẩm.');
    this.emit('save');return true;
  }
  puzzle(o) {
    const s=this.s.chapter;
    if(o?.id==='hill')return s===7?'wind':s===12?'coil':null;
    if(o?.type==='radio'&&s===8)return 'tune';
    if(o?.id==='light'&&s===9)return 'gate';
  }
  solve(o,code) {
    const k=this.puzzle(o);
    if(!k||!this.closeTo(o)||this.stat(k))return false;
    if(code!==PUZZLES[k][2])return this.say('Mã chưa khớp. Xem gợi ý dưới ô nhập.');
    this.bump(k);this.checkStory();this.emit('sound','craft');this.say('Tín hiệu đã khớp.');return true;
  }
  end(o,ending){
    if(!this.closeTo(o)||o.id!=='light'||!this.stat('fuel')||this.s.ending||!['stay','sail'].includes(ending))return false;
    this.s.ending=ending;this.bump('ending');this.checkStory();return true;
  }
  collect(o) {
    if(!this.closeTo(o)||!(o.type==='store'||this.stat(o.id)&&JOBS[o.id]))return false;
    if(!Object.values(this.s.stock).some(Boolean))return this.say('Chưa có hàng mới.');
    this.give(this.s.stock);this.s.stock={};return true;
  }
  job(o,i){
    if(!this.closeTo(o)||!this.stat(o.id)||!JOBS[o.id]?.[i])return false;
    this.s.jobs[o.id]=i;return true;
  }
  contract(o,index) {
    const c=CONTRACTS[index];
    if(!this.closeTo(o)||!c||o.id!==c[1]||!this.stat(o.id)||this.s.orders.includes(index)||!this.pay(c[2]))return false;
    this.give(c[3]);this.s.orders.push(index);this.emit('sound','craft');return true;
  }
  trade(o,i) {
    if(!this.closeTo(o)||o.type!=='pier'||o.damage||!DEALS[i]||!this.pay(DEALS[i][0]))return false;
    this.give(DEALS[i][1]);this.emit('sound','craft');return true;
  }
  travel(o,to) {
    if(!this.closeTo(o)||!this.stat('boat')||this.s.voyage)return false;
    if(to===2&&this.s.chapter<9)return this.say('Hòn Mắt còn sương mù đến chương 10.');
    const target=to===0&&['boat1','boat2'].includes(o.id)?this.building('pier'):
      [1,2].includes(to)&&o.type==='pier'&&!o.damage?this.site('boat'+to):null;
    if(!target)return false;
    // The first crossing replaces the walk back home to start Mai's chapter.
    if(to===1&&this.s.chapter===2&&this.s.done){
      this.s.time=this.day*DAY;this.sync();this.checkStory();
    }
    this.p.x=target.x+(to?52:0);this.p.y=target.y;
    this.pose=null;this.work=null;this.fishing=null;this.emit('sail');this.emit('save');return true;
  }
  attack(target) {
    const w=this.weapon,{p,s}=this;
    if(s.voyage||this.fishing||this.cool>0||this.dash>0)return false;
    if(!w)return this.say('Mở Vũ khí (V) để chế dao phát hoặc chọn vũ khí.');
    if(p.energy<w.energy)return this.say('Thiếu thể lực. Lùi lại để hồi sức.');
    const valid=a=>a.kind==='animal'&&this.visible(a)&&a.hp>0&&dist(a,p)<=w.reach;
    const priority=a=>dist(p,a)-(a.type==='boar'&&a.phase==='aim'?100:0);
    const t=target||this.world.animals.filter(valid).sort((a,b)=>priority(a)-priority(b))[0];
    if(!t||!valid(t))return this.say('Chưa có thú trong tầm '+landMetres(w.reach)+' m.');
    this.work=null;this.cool=w.cool;p.energy-=w.energy;
    this.gesture(s.weapon,w.cool,t,{strike:true,impact:s.weapon==='bow'?.69:.42,from:{x:p.x,y:p.y}});
    return true;
  }
  strike(pose){
    const key=pose.kind,w=WEAPONS[key],ranged=key==='bow',target=pose.target;
    const targets=key==='blade'?this.world.animals.filter(a=>dist(a,this.p)<=w.reach):[target];
    this.emit('sound','swing');
    for(const a of targets){
      if(!this.visible(a)||a.hp<=0||dist(ranged?pose.from:this.p,a)>w.reach+(ranged?60:25))continue;
      const wild=a.type==='boar',braced=wild&&(a.phase==='aim'||a.phase==='charge');
      let hit=w.damage;
      if(wild&&ranged)hit=2;
      if(wild&&key==='harpoon')hit++;
      if(braced&&(key==='spear'||key==='harpoon')){
        a.phase='tired';a.wait=1.55;
        if(key==='spear')hit+=2;
        this.say('Đã chặn cú lao!');
      }
      a.hp-=hit;a.hit=.19;this.emit('dust',a);
      this.emit('impact',{x:a.x,y:a.y,hit});
      if(a.hp<=0){
        a.ready=this.s.time+(wild?290:170);
        this.give({meat:wild?5:a.type==='deer'?3:1},a);
        this.bump(a.type);this.checkStory();
      }
    }
  }
  dodge(){
    if(this.dash>0||this.p.energy<22||this.fishing)return false;
    this.pose=null;this.p.energy-=22;this.dash=.25;this.invul=.52;this.work=null;this.emit('sound','swing');return true;
  }
  hurt(n) {
    if(this.invul>0)return;
    this.p.hp-=n*(this.stat('coat')?.61:1);
    this.invul=1.1;this.emit('hurt');
  }
  rescue(cause) {
    const {p,s}=this,home=this.building('home')||START;
    Object.assign(p,{x:home.x,y:home.y,hp:68,water:60,food:60,energy:86});
    s.voyage=null;this.chart=null;
    this.pose=null;this.invul=6;this.work=null;this.fishing=null;s.rescues++;
    if(!this.stat('store'))for(const k of ['fruit','meal','water','coco'])if(s.inv[k])s.inv[k]--;
    this.emit('rescue',cause);this.emit('save');
  }
  wildlife(dt){
    const {p,s}=this;
    for(const a of this.world.animals){
      if(a.ready>s.time)continue;
      if(a.hp<=0){a.hp=FAUNA[a.type][3];a.x=a.sx;a.y=a.sy;a.phase='walk';}
      if(Math.abs(a.x-p.x)>1150||Math.abs(a.y-p.y)>960)continue;
      a.hit=Math.max(0,(a.hit||0)-dt);
      const d=dist(a,p),wild=a.type==='boar',toward=Math.atan2(p.y-a.y,p.x-a.x);
      let speed=FAUNA[a.type][4];
      a.wait-=dt;
      if(a.phase==='aim'){
        speed=0;
        if(a.wait<=0){a.phase='charge';a.wait=.62;}
      }else if(a.phase==='charge'){
        speed=415;
        if(d<64){this.hurt(23);a.wait=0;}
        if(a.wait<=0){a.phase='tired';a.wait=2;}
      }else if(a.phase==='tired'){
        speed=0;
        if(a.wait<=0)a.phase='walk';
      }else if(wild&&d<243){
        a.angle=toward;a.wait=.95;a.phase='aim';speed=0;this.emit('sound','growl');
      }else if(!wild&&d<(a.type==='crab'?58:152)){
        a.angle=toward+Math.PI;speed*=a.type==='crab'?1.4:2.7;
      }else if(a.wait<=0){
        const far=Math.hypot(a.sx-a.x,a.sy-a.y)>204;
        a.angle=far?Math.atan2(a.sy-a.y,a.sx-a.x):this.random()*Math.PI*2;
        a.wait=1+this.random()*3;a.rest=!far&&this.random()>.48;
      }else if(a.rest)speed=0;
      const x=a.x+Math.cos(a.angle)*speed*dt,y=a.y+Math.sin(a.angle)*speed*dt;
      if(shore(x,y)>5){a.x=x;a.y=y;}else{a.angle+=Math.PI;a.wait=0;}
      a.flip=Math.cos(a.angle)<0;a.run=speed>70;
      a.frame=FAUNA[a.type][1]+(a.run&&['boar','deer'].includes(a.type)?1:0);
    }
  }
  tick(dt,input={}) {
    if(dt<=0||!Number.isFinite(dt))return;
    const {s,p}=this;
    s.played+=dt;
    if(s.explore){wildTick(this,dt,input);return;}
    s.time+=dt;
    this.cool=Math.max(0,this.cool-dt);this.dash=Math.max(0,this.dash-dt);this.invul=Math.max(0,this.invul-dt);
    const afloat=!!s.voyage;
    if(afloat&&s.voyage.anchored)return;
    if(afloat){seaTick(this,dt,input);input={};}
    let dx=input.x||0,dy=input.y||0;
    if(this.fishing) {
      dx=dy=0;this.fishing.t+=dt;
      if(this.fishing.t>this.fishing.wait+5){this.fishing=null;this.say('Cá đã bơi đi.');}
    }
    if(this.dash>0&&!dx&&!dy)dx=p.dir;
    const length=Math.hypot(dx,dy);
    this.moving=length>.02;
    const running=input.run&&this.moving&&p.energy>2;
    const speed=this.dash>0?470:(this.stat('boots')?166:145)*(running?1.58:1);
    if(this.moving){
      if(!this.pose?.strike)this.pose=null;
      if(Math.abs(dx)>.05)p.dir=Math.sign(dx);
      p.look=Math.abs(dx)>.04?0:Math.sign(dy);
      const sx=dx/length*speed*dt,sy=dy/length*speed*dt;
      if(shore(p.x+sx,p.y)>1)p.x+=sx;
      if(shore(p.x,p.y+sy)>1)p.y+=sy;
      this.work=null;
    }
    if(this.work){
      const w=this.work;
      const old=(1-w.left/w.time)*w.cycles;
      w.left-=dt;
      const progress=(1-w.left/w.time)*w.cycles;
      if(Math.floor(progress+.3)>Math.floor(old+.3)){
        this.emit('sound',w.kind==='lift'?'leaf':'chop');
        if(w.kind!=='lift')this.emit('chips',w.o);
      }
      if(w.left<=0){this.work=null;this.harvestNode(w.o,w.kind);}
    }
    if(this.pose){
      const pose=this.pose;
      pose.t+=dt;
      if(pose.strike&&!pose.hit&&pose.t>=pose.duration*pose.impact){
        pose.hit=true;this.strike(pose);
      }
      if(pose.t>=pose.duration)this.pose=null;
    }
    p.energy=clamp(p.energy+dt*(running?(this.stat('boots')?-8:-13):this.cool>0||this.dash?0:13),0,100);
    p.food=Math.max(0,p.food-dt*(running?.155:.093));
    p.water=Math.max(0,p.water-dt*(running?.236:.132)*(this.stat('pack')?.67:1));
    const rain=this.weather!=='Nắng';
    const warm=!afloat&&this.s.buildings.some(b=>(b.type==='fire'||b.type==='home')&&dist(b,p)<145);
    // A lethal boar strike lands at the end of the previous tick. Snapshot
    // its result before this tick can also deplete a survival meter.
    const struck=p.hp<=0;
    if(!p.food||!p.water)p.hp-=dt*1.2;
    else if(warm)p.hp=Math.min(100,p.hp+dt*1.2);
    else if(rain&&!this.stat('coat')&&this.night&&p.hp>20)p.hp-=dt*.14;
    if(p.hp<=0)this.rescue(struck?'boar':!p.water?'water':'food');
    if(!afloat)this.wildlife(dt);
    for(const b of s.buildings){
      if(b.type==='tank'&&!b.damage)b.water=Math.min(8,b.water+dt/(rain?9:46));
      if(b.type==='plot'&&b.crop==='dry'&&rain)b.crop=s.time+69;
    }
    this.breath-=dt;
    if(this.breath<=0){
      this.breath=1;
      for(const n of this.world.nodes)if(n.ready&&n.ready<=s.time+1){
        n.ready=s.buildings.some(b=>dist(b,n)<b.size*.38+n.size*.2)?s.time+8:n.ready<=s.time?0:n.ready;
      }
      this.checkStory();
    }
    if(Math.floor(s.time/90)!==Math.floor((s.time-dt)/90)){
      for(const id of Object.keys(JOBS))if(this.stat(id)){
        totals(s.stock,JOBS[id][s.jobs[id]][1],(this.stat('mill')&&!this.building('mill').damage?2:1)+Math.min(2,this.stat('cabin')));
      }
    }
  }
  snapshot(){
    const ready={};
    for(const n of this.world.nodes)if(n.ready>this.s.time)ready[n.id]=n.ready;
    return JSON.stringify({state:this.s,ready,animals:this.world.animals.map(a=>[a.x,a.y,a.hp,a.ready])});
  }
  restore(json){
    const {state:s,ready,animals}=JSON.parse(json);
    const num=v=>Number.isFinite(v)&&v>=0&&v<1e9;
    const bag=obj=>obj&&Object.entries(obj).every(([key,v])=>Object.hasOwn(ITEMS,key)&&num(v));
    const record=obj=>obj&&Object.getPrototypeOf(obj)===Object.prototype;
    if(!s||![s.inv,s.stock,s.count,s.jobs,s.tools,ready].every(record)
      ||!Array.isArray(animals)||s.version!==VERSION||!num(s.time)||!Number.isInteger(s.chapter)||!STORY[s.chapter]
      ||![0,1,2].includes(s.level)||!Array.isArray(s.orders)||!Array.isArray(s.notes)
      ||s.notes.some(i=>!Number.isInteger(i)||!NOTES[i])
      ||![s.p.x,s.p.y,s.p.hp,s.p.food,s.p.water,s.p.energy].every(num)||shore(s.p.x,s.p.y)<0
      ||!bag(s.inv)||!bag(s.stock)||!Object.keys(s.tools).every(k=>Object.hasOwn(TOOLS,k))
      ||!Object.values(s.count).every(num)||!Object.keys(JOBS).every(k=>Number.isInteger(s.jobs[k])&&JOBS[k][s.jobs[k]])
      ||!Array.isArray(s.buildings)||s.count.boat&&!s.buildings.some(b=>b.type==='pier')||s.buildings.some(b=>!Object.hasOwn(BUILD,b.type)||!/^b\d+$/.test(b.id)
        ||!num(b.x)||!num(b.y)||shore(b.x,b.y)<0||island(b.x,b.y)!==0||!num(b.water))
      ||!Object.values(ready).every(num)||animals.length!==this.world.animals.length)
      throw new Error('Bản lưu không hợp lệ');
    s.runs??={};s.projects??={};s.played??=s.time;
    if(!num(s.played)||!num(s.after)||!num(s.serial)||!Number.isInteger(s.seed)||s.seed<0||s.seed>4294967295||!num(s.rescues)
      ||typeof s.done!=='boolean'||![null,'sail','stay'].includes(s.ending)
      ||s.orders.some(i=>!Number.isInteger(i)||!CONTRACTS[i])
      ||s.buildings.length>2000||new Set(s.buildings.map(b=>b.id)).size!==s.buildings.length
      ||s.buildings.some(b=>b.crop!=null&&b.crop!=='dry'&&!num(b.crop)))throw Error('Dữ liệu không hợp lệ');
    const validStats=(values,list)=>Object.entries(values).every(([k,v])=>/^\d+$/.test(k)&&list[k]&&num(v));
    if(!record(s.runs)||!record(s.projects)||!validStats(s.runs,VOYAGES)||!validStats(s.projects,WORKS))throw Error('Tiến độ lỗi');
    if(s.voyage){
      const b=s.voyage;
      if(!s.buildings.some(o=>o.type==='pier')||!s.count.boat||!Number.isInteger(b.i)||!VOYAGES[b.i]||![b.x,b.y,b.hull,b.stamina,b.guard,b.seconds].every(num)
        ||b.x>WATER_SIZE||b.y>WATER_SIZE||!Number.isFinite(b.a)||!Array.isArray(b.crates)
        ||!Number.isInteger(b.index))throw Error('Hải trình lỗi');
      this.chart=chart(b.i);
      if(!this.chart.marks[b.index])throw Error('Phao lỗi');
    }
    for(const b of s.buildings){
      const [name,frame,size]=BUILD[b.type],level=b.type==='home'?s.level:0;
      Object.assign(b,{kind:'building',name:b.type==='home'?HOUSES[level]:name,sheet:b.type.startsWith('decor')?'s':'v',frame:frame+level,size:size+25*level});
    }
    const essentials={home:1,bench:2,pier:3,kitchen:5,kiln:6,tower:7,store:8,radio:9};
    for(const [type,n] of Object.entries(essentials))if(s.chapter>=n&&!s.buildings.some(b=>b.type===type))
      throw Error('Thiếu công trình theo tiến độ');
    // V1 automatically used the strongest spear in the bag.
    if(!Object.hasOwn(WEAPONS,s.weapon)||s.tools[s.weapon]!==true)
      s.weapon=['harpoon','spear','bow','blade'].find(k=>s.tools[k]===true)||null;
    restoreWild(s);this.s=s;
    for(const n of this.world.nodes)n.ready=ready[n.id]||0;
    this.world.animals.forEach((a,i)=>{
      const data=animals[i];
      if(!Array.isArray(data)||data.length!==4||!data.every(Number.isFinite))throw new Error('Động vật không hợp lệ');
      [a.x,a.y,a.hp,a.ready]=data;
    });
  }
}
