import test from 'node:test';
import assert from 'node:assert/strict';
import {Game} from '../src/game.js';
import {launch,returnToPort} from '../src/sea.js';
import {BERTH,focusStep} from '../src/guide.js';
import {gatherBelow,dodgeNow,anchor,enterWild,maxDepth,wildExit,wildAction} from '../src/expedition.js';
import {atEvent,chooseLife} from '../src/family.js';
function advance(g,t,input){
  for(let i=0;i<Math.round(t*20);i++)g.tick(.05,input);
}
function boat(){
  const g=new Game();
  g.s.count.bay=g.s.count.boat=1;g.s.chapter=2;g.s.inv={wood:120,cloth:20,rope:20,stone:20,fiber:20};
  for(const id of ['home','bench','pier']){
    const spot=g.findSpace(id);
    assert.ok(g.build(id,spot.x,spot.y));
  }
  const b=g.building('pier');
  g.p.x=b.x;g.p.y=b.y;assert.ok(launch(g,b,0));
  return g;
}
test('diving gear increases depth. Running out of breath returns to the same anchor without resetting cargo',()=>{
  let g=boat();
  advance(g,.8,{x:1});
  assert.equal(enterWild(g,0),false,'moving deck');
  assert.ok(anchor(g,true));const original=structuredClone(g.s.voyage);
  assert.equal(enterWild(g,2),false);
  assert.equal(maxDepth(g),6);g.s.tools.mask=true;assert.equal(maxDepth(g),16);
  assert.ok(enterWild(g,0));assert.equal(anchor(g,false),false);
  returnToPort(g);assert.ok(g.s.voyage);
  advance(g,1);
  Object.assign(g.s.explore,{x:505,y:125});assert.ok(gatherBelow(g));
  g=new Game(g.snapshot());
  advance(g,46,{y:1});assert.equal(g.s.explore,null);
  assert.equal(g.stat('retry:0'),1);
  assert.equal(g.s.inv.kelp,2);assert.deepEqual([g.s.voyage.x,g.s.voyage.y,g.s.voyage.index],[original.x,original.y,original.index]);
  assert.ok(enterWild(g,0));assert.ok(g.s.explore.loot.includes('kelp'));
  wildExit(g);assert.ok(anchor(g,false));advance(g,.8,{y:-1});
  assert.notEqual(g.s.voyage.y,original.y);
});
test('surface replenishes oxygen, a fish can be hunted, drift coral and a chest can be taken',()=>{
  const g=new Game();Object.assign(g.p,{x:BERTH.x,y:BERTH.y});
  g.s.tools.spear=true;assert.ok(enterWild(g,0));advance(g,2,{y:1});
  assert.ok(g.s.explore.air<45);wildAction(g,'air');advance(g,2);assert.equal(g.s.explore.air,45);
  Object.assign(g.s.explore,{x:715,y:96});assert.ok(wildAction(g,'fire'));assert.equal(g.s.inv.fish,3);
  Object.assign(g.s.explore,{x:92,y:105});assert.ok(gatherBelow(g));assert.equal(g.s.inv.coral,1);
  Object.assign(g.s.explore,{x:1270,y:100});assert.ok(gatherBelow(g));assert.equal(g.s.inv.relic,1);
  assert.equal(gatherBelow(g),undefined);assert.equal(g.s.inv.relic,1);
});
test('losing the forest duel is recoverable with assistance and gives no unearned victory',()=>{
  const g=new Game();g.s.tools.spear=true;g.equip('spear');
  const o=g.site('hill');g.p.x=o.x;g.p.y=o.y;
  assert.ok(enterWild(g,4));advance(g,23);
  assert.equal(g.stat('panther'),0);assert.equal(g.stat('retry:4'),1);assert.ok(enterWild(g,4));
  assert.equal(g.s.explore.assisted,1);
});
test('legacy saves gain defaults, invalid dives and broken family records are rejected',()=>{
  const g=new Game(),doc=JSON.parse(g.snapshot());
  delete doc.state.explore;delete doc.state.family;delete doc.state.avatar;
  const old=new Game(JSON.stringify(doc));assert.equal(old.s.avatar,'woman');
  assert.ok(focusStep(old).label);doc.state.explore={i:100};assert.throws(()=>new Game(JSON.stringify(doc)));
  doc.state.explore=null;doc.state.family={baby:'<div>'};assert.throws(()=>new Game(JSON.stringify(doc)));
});
test('the picnic cannot intercept drinking at the spring when the soup needs water',()=>{
  const g=new Game();g.s.chapter=16;g.s.count.gardenDate=g.s.count.irrigate=1;
  const o=g.site('spring');g.p.x=o.x;g.p.y=o.y;
  assert.equal(atEvent(g,'picnic'),false);assert.ok(g.interact(o));assert.equal(g.s.inv.water,3);
  assert.equal(chooseLife(g,'child',0),false);
});
test('wrong shell sequence does not advance the finale. The baby milestone is persistent and unique',()=>{
  const g=new Game();g.s.chapter=19;g.s.tools.cradle=true;
  const b={type:'pier',x:g.p.x,y:g.p.y,size:145};g.s.buildings.push(b);
  chooseLife(g,'lullaby',1);chooseLife(g,'lullaby',0);
  assert.equal(g.stat('lullaby'),0);assert.deepEqual(g.chimes,[]);
  for(const n of [1,1,1,0,2,2])chooseLife(g,'lullaby',n);
  assert.equal(g.stat('lullaby'),1);assert.equal(g.s.done,false);
  g.s.buildings.push({...b,type:'home'});
  assert.equal(chooseLife(g,'child',100),false);assert.equal(chooseLife(g,'child',1),true);
  assert.equal(g.s.done,true);assert.equal(g.s.family.baby,'Hải Đăng');
  assert.equal(chooseLife(g,'child',3),false);assert.equal(g.s.family.baby,'Hải Đăng');
});

test('the dodge cue allows a 300 ms reaction plus HUD latency for both shark strikes',()=>{
  for(const delay of [0,.3,.45]){
    const g=boat();
    Object.assign(g.s.tools,{spear:true,mask:true,fins:true});
    assert.ok(anchor(g,true));assert.ok(enterWild(g,1));
    wildAction(g,'target');
    const d=g.s.explore;
    let cues=0;
    for(let k=0;k<320&&d.foe.phase!=='rest';k++){
      if(dodgeNow(d.foe)&&d.foe.turn>cues){
        cues++;
        advance(g,delay);
        assert.ok(wildAction(g,'dash'));
      }
      advance(g,.05);
    }
    assert.equal(cues,2);
    assert.equal(d.foe.phase,'rest');
    assert.equal(d.life,100);
  }
});
