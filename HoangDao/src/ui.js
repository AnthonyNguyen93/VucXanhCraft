import { ITEMS, BUILD, NO_LIMIT, TOOLS, RECIPES, NOTES, PUZZLES, DEALS, JOBS, CONTRACTS, STORY, UPGRADES, HOUSES } from './data.js';
import { SIZE, ISLANDS, clamp, zone } from './world.js';
import { amount, describe } from './game.js';
import { btn, circle, icon, art } from './icons.js';
import { ellipse } from './terrain.js';

import { WORKS, builtHere } from './projects.js';
import { VOYAGES } from './sea.js';

export const $=id=>document.getElementById(id);
const titles={
  runs:['Hải trình','compass'],land:['Cập bến','compass'],
  bag:['Túi đồ','bag'],craft:['Chế tạo','craft'],build:['Xây dựng','build'],map:['Hải đồ','map'],
  journal:['Nhật ký','book'],menu:['Tạm dừng','menu'],help:['Cách chơi','help'],
  new:['Hành trình mới','compass'],story:['Nhật ký của An','book'],note:['Thư của mẹ','scroll'],
  rescue:['Dạt về bờ','heart'],site:['Trại','build'],confirm:['Thay bản lưu','save'],
};
const destinations={bay:'Bác Bảy',mai:'Mai',pier:'Bến thuyền',light:'Hải đăng',mill:'Cối xay gió',store:'Kho tiếp tế',tower:'Chòi canh'};
const tasks=(g)=>g.story.goals.map(([key,n,text])=>`<div class="line ${g.stat(key)>=n?'ok':''}">${icon(g.stat(key)>=n?'check':'compass')}<div class="grow">${text}</div><b>${Math.min(n,g.stat(key))} / ${n}</b></div>`).join('');
const itemArt=(key,n=34)=>art('i',ITEMS[key][1],n);
const card=(inside)=>'<div class="card">'+inside+'</div>';
const actions=(...buttons)=>'<div class="row">'+buttons.join('')+'</div>';
const tabs=(id,active,labels)=>'<div class="tabs">'+labels.map((name,i)=>btn('panel '+id+' '+i,name,'',+active===i?'current':'')).join('')+'</div>';
const desc=(item)=>[item[2]?'+'+item[2]+' no':'',item[3]?'+'+item[3]+' nước':'',item[4]?'+'+item[4]+' máu':''].filter(Boolean).join(' · ');
const heading=(title,pic,below='')=>`<div class="heading">${pic}<div class="grow"><h3>${title}</h3>${below?'<small>'+below+'</small>':''}</div></div>`;
const intro=(ch)=>`<p class="story">${art('l',ch.voice==='Mai'?7:ch.voice==='Bảy'?6:ch.voice==='Mẹ'?5:4,88)}<b>${ch.voice}</b><br>${ch.text}</p>`;
const ending=(g)=>g.s.ending==='stay'?'An nhận chìa khóa tháp. Từ nay, mỗi đêm có hai người thay nhau giữ đèn. Bảy lo luồng cá, Mai dạy bọn trẻ ươm hạt trên mái.':
  'An đưa mẹ lên Phù Sa đi đo lại những luồng tàu thất lạc. Mỗi lần cập bến, hai mẹ con lại trao cho Mai một tấm hải đồ mới.';
