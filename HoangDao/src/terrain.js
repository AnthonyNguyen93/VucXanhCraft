import { SIZE, clamp, random, shore } from './world.js';

export function surface(w,h){
  const canvas=document.createElement('canvas');canvas.width=w;canvas.height=h;
  return canvas;
}
export function ellipse(c,x,y,w,h,color,angle=0){
  c.beginPath();c.ellipse(x,y,w,h,angle,0,Math.PI*2);c.fillStyle=color;c.fill();
}
// The distance grid is shared by land colouring and surf. Texture noise is
// visual only. The precise coastline remains authoritative for gameplay.
export function paintIsland(){
  const [W,H]=SIZE,scale=3,w=W/scale,h=H/scale;
  const canvas=surface(w,h),c=canvas.getContext('2d',{alpha:false});
  const rng=random(48371),noise=new Float32Array(65536);
  for(let i=0;i<noise.length;i++)noise[i]=rng()-.5;
  const lerp=(a,b,u)=>a+(b-a)*u;
  const sample=(x,y)=>{
    const u=Math.floor(x),v=Math.floor(y),a=(v&255)*256,b=((v+1)&255)*256;
    const l=u&255,r=(u+1)&255;
    return lerp(lerp(noise[a+l],noise[a+r],x-u),lerp(noise[b+l],noise[b+r],x-u),y-v);
  };
  const img=c.createImageData(w,h),data=img.data,step=4,cols=w/step+1;
  const depths=new Float32Array(cols*(h/step+1)),waves=[];
  for(let y=0;y<=h;y+=step)for(let x=0;x<=w;x+=step){
    const d=shore(x*scale,y*scale);
    depths[(y/step)*cols+x/step]=d;
    if(d<-1&&d>-730&&rng()<(d>-45?.09:.014))waves.push([x*scale,y*scale,rng()*6.28,d]);
  }
  const colors=[
    [-750,16,75,111],[-470,10,112,144],[-230,12,154,172],[-135,26,184,188],
    [-73,68,207,193],[-43,117,219,201],[-22,174,229,207],[-9,209,233,204],
    [-5,253,254,228],[1,255,254,235],[5,218,188,129],[24,241,210,149],
    [60,255,232,171],[135,247,221,149],[174,203,209,104],[216,149,190,84],
    [315,114,171,79],[490,92,155,84],[710,98,165,90],[950,102,163,85],[3000,81,155,82],
  ];
  const ramp=new Uint8ClampedArray(3751*3);
  for(let d=-750;d<=3000;d++){
    let i=1;
    while(colors[i][0]<d)i++;
    const lo=colors[i-1],hi=colors[i],u=(d-lo[0])/(hi[0]-lo[0]);
    for(let j=0;j<3;j++)ramp[(d+750)*3+j]=lerp(lo[j+1],hi[j+1],u);
  }
  let idx=0;
  for(let y=0;y<h;y++){
    for(let x=0;x<w;x++){
      const i=(y>>2)*cols+(x>>2),fx=(x&3)/4,fy=(y&3)/4;
      const d=lerp(lerp(depths[i],depths[i+1],fx),lerp(depths[i+cols],depths[i+cols+1],fx),fy);
      const a=sample(x/65,y/65),b=sample(x/19,y/19),m=sample(x/6,y/6),s=sample(x/2,y/2);
      const mix=a+.65*b+.28*m+.2*s,land=d>0;
      let grade=d+mix*clamp(Math.abs(d)*.91,8,210);
      let light=m*15+s*13+(rng()-.5)*12+a*8;
      if(!land){
        light+=12*sample(x*.05,y*.49)+18*sample(x*.12,y*.76);
        const reef=sample(x/25,y/15)+a*.5+m*.3;
        if(reef>.19&&d<-55)light-=Math.min(29,(reef-.19)*140);
        if(Math.abs(d+27+mix*20)<2||Math.abs(d+61+mix*27)<1.4)light+=39;
      }else if(d>152){
        const open=Math.sin(x*.027+y*.024)*Math.sin(y*.042)+mix*.59;
        if(open<-.35)grade=lerp(grade,160,clamp((-open-.35)*2.5,0,.88));
        light+=b*18+a*22+s*10;
      }
      const offset=(clamp(Math.floor(grade),-750,3000)+750)*3;
      data[idx++]=ramp[offset]+light;data[idx++]=ramp[offset+1]+light;
      data[idx++]=ramp[offset+2]+light*.8;data[idx++]=255;
    }
  }
  c.putImageData(img,0,0);
  for(let i=0;i<70000;i++){
    const x=rng()*w,y=rng()*h,d=depths[(y>>2)*cols+(x>>2)];
    if(d<5)continue;
    if(d<165){
      const r=.25+rng()*1.55;
      ellipse(c,x,y,r,r*.63,'#a3753a49');ellipse(c,x+.3,y-.38,r*.8,r*.5,'#ffefc49c');
    }else{
      const shade=rng()<.52?'#2b723e52':'#eff66e51';
      for(let j=-1;j<=1;j++)ellipse(c,x+j*1.4,y+rng(),.43,1+rng()*1.3,shade,j*.52);
      if(rng()<.046)ellipse(c,x,y-1,.77,.84,rng()<.5?'#ffefd3':'#ffc94e');
    }
  }
  return {canvas,waves};
}
