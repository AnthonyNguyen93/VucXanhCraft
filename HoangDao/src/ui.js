import { opening, lifePanel, lastPage, helm, wildHud, waterButtons, depthHelp, lineFor } from './chapters.js';
import { sitesBelow, diveSpot } from './expedition.js';
import { vignette, portrait } from './wild-art.js';
import { atEvent, homeEvents } from './family.js';
import { ITEMS, TOOL_ART, TOOL_RANK, WEAPONS, BUILD, NO_LIMIT, TOOLS, RECIPES, NOTES, PUZZLES, DEALS, JOBS, CONTRACTS, STORY, UPGRADES, HOUSES } from './data.js';
import { SIZE, ISLANDS, clamp, zone, shore, island, landMetres } from './world.js';
import { amount, describe } from './game.js';
import { btn, circle, icon, art, equipmentArt } from './icons.js';
import { ellipse } from './terrain.js';

import { WORKS, builtHere } from './projects.js';
import { focusStep, seaStep, departureSteps } from './guide.js';
import { VOYAGES } from './sea.js';

export const $=id=>document.getElementById(id);
const titles={
  opening:['Ba tiếng tù và','compass'],depthHelp:['An toàn khi khám phá','compass'],discovery:['Dấu vết','book'],
  family:['Mái ấm','heart'],finale:['Vạch chì đầu tiên','heart'],
  thanks:['Gặp lại ở xóm','book'],departure:['Ra khơi','compass'],weapons:['Vũ khí','attack'],
  runs:['Hải trình','compass'],land:['Cập bến','compass'],
  bag:['Túi đồ','bag'],craft:['Chế tạo','craft'],build:['Xây dựng','build'],map:['Hải đồ','map'],
  journal:['Nhật ký','book'],menu:['Tạm dừng','menu'],help:['Cách chơi','help'],
  new:['Hành trình mới','compass'],story:['Nhật ký của An','book'],note:['Thư của mẹ','scroll'],
  rescue:['Dạt về bờ','heart'],site:['Trại','build'],confirm:['Thay bản lưu','save'],
};
const destinations={bay:'Bác Bảy',mai:'Mai',pier:'Bến thuyền',light:'Hải đăng',mill:'Cối xay gió',store:'Kho tiếp tế',tower:'Chòi canh'};
const grade=(key)=>{
  const n=WEAPONS[key]?.rank||TOOL_RANK[key];
  return n?'<span class="grade g'+n+'">Cấp '+['','I','II','III'][n]+'</span>':'';
};
const gearArt=(key,size=50)=>equipmentArt(key,size)||art('kit',TOOL_ART[key],size);
const stats=key=>{
  const w=WEAPONS[key];
  return w?`<div class="combatStats"><b>${w.damage} sát thương</b> · ${landMetres(w.reach)} m · ${w.energy} sức</div>`:'';
};
const tasks=(g)=>g.story.goals.map(([key,n,text])=>`<div class="line ${g.stat(key)>=n?'ok':''}">${icon(g.stat(key)>=n?'check':'compass')}<div class="grow">${text}</div><b>${Math.min(n,g.stat(key))} / ${n}</b></div>`).join('');
const itemArt=(key,n=34)=>equipmentArt(key,n)||art('i',ITEMS[key][1],n);
const card=(inside)=>'<div class="card">'+inside+'</div>';
const actions=(...buttons)=>'<div class="row">'+buttons.join('')+'</div>';
const tabs=(id,active,labels)=>'<div class="tabs">'+labels.map((name,i)=>btn('panel '+id+' '+i,name,'',+active===i?'current':'')).join('')+'</div>';
const desc=(item)=>[item[2]?'+'+item[2]+' no':'',item[3]?'+'+item[3]+' nước':'',item[4]?'+'+item[4]+' máu':''].filter(Boolean).join(' · ');
const heading=(title,pic,below='')=>`<div class="heading">${pic}<div class="grow"><h3>${title}</h3>${below?'<small>'+below+'</small>':''}</div></div>`;
const intro=(ch,g)=>`<p class="story">${g?.s.avatar==='man'&&ch.voice==='An'?'<canvas class="portrait" width="124" height="150" data-actor="man"></canvas>':art('l',ch.voice==='Mai'?7:ch.voice==='Bảy'?6:ch.voice==='Mẹ'?5:4,88)}<b>${ch.voice}</b><br>${ch.text}</p>`;
const ending=(g)=>g.s.ending==='stay'?'An nhận chìa khóa tháp. Từ nay, mỗi đêm có hai người thay nhau giữ đèn. Bảy lo luồng cá, Mai dạy bọn trẻ ươm hạt trên mái.':
  'An đưa mẹ lên Phù Sa đi đo lại những luồng tàu thất lạc. Mỗi lần cập bến, hai mẹ con lại trao cho Mai một tấm hải đồ mới.';
