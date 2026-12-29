// Same page and same browser as the trip to Mai. Only use visible text,
// controls, the shapes on the pipe tiles and the dots on the player's map.
import assert from 'node:assert/strict';

const words=['không','một','hai','ba','bốn','năm','sáu','bảy','tám','chín'];
export function solveClue(text){
  const clue=text.toLowerCase();
  if(clue.includes('gió đông')){
    const compass=new Map(Array.from(clue.matchAll(/gió (\S+) (?:thổi )?(\S+) lần/g),m=>[m[1],words.indexOf(m[2])]));
    return clue.split('thứ tự ').at(-1).match(/đông|tây|nam|bắc/g).map(direction=>compass.get(direction)).join('');
  }
  if(clue.includes('hồi còi'))return Array.from(clue.matchAll(/(\S+) (?:hồi|nhịp)/g),m=>words.indexOf(m[1])).filter(n=>n>0).join('');
  const series=clue.match(/\d+(?:,\s*\d+)+/)[0].split(',').map(Number);
  if(clue.includes('lớn về số nhỏ'))return series.sort((a,b)=>b-a).join('');
  if(clue.includes('số chẵn kế tiếp'))return [2,4].map(v=>series.at(-1)+v).join('');
  throw Error('Unclear numeric clue: '+clue);
}
// The eyebrow is rendered in uppercase by CSS. Check the couple and the
// final name as a player sees them, independent of presentation casing.
export function verifyWedding(text){
  assert.match(text,/Mai và An/i);
}
export function verifyEnding(text){
  assert.match(text,/Đã phá đảo\s*·\s*20 chương/i);
  assert.match(text,/An và Mai cưới nhau/i);
  assert.match(text,/Chào con, Bình An!/i);
}
async function irrigate(panel){
  const tiles=panel.locator('.waterGrid button');
  // Follow the S in the caption, left inlet to right outlet. Identify
  // openings by sampling the two ends of each visible pipe in its SVG.
  const order=[0,1,2,5,4,3,6,7,8];
  for(const [i,cell] of order.entries()){
    const need=[(order[i-1]??-1)-cell,(order[i+1]??9)-cell];
    for(let turn=0;turn<4&&await tiles.count();turn++){
      const ends=await tiles.nth(cell).locator('path').first().evaluate(path=>{
        const bounds=path.getBBox(),center=path.ownerSVGElement.viewBox.baseVal.width/2;
        const arms=[];
        if(bounds.x<center)arms.push(-1);
        if(bounds.y<center)arms.push(-3);
        if(bounds.x+bounds.width>center)arms.push(1);
        if(bounds.y+bounds.height>center)arms.push(3);
        return arms;
      });
      if(need.every(end=>ends.includes(end)))break;
      await tiles.nth(cell).click();
    }
  }
}
export async function continueToFamily({page,readChart,fish,capture}){
  const ui=s=>page.locator(s),panel=ui('#panel'),prompt=ui('#prompt');
  const key=k=>page.keyboard.press(k),pause=n=>page.waitForTimeout(n);
  const read=async loc=>(await loc.innerText()).replace(/\s+/g,' ').trim();
  const btn=(name,scope=panel)=>scope.getByRole('button',{name,exact:typeof name==='string'}).first();
  const see=loc=>loc.isVisible();
  const open=()=>see(panel);
  const close=async()=>{if(await open())await key('Escape');};
  const press=async(name,scope=panel)=>btn(name,scope).click();
  const shot=new Set();
  async function once(name){
    if(shot.has(name))return;
    shot.add(name);await capture(name);
  }
  let turn=0,chapter=3,last='',repeat=0,rescues=0,married=false,named=false;
  const progress=new Set();
  async function vitals(){
    if(await open()||!await see(ui('#vitals')))return;
    const stats=await ui('#vitals b').allInnerTexts();
    const [hp,food,water]=stats.map(Number);
    if(water<19)await key('2');
    if(food<19)await key('1');
    if(hp<60)await key('3');
  }
  async function walk(){
    const stop=btn('Dừng lại',prompt);
    await page.keyboard.down('Shift');
    try{
      for(let i=0;i<120&&await see(stop);i++){
        if(await open())break;
        if(i%6===5){
          await vitals();
          if(Number(await read(ui('#n-hp')))<70&&/lao|đinh ba/i.test(await read(ui('#gear'))))await key('f');
        }
        await pause(300);
      }
    }finally{await page.keyboard.up('Shift');}
    if(!await open()&&await see(stop)){
      await stop.click();console.log('Slow walk',await read(ui('#task')));
    }
  }
  async function hunt(){
    for(let i=0;i<16&&!await open();i++){
      if(!/săn lợn rừng/i.test(await read(ui('#task'))))break;
      const delta=await readChart();
      if(!delta||Math.hypot(...delta)<28){
        for(let j=0;j<5&&!await open();j++){await key('f');await pause(360);}
        await vitals();
        if(!delta||Math.hypot(...delta)<14)break;
      }
      if(!delta)break;
      const [x,y]=delta;
      const dir=[];
      if(Math.abs(x)>.42*Math.abs(y))dir.push(x>0?'d':'a');
      if(Math.abs(y)>.42*Math.abs(x))dir.push(y>0?'s':'w');
      for(const k of dir)await page.keyboard.down(k);
      await pause(Math.min(1850,Math.max(150,(Math.hypot(x,y)-13)*30)));
      for(const k of dir)await page.keyboard.up(k);
      await key('f');await pause(250);
      if(Math.hypot(...delta)<90)await vitals();
    }
  }
  async function explore(){
    const status=ui('#wildStatus'),controls=ui('#wildKeys');
    await status.waitFor({state:'visible'});
    await pause(950);
    const forest=await see(btn('Rút lui',controls));
    const target=btn('Bơi tới dấu',controls);
    let retreat=false,loot='',still=0;
    const start=Date.now();
    console.log('Encounter',await read(status));
    while(Date.now()-start<120000){
      if(await open()){
        const text=await read(panel);
        console.log('Discovery',text.slice(0,250));await once('discovery-'+chapter);
        if(await see(btn(/^Bơi về/))){
          await press(/^Bơi về/);retreat=true;await pause(200);continue;
        }
        if(await see(btn('Trở lại đường mòn')))await press('Trở lại đường mòn');
        break;
      }
      if(!await see(status))break;
      const line=await read(status);
      const buttons=await read(controls);
      if(retreat){
        if(/Lên thuyền|Lên bờ/i.test(buttons)){
          await key('e');await pause(380);break;
        }
        if(!/Đang bơi về/i.test(line)&&++still>20){await key('q');still=0;}
      }else if(forest||/Tấn công|lấy đà(?: |$)|Né ngay|Phản công|Đang né|Ngoài tầm/i.test(line)){
        if(/Né ngay/i.test(line))await key('Space');
        await key('f');
        await once('fight-'+chapter);
      }else if(/Lấy (Vỏ ốc|Hộp tín hiệu|Nhật trình|Trai ngọc)/i.test(line)&&!/Đã lấy/i.test(line)){
        if(loot!==line)console.log('Found',line);
        loot=line;await key('e');await pause(250);
      }else if(await see(target)){
        await target.click({timeout:1300}).catch(()=>{});
        await pause(280);
      }
      await pause(140);
    }
    if(await see(status)&&!await open())throw Error('Lost the way: '+await read(status));
    if(!await open()&&await see(btn('Nhổ neo',prompt))){
      await press('Nhổ neo',prompt);await pause(220);await press('Về bến',prompt);
    }
  }
  async function choice(text,title){
    console.log('Dialogue',text.slice(0,430));
    await once('dialogue-'+turn);
    if(await see(ui('.waterGrid'))){
      assert.match(text,/chữ S/);await irrigate(panel);return;
    }
    if(/Hộp tín hiệu nằm giữa/.test(text)){
      for(const piece of ['Vỏ ốc','Hộp tín hiệu','Nhật trình'])await press(piece);
    }else if(/Vỏ lớn gọi trước/.test(text)){
      for(const shell of ['Lớn','Bé','Vừa','Bé'])await press(shell);
    }else if(/Ba tiếng sóng, một tiếng gió, hai tiếng mưa/.test(text)){
      for(const chime of ['Sóng','Sóng','Sóng','Gió','Mưa','Mưa'])await press(chime);
    }else if(/Đặt tên cho con/i.test(text)){
      assert.ok(married);await once('welcome-baby');await press(/^Bình An$/i);named=true;
    }else{
      if(/Ngày thành hôn/i.test(title)){
        verifyWedding(text);await capture('wedding');married=true;
      }
      const primary=panel.locator('.content .row button').first();
      console.log('Choice',await read(primary));await primary.click();
    }
  }
  async function menu(goal){
    const text=await read(panel),title=await read(panel.locator('h2').first());
    const focus=panel.locator('.focusCard').first();
    if(/Đã phá đảo/i.test(text))return;
    if(await see(focus)){
      const build=btn('Chọn vị trí',focus);
      if(await see(build)){
        await build.click();
        const place=btn('Đặt tự động',prompt);
        await place.waitFor();
        await place.click();await pause(200);
        if(await see(place)){
          console.log('No building space',await read(ui('#message')));
          await key('Escape');
          const k=['a','w','d','s'][turn%4];
          await page.keyboard.down(k);await pause(900);await page.keyboard.up(k);
        }
      }else{
        const batch=btn(/^Làm đủ/,focus);
        if(await see(batch))await batch.click();else await press('Chế tạo',focus);
        if(await open()&&await see(focus))await close();
      }
    }else if(await see(ui('#code'))){
      const question=await read(panel.locator('.card').filter({has:ui('#code')}).locator('p').first());
      const answer=solveClue(question);
      console.log('Clue',question,'→',answer);await once('clue-'+chapter);
      await ui('#code').fill(answer);await press('Thử mã');
      if(await open()&&await see(ui('#code')))throw Error('Unresolved clue: '+question);
    }else if(await see(btn('Xem lại hành trình'))||await see(ui('.waterGrid'))){
      await choice(text,title);
    }else if(await see(btn('Sửa chữa'))){
      await press('Sửa chữa');
    }else if(await see(btn('Về Đảo Trăng'))){
      await press('Về Đảo Trăng');
    }else if(/Đến Hòn Mắt/.test(goal)&&await see(btn('Đến Hòn Mắt'))){
      await press('Đến Hòn Mắt');
    }else if(/Đến Hòn Mầm/.test(goal)&&await see(btn('Đến Hòn Mầm'))){
      await press('Đến Hòn Mầm');
    }else if(/câu|thêm \d+ cá/i.test(goal)&&await see(btn('Thả câu'))){
      await press('Thả câu');
      if(!await open())await fish();
    }else if(await see(btn('Giao vật phẩm'))&&await btn('Giao vật phẩm').isEnabled()){
      await press('Giao vật phẩm');
    }else if(await see(btn('Ở lại giữ đèn'))){
      await once('beacon');await press('Ở lại giữ đèn');
    }else if(/ngủ/i.test(goal)&&await see(btn('Ngủ đến sáng'))){
      await press('Ngủ đến sáng');
    }else if(await see(btn('Nâng cấp nhà'))){
      await press('Nâng cấp nhà');
    }else if(await see(btn(/^(Gieo hạt|Tưới nước|Thu hoạch)$/))){
      await press(/^(Gieo hạt|Tưới nước|Thu hoạch)$/);
    }else if(await see(btn('Nhận tất cả'))){
      await press('Nhận tất cả');
    }else if(await see(btn('Thả câu'))){
      await press('Thả câu');if(!await open())await fish();
    }else if(await see(btn('Trang bị'))){
      await press('Trang bị');
    }else if(!/CHƯƠNG|Trở lại đảo|Lên đường|Đứng dậy|Còn \d+ giây|Hành trình/i.test(text)){
      console.log('Unexpected panel',text.slice(0,400));await once('unexpected-'+chapter);
    }
  }
  async function nextStep(){
    await vitals();
    if(await open())return;
    await key('j');
    const hint=panel.locator('.hint').first();
    if(!await see(hint)){await pause(240);if(!await see(hint))return;}
    const text=await read(panel);
    const number=Number(text.match(/Chương (\d+)\s*\/\s*20/i)?.[1]);
    if(number&&number!==chapter){
      chapter=number;progress.add(chapter);
      console.log('CHAPTER',chapter,await read(ui('#climate')),text.slice(0,620));
      await once('journal-'+chapter);
    }
    const label=await read(hint.locator('h3')),action=await read(hint.locator('button').first());
    const step=label+' → '+action;
    repeat=last===step?repeat+1:0;last=step;
    console.log('Step',turn,chapter,step,await read(hint.locator('p')));
    if(repeat===3){console.log('Repeated instruction',text.slice(0,580));await once('repeat-'+chapter);}
    if(repeat>=18)throw Error('Stuck at '+step);
    if(/Tạm hết trên đảo/.test(text)){
      await close();await pause(16000);return;
    }
    if(/Chờ rau lớn/.test(label)){
      if(await see(btn('Đóng bảng để rau lớn',hint)))await press('Đóng bảng để rau lớn',hint);
      else await close();
      await pause(5200);return;
    }
    await hint.locator('button').first().click();
    if(action==='Đi tới'){await walk();return;}
    if(/Chỉ đường/.test(action)&&/săn lợn/i.test(label)){await hunt();return;}
    if(/Lái tới/.test(action)){
      await btn('Thả neo',prompt).waitFor();await page.keyboard.down('w');await pause(1200);await page.keyboard.up('w');
      await press('Thả neo',prompt);await once('anchor-'+chapter);await press('Nhảy xuống',prompt);
      return explore();
    }
    if(/Lặn từ bờ|Đối đầu/.test(action))return explore();
    if(await open())return menu(label);
    if(/Câu cá/.test(action))return fish();
    if(/Săn/.test(action)){
      await pause(420);await key('f');await pause(560);return;
    }
    if(/Chặt|Khai thác|Lấy /.test(action)){
      await pause(320);
      await page.waitForFunction(()=>document.querySelector('#prompt button')||!document.getElementById('shade').hidden,null,{timeout:4800}).catch(()=>{});
    }
  }
  for(turn=1;turn<=1800;turn++){
    if(await open()){
      const text=await read(panel);
      if(/Đã phá đảo/i.test(text)){
        assert.ok(married&&named);verifyEnding(text);
        assert.equal(progress.size,17);
        await capture('family-complete');
        console.log('FAMILY PASS',turn,rescues,text);return;
      }
      if(/Đứng dậy/.test(text)){rescues++;await once('rescue-'+chapter);}
      if(/chương \d+ ·|Đứng dậy/i.test(text))console.log('Story:',text.slice(0,330));
      await close();
    }
    if(await see(ui('#wildStatus'))){await explore();continue;}
    if(await see(btn('Về bến',prompt))){await press('Về bến',prompt);continue;}
    if(await see(ui('#fish .track'))){await fish();continue;}
    try{await nextStep();}
    catch(err){
      if(err.name!=='TimeoutError'||repeat>4)throw err;
      console.log('UI changed',String(err).slice(0,160),(await read(ui('body'))).slice(0,440));
      await once('retry-'+chapter);
    }
    await pause(170);
  }
  throw Error('Turn limit reached');
}
