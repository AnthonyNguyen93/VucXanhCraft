// Small, synthesized foley. No remote audio, tracks or autoplay.
export class Sounds {
  constructor(){this.muted=false;}
  enable(){
    if(!window.AudioContext||this.muted)return;
    if(!this.ctx) {
      const c=this.ctx=new AudioContext();
      this.buffer=c.createBuffer(1,c.sampleRate*3,c.sampleRate);
      const channel=this.buffer.getChannelData(0);
      for(let i=0;i<channel.length;i++)channel[i]=Math.random()*2-1;
      const source=c.createBufferSource(),filter=c.createBiquadFilter(),gain=c.createGain();
      filter.type='lowpass';filter.frequency.value=490;source.buffer=this.buffer;source.loop=true;
      source.connect(filter).connect(gain).connect(c.destination);gain.gain.value=.028;source.start();
      const lfo=c.createOscillator(),swell=c.createGain();
      lfo.frequency.value=.21;swell.gain.value=.018;lfo.connect(swell).connect(gain.gain);lfo.start();
    }
    if(this.ctx.state==='suspended')this.ctx.resume();
  }
  mute(on){
    this.muted=on;
    if(!on)this.enable();else this.ctx?.suspend();
  }
  play(key){
    const c=this.ctx;if(this.muted||!c)return;
    const [freq,end,length,level,noise]=({
      chop:[680,100,.18,.38,1],leaf:[2150,310,.25,.14,1],swing:[1100,220,.19,.27,1],
      build:[130,56,.33,.18],craft:[960,1420,.12,.05],growl:[182,62,.68,.51,1],
      drink:[240,740,.18,.062],hurt:[133,37,.24,.16],click:[390,330,.071,.032],
      bird:[2030,3130,.18,.012],
    })[key]||[440,340,.06,.026];
    const at=c.currentTime,g=c.createGain(),f=noise?c.createBiquadFilter():c.createOscillator();
    let src=f;
    if(noise){src=c.createBufferSource();src.buffer=this.buffer;f.type='lowpass';src.connect(f);}
    f.frequency.setValueAtTime(freq,at);f.frequency.exponentialRampToValueAtTime(end,at+length);
    g.gain.setValueAtTime(.0001,at);g.gain.exponentialRampToValueAtTime(level,at+.011);
    g.gain.exponentialRampToValueAtTime(.0001,at+length);
    f.connect(g).connect(c.destination);src.start();src.stop(at+length+.01);
  }
}