const clockText=h=>[Math.floor(h),Math.floor(h%1*60)].map(v=>('0'+v).slice(-2)).join(':');
const help=`<div class="stack">
  <div class="line">${icon('compass')}<p><b>Di chuyển</b><br>WASD, phím mũi tên hoặc chạm đất. Giữ Shift để chạy. Trên điện thoại, kéo nửa trái màn hình để đi.</p></div>
  <div class="line">${icon('hand')}<p><b>Nhặt và sử dụng</b><br>Đến gần, nhấn E hoặc chạm thẳng vào vật. Đứng yên đến khi thanh thu hoạch đầy. Chạm nguyên liệu trong công thức để tìm nhanh. Nhặt cành khô, đá cuội và bông trắng để làm rìu.</p></div>
  <div class="line">${icon('build')}<p><b>Dựng làng</b><br>Chọn Chế tạo (C) để làm đồ, Xây dựng (B) để đặt nhà trên đất trống gần An. Mở công trình để di chuyển miễn phí. Có bàn mộc và bếp, bạn có thể chế đồ ở mọi nơi.</p></div>
  <div class="line">${icon('heart')}<p><b>Sống sót</b><br>1 ăn, 2 uống, 3 hồi máu. Cũng có thể chạm thanh chỉ số. Hái quả, chặt dừa, lấy nước ở suối. Cạn thức ăn hay nước sẽ mất máu. Lửa và nhà giúp hồi phục.</p></div>
  <div class="line">${icon('attack')}<p><b>Đi săn</b><br>V mở Vũ khí. Chế dao phát từ gỗ, đá và sợi. F tấn công thú trong tầm, chạm trực tiếp để nhắm một con. Lao và đinh ba có thể chặn lợn rừng. Dùng Space để né đường lao màu đỏ. Khi kiệt sức, An trở về trại, mất tối đa một phần mỗi loại dừa, nước, quả và đồ nướng nếu chưa có kho.</p></div>
  <div class="line">${icon('map')}<p><b>Đi biển</b><br>Nút Ra khơi luôn chỉ bước tiếp theo. Chọn Đi tới để An đi bộ. Chọn Chỉ đường để tự đi theo dấu vàng. Thả câu ở biểu tượng cá hoặc bến. Chạm Kéo cần hoặc nhấn E khi phao vào vùng vàng. Lắp buồm ở bến trong chương 3. Quay về từ thuyền ở bờ tây hai hòn đảo.</p></div>
  <div class="line">${icon('book')}<p><b>Hành trình</b><br>Thanh dưới có Nhật ký (J) và Hải đồ (M). Dấu thoi vàng chỉ đích. Gieo hạt và tưới từng luống, chờ 69 giây. Gặp dân làng để nhận hàng. Mở Khôi phục trong nhật ký để xây các điểm cắm cờ. Đến bến để tự lái thuyền làm hải trình. Một ngày dài 8 phút. Xong chương có thể ngủ ở nhà để sang ngày mới.</p></div>
  <div class="line">${icon('save')}<p><b>Lưu và tạm dừng</b><br>Esc đóng bảng hoặc tạm dừng. Game tự lưu trên trình duyệt. Xuất tệp từ menu trước khi đổi máy hoặc mở bằng đường dẫn khác.</p></div>
</div>`;

function storyAction(step){
  if(step.action==='dive 0')return 'Lặn từ bờ';
  if(step.action==='dive 4'||step.action==='panel family')return step.label;
  if(step.action.startsWith('expedition '))return 'Lái tới '+sitesBelow[+step.action.split(' ')[1]].name;
}

