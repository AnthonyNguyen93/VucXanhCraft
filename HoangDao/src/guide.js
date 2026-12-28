import { BUILD, TOOLS, RECIPES, ITEMS, UPGRADES } from './data.js';
import { island, shore } from './world.js';

// Use the actual gates, costs and inventory for both the journal and the HUD.
// A recommendation never spends materials. It leads to a station or a recipe.
export const BERTH={x:2632,y:3865,name:'Bãi đóng thuyền',size:24};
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
  const point=(o,verb,detail)=>{
    if(!o)return item(verb,'panel map',detail);
    if(islandId!==island(o.x,o.y)){
      const destination=island(o.x,o.y),boat=islandId?g.site('boat'+islandId):g.building('pier');
      if(boat){
        const name=islandId?'Về Đảo Trăng':destination===1?'Đến Hòn Mầm':'Đến Hòn Mắt';
        return item(name+' · '+(islandId?'thuyền bờ tây':'tại bến'),g.closeTo(boat)?'use '+boat.id:'pin '+boat.id,
          (islandId?'Tìm thuyền ở bờ tây. ':'Dùng E tại bến, chọn “'+name+'”. ')+detail,boat);
      }
    }
    return item(verb,g.closeTo(o)?'use '+o.id:'pin '+o.id,detail,o);
  };
  if(g.s.ending)return item('Tiếp tục dựng xóm','panel journal 4','Tìm cờ đỏ và khôi phục các công trình trên đảo.');
  if(g.s.done&&g.s.chapter===2&&g.stat('boat'))return point(g.building('pier'),'Lên thuyền đến Hòn Mầm','Chọn Đến Hòn Mầm tại bến. An qua đêm trên thuyền, mở chương 4 khi cập bờ.');
  if(g.s.done)return point(g.building('home'),'Về nhà ngủ để sang chương '+(g.s.chapter+2),'Dùng E ở nhà, chọn Ngủ đến sáng. Bạn cũng có thể ở lại làm việc đến bình minh.');
  const plan=(id,visited=new Set())=>{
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
    const cost=tool?tool[2]:(build||recipe)[3],missing=ingredient(cost,visited);
    if(missing)return missing;
    if(id==='pier'&&shore(g.p.x,g.p.y)>330)return item('Đến bờ cát để đóng bến','berth','Theo dấu vàng tới Bãi Trăng, bấm B và chọn Bến thuyền. Dùng Đặt tự động để đặt sát mép nước.',BERTH);
    if(build)return item('Xây '+build[0].toLowerCase(),'focus '+id,build[4]);
    return item(tool?'Chế '+tool[0].toLowerCase():recipe[0],'focus '+id,tool?tool[3]:'Đã đủ nguyên liệu. Chọn Chế tạo trong công thức được đánh dấu.');
  };
  const ingredient=(cost,visited=new Set())=>{
    const need=Object.keys(cost).find(k=>(g.s.inv[k]||0)<cost[k]);
    if(!need)return null;
    const via=need==='meal'?'roast':need;
    if(RECIPES[via])return plan(via,visited);
    if(need==='coco'&&!g.stat('axe'))return plan('axe',visited);
    if(need==='ore'&&!g.stat('pick'))return plan('pick',visited);
    const source=g.supply(need);
    const text='Cần thêm '+(cost[need]-(g.s.inv[need]||0))+' '+ITEMS[need][0].toLowerCase();
    if(!source&&islandId)return point(g.site('spring'),'Về Đảo Trăng lấy vật liệu',text);
    if(!source)return item(text,'panel map','Tài nguyên mọc lại theo thời gian. Có thể đổi hàng ở bến.');
    return point(source,text+' · '+source.name,text+'. '+(need==='crop'?'Gieo hạt, tưới và đóng bảng chờ cây lớn.':need==='fish'?'Thả cần tại bến, kéo khi phao vào vùng vàng.':'Đến dấu vàng rồi nhấn E hoặc chạm trực tiếp vào vật.'));
  };
  if(key==='wreck')return point(g.site('wreck'),'Nhặt túi đồ ở xác tàu','Đi theo dấu vàng bằng WASD hoặc chạm xác tàu. Tìm bác Bảy để sửa thuyền ra biển.');
  if(g.s.chapter===3&&islandId===1&&!g.stat('mai')){
    const mai=g.site('mai');
    if(g.can(g.story.cost))return point(mai,'Đến gặp Mai','Tìm Mai ở giữa đảo rồi chọn Giao vật phẩm.');
    const next=ingredient(g.story.cost);
    return {...next,label:next.label+' cho Mai'};
  }
  if(key==='harvest'){
    const plot=g.supply('crop');
    if(!plot)return plan('plot');
    if(!plot.crop&&!g.s.inv.seed)return plan('seed');
    if(plot.crop==='dry'&&!g.s.inv.water)return ingredient({water:1});
    return point(plot,plot.crop==='dry'?'Tưới nước cho rau':!plot.crop?'Gieo hạt ở vườn rau':plot.crop<=g.s.time?'Thu hoạch rau':'Chờ rau lớn','Gieo hạt rồi tưới nước. Đóng bảng để cây lớn trong 69 giây.');
  }
  if(key==='catch')return point(g.building('pier')||g.site('shoal'),'Thả câu ở bến · '+g.stat(key)+'/'+goal[1],'Đến bến, chọn Thả câu rồi nhấn E lúc phao vào vùng vàng.');
  if(key==='boar'&&!g.weapon)return item('Trang bị lao trước khi săn','panel weapons','Chọn lao hoặc đinh ba rồi bấm F khi lợn rừng lấy đà.');
  if(key==='mai'&&!islandId&&g.can(g.story.cost))return point(g.site('mai'),'Đến Hòn Mầm tìm Mai','Mang thuốc, vải và dừa tới cho Mai.');
  if(key==='level')return ingredient(UPGRADES[g.s.level])||point(g.building('home'),goal[2],'Dùng E tại nhà để nâng cấp.');
  if(key==='repair')return ingredient({wood:4,stone:3,rope:1})||point(g.marker(),goal[2],'Sửa từng công trình được đánh dấu.');
  if(g.story.cost&&key===(g.story.flag||g.story.receiver)){
    const receiver=g.site(g.story.receiver)||g.building(g.story.receiver);
    return ingredient(g.story.cost)||point(receiver,goal[2],key==='boat'?'Tại bến chọn Lắp buồm và chất lương. Sau đó chọn Đến Hòn Mầm để tìm Mai.':'Đến nơi rồi chọn Giao vật phẩm.');
  }
  const action=plan(key?.startsWith('make:')?key.slice(5):key);
  if(action)return action;
  const destination=g.site(goal?.[3])||g.building(goal?.[3]);
  return point(['mine','boar'].includes(key)?g.marker():destination,goal[2],g.story.text);
}
export function seaStep(g) {
  const id=island(g.p.x,g.p.y),o=id?g.site('boat'+id):g.building('pier');
  if(!g.stat('boat')||!o)return focusStep(g);
  const target=g.s.chapter>=9&&g.goal?.[0]!=='buoy1'?'Hòn Mắt':'Hòn Mầm';
  return {target:o,action:g.closeTo(o)?'use '+o.id:'pin '+o.id,
    label:id?'Về bến Đảo Trăng':g.closeTo(o)?'Mở bến thuyền':'Chỉ đường đến bến',
    detail:id?'Chiếc thuyền ở mé tây đảo sẽ đưa An về xóm.':'Dùng E ở bến. Chọn Đến '+target+' để qua đảo, hoặc Hải trình nếu muốn tự lái.'};
}
