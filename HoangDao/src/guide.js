import { sitesBelow, diveGear } from './expedition.js';
import { homeEvents, familySite } from './family.js';
import { BUILD, TOOLS, RECIPES, ITEMS, UPGRADES } from './data.js';
import { ISLANDS, dist, island, shore } from './world.js';

// Use the actual gates, costs and inventory for both the journal and the HUD.
// A recommendation never spends materials. It leads to a station or a recipe.
// Every approach inside the guided walking radius must allow a shore dive,
// including arrivals from inland at the edge of the circle.
export const BERTH={x:2632,y:3900,name:'Bãi Trăng',size:24};
export const BEACH_STOP=22;
// Each island has a continuous shoreline around its centre. If a direct
// walk cuts across a bay, bend the route inland until both legs are dry.
export function inlandTurn(start,end){
  const dry=(a,b)=>{
    const n=Math.ceil(dist(a,b)/10);
    for(let i=1;i<n;i++){
      const f=i/n;
      if(shore(a.x+(b.x-a.x)*f,a.y+(b.y-a.y)*f)<6)return false;
    }
    return true;
  };
  if(dry(start,end))return null;
  const [cx,cy]=ISLANDS[island(start.x,start.y)];
  for(let i=1;i<10;i++){
    const f=i/10;
    const via={x:(start.x+end.x)*.5*(1-f)+cx*f,y:(start.y+end.y)*.5*(1-f)+cy*f};
    if(dry(start,via)&&dry(via,end))return via;
  }
  return {x:cx,y:cy};
}
export const departureSteps=[
  ['wreck','Nhặt túi đồ ở xác tàu'],
  ['axe','Chế rìu đá'],
  ['home','Dựng mái trú ở Bãi Trăng'],
  ['fire','Nhóm lửa rồi về mái trú ngủ'],
  ['spring','Lấy nước ở suối Lưng Đồi'],
  ['bench','Dựng bàn mộc'],
  ['bay','Đem nước, quả và dây cho bác Bảy ở Bãi Lưới'],
  ['rod','Làm cần câu rồi ngủ ở nhà'],
  ['pier','Đóng bến trên cát sát mép nước'],
  ['catch','Kéo trúng 5 mẻ cá',5],
  ['make:roast','Nướng 4 phần cá trên lửa trại',4],
  ['boat','Lắp buồm và giao lương ở bến'],
];
export function focusStep(g) {
  const goal=g.goal, key=goal?.[0], islandId=island(g.p.x,g.p.y);
  const item=(label,action,detail,target)=>({label,action,detail,target});
  const point=(o,verb,detail,pierAction)=>{
    if(!o)return item(verb,'panel map',detail);
    if(islandId!==island(o.x,o.y)){
      const destination=island(o.x,o.y),boat=islandId?g.site('boat'+islandId):g.building('pier');
      if(boat){
        const name=islandId?'Về Đảo Trăng':destination===1?'Đến Hòn Mầm':'Đến Hòn Mắt';
        const step=item(name+' · '+(islandId?'thuyền bờ tây':'tại bến'),g.closeTo(boat)?'use '+boat.id:'pin '+boat.id,
          (islandId?'Tìm thuyền ở bờ tây. ':'Mở Bến thuyền (E), chọn “'+name+'”. ')+detail,boat);
        if(!islandId)step.pierAction='sail '+destination;
        return step;
      }
    }
    const step=item(verb,g.closeTo(o)?'use '+o.id:'pin '+o.id,detail,o);
    if(o.type==='pier'&&pierAction)step.pierAction=pierAction;
    return step;
  };
  if(g.stat('child'))return item('Tiếp tục dựng xóm','panel journal 4','Tìm cờ đỏ và khôi phục các công trình trên đảo.');
  if(g.s.voyage)return item(g.s.voyage.anchored?'Nhảy xuống nước hoặc nhổ neo':'Thả neo để lặn','panel runs','Chọn Về bến để tiếp tục câu chuyện trên đảo.');
  if(g.s.done&&g.s.chapter===2&&g.stat('boat'))return point(g.building('pier'),'Lên thuyền đến Hòn Mầm','Chọn Đến Hòn Mầm tại bến. An qua đêm trên thuyền, mở chương 4 khi cập bờ.','sail 1');
  if(g.s.done)return point(g.building('home'),'Về nhà ngủ để sang chương '+(g.s.chapter+2),'Chạm mái trú hoặc nhấn E rồi chọn Ngủ đến sáng. Bạn cũng có thể ở lại làm việc đến bình minh.');
  const plan=(id,visited=new Set(),quantity=1,purpose='')=>{
    if(visited.has(id))return null;
    visited.add(id);
    const build=BUILD[id],tool=TOOLS[id],recipe=RECIPES[id];
    if(!(build||tool||recipe))return null;
    if(build&&islandId)return point(g.building('home'),'Về dựng làng',build[0]+' phải đặt trên Đảo Trăng.');
    const requirement=build?build[5]:(tool||recipe)[4];
    if(requirement&&g.requires(requirement)){
      if(g.building(requirement)?.damage)return point(g.building(requirement),'Sửa '+BUILD[requirement][0],'Mang 4 gỗ, 3 đá và 1 dây thừng.');
      if(BUILD[requirement]||TOOLS[requirement])return plan(requirement,visited);
      if(g.site(requirement))return point(g.site(requirement),'Tìm '+g.site(requirement).name,'Gặp người ở vùng được đánh dấu.');
    }
    const cost=tool?tool[2]:(build||recipe)[3];
    // Plan a full batch for repeated early chores, including ingredients
    // of the sail. Never round four needed items up to the generic ×5.
    const batch=recipe?Math.min(5,Math.ceil(quantity/recipe[2])):1;
    const total=Object.fromEntries(Object.entries(cost).map(([k,n])=>[k,n*batch]));
    const task=(build||tool||recipe)[0]+(batch>1?' ×'+batch*recipe[2]:'');
    const missing=ingredient(total,visited,task);
    if(missing)return missing;
    if(id==='pier'&&shore(g.p.x,g.p.y)>330)return item('Đến bờ cát để đóng bến','berth','Theo dấu vàng tới Bãi Trăng, mở Xây dựng (B) và chọn Bến thuyền. Dùng Đặt tự động để đặt sát mép nước.',BERTH);
    if(build)return item('Xây '+build[0].toLowerCase(),'focus '+id,build[4]);
    if(tool)return item('Chế '+tool[0].toLowerCase(),'focus '+id,tool[3]);
    const why=purpose?'Chuẩn bị cho '+purpose+'. ':'';
    const detail=why+(batch>1?'Đã đủ nguyên liệu. Chọn “Làm đủ ×'+batch+'” trong ô đánh dấu.':'Chọn Chế tạo trong ô đánh dấu.');
    return {...item(task,'focus '+id,detail),batch,total,purpose};
  };
  const ingredient=(cost,visited=new Set(),purpose='')=>{
    const need=Object.keys(cost).find(k=>(g.s.inv[k]||0)<cost[k]);
    if(!need)return null;
    if(need==='crop')return gardenStep();
    if(need==='pearl')return forDive(3);
    const via=need==='meal'?'roast':need;
    if(RECIPES[via])return plan(via,visited,cost[need]-(g.s.inv[need]||0),purpose);
    if(need==='coco'&&!g.stat('axe'))return plan('axe',visited);
    if(need==='ore'&&!g.stat('pick'))return plan('pick',visited);
    const source=g.supply(need);
    const text='Cần thêm '+(cost[need]-(g.s.inv[need]||0))+' '+ITEMS[need][0].toLowerCase();
    if(!source&&islandId)return point(g.site('spring'),'Về Đảo Trăng lấy vật liệu',text);
    if(!source){
      const stock=g.building('store')||g.site('bay');
      if(g.s.stock[need])return point(stock,'Nhận '+ITEMS[need][0].toLowerCase()+' ở kho','Chọn Nhận tất cả để dùng vật liệu dân làng gom được.');
      return item(text,'panel map','Tạm hết trên đảo. Đóng bảng để chờ mọc lại, ngủ qua đêm hoặc đổi hàng tại bến.');
    }
    const how=need==='fish'?'Chọn Thả câu ở bến, kéo khi phao vào vạch vàng.':
      source.kind==='animal'?'Theo dấu chỉ đường và nhấn F khi thú vào tầm.':
      g.closeTo(source)?'Chọn “'+g.prompt(source)+'” bên dưới hoặc đóng bảng và nhấn E.':
      'Chọn Đi tới rồi nhấn E khi An dừng lại.';
    const label=text.toLowerCase().endsWith(' '+source.name.toLowerCase())?text:text+' · '+source.name;
    return point(source,label,text+(purpose?' cho '+purpose:'')+'. '+how,need==='fish'?'cast':undefined);
  };
  const forDive=i=>{
    if(i===0){
      if(shore(g.p.x,g.p.y)<=140)return item('Tìm vỏ ốc ở bãi cạn','dive 0','Chọn Bơi tới dấu, lấy vỏ ốc rồi bơi về bờ.');
      if(islandId)return point(g.site('spring'),'Về Bãi Trăng','Tìm thuyền ở bờ tây.');
      return item('Đến bãi cạn tìm vỏ ốc','berth','Chọn Đi tới để ra bãi cát. Khi An dừng, chọn Lặn từ bờ hoặc nhấn E.',BERTH);
    }
    const missing=diveGear.find(k=>!g.stat(k));
    if(missing)return plan(missing);
    const pier=g.building('pier'),name=sitesBelow[i].name;
    const detail='Chọn Lái tới '+name+'. Ra khơi, thả neo rồi nhảy xuống. Theo dấu vàng và bơi về thuyền khi xong.';
    return g.closeTo(pier)?item('Lặn ở '+name,'expedition '+i,detail):point(pier,'Đến bến · '+name,detail);
  };
  const gardenStep=()=>{
    const plot=g.supply('crop');
    if(!plot)return plan('plot');
    if(!plot.crop&&!g.s.inv.seed)return plan('seed');
    if(plot.crop==='dry'&&!g.s.inv.water)return ingredient({water:1});
    const wait=plot.crop>g.s.time;
    const step=point(plot,plot.crop==='dry'?'Tưới nước cho rau':!plot.crop?'Gieo hạt ở vườn rau':!wait?'Thu hoạch rau':'Chờ rau lớn · '+Math.ceil(plot.crop-g.s.time)+' giây',
      wait?'Đang dừng thời gian. Đóng bảng để cây lớn. Có thể lấy nước hay câu cá trong khi chờ.':
      !plot.crop?'Chọn Gieo hạt, rồi mở luống này để tưới nước.':plot.crop==='dry'?'Chọn Tưới nước. Đóng bảng để cây lớn trong 69 giây.':'Rau đã lớn. Mở luống và chọn Thu hoạch.');
    if(wait&&step.target===plot)step.waiting=true;
    return step;
  };
  if(homeEvents[key]){
    const event=homeEvents[key],o=familySite(g,key);
    if(event.cost&&!g.can(event.cost))return ingredient(event.cost,new Set(),event.title);
    const detail='Đến '+o.name.toLowerCase()+' rồi chọn “'+event.title+'”.';
    return g.closeTo(o)?item(event.title,'panel family',detail):point(o,goal[2],detail);
  }
  if(key==='panther'){
    if(!g.weapon)return item('Cầm lao tre','panel weapons','Trang bị lao hoặc cung trước khi lên đồi.');
    const hill=g.site('hill');
    const advice='Chọn Đối đầu Báo Gai. Bấm Space khi thấy “Né ngay!”, rồi dùng F khi nó dừng.';
    return g.closeTo(hill)?item('Đối đầu Báo Gai','dive 4',advice):point(hill,'Lên Đồi Gió tìm Báo Gai',advice);
  }
  const depthTask=sitesBelow.findIndex(s=>s.key===key);
  if(depthTask>=0)return forDive(depthTask);
  if(key==='wreck')return point(g.site('wreck'),'Nhặt túi đồ ở xác tàu',g.closeTo(g.site('wreck'))?'Chọn Xác tàu bên dưới hoặc đóng bảng và nhấn E.':'Đi theo dấu vàng bằng WASD hoặc chọn Đi tới. Đến gần, nhấn E hoặc chạm xác tàu để nhặt túi.');
  if(g.s.chapter===3&&islandId===1&&!g.stat('mai')){
    const mai=g.site('mai');
    if(g.can(g.story.cost))return point(mai,'Đến gặp Mai','Tìm Mai ở giữa đảo rồi chọn Giao vật phẩm.');
    const next=ingredient(g.story.cost,new Set(),'Mai');
    return {...next,label:next.label+' cho Mai'};
  }
  if(g.s.chapter===3&&g.stat('mai')&&islandId===1)
    return point(g.site('boat1'),'Về Đảo Trăng gặp lại Mai','Đến thuyền ở bờ tây rồi chọn Về Đảo Trăng. Tiếp tục dựng vườn ở xóm.');
  if(key==='spring')return point(g.site('spring'),'Lấy nước ở suối Lưng Đồi','Đến gần rồi chạm suối hoặc nhấn E để uống và lấy nước. Bác Bảy cần 2 nước, 4 quả rừng và 2 dây thừng.');
  if(key==='harvest')return gardenStep();
  if(key==='catch')return point(g.building('pier')||g.site('shoal'),'Thả câu ở bến · '+g.stat(key)+'/'+goal[1],'Tại bến, chọn Thả câu. Khi phao vào vùng vàng, chạm Kéo cần hoặc nhấn E.','cast');
  if(key==='boar'&&!g.weapon)return item('Trang bị lao trước khi săn','panel weapons','Chọn lao hoặc đinh ba. Chạm vào lợn rừng hoặc bấm F khi nó lấy đà.');
  if(key==='mai'&&!islandId&&g.can(g.story.cost))return point(g.site('mai'),'Đến Hòn Mầm tìm Mai','Mang thuốc, vải và dừa tới cho Mai.');
  if(key==='boar'){
    if(islandId)return point(g.site('hill'),'Về đảo săn lợn rừng','Tìm thuyền ở bờ tây.');
    return point(g.marker(),'Săn lợn rừng · '+g.stat('boar')+'/3','Theo dấu đến gần. Dùng F hoặc chạm vào lợn lúc nó lấy đà. Né bằng Space hoặc nút chạy.');
  }
  if(key==='mine'&&islandId&&!g.supply('ore'))return point(g.site('mine'),'Về mỏ đồng','Hết quặng trên đảo này.');
  if(key==='level')return ingredient(UPGRADES[g.s.level])||point(g.building('home'),goal[2],'Chạm vào nhà hoặc nhấn E để nâng cấp.');
  if(key==='repair')return ingredient({wood:4,stone:3,rope:1})||point(g.marker(),goal[2],'Sửa từng công trình được đánh dấu.');
  if(g.story.cost&&key===(g.story.flag||g.story.receiver)){
    const receiver=g.site(g.story.receiver)||g.building(g.story.receiver);
    return ingredient(g.story.cost,new Set(),receiver?.name)||point(receiver,goal[2],key==='boat'?'Tại bến chọn Lắp buồm và chất lương. Sau đó chọn Đến Hòn Mầm để tìm Mai.':'Đến nơi rồi chọn Giao vật phẩm.','deliver');
  }
  const action=key?.startsWith('make:')?plan(key.slice(5),new Set(),goal[1]-g.stat(key)):plan(key);
  if(action)return action;
  const destination=g.site(goal?.[3])||g.building(goal?.[3]);
  return point(['mine','boar'].includes(key)?g.marker():destination,goal[2],g.story.text);
}
export function seaStep(g) {
  const id=island(g.p.x,g.p.y),o=id?g.site('boat'+id):g.building('pier');
  if(!g.stat('boat')||!o||g.s.chapter>=3&&!id&&sitesBelow.slice(0,4).some(row=>row.key===g.goal?.[0]))return focusStep(g);
  const current=focusStep(g);
  if(current.target===o||current.action==='panel family'&&g.closeTo(o))return current;
  return {target:o,action:g.closeTo(o)?'use '+o.id:'pin '+o.id,
    label:id?'Về bến Đảo Trăng':g.closeTo(o)?'Mở bến thuyền':'Chỉ đường đến bến',
    detail:id?'Chiếc thuyền ở mé tây đảo sẽ đưa An về xóm.':'Mở Bến thuyền (E). Chọn đảo để đi với bác Bảy hoặc chọn Hải trình phụ để tự lái.'};
}