export function rescueMessage(cause,weapon){
  if(cause==='boar'){
    const brace=weapon==='spear'||weapon==='harpoon';
    return 'Lợn rừng đã húc ngã An. '+(brace?
      'Khi thấy “Đỡ ngay”, nhấn F hoặc chạm nút đánh để chặn cú lao. Đợi nó mất sức rồi đánh tiếp.':
      'Né sang bên bằng phím cách hoặc nút chạy. Mở Vũ khí để chế và trang bị lao tre trước khi quay lại.');
  }
  if(cause==='water')return 'An kiệt sức vì khát. Chạm giọt nước hoặc nhấn 2 để uống. Hết nước thì mở Hải đồ, chọn Suối và nhấn E ở bờ suối để lấy thêm.';
  return 'An kiệt sức vì đói. Chạm biểu tượng thức ăn hoặc nhấn 1 để ăn. Hái quả rừng, thu hoạch rau hoặc nướng cá trước khi đi xa.';
}
export class UI {
  constructor(){
    this.page=null;this.tab=0;this.lastToast=0;
    this.cursor={x:0,y:0};this.pin=null;this.dest=null;
    $('departure').innerHTML=art('kit',14,32)+'Ra khơi<kbd>R</kbd>';
    $('dock').innerHTML=['bag','craft','build','journal','map'].map((id,i)=>{
      const [title,k]=titles[id],key='ICBJM'[i];
      return `<button data-do="panel ${id}" aria-label="${title}" title="${title} (${key})">${icon(k)}${title}<kbd>${key}</kbd></button>`;
    }).join('');
    $('touch').innerHTML=circle('attack','Tấn công','attack')+circle('dodge','Né','run')+circle('interact','Tương tác','hand');
    $('vitals').innerHTML=[['hp','heart','#ff887c','Máu · 3'],['food','food','#ffcf6c','Ăn · 1'],
      ['water','drop','#74ddf5','Uống · 2'],['energy','bolt','#c4ef8f','Thể lực']].map(([key,k,color,name])=>
      `<button style="--color:${color}" aria-label="${name}" title="${name}" data-do="${key==='energy'?'panel help':'quick '+key}">${icon(k)}<span><i id="v-${key}"></i></span><b id="n-${key}"></b></button>`).join('');
  }
  soundButtons(muted){
    const audio=circle('audio',muted?'Bật âm thanh':'Tắt âm thanh',muted?'mute':'audio');
    const full=document.fullscreenEnabled?circle('fullscreen','Toàn màn hình','fullscreen'):'';
    $('titlebar').innerHTML=audio+full;
    $('top').innerHTML=full+audio+circle('panel menu','Tạm dừng','menu');
  }
  title(day){
    this.close();this.dest=this.pin=this.placing=this.hover=null;
    $('title').hidden=false;$('hud').hidden=true;
    $('actions').innerHTML=btn(day?'continue':'start',day?'Tiếp tục · Ngày '+day:'Bắt đầu hành trình','compass','primary')+
      actions(day?btn('panel new','Ván mới','add'):'',btn('panel help','Cách chơi','book'),btn('import','Mở tệp lưu','save'));
  }
  toast(text){
    $('message').textContent=text;$('message').hidden=false;clearTimeout(this.lastToast);
    this.lastToast=setTimeout(()=>$('message').hidden=true,2900);
  }
  hud(g){
    const {s,p}=g;
    for(const k of ['hp','food','water','energy']){
      const n=Math.max(0,Math.ceil(p[k]));
      $('v-'+k).style.width=n+'%';$('n-'+k).textContent=n;
      const meter=$('v-'+k).closest('button');
      meter.classList.toggle('urgent',k!=='energy'&&n<=(k==='hp'?30:19));
      meter.title=({hp:'Máu',water:'Nước',food:'Độ no',energy:'Thể lực'})[k]+' · '+n+'%';
    }
    const boat=s.voyage;
    $('wildHud').hidden=!s.explore;
    for(const id of ['vitals','climate','task','departure','gear','dock','touch','prompt'])$(id).hidden=!!s.explore;
    $('prompt').classList.toggle('atSea',!!boat);
    if(s.explore){this.step=null;wildHud(g,this);return;}
    $('departure').hidden=!!boat;
    $('gear').hidden=!!boat;
    const armed=s.weapon;
    const display=armed?gearArt(armed,34)+'<span>'+TOOLS[armed][0]+' '+grade(armed)+'</span>':icon('attack')+'Vũ khí';
    if(this.loadout!==display){$('gear').innerHTML=display+'<kbd>V</kbd>';this.loadout=display;}
    $('departure').classList.toggle('coast',!boat&&shore(p.x,p.y)<85);
    $('dock').hidden=!!boat;$('touch').hidden=!!boat;
    $('climate').innerHTML=icon(g.weather!=='Nắng'?'rain':g.night?'moon':'sun')+
      '<b>Ngày '+g.day+'</b>'+clockText(g.hour)+'<span>'+(boat?'Ngoài khơi':zone(p.x,p.y))+'</span>';
    $('task').dataset.do=boat?'panel runs':'panel journal';
    if(boat){
      $('task').innerHTML=`<small>${icon('compass')} ${boat.anchored?'Đã thả neo':boat.route!=null?sitesBelow[boat.route].name:VOYAGES[boat.i][0]}</small><div>Phao ${boat.index}/${g.chart.marks.length} · Thân tàu ${boat.hull}%<br>Gió căng buồm ${Math.floor(boat.stamina)}%</div>`;
      const msg=helm(g);
      if(this.lastPrompt!==msg){$('prompt').innerHTML=msg;this.lastPrompt=msg;}
      return;
    }
    this.step=focusStep(g);
    if(this.pin===this.step.target&&this.pin?.id&&g.closeTo(this.pin))this.pin=null;
    const q=g.goal;
    const subt=g.stat('child')?'Chơi tự do':this.step.label;
    $('task').innerHTML=`<small>${icon('book')} ${g.stat('child')?'Xóm Trăng':(s.chapter+1)+' · '+g.story.name}</small><div>${subt}${q&&q[1]>1&&q[0]!=='catch'&&g.stat(q[0])>0?' · '+g.stat(q[0])+'/'+q[1]:''}</div>`;
    const near=g.nearby(this.pin||this.step.target),f=g.fishing;
    const next=!this.pin&&storyAction(this.step);
    const msg=this.dest?.guide?btn('stop','Dừng lại','close'):this.placing?btn('cancel','Hủy','close')+btn('place','Đặt tự động','build','primary'):
      f||g.work?'':next?btn('interact','<kbd>E</kbd>'+next,'','primary'):near?btn('interact','<kbd>E</kbd>'+g.prompt(near)):this.pin?btn('unpin','Bỏ ghim','close'):'';
    if(this.lastPrompt!==msg){$('prompt').innerHTML=msg;this.lastPrompt=msg;}
    if(f){
      if(!$('fish').childElementCount)$('fish').innerHTML=`<b id="castState"></b><div class="track"><i style="left:${(f.center-f.width)*100}%;width:${f.width*200}%"></i><b id="bob"></b></div>${btn('interact','Kéo cần · E','hand','primary')}`;
      $('castState').textContent=g.float<0?'Chờ cá cắn câu…':'Kéo khi phao vào vạch vàng';
      $('bob').style.left=clamp(g.float*100,0,99)+'%';
    }else $('fish').replaceChildren();
  }
  interaction(g){
    if(this.pin||this.dest?.guide||g.work||g.s.voyage||g.s.explore)return;
    const step=focusStep(g);
    if(storyAction(step))return step.action;
  }
  close(){this.page=null;this.ref=null;$('shade').hidden=true;$('panel').replaceChildren();}
  cost(g,items) {
    return '<div class="tags">'+Object.entries(items).map(([key,n])=>{
      const have=amount(g.s.inv,key);
      return `<button data-do="find ${key}" class="${have<n?'low':'ok'}" title="Tìm ${ITEMS[key][0].toLowerCase()}">${itemArt(key,23)}${ITEMS[key][0]} ${have}/${n}</button>`;
    }).join('')+'</div>';
  }
  hint(g,step){
    const target=step.target,close=target?.id&&g.closeTo(target);
    const verb=storyAction(step)||(step.action.startsWith('pin ')?'Chỉ đường':close?g.prompt(target):
      step.action.startsWith('focus ')?(BUILD[step.action.slice(6)]?'Mở xây dựng':'Mở công thức'):step.action==='berth'?(g.goal?.[0]==='pier'?'Tìm bãi đóng bến':'Ghim bãi cạn'):'Xem ngay');
    const walk=target&&target.kind!=='animal'&&(step.action.startsWith('pin ')||step.action==='berth');
    const button=btn(step.action,verb,close?'hand':'compass',walk?'':'primary');
    const controls=step.waiting?btn('close','Đóng bảng để rau lớn','play','primary'):walk?actions(btn('walk '+(target.id||'berth'),'Đi tới','run','primary'),button):button;
    return `<div class="hint"><div class="eyebrow">Việc tiếp theo</div><h3>${step.label}</h3><p>${step.detail}</p>${controls}</div>`;
  }
  focusRecipe(key){
    const card=$('panel').querySelector('[data-key="'+key+'"]');
    if(!card)return;
    card.classList.add('focusCard');
    card.scrollIntoView({block:'center'});
  }
  suppliesForMai(g){
    if(g.s.chapter>3||g.stat('mai')||island(g.p.x,g.p.y))return '';
    const items=STORY[3].cost;
    return card('<b>'+(g.can(items)?'Đã đủ đồ cho Mai':'Nên mang theo cho Mai')+'</b>'+this.cost(g,items)+
      '<small>Thiếu gì, chạm nguyên liệu để tìm. Trên Hòn Mầm cũng có lá thuốc, bông và dừa.</small>'+
      (!g.stat('spear')?btn('focus spear','Chế lao tre phòng thân','attack'):''));
  }
  departure(g){
    const sea=seaStep(g),away=island(g.p.x,g.p.y);
    const prologue=g.s.chapter<2?'Chiếc tàu đã vỡ. Muốn tìm mẹ, An cần nhờ bác Bảy đóng một chiếc thuyền khác.':
      'Bác Bảy sẽ đưa An sang Hòn Mầm. Khi tự lái, bạn có thể thả neo và lặn ở bất kỳ đâu.';
    const ready=g.stat('boat');
    return heading(away?'Đường về xóm':ready?'Thuyền đã sẵn sàng':'Đóng thuyền cùng bác Bảy',art('kit',14,65),
      ready?'Hòn Mầm · Hòn Mắt mở ở chương 10':'Mở biển ở chương 3 · Đang ở chương '+(g.s.chapter+1))+
      (ready?'':'<p>'+prologue+'</p>')+this.hint(g,sea)+
      (shore(g.p.x,g.p.y)<=140&&sea.action!=='dive 0'?btn('dive 0','Lặn từ bờ · Bãi Vỏ Ốc','drop'):
        !away&&shore(g.p.x,g.p.y)>140&&sea.action!=='berth'?btn('walk berth','Đi ra bãi cạn để lặn','drop'):'')+
      (ready&&g.closeTo(g.building('pier'))?waterButtons(g):'')+
      (ready?this.suppliesForMai(g)+'<p class="sub">Khi qua đảo, tìm thuyền ở bờ tây để về nhà. Có thể mở lại Ra khơi từ bất kỳ đâu trên bờ.</p>':
      '<div class="route">'+departureSteps.map(([key,name,n=1],i)=>{
        const done=g.stat(key)>=n;
        return `<div class="line ${done?'ok':''}">${done?icon('check'):'<b>'+(i+1)+'</b>'}${name}</div>`;
      }).join('')+'</div>'+card('<b>Chuyến đi đầu tiên</b>'+this.cost(g,STORY[2].cost)+'<small>May buồm trong Chế tạo → Vật liệu. Đem buồm, đồ nướng và nước đến bến. Chọn Lắp buồm và chất lương.</small>'))+
      btn('panel journal','Mở nhật ký','book');
  }
  weapons(g){
    return '<p>Chế một lần để sử dụng lâu dài. Bấm F trong tầm đánh hoặc chạm vào thú. Không thể săn bằng tay không.</p><div class="grid">'+
      Object.keys(WEAPONS).map(k=>this.gearCard(g,k)).join('')+'</div>';
  }
  gearCard(g,key){
    const [name,,cost,info,req]=TOOLS[key],w=WEAPONS[key],done=g.stat(key),active=key===g.s.weapon;
    const need=g.requires(req);
    const equip=active?'<b class="ok">Đang cầm</b>':btn('equip '+key,'Trang bị','attack');
    const upgrade=({axe:'bronze',pick:'drill',rod:'hook'})[key];
    return '<div data-key="'+key+'" class="card '+(active?'done':'')+'">'+
      heading(name,gearArt(key,55),grade(key)+(w?' '+w.use:''))+stats(key)+'<p>'+info+'</p>'+
      (done?w?equip:'<span class="ok">'+(upgrade&&g.stat(upgrade)?'Đã nâng cấp':'Tự dùng khi làm việc')+'</span>':
        this.cost(g,cost)+btn(need?'focus '+req:'craft '+key+' 1',need||'Chế tạo',need?'build':'craft',!need&&g.can(cost)?'primary':''))+'</div>';
  }
  crafting(g,tab){
    const nav=tabs('craft',tab,['Dụng cụ','Vật liệu','Nấu ăn','Vũ khí']);
    if(tab===3)return nav+this.weapons(g);
    const info='<small>Chạm vào nguyên liệu còn thiếu để tìm nguồn. Thời gian dừng khi mở bảng.</small>';
    if(!tab)return nav+info+'<div class="grid">'+Object.keys(TOOLS).filter(k=>!WEAPONS[k]).map(k=>this.gearCard(g,k)).join('')+'</div>';
    const step=focusStep(g);
    return nav+info+'<div class="grid">'+Object.entries(RECIPES).filter(([,r])=>['fire','kitchen'].includes(r[4])===(tab===2)).map(([key,r])=>{
      const need=g.requires(r[4]),cost=r[3],title=r[2]>1?r[0]+' ×'+r[2]:r[0];
      if(step.action==='focus '+key&&step.batch>1){
        const batch=step.batch,why=step.purpose?' cho '+step.purpose:'';
        return '<div data-key="'+key+'" class="card">'+heading(step.label,itemArt(r[1],48))+
          '<p>Tổng nguyên liệu'+why+'</p>'+this.cost(g,step.total)+
          actions(btn('craft '+key+' '+batch,'Làm đủ ×'+batch,'craft','primary'),btn('craft '+key+' 1','Làm 1'))+'</div>';
      }
      return '<div data-key="'+key+'" class="card">'+heading(title,itemArt(r[1],48))+'<p>Đang có '+amount(g.s.inv,r[1])+' '+ITEMS[r[1]][0].toLowerCase()+'</p>'+
        this.cost(g,cost)+actions(btn(need?'focus '+r[4]:'craft '+key+' 1',need||'Chế tạo',need?'build':'craft',need||!g.can(cost)?'':'primary'),
        !need?btn('craft '+key+' 5','×5','','',!g.can(cost,5)):'')+'</div>';
    }).join('')+'</div>';
  }
  building(g){
    return tabs('build',this.tab,['Công trình','Trang trí'])+'<div class="grid">'+Object.entries(BUILD).filter(([key])=>key.startsWith('decor')===!!this.tab).map(([key,[name,frame,,cost,info,requires]])=>{
      const need=g.requires(requires),have=g.stat(key),done=have&&!NO_LIMIT.includes(key);
      return '<div data-key="'+key+'" class="card">'+heading(name,art(this.tab?'s':'v',frame,67),have?'Đã xây '+have:'')+'<p>'+info+'</p>'+
        (done?btn('pin '+g.building(key).id,'Tìm trên đảo','compass'):
        this.cost(g,cost)+btn('build '+key,need||'Chọn vị trí',need?'':'build',need||!g.can(cost)?'':'primary',!!need))+'</div>';
    }).join('')+'</div>';
  }
  inventory(g) {
    const list=Object.entries(ITEMS).filter(([k])=>g.s.inv[k]>0).sort((a,b)=>(b[1].length>2)-(a[1].length>2));
    return '<div class="grid">'+list.map(([key,item])=>
      card(heading(item[0]+' ×'+g.s.inv[key],itemArt(key,44),desc(item))+(item.length>2?btn('eat '+key,'Dùng một phần'):''))
    ).join('')+'</div><h3>Trang bị đã chế</h3><div class="tags">'+
      (Object.keys(g.s.tools).map(k=>'<span>'+gearArt(k,26)+TOOLS[k][0]+grade(k)+'</span>').join('')||'Chưa có dụng cụ')+'</div>'+actions(btn('panel craft','Chế tạo','craft'),btn('panel weapons','Đổi vũ khí','attack'));
  }
  journal(g,tab){
    const s=g.s,ch=g.story;
    const entry=ch.reply&&g.stat(ch.receiver)?{voice:'An',text:ch.reply.journal}:ch;
    const change=tabs('journal',tab,['Hành trình','Xóm chài','Thư ('+s.notes.length+'/12)','Đã qua','Khôi phục']);
    if(tab===4)return change+'<h3>Chung tay dựng đảo · '+Object.keys(s.projects).length+' / 15</h3><p>Mỗi chương trong 15 chương đầu mở thêm một công trình có cờ đỏ. Mang vật liệu đến tận nơi để mở mẫu trang trí và thu sản vật mỗi 6 phút.</p>'+
      WORKS.slice(0,s.chapter+1).map(([name,,,frame,who,story,cost,goods],i)=>card(
        heading(name,art('s',frame,54),who+' · '+ITEMS[goods][0])+'<p>'+story+'</p>'+
        (builtHere(g,i)?'<b class="ok">Đã khôi phục</b>':this.cost(g,cost))+btn('pin work'+i,'Chỉ đường','compass'))).join('');
    if(tab===1)return change+'<h3>Việc của xóm · '+s.orders.length+' / 8</h3><small>Gặp từng người để giao hàng và phân công việc. Hàng được gom vào kho chung mỗi 90 giây chơi.</small>'+
      CONTRACTS.map(([name,id,cost,reward],i)=>card(heading(name,art('l',id==='bay'?6:7,43),destinations[id])+
        (s.orders.includes(i)?'<b class="ok">Đã giao</b>':this.cost(g,cost)+'<small>Nhận '+describe(reward)+'</small>'+btn('pin '+id,'Chỉ đường','compass','',!g.stat(id))))).join('');
    if(tab===2)return change+'<p>Các lá thư cất trong rương gỗ trên ba đảo. Tìm rương có dấu sáng nhỏ trên nắp.</p>'+
      [...s.notes].sort((a,b)=>a-b).map(i=>card('<b>Lá thư '+(i+1)+'</b>'+NOTES[i])).join('');
    if(tab===3)return change+(STORY.slice(0,s.chapter+Number(s.done)).map((c,i)=>card('<strong>'+(i+1)+'. '+c.name+'</strong><p>'+c.text+'</p>'+c.end)).join('')||'Chưa có chương đã hoàn thành.');
    return change+'<div class="eyebrow">Chương '+(s.chapter+1)+' / '+STORY.length+'</div><h2>'+ch.name+'</h2>'+this.hint(g,focusStep(g))+intro(entry,g)+
      '<div>'+tasks(g)+'</div>'+(ch.cost&&!g.stat(ch.flag||ch.receiver)?card('<b>Giao tại '+destinations[ch.receiver]+'</b>'+this.cost(g,ch.cost)):'')+
      (s.done?card(ch.end+(g.stat('child')?btn('panel finale','Xem lại ngày đón con','heart'):s.chapter===2?btn('panel departure','Ra khơi tìm Mai','compass','primary'):'<strong>Đến nhà để ngủ, hoặc chờ bình minh.</strong>')):'')+actions(btn('panel map','Xem hải đồ','map'),btn('panel craft','Chế tạo','craft'));
  }
  site(g,o) {
    let html='',s=g.s;
    const type=o.type||o.id,key=g.puzzle(o),step=focusStep(g);
    const highlight=action=>action===(step.pierAction||step.action)?'primary':'';
    if(atEvent(g,g.goal?.[0])&&step.action==='panel family')
      html+=btn('panel family',homeEvents[g.goal[0]].title,'heart','primary');
    if(type==='hill'&&g.stat('spear'))html+=btn('dive 4',g.stat('panther')?'Đấu lại với Báo Gai':'Đối đầu Báo Gai','attack',highlight('dive 4'));
    if(o.damage)return '<p>Bão làm hỏng công trình. Sửa lại để tiếp tục sử dụng.</p>'+this.cost(g,{wood:4,stone:3,rope:1})+btn('repair','Sửa chữa','craft','primary');
    if(key&&!g.stat(key)){
      const [name,question,code]=PUZZLES[key];
      const help={
        wind:'Đọc từng hướng theo thứ tự yêu cầu. Chữ số đầu tiên là số lần gió tây thổi.',
        tune:'Đếm cả khoảng nghỉ. Chữ số ở giữa là số nhịp im lặng.',
        gate:'Bắt đầu với bánh răng lớn nhất rồi đọc ngược cả dãy.',
        coil:'Cộng 2 thêm hai lần. Số thứ hai có hai chữ số, hãy viết cả hai.'
      };
      html+=card('<h3>'+name+'</h3><p>'+question+'</p>'+actions('<input aria-label="Nhập mã" inputmode="numeric" id="code" class="grow" maxlength="6" autocomplete="off" placeholder="Mã '+code.length+' chữ số">',btn('solve','Thử mã','','primary'))+
        '<small id="codeHint" role="status" hidden>'+help[key]+'</small>');
    }
    if(g.receiver(o)){
      const load=type==='pier'&&s.chapter===2;
      if(load&&g.goal?.[0]!=='boat'&&g.goal?.[0]!=='catch')html+=this.hint(g,focusStep(g));
      else if(load&&g.goal?.[0]==='catch')html+='<p>Đã câu '+g.stat('catch')+'/5 mẻ. Khi phao vào vạch vàng, chạm Kéo cần hoặc nhấn E. Sau đó nướng cá và may buồm.</p>';
      else {
        const pending=!g.canDeliverNow();
        const ready=!pending&&g.can(g.story.cost);
        const explanation=pending?'Làm trước · '+g.goal[2]:!ready?'Chạm nguyên liệu màu đỏ để tìm phần còn thiếu.':'';
        html+=card('<strong>'+g.story.name+'</strong>'+this.cost(g,g.story.cost)+
          (explanation?'<small>'+explanation+'</small>':'')+
          btn('deliver',load?'Lắp buồm và chất lương':'Giao vật phẩm','bag',ready?'primary':'',!ready));
      }
    }
    if(type==='light'&&g.stat('fuel')&&!s.ending)
      html+=card('<h3>Thắp sáng hải đăng</h3><p>An muốn làm gì khi đoàn thuyền cập bến? Sau chuyến này, trở về nhà ngủ để gặp lại mẹ và bắt đầu chương 16.</p>'+
        btn('end stay','Ở lại giữ đèn','sun','primary')+btn('end sail','Cùng mẹ đi vẽ hải đồ','map'));
    if(type==='home'){
      const level=s.level;
      html+=card('<p>Ngủ đến 06 giờ sáng, hồi máu và thể lực. Khi ngủ An vẫn đói và khát.</p>'+
        btn('sleep','Ngủ đến sáng','moon',s.done?'primary':'',!s.done&&!g.night)+(!s.done&&!g.night?'<small>Có thể ngủ từ 19 giờ hoặc sau khi xong chương.</small>':''));
      if(level<2)html+=card(heading(HOUSES[level+1],art('v',level+1,75),'Tăng hồi phục sau giấc ngủ.')+this.cost(g,UPGRADES[level])+btn('upgrade','Nâng cấp nhà','build',g.goal?.[0]==='level'&&g.can(UPGRADES[level])?'primary':''));
    }
    if(type.startsWith('work')){
      const i=o.index,[,,,frame,who,story,cost,goods]=WORKS[i];
      html+=heading(o.name,art('s',frame,65),who)+'<p>'+story+'</p>';
      const left=Math.ceil(s.projects[i]-s.time);
      return html+(builtHere(g,i)?btn('work',left>0?'Còn '+left+' giây':'Nhận '+ITEMS[goods][0],'bag','primary',left>0):
        this.cost(g,cost)+btn('work','Khôi phục','build','primary'));
    }
    if(type==='pier'){
      if(!g.stat('boat')&&s.chapter!==2)html+=btn('panel departure','Cần làm gì để ra biển?','compass');
      const cast=btn('cast','Thả câu','hand',highlight('cast'));
      if(step.pierAction==='cast')html+=cast;
      if(g.stat('boat')){
        const route='expedition '+diveSpot(g);
        const dive=btn(route,'Lái tới '+sitesBelow[diveSpot(g)].name,'drop',highlight(route));
        if(step.action===route)html+='<small>'+step.detail+'</small>'+dive;
        html+='<b>Đi cùng bác Bảy</b><small>'+(s.chapter===2?'Đến Hòn Mầm qua đêm để mở chương 4 và gặp Mai.':'Chọn đảo để đi thẳng đến bờ bên kia.')+'</small>';
        html+=actions(btn('sail 1','Đến Hòn Mầm','compass',highlight('sail 1')),
          btn('sail 2',s.chapter<9?'Hòn Mắt · Chương 10':'Đến Hòn Mắt','compass',highlight('sail 2'),s.chapter<9));
        html+=this.suppliesForMai(g)+'<h3>Tự lái và lặn</h3>'+btn('panel runs','Hải trình phụ · Tự lái thuyền','compass');
        if(step.action!==route)html+=dive;
      }
      html+=(step.pierAction==='cast'?'':cast)+'<h3>Đổi hàng ở bến</h3>'+DEALS.map(([cost,reward],i)=>card(this.cost(g,cost)+btn('trade '+i,'Đổi lấy '+describe(reward)))).join('');
    }
    if(type.startsWith('boat'))html+=btn('sail 0','Về Đảo Trăng','compass','primary');
    if(type==='plot'){
      const wait=o.crop>s.time;
      html+=wait?card('<p>Rau sẽ lớn sau '+Math.ceil(o.crop-s.time)+' giây chơi. Thời gian dừng khi mở bảng.</p>'+
        btn('close','Đóng bảng để rau lớn','play','primary')):
        card('<p>Gieo và tưới từng luống. Mưa cũng có thể tưới giúp. Cây lớn sau 69 giây.</p>'+
          (!o.crop?this.cost(g,{seed:1}):o.crop==='dry'?this.cost(g,{water:1}):'')+
          btn('garden',!o.crop?'Gieo hạt':o.crop==='dry'?'Tưới nước':'Thu hoạch','hand','primary'));
    }
    if(type==='tank')html+=btn('pour','Lấy nước · '+Math.floor(o.water)+' / 8','drop','primary',o.water<1);
    if(type==='store'||JOBS[type]&&g.stat(type))html+=card('<b>Kho chung</b><p>'+(describe(s.stock)||'Mỗi 90 giây làm việc dân làng sẽ gửi hàng.')+'</p>'+btn('collect','Nhận tất cả','bag'));
    if(JOBS[type]&&g.stat(type)) {
      html+='<h3>Phân công</h3>'+actions(...JOBS[type].map(([task],i)=>btn('job '+i,task,'',s.jobs[type]===i?'current':'')));
      for(const [i,[name,npc,cost,reward]] of CONTRACTS.entries()){
        if(npc===type&&!s.orders.includes(i))html+=card('<b>'+name+'</b>'+this.cost(g,cost)+'<small>Nhận '+describe(reward)+'</small>'+btn('contract '+i,'Giao hàng'));
      }
    }
    if(o.kind==='building'){
      if(['fire','kitchen','bench','kiln'].includes(type))html+=btn('panel craft '+(['fire','kitchen'].includes(type)?2:1),'Mở công thức','craft','primary');
      html+='<p class="sub">'+BUILD[type][4]+'</p>'+btn('move','Chuyển vị trí','build');
    }
    const dialogue={
      mine:'Vệt đồng óng trên đá quanh đây. Đào các vỉa bằng cuốc chim để lấy quặng.',
      hill:'Gió luồn qua những cánh cửa chớp. Nhật ký trực trạm được cất trong chiếc hộp có khóa số.',
      bay:'Bác Bảy đang vá một tấm lưới rách. Mang nước và trái cây đến trong chương Người vá lưới.',
      mai:'Mai đang kiểm tra hạt giống trong chum. Hãy chuẩn bị thuốc và vải cho cô ấy.',
      light:s.ending?'Ánh đèn quét qua vịnh. Tàu Phù Sa đã vào bến.':'Trên đỉnh tháp, trục đèn kẹt cứng trong lớp muối biển.',
      wreck:'Những tấm ván đã bị nước đánh vỡ. Hải đồ trong túi vẫn còn nguyên vẹn.',
    };
    return html||'<p>'+(dialogue[type]||'Đã khám phá địa điểm này.')+'</p>'+btn('panel journal','Xem nhật ký','book');
  }
  show(g,id,tab=0,ref=null,refresh=false){
    const scroll=refresh?$('panel').querySelector('.content')?.scrollTop:0;
    this.page=id;this.tab=+tab;this.ref=ref;this.dest=null;this.hover=null;
    let [title,k]=titles[id],html='';
    switch(id){
      case 'opening':html=opening();break;
      case 'depthHelp':html=depthHelp(g);break;
      case 'family':title=homeEvents[g.goal?.[0]]?.title||title;html=lifePanel(g,this);break;
      case 'finale':html=lastPage(g);break;
      case 'discovery':{
        const i=Number(ref),area=sitesBelow[i];
        title=area.name;
        html=intro({voice:area.voice,text:area.story},g)+
          (i===4?btn('close','Trở lại đường mòn','compass','primary'):
          '<strong>Đã lấy '+area.marker.toLowerCase()+'.</strong><p>Chọn đường về rồi chạm nút Lên khi ở gần. Bạn cũng có thể bơi tiếp và tìm rương chìm.</p>'+
          btn('wild exit',g.s.voyage?'Bơi về thuyền':'Bơi về bờ','back','primary')+btn('close','Khám phá thêm','compass'));
        break;
      }
      case 'thanks':{
        title=g.story.reply.title;
        html=intro(g.story.reply)+
          this.hint(g,focusStep(g))+btn('close','Tiếp tục khám phá','compass');
        break;
      }
      case 'weapons':html=this.weapons(g);break;
      case 'departure':html=this.departure(g);break;
      case 'land':{
        const {i,prize,time}=this.result;
        html=heading(VOYAGES[i][0],art('s',0,85),time+' giây · Kỷ lục '+g.s.runs[i]+' giây')+
          card('<strong>Đã mang về</strong>'+describe(prize))+btn('close','Trở về làng','build','primary');break;
      }
      case 'runs':{
        const b=g.s.voyage;
        html='<p>Dùng WASD, chạm hướng muốn đi hoặc kéo nửa trái màn hình. Giữ Shift hoặc kéo xa để tăng tốc. Đi qua vòng phao vàng theo mũi tên. Đá ngầm gây 20 sát thương, vớt thùng sẽ vá 25 điểm và cho sợi khi về đích.</p>';
        if(b)html+='<p>Thả neo ở bất kỳ đâu, nhảy xuống nước và lặn tìm dấu vàng. Bơi về thuyền rồi nhổ neo để tiếp tục đi qua các phao.</p>'+card('<strong>'+VOYAGES[b.i][0]+'</strong>'+VOYAGES[b.i][2])+btn('close','Tiếp tục lái','compass','primary')+btn('abandon','Bỏ chuyến này và về bến','back');
        else html+=waterButtons(g)+'<h3>Đã hoàn thành '+Object.keys(g.s.runs).length+' / 12 hải trình</h3><small>Mỗi chương từ chương 3 mở một chuyến. Chơi lại nhận 8 gỗ và 4 cá.</small>'+
          VOYAGES.slice(0,g.s.chapter-1).map(([name,who,story,prize],i)=>card(heading(name,art('s',0,48),who+' · '+(g.s.runs[i]?'Kỷ lục '+g.s.runs[i]+' giây':describe(prize)))+'<p>'+story+'</p>'+btn('launch '+i,'Ra khơi','compass','primary'))).join('');
        break;
      }
      case 'help':html='<p><b>Khám phá đáy biển</b> · Chạm nước sát bờ để lặn hoặc ra khơi, nhấn E để thả neo rồi E lần nữa để nhảy. Bơi bằng WASD hay chạm đích. E lấy đồ, F tấn công, Space né, R nổi lên và Q về thuyền. Nhấn E lên thuyền, N nhổ neo.</p>'+help+btn('close','Đã hiểu','check','primary');break;
      case 'menu':
        html='<small>Ngày '+g.day+' · '+Math.floor(g.s.played/60)+' phút đã chơi · '+g.s.buildings.length+' công trình</small>'+btn('close','Tiếp tục','play','primary')+actions(btn('save','Lưu ngay','save'),btn('export','Xuất bản lưu'),btn('import','Mở tệp lưu'))+
          actions(btn('panel help','Cách chơi','help'),btn('audio','Âm thanh','audio'))+
          '<div class="row">Góc nhìn '+btn('zoom -1','Thu nhỏ')+btn('zoom 1','Phóng to')+'</div>'+
          '<small>Tự lưu mỗi 15 giây trên thiết bị này. Xuất tệp để giữ bản sao hoặc chơi trên máy khác.</small>'+btn('title','Lưu và về màn hình đầu','back');break;
      case 'new':case 'confirm':
        html='<p>Tiếp tục sẽ thay ván đang lưu trên trình duyệt này. Bạn có thể xuất tệp trước để giữ ván cũ.</p>'+btn('export','Xuất ván hiện tại','save')+actions(btn('close','Hủy'),btn(id==='new'?'start':'replace','Tiếp tục','','primary'));break;
      case 'rescue':
        html='<p>'+rescueMessage(ref,g.s.weapon)+'</p><small>An đã về trại. Dụng cụ và vật liệu vẫn còn. Nghỉ gần lửa để hồi máu.</small>'+
          actions(btn('close','Đứng dậy','heart','primary'),btn('panel journal','Xem việc đang làm','book'));
        break;
      case 'story':{
        const ch=g.story,done=g.s.done;
        title=ch.name;
        html='<div class="eyebrow">Chương '+(g.s.chapter+1)+' · '+(done?'Hoàn thành':'Ngày '+g.day)+'</div>'+
          (done?'<p class="story">'+ch.end+'</p>'+(g.s.chapter===14?card(ending(g)+' Về mái nhà trên Đảo Trăng rồi ngủ để tiếp tục chương 16.'):g.s.chapter===2?'<small>Chọn Đến Hòn Mầm ở bến. Chuyến đi qua đêm mở chương 4.</small>':'<small>Bạn có thể về nhà ngủ để sang chương sau hoặc tiếp tục làm việc tới sáng.</small>'):
          intro(ch,g)+'<strong>'+focusStep(g).label+'</strong>'+(g.s.chapter===0?'<small>Chạm mục tiêu bên trái hoặc nhấn J. Chọn Đi tới. Khi An dừng, chạm nút Xác tàu hoặc nhấn E. Nút Ra khơi chỉ đường đóng thuyền.</small>':''))+
          (done&&g.s.chapter===2?btn('panel departure','Ra khơi tìm Mai','compass','primary'):'')+btn('close',done?'Trở lại đảo':'Lên đường','compass',done&&g.s.chapter===2?'':'primary');
        break;
      }
      case 'note':html='<div class="eyebrow">Lá thư thứ '+(+tab+1)+'</div><p class="story">'+NOTES[tab]+'</p>'+btn('close','Cất vào nhật ký','book','primary');break;
      case 'craft':html=this.crafting(g,+tab);break;
      case 'build':html=this.building(g);break;
      case 'bag':html=this.inventory(g);break;
      case 'journal':html=this.journal(g,+tab);break;
      case 'site':{
        const o=g.byId(ref);title=o.name;html=this.site(g,o);break;
      }
      case 'map':html='<canvas width="960" height="740" id="chart"></canvas><small>Chấm đỏ là An. Màu vàng chỉ mục tiêu, chấm cam là điểm khôi phục. Chạm bản đồ để ghim đường đi. Cần thuyền để đi giữa các đảo.</small>'+
        actions(btn('pin spring','Suối','drop'),g.stat('home')?btn('pin '+g.building('home').id,'Nhà','build'):'',btn('unpin','Theo nhiệm vụ','compass'));break;
    }
    if(id==='story'&&g.stat('child')){title=titles.finale[0];html=lastPage(g);}
    html=lineFor(g,html);
    if($('shade').hidden)$('message').hidden=true;
    $('shade').hidden=false;
    $('panel').className=['menu','story','site','thanks','departure','opening','discovery','family','finale','depthHelp','note','new','confirm','rescue'].includes(id)?'compact':'';
    $('panel').innerHTML=`<header>${icon(k)}<h2>${title}</h2>${circle('close','Đóng','close')}</header><div class="content">${html}</div>`;
    this.paintStory(g);
    if(scroll)$('panel').querySelector('.content').scrollTop=scroll;
  }
  paintStory(g){
    if(!this.art)return;
    for(const pic of $('panel').querySelectorAll('canvas[data-art]'))
      vignette(pic,this.art,g?.s.avatar==='man',pic.dataset.art);
    for(const pic of $('panel').querySelectorAll('canvas[data-actor]'))
      portrait(pic,this.art,pic.dataset.actor==='man');
  }
  drawMap(g,renderer){
    const c=$('chart').getContext('2d');
    c.drawImage(renderer.terrain.canvas,0,0,960,740);
    const target=this.pin||focusStep(g).target;
    function point({x,y},name,color='#fffbde',below=false){
      x/=6;y/=6;ellipse(c,x,y,8,8,'#0d373c');ellipse(c,x,y,5,5,color);
      if(!name)return;
      c.font='700 20px Dao';c.textAlign='center';c.lineWidth=5;c.lineJoin='round';
      c.fillStyle=color;c.strokeStyle='#153e41';const v=below?y+30:y-13;
      c.strokeText(name,x,v);c.fillText(name,x,v);
    }
    for(const b of g.s.buildings)point(b,b.type==='home'||b.type==='pier'?b.name:'',b.damage?'#ff6951':'#fffac3');
    for(const o of g.world.sites)if(g.visible(o)&&!o.id.startsWith('note')&&!o.id.startsWith('work')&&o.id!=='wreck'&&(!JOBS[o.id]||!g.stat(o.id)))point(o,o.name);
    for(const o of g.world.sites)if(o.id.startsWith('work')&&g.visible(o))point(o,'',builtHere(g,o.index)?'#a2ff99':'#f5854a');
    for(const [x,y,,,name] of ISLANDS)point({x,y:y+145},name,'#ffeaa6');
    const below=!!target&&target.y<=g.p.y;
    // Give the selected destination its actual name, once. Paint both dots
    // above the text so a nearby label cannot hide either position.
    if(target)point(target,target.name||'Ghim',this.pin?'#ffc362':'#ffdd60',!below);
    point(g.p,'An','#ff6d53',below);
    if(target)point(target,'',this.pin?'#ffc362':'#ffdd60');
    point(g.p,'','#ff6d53');
  }
  mapClick(ev) {
    const box=$('chart').getBoundingClientRect(),r=Math.min(box.width/SIZE[0],box.height/SIZE[1]);
    this.pin={x:(ev.clientX-box.left-box.width/2)/r+SIZE[0]/2,y:(ev.clientY-box.top-box.height/2)/r+SIZE[1]/2};
  }
}
