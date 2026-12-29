import test from 'node:test';
import assert from 'node:assert/strict';
import { Game } from '../src/game.js';
import { UI } from '../src/ui.js';
import { BUILD, DAY, STORY, TOOL_ART, TOOLS, WEAPONS } from '../src/data.js';
import { focusStep, seaStep, BERTH, BEACH_STOP, inlandTurn } from '../src/guide.js';
import { island, NODES, shore } from '../src/world.js';

function approach(g,o,dx=0){
  g.p.x=o.x-dx;g.p.y=o.y;
}
function advance(g,seconds){
  for(let i=0;i<Math.round(seconds*100);i++)g.tick(.01);
}
function place(g,key){
  g.give(BUILD[key][3]);
  const pos=g.findSpace(key);
  assert.ok(pos,key);assert.ok(g.build(key,pos.x,pos.y));
  return g.building(key);
}
function target(g,type,distance){
  const a=g.world.animals.find(o=>o.type===type);
  Object.assign(a,{x:g.p.x+distance,y:g.p.y,wait:5,rest:true,phase:'walk'});
  return a;
}

test('a new player gets a real resource, recipe, building and sleep prompt in turn',()=>{
  const g=new Game(),wreck=g.site('wreck');
  assert.equal(seaStep(g).action,'pin wreck');
  approach(g,wreck);assert.equal(focusStep(g).action,'use wreck');g.interact(wreck);
  const stone=focusStep(g).target;
  assert.equal(stone.type,'pebble');
  assert.match(focusStep(g).detail,/Đi tới/);
  approach(g,stone);
  assert.doesNotMatch(focusStep(g).detail,/Đi tới/);
  assert.ok(focusStep(g).detail.includes(g.prompt(stone)));
  assert.ok(g.interact(stone));assert.equal(g.work.kind,'lift');
  advance(g,.9);assert.equal(focusStep(g).action,'focus axe');
  assert.ok(g.craft('axe'));g.give(BUILD.home[3]);
  assert.equal(focusStep(g).action,'focus home');
  const home=place(g,'home');assert.equal(g.pose.kind,'hammer');
  place(g,'fire');assert.equal(seaStep(g).target,home);
  approach(g,home);assert.ok(g.sleep());
  assert.equal(focusStep(g).target,g.site('spring'));
});

test('a completed handoff replaces the request in the journal without a second toast',()=>{
  for(const chapter of [1,3]){
    const g=new Game();g.s.chapter=chapter;g.s.time=chapter*DAY;
    const ch=g.story,person=g.site(ch.receiver);
    const journal=()=>UI.prototype.journal(g,0);
    assert.ok(journal().includes(ch.text));assert.equal(journal().includes(ch.reply.journal),false);
    approach(g,person);g.give(ch.cost);g.events.length=0;
    assert.ok(g.deliver(person));
    assert.ok(journal().includes(ch.reply.journal));assert.equal(journal().includes(ch.text),false);
    assert.equal(g.events.some(e=>e.type==='say'),false);
  }
});

test('ready materials lead to a beach, fishing, cooking, sail, first crossing, Mai and return',()=>{
  const g=new Game();place(g,'home');place(g,'bench');place(g,'fire');
  g.s.time=DAY*2;g.s.chapter=2;g.s.count.bay=1;g.s.tools.rod=true;
  approach(g,g.site('spring'));g.give(BUILD.pier[3]);
  assert.equal(seaStep(g).target,BERTH);
  approach(g,BERTH);
  assert.equal(seaStep(g).action,'focus pier');
  const pier=place(g,'pier');approach(g,pier);
  assert.equal(seaStep(g).target,pier);assert.equal(g.travel(pier,1),false);
  for(let i=0;i<5;i++){
    assert.ok(g.cast(pier));
    const f=g.fishing;advance(g,f.wait+f.center/f.speed);assert.ok(g.reel());
  }
  g.give({wood:4});assert.equal(focusStep(g).action,'focus roast');
  for(let i=0;i<4;i++)assert.ok(g.craft('roast'));
  g.give({cloth:4,rope:3});
  assert.equal(focusStep(g).action,'focus sail');
  assert.ok(g.craft('sail'));assert.equal(seaStep(g).target,g.site('spring'));
  g.give({water:3});assert.ok(g.deliver(pier));
  assert.equal(focusStep(g).target,pier);assert.equal(seaStep(g).action,'use '+pier.id);
  assert.equal(focusStep(g).pierAction,'sail 1');
  const pierPanel=UI.prototype.site(g,pier);
  assert.match(pierPanel,/data-do="sail 1" class="primary"/);
  assert.equal((pierPanel.match(/class="primary"/g)||[]).length,1);
  assert.equal(g.travel(pier,2),false);
  assert.ok(g.travel(pier,1));assert.equal(g.day,4);assert.equal(g.s.chapter,3);
  assert.equal(island(g.p.x,g.p.y),1);
  assert.equal(focusStep(g).target.type,'herb');
  g.give(STORY[3].cost);const mai=g.site('mai');
  assert.equal(focusStep(g).target,mai);
  approach(g,mai);assert.ok(g.deliver(mai));assert.equal(g.stat('mai'),1);
  assert.equal(focusStep(g).target,g.site('boat1'),'lead back before remote spear crafting');
  g.give(TOOLS.spear[2]);assert.ok(g.craft('spear'));
  const back=g.site('boat1');
  assert.equal(focusStep(g).target,back);assert.equal(seaStep(g).target,back);
  approach(g,back);assert.ok(g.travel(back,0));assert.ok(g.closeTo(pier));
  assert.equal(g.day,4);assert.equal(g.s.chapter,3);
  assert.ok(new Game(g.snapshot()).stat('mai'));
});

