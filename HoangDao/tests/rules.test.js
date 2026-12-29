import assert from 'node:assert/strict';
import test from 'node:test';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import { Game } from '../src/game.js';
import { sources } from '../src/render.js';
import { DAY, STORY, ITEMS, RECIPES, TOOLS, BUILD } from '../src/data.js';
import { chart, WATER_SIZE, VOYAGES, launch } from '../src/sea.js';
import { START, shore, dist } from '../src/world.js';

function advance(g,seconds,fps=30,input={}){
  for(let i=0;i<Math.round(seconds*fps);i++)g.tick(1/fps,input);
}
test('all map objects above water, reproducible map and reef clearance',()=>{
  const a=new Game(),b=new Game();
  assert.deepEqual(a.world.nodes,b.world.nodes);
  assert.ok(a.world.nodes.length>=200&&a.world.nodes.length<300);
  assert.ok(a.world.decor.length<=95);
  assert.equal(a.world.nodes.filter(n=>dist(n,START)<460).length,9);
  assert.equal(new Set(a.world.nodes.map(n=>n.id)).size,a.world.nodes.length);
  for(const o of a.objects)assert.ok(shore(o.x,o.y)>0,o.id);
  for(const i of VOYAGES.keys()){
    const {marks,reefs,boxes}=chart(i);
    assert.deepEqual(chart(i),{marks,reefs,boxes,wind:chart(i).wind});
    for(const m of marks){
      assert.ok(m.x>0&&m.y>0&&m.x<WATER_SIZE&&m.y<WATER_SIZE);
      assert.ok(reefs.every(r=>dist(r,m)>190));
    }
  }
});
test('all goals and recipes have item names and positive ingredient amounts',()=>{
  const costs=[...STORY.map(c=>c.cost),...Object.values(RECIPES).map(r=>r[3]),
    ...Object.values(BUILD).map(b=>b[3]),...Object.values(TOOLS).map(t=>t[2])];
  for(const cost of costs.filter(Boolean))for(const [k,n] of Object.entries(cost))assert.ok(ITEMS[k]&&n>0);
  for(const [,key] of Object.values(RECIPES))assert.ok(ITEMS[key]);
});
test('collect with E, interrupt by moving, regrow and do not double collect',()=>{
  const g=new Game(),o=g.nearby();
  assert.equal(o.type,'stick');
  assert.ok(g.interact());assert.ok(!g.interact());
  g.tick(.1,{x:1});assert.ok(!g.work);assert.ok(!g.s.inv.wood);
  assert.ok(g.interact(o));advance(g,.65);assert.ok(g.work);advance(g,.3);assert.equal(g.s.inv.wood,3);
  assert.ok(!g.interact(o));assert.ok(!g.visible(o));advance(g,106,10);assert.ok(g.visible(o));
});
test('failed payments, duplicate tools and invalid batches leave inventory intact',()=>{
  const g=new Game();g.s.inv={wood:5,fiber:3,stone:3};
  assert.ok(!g.craft('pick'));assert.ok(!g.craft('rope',-1));assert.ok(!g.craft('rope',5));
  assert.ok(g.craft('axe'));assert.ok(!g.craft('axe'));
  assert.deepEqual(g.s.inv,{wood:2,fiber:1,stone:0});
});
test('shore bounds and vitals agree at different frame rates',()=>{
  for(const fps of [10,30,60,120]){
    const g=new Game();advance(g,15,fps,{x:0,y:1});
    assert.ok(shore(g.p.x,g.p.y)>=0&&shore(g.p.x,g.p.y)<16);
    assert.ok(Math.abs(g.p.food-(86-15*.093))<.001);
    assert.ok(Math.abs(g.p.water-(81-15*.132))<.001);
  }
});
test('place, relocate and upgrade a single shelter without duplicate charges',()=>{
  const g=new Game();g.s.inv={wood:55,stone:50,rope:6,cloth:6,fiber:25};
  assert.ok(!g.build('home',0,0));assert.ok(!g.build('pier',START.x,START.y));
  const {x,y}=g.findSpace('home');assert.ok(g.build('home',x,y));
  const home=g.building('home'),before={...g.s.inv};
  assert.ok(!g.build('home',x,y));assert.ok(!g.build('fire',x,y));
  assert.ok(!g.build('home',x+600,y,home));
  assert.ok(g.build('home',START.x,START.y,home));assert.deepEqual(g.s.inv,before);
  assert.ok(g.upgrade());assert.equal(g.s.level,1);
  assert.ok(!g.sleep());assert.equal(g.day,1);
  assert.equal(new Game(g.snapshot()).building('home').frame,1);
});
test('gardening handles rain, harvest exactly once, and water collection never underflows',()=>{
  const g=new Game();g.s.count.mai=1;g.s.inv={wood:30,fiber:15,rope:4,stone:20,seed:3};
  assert.ok(g.build('plot',START.x,START.y));
  const garden=g.building('plot');
  g.s.time=DAY+130;assert.ok(g.garden(garden));advance(g,.2);
  assert.equal(typeof garden.crop,'number');assert.ok(!g.garden(garden));
  advance(g,70,10);assert.ok(g.garden(garden));assert.equal(g.s.inv.crop,5);
  assert.ok(g.garden(garden));assert.equal(g.s.inv.crop,5);
  const pt=g.findSpace('tank');assert.ok(g.build('tank',pt.x,pt.y));
  Object.assign(g.p,pt);const tank=g.building('tank');
  assert.ok(g.pour(tank));assert.ok(!g.pour(tank));assert.equal(g.s.inv.water,3);
});
test('fishing requires a rod and releases controls on failure and timeout',()=>{
  const g=new Game(),o=g.site('shoal');g.p.x=o.x;g.p.y=o.y;
  assert.ok(!g.cast(o));g.s.tools.rod=true;
  assert.ok(g.cast(o));assert.ok(!g.reel());assert.ok(g.cast(o));advance(g,9,20);
  assert.ok(!g.fishing);assert.equal(g.stat('catch'),0);
  assert.ok(g.cast(o));while(g.float<g.fishing.center)g.tick(.01);
  assert.ok(g.reel());assert.equal(g.stat('catch'),1);
});
test('boar warning, charge, invulnerability and recovery after starvation',()=>{
  const g=new Game(),a=g.world.animals.find(o=>o.type==='boar');
  g.p.x=a.x+130;g.p.y=a.y;
  g.tick(.1);assert.equal(a.phase,'aim');assert.equal(g.p.hp,100);
  advance(g,1.45);assert.ok(g.p.hp<100);const hp=g.p.hp;
  g.hurt(50);assert.equal(g.p.hp,hp);
  g.p.food=0;g.p.hp=.06;g.tick(.1);assert.equal(g.s.rescues,1);
  assert.equal(dist(START,g.p),0);assert.ok(g.p.water>0&&g.p.hp>0);
  assert.ok(g.dodge());assert.ok(!g.dodge());
});
test('storm is repairable, fires once and leaves boat and workshop usable',()=>{
  const g=new Game();g.s.chapter=10;g.s.done=true;g.s.after=11;g.s.time=DAY*11;
  for(const type of ['bench','mill','tank','pier','tower','cabin'])g.s.buildings.push({type,...START,size:100});
  g.checkStory();assert.equal(g.weather,'Bão');
  assert.equal(g.s.buildings.filter(o=>o.damage).length,4);
  assert.ok(!g.building('pier').damage&&!g.building('bench').damage);
  g.s.inv={wood:16,stone:12,rope:4};
  for(const o of g.s.buildings.filter(o=>o.damage)){assert.ok(g.repair(o));assert.ok(!g.repair(o));}
  g.checkStory();assert.equal(g.stat('repair'),4);
});
test('shipwreck at sea returns to port and cannot bypass voyage gates',()=>{
  const g=new Game();g.s.count.bay=1;g.s.inv={wood:40,rope:12,cloth:4};
  const pt=g.findSpace('pier');assert.ok(g.build('pier',pt.x,pt.y));
  const o=g.building('pier');Object.assign(g.p,pt);assert.ok(!launch(g,o,0));
  g.s.count.boat=1;g.s.chapter=2;assert.ok(!launch(g,o,2));assert.ok(!g.travel(o,2));
  assert.ok(launch(g,o,0));
  const {x,y}=g.chart.reefs[0];
  Object.assign(g.s.voyage,{x,y,hull:20,guard:0});g.tick(.05);
  assert.ok(!g.s.voyage&&!g.s.runs[0]);assert.ok(g.closeTo(o));
});
test('quick consumption preserves quest rations when alternatives exist',()=>{
  const g=new Game();g.s.chapter=13;g.s.inv={meal:8,fruit:1};
  g.quick('food');assert.equal(g.s.inv.meal,8);assert.equal(g.s.inv.fruit,0);
});
test('invalid imports are rejected, valid saves round trip and do not change clocks',()=>{
  const g=new Game();advance(g,30);const json=g.snapshot();assert.equal(new Game(json).snapshot(),json);
  for(const change of [s=>s.inv.wood=-1,s=>s.p.x=0,s=>s.notes=[-1],s=>s.chapter=5,s=>s.version=55,
    s=>s.runs={unknown:12},s=>s.voyage={i:1000},s=>s.played='oops']){
    const parsed=JSON.parse(json);change(parsed.state);assert.throws(()=>new Game(JSON.stringify(parsed)));
  }
  assert.equal(g.snapshot(),json);assert.throws(()=>new Game('{'));
});
test('offline edition is current and needs no remote scripts, fonts or images',()=>{
  const dir=mkdtempSync(join(tmpdir(),'hoang-dao-')),out=join(dir,'bundle.html');
  try{
    execFileSync(process.execPath,[fileURLToPath(new URL('../tools/pack.mjs',import.meta.url)),out]);
    const html=readFileSync(out,'utf8');assert.doesNotMatch(html,/\bassets\/|<script[^>]+src=|^import /m);
    assert.equal(html.match(/data:image\/webp;base64/g).length,Object.keys(sources).length+1); // plus the title painting
    for(const path of Object.values(sources)){
      const bytes=readFileSync(new URL('../'+path,import.meta.url));
      assert.ok(html.includes(bytes.toString('base64')),path);
    }
    assert.equal(html,readFileSync(new URL('../dist/Hoang-Dao-v1.html',import.meta.url),'utf8'));
  }finally{rmSync(dir,{recursive:true});}
});
test('E favors the nearby shelter over loose cotton when the day is finished',()=>{
  const g=new Game();
  g.s.inv={wood:6,fiber:4};
  assert.ok(g.build('home',2440,3380));g.s.done=true;
  Object.assign(g.p,{x:2382,y:3401});
  Object.assign(g.world.nodes.find(n=>n.type==='cotton'),{x:2360,y:3400});
  assert.equal(g.nearby().type,'home');
  g.interact();
  assert.ok(g.events.some(e=>e.type==='panel'&&e.data.ref===g.building('home').id));
  g.s.ending='stay';assert.equal(g.marker(),undefined);
});
