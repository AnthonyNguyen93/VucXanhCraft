import {test} from 'node:test';
import {readFileSync} from 'node:fs';
import {join,delimiter} from 'node:path';
import assert from 'node:assert/strict';
import {Game} from '../src/game.js';
import {BUILD,PUZZLES} from '../src/data.js';
import {focusStep,inlandTurn,BERTH} from '../src/guide.js';
import {dist} from '../src/world.js';
import {familySite,homeEvents,chooseLife} from '../src/family.js';
import {launch,returnToPort} from '../src/sea.js';
import {enterWild,anchor,lootNear,targetBelow,wildAction} from '../src/expedition.js';

// Always take the top journal instruction. No state edits, item grants or
// clock changes. The longer sandbox campaign also tests free exploration.
test('journal alone supplies a playable next objective through the birth',()=>follow(new Game()));
for(const folder of process.env.HOANG_LEGACY?.split(delimiter).filter(Boolean)||[]){
  for(let day=1;day<=15;day++){
    const file=join(folder,'day'+day+'.json');
    test('resume the journal from '+file,()=>{
      const raw=readFileSync(file,'utf8'),old=JSON.parse(raw).state;
      const game=new Game(new Game(raw).snapshot());
      for(const key of ['chapter','time','inv','count','ending'])assert.deepEqual(game.s[key],old[key]);
      follow(game);
    });
  }
}
function follow(g){
  let last='',same=0;
  const trace=[];
  const check=(condition,what)=>assert.ok(condition,what+'\n'+trace.slice(-12).join('\n')+'\n'+JSON.stringify(g.s.inv));
  function tick(input){
    if(!g.s.explore){
      if(g.p.food<16)g.quick('food');
      if(g.p.water<16)g.quick('water');
      if(g.p.hp<61)g.quick('hp');
      if(!g.work&&g.weapon&&g.world.animals.some(o=>o.type==='boar'&&g.visible(o)&&g.closeTo(o)))g.attack();
    }
    g.tick(.1,input);g.events.length=0;
  }
  function walk(target){
    const via=inlandTurn(g.p,target);
    for(const o of [via,target].filter(Boolean)){
      for(let i=0;dist(g.p,o)>(o===via?16:o.kind?g.reach(o)*.72:22);i++){
        check(i<730,'blocked walk '+JSON.stringify(o));
        if(o.kind==='animal'&&!g.visible(o))return;
        tick({x:o.x-g.p.x,y:o.y-g.p.y});
      }
    }
  }
  function dive(i){
    if(i>0&&i<4){check(launch(g,g.building('pier'),0),'sail');anchor(g,true);}
    check(enterWild(g,i),'enter '+i);
    for(let k=0;g.s.explore;k++){
      check(k<620,'blocked dive');
      const d=g.s.explore,a=d.foe;
      if(a.hp&&a.phase!=='idle'){
        if(a.phase==='charge')wildAction(g,'dash');
        wildAction(g,'fire');
      }else if(d.loot.includes('story')){
        if(Math.hypot(d.x-250,d.y)<64)wildAction(g,'take');
        else if(d.auto!=='exit')wildAction(g,'exit');
      }else if(lootNear(d)?.id===targetBelow(g)?.id)wildAction(g,'take');
      else if(!d.auto)wildAction(g,'target');
      tick();
    }
    if(g.s.voyage)returnToPort(g);
  }
  for(let turn=0;turn<1600&&!g.stat('child');turn++){
    const st=focusStep(g),key=g.goal?.[0],o=st.target,[cmd,id]=st.action.split(' ');
    const tag=[g.s.chapter+1,key,st.label,st.action].join(' / ');
    trace.push(tag);if(process.env.HOANG_TRACE)console.log(tag);
    same=tag===last?same+1:0;last=tag;
    check(same<9,'repeated objective');
    if(cmd==='pin'||cmd==='berth'){
      walk(o||BERTH);
    }else if(cmd==='focus'){
      if(BUILD[id]){
        const spot=g.findSpace(id);
        check(spot,'no space for '+id);
        check(g.build(id,spot.x,spot.y),'build '+id);
      }else check(g.craft(id,st.batch||1),'craft '+id);
    }else if(cmd==='panel'&&id==='family'){
      const ev=homeEvents[key];check(g.closeTo(familySite(g,key)),'place');
      for(const n of key==='irrigate'?[0,2,3,3,4,4,4,6,8]:ev.pattern||[0])chooseLife(g,key,n);
      check(g.stat(key),'life '+key);
    }else if(cmd==='expedition'||cmd==='dive')dive(Number(id));
    else if(cmd==='use'){
      const place=o.type||o.id;
      if(place.startsWith('boat'))check(g.travel(o,0),'travel home');
      else if(place==='pier'&&st.label.includes('Hòn Mầm'))check(g.travel(o,1),'sail to Mai');
      else if(place==='pier'&&st.label.includes('Hòn Mắt'))check(g.travel(o,2),'sail to light');
      else if(place==='home'&&g.s.done)check(g.sleep(),'sleep');
      else if(place==='home'&&key==='level')check(g.upgrade(),'upgrade');
      else if(o.damage)check(g.repair(o),'repair');
      else if(g.puzzle(o)&&!g.stat(g.puzzle(o)))check(g.solve(o,PUZZLES[g.puzzle(o)][2]),'solve');
      else if(place==='light'&&key==='ending')check(g.end(o,'stay'),'beacon');
      else if(g.receiver(o)&&g.can(g.story.cost)&&key===(g.story.flag||g.story.receiver))check(g.deliver(o),'delivery');
      else if(place==='pier'||o.sheet==='fish'){
        check(g.cast(o),'cast');
        while(g.fishing&&g.float<g.fishing.center-.03)tick();
        check(g.reel(),'reel');
      }else if(place==='plot'){
        while(o.crop>g.s.time)tick();
        check(g.garden(o),'garden');
      }else if(o.kind==='animal'){
        g.attack(o);for(let i=0;i<8;i++)tick();
      }else if(place==='store'||place==='bay'&&g.stat('bay'))check(g.collect(o),'collect');
      else{
        check(g.interact(o),'interaction '+place);while(g.work)tick();
      }
    }else check(false,'no action');
    tick();
    if(turn%49===0)g=new Game(g.snapshot());
  }
  check(g.stat('child')&&g.stat('wedding'),'family not complete');
  console.log('Journal',trace.length,'prompts',g.day,'days',g.s.rescues,'rescues');
}
