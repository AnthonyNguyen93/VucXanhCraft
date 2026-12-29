// Play a fresh run using just the player's journal, buttons, map and fishing float.
// No game imports, save data, world coordinates, injected controls or clock changes.
import {createRequire} from 'node:module';
import {mkdir,readFile} from 'node:fs/promises';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
const require=createRequire(import.meta.url);
const {chromium}=require(process.env.PLAYWRIGHT_CORE||'playwright-core');
const family=process.argv.includes('--family');
const url=process.argv.slice(2).find(x=>x!=='--family')||'https://anthonynguyen93.github.io/VucXanhCraft/HoangDao/';
const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium'});
const page=await browser.newPage({viewport:{width:1190,height:780}});
page.setDefaultTimeout(5500);
const errors=[];
page.on('pageerror',e=>errors.push(e.message));
page.on('console',m=>{if(m.type()==='error')errors.push(m.text().slice(0,160));});
const pause=n=>page.waitForTimeout(n);
const key=k=>page.keyboard.press(k);
const ui=s=>page.locator(s);
const panel=ui('#panel');
const button=(text,scope=panel)=>scope.getByRole('button',{name:text,exact:true}).first();
const open=()=>panel.isVisible();
const folder=process.env.HOANG_CAPTURE;
async function capture(name){
  if(!folder)return;
  await pause(200);
  await mkdir(folder,{recursive:true});
  await page.screenshot({path:folder+'/'+name+'.png'});
}
async function close(){
  if(await open())await key('Escape');
}
const flat=t=>t.trim().replace(/\s+/g,' ');
async function readChart(){
  await key('m');
  await ui('#chart').waitFor({state:'visible'});
  // Locate the solid centres of the red An dot and the gold destination or
  // orange pin. Ignore the thinner text of labels of the same colour.
  const points=await ui('#chart').evaluate(c=>{
    const {width:w,height:h}=c,p=c.getContext('2d').getImageData(0,0,w,h).data;
    const dot=(g,b)=>{
      const matches=i=>p[i]===255&&p[i+1]===g&&p[i+2]===b;
      let best=0;const found=[];
      for(let i=0;i<p.length;i+=4){
        if(!matches(i))continue;
        let score=0;
        for(let y=-3;y<=3;y++)for(let x=-3;x<=3;x++)if(matches(i+4*(x+w*y)))score++;
        if(score>best){found.length=0;best=score;}
        if(score===best&&score>=14)found.push([(i/4)%w,Math.floor(i/4/w)]);
      }
      if(!found.length)return;
      return [0,1].map(d=>found.reduce((sum,v)=>sum+v[d],0)/found.length);
    };
    return [dot(109,83),dot(195,98)||dot(221,96)];
  });
  await close();
  const [a,b]=points;
  if(!a||!b)return;
  return [b[0]-a[0],b[1]-a[1]];
}
async function follow(){
  let distance;
  for(let i=0;i<14;i++){
    const delta=await readChart();
    if(i>3)console.log('Map delta:',delta?.map(Math.round));
    if(!delta){
      console.log('Map markers overlap, looking for the gold diamond in the world.');
      await pause(200);
      const diamond=await ui('#world').evaluate(c=>{
        const {width:w,height:h}=c,p=c.getContext('2d').getImageData(0,0,w,h).data;
        for(let i=0;i<p.length;i+=4){
          if(p[i]===119&&p[i+1]===81&&p[i+2]===43&&p[i-32]===245&&p[i+32]===245)
            return [i/4%w,Math.floor(i/4/w)];
        }
      });
      if(diamond)await page.mouse.click(diamond[0],diamond[1]+78);
      await pause(900);break;
    }
    const [x,y]=delta;
    distance=Math.hypot(x,y);
    if(distance<15&&i)break;
    const keys=[];
    if(Math.abs(x)>Math.abs(y)*.42)keys.push(x>0?'d':'a');
    if(Math.abs(y)>Math.abs(x)*.42)keys.push(y>0?'s':'w');
    await page.keyboard.down('Shift');
    for(const k of keys)await page.keyboard.down(k);
    // Reopen the chart after each short walk, steering by the visible dots.
    await pause(Math.min(2250,Math.max(100,(distance-9)*24)));
    for(const k of keys)await page.keyboard.up(k);
    await page.keyboard.up('Shift');
    await pause(170);
    if(await open())break;
    if(distance<65){
      await key('j');
      const next=await ui('#panel .hint button').first().innerText();
      await close();
      if(!/Chỉ đường|Tìm bãi đóng bến/.test(next))break;
    }
  }
}
async function fish(){
  await ui('#fish .track').waitFor({state:'visible'});
  await page.waitForFunction(()=>{
    const bob=document.querySelector('#bob'),zone=document.querySelector('#fish .track i');
    if(!zone||!bob||!document.querySelector('#castState').innerText.includes('Kéo'))return false;
    const b=bob.getBoundingClientRect(),z=zone.getBoundingClientRect(),x=b.left+b.width/2;
    return x>z.left+z.width*.22&&x<z.right-z.width*.22;
  },null,{timeout:10000});
  await key('e');await pause(300);
}
async function play(){
  const response=await page.goto(url,{timeout:60000});
  assert.equal(response.url(),url);
  if(process.env.HOANG_EXPECT){
    const actual=await response.body(),expected=await readFile(process.env.HOANG_EXPECT);
    assert.ok(actual.equals(expected),'Public HTML differs from the packaged game');
    console.log('Pages verified',response.status(),actual.length,'bytes',createHash('sha256').update(actual).digest('hex'));
  }
  assert.equal(await ui('#actions').getByRole('button',{name:/Tiếp tục/}).count(),0);
  if(family){
    await button('Cách chơi',ui('#actions')).click();
    console.log('Controls',flat(await panel.innerText()));
    await close();
    await capture('new-game');
  }
  assert.equal(response.status(),200);
  const version=flat(await ui('#version').innerText());
  console.log('Game:',response.url(),version);
  await button('Bắt đầu hành trình',ui('#actions')).click();
  if(!/v1\.[12]$/.test(version)){
    await capture('opening');
    const man=panel.getByRole('button',{name:/An · Nam/});
    console.log('New game',flat(await man.innerText()));await man.click();
    await panel.getByText('Lên đường',{exact:true}).waitFor({timeout:15000});
  }
  await panel.waitFor({state:'visible',timeout:15000});
  let last='',repeat=0;
  for(let turn=1;turn<=150;turn++){
    if(await open()){
      const text=flat(await panel.innerText());
      console.log('Story:',text.slice(0,380));
      await capture('story-'+turn);await close();
    }
    await key('j');
    const hint=ui('#panel .hint');
    await hint.waitFor({state:'visible'});
    const goal=flat(await hint.locator('h3').innerText()),action=flat(await hint.locator('button').first().innerText());
    const detail=flat(await hint.locator('p').innerText());
    const label=goal+' → '+action;
    console.log(turn,label,detail.slice(0,140));
    repeat=label===last?repeat+1:0;last=label;
    if(repeat>=5)throw Error('Repeated instruction without progress: '+label);
    if(action==='Đi tới'){
      await button(action,hint).click();
      await button('Dừng lại',ui('#prompt')).waitFor({state:'hidden',timeout:45000});
      await pause(200);continue;
    }
    if(/Chỉ đường|Tìm bãi đóng bến/.test(action)){
      await button(action,hint).click();await follow();continue;
    }
    await hint.locator('button').click();
    if(!await open()){
      // Wait for the full gathering motion while the game is unpaused.
      if(!/xác tàu|Uống|suối/i.test(action))await pause(/Chặt|Khai thác/.test(action)?3450:1550);
      continue;
    }
    const title=flat(await panel.locator('h2').first().innerText());
    if(/Chế tạo|Xây dựng/.test(title)){
      const card=ui('#panel .focusCard');
      const name=flat(await card.locator('h3').first().innerText());
      console.log('Highlighted recipe:',name);
      const placing=button('Chọn vị trí',card);
      if(await placing.isVisible()){
        await placing.click();
        await button('Đặt tự động',ui('#prompt')).click();
      }else{
        const batch=card.getByRole('button',{name:/^Làm đủ/});
        if(await batch.isVisible())await batch.click();
        else await button('Chế tạo',card).click();
        if(await open()&&(await panel.locator('h2').first().innerText())===title)await close();
      }
    }else if(await button('Ngủ đến sáng').isVisible()){
      await button('Ngủ đến sáng').click();
    }else if(title==='Bến thuyền'){
      if(!/Thả câu/.test(goal))await capture('pier-'+turn);
      if(/Thả câu/.test(goal)){
        await button('Thả câu').click();await fish();
      }else if(await button('Lắp buồm và chất lương').isVisible()){
        await button('Lắp buồm và chất lương').click();
      }else await button('Đến Hòn Mầm').click();
    }else if(await button('Giao vật phẩm').isVisible()){
      console.log('Delivery:',flat(await panel.innerText()).slice(0,240));
      await capture('give-'+turn);await button('Giao vật phẩm').click();
      if(title==='Mai'){
        if(!version.endsWith('v1.1')){
          assert.ok(await open(),'Mai acknowledges the delivery');
          assert.equal(await ui('#message').isVisible(),false,'reply must not be covered');
        }
        if(await open()){
          console.log('Mai:',flat(await panel.innerText()));
          await capture('mai-reply');
        }
        await close();await key('j');
        const journal=flat(await panel.innerText());
        assert.match(journal,/đón Mai\s+1\s*\/\s*1/i);
        console.log('MAI PASS',journal.slice(0,650));
        await capture('mai-complete');
        if(!version.endsWith('v1.1')){
          assert.match(journal,/Về Đảo Trăng gặp lại Mai/);
          assert.match(journal,/Mai đã nhận đủ đồ/);
          assert.doesNotMatch(journal,/Cháu mang 4 lá thuốc/);
          assert.match(await ui('#climate').innerText(),/Hòn Mầm/);
          await button('Đi tới',hint).click();
          await button('Dừng lại',ui('#prompt')).waitFor({state:'hidden',timeout:45000});
          await pause(200);await key('e');
          await button('Về Đảo Trăng').click();
          await pause(350);
          const zone=flat(await ui('#climate').innerText());
          assert.match(zone,/Bãi Trăng|Bãi Lưới|Thung Dương|Rừng tre|Vách Đỏ|Đồi Gió/);
          console.log('RETURN PASS',zone);
        }
        return;
      }
    }else if(!/CHƯƠNG/.test(await panel.innerText())){
      throw Error('Unclear next action in '+title);
    }
    await pause(200);
  }
  throw Error('Journey did not reach Mai');
}
try{
  await play();
  if(family){
    const {continueToFamily}=await import('./family-journey.mjs');
    await continueToFamily({page,readChart,fish,capture});
  }
  assert.deepEqual(errors,[]);
}catch(error){
  console.log('On screen:',flat(await ui('body').innerText()).slice(0,1200),errors);
  await capture('blocked');throw error;
}finally{await browser.close();}