const clockText=h=>[Math.floor(h),Math.floor(h%1*60)].map(v=>('0'+v).slice(-2)).join(':');
const help=`<div class="stack">
  <div class="line">${icon('compass')}<p><b>Di chuyển</b><br>WASD, phím mũi tên hoặc chạm đất. Giữ Shift để chạy. Trên điện thoại, kéo nửa trái màn hình để đi.</p></div>
  <div class="line">${icon('hand')}<p><b>Nhặt và sử dụng</b><br>Đến gần, nhấn E hoặc chạm thẳng vào vật. Đứng yên đến khi thanh thu hoạch đầy. Chạm nguyên liệu trong công thức để tìm nhanh. Nhặt cành khô, đá cuội và bông trắng để làm rìu.</p></div>
  <div class="line">${icon('build')}<p><b>Dựng làng</b><br>Nhấn C để chế đồ, B để xây rồi chọn đất trống gần An. Mở công trình để di chuyển miễn phí. Bàn mộc và bếp mở công thức trong C ở mọi nơi.</p></div>
  <div class="line">${icon('heart')}<p><b>Sống sót</b><br>1 ăn, 2 uống, 3 hồi máu. Cũng có thể chạm thanh chỉ số. Hái quả, chặt dừa, lấy nước ở suối. Cạn thức ăn hay nước sẽ mất máu. Lửa và nhà giúp hồi phục.</p></div>
  <div class="line">${icon('attack')}<p><b>Đi săn</b><br>F tấn công con gần nhất. Dùng Space để né đường lao màu đỏ. Khi kiệt sức, An trở về trại, mất tối đa một phần mỗi loại dừa, nước, quả và đồ nướng nếu chưa có kho.</p></div>
  <div class="line">${icon('map')}<p><b>Đi biển</b><br>Thả câu ở biểu tượng cá hoặc bến. Nhấn E khi phao chạy vào vùng vàng. Lắp buồm ở bến trong chương 3. Quay về từ thuyền ở bờ tây hai hòn đảo.</p></div>
  <div class="line">${icon('book')}<p><b>Hành trình</b><br>J mở nhật ký. M mở bản đồ. Dấu thoi vàng chỉ đích. Gieo hạt và tưới từng luống, chờ 69 giây. Gặp dân làng để nhận hàng. Mở Khôi phục trong nhật ký để xây các điểm cắm cờ. Đến bến để tự lái thuyền làm hải trình. Một ngày dài 8 phút. Xong chương có thể ngủ ở nhà để sang ngày mới.</p></div>
  <div class="line">${icon('save')}<p><b>Lưu và tạm dừng</b><br>Esc đóng bảng hoặc tạm dừng. Game tự lưu trên trình duyệt. Xuất tệp từ menu trước khi đổi máy hoặc mở bằng đường dẫn khác.</p></div>
</div>`;

