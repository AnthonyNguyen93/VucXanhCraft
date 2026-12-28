// Coordinates follow the landmarks in the 16:9 cover painting. The canvas
// holds only the moving, transparent foreground, with the same cover crop.
export function titleScene(canvas){
  const c=canvas.getContext('2d'),title=canvas.parentElement;
  const reduce=matchMedia('(prefers-reduced-motion: reduce)');
  const {sin,cos,PI}=Math,turn=PI*2;
  let seed=612;
  const random=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
  const glints=[],ripples=[];
  // Each band stops at the shoreline, the rocks, or the traveller's silhouette.
  function band(list,n,ya,yb,left,right){
    for(let i=0;i<n;i++){
      const f=random(),a=left(f),b=right(f);
      list.push([a+random()*(b-a),ya+(yb-ya)*f,random()*turn,random()]);
    }
  }
  band(glints,98,214,320,f=>926-46*f,f=>1000-48*f);
  band(glints,49,318,388,()=>845,f=>914-52*f);
  band(glints,22,300,384,()=>681,()=>753);
  band(ripples,34,347,396,f=>547-33*f,()=>735);
  band(ripples,26,307,356,()=>664,()=>754);
  band(ripples,20,210,257,()=>747,()=>782);
  const dust=Array.from({length:18},()=>[random(),random(),random()*turn]);
  function light(x,y,r,alpha){
    const g=c.createRadialGradient(x,y,0,x,y,r);
    g.addColorStop(0,'#fffbd9');g.addColorStop(.13,'#ffec9ccb');g.addColorStop(.4,'#ffe08850');g.addColorStop(1,'#ffdb7b00');
    c.globalAlpha=alpha;c.fillStyle=g;c.fillRect(x-r,y-r,r*2,r*2);
  }
  function water(t){
    for(const [x,y,k,r] of glints){
      const a=Math.max(0,sin(t*(1.9+2.1*r)+k+x*.16));
      if(a<.1)continue;
      const u=x+sin(k+t)*3,v=y+sin(t*1.5+k)*1.5;
      c.globalAlpha=a*a*.92;c.fillStyle='#fffbd6';
      c.beginPath();c.ellipse(u,v,1+a*(1.7+4*r),.45+a*.6,-.06,0,turn);c.fill();
      if(r>.85&&a>.78){
        const d=(a-.78)*27;
        c.fillRect(u-.54,v-d,1.08,2*d);light(u,v,10,.5*a);
      }
    }
    c.strokeStyle='#c1fffa';c.lineWidth=.95;
    for(const [x,y,k,r] of ripples){
      const a=(k/turn+t*(.18+.08*r))%1;
      c.globalAlpha=sin(PI*a)*.6;
      const u=x-18*a,v=y+4*a+sin(k+t*1.55);
      c.beginPath();c.moveTo(u,v);c.quadraticCurveTo(u+5,v-1.5,u+8+r*12,v-.6);c.stroke();
    }
    // Breaking crests advance from the right, curl into the cove, then dissolve.
    for(let n=0;n<3;n++){
      const a=(t*.112+n/3)%1,crest=sin(PI*a);
      c.beginPath();
      for(let j=0;j<=56;j++){
        const f=j/56;
        const x=504+115*f*f+54*(1-a)+sin(j*.5+t*2)*1.55+sin(j*2)*1.1;
        const y=373+55*f+13*a+1.3*cos(f*17+t);
        if(!j)c.moveTo(x,y);else c.lineTo(x,y);
      }
      c.strokeStyle='#d8fff8';c.globalAlpha=.2*crest;c.lineWidth=6*crest;c.stroke();
      c.setLineDash([9,2,5,4,2,1]);c.lineDashOffset=t*4;
      c.strokeStyle='#fff9df';c.globalAlpha=.9*crest;c.lineWidth=.6+1.8*crest;c.stroke();c.setLineDash([]);
    }
  }
  function gull(x,y,size,phase,bank){
    c.save();c.translate(x,y);c.rotate(bank);c.scale(size,size);
    // Shoulders lead the tips on the downstroke. Long glides between beats.
    const beat=Math.max(0,sin(phase*.18));
    const elbow=-3+sin(phase)*3.3*beat,tip=-1+sin(phase-.6)*7.7*beat;
    for(const side of [-1,1]){
      c.save();c.scale(side,1);c.beginPath();c.moveTo(0,1);
      c.quadraticCurveTo(4,elbow-2,7,elbow);
      c.quadraticCurveTo(10,elbow+.6,14,tip);
      c.quadraticCurveTo(9,elbow+2.7,6,elbow+2);c.lineTo(0,2);c.closePath();
      c.fillStyle=side===1?'#fff8da':'#e8f4f5';c.fill();
      c.strokeStyle='#23465a96';c.lineWidth=.6;c.stroke();c.restore();
    }
    c.fillStyle='#fffbee';c.beginPath();c.ellipse(0,1,1.3,2.6,-.4,0,turn);c.fill();c.restore();
  }
  function wind(t){
    for(let i=0;i<4;i++){
      const a=(t/24-i*.039+1.22)%1,k=i*2.3;
      c.globalAlpha=Math.min(1,a*10,(1-a)*9);
      const x=940-476*a,y=141-76*sin(PI*a)+13*sin(t*.57+k)+[0,10,-4,15][i];
      gull(x,y,[.96,.71,.53,.42][i],t*6.8+k,.16*sin(t*.73+k)-.1);
    }
    // Loose locks trail the knot. The painted head and backpack stay still.
    c.globalAlpha=.95;
    for(let j=0;j<5;j++){
      const gust=sin(3.4*t-j*.46)*4+sin(t*1.6-j*.37)*3;
      c.beginPath();c.moveTo(811,237+j*2);
      c.bezierCurveTo(821,257+j,837,246+j*2+gust,849+j*2,257+gust*1.6+j*2);
      c.strokeStyle=j===1?'#885635':'#372828';c.lineWidth=1.25-j*.14;c.stroke();
    }
    // Two tapered silk ends in the same gust, sampled along their length.
    for(const [x,y,span,hue] of [[887,244,30,'#dc3320'],[876,261,24,'#b72319']]){
      c.beginPath();
      for(let i=0;i<42;i++){
        const u=(i<=20?i:41-i)/20;
        const d=u*(5+7*sin(4*t-u*3+y)+3*sin(2*t-u*6));
        c.lineTo(x+span*u,y+d+(i<=20?-1:1)*(1-u)*3);
      }
      c.fillStyle=hue;c.fill();
    }
    for(const [x,y,k] of dust){
      const a=(x+t*.034)%1;
      light(60+a*400,70+y*380+sin(k+t)*10,2.7+sin(t+k),sin(a*PI)*(.42+.25*sin(t*2+k)));
    }
  }
  let last=-Infinity,showing=false,scale=1,left=0,top=0;
  function resize(){
    const w=title.clientWidth,h=title.clientHeight,d=Math.min(devicePixelRatio,1.5);
    canvas.width=Math.round(w*d);canvas.height=Math.round(h*d);
    const z=Math.max(w/1024,h/576);
    const anchor=parseFloat(getComputedStyle(title).backgroundPositionX)/100;
    scale=d*z;left=(w-1024*z)*d*anchor;top=(h-576*z)*d/2;
    c.lineCap='round';c.lineJoin='round';
  }
  window.addEventListener('resize',()=>{showing=false;});
  return now=>{
    if(title.hidden||reduce.matches||document.hidden){
      if(showing)c.clearRect(0,0,canvas.width,canvas.height);
      showing=false;return;
    }
    if(showing&&now-last<32)return;
    if(!showing){resize();showing=true;}
    last=now;
    c.clearRect(0,0,canvas.width,canvas.height);
    c.save();c.setTransform(scale,0,0,scale,left,top);
    const t=now/1000;
    water(t);wind(t);
    const pulse=Math.max(0,cos(t*.91))**12;
    light(633,119,7+pulse*21,.28+.72*pulse);
    c.restore();
  };
}
