// Checkpoint replays in Chrome. These imports are captured by a full campaign,
// not hand-edited saves. New-game checks are separate in play-to-mai.mjs.
import {createRequire} from 'node:module';
import {mkdir} from 'node:fs/promises';
import {join} from 'node:path';
import assert from 'node:assert/strict';
const require=createRequire(import.meta.url);
const {chromium}=require('playwright-core');
const folder=process.env.HOANG_CAPTURE;
if(!folder)throw Error('Set HOANG_CAPTURE and run tests/campaign.test.js first');
const url=process.argv[2]||'https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/';
const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium'});
const mobile=!!process.env.HOANG_PHONE;
const p=await browser.newPage({viewport:mobile?{width:390,height:844}:{width:1130,height:755},hasTouch:mobile,isMobile:mobile});
const errors=[];
p.setDefaultTimeout(11000);
p.on('pageerror',e=>{console.error(e.message);errors.push(e.message);});
const wait=ms=>p.waitForTimeout(ms);
const here=s=>p.locator(s).first();
const click=async s=>mobile?here(s).tap():here(s).click();
const button=action=>p.locator('[data-do="'+action+'"]:visible').last()[mobile?'tap':'click']();
const read=async s=>(await here(s).innerText()).replace(/\s+/g,' ');
const shot=async name=>{
  if(!process.env.HOANG_SCREEN)return;
  await mkdir(process.env.HOANG_SCREEN,{recursive:true});
  await wait(200);
  await p.screenshot({path:join(process.env.HOANG_SCREEN,name+'.jpg'),quality:90});
};
async function load(stage){
  await p.locator('#import').setInputFiles(join(folder,stage+'.json'));
  await button('replace');
  await here('#shade').waitFor({state:'hidden'});await wait(300);
}
async function journey(){
  await button('panel journal');
  await click('#panel .hint button');
}
async function fight(i){
  const forest=i===4;
  const hud=here('#wildStatus');
  if(!forest)await button('wild target');
  await p.waitForFunction(()=>/Tấn công|lấy đà|Né ngay|Phản công/.test(document.querySelector('#wildStatus').innerText),null,{timeout:16000});
  await shot('beast'+i);
  for(let k=0;k<52;k++){
    if(await here('#panel').isVisible()||!await hud.isVisible())break;
    const line=await read('#wildStatus');
    if(line.includes('Lối đã mở')||!forest&&line.includes('Lấy '))break;
    if(/Né ngay/.test(line)&&await here('[data-do="wild dash"]').isEnabled())await button('wild dash');
    await button('wild fire');await wait(340);
  }
  if(forest){
    await here('#panel').waitFor({state:'visible'});
    assert.match(await read('#panel'),/Báo Gai rút/);await button('close');
  }
}
async function below(i){
  await load('pier'+i);
  await journey();
  await here('[data-do="anchor"]').waitFor({state:'visible'});
  if(!mobile){await p.keyboard.down('w');await wait(850);await p.keyboard.up('w');}
  await button('anchor');await shot('anchor');
  await button('jump');await wait(1300);await shot('descent'+i);
  if(i===1){
    await p.reload();await button('continue');
    await here('#wildStatus').waitFor({state:'visible'});
    assert.match(await read('#wildStatus'),/Xác tàu kéo/i);
  }
  if(i<3)await fight(i);
  for(let k=0;k<(i===3?2:1);k++){
    if(!/Lấy /.test(await read('#wildStatus')))await button('wild target');
    await p.waitForFunction(()=>/Lấy (Trai|Hộp|Nhật)/.test(document.querySelector('#wildStatus').innerText),null,{timeout:16000});
    await wait(250);await shot('find'+i+'-'+k);await button('wild take');await wait(280);
  }
  await here('#panel').waitFor({state:'visible'});
  console.log('Discovery',i,(await read('#panel')).slice(0,145));
  await button('wild exit');
  await p.waitForFunction(()=>/Lên thuyền/.test(document.querySelector('#wildKeys').innerText),null,{timeout:17000});
  await button('wild take');await button('weigh');await button('abandon');
  await button('panel journal');console.log('Returned',i,await read('#panel .hint h3'));await button('close');
}
try{
  const res=await p.goto(url,{timeout:60000});assert.equal(res.status(),200);
  await button('start');await shot('opening');await button('begin man');
  await here('#hud').waitFor({state:'visible'});await button('close');await shot('man');
  await load('ready0');await journey();await wait(1200);await shot('shore');
  await button('wild target');
  await p.waitForFunction(()=>document.querySelector('#wildStatus').innerText.includes('Lấy Vỏ'),null,{timeout:14000});
  await button('wild take');await button('wild exit');
  await p.waitForFunction(()=>document.querySelector('#wildKeys').innerText.includes('Lên bờ'));
  await button('wild take');await button('close');
  console.log('Coast dive OK');
  await load('ready4');await journey();await fight(4);console.log('Forest OK');
  await below(1);await below(2);await below(3);
  for(const [event,choices] of [['album',[0,2,1]],['irrigate',[0,2,3,3,4,4,4,6,8]],['proposal',[0]],['wedding',[0]],['lullaby',[1,1,1,0,2,2]],['child',[1]]]){
    await load(event);await journey();await shot(event);
    for(const n of choices)await button('life '+event+' '+n);
    await wait(220);
  }
  assert.match(await read('#panel'),/Hải Đăng!/);await shot('family');
  await p.reload();await button('continue');await here('#hud').waitFor({state:'visible'});
  assert.match(await read('#task'),/Chơi tự do/);
  assert.deepEqual(errors,[]);
  console.log('DEPTH PASS',url,mobile?'touch':'desktop','wedding, child, reload and free play');
}catch(e){
  console.error((await read('body')).slice(0,620));await shot('error');throw e;
}finally{await browser.close();}
