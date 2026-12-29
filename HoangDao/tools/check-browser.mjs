// Optional QA driver. Provide playwright-core and a Chromium executable on
// the QA machine. The game and its normal tests do not require either one.
import {createRequire} from 'node:module';
import {createServer} from 'node:http';
import {readFile, mkdir} from 'node:fs/promises';
import {join} from 'node:path';
import assert from 'node:assert/strict';
const require=createRequire(import.meta.url);
const {chromium}=require(process.env.PLAYWRIGHT_CORE||'playwright-core');
const html=await readFile(new URL('../dist/Hoang-Dao-v1.html',import.meta.url));
const live=process.argv.includes('--pages');
const server=live?null:createServer((req,res)=>{
  if(req.url!=='/'){res.writeHead(404);res.end();return;}
  res.writeHead(200,{'Content-Type':'text/html; charset=utf-8','Cache-Control':'no-store'});res.end(html);
});
if(server)await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
const url=live?'https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/':
  'http://127.0.0.1:'+server.address().port+'/';
const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',headless:true});
const folder=process.env.HOANG_CAPTURE;
if(folder)await mkdir(folder,{recursive:true});
async function play(mobile) {
  const context=await browser.newContext({viewport:mobile?{width:390,height:844}:{width:1440,height:900},
    hasTouch:mobile,isMobile:mobile,acceptDownloads:true});
  const p=await context.newPage(),errors=[],requests=[];
  p.on('pageerror',e=>errors.push(e.message));p.on('request',r=>requests.push(r.url().slice(0,80)));
  p.on('console',m=>{if(m.type()==='error')errors.push(m.text().slice(0,160));});
  const sleep=n=>p.waitForTimeout(n);
  const doIt=action=>p.locator('button[data-do="'+action+'"]:visible').first().click({timeout:5000});
  const shot=async name=>{
    if(!folder)return;
    await sleep(170);await p.screenshot({path:join(folder,(mobile?'phone-':'desktop-')+name+'.png')});
  };
  const saved=()=>p.evaluate(()=>JSON.parse(localStorage.getItem('hoang_dao_v1')).state);
  const save=async()=>{
    await doIt('panel menu');await doIt('save');await p.keyboard.press('Escape');
    return saved();
  };
  async function clickWorld(x,y,h,ms) {
    const [u,v]=await p.evaluate(([x,y,h])=>{
      const pos=JSON.parse(localStorage.getItem('hoang_dao_v1')).state.p;
      const z=Math.min(1.18,Math.max(.66,Math.min(innerWidth/1190,innerHeight/780)));
      return [innerWidth*.5+(x-pos.x)*z,innerHeight*.54+((y-pos.y)*.76-h)*z];
    },[x,y,h]);
    if(mobile)await p.touchscreen.tap(u,v);
    else await p.mouse.click(u,v);
    await sleep(ms);
    return save();
  }
  const response=await p.goto(url,{waitUntil:'domcontentloaded',timeout:60000});
  assert.equal(response.status(),200);
  assert.equal(response.url(),url);
  assert.ok(html.equals(await response.body()),'Browser must receive the exact packaged release');
  console.log('HTTP 200',url,html.length,'bytes verified');
  await p.waitForSelector('#actions .primary',{timeout:10000});
  console.log('Game title',await p.title(),await p.locator('#version').innerText());
  await shot('title');
  const alpha=()=>p.locator('#breeze').evaluate(c=>{
    const p=c.getContext('2d').getImageData(0,0,c.width,c.height).data;
    let sum=0;for(let i=3;i<p.length;i+=4)sum+=p[i];
    return sum;
  });
  await sleep(260);const frame=await alpha();await sleep(400);
  assert.ok(frame>0&&frame!==await alpha(),'title foreground changes with time');
  await p.emulateMedia({reducedMotion:'reduce'});await sleep(300);
  assert.equal(await alpha(),0,'reduced motion disables the animated foreground');
  await p.emulateMedia({reducedMotion:'no-preference'});
  console.log('Title animation and reduced motion passed');
  const metrics=await p.evaluate(async()=>{
    await document.fonts.ready;
    const marker=performance.now();
    document.querySelector('[data-do="start"]').click();
    if(!document.querySelector('.tale'))throw Error('Opening scene missing');
    document.querySelector('[data-do="begin '+(matchMedia('(pointer: coarse)').matches?'man':'woman')+'"]').click();
    while(document.getElementById('hud').hidden&&performance.now()<10000)
      await new Promise(resolve=>requestAnimationFrame(resolve));
    await new Promise(resolve=>requestAnimationFrame(resolve));
    return {title:Math.round(marker),scene:Math.round(performance.now()-marker)};
  });
  await doIt('close');
  assert.equal((await saved()).avatar,mobile?'man':'woman');
  const fps=await p.evaluate(async()=>{
    const start=performance.now();let count=0;
    while(performance.now()-start<2000){await new Promise(resolve=>requestAnimationFrame(resolve));count++;}
    return Math.round(count*1000/(performance.now()-start));
  });
  console.log({mobile,metrics,fps});
  await shot('bay');
  assert.ok(await p.evaluate(()=>{
    const [a,b,c]=['gear','dock','departure'].map(id=>document.getElementById(id).getBoundingClientRect());
    return [b,c].every(o=>o.right<=a.left||o.left>=a.right||o.top>=a.bottom||o.bottom<=a.top);
  }),'equipment button must be reachable');
  if(mobile)await p.locator('#departure').tap();else await p.keyboard.press('r');
  assert.match(await p.locator('#panel').innerText(),/Mở biển ở chương 3/);
  await shot('departure');await doIt('pin wreck');
  if(mobile)await p.locator('#gear').tap();else await p.keyboard.press('f');
  assert.equal(await p.locator('#panel [data-key] .grade').count(),4);
  await shot('weapons');await doIt('close');
  await doIt('panel journal');assert.match(await p.locator('#panel').innerText(),/túi đồ ở xác tàu/);
  await doIt('close');
  if(mobile){
    const tap=selector=>p.locator(selector).first().tap({timeout:6000});
    await tap('#task');await tap('[data-do="walk wreck"]');
    await tap('#prompt [data-do="stop"]');
    await tap('#task');await tap('[data-do="walk wreck"]');
    await p.locator('#prompt [data-do="interact"]').waitFor({state:'visible'});
    assert.match(await p.locator('#prompt').innerText(),/Xác tàu/);
    await tap('#prompt [data-do="interact"]');
    await p.locator('#message').filter({hasText:'Chạm Hải đồ'}).waitFor({state:'visible'});
    await tap('#dock [data-do="panel map"]');
    await p.locator('#chart').waitFor({state:'visible'});
    assert.equal(await p.locator('#message').isVisible(),false);
    await tap('#panel [data-do="close"]');
    assert.ok((await save()).count.wreck);
    console.log('Touch navigation, stop, pickup and chart passed');
  }else assert.ok((await clickWorld(2830,3790,96,1700)).count.wreck);
  assert.equal((await clickWorld(2645,3749,21,1200)).inv.stone,3);
  await doIt('panel craft');await doIt('craft axe 1');await p.keyboard.press('Escape');
  assert.ok((await save()).tools.axe);
  assert.equal((await clickWorld(2723,3605,55,4000)).inv.coco,2);
  if(!mobile){
    assert.ok((await clickWorld(2424,3611,26,3200)).inv.fiber>=4);
    await doIt('panel build');await doIt('build home');
    assert.equal((await clickWorld(2460,3520,0,550)).buildings[0].type,'home');
    await doIt('panel build');await doIt('find stone');await sleep(280);
    assert.ok(await p.locator('#shade').isHidden());
    await doIt('panel journal');await doIt('panel journal 4');await shot('projects');await doIt('close');
  }
  await doIt('panel map');await shot('atlas');await doIt('close');
  await doIt('panel menu');
  const download=p.waitForEvent('download');await doIt('export');
  const file=await download;
  const exported=JSON.parse(await readFile(await file.path(),'utf8'));
  assert.ok(exported.state.tools.axe);
  await p.locator('#import').setInputFiles({name:'broken.json',mimeType:'application/json',buffer:Buffer.from('{')});
  await p.waitForFunction(()=>document.getElementById('message').innerText.includes('không hợp lệ'));
  await p.locator('#import').setInputFiles({name:'save.json',mimeType:'application/json',buffer:Buffer.from(JSON.stringify(exported))});
  await doIt('replace');await p.waitForSelector('#shade[hidden]',{state:'attached'});
  await p.reload();await doIt('continue');await p.waitForSelector('#hud:visible');
  assert.ok((await saved()).tools.axe);
  assert.deepEqual(errors,[]);assert.ok(requests.every(r=>r===url||r.startsWith('data:')));
  console.log('Passed',mobile?'mobile':'desktop',requests.filter(r=>r===url).length,'document loads, zero external resources');
  await context.close();
}
try{await play(false);await play(true);}
finally{await browser.close();server?.close();}
