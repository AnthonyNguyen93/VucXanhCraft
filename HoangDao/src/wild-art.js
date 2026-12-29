import { clamp, random, dist } from './world.js';
import { diveTargets, sitesBelow, targetBelow, entryX, dodgeSpan } from './expedition.js';
function inks(c){
  const path=(s,f,l,w=1)=>{
    const p=new Path2D(s);
    if(f){c.fillStyle=f;c.fill(p);}
    if(l){c.strokeStyle=l;c.lineWidth=w;c.stroke(p);}
  };
  const oval=(x,y,rx,ry,f,a=0)=>{
    c.beginPath();c.ellipse(x,y,rx,ry,a,0,Math.PI*2);c.fillStyle=f;c.fill();
  };
  const line=(x,y,u,v,w,f)=>{
    c.beginPath();c.moveTo(x,y);c.lineTo(u,v);c.lineWidth=w;c.strokeStyle=f;c.stroke();
  };
  const fade=(y,h,...colors)=>{
    const a=c.createLinearGradient(0,y,0,h);
    colors.forEach((col,i)=>a.addColorStop(i/(colors.length-1),col));return a;
  };
  const halo=(x,y,r,color)=>{
    const a=c.createRadialGradient(x,y,0,x,y,r);a.addColorStop(0,color);a.addColorStop(1,color.slice(0,7)+'00');oval(x,y,r,r,a);
  };
  return {path,line,oval,fade,halo};
}