test('gathering checks tools and emits exactly one impact per swing, drink and food use different poses',()=>{
  const g=new Game(),tree=g.byId('n11');
  assert.equal(g.supply('coco'),undefined);
  g.s.tools.axe=true;assert.equal(g.supply('coco').type,'palm');
  approach(g,tree,60);assert.ok(g.interact(tree));
  const {cycles,time,kind}=g.work;assert.equal(kind,'axe');advance(g,time-.1);
  assert.equal(g.s.inv.wood,undefined);
  assert.equal(g.events.filter(e=>e.type==='chips').length,cycles);
  advance(g,.2);assert.equal(g.s.inv.wood,NODES.wood[4].wood);
  g.give({water:1});g.quick('water');assert.equal(g.pose.kind,'drink');
  advance(g,1.3);assert.equal(g.pose,null);g.quick('food');assert.equal(g.pose.kind,'eat');
});

test('no bare-handed damage or unearned weapons, crafted weapons have distinct art and survive migration',()=>{
  const g=new Game(),a=target(g,'boar',70),hp=a.hp;
  assert.equal(g.interact(a),false);assert.equal(g.attack(),false);
  advance(g,.3);assert.equal(a.hp,hp);
  const names=Object.keys(WEAPONS);
  assert.equal(new Set(names.map(k=>TOOL_ART[k])).size,4);
  assert.equal(new Set(names.map(k=>WEAPONS[k].row)).size,4);
  for(const key of names){
    assert.equal(g.equip(key),false);
    const [,,cost,,req]=TOOLS[key];
    g.give(cost);
    if(req&&!g.stat(req)){
      assert.equal(g.craft(key),false);
      if(req==='kiln')g.s.tools.pick=true;
      place(g,req);
    }
    const before={...g.s.inv};
    assert.ok(g.craft(key));assert.equal(g.s.weapon,key);
    for(const [k,n] of Object.entries(cost))assert.equal(g.s.inv[k],before[k]-n);
    assert.equal(g.craft(key),false);
  }
  g.equip('bow');assert.equal(new Game(g.snapshot()).s.weapon,'bow');
  const old=JSON.parse(g.snapshot());delete old.state.weapon;
  assert.equal(new Game(JSON.stringify(old)).s.weapon,'harpoon');
  delete old.state.tools.harpoon;assert.equal(new Game(JSON.stringify(old)).s.weapon,'spear');
});

test('blade harvests bamboo before axe and sweeps nearby enemies only',()=>{
  const g=new Game(),bamboo=g.world.nodes.find(n=>n.type==='bamboo');
  approach(g,bamboo,60);assert.equal(g.interact(bamboo),false);
  g.give(TOOLS.blade[2]);assert.ok(g.craft('blade'));assert.ok(g.interact(bamboo));
  assert.equal(g.work.kind,'blade');advance(g,1.5);
  assert.equal(g.s.inv.fiber,NODES.bamboo[4].fiber+3);
  const boar=target(g,'boar',85);
  const second=g.world.animals.find(a=>a.type==='boar'&&a!==boar);
  Object.assign(second,{x:g.p.x-70,y:g.p.y});
  const far=target(g,'deer',210);
  assert.ok(g.attack(boar));advance(g,.3);
  assert.equal(boar.hp,6);assert.equal(second.hp,6);assert.equal(far.hp,4);
});