export class UI {
  constructor(){
    this.page=null;this.tab=0;this.lastToast=0;
    this.cursor={x:0,y:0};this.pin=null;this.dest=null;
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
      $('v-'+k).parentNode.parentNode.title=({hp:'Máu',water:'Nước',food:'Độ no',energy:'Thể lực'})[k]+' · '+n+'%';
    }
    const boat=s.voyage;
    $('dock').hidden=!!boat;$('touch').hidden=!!boat;
    $('climate').innerHTML=icon(g.weather!=='Nắng'?'rain':g.night?'moon':'sun')+
      '<b>Ngày '+g.day+'</b>'+clockText(g.hour)+'<span>'+(boat?'Ngoài khơi':zone(p.x,p.y))+'</span>';
    $('task').dataset.do=boat?'panel runs':'panel journal';
    if(boat){
      $('task').innerHTML=`<small>${icon('compass')} ${VOYAGES[boat.i][0]}</small><div>Phao ${boat.index}/${g.chart.marks.length} · Thân tàu ${boat.hull}%<br>Gió căng buồm ${Math.floor(boat.stamina)}%</div>`;
      const msg=btn('panel runs','Hướng dẫn · Về bến','compass');
      if(this.lastPrompt!==msg){$('prompt').innerHTML=msg;this.lastPrompt=msg;}
      return;
    }
    const q=g.goal;
    const subt=s.ending?'Chơi tự do':s.done?'Về nhà ngủ đến bình minh':q?.[2]||g.story.name;
    $('task').innerHTML=`<small>${icon('book')} ${s.ending?'Xóm Trăng':g.story.name}</small><div>${subt}${q&&q[1]>1?' · '+g.stat(q[0])+'/'+q[1]:''}</div>`;
    const near=g.nearby(),f=g.fishing;
    const msg=this.placing?btn('cancel','Hủy','close')+btn('place','Đặt tự động','build','primary'):
      f||g.work?'':near?btn('interact','<kbd>E</kbd>'+g.prompt(near)):this.pin?btn('unpin','Bỏ ghim','close'):'';
    if(this.lastPrompt!==msg){$('prompt').innerHTML=msg;this.lastPrompt=msg;}
    if(f){
      if(!$('fish').childElementCount)$('fish').innerHTML=`<b id="castState"></b><div class="track"><i style="left:${(f.center-f.width)*100}%;width:${f.width*200}%"></i><b id="bob"></b></div>${btn('interact','Kéo cần · E','hand','primary')}`;
      $('castState').textContent=g.float<0?'Chờ cá cắn câu…':'Kéo khi phao vào vạch vàng';
      $('bob').style.left=clamp(g.float*100,0,99)+'%';
    }else $('fish').replaceChildren();
  }
  close(){this.page=null;this.ref=null;$('shade').hidden=true;$('panel').replaceChildren();}
  cost(g,items) {
    return '<div class="tags">'+Object.entries(items).map(([key,n])=>{
      const have=amount(g.s.inv,key);
      return `<button data-do="find ${key}" class="${have<n?'low':'ok'}" title="Tìm ${ITEMS[key][0].toLowerCase()}">${itemArt(key,23)}${ITEMS[key][0]} ${have}/${n}</button>`;
    }).join('')+'</div>';
  }
  crafting(g,tab){
    const list=tab?Object.entries(RECIPES).filter(([,r])=>['fire','kitchen'].includes(r[4])===(tab===2)):Object.entries(TOOLS);
    return tabs('craft',tab,['Dụng cụ','Vật liệu','Nấu ăn'])+'<small>Chạm nguyên liệu để tìm trên đảo hoặc xem cách làm. Mở bảng sẽ tạm dừng thời gian.</small>'+
      '<div class="grid">'+list.map(([key,r])=>{
        const need=g.requires(r[4]),done=!tab&&g.stat(key),cost=tab?r[3]:r[2];
        const title=tab&&r[2]>1?r[0]+' ×'+r[2]:r[0];
        const sub=tab?('Đang có '+amount(g.s.inv,r[1])+' '+ITEMS[r[1]][0].toLowerCase()):r[3];
        const can=g.can(cost);
        return card(heading(title,tab?itemArt(r[1],48):art('i',r[1],48))+'<p>'+sub+'</p>'+
          (done?'<span class="ok">Đã trang bị</span>':this.cost(g,cost)+actions(
            btn('craft '+key+' 1',need||'Chế tạo',need?'':'craft',need||!can?'':'primary',!!need),
            tab&&!need?btn('craft '+key+' 5','×5','','',!g.can(cost,5)):'')));
      }).join('')+'</div>';
  }
  building(g){
    return tabs('build',this.tab,['Công trình','Trang trí'])+'<div class="grid">'+Object.entries(BUILD).filter(([key])=>key.startsWith('decor')===!!this.tab).map(([key,[name,frame,,cost,info,requires]])=>{
      const need=g.requires(requires),have=g.stat(key),done=have&&!NO_LIMIT.includes(key);
      return card(heading(name,art(this.tab?'s':'v',frame,67),have?'Đã xây '+have:'')+'<p>'+info+'</p>'+
        (done?btn('pin '+g.building(key).id,'Tìm trên đảo','compass'):
        this.cost(g,cost)+btn('build '+key,need||'Chọn vị trí',need?'':'build',need||!g.can(cost)?'':'primary',!!need)));
    }).join('')+'</div>';
  }
  inventory(g) {
    const list=Object.entries(ITEMS).filter(([k])=>g.s.inv[k]>0).sort((a,b)=>(b[1].length>2)-(a[1].length>2));
    return '<div class="grid">'+list.map(([key,item])=>
      card(heading(item[0]+' ×'+g.s.inv[key],itemArt(key,44),desc(item))+(item.length>2?btn('eat '+key,'Dùng một phần'):''))
    ).join('')+'</div><h3>Đang trang bị</h3><div class="tags">'+
      (Object.keys(g.s.tools).map(k=>'<span>'+TOOLS[k][0]+'</span>').join('')||'Chưa có dụng cụ')+'</div>'+btn('panel craft','Chế tạo','craft');
  }
  journal(g,tab){
    const s=g.s,ch=g.story;
    const change=tabs('journal',tab,['Hành trình','Xóm chài','Thư ('+s.notes.length+'/12)','Đã qua','Khôi phục']);
    if(tab===4)return change+'<h3>Chung tay dựng đảo · '+Object.keys(s.projects).length+' / 15</h3><p>Mỗi chương mở thêm một công trình có cờ đỏ. Mang vật liệu đến tận nơi để mở mẫu trang trí và thu sản vật mỗi 6 phút.</p>'+
      WORKS.slice(0,s.chapter+1).map(([name,,,frame,who,story,cost,goods],i)=>card(
        heading(name,art('s',frame,54),who+' · '+ITEMS[goods][0])+'<p>'+story+'</p>'+
        (builtHere(g,i)?'<b class="ok">Đã khôi phục</b>':this.cost(g,cost))+btn('pin work'+i,'Chỉ đường','compass'))).join('');
    if(tab===1)return change+'<h3>Việc của xóm · '+s.orders.length+' / 8</h3><small>Gặp từng người để giao hàng và phân công việc. Hàng được gom vào kho chung mỗi 90 giây chơi.</small>'+
      CONTRACTS.map(([name,id,cost,reward],i)=>card(heading(name,art('l',id==='bay'?6:7,43),destinations[id])+
        (s.orders.includes(i)?'<b class="ok">Đã giao</b>':this.cost(g,cost)+'<small>Nhận '+describe(reward)+'</small>'+btn('pin '+id,'Chỉ đường','compass','',!g.stat(id))))).join('');
    if(tab===2)return change+'<p>Các lá thư cất trong rương gỗ trên ba đảo. Tìm rương có dấu sáng nhỏ trên nắp.</p>'+
      [...s.notes].sort((a,b)=>a-b).map(i=>card('<b>Lá thư '+(i+1)+'</b>'+NOTES[i])).join('');
    if(tab===3)return change+(STORY.slice(0,s.chapter+Number(s.done)).map((c,i)=>card('<strong>'+(i+1)+'. '+c.name+'</strong><p>'+c.text+'</p>'+c.end)).join('')||'Chưa có chương đã hoàn thành.');
    return change+'<div class="eyebrow">Chương '+(s.chapter+1)+' / '+STORY.length+'</div><h2>'+ch.name+'</h2>'+intro(ch)+
      '<div>'+tasks(g)+'</div>'+(ch.cost&&!g.stat(ch.flag||ch.receiver)?card('<b>Giao tại '+destinations[ch.receiver]+'</b>'+this.cost(g,ch.cost)):'')+
      (s.done?card(ch.end+(s.ending?'<p>'+ending(g)+'</p>':'<strong>Đến nhà để ngủ, hoặc chờ bình minh.</strong>')):'')+actions(btn('panel map','Xem hải đồ','map'),btn('panel craft','Chế tạo','craft'));
  }
  site(g,o) {
    let html='',s=g.s;
    const type=o.type||o.id, key=g.puzzle(o);
    if(o.damage)return '<p>Bão làm hỏng công trình. Sửa lại để tiếp tục sử dụng.</p>'+this.cost(g,{wood:4,stone:3,rope:1})+btn('repair','Sửa chữa','craft','primary');
    if(key&&!g.stat(key)){
      const [name,question]=PUZZLES[key];
      html+=card('<h3>'+name+'</h3><p>'+question+'</p>'+actions('<input aria-label="Nhập mã" inputmode="numeric" id="code" class="grow" maxlength="6" autocomplete="off" placeholder="Nhập mã">',btn('solve','Thử mã','','primary')));
    }
    if(g.receiver(o))html+=card('<strong>'+g.story.name+'</strong>'+this.cost(g,g.story.cost)+btn('deliver','Giao vật phẩm','bag','primary'));
    if(type==='light'&&g.stat('fuel')&&!s.ending)
      html+=card('<h3>Thắp sáng hải đăng</h3><p>An muốn làm gì khi đoàn thuyền cập bến? Cả hai lựa chọn đều cho phép tiếp tục xây làng.</p>'+
        btn('end stay','Ở lại giữ đèn','sun','primary')+btn('end sail','Cùng mẹ đi vẽ hải đồ','map'));
    if(type==='home'){
      const level=s.level;
      html+=card('<p>Ngủ đến 06 giờ sáng, hồi máu và thể lực. Khi ngủ An vẫn đói và khát.</p>'+
        btn('sleep','Ngủ đến sáng','moon','primary',!s.done&&!g.night)+(!s.done&&!g.night?'<small>Có thể ngủ từ 19 giờ hoặc sau khi xong chương.</small>':''));
      if(level<2)html+=card(heading(HOUSES[level+1],art('v',level+1,75),'Tăng hồi phục sau giấc ngủ.')+this.cost(g,UPGRADES[level])+btn('upgrade','Nâng cấp nhà','build'));
    }
    if(type.startsWith('work')){
      const i=o.index,[,,,frame,who,story,cost,goods]=WORKS[i];
      html+=heading(o.name,art('s',frame,65),who)+'<p>'+story+'</p>';
      const left=Math.ceil(s.projects[i]-s.time);
      return html+(builtHere(g,i)?btn('work',left>0?'Còn '+left+' giây':'Nhận '+ITEMS[goods][0],'bag','primary',left>0):
        this.cost(g,cost)+btn('work','Khôi phục','build','primary'));
    }
    if(type==='pier'){
      if(g.stat('boat'))html+=btn('panel runs','Hải trình · Tự lái thuyền','compass');
      if(g.stat('boat'))html+=actions(btn('sail 1','Đến Hòn Mầm','compass','primary'),btn('sail 2',s.chapter<9?'Hòn Mắt · Chương 10':'Đến Hòn Mắt','compass','',s.chapter<9));
      html+=btn('cast','Thả câu','hand')+'<h3>Đổi hàng ở bến</h3>'+DEALS.map(([cost,reward],i)=>card(this.cost(g,cost)+btn('trade '+i,'Đổi lấy '+describe(reward)))).join('');
    }
    if(type.startsWith('boat'))html+=btn('sail 0','Về Đảo Trăng','compass','primary');
    if(type==='plot'){
      const wait=o.crop>s.time;
      html+=card('<p>Gieo và tưới từng luống. Cơn mưa cũng có thể tưới giúp. Cây lớn sau 69 giây. Đóng bảng để thời gian tiếp tục.</p>'+
        (!o.crop?this.cost(g,{seed:1}):o.crop==='dry'?this.cost(g,{water:1}):'')+
        btn('garden',!o.crop?'Gieo hạt':o.crop==='dry'?'Tưới nước':wait?'Còn '+Math.ceil(o.crop-s.time)+' giây':'Thu hoạch','hand','primary',wait));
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
      case 'land':{
        const {i,prize,time}=this.result;
        html=heading(VOYAGES[i][0],art('s',0,85),time+' giây · Kỷ lục '+g.s.runs[i]+' giây')+
          card('<strong>Đã mang về</strong>'+describe(prize))+btn('close','Trở về làng','build','primary');break;
      }
      case 'runs':{
        const b=g.s.voyage;
        html='<p>Dùng WASD, chạm hướng muốn đi hoặc kéo nửa trái màn hình. Giữ Shift hoặc kéo xa để tăng tốc. Đi qua vòng phao vàng theo mũi tên. Đá ngầm gây 20 sát thương, vớt thùng sẽ vá 25 điểm và cho sợi khi về đích.</p>';
        if(b)html+=card('<strong>'+VOYAGES[b.i][0]+'</strong>'+VOYAGES[b.i][2])+btn('close','Tiếp tục lái','compass','primary')+btn('abandon','Bỏ chuyến này và về bến','back');
        else html+='<h3>Đã hoàn thành '+Object.keys(g.s.runs).length+' / 12 hải trình</h3><small>Mỗi chương từ chương 3 mở một chuyến. Chơi lại nhận 8 gỗ và 4 cá.</small>'+
          VOYAGES.slice(0,g.s.chapter-1).map(([name,who,story,prize],i)=>card(heading(name,art('s',0,48),who+' · '+(g.s.runs[i]?'Kỷ lục '+g.s.runs[i]+' giây':describe(prize)))+'<p>'+story+'</p>'+btn('launch '+i,'Ra khơi','compass','primary'))).join('');
        break;
      }
      case 'help':html=help+btn('close','Đã hiểu','check','primary');break;
      case 'menu':
        html='<small>Ngày '+g.day+' · '+Math.floor(g.s.played/60)+' phút đã chơi · '+g.s.buildings.length+' công trình</small>'+btn('close','Tiếp tục','play','primary')+actions(btn('save','Lưu ngay','save'),btn('export','Xuất bản lưu'),btn('import','Mở tệp lưu'))+
          actions(btn('panel help','Cách chơi','help'),btn('audio','Âm thanh','audio'))+
          '<div class="row">Góc nhìn '+btn('zoom -1','Thu nhỏ')+btn('zoom 1','Phóng to')+'</div>'+
          '<small>Tự lưu mỗi 15 giây trên thiết bị này. Xuất tệp để giữ bản sao hoặc chơi trên máy khác.</small>'+btn('title','Lưu và về màn hình đầu','back');break;
      case 'new':case 'confirm':
        html='<p>Tiếp tục sẽ thay ván đang lưu trên trình duyệt này. Bạn có thể xuất tệp trước để giữ ván cũ.</p>'+btn('export','Xuất ván hiện tại','save')+actions(btn('close','Hủy'),btn(id==='new'?'start':'replace','Tiếp tục','','primary'));break;
      case 'rescue':html='<p>An tỉnh dậy ở trại. Hãy ăn, uống và nghỉ gần lửa trước khi lên đường. Dụng cụ và vật liệu vẫn còn nguyên.</p>'+btn('close','Đứng dậy','heart','primary');break;
      case 'story':{
        const ch=g.story,done=g.s.done;
        title=ch.name;
        html='<div class="eyebrow">Chương '+(g.s.chapter+1)+' · '+(done?'Hoàn thành':'Ngày '+g.day)+'</div>'+
          (done?'<p class="story">'+ch.end+'</p>'+(g.s.ending?card(ending(g)):'<small>Bạn có thể về nhà ngủ để sang chương sau hoặc tiếp tục làm việc tới sáng.</small>'):
          intro(ch)+'<strong>'+ch.goals[0][2]+'</strong>')+btn('close',g.s.ending?'Tiếp tục xây làng':done?'Trở lại đảo':'Lên đường','compass','primary');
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
    $('shade').hidden=false;
    $('panel').className=['menu','story','site','note','new','confirm','rescue'].includes(id)?'compact':'';
    $('panel').innerHTML=`<header>${icon(k)}<h2>${title}</h2>${circle('close','Đóng','close')}</header><div class="content">${html}</div>`;
    if(scroll)$('panel').querySelector('.content').scrollTop=scroll;
  }
  drawMap(g,renderer){
    const c=$('chart').getContext('2d');
    c.drawImage(renderer.terrain.canvas,0,0,960,740);
    const target=g.marker();
    function point({x,y},name,color='#fffbde'){
      x/=6;y/=6;ellipse(c,x,y,8,8,'#0d373c');ellipse(c,x,y,5,5,color);
      if(!name)return;
      c.font='700 20px Dao';c.textAlign='center';c.lineWidth=5;c.lineJoin='round';
      c.fillStyle=color;c.strokeStyle='#153e41';c.strokeText(name,x,y-13);c.fillText(name,x,y-13);
    }
    for(const b of g.s.buildings)point(b,b.type==='home'||b.type==='pier'?b.name:'',b.damage?'#ff6951':'#fffac3');
    for(const o of g.world.sites)if(g.visible(o)&&!o.id.startsWith('note')&&!o.id.startsWith('work')&&o.id!=='wreck'&&(!JOBS[o.id]||!g.stat(o.id)))point(o,o.name);
    for(const o of g.world.sites)if(o.id.startsWith('work')&&g.visible(o))point(o,'',builtHere(g,o.index)?'#a2ff99':'#f5854a');
    for(const [x,y,,,name] of ISLANDS)point({x,y:y+145},name,'#ffeaa6');
    if(target)point(target,target.name,'#ffdd60');
    if(this.pin)point(this.pin,'Ghim','#ffc362');
    point(g.p,'An','#ff6d53');
  }
  mapClick(ev) {
    const box=$('chart').getBoundingClientRect(),r=Math.min(box.width/SIZE[0],box.height/SIZE[1]);
    this.pin={x:(ev.clientX-box.left-box.width/2)/r+SIZE[0]/2,y:(ev.clientY-box.top-box.height/2)/r+SIZE[1]/2};
  }
}