// All positions below are in the same coordinates as collisions and aiming.
// Keep the camera on both fighters. Only the distant scenery pans more slowly.
function backdrop(c,image,cols,rows,index,x,y,w,h){
  const sw=image.width/cols,sh=image.height/rows;
  c.drawImage(image,index%cols*sw+3,Math.floor(index/cols)*sh+3,sw-6,sh-6,x,y,w,h);
}
function cutout(c,img,index,x,y,width,flip=false,rows=4){
  const sw=img.width/4,sh=img.height/rows,h=width*sh/sw;
  c.save();c.translate(x,y);
  if(flip)c.scale(-1,1);
  c.drawImage(img,index%4*sw+2,(index>>2)*sh+2,sw-4,sh-4,-width/2,-h/2,width,h);
  c.restore();
}
export function vignette(canvas,art,male,kind){
  const tile=kind==='intro'?0:(male?2:4)+(kind==='baby'?1:0);
  backdrop(canvas.getContext('2d'),art.scenes,2,3,tile,0,0,canvas.width,canvas.height);
}
export function portrait(canvas,art,male){
  const c=canvas.getContext('2d');
  c.clearRect(0,0,canvas.width,canvas.height);
  cutout(c,male?art.man:art.l,male?0:4,62,78,144);
}
function diver(c,g,d,t,art){
  const mask=g.stat('mask'),tank=mask&&g.stat('air'),geared=tank||mask&&g.stat('fins');
  const row=(geared?0:2)+(g.s.avatar==='man'?0:1);
  const sheet=mask&&!tank?art.snorkel:art.swim;
  // The head stays level while the hips and fins cycle independently of the
  // breathing bubbles. Each row has its own baseline for the diver's eyes.
  const cuts=[0,248,489,705,941],eyes=[72,308,544,764];
  const frame=Math.floor(t*(d.move?6.6:2.8))%4;
  const width=geared?154:136,scale=width/418;
  const recoil=d.flash>0?7*Math.sin(d.flash/.38*Math.PI):0;
  c.save();c.scale(d.dir,1);
  c.translate(-recoil,Math.sin(t*2.8)*2);
  if(d.time>=.8)c.rotate(.035*Math.sin(t*3));
  if(mask){
    const beam=c.createRadialGradient(58,-3,1,119,0,120);
    beam.addColorStop(0,'#fffad137');beam.addColorStop(1,'#fff6b700');
    c.fillStyle=beam;c.fillRect(-2,-120,242,240);
  }
  const y=cuts[row]+2,h=cuts[row+1]-y-2;
  c.shadowColor='#001b37a8';c.shadowBlur=6;c.shadowOffsetY=3;
  const sx=sheet.width/1672,sy=sheet.height/941;
  c.drawImage(sheet,(418*frame+2)*sx,y*sy,414*sx,h*sy,-width*.52,(y-eyes[row])*scale-13,width,h*scale);
  c.restore();
}
function beast(c,d,t,art){
  const a=d.foe;if(!a.hp)return;
  const land=d.i===4,attack=a.phase==='charge',warn=a.phase==='warn';
  const swim=[0,1,2,1][Math.floor(t*(warn?7:4))%4];
  const frame=land?(attack?2:warn?1:a.phase==='rest'?0:Math.floor(t*4)%2*3):
    attack||warn&&d.i===1?3:swim;
  const w=land?179:d.i===1?216:237;
  c.save();c.translate(a.x,a.y);
  if(land){
    inks(c).oval(0,42,86,10,'#39251159');
    if(attack)c.translate(0,-33*Math.sin(Math.PI*clamp(a.left/.52,0,1)));
  }else{
    c.translate(0,4*Math.sin(t*2.4));
    if(attack)c.rotate(Math.atan2(a.ty-a.sy,Math.abs(a.to-a.from))*a.dir);
    if(d.i===2)inks(c).halo(0,0,99,'#68ecff77');
  }
  if(a.blink>.08)c.globalAlpha=.63;
  c.shadowColor='#02173299';c.shadowBlur=8;c.shadowOffsetY=5;
  cutout(c,art.guardian,(land?8:d.i===1?0:4)+frame,0,land?-2:0,w,a.dir<0,3);
  c.restore();
}
function shoreline(c,g,d,t,l,r,H,art){
  const {line,halo}=inks(c);
  const ww=Math.max(r-l,H*1.36),hh=ww*3/8;
  backdrop(c,art.scenes,2,3,1,(l+r-ww)/2,-hh,ww,hh+2);
  c.save();c.translate(entryX,Math.sin(t*2)*2);
  if(g.s.voyage){
    c.rotate(.018*Math.sin(t*2));
    cutout(c,art.salvage,0,0,-78,202);
    line(45,4,56,130,2.3,'#534433af');
    cutout(c,art.salvage,2,56,138,40);
  }else cutout(c,art.salvage,1,-60,-25,198);
  c.restore();
  halo(entryX,1,75,'#fff7ae36');
  for(let j=0;j<40;j++){
    const x=l+(r-l)*(j+.5)/40+10*Math.cos(t*1.3+j*5);
    const y=1.8*Math.sin(t*2+x*.05);
    if(Math.abs(x-entryX)>80)line(x-13,y,x+2+13*Math.sin(j),y,1.3,'#edfffd9b');
  }
}
function underWorld(c,g,d,t,l,r,H,art){
  const {oval,halo,fade}=inks(c),rng=random(79);
  const W=r-l,cam=(l+r)/2,depth=sitesBelow[d.i].depth*24;
  // Keep a constant scale from entry to the deepest point, with space below
  // the sand for the entire descent. Crop the edges on a vertical display.
  const height=Math.max(W*.60,H*.89,depth+H*.53+100);
  const width=height*16/9;
  const x=l-(width-W)*clamp(.45+(cam-600)/1650,.12,.90);
  if(d.i===1)backdrop(c,art.wreck,1,1,0,x,0,width,height);
  else backdrop(c,art.places,2,2,[0,0,1,2][d.i],x,0,width,height);
  c.fillStyle=fade(0,height,'#00507308','#002d4a2b','#001d4187');
  c.fillRect(l,0,W,height);
  if(d.y<=H*.48+220)shoreline(c,g,d,t,l,r,H,art);
  for(let i=0;i<106;i++){
    const x=rng()*1980-240+10*Math.sin(i+t),y=(i*57+1100-t*7%1100)%1100;
    oval(x,y,.6+rng(),1.2,'#e1fff573');
  }
  // A distant shoal is dimmer and smaller than the catchable fish.
  c.save();c.globalAlpha=.55;
  for(let i=0;i<7;i++){
    const x=(t*23+1480+i*41)%2100-300;
    cutout(c,art.salvage,9+i%2,x,depth*.44+25*Math.sin(i*1.7+t*.6),24+i%3*6);
  }
  c.restore();
  const items={kelp:12,coral:13,fish:8,cache:4,mate:5,story:[6,3,7,5][d.i]};
  for(const o of diveTargets(d.i)){
    if(d.loot.includes(o.id)||o.x<l-90||o.x>r+90)continue;
    const x=o.x,y=o.y+Math.sin(2*t+x)*3,important=o.id==='story'||o.id==='mate';
    const fighting=d.foe.hp&&d.foe.phase!=='idle';
    c.save();
    if(fighting)c.globalAlpha=important?.65:.45;
    if(!fighting&&o.id!=='fish')halo(x,y,important?82:58,important?'#ffe38fc7':'#8decdc7e');
    c.shadowColor=important?'#fff7b3':'#123340b8';c.shadowBlur=important?9:4;
    if(o.id==='fish'){
      const scatter=clamp(1-dist(o,d)/135,0,1);
      for(let j=-1;j<=1;j++){
        const dx=j*(26+scatter*44),dy=j*12+Math.cos(t*3+j)*4;
        cutout(c,art.salvage,8,x+dx,y+dy+scatter*67,32,j===-1);
      }
    }else cutout(c,art.salvage,items[o.id],x,y,important?70:62);
    c.restore();
  }
}
function woods(c,t,l,r,H,art){
  const {oval}=inks(c),W=r-l,h=Math.max(H*1.23,W*.64),w=h*16/9;
  const x=l-(w-W)*clamp(.39+(l+r)/6000,.1,.91);
  backdrop(c,art.places,2,2,3,x,-h*.62+42,w,h);
  for(let i=0;i<24;i++){
    const x=(t*17+i*197)%2000-300,y=94-Math.cos(t+i)*24-i*18;
    oval(x,y,2.5,1.1,'#fff5a199',t+i);
  }
}
export function wildFrame(view,g){
  const {c,w,h,dpr,t}=view,d=g.s.explore,land=d.i===4,a=d.foe;
  const {line,path,oval,halo}=inks(c);
  const zoom=clamp(Math.min(w/(w<h?470:900),h/610),.47,1.36);
  const track=land||a.hp>0&&a.phase!=='idle';
  const z=track?Math.min(zoom,w/(Math.abs(d.x-a.x)+(land?206:264))):zoom;
  const cx=w/2,cy=h*(land?.55:.48),camX=track?(d.x+a.x)*.5:d.x;
  view.wildCam={cx,cy,x:camX,y:d.y,z};
  const left=camX-cx/z,right=camX+cx/z;
  c.setTransform(dpr,0,0,dpr,0,0);c.save();c.lineCap='round';c.lineJoin='round';
  c.translate(cx,cy);c.scale(z,z);c.translate(-camX,-d.y);
  if(land)woods(c,t,left,right,h/z,view.art);
  else underWorld(c,g,d,t,left,right,h/z,view.art);
  if(a.hp&&a.phase==='warn'){
    if(d.i===2){
      c.strokeStyle='#ff9870';c.lineWidth=3;
      c.beginPath();c.arc(a.to,a.ty,78+6*Math.sin(15*t),0,7);c.stroke();
    }
    line(a.x,a.y,a.to,a.ty,48,'#f8463654');
    c.setLineDash([13,9]);c.lineDashOffset=-t*54;
    line(a.x,a.y,a.to,a.ty,3,'#fff0a3');c.setLineDash([]);
    halo(a.x,a.y,119,'#ff3c2490');
  }
  if(a.hp&&a.phase==='charge'){
    for(let j=0;j<16;j++){
      const u=j/16,x=a.x+(a.from-a.x)*u,y=a.y+(a.sy-a.y)*u+27*Math.sin(j*1.4);
      oval(x,y,2+u*6,1+u*3,land?'#ffed9890':d.i===2?'#7deaf4b5':'#e4ffff9c');
    }
  }
  beast(c,d,t,view.art);
  if(a.hp){
    line(a.x-43,a.y-87,a.x+43,a.y-87,9,'#111832');
    line(a.x-43,a.y-87,a.x-43+86*a.hp/a.max,a.y-87,5,'#ff7056');
  }
  c.save();c.translate(d.x,d.y);
  if(d.hit>.67)c.globalAlpha=.58;
  if(d.dodge>0){c.translate(0,-Math.sin(d.dodge/dodgeSpan*Math.PI)*56);halo(0,0,65,'#c5fffe98');}
  if(land){
    if(!d.dodge)oval(0,43,41,8,'#41241169');
    view.forestActor(g,d);
  }else{
    if(d.time<.8){
      const u=d.time/.8;c.translate(-63*(1-u),-76*(1-u)-88*Math.sin(Math.PI*u));c.rotate(u*.54);
    }
    for(let j=0;j<9;j++){
      const age=(d.time*.6+j*.113)%1;
      if(d.y<age*98)continue;
      c.strokeStyle='#c4fff8a6';c.lineWidth=1.3;c.beginPath();c.arc(29*d.dir-age*29+Math.sin(t*3+j)*6,-age*98,2+j%4,0,7);c.stroke();
    }
    diver(c,g,d,t,view.art);
  }
  c.restore();
  if(d.shot){
    const s=d.shot,u=s.t/s.span;
    const reach=Math.min(62,Math.abs(s.tx-s.x)*.55);
    const start=s.x+Math.sign(s.tx-s.x)*reach;
    const x=start+(s.tx-start)*u,y=s.y+(s.ty-s.y)*u;
    c.save();c.translate(x,y);c.rotate(Math.atan2(s.ty-s.y,s.tx-start));
    line(-36,0,0,0,4,'#254146');line(-37,-.5,0,-.5,2,'#ffe4b0');
    path('M8 0L-7 -4L-4 0L-7 4Z','#fdfafa','#315160',1);c.restore();
  }
  const target=d.auto==='exit'?{x:entryX,y:0}:d.auto==='air'?{x:d.x,y:0}:targetBelow(g);
  if(target&&(!track||d.auto==='exit'||d.auto==='air')){
    const x=clamp(target.x,left+48/z,right-48/z),y=clamp(target.y-54,d.y-h*.22/z,d.y+h*.19/z);
    c.save();c.translate(x,y+Math.sin(t*4)*5);
    if(dist(target,d)>200)c.rotate(Math.atan2(target.y-d.y,target.x-d.x)-Math.PI/2);
    path('M-13 -12L0 -7L13 -12L0 8Z','#ffe98a','#664531',2);c.restore();
  }
  if(d.time>.54&&d.time<1.5&&!land){
    const f=d.time-.54;
    for(let j=0;j<22;j++)oval(entryX+f*(j-11)*9,f*(f*310-130-62*Math.sin(j)),3,4,'#cdfff9b0');
  }
  c.restore();
  if(d.hit>.6){c.fillStyle='#fd52442b';c.fillRect(0,0,w,h);}
}
