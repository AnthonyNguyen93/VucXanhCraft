import { btn, icon, art } from './icons.js';
import { sitesBelow, targetBelow, lootNear, entryX, maxDepth, diveSpot, dodgeNow } from './expedition.js';
import { beloved, atEvent, homeEvents, gardenFlow } from './family.js';
import { dist } from './world.js';

const panelArt=k=>'<canvas class="tale" width="960" height="360" data-art="'+k+'"></canvas>';
export function opening(){
  return panelArt('intro')+'<div class="eyebrow">Đêm cuối cùng ngọn đèn còn sáng</div>'+
    '<p>Ngày còn bé, cứ nghe ba tiếng tù và là An chạy ra bến. Mẹ đã về.</p>'+
    '<p>Mười tám năm sau, trong cơn bão lớn, ba tiếng gọi ấy lại vang lên. An quay mũi thuyền về phía hải đăng. Đèn vụt tắt. Một con sóng cuốn phăng cả cột buồm…</p>'+
    '<strong>Chọn người tỉnh dậy trên bãi cát</strong><div class="cast">'+
    btn('begin man','<canvas width="124" height="150" data-actor="man"></canvas><span>An · Nam<small>26 tuổi</small></span>','','primary')+
    btn('begin woman','<canvas width="124" height="150" data-actor="woman"></canvas><span>An · Nữ<small>26 tuổi</small></span>')+'</div>';
}
export function lineFor(g,text){
  if(g?.s.avatar!=='man')return text;
  return text.replace(/\bChị(?=[\s.,!?”])/gu,'Anh').replace(/ chị(?=[\s.,!?”])/gu,' anh');
}
export function lifePanel(g,ui){
  const key=g.goal?.[0],event=homeEvents[key],f=g.s.family;
  if(!atEvent(g,key))return btn('panel journal','Mở nhật ký');
  const name=beloved(g);
  let top=key==='date'?(name==='Mai'?'Mai, 25 tuổi, đặt chiếc chum quen thuộc bên hai tách trà.':'Khôi, 27 tuổi, thợ đóng tàu trên Phù Sa, mang theo bản phác thảo cây cầu dẫn ra bến.') :
    key==='wedding'?name+' và An · '+f.venue+' · '+f.proposal:
    key==='child'?'An và '+name+' · Đầu mùa nắng':
    key==='picnic'?f.date+' · '+name:key==='album'?'Mẹ trải tấm hải đồ lên bàn.':name+' và An';
  if(key==='irrigate'){
    const {ends,wet}=gardenFlow(g);
    const arms=['V0','H48','V48','H0'];
    return '<p>'+event.line+'</p><div class="waterGrid">'+ends.map((pair,i)=>
      btn('life irrigate '+i,'<svg viewBox="0 0 48 48" aria-label="Ống '+(i+1)+'">'+
        '<path stroke="currentColor" stroke-width="9" fill="none" stroke-linejoin="round" d="'+pair.map(n=>'M24 24'+arms[n]).join('')+'"/><circle cx="24" cy="24" r="7" fill="currentColor"/></svg>','',wet.has(i)?'wet':'')).join('')+'</div>'+
      '<small>Chạm để xoay 90°. Dẫn nước qua cả 9 ô, men theo từng hàng như chữ S.</small>';
  }
  const illustration={album:12,promise:4,proposal:4,duet:14,venue:13,feastDay:13,lullaby:15}[key];
  const options=event.pattern?'<p>'+event.clue+'</p><div class="tags">'+event.pattern.map((n,i)=>
    '<span class="'+(i<g.chimes.length?'ok':'')+'">'+(i<g.chimes.length?'✓ '+event.parts[n]:i+1)+'</span>').join('')+'</div>':'';
  return (key==='wedding'?panelArt('wedding'):key==='child'?panelArt('baby'):'')+
    '<div class="eyebrow">'+top+'</div><p class="story">'+(illustration?art('treasures',illustration,68):'')+event.line+'</p>'+options+
    (event.cost?ui.cost(g,event.cost):'')+(key==='child'?'<b>Đặt tên cho con</b>':'')+
    '<div class="row">'+(event.options||event.parts).map((name,i)=>btn('life '+key+' '+i,name,'',!event.pattern&&i===0?'primary':'')).join('')+'</div>'+
    btn('panel journal','Xem lại hành trình','book');
}
export function lastPage(g){
  const f=g.s.family;
  return panelArt('baby')+'<div class="eyebrow">Đã phá đảo · 20 chương</div><h2>Chào con, '+f.baby+'!</h2>'+
    '<p>An và '+beloved(g)+' cưới nhau ở '+f.venue+'. Lời hứa “'+f.vow+'” được khắc ở đầu nôi.</p><p>'+g.story.end+'</p>'+
    '<p>Mẹ vạch nét chì đầu tiên cho '+f.baby+'. Ngày mai cả nhà lại cùng nhau vẽ tiếp tấm hải đồ.</p>'+
    btn('close','Tiếp tục sống trên đảo','heart','primary');
}
export function waterButtons(g){
  return '<h3>Thả neo và lặn</h3><p>Lái thuyền bằng WASD hoặc chạm mặt biển. Thả neo ở nơi bạn thích rồi nhảy xuống. Thuyền sẽ đợi đúng chỗ đó.</p>'+
    [0,1,2,3].map(i=>btn('expedition '+i,'Lái tới '+sitesBelow[i].name+' · '+sitesBelow[i].depth+' m','compass',i===diveSpot(g)?'primary':'')).join('');
}
export function helm(g){
  const b=g.s.voyage;
  return (b.anchored?btn('jump','Nhảy xuống','drop','primary')+btn('weigh','Nhổ neo','compass'):
    btn('anchor','Thả neo','drop','primary'))+btn('abandon','Về bến','back')+btn('panel runs','Hải trình','book');
}
export function wildHud(g,ui){
  const d=g.s.explore,info=sitesBelow[d.i],land=d.i===4,foe=d.foe;
  const exit=g.s.voyage?'thuyền':'bờ',near=lootNear(d),goal=targetBelow(g);
  const isHome=Math.hypot(d.x-entryX,d.y)<76,alive=foe.hp>0&&foe.phase!=='idle';
  const stat=document.getElementById('wildStatus'),keys=document.getElementById('wildKeys');
  const danger=foe.phase==='warn'||foe.phase==='charge';
  // A shoal lies on the way to the shell. Keep the story target visible
  // while swimming past it, even though a manual catch is possible.
  const onCourse=d.auto==='target'&&goal&&near?.id!==goal.id;
  const focusLoot=near&&!onCourse&&d.auto!=='exit'&&d.auto!=='air'&&!alive;
  const airMax=g.stat('air')?100:45;
  const meter=(label,pct,col)=>'<span>'+label+'<b><i style="width:'+Math.max(0,pct)+'%;background:'+col+'"></i></b></span>';
  let text=land?'Tiến lại gần và tấn công':d.auto==='exit'?'Đang bơi về '+exit:d.auto==='air'?'Đang nổi lên':focusLoot?'Lấy '+near.name:
    goal?goal.name+' · '+Math.ceil(dist(d,goal)/24)+' m':'Bơi về '+exit;
  if(alive)text=foe.phase==='rest'?'Đang mất sức · Phản công!':'Tấn công '+info.boss+' · '+foe.hp+'/'+foe.max;
  if(d.until>d.time&&!danger)text=d.message;
  if(!land&&!alive&&isHome&&g.stat(info.key)&&d.loot.includes('story'))text='Đã tới · Chọn Lên '+exit;
  if(alive&&danger)text=dodgeNow(foe)?(d.dodge>0?'Đang né':'Né ngay!'):info.boss+' lấy đà · '+foe.left.toFixed(1)+' s';
  if(!land&&d.air<13)text='Sắp hết oxy · Nổi lên ngay!';
  stat.innerHTML='<div class="eyebrow">'+info.name+(land?'':' · '+(d.y/24).toFixed(1)+' / '+maxDepth(g)+' m')+'</div>'+
    '<div class="gauges">'+meter('♥ '+Math.ceil(d.life),d.life,'#ff8368')+(!land?meter('O₂ '+Math.ceil(d.air)+' s',d.air/airMax*100,d.air<13?'#ff8368':'#64dfef'):'')+'</div>'+
    '<strong class="'+(alive&&danger?'warn':'')+'">'+text+'</strong>';
  const fire=land?'Đánh':g.stat('speargun')?'Bắn lao':'Đâm lao';
  const html=(!land?btn('wild target',d.auto==='target'?'Dừng bơi':'Bơi tới dấu','compass',!alive&&!d.auto&&goal&&!focusLoot&&!d.loot.includes('story')?'primary':'')+
    btn('wild take',near?'Lấy đồ':isHome?'Lên '+exit:'Tương tác','hand',focusLoot||!alive&&isHome&&d.loot.includes('story')?'primary':''):'')+
    (land||g.stat('speargun')||g.stat('spear')||g.stat('harpoon')?btn('wild fire',fire,'attack',alive?'primary':''):'')+
    btn('wild dash',d.evade>0?'Hồi né':'Né','run',dodgeNow(foe)&&alive?'danger':'',d.evade>0)+
    (land?btn('wild retry','Rút lui','back'):btn('wild air','Nổi lên','drop')+btn('wild exit','Về '+exit,'back'))+
    btn('panel depthHelp','Cách chơi','book');
  if(ui.wildKeys!==html){keys.innerHTML=html;ui.wildKeys=html;}
}
export function depthHelp(g){
  const land=g.s.explore.i===4;
  return '<p>'+(land?'Dùng A và D hoặc chạm hai bên để di chuyển. Dùng F để đánh, nhấn Space khi thấy “Né ngay!”. Khi nó nghỉ, mỗi đòn gây thêm 2 sát thương.':
    'Bơi bằng WASD, chạm đích hoặc Bơi tới dấu. Lên mặt nước để hồi oxy. Bấm E hoặc Lấy đồ khi ở cạnh vật sáng. Dùng F để bắn lao khi đối thủ ở gần, Space để né. Đến chỗ xuất phát rồi bấm E để lên.')+
    '</p><small>Dây cứu hộ giữ lại đồ khi hụt hơi. Sau mỗi lần thua, bạn có thêm giáp và thời gian né.</small>'+
    btn('close','Tiếp tục','play','primary')+btn('wild retry',land?'Rút khỏi rừng':'Kéo dây cứu hộ','back');
}
