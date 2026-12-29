import { enterWild, wildAction, anchor, diveSpot, diveNeed, sitesBelow } from './expedition.js';
import { chooseLife } from './family.js';
import { SAVE, BUILD, RECIPES, ITEMS, WEAPONS } from './data.js';
import { Game, describe } from './game.js';
import { dist, island, clamp, shore } from './world.js';
import { Renderer, loadArt } from './render.js';
import { titleScene } from './title.js';
import { Sounds } from './audio.js';
import { BERTH, BEACH_STOP, focusStep, inlandTurn } from './guide.js';
import { UI, $ } from './ui.js';

import { launch, returnToPort } from './sea.js';
import { finishWork } from './projects.js';

const drawTitle=titleScene($('breeze'));
const ui=new UI(),sound=new Sounds(),keys=new Set(),canvas=$('world');
let game=null,renderer,ready,loading=false,saveText,pending,stick,axis={},hudAt=0,saveAt=0,last=0;
const storage={
  get(key){try{return localStorage.getItem(key);}catch{return null;}},
  set(key,value){try{localStorage.setItem(key,value);return true;}catch{return false;}},
};
function title(){
  game=null;saveText=null;let day;
  for(const key of [SAVE,SAVE+'.bak']){
    const raw=storage.get(key);if(!raw)continue;
    try{day=new Game(raw).day;saveText=raw;break;}catch{ui.toast('Tệp lưu lỗi. Đang kiểm tra bản dự phòng.');}
  }
  ui.title(day);sound.ctx?.suspend();
}
function save(manual=false){
  if(!game)return;
  const raw=game.snapshot();
  if(saveText&&saveText!==raw)storage.set(SAVE+'.bak',saveText);
  if(!storage.set(SAVE,raw))ui.toast('Trình duyệt chặn lưu. Hãy xuất tệp trong menu.');
  else if(manual)ui.toast('Đã lưu ngày '+game.day+'.');
  saveText=raw;saveAt=game.s.played;
}
function exportSave(){
  const json=game?.snapshot()||saveText;
  if(!json)return;
  const url=URL.createObjectURL(new Blob([json],{type:'application/json'})),a=document.createElement('a');
  a.href=url;a.download='Hoang-Dao-ngay-'+new Game(json).day+'.json';a.click();
  setTimeout(()=>URL.revokeObjectURL(url),1000);
}
function stopMoving(){
  keys.clear();ui.dest=null;stick=null;axis={};$('stick').hidden=true;
}
function show(id,tab=0,ref=null,refresh=false){
  stopMoving();ui.placing=null;
  if(id==='family'&&!refresh)game.chimes=[];
  ui.show(game,id,tab,ref,refresh);
  if(id==='map')ui.drawMap(game,renderer);
}
function prepare(){
  if(!ready)ready=loadArt().then(pictures=>{
    ui.art=pictures;ui.paintStory(game);
    renderer=new Renderer(canvas,pictures);
  })
    .catch(e=>{ready=null;throw e;});
  return ready;
}
async function start(raw,avatar){
  if(loading)return;
  loading=true;sound.enable();
  const button=$('actions').querySelector('.primary'),before=button.innerHTML;
  button.textContent='Đang vào đảo…';
  try{
    const next=new Game(raw);if(!raw)next.s.avatar=avatar;
    await prepare();game=next;
    stopMoving();ui.close();ui.dest=ui.pin=ui.placing=ui.hover=null;renderer.fx=[];
    $('title').hidden=true;$('hud').hidden=false;
    renderer.resize();ui.hud(game);renderer.frame(game,ui,0);
    if(!raw)show('story');
    save();last=performance.now();
  }catch(e){console.error(e);ui.toast('Chưa mở được đảo. Kiểm tra tệp game hoặc tải lại trang.');}
  finally{button.innerHTML=before;loading=false;}
}
function handleEvents(){
  if(!game)return;
  for(const {type,data} of game.events.splice(0)){
    if(type==='say')ui.toast(data);
    if(type==='gain')renderer.effect(data,'+ '+describe(data.items));
    if(type==='dust')renderer.effect(data);
    if(type==='impact')renderer.effect({...data,y:data.y-40},'−'+data.hit);
    if(type==='chips')renderer.effect(data,null,true);
    if(type==='panel')show(data.id,0,data.ref);
    if(type==='note')show('note',data);
    if(type==='chapter'||type==='new'){ui.pin=null;show('story');}
    if(type==='rescue'){ui.pin=null;show('rescue',0,data);}
    if(type==='sound')sound.play(data);
    if(type==='land'){ui.result=data;show('land');}
    if(type==='sail'){
      stopMoving();
      ui.pin=ui.hover=null;renderer.fx=[];sound.play('drink');
      // A chapter panel pauses the loop. Draw the destination behind it now.
      if(ui.page){ui.hud(game);renderer.frame(game,ui,0);}
    }
    if(type==='hurt')sound.play('hurt');
    if(type==='save')save();
  }
}
function prepareBuild(type,move){
  if(!move&&!game.can(BUILD[type][3])){ui.toast('Chưa đủ vật liệu. Các ô màu đỏ cho biết phần còn thiếu.');return;}
  ui.close();stopMoving();ui.placing={type,move};ui.hover=null;
  ui.cursor=game.findSpace(type,move);
  if(!ui.cursor){
    ui.cursor={x:game.p.x+110,y:game.p.y+34};
    return ui.toast(type==='pier'?'Đi sát bờ biển để đặt bến.':'Di chuyển đến chỗ trống hơn hoặc dọn bớt cây và đá.');
  }
  ui.toast('Chọn chỗ trên đất trống để đặt '+BUILD[type][0].toLowerCase()+'.');
}
function place(){
  if(!ui.placing)return;
  if(game.build(ui.placing.type,ui.cursor.x,ui.cursor.y,ui.placing.move))ui.placing=null;
  else ui.cursor=game.findSpace(ui.placing.type,ui.placing.move)||ui.cursor;
}
function command(spec){
  const [action,key,arg]=spec.split(' '),g=game,o=g&&ui.ref?g.byId(ui.ref):null;
  const refresh=()=>show(ui.page,ui.tab,ui.ref,true);
  switch(action){
    case 'start':show('opening');return;
    case 'begin':ui.close();return start(null,key);
    case 'life':
      if(chooseLife(g,key,+arg)){
        ui.close();ui.pin=null;
        if(!g.s.done)ui.toast('Tiếp theo · '+focusStep(g).label);
      }else refresh();
      break;
    case 'expedition':{
      const need=diveNeed(g,+key);
      if(need){ui.toast(need);break;}
      if(launch(g,g.building('pier'),0)){
        g.s.voyage.route=+key;ui.close();ui.pin=null;
        ui.toast('Lái thuyền rồi thả neo để lặn ở '+sitesBelow[+key].name+'.');
      }else ui.toast('Tới gần bến thuyền và sửa bến nếu bị hỏng.');
      break;
    }
    case 'anchor':case 'weigh':
      stopMoving();anchor(g,action==='anchor');$('message').hidden=true;break;
    case 'jump':case 'dive':{
      const i=action==='jump'?(g.s.voyage.route??diveSpot(g)):+key;
      if(enterWild(g,i)){
        stopMoving();ui.close();ui.pin=null;$('message').hidden=true;
        if(i===4)sound.play('growl');
      }
      break;
    }
    case 'wild':
      if(!g.s.explore)break;
      if(ui.page)ui.close();
      ui.dest=null;wildAction(g,key);break;
    case 'continue':return start(saveText);
    case 'replace':return start(pending);
    case 'audio':
      sound.mute(!sound.muted);ui.soundButtons(sound.muted);
      storage.set(SAVE+'.mute',sound.muted?'1':'0');ui.toast(sound.muted?'Đã tắt âm thanh':'Đã bật âm thanh');break;
    case 'fullscreen':
      (document.fullscreenElement?document.exitFullscreen():document.documentElement.requestFullscreen()).catch(()=>ui.toast('Trình duyệt không cho phép toàn màn hình.'));break;
    case 'panel':show(key,+arg||0);break;
    case 'use':{
      const target=g.byId(key);ui.close();ui.pin=null;
      if(g.closeTo(target))g.interact(target);else ui.pin=target;
      break;
    }
    case 'walk':{
      const target=key==='berth'?BERTH:g.byId(key);
      if(!target||g.s.voyage||target.kind==='animal'||island(target.x,target.y)!==island(g.p.x,g.p.y))break;
      if(g.work||g.fishing){ui.toast('Hoàn thành hoặc dừng việc hiện tại trước.');break;}
      ui.close();ui.pin=target;
      ui.dest={x:target.x,y:target.y,guide:target,via:inlandTurn(g.p,target)};
      break;
    }
    case 'stop':stopMoving();break;
    case 'berth':ui.close();ui.pin=BERTH;break;
    case 'focus':{
      const build=!!BUILD[key],recipe=RECIPES[key];
      const tab=WEAPONS[key]?3:recipe?(['fire','kitchen'].includes(recipe[4])?2:1):0;
      ui.pin=null;show(build?'build':'craft',tab);
      ui.focusRecipe(key);
      break;
    }
    case 'equip':if(g.equip(key))refresh();break;
    case 'close':ui.close();break;
    case 'cancel':ui.placing=null;break;
    case 'save':save(true);break;
    case 'title':save();title();break;
    case 'export':exportSave();break;
    case 'import':$('import').click();break;
    case 'zoom':renderer.zoom=clamp(renderer.zoom+.12*Number(key),.7,1.6);renderer.resize();ui.close();break;
    case 'find':{
      const target=g.supply(key);
      if(target){command('pin '+target.id);ui.toast('Đã đánh dấu '+target.name.toLowerCase()+'.');}
      else{
        const recipe=Object.keys(RECIPES).find(id=>RECIPES[id][1]===key);
        if(recipe)return command('focus '+recipe);
        else if(key==='crop')ui.toast('Dựng vườn, gieo hạt và tưới nước.');
        else ui.toast('Hết '+ITEMS[key][0].toLowerCase()+' trên đảo này. Thử quay lại đảo chính sau.');
      }
      break;
    }
    case 'pin':{
      let target=g.byId(key);
      if(island(target.x,target.y)!==island(g.p.x,g.p.y)){
        target=g.site('boat'+island(g.p.x,g.p.y))||g.building('pier')||target;
      }
      ui.pin=target;ui.close();break;
    }
    case 'unpin':ui.pin=null;ui.close();break;
    case 'interact':
      if(g.fishing)g.reel();
      else if(ui.placing)place();
      else {
        const action=ui.interaction(g);
        if(action)return command(action);
        ui.dest=null;g.interact(g.nearby(ui.pin||ui.step?.target));
      }
      break;
    case 'launch':if(launch(g,g.building('pier'),+key))ui.close();break;
    case 'abandon':returnToPort(g);ui.close();break;
    case 'work':if(finishWork(g,o))refresh();break;
    case 'attack':if(!g.weapon)show('weapons');else g.attack();break;
    case 'dodge':g.dodge();break;
    case 'quick':g.quick(key);break;
    case 'craft':{
      const guided=$('panel').querySelector('.focusCard')?.dataset.key===key&&focusStep(g).action==='focus '+key;
      if(g.craft(key,+arg)){
        ui.pin=null;
        const next=focusStep(g);
        if(guided&&next.action!=='focus '+key){
          ui.close();if(!g.s.done)ui.toast('Tiếp theo · '+next.label);
        }else{
          refresh();
          if(guided)ui.focusRecipe(key);
          if(!g.s.tools[key])ui.toast('Đã chế tạo.');
        }
      }
      break;
    }
    case 'eat':if(g.eat(key))ui.close();break;
    case 'build':prepareBuild(key);break;
    case 'move':prepareBuild(o.type,o);break;
    case 'place':
      if(ui.placing)ui.cursor=game.findSpace(ui.placing.type,ui.placing.move)||ui.cursor;
      place();break;
    case 'upgrade':if(g.upgrade())refresh();break;
    case 'sleep':if(g.sleep())ui.close();break;
    case 'garden':if(g.garden(o))ui.close();break;
    case 'repair':if(g.repair(o))refresh();break;
    case 'pour':if(g.pour(o))ui.close();break;
    case 'solve':
      if(g.solve(o,$('code').value.trim()))refresh();
      else {
        $('codeHint').hidden=false;$('code').select();
        $('codeHint').scrollIntoView({block:'nearest'});
      }
      break;
    case 'collect':if(g.collect(o))refresh();break;
    case 'job':if(g.job(o,+key))refresh();break;
    case 'trade':if(g.trade(o,+key))refresh();break;
    case 'contract':if(g.contract(o,+key))refresh();break;
    case 'deliver':
      if(g.deliver(o)){
        ui.close();ui.pin=null;
        if(g.story.reply&&!g.s.done)show('thanks');
      }
      break;
    case 'end':if(g.end(o,key))ui.close();break;
    case 'cast':if(g.cast(o))ui.close();break;
    case 'sail':if(g.travel(o,+key))ui.close();break;
  }
  if(game){handleEvents();ui.hud(game);}
}
document.addEventListener('click',e=>{
  if(e.target.id==='chart'){ui.mapClick(e);ui.close();return;}
  if(e.target.id==='shade'){ui.close();return;}
  const b=e.target.closest('button[data-do]');if(!b||loading)return;
  sound.play('click');b.blur();command(b.dataset.do);
});
$('import').addEventListener('change',async e=>{
  const file=e.target.files[0];if(!file)return;
  try{
    if(file.size>1e6)throw new Error('size');
    const json=await file.text();pending=new Game(json).snapshot();
    if(saveText||game)show('confirm');else start(pending);
  }catch{ui.toast('Tệp lưu không hợp lệ. Ván hiện tại vẫn an toàn.');}
  e.target.value='';
});
const shortcuts={v:'weapons',r:'departure',i:'bag',c:'craft',b:'build',m:'map',j:'journal'};
document.addEventListener('keydown',e=>{
  const k=e.key.toLowerCase();
  if(loading)return;
  if(k==='escape'){
    if(ui.page)ui.close();
    else if(ui.placing)command('cancel');
    else if(game?.fishing)game.fishing=null;
    else if(game)show('menu');
    return;
  }
  if(game?.s.explore&&!ui.page){
    if(e.repeat)return;
    if(k===' ')e.preventDefault();
    keys.add(k);
    const act=({e:'take',f:'fire',' ':'dash',q:'exit',r:'air'})[k];
    if(act)command('wild '+act);
    if(k==='j'||k==='m')show('depthHelp');
    return;
  }
  if(e.target.id==='code'){if(k==='enter')command('solve');return;}
  if(!game)return;
  if(game.s.explore)return;
  if(game.s.voyage&&!ui.page&&!e.repeat&&['e','n'].includes(k)){
    command(!game.s.voyage.anchored?'anchor':k==='n'?'weigh':'jump');return;
  }
  if(game.s.voyage&&shortcuts[k]){show('runs');return;}
  if(shortcuts[k]&&!e.repeat){
    if(ui.page===shortcuts[k])ui.close();else show(shortcuts[k]);return;
  }
  if(ui.page)return;
  if([' ','arrowleft','arrowright','arrowup','arrowdown'].includes(k))e.preventDefault();
  if(e.repeat)return;
  keys.add(k);
  if(['a','w','s','d'].includes(k)||k.startsWith('arrow'))ui.dest=null;
  const intent=({e:'interact',f:'attack',' ':'dodge',1:'quick food',2:'quick water',3:'quick hp'})[k];
  if(intent&&(!game.s.voyage||intent.startsWith('quick')))command(intent);
});
document.addEventListener('keyup',e=>keys.delete(e.key.toLowerCase()));
canvas.addEventListener('pointerdown',e=>{
  if(!game||ui.page)return;
  sound.enable();
  const x=e.clientX,y=e.clientY;
  if(game.s.explore&&e.pointerType==='mouse'){clickWorld(x,y);return;}
  if(ui.placing){ui.cursor=renderer.world(x,y);command('place');return;}
  if(game.fishing){command('interact');return;}
  if(e.pointerType!=='mouse'&&x<innerWidth*.52){
    stick={id:e.pointerId,x,y,drag:false};canvas.setPointerCapture(e.pointerId);return;
  }
  clickWorld(x,y);
});
function clickWorld(x,y){
  if(game.s.explore){
    const m=renderer.wildCam,d=game.s.explore;if(!m)return;
    const aim={x:m.x+(x-m.cx)/m.z,y:m.y+(y-m.cy)/m.z};
    if(d.foe.hp&&dist(aim,d.foe)<94)return command('wild fire');
    d.auto='';ui.dest=aim;return;
  }
  const b=game.s.voyage;
  if(b){
    if(b.anchored){ui.toast('Chọn Nhảy xuống hoặc Nhổ neo.');return;}
    const z=clamp(Math.min(innerWidth/1140,innerHeight/730),.5,1);
    ui.dest={x:clamp(b.x+(x-renderer.cx)/z,12,4588),y:clamp(b.y+(y-renderer.cy)/z,12,4588)};
    return;
  }
  const target=renderer.pick(x,y),ground=renderer.world(x,y);
  if(!target&&shore(ground.x,ground.y)<0){show('departure');return;}
  if(target?.kind==='animal'&&!game.weapon){show('weapons');return;}
  ui.dest=target||ground;
  if(target&&game.closeTo(target)){game.interact(target);ui.dest=null;handleEvents();}
}
canvas.addEventListener('pointermove',e=>{
  if(!game||ui.page)return;
  const x=e.clientX,y=e.clientY;
  if(stick&&stick.id===e.pointerId){
    const dx=x-stick.x,dy=y-stick.y,len=Math.hypot(dx,dy);
    if(len<8&&!stick.drag)return;
    stick.drag=true;ui.dest=null;const el=$('stick');el.hidden=false;
    el.style.left=stick.x+'px';el.style.top=stick.y+'px';
    const scale=Math.max(1,len/37);
    el.firstChild.style.transform=`translate(${dx/scale}px,${dy/scale}px)`;
    axis=len<6?{}:{x:dx/len,y:dy/len,run:len>69};return;
  }
  if(ui.placing&&e.target===canvas)ui.cursor=renderer.world(x,y);
  if(e.pointerType==='mouse'){ui.hover=renderer.pick(x,y);canvas.style.cursor=ui.hover?'pointer':'crosshair';}
});
canvas.addEventListener('pointerup',e=>{
  if(stick?.id!==e.pointerId)return;
  if(!stick.drag)clickWorld(stick.x,stick.y);
  stick=null;axis={};$('stick').hidden=true;
});
canvas.addEventListener('pointercancel',stopMoving);
function input(){
  const k=(...choices)=>Number(choices.some(x=>keys.has(x)));
  const manual={x:k('d','arrowright')-k('a','arrowleft')+(axis.x||0),y:k('s','arrowdown')-k('w','arrowup')+(axis.y||0),run:k('shift')||axis.run};
  if(manual.x||manual.y)ui.dest=null;
  if(!ui.dest)return manual;
  const t=ui.dest,p=game.s.explore||game.s.voyage||game.p,d=dist(t,p);
  if(game.s.explore){
    if(d<10){ui.dest=null;return {};}
    return {x:t.x-p.x,y:t.y-p.y};
  }
  if(game.s.voyage){
    if(d<37){ui.dest=null;return {};}
    return {x:t.x-p.x,y:t.y-p.y,run:manual.run};
  }
  if(t.guide){
    if(t.guide.id&&!game.visible(t.guide)){ui.dest=ui.pin=null;return {};}
    if(t.via){
      if(dist(p,t.via)>16)return {x:t.via.x-p.x,y:t.via.y-p.y,run:manual.run};
      t.via=null;
    }
    if(d<(t.guide.kind?game.reach(t.guide)*.74:BEACH_STOP)){
      ui.dest=null;
      ui.pin=null;
      const next=focusStep(game);
      if(ui.interaction(game))ui.toast(next.label+' · Nhấn E hoặc chạm nút bên dưới.');
      else if(t.guide.kind)ui.toast('Đã tới · '+game.prompt(t.guide)+(matchMedia('(pointer: coarse)').matches?' · Chạm nút bên dưới':' (E)'));
      else ui.toast(game.goal?.[0]==='pier'?'Đã tới bờ cát. Chọn Bến thuyền rồi Đặt tự động.':'Đã tới bờ cát. Chọn Ra khơi rồi Lặn từ bờ.');
      return {};
    }
  }
  if(t.kind&&!game.visible(t)){ui.dest=null;return {};}
  if(d<(t.kind?game.reach(t)*(t.kind==='animal'?.97:t.kind==='node'?.61:.81):6)){
    ui.dest=null;if(t.kind)game.interact(t);return {};
  }
  const x=t.x-p.x,y=t.y-p.y;
  if(shore(p.x+x/d*7,p.y+y/d*7)<0&&shore(p.x,p.y)<6){
    ui.dest=null;
    if(t.guide)ui.toast('Vướng bờ biển. Đi vòng trên đất liền theo dấu vàng.');
    else show('departure');
    return {};
  }
  return {x,y,run:manual.run};
}
function pause(){
  stopMoving();if(game){save();if(!ui.page)show('menu');}
  sound.ctx?.suspend();
}
window.addEventListener('blur',pause);
window.addEventListener('focus',()=>{if(game&&!sound.muted)sound.ctx?.resume();});
document.addEventListener('visibilitychange',()=>{if(document.hidden)pause();});
window.addEventListener('pagehide',()=>save());
window.addEventListener('resize',()=>{if(renderer){renderer.resize();if(game)renderer.frame(game,ui,0);}});
function loop(now){
  requestAnimationFrame(loop);
  const dt=Math.max(0,Math.min(.12,(now-last)*.001));last=now;
  if(!game){drawTitle(now);return;}
  if(ui.page||loading)return;
  const afloat=!!game.s.voyage,exploring=!!game.s.explore;
  const move=input();
  if(!game.events.some(ev=>ev.type==='panel'))game.tick(dt,move);
  handleEvents();
  if(afloat&&!game.s.voyage||exploring&&!game.s.explore)stopMoving();
  if(!exploring&&!afloat&&!ui.page&&game.moving&&shore(game.p.x,game.p.y)<9){
    const {x,y}=game.p;
    if(shore(x+(move.x||0)*16,y+(move.y||0)*16)<0&&game.s.time>(ui.coastAt||0)){
      ui.toast('Chọn Ra khơi (R) để lặn từ bờ hoặc tìm thuyền.');
      ui.coastAt=game.s.time+10;
    }
  }
  if(ui.pin&&(dist(game.p,ui.pin)<62||ui.pin.id&&!game.visible(ui.pin)))ui.pin=null;
  if(game.s.played-saveAt>15)save();
  if(!game.s.explore&&Math.random()<dt*.085&&!game.night)sound.play('bird');
  if(now-hudAt>130||game.fishing||exploring!==!!game.s.explore||afloat!==!!game.s.voyage){ui.hud(game);hudAt=now;}
  renderer.frame(game,ui,dt);
}
sound.muted=storage.get(SAVE+'.mute')==='1';ui.soundButtons(sound.muted);title();
requestAnimationFrame(loop);
if('requestIdleCallback' in window)requestIdleCallback(()=>prepare().catch(()=>{}),{timeout:1200});
else setTimeout(()=>prepare().catch(()=>{}),150);