test('spear and trident hit on the thrust, interrupt charges and respect cooldown and stamina',()=>{
  for(const key of ['spear','harpoon']){
    const g=new Game(),a=target(g,'boar',118);
    g.s.tools[key]=true;g.equip(key);advance(g,.1);
    assert.equal(a.phase,'aim');g.p.energy=1;assert.equal(g.attack(a),false);
    g.p.energy=100;assert.ok(g.attack(a));assert.equal(g.attack(a),false);
    advance(g,.21);assert.equal(a.hp,8);
    advance(g,.16);assert.equal(a.hp,key==='spear'?3:2);
    assert.equal(a.phase,'tired');assert.equal(g.p.hp,100);
    assert.equal(g.events.filter(e=>e.type==='impact').length,1);
    advance(g,.5);assert.ok(g.attack(a));advance(g,.42);assert.equal(g.stat('boar'),1);
    assert.equal(g.attack(a),false);
  }
});

test('bow fires at distant deer, hits after release, is weaker on boars and can be cancelled',()=>{
  const g=new Game(),deer=target(g,'deer',406);
  g.s.tools.bow=true;g.equip('bow');assert.equal(g.attack(deer),false);
  deer.x=g.p.x+300;assert.ok(g.attack(deer));
  advance(g,.7);assert.equal(deer.hp,4);advance(g,.09);assert.equal(g.stat('deer'),1);
  advance(g,.4);const a=target(g,'boar',300);
  assert.ok(g.attack(a));assert.ok(g.dodge());advance(g,1.15);assert.equal(a.hp,8);
  assert.ok(g.attack(a));advance(g,.8);assert.equal(a.hp,6);
});

test('prepare exactly what the pier, sail and campfire require, including a partially stocked bag',()=>{
  const g=new Game();place(g,'home');place(g,'bench');place(g,'fire');
  g.s.chapter=2;g.s.count.bay=1;g.s.tools.rod=true;
  g.give({wood:18,rope:1,fiber:8});
  assert.match(focusStep(g).detail,/1 sợi.+Bện dây ×3/);
  g.give({fiber:1});
  const parts=focusStep(g);
  assert.equal(parts.action,'focus rope');assert.equal(parts.batch,3);
  assert.deepEqual(parts.total,{fiber:9});
  assert.ok(g.craft('rope',parts.batch));assert.equal(g.s.inv.rope,4);
  g.give({cloth:1});
  const pos=g.findSpace('pier');assert.ok(g.build('pier',pos.x,pos.y));
  g.bump('catch',5);g.give({fish:5,wood:5});
  assert.equal(focusStep(g).batch,4);assert.ok(g.craft('roast',4));
  assert.equal(g.s.inv.meal,4);assert.equal(g.s.inv.fish,1);
  g.give({fiber:25,cloth:2});
  const cloth=focusStep(g);
  assert.equal(cloth.purpose,'May buồm');assert.equal(cloth.batch,2);
  assert.ok(g.craft('cloth',cloth.batch));assert.equal(g.s.inv.cloth,4);
  assert.equal(focusStep(g).batch,3);assert.ok(g.craft('rope',3));
  assert.equal(focusStep(g).action,'focus sail');
  for(const count of [0,1.5,6,'2',Infinity])assert.equal(g.craft('rope',count),false);
});

test('an unarmed survivor never gets a hunt prompt in place of a nearby pickup',()=>{
  const g=new Game();target(g,'crab',12);
  assert.equal(g.nearby().type,'stick');
  assert.ok(!g.attack());
});

test('the walking guide stays on land when a straight line crosses a bay',()=>{
  const g=new Game(),start=g.byId('n378'),end=g.byId('n37');
  const turn=inlandTurn(start,end);
  assert.ok(turn);
  for(const [a,b] of [[start,turn],[turn,end]]){
    for(let i=0;i<=100;i++){
      const t=i/100;
      assert.ok(shore(a.x+(b.x-a.x)*t,a.y+(b.y-a.y)*t)>1);
    }
  }
  assert.equal(inlandTurn(g.p,g.site('wreck')),null);
});

