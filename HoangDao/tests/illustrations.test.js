import test from 'node:test';
import assert from 'node:assert/strict';
import { Renderer, sources } from '../src/render.js';
import { portrait, vignette } from '../src/wild-art.js';
import { equipmentArt } from '../src/icons.js';
import { wildHud } from '../src/chapters.js';
import { WEAPONS } from '../src/data.js';

// Record the source rectangle of each draw without needing a browser or a save.
function recorder(){
  const calls=[],nop=()=>{};
  const c={save:nop,restore:nop,scale:nop,rotate:nop,translate:nop,clearRect:nop,
    drawImage(image,x,y,w,h,...dest){
      assert.ok([x,y,w,h,...dest].every(Number.isFinite));
      assert.ok(x>=0&&y>=0&&x+w<=image.width&&y+h<=image.height);
      calls.push([image.id,Math.floor(x*4/image.width),Math.floor(y*4/image.height)]);
    }};
  const art=Object.fromEntries(Object.keys(sources).map(id=>[id,{id,width:880,height:880}]));
  art.scenes={id:'scenes',width:1672,height:941};
  const view={art,c,t:0,scale:1,pos:()=>[70,0],copper:art};
  return {view,calls,canvas:{width:960,height:360,getContext:()=>c}};
}
test('both portraits and every family panel use the correct illustrations',()=>{
  const {view:{art},calls,canvas}=recorder();
  for(const male of [true,false]){
    portrait(canvas,art,male);
    for(const scene of ['intro','wedding','baby'])vignette(canvas,art,male,scene);
  }
  assert.deepEqual(calls,[
    ['man',0,0],['scenes',0,0],['scenes',0,1],['scenes',2,1],
    ['l',0,1],['scenes',0,0],['scenes',0,2],['scenes',2,2],
  ]);
});
test('male gathering, drinking and fishing have distinct poses and tools',()=>{
  const {view,calls}=recorder();
  const actor={s:{avatar:'man'},p:{dir:1,x:0,y:0},stat:()=>false};
  const draw=props=>Renderer.prototype.drawActor.call(view,{...actor,...props},0,0,100);
  for(const kind of ['lift','pick','axe','blade']){
    const frames=new Set();
    for(let f=0;f<16;f++){
      draw({work:{kind,o:{type:'rock',x:66,y:0},left:16-f,time:16,cycles:1}});
      frames.add(calls.at(-1).join('/'));
    }
    assert.ok(frames.size>=2,kind);
  }
  draw({pose:{kind:'drink',dir:1,t:.54,duration:1}});
  draw({fishing:{t:3}});
  assert.deepEqual(calls.slice(-2),[['actions',2,0],['actions',2,1]]);
  const weapons=new Set();
  for(const [key,weapon] of Object.entries(WEAPONS)){
    draw({s:{avatar:'man',weapon:key},weapon});
    weapons.add(calls.at(-1).join('/'));
  }
  assert.equal(weapons.size,4);
});
test('all expedition items have distinct painted icons',()=>{
  const items=['mask','fins','air','speargun','rings','cradle','pearl','kelp','relic','coral'];
  const icons=items.map(key=>equipmentArt(key,40));
  assert.ok(icons.every(icon=>icon.includes('art treasures')));
  assert.equal(new Set(icons).size,items.length);
  assert.equal(equipmentArt('spear',40),'');
});
test('automatic swimming past fish keeps the conch in view and prompts collection at arrival',t=>{
  const elements={wildStatus:{},wildKeys:{}};
  globalThis.document={getElementById:id=>elements[id]};
  t.after(()=>{delete globalThis.document;});
  const d={i:0,x:715,y:96,auto:'target',air:42,life:100,foe:{hp:0},loot:[]};
  const draw=()=>wildHud({s:{explore:d},stat:()=>false},{});
  draw();
  assert.match(elements.wildStatus.innerHTML,/Vỏ ốc ba vạch/);
  assert.doesNotMatch(elements.wildStatus.innerHTML,/Lấy Đàn cá/);
  d.x=935;d.auto='';draw();
  assert.match(elements.wildStatus.innerHTML,/Lấy Vỏ ốc ba vạch/);
  assert.match(elements.wildKeys.innerHTML,/wild take" class="primary"/);
});
