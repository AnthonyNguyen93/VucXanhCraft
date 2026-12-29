import { wildFrame } from './wild-art.js';
import { sitesBelow, diveSpot } from './expedition.js';
import { BUILD, TOOL_ART, TOOLS, WEAPONS } from './data.js';
import { STRETCH, SIZE, clamp, dist, random, shore, landMetres } from './world.js';
import { WATER_SIZE } from './sea.js';
import { surface, ellipse, paintIsland } from './terrain.js';

export const sources={
  wreck:'assets/wreck.webp',places:'assets/wild-places.webp',scenes:'assets/scenes.webp',
  swim:'assets/swim.webp',snorkel:'assets/snorkel.webp',guardian:'assets/guardian.webp',salvage:'assets/salvage.webp',
  man:'assets/man.webp',actions:'assets/actions.webp',treasures:'assets/treasures.webp',
  kit:'assets/kit.webp',motion:'assets/motion.webp',battle:'assets/battle.webp',extra:'assets/extra.webp',s:'assets/sea.webp',l:'assets/life.webp',v:'assets/village.webp',f:'assets/flora.webp',i:'assets/icons.webp'};
export function loadArt(){
  return Promise.all(Object.entries(sources).map(async ([k,path])=>{
    const pic=new Image();pic.src=path;await pic.decode();return [k,pic];
  })).then(rows=>Object.fromEntries(rows));
}
function frameBox(sheet,index) {
  const x=index%4,y=index>>2;
  let left=x*313.5,top=y*313.5,right=left+313.5,bottom=top+313.5;
  if(sheet==='battle'){
    // Outstretched weapons use extra space to the right of the front foot.
    const cuts=[[0,312,627,980,1254],[0,312,627,976,1254],[0,312,627,940,1254],[0,312,627,973,1254]][y];
    left=cuts[x];right=cuts[x+1];
    if(index===2||index===6)right=1005;
    if(index===3||index===7)left=1005;
    if(index===10||index===11)top=621;
    if(index===12||index===13)top=934;
  }
  if(sheet==='f'&&index===2){left=619;right=946;}
  if(sheet==='f'&&index===1)right=614;
  if(sheet==='f'&&index===3)left=947;
  if(sheet==='v'&&index===15)left=918;
  if(sheet==='v'&&index===14)right=915;
  if(sheet==='l'&&index>=8){
    return [[10,668,302,223],[317,675,309,191],[649,640,276,263],[943,635,305,249],
      [20,943,260,299],[321,1014,305,185],[680,941,218,301],[939,959,308,268]][index-8];
  }
  if(sheet==='l'&&index===1){left=310;right=627;}
  return [left+1,top+1,right-left-2,bottom-top-2];
}
export function sprite(c,art,sheet,index,x,y,w,flip=false,angle=0){
  const img=art[sheet], [sx,sy,sw,sh]=frameBox(sheet,index);
  const scale=img.width/1254,h=sh/sw*w;
  c.save();c.translate(x,y);if(flip)c.scale(-1,1);if(angle)c.rotate(angle);
  c.drawImage(img,sx*scale,sy*scale,sw*scale,sh*scale,-w/2,-h,w,h);c.restore();
}
function glow(c,x,y,r,color){
  const grad=c.createRadialGradient(x,y,1,x,y,r);
  grad.addColorStop(0,color);grad.addColorStop(1,'rgba(255,218,111,0)');
  c.fillStyle=grad;c.fillRect(x-r,y-r,r*2,r*2);
}
function diamond(c,x,y,r,fill,stroke){
  c.beginPath();c.moveTo(x,y-r);c.lineTo(x+r,y);c.lineTo(x,y+r);c.lineTo(x-r,y);c.closePath();
  c.fillStyle=fill;c.fill();if(stroke){c.lineWidth=2;c.strokeStyle=stroke;c.stroke();}
}
function round(c,x,y,w,h,r,fill){
  c.beginPath();c.roundRect(x,y,w,h,r);c.fillStyle=fill;c.fill();
}
function label(c,x,y,text,ink='#fff8de',size=14){
  c.font='700 '+size+'px Dao,sans-serif';c.textAlign='center';c.textBaseline='middle';
  const w=c.measureText(text).width+24;
  round(c,x-w/2,y-15,w,30,15,'#0e2f32e6');c.fillStyle=ink;c.fillText(text,x,y);
}
// The eight axe and pick poses share a grip. Tint only their blades once,
// keeping highlights, motion and tool alignment identical across grades.
function copperPoses(image,male=false){
  const canvas=surface(image.width,image.height),c=canvas.getContext('2d');
  c.drawImage(image,0,0);
  const heads=male?[[49,12,15,12],[108,105,13,19],[111,118,13,15]]:
    [[106,65,12,16],[34,11,11,13],[118,93,10,14],[118,107,11,14],
    [103,65,14,23],[34,12,10,19],[115,88,11,22],[117,112,10,19]];
  c.scale(image.width/540,image.height/540);
  c.globalCompositeOperation='source-atop';
  heads.forEach(([x,y,w,h],i)=>{
    x+=i%4*135;y+=male?270:(i>>2)*135;
    const grad=c.createLinearGradient(x-w,y-h,x+w,y+h);
    grad.addColorStop(0,'#9f350ac9');grad.addColorStop(.48,'#ffab47be');
    grad.addColorStop(.65,'#ffe5a5db');grad.addColorStop(1,'#b34207c9');
    c.beginPath();c.ellipse(x,y,w,h,-.17,0,Math.PI*2);c.fillStyle=grad;c.fill();
  });
  return canvas;
}
// Keep both actors on the same contact frames for tool impacts and attacks.
// The second atlas holds the flasks, fishing rod, pick, hammer and trident.
function malePose(sheet,idx){
  const phase=idx%4,extended=phase===2||phase===3;
  if(sheet==='l')return ['man',idx<4?[1,2,1,3][idx]:0];
  if(sheet==='battle'){
    if(idx<4)return ['man',extended?13:12];
    if(idx<8)return ['actions',extended?13:12];
    if(idx<12)return ['man',14];
    return extended?['man',15]:['actions',14];
  }
  if(sheet==='extra'){
    if(idx<=3)return ['actions',idx+4];
    if(idx<8)return ['actions',extended?3:0];
    if(idx<12)return ['man',[0,5,4,5][phase]];
    return ['actions',11];
  }
  if(idx>=12)return ['actions',Math.min(2,phase)];
  if(idx>=8)return ['man',[0,5,4,5][phase]];
  return [idx<4?'man':'actions',8+Math.max(0,phase-1)];
}
export class Renderer {
  constructor(canvas,art){
    this.el=canvas;this.c=canvas.getContext('2d',{alpha:false});this.art=art;
    this.copper={motion:copperPoses(art.motion),man:copperPoses(art.man,true),actions:copperPoses(art.actions,true)};
    this.terrain=paintIsland();this.fx=[];this.zoom=1;this.t=0;this.hits=[];
    // Mirror the four edges of a small patch of deep water to make one
    // continuous repeated texture, even outside the playable chart.
    const tile=surface(600,440),tc=tile.getContext('2d');
    for(const a of [-1,1])for(const b of [-1,1]){
      tc.setTransform(a,0,0,b,300,220);
      tc.drawImage(this.terrain.canvas,0,0,300,220,0,0,300,220);
    }
    this.seaPattern=this.c.createPattern(tile,'repeat');
    this.shadow=surface(200,100);
    const ctx=this.shadow.getContext('2d');
    ctx.scale(1,.5);
    const shade=ctx.createRadialGradient(100,100,6,100,100,99);
    shade.addColorStop(0,'#152d20a3');shade.addColorStop(.45,'#24392569');shade.addColorStop(1,'#19391c00');
    ctx.fillStyle=shade;ctx.fillRect(0,0,200,200);
    const rng=random(98);
    this.motes=Array.from({length:110},()=>[rng(),rng(),rng()*6.28]);
    this.resize();
  }
  resize(){
    this.w=innerWidth;this.h=innerHeight;
    const d=this.dpr=Math.min(devicePixelRatio,1.5);
    this.el.width=Math.round(this.w*d);this.el.height=Math.round(this.h*d);
    this.scale=clamp(Math.min(this.w/1190,this.h/780),.66,1.18)*this.zoom;
    this.cx=this.w/2;this.cy=this.h*.54;
    this.shade=surface(384,Math.round(384*this.h/this.w));
    const sc=this.shade.getContext('2d'),sw=this.shade.width,sh=this.shade.height;
    const grad=sc.createRadialGradient(sw/2,sh*.54,Math.min(sw,sh)*.3,sw/2,sh*.54,Math.max(sw,sh)*.67);
    grad.addColorStop(0,'#00201a00');grad.addColorStop(1,'#00201a45');
    sc.fillStyle=grad;sc.fillRect(0,0,sw,sh);
  }
  pos(x,y){return [(x-this.x)*this.scale+this.cx,(y-this.y)*this.scale*STRETCH+this.cy];}
  world(x,y){return {x:(x-this.cx)/this.scale+this.x,y:(y-this.cy)/(this.scale*STRETCH)+this.y};}
  pick(x,y){
    return this.hits.filter(h=>x>=h.x-h.w&&x<=h.x+h.w&&y<=h.y+10&&y>=h.y-h.h)
      .sort((a,b)=>Math.hypot(a.x-x,a.y-a.h*.4-y)-Math.hypot(b.x-x,b.y-b.h*.4-y))[0]?.o;
  }
  effect(o,text,chips=false){
    this.fx.push({x:o.x,y:o.y,text,t:this.t,chips,grey:o.type==='ore'||o.type==='rock'});
  }
  sailing(g,ui){
    const {c,w,h,cx,cy,dpr,t}=this,b=g.s.voyage,goal=g.chart.marks[b.index];
    const z=clamp(Math.min(w/1140,h/730),.5,1);
    this.hits=[];
    const xy=o=>[(o.x-b.x)*z+cx,(o.y-b.y)*z+cy];
    c.setTransform(dpr,0,0,dpr,0,0);
    const ocean=c.createLinearGradient(0,0,w*.3,h);
    ocean.addColorStop(0,'#0e729b');ocean.addColorStop(.6,'#139dba');ocean.addColorStop(1,'#36c8bd');
    c.fillStyle=ocean;c.fillRect(0,0,w,h);
    this.seaPattern.setTransform(new DOMMatrix().translate(cx-b.x*z,cy-b.y*z).scale(2.1*z));
    c.globalAlpha=.29;c.fillStyle=this.seaPattern;c.fillRect(0,0,w,h);c.globalAlpha=1;
    const rng=random(5+b.i);
    const draw=(k,x,y,width,angle=0,opacity=1)=>{
      if(x< -width||x>w+width||y< -width||y>h+width)return;
      c.save();c.translate(x,y);c.rotate(angle);c.globalAlpha=opacity;
      sprite(c,this.art,'s',k,0,width*.5,width);c.restore();
    };
    for(let i=0;i<320;i++){
      const [x,y]=xy({x:rng()*WATER_SIZE,y:rng()*WATER_SIZE}),sz=rng()*120,phase=t*.5+i;
      if(i%4)draw(4,x,y,(120+sz)*z,i,.24);
      else draw(i%44===0?6:i%12===0?5:7,x+120*z*Math.sin(phase*.41),y+120*z*Math.cos(phase*.41),
        (i%44===0?286:85)*z,Math.PI/2+phase*.41,.69);
    }
    for(const [a,q,u] of this.motes){
      const x=(a*w-b.x*z%w+w+t*7)%w,y=(q*h-b.y*z%h+h)%h;
      c.strokeStyle='rgba(223,255,245,'+(.28+.22*Math.sin(u+t*2))+')';c.lineWidth=1.8;
      c.beginPath();c.moveTo(x-5,y);c.quadraticCurveTo(x,y+4,x+3+u*3,y);c.stroke();
    }
    c.strokeStyle='#cbe7daa8';c.lineWidth=5;
    c.strokeRect(cx-b.x*z,cy-b.y*z,WATER_SIZE*z,WATER_SIZE*z);
    for(const r of g.chart.reefs){
      const [x,y]=xy(r);
      c.drawImage(this.shadow,x-r.r*z*1.8,y-r.r*z*1.33,r.r*z*3.6,r.r*z*2.9);
      draw(1,x,y,r.r*2.52*z);
    }
    g.chart.boxes.forEach((o,i)=>{if(!b.crates.includes(i))draw(3,...xy(o),88*z,Math.sin(t*1.5)*.14);});
    const [gx,gy]=xy(goal);
    if(g.night||g.weather==='Mưa'){
      c.fillStyle=g.night?'#09193d64':'#21354544';c.fillRect(0,0,w,h);
    }
    glow(c,gx,gy,156*z,'#ffed76b5');
    c.beginPath();c.arc(gx,gy,z*(84+6*Math.sin(t*3)),0,Math.PI*2);
    c.strokeStyle='#ffefa3';c.lineWidth=3;c.stroke();
    draw(2,gx,gy,110*z,t*.3);
    c.save();c.translate(cx,cy);c.rotate(b.a+Math.PI/2);
    if(b.moving)for(let i=1;i<=18;i++){
      const n=(i+t*5)%18;
      for(const side of [-1,1])ellipse(c,side*(21+n*1.6+Math.sin(n*.6)*5)*z,(n*7)*z,4*z,11*z,'rgba(232,255,246,'+(.4-n*.02)+')');
    }
    ellipse(c,0,0,36*z,63*z,'#063d5669');c.restore();
    draw(0,cx,cy,137*z,b.a+Math.PI/2,b.guard>0&&Math.cos(t*16)<0?.7:1);
    const site=sitesBelow[b.route??diveSpot(g)];
    for(let j=0;j<19;j++){
      const n=(t*.36+j*.06)%1;
      c.strokeStyle='rgba(206,255,246,'+(1-n)*.85+')';c.lineWidth=1.3;
      c.beginPath();c.arc(cx+(90+Math.cos(j*7)*34)*z,cy+(80-164*n)*z,1+j%5,0,7);c.stroke();
    }
    label(c,cx,cy+95*z,(b.anchored?'⚓ ':'')+site.name+' · '+site.depth+' m');
    const a=Math.atan2(gy-cy,gx-cx),r=Math.min(w*.34,h*.29,dist(b,goal)*z);
    const x=cx+Math.cos(a)*r,y=cy+Math.sin(a)*r;
    if(r<dist(b,goal)*z){
      c.save();c.translate(x,y);c.rotate(a);c.fillStyle='#ffdf76';c.strokeStyle='#76572a';
      c.beginPath();c.moveTo(19,0);c.lineTo(-8,11);c.lineTo(-3,0);c.lineTo(-8,-11);c.closePath();c.stroke();c.fill();c.restore();
    }
    label(c,x,y+31,Math.ceil(dist(b,goal)/10)+' m');
    if(ui.dest)diamond(c,...xy(ui.dest),8,'#ffffffab');
  }
  forestActor(g,d){
    const attacking=d.flash>0;
    let sheet=d.move&&!attacking?'l':'battle';
    const windup=attacking?clamp(Math.floor((.38-d.flash)*14),0,3):0;
    let idx=sheet==='l'?Math.floor(this.t*11)%4:g.weapon.row*4+windup;
    if(sheet==='l'){
      const width=g.s.weapon==='blade'?58:93;
      sprite(this.c,this.art,'kit',TOOL_ART[g.s.weapon],-d.dir*16,width/2-24,width,d.dir>0);
    }
    if(g.s.avatar==='man')[sheet,idx]=malePose(sheet,idx);
    const [,,w,h]=frameBox(sheet,idx);
    sprite(this.c,this.art,sheet,idx,d.dir*(windup>=2?19:0),43,122*w/h,d.dir<0);
  }
  drawActor(g,x,y,size){
    const {c,t,scale:z,art}=this,{p,work,pose,fishing}=g;
    let sheet='l',idx=g.moving?Math.floor(t*(g.dash?21:10))%4:p.look<0?5:4;
    let d=p.dir,lift=g.moving?Math.abs(Math.sin(t*15))*3:Math.sin(t*3)*1.3;
    const phase=(frames,progress)=>frames[Math.min(frames.length-1,Math.floor(progress*frames.length))];
    if(work){
      const u=1-work.left/work.time,v=(u*work.cycles)%1,o=work.o;
      const taking=work.kind==='lift';
      sheet=taking&&o.type!=='stick'?'extra':work.kind==='blade'?'battle':'motion';
      idx=taking?8+phase([0,1,2,2,3],u):
        (work.kind==='blade'?12:work.kind==='pick'?4:0)+phase([0,1,1,2,3,3,2],v);
      const lean=clamp(Math.min(u,1-u)*5,0,1);
      const trunk=o.frame===0?(o.flip?1:-1)*o.size*.22:0;
      x+=clamp(o.x-p.x+trunk-d*(taking?28:54),-33,33)*z*lean;
      y+=clamp((o.y-p.y)*STRETCH,-32,32)*z*lean;
      lift=0;
    }else if(fishing){
      sheet='extra';idx=fishing.t<.54?phase([0,1,2],fishing.t/.54):2;
      lift=Math.sin(t*4)*1.8;
    }else if(pose){
      const u=pose.t/pose.duration;
      d=pose.dir;lift=0;
      if(pose.strike){
        sheet='battle';
        idx=WEAPONS[pose.kind].row*4+phase(pose.kind==='bow'?[0,1,2,2,3,3,3]:[0,1,2,2,3],u);
        if(pose.kind!=='bow'){
          const [tx,ty]=this.pos(pose.target.x,pose.target.y);
          const lean=Math.sin(u*Math.PI);
          x+=clamp(tx-x-d*64*z,-44*z,44*z)*lean;
          y+=clamp(ty-y,-43*z,43*z)*lean;
          if(pose.kind==='blade'&&u>.26&&u<.75){
            c.save();c.beginPath();c.strokeStyle='#fff2b9a8';c.lineWidth=3*z;
            c.ellipse(x,y-34*z,62*z,23*z,0,Math.PI*(u*3-1.1),Math.PI*(u*3+.1));
            c.stroke();c.restore();
          }
        }
        if(pose.kind==='bow'&&u>.56&&u<.70){
          const [tx,ty]=this.pos(pose.target.x,pose.target.y);
          const dx=tx-x,dy=ty-y+41*z,a=clamp((u-.56)/.13,0,1);
          c.save();c.translate(x+dx*a,y-69*z+dy*a);c.rotate(Math.atan2(dy,dx)+Math.PI/4);
          sprite(c,art,'kit',15,0,16*z,32*z);c.restore();
        }
      }else if(pose.kind==='drink'){
        sheet='motion';idx=12+phase([0,1,2,3,3,2,1],u);
      }else{
        sheet='extra';
        idx=pose.kind==='lift'?8+phase([0,1,2,2,3],u):pose.kind==='eat'?4+phase([0,1,2,2,3],u):
          pose.kind==='hammer'?12+phase([0,1,2,3,1,2,3],u):3;
      }
    }else if(!g.moving&&g.weapon){
      sheet='battle';idx=g.weapon.row*4;
    }
    if(g.invul>0&&Math.floor(t*10)%2)c.globalAlpha=.61;
    // Some extended poses extend outside the standard 1/4 width cell.
    // Keep a constant projected height and plant the feet at the same level.
    const walking=sheet==='l';
    if(g.s.avatar==='man')[sheet,idx]=malePose(sheet,idx);
    const box=frameBox(sheet,idx);
    const width=size*box[2]/box[3];
    if(g.moving&&g.weapon&&walking){
      const carried={blade:45,spear:78,bow:61,harpoon:76}[g.s.weapon];
      sprite(c,art,'kit',TOOL_ART[g.s.weapon],x-d*13*z,y-(60-carried/2+lift)*z,carried*z,d>0);
    }
    const upgraded=work&&((work.kind==='axe'&&g.stat('bronze'))||(work.kind==='pick'&&g.stat('drill')));
    sprite(c,upgraded?this.copper:art,sheet,idx,x+(sheet==='battle'&&box[2]>330?d*7*z:0),y-lift*z,width,d<0);
    c.globalAlpha=1;
  }
  frame(g,ui,dt){
    const {p,s}=g,{w,h,dpr,c,scale:z,cx,cy}=this;
    this.t+=dt;
    const t=this.t;
    if(s.explore){this.hits=[];wildFrame(this,g);return;}
    if(s.voyage){this.sailing(g,ui);return;}
    this.x=p.x;this.y=p.y;
    const X=p.x-cx/z,Y=p.y-cy/(z*STRETCH),W=w/z,H=h/(z*STRETCH);
    c.setTransform(dpr,0,0,dpr,0,0);c.fillStyle='#16688a';c.fillRect(0,0,w,h);
    c.drawImage(this.terrain.canvas,X/3,Y/3,W/3,H/3,0,0,w,h);
    c.lineCap='round';
    for(const [x,y,seed,depth] of this.terrain.waves){
      if(x<X-50||x>X+W+50||y<Y-30||y>Y+H+30)continue;
      const a=t*(.69+seed*.09)+seed,[u,v]=this.pos(x+Math.cos(a)*11,y+Math.sin(a)*5);
      const l=(depth<-50?13:7)*z;
      c.beginPath();c.moveTo(u-l,v);c.quadraticCurveTo(u,v+3,u+l,v);
      c.strokeStyle='rgba(245,255,246,'+(.28+.26*Math.sin(a))+')';c.lineWidth=z*(1+seed*.28);c.stroke();
    }
    if(ui.dest){
      const [u,v]=this.pos(ui.dest.x,ui.dest.y);
      ellipse(c,u,v,z*14,z*8,'#ffffff72');diamond(c,u,v,5,'#fff5a4');
    }
    this.hits=[];
    const objects=[],lights=[];
    function add(o) {
      if(o.x<X-o.size||o.x>X+W+o.size||o.y<Y-70||o.y>Y+H+o.size*1.5)return;
      if(o.id&&!g.visible(o))return;
      objects.push(o);
    }
    for(const o of g.world.decor)if(!s.buildings.some(b=>dist(o,b)<b.size*.7))add(o);
    for(const o of g.objects)add(o);
    objects.push({x:p.x,y:p.y,kind:'self',size:107});
    // Keep the survivor readable under tall roofs and canopies.
    objects.sort((a,b)=>(a.kind==='self')-(b.kind==='self')||a.y-b.y);
    for(const o of objects){
      const [x,y]=this.pos(o.x,o.y),size=o.size*z;
      const tree=o.kind==='node'&&o.size>128;
      const r=size*(o.kind==='self'?.32:tree?.81:.57);
      c.drawImage(this.shadow,x-r*1.07,y-r*.45,r*2,r*.85);
      if(tree)c.drawImage(this.shadow,x-r*1.28,y-r*.79,r*2.36,r*1.14);
      if(o.phase==='aim'){
        c.save();c.translate(x,y);c.scale(z,z*STRETCH);c.rotate(o.angle);
        round(c,0,-32,260,64,27,'#d73b217f');round(c,11,-3,236,6,2,'#ffdda1d6');c.restore();
      }
    }
    const marker=ui.pin||ui.step?.target,near=g.nearby(marker);
    let anchor;
    for(const o of objects){
      const [x,y]=this.pos(o.x,o.y),size=o.size*z;
      const me=o.kind==='self',animal=o.kind==='animal',dec=o.kind==='decor';
      const hover=o===ui.hover,interact=o===near||o===g.work?.o;
      if(interact||hover){
        c.beginPath();c.ellipse(x,y,Math.max(25,size*.44),Math.max(12,size*.17),0,0,Math.PI*2);
        c.strokeStyle=hover?'#fff8d8':'#fff1a2';c.lineWidth=2.5;c.stroke();
        c.fillStyle='#ffe8974d';c.fill();
      }
      if(me){
        this.drawActor(g,x,y,size);
        continue;
      }
      if(o.type==='home'&&g.stat('wedding')){
        const mai=g.s.avatar==='man';
        sprite(c,this.art,mai?'l':'actions',mai?7:15,x+76*z,y+10*z,94*z,true);
        if(g.stat('child'))sprite(c,this.art,'salvage',11,x+48*z,y+25*z,62*z);
      }
      const bob=animal?Math.sin(t*(o.run?16:5)+o.x*.1)*z*2:0;
      const swing=g.work?.o===o&&g.work.kind!=='lift'?((1-g.work.left/g.work.time)*g.work.cycles)%1:0;
      const angle=swing>.68?-.049*Math.sin((swing-.68)*19)*p.dir*(o.flip?-1:1):
        dec||o.sheet==='f'&&o.size>130?.009*Math.sin(t*1.7+o.x):0;
      if(o.y>=p.y&&Math.abs(x-cx)<size*.41&&y-cy<size*.9&&!dec)c.globalAlpha=.61;
      else if(o.hit>0)c.globalAlpha=.57;
      if(o.sheet==='well'){
        sprite(c,this.art,'s',11,x,y+size*.15,size);
        sprite(c,this.art,'i',8,x,y-size+4*Math.sin(t*2),size*.32);
      }else if(o.sheet==='fish'){
        ellipse(c,x,y,size*.56,size*.24,'#f0fffe68');
        sprite(c,this.art,'i',6,x,y+size*.16,size*.68,false,Math.sin(t)*.16);
      }else if(o.sheet==='buoy'){
        round(c,x-8,y-52,16,53,8,'#e75224');round(c,x-8,y-42,16,9,0,'#fff');
      }else {
        sprite(c,this.art,o.sheet,o.frame,x,y+bob+size*.055,size,o.flip,angle);
      }
      c.globalAlpha=1;
      if(dec)continue;
      this.hits.push({o,x,y,w:Math.max(17,size*(o.sheet==='l'&&!animal?.26:.42)),h:Math.max(26,size*(animal?.67:.87))});
      if(o.id==='mai'||o.id==='bay')label(c,x,y-size-13,o.name,'#ffeead',12);
      if(animal&&(o.phase==='aim'||o.type==='boar'&&dist(p,o)<254||o.hit>0||hover&&g.weapon)){
        const inRange=g.weapon&&dist(p,o)<=g.weapon.reach;
        label(c,x,y-size*.83,o.phase==='aim'?(inRange&&['spear','harpoon'].includes(s.weapon)?'Đỡ ngay · F':'Né ngay!'):o.name+' · '+Math.max(0,o.hp)+' HP',inRange?'#ffe39d':'#ffb9a1',12);
      }
      if(o.type==='fire'||o.sheet==='s'&&o.frame===15||(o.id==='light'&&s.ending))lights.push([x,y-size*(o.type==='fire'?.41:.76)]);
      if(o===marker||hover)anchor=[x,y-size*(animal?.74:1)-9,o];
      if(o.damage)label(c,x,y-size,'Cần sửa','#ffafa0');
      if(o.type==='plot'&&!ui.placing&&(dist(p,o)<190||hover||o.crop))label(c,x,y-size*.77,!o.crop?'Gieo hạt':o.crop==='dry'?'Tưới nước':
        o.crop>s.time?Math.ceil(o.crop-s.time)+' s':'Thu hoạch','#fff3bb',12);
      if(o.id.startsWith('note'))diamond(c,x,y-size-3*Math.sin(t*4),6,'#ffe08c','#fff7cf');
    }
    if(ui.placing){
      const {type,move}=ui.placing,[x,y]=this.pos(ui.cursor.x,ui.cursor.y);
      const size=(move?.size||BUILD[type][2])*z;
      const block=g.location(type,ui.cursor.x,ui.cursor.y,move);
      ellipse(c,x,y,size*.56,size*.2,block?'#ec443d8f':'#95fa8291');
      c.globalAlpha=.78;sprite(c,this.art,type.startsWith('decor')?'s':'v',move?.frame??BUILD[type][1],x,y,size);c.globalAlpha=1;
      if(block)label(c,x,Math.max(35,y-size-15),block);
    }
    const night=clamp((Math.abs(g.hour-11.8)-5.86)/2.2,0,1);
    const rain=g.weather!=='Nắng';
    if(night||rain){
      c.fillStyle='rgba(12,27,68,'+(.52*night+(rain?.13:0))+')';c.fillRect(0,0,w,h);
      glow(c,cx,cy-30,z*203,'rgba(255,232,159,'+night*.36+')');
    }
    if(night>0&&night<1){
      c.fillStyle='rgba(255,139,61,'+Math.sin(night*Math.PI)*.19+')';c.fillRect(0,0,w,h);
    }
    for(const [x,y] of lights){
      glow(c,x,y,(204+Math.sin(t*9)*11)*z,'#ffb032a0');
      for(let i=0;i<10;i++)ellipse(c,x+Math.cos(i+t*2)*11,y-(i*17+t*50)%83,1.7,2.8,'#ffda6b');
    }
    for(const [a,b,seed] of this.motes){
      const x=(w*a+t*19)%w,y=h*b+Math.cos(t+seed)*19;
      if(rain) {
        const v=(h*b+t*510)%h;
        c.strokeStyle='#cceaff7a';c.lineWidth=1.2;c.beginPath();c.moveTo(x,v);c.lineTo(x-5,v+19);c.stroke();
      }else if(seed<2.7&&Math.sin(t+seed*5)>0)ellipse(c,x,y,1.6,1.6,night?'#fff7ac':'#fffcd883');
    }
    c.drawImage(this.shade,0,0,w,h);
    if(marker&&!ui.placing&&!g.work&&!g.fishing){
      const [x,y]=this.pos(marker.x,marker.y);
      const a=Math.atan2(y-cy,x-cx);
      const r=Math.min((w/2-37)/Math.abs(Math.cos(a)),(h*.37-28)/Math.abs(Math.sin(a)));
      const off=Math.hypot(x-cx,y-cy)>r;
      const u=off?cx+Math.cos(a)*r:x,v=off?cy+Math.sin(a)*r:Math.max(67,y-(marker.size||25)*z-24+Math.sin(t*3)*4);
      diamond(c,u,v,13,'#f5bf54','#fff4c0');diamond(c,u,v,6,'#77512b');
      if(off){
        c.save();c.translate(u,v);c.rotate(a);c.fillStyle='#fff9c7';
        c.beginPath();c.moveTo(22,0);c.lineTo(12,-6);c.lineTo(12,6);c.fill();c.restore();
        label(c,clamp(u,94,w-94),v+32,(marker.name?marker.name+' · ':'')+Math.ceil(landMetres(dist(p,marker)))+' m','#ffdf8a',12);
      }
    }
    if(anchor&&anchor[2]===ui.hover&&!ui.placing)label(c,anchor[0],anchor[1]-37,g.prompt(anchor[2]));
    if(g.work) {
      const tool=g.work.kind, key=tool==='axe'&&g.stat('bronze')?'bronze':tool==='pick'&&g.stat('drill')?'drill':tool;
      if(TOOLS[key]){
        label(c,cx+8,cy+49,TOOLS[key][0],key!==tool?'#ffce75':'#fff6d3',12);
        sprite(c,this.art,'kit',TOOL_ART[key],cx-47,cy+63,30);
      }
      round(c,cx-46,cy+17,92,9,5,'#102526a8');round(c,cx-44,cy+19,88*(1-g.work.left/g.work.time),5,4,'#ffe495');
    }
    this.fx=this.fx.filter(f=>t-f.t<1.35);
    for(const f of this.fx) {
      const [x,y]=this.pos(f.x,f.y),k=t-f.t;
      c.globalAlpha=clamp((1.35-k)*2,0,1);
      if(f.chips){
        c.globalAlpha=clamp((.48-k)*4,0,1);
        for(let j=0;j<7;j++)ellipse(c,x+Math.cos(j*2)*k*116*z,y-22*z+(-148*k+285*k*k+Math.sin(j)*k*60)*z,5*z,2*z,
          f.grey?'#dbe2ef':'#eec57f',j+k*6);
      }else if(f.text)label(c,clamp(x,90,w-90),y-111-k*53,f.text,'#ffeca0');
      else for(let j=0;j<8;j++)ellipse(c,x+Math.cos(j*3)*k*50,y-78*k+65*k*k+Math.sin(j)*14,3,2,'#ffe18b');
      c.globalAlpha=1;
    }
  }
}
