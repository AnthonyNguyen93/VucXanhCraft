import test from 'node:test';
import assert from 'node:assert/strict';
import { writeFileSync } from 'node:fs';
import { anchor, enterWild, wildAction, targetBelow, lootNear, wildExit } from '../src/expedition.js';
import { chooseLife, homeEvents, familySite } from '../src/family.js';
import { returnToPort } from '../src/sea.js';
import { WORKS, finishWork } from '../src/projects.js';
import { launch, VOYAGES } from '../src/sea.js';
import { focusStep, seaStep } from '../src/guide.js';
import { Game, amount } from '../src/game.js';
import { DAY, BUILD, TOOLS, RECIPES, CONTRACTS, UPGRADES, STORY } from '../src/data.js';
import { START, ISLANDS, dist, island, shore } from '../src/world.js';

// Inputs use the same rules as a live game. No item grants, character
// teleports, quest flags or direct clock edits. Timings exclude reading menus.
function route(full,continuous=false) {
  let g=new Game(),steps=0,distance=0,walking=0,working=0,rest=0,sailing=0;
  g.s.avatar=full?'man':'woman';
  const log=[], errors=[], seen=new Set();
  const inv=k=>amount(g.s.inv,k);
  function tick(input={}){
    if(++steps>190000)throw Error('time budget exceeded');
    const {x,y}=g.p;
    if(g.s.voyage)sailing+=.1;
    else if(g.work||g.fishing)working+=.1;
    else if(input.x||input.y)walking+=.1;
    else rest+=.1;
    if(!g.s.explore&&!g.s.voyage&&!g.work&&g.stat("spear")&&g.world.animals.some(a=>a.type==="boar"&&a.ready<=g.s.time&&dist(a,g.p)<135))g.attack();
    g.tick(.1,input);distance+=Math.hypot(g.p.x-x,g.p.y-y);
    if(g.p.water<28)g.quick('water');
    if(g.p.food<28)g.quick('food');
    if(g.p.hp<65)g.quick('hp');
    for(const ev of g.events.splice(0)){
      if(ev.type==='say')errors.push(ev.data);
      if(ev.type==='new')seen.add(ev.data);
    }
    if(g.s.rescues)throw Error('Rescue '+JSON.stringify([g.s.chapter,g.p,g.s.inv]));

  }
  function wait(seconds) {for(let j=0;j<Math.ceil(seconds*10);j++)tick();}
  const on=()=>island(g.p.x,g.p.y);
  function go(o,r=63) {
    assert.ok(o,'missing destination');
    const id=island(o.x,o.y);
    if(id!==on()){
      if(on()){
        const back=g.site('boat'+on());go(back);assert.ok(g.travel(back,0));
      }
      if(id){const pier=g.building('pier');go(pier);assert.ok(g.travel(pier,id));}
    }
    const [cx,cy]=ISLANDS[id];
    let via=false;
    for(let k=0;dist(g.p,o)>r;k++){
      if(k>1150)throw Error('cannot reach '+JSON.stringify([o,g.p,dist(g.p,o)]));
      if(via&&Math.hypot(g.p.x-cx,g.p.y-cy)<70)via=false;
      const x=(via?cx:o.x)-g.p.x,y=(via?cy:o.y)-g.p.y,d=Math.hypot(x,y);
      if(!via&&shore(g.p.x+18*x/d,g.p.y+18*y/d)<1){via=true;continue;}
      tick({x,y,run:!full&&g.p.energy>9});
    }
  }
  const near=(arr,filter)=>arr.filter(o=>filter(o)&&g.visible(o)).sort((a,b)=>dist(a,g.p)-dist(b,g.p))[0];
  function gather(type) {
    const fallback={wood:'wood',rock:'stone',cotton:'fiber',palm:'coco',fruit:'fruit'}[type];
    let o=near(g.world.nodes,n=>n.type===type&&island(n.x,n.y)===0);
    if(!o&&fallback){if(on())go(START);o=g.supply(fallback);}
    if(!o)throw Error('no nodes for '+type+JSON.stringify([g.s.chapter,g.s.time,g.s.inv,g.world.nodes.filter(n=>n.type===type).length]));
    go(o);
    if(g.pose?.strike)wait(.6);
    assert.ok(g.interact(o),'gather '+type);
    while(g.work)tick();
  }
  function fish(){
    const o=g.building('pier')||g.site('shoal');go(o);
    assert.ok(g.cast(o));
    while(g.float<g.fishing.center-.03)tick();
    assert.ok(g.reel());
  }
  function make(key) {
    const cost=TOOLS[key]?.[2]||RECIPES[key][3];
    stock(cost);assert.ok(g.craft(key),'craft '+key+' '+JSON.stringify(g.s.inv));
  }
  function stock(cost) {
    for(let guard=0;!g.can(cost);guard++){
      if(guard>150)throw Error('resource loop '+JSON.stringify(cost));
      const k=Object.keys(cost).find(x=>inv(x)<cost[x]);
      if(k==='meal')make('roast');
      else if(k==='water'){
        const o=g.site('spring');go(o);assert.ok(g.interact(o));wait(1);
      }else if(k==='fish')fish();
      else if(k==='crop')farm();
      else if(k==='meat')hunt();
      else if(RECIPES[k])make(k);
      else gather(({wood:g.stat('axe')?'wood':'stick',stone:g.stat('pick')?'rock':'pebble',fiber:'cotton',coco:'palm'})[k]||k);
    }
  }
  const stores=()=>{stock({water:7,fruit:9,herb:3});};
  function build(key) {
    stock(BUILD[key][3]);go(START,30);
    const site=key.startsWith('decor')?{x:3090,y:3020}:START;
    go(site);
    for(let y=site.y-300;y<=site.y+330;y+=20)for(let x=site.x-310;x<=site.x+320;x+=20){
      if(!g.location(key,x,y)){
        assert.ok(g.build(key,x,y),'build '+key);return;
      }
    }
    for(const point of [{x:2820,y:3180},{x:2050,y:3450},{x:3370,y:2980}]){
      go(point);const space=g.findSpace(key);
      if(space){assert.ok(g.build(key,space.x,space.y));return;}
    }
    throw Error('no free land for '+key);
  }
  function farm(){
    const plots=g.s.buildings.filter(o=>o.type==='plot');
    assert.ok(plots.length>0);
    stock({seed:plots.length,water:plots.length+1});
    for(const o of plots){
      go(o);assert.ok(g.garden(o));if(o.crop==='dry')assert.ok(g.garden(o));
    }
    for(const o of plots){
      if(continuous&&o.crop-g.s.time>24){
        while(o.crop-g.s.time>16)fish();
      }
      go(o);wait(Math.max(0,o.crop-g.s.time)+.3);assert.ok(g.garden(o));
    }
  }
  function hunt(){
    const o=near(g.world.animals,a=>a.type==='boar'&&a.hp>0);
    assert.ok(o);
    for(let k=0;o.hp>0&&k<90;k++){
      go(o,120);g.attack(o);tick();
    }
    assert.ok(o.hp<=0,'boar');
  }
  function give(){
    const c=g.story;
    stock(c.cost);
    const o=g.building(c.receiver)||g.site(c.receiver);
    go(o);if(!g.can(c.cost)){stock(c.cost);go(o);}
    assert.ok(g.deliver(o),'deliver '+c.receiver+' '+errors.slice(-3));
  }
  function solve(name,code){
    const o=g.building(name)||g.site(name);go(o);
    assert.ok(!g.solve(o,'000'));assert.ok(g.solve(o,code));
  }
  function upgrade(){
    stock(UPGRADES[g.s.level]);go(g.building('home'));assert.ok(g.upgrade());
  }
  function visit(id){const o=g.site(id);go(o);assert.ok(g.interact(o));}
  function job(id,k){const o=g.site(id);go(o);g.collect(o);assert.ok(g.job(o,k));}
  function side(i){
    const [,id,cost]=CONTRACTS[i];
    stock(cost);const o=g.site(id);go(o);assert.ok(g.contract(o,i));
  }
  function excursion(i) {
    stock({water:4,fruit:6});
    const pier=g.building('pier');go(pier);
    assert.ok(launch(g,pier,i));
    let saved=false;
    for(let k=0;g.s.voyage&&k<4500;k++){
      const b=g.s.voyage,goal=g.chart.marks[b.index];
      if(!saved&&b.index===2){g=new Game(g.snapshot());saved=true;continue;}
      const dx=goal.x-b.x,dy=goal.y-b.y;
      const a=Math.atan2(dy,dx);
      let best=-Infinity,heading=0;
      for(let j=-10;j<=10;j++){
        const angle=a+j*.16,x=Math.cos(angle),y=Math.sin(angle);
        let score=Math.cos(angle-a)*280;
        for(const reef of g.chart.reefs){
          const u=reef.x-b.x,v=reef.y-b.y;
          const dot=x*u+y*v;
          if(dot<=0||dot>Math.min(253,Math.hypot(dx,dy)))continue;
          const separation=Math.abs(x*v-y*u);
          if(separation<reef.r+49)score-=(reef.r+49-separation)*(290-dot)*.13;
        }
        if(score>best){best=score;heading=angle;}
      }
      tick({x:Math.cos(heading),y:Math.sin(heading)});
    }
    assert.ok(g.s.runs[i],'failed voyage '+i+' '+JSON.stringify(g.s.voyage));
  }
  function restorePlace(i){
    const cost=WORKS[i][6];
    stock(cost);
    const o=g.site('work'+i);
    go(o);
    if(!g.can(cost)){stock(cost);go(o);}
    assert.ok(finishWork(g,o),'restore site '+i);
    assert.ok(finishWork(g,o));
    assert.ok(!finishWork(g,o));
  }
  // A second endurance profile keeps trading, gathering and building
  // during the portions of the day left after the main and side quests.
  let activity=0;
  function villageDay(i) {
    const before=g.s.time;
    const ready=Object.keys(BUILD).filter(k=>k.startsWith('decor')&&!g.stat(k)&&!g.requires(k));
    if(ready.length)build(ready[0]);
    else if(i>=3&&activity%12===0&&g.s.time%DAY<255)excursion((activity/12)%(i-2));
    else if(i>=4&&activity%11===0&&g.s.time%DAY<320)farm();
    else if(i>=2&&activity%7===0){
      fish();
      if(g.can({fish:3})){go(g.building('pier'));assert.ok(g.trade(g.building('pier'),1));}
    }else if(i>=6&&activity%8===0){
      if(g.p.hp<75)stock({herb:6});
      hunt();
    }else{
      const list=['fruit','wood','cotton','pebble','herb','palm','stick','bamboo','banana','shell'];
      const kind=list[activity%list.length];
      stock({fruit:6,water:3});
      const choices=g.world.nodes.filter(n=>n.type===kind&&island(n.x,n.y)===0&&n.y>2580&&g.visible(n));
      const target=choices[activity%choices.length];
      if(target){go(target);assert.ok(g.interact(target));while(g.work)tick();}
      else gather('cotton');
    }
    activity++;
    if(before===g.s.time)tick();
  }
  const capture=name=>{if(process.env.HOANG_CAPTURE&&full&&!continuous)writeFileSync(process.env.HOANG_CAPTURE+'/'+name+'.json',g.snapshot());};
  function adventure(i){
    if(i===4){go(g.site('hill'));assert.ok(g.equip('spear'));}
    else{
      const pier=g.building('pier');go(pier,12);
      if(i){
        capture('pier'+i);
        assert.ok(launch(g,pier,0));g.s.voyage.route=i;
        for(let j=0;j<18;j++)tick({x:1,y:-1});
        assert.ok(anchor(g,true));
      }
    }
    const boat=g.s.voyage,position=boat&&[boat.x,boat.y,boat.index];
    capture('ready'+i);
    assert.ok(enterWild(g,i),'enter '+i);
    const before=g.s.played;
    for(let j=0;g.s.explore&&j<650;j++){
      if(j===29)g=new Game(g.snapshot());
      const d=g.s.explore,a=d.foe,goal=targetBelow(g);
      if(a.hp&&a.phase!=='idle'){
        if(a.phase==='charge')wildAction(g,'dash');
        if(Math.hypot(a.x-d.x,a.y-d.y)<185||i!==4)wildAction(g,'fire');
      }else if(lootNear(d)?.id===goal?.id)wildAction(g,'take');
      else if(i!==4&&!d.auto)wildAction(g,'target');
      if(!a.hp&&d.loot.includes('story')&&(i!==3||d.loot.includes('mate'))){
        if(Math.hypot(d.x-250,d.y)<66){assert.ok(wildAction(g,'take'));break;}
        d.auto='exit';
      }
      tick();
    }
    assert.equal(g.s.explore,null,'return from '+i);
    assert.ok(g.s.played>before);
    if(boat){
      const b=g.s.voyage;assert.deepEqual([b.x,b.y,b.index],position);assert.ok(b.anchored);
      assert.ok(anchor(g,false));returnToPort(g);
    }
    assert.equal(g.stat('retry:'+i),0);
  }
  function event(key,option=0){
    assert.equal(g.goal?.[0],key);
    const ev=homeEvents[key];
    if(ev.cost)stock(ev.cost);
    go(familySite(g,key));capture(key);
    if(key==='irrigate'){
      for(const n of [0,2,3,3,4,4,4,6,8])chooseLife(g,key,n);
    }else if(ev.pattern){for(const x of ev.pattern)chooseLife(g,key,x);}
    else assert.ok(chooseLife(g,key,option));
    assert.equal(g.stat(key),1);
  }
  const chapters=[
    ()=>{visit('wreck');make('axe');build('home');build('fire');},
    ()=>{visit('spring');build('bench');give();make('rod');},
    ()=>{build('pier');while(g.stat('catch')<5)fish();while(g.stat('make:roast')<4)make('roast');give();},
    ()=>{make('spear');give();build('tank');build('plot');build('plot');adventure(0);},
    ()=>{farm();farm();build('kitchen');make('stew');make('stew');upgrade();make('mask');make('fins');},
    ()=>{make('pick');while(g.stat('mine')<6)gather('ore');build('kiln');while(g.stat('make:bar')<10)make('bar');make('drill');make('air');make('speargun');},
    ()=>{while(g.stat('make:tonic')<4)make('tonic');hunt();hunt();hunt();build('tower');give();adventure(4);},
    ()=>{solve('hill','273');make('bronze');build('mill');build('store');},
    ()=>{build('radio');solve('radio','312');adventure(1);build('cabin');give();},
    ()=>{solve('light','8421');while(g.stat('make:lens')<3)make('lens');give();},
    ()=>{for(let i=0;i<3;i++)visit('buoy'+i);give();},
    ()=>{upgrade();make('coat');for(const o of g.s.buildings.filter(b=>b.damage)){
      stock({wood:4,stone:3,rope:1});go(o);assert.ok(g.repair(o));
    }give();},
    ()=>{solve('hill','810');adventure(2);while(g.stat('make:wire')<18)make('wire');give();build('cabin');},
    ()=>{build('plot');build('plot');while(g.stat('harvest')<12)farm();while(g.stat('catch')<14)fish();give();},
    ()=>{
      give();
      if(process.env.HOANG_CAPTURE&&full&&!continuous)writeFileSync(process.env.HOANG_CAPTURE+'/beacon.json',g.snapshot());
      assert.ok(g.end(g.site('light'),full?'stay':'sail'));
    },
    ()=>{event('album');event('date',+full);},
    ()=>{event('gardenDate');event('irrigate');event('picnic');event('duet');},
    ()=>{event('promise',+full);adventure(3);make('rings');event('proposal');},
    ()=>{event('venue',+full);event('feastDay');event('wedding');},
    ()=>{make('cradle');event('lullaby');assert.equal(g.stat('child'),0);event('child',+full);},
  ];
  for(let i=0;i<chapters.length;i++){
    assert.equal(g.s.chapter,i);
    for(const step of [focusStep(g),seaStep(g)]){
      assert.ok(step.label&&step.detail&&step.action,'missing guide at chapter '+(i+1));
      if(step.target)assert.equal(island(step.target.x,step.target.y),on(),'route through local dock first');
      if(step.action.startsWith('focus ')){
        const key=step.action.slice(6);
        assert.ok(BUILD[key]||TOOLS[key]||RECIPES[key]);
      }
    }
    const start=g.s.time;
    if(i>0)stores();
    if(g.stat('bay')&&i!==11)job('bay',i%3);
    if(g.stat('mai'))job('mai',(i+1)%3);
    if(full&&i<=14){
      if(i>=1)restorePlace(i-1);
      if(i>=3)excursion(i-3);
    }
    chapters[i]();
    assert.equal(g.s.done,true,'unfinished '+i+' '+JSON.stringify(g.goal));
    if(full) {
      if(i===1)make('pack');
      if(i===5){make('boots');make('hook');make('harpoon');}
      if(i>=4&&i<=11)side(i-4);
      for(const [n,day] of [0,1,4,5,6,7,8,9,10,11,12,13].entries())if(day===i)visit('note'+n);
      if(i>0&&i<14)stores();
    }
    if(full&&i===14)restorePlace(14);
    if(i<19)go(g.building('home'));
    log.push(Math.round(g.s.time-start));
    if(process.env.HOANG_CAPTURE&&full&&!continuous)writeFileSync(process.env.HOANG_CAPTURE+'/day'+(i+1)+'.json',g.snapshot());
    g=new Game(g.snapshot());
    if(i!==19){
      if(full&&i<14)while(g.s.chapter===i)continuous?villageDay(i):tick();
      else assert.ok(g.sleep());
    }
  }
  if(full) {
    if(continuous){
      while(walking+working+sailing<7200)villageDay(14);
    }else while(g.s.time<7200)tick();
    if(continuous){
      assert.ok(walking+working+sailing>=7200,'active '+(walking+working+sailing));
      assert.ok(g.s.played>=7200);
      assert.ok(g.s.buildings.filter(b=>b.type.startsWith('decor')).length===8);
    }
    assert.equal(Object.keys(g.s.projects).length,WORKS.length);
    assert.equal(Object.keys(g.s.runs).length,VOYAGES.length);
    assert.equal(g.s.notes.length,12);assert.equal(g.s.orders.length,8);assert.equal(g.s.ending,'stay');
  }else assert.equal(g.s.ending,'sail');
  assert.equal(g.s.chapter,STORY.length-1);
  assert.equal(g.stat('child'),1);assert.equal(g.stat('wedding'),1);
  assert.equal(g.s.family.baby,full?'Hải Đăng':'Bình An');
  assert.ok(!g.s.rescues);
  assert.ok(Object.values(g.s.inv).every(n=>n>=0));
  console.log({full,continuous,seconds:Math.round(steps/10),elapsed:Math.round(g.s.time),travel:Math.round(distance/10),
    walking:Math.round(walking),working:Math.round(working),sailing:Math.round(sailing),rest:Math.round(rest),log,gather:g.stat('gather'),buildings:g.s.buildings.length});
}
test('20 chapters, underwater expeditions, wedding and baby, full tides, all letters and side orders',()=>route(true));
test('alternate role, beacon choice, venue and child name',()=>route(false));
test('two hours of continuous survival with settlement expansion, trade and repeated expeditions',()=>route(true,true));