test('walking to the shallows enables a shore dive for every arrival direction',()=>{
  const g=new Game();
  g.s.chapter=3;
  g.s.count.mai=1;
  g.s.tools.spear=true;
  g.s.buildings.push({type:'tank'},{type:'plot'},{type:'plot'});
  assert.equal(g.goal[0],'shell');
  for(let degrees=0;degrees<360;degrees++){
    const angle=degrees*Math.PI/180;
    g.p.x=BERTH.x+BEACH_STOP*Math.cos(angle);
    g.p.y=BERTH.y+BEACH_STOP*Math.sin(angle);
    assert.ok(shore(g.p.x,g.p.y)>6);
    assert.equal(focusStep(g).action,'dive 0','arrival at '+degrees+'°');
    assert.equal(UI.prototype.interaction(g),'dive 0');
  }
});

test('at the pier, only the active sailing, fishing or delivery action is highlighted',()=>{
  const g=new Game();
  const pier={kind:'building',type:'pier',name:'Bến thuyền',id:'p',x:BERTH.x,y:BERTH.y,size:120};
  g.s.buildings.push(pier);approach(g,pier);
  Object.assign(g.s.count,{boat:1,mai:1,tune:1,radio:1});
  g.s.buildings.push({type:'radio'});
  Object.assign(g.s.tools,{mask:true,fins:true,air:true,speargun:true});
  const only=action=>{
    const html=UI.prototype.site(g,pier);
    const hot=Array.from(html.matchAll(/data-do="([^"]+)" class="primary"/g),m=>m[1]);
    assert.deepEqual(hot,[action]);
  };
  g.s.chapter=8;
  only('expedition 1');
  assert.equal(UI.prototype.interaction(g),'expedition 1');
  assert.match(UI.prototype.site(g,pier),/data-do="deliver"[^>]*disabled/);
  g.s.chapter=9;
  only('sail 2');
  assert.equal(seaStep(g).pierAction,'sail 2');
  g.s.chapter=13;g.s.count.harvest=12;
  for(let i=0;i<4;i++)g.s.buildings.push({type:'plot'});
  only('cast');
  g.s.count.catch=14;g.give(g.story.cost);
  only('deliver');
});

test('the plot and the journal both let time run again instead of waiting inside a paused menu',()=>{
  const g=new Game();g.s.chapter=4;
  const plot={type:'plot',kind:'building',name:'Vườn rau',id:'bed',crop:69,x:g.p.x,y:g.p.y,size:90};
  g.s.buildings.push(plot);
  for(const html of [UI.prototype.journal(g,0),UI.prototype.site(g,plot)]){
    assert.match(html,/Đóng bảng để rau lớn/);
    assert.doesNotMatch(html,/data-do="garden"/);
  }
  g.s.time=70;
  assert.match(UI.prototype.site(g,plot),/Thu hoạch/);
  assert.match(focusStep(g).label,/Thu hoạch/);
});

test('visible code riddles can be solved from the clue text alone',async()=>{
  const {solveClue}=await import('../tools/family-journey.mjs');
  const {PUZZLES}=await import('../src/data.js');
  for(const [title,clue,answer] of Object.values(PUZZLES))assert.equal(solveClue(clue),answer,title);
});

test('rescue advice follows the last hit or depleted meter, including a boar near an empty flask',async()=>{
  const {rescueMessage}=await import('../src/ui.js');
  for(const cause of ['food','water','boar']){
    const g=new Game();
    g.p.hp=.05;
    if(cause==='boar'){g.p.water=.01;g.hurt(23);}
    else g.p[cause]=0;
    g.tick(.1);
    assert.equal(g.events.find(e=>e.type==='rescue')?.data,cause);
    assert.equal(g.s.rescues,1);
  }
  assert.match(rescueMessage('boar','spear'),/Đỡ ngay/);
  assert.match(rescueMessage('boar','bow'),/Né sang bên/);
  assert.match(rescueMessage('water'),/Suối/);
  assert.match(rescueMessage('food'),/nhấn 1/);
});

test('Chrome can verify the actual uppercase wedding heading and the named child',async()=>{
  const {verifyWedding,verifyEnding}=await import('../tools/family-journey.mjs');
  verifyWedding('Ngày thành hôn MAI VÀ AN · BẾN THUYỀN · TRAO NHẪN DƯỚI NGỌN ĐÈN');
  assert.throws(()=>verifyWedding('Ngày thành hôn KHÔI VÀ AN'));
  const text='Vạch chì đầu tiên ĐÃ PHÁ ĐẢO · 20 CHƯƠNG Chào con, Bình An! An và Mai cưới nhau ở Bến thuyền.';
  verifyEnding(text);
  assert.throws(()=>verifyEnding(text.replace('Bình An','Hải Đăng')));
  assert.throws(()=>verifyEnding(text.replace('Mai','Khôi')));
});
