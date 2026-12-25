// Sea Garden — organikus procedurális WebAudio hangtér (külső fájl nélkül)

class SoundEngine {
  constructor() {
    this.ctx = null;
    this.master = null;
    this.volume = 0.65;
    this.ambientNode = null;
    this.ambientGain = null;
    this.ambientMuffle = null;
    this.ambientName = null;
    this.motorOsc = null;
    this.motorFilt = null;
    this.timerId = null;
    this.unlocked = false;
  }

  unlock() {
    if (this.unlocked) return;
    try {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return;
      this.ctx = new AC();
      this.master = this.ctx.createGain();
      this.master.gain.value = this.volume;
      this.master.connect(this.ctx.destination);
      if (this.ctx.state === "suspended") this.ctx.resume().catch(() => {});
      this.unlocked = true;
    } catch {
      this.unlocked = false;
    }
  }

  setVolume(level0to10) {
    this.volume = Math.max(0, Math.min(1, level0to10 / 10)) * 0.7;
    if (this.master && this.ctx) {
      this.master.gain.setTargetAtTime(this.volume, this.ctx.currentTime, 0.05);
    }
  }

  _noiseBuffer(seconds = 3.0) {
    const sr = this.ctx.sampleRate;
    const buf = this.ctx.createBuffer(1, Math.floor(sr * seconds), sr);
    const d = buf.getChannelData(0);
    for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    return buf;
  }

  stopAmbient() {
    if (this.timerId) {
      clearInterval(this.timerId);
      this.timerId = null;
    }
    if (this.ambientGain && this.ctx) {
      try {
        this.ambientGain.gain.setTargetAtTime(0, this.ctx.currentTime, 0.25);
      } catch {}
    }
    const old = this.ambientNode;
    if (old) {
      setTimeout(() => {
        try {
          if (Array.isArray(old)) old.forEach((n) => n.stop && n.stop());
          else if (old.stop) old.stop();
        } catch {}
      }, 450);
    }
    this.ambientNode = null;
    this.ambientGain = null;
    this.ambientMuffle = null;
    this.ambientName = null;
    this.motorOsc = null;
    this.motorFilt = null;
  }

  setAmbientMuffle(k) {
    if (!this.ctx || !this.ambientMuffle) return;
    const clamped = Math.max(0, Math.min(1, k));
    const freq = 8000 * Math.pow(360 / 8000, clamped);
    this.ambientMuffle.frequency.setTargetAtTime(freq, this.ctx.currentTime, 0.22);
  }

  setMotorSpeed(k) {
    if (!this.ctx || !this.motorOsc || !this.motorFilt) return;
    const clamped = Math.max(0.6, Math.min(2.8, k));
    const freq = 42 + (clamped - 0.6) * 11.8;
    const cutoff = 95 + (clamped - 0.6) * 48;
    this.motorOsc.frequency.setTargetAtTime(freq, this.ctx.currentTime, 0.12);
    this.motorFilt.frequency.setTargetAtTime(cutoff, this.ctx.currentTime, 0.12);
  }

  setAmbient(name) {
    if (this.ambientName === name) return;
    this.stopAmbient();
    if (!name || !this.unlocked || !this.ctx) {
      this.ambientName = name;
      return;
    }
    this.ambientName = name;
    const ctx = this.ctx;
    const out = ctx.createGain();
    out.gain.value = 0.001;
    const muffle = ctx.createBiquadFilter();
    muffle.type = "lowpass";
    muffle.frequency.value = 8000;
    muffle.Q.value = 0.7;
    out.connect(muffle).connect(this.master);
    this.ambientGain = out;
    this.ambientMuffle = muffle;

    const nodes = [];
    const makeNoise = (cutoff, q, level) => {
      const src = ctx.createBufferSource();
      src.buffer = this._noiseBuffer(4.0);
      src.loop = true;
      const filt = ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = cutoff;
      filt.Q.value = q;
      const g = ctx.createGain();
      g.gain.value = level;
      src.connect(filt).connect(g).connect(out);
      src.start();
      nodes.push(src);
    };

    if (name === "rain") {
      makeNoise(1100, 0.4, 0.14);
      makeNoise(260, 0.6, 0.12);
      out.gain.setTargetAtTime(0.65, ctx.currentTime, 0.6);
    } else if (name === "office") {
      makeNoise(220, 0.5, 0.09);
      const hum = ctx.createOscillator();
      hum.type = "sine";
      hum.frequency.value = 100;
      const hg = ctx.createGain();
      hg.gain.value = 0.015;
      hum.connect(hg).connect(out);
      hum.start();
      nodes.push(hum);
      out.gain.setTargetAtTime(0.55, ctx.currentTime, 0.5);
    } else if (name === "canteen" || name === "mall") {
      makeNoise(420, 0.3, 0.1);
      makeNoise(160, 0.5, 0.08);
      out.gain.setTargetAtTime(0.55, ctx.currentTime, 0.5);
    } else if (name === "motor") {
      const osc = ctx.createOscillator();
      osc.type = "sawtooth";
      osc.frequency.value = 46;
      const filt = ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 110;
      const g = ctx.createGain();
      g.gain.value = 0.12;
      osc.connect(filt).connect(g).connect(out);
      osc.start();
      nodes.push(osc);
      this.motorOsc = osc;
      this.motorFilt = filt;
      makeNoise(280, 0.4, 0.10);
      out.gain.setTargetAtTime(0.62, ctx.currentTime, 0.5);
    } else if (name === "clock") {
      makeNoise(350, 0.4, 0.03);
      out.gain.setTargetAtTime(0.6, ctx.currentTime, 0.4);
      this.timerId = setInterval(() => {
        if (!this.ctx || this.ambientName !== "clock") return;
        this._tone(2400 + (Math.random() - 0.5) * 90, 0.014, 0.025, "triangle");
      }, 1000);
    } else if (name === "drip") {
      makeNoise(650, 0.4, 0.05);
      out.gain.setTargetAtTime(0.6, ctx.currentTime, 0.5);
      this.timerId = setInterval(() => {
        if (!this.ctx || this.ambientName !== "drip") return;
        this._sweep(880 + Math.random() * 80, 1460, 0.055, 0.045);
      }, 2200);
    } else if (name === "balaton") {
      makeNoise(520, 0.35, 0.11);
      const osc = ctx.createOscillator();
      osc.type = "sine";
      osc.frequency.value = 196;
      const hg = ctx.createGain();
      hg.gain.value = 0.012;
      osc.connect(hg).connect(out);
      osc.start();
      nodes.push(osc);
      out.gain.setTargetAtTime(0.7, ctx.currentTime, 0.8);
      this.timerId = setInterval(() => {
        if (!this.ctx || this.ambientName !== "balaton") return;
        this._sweep(190, 230, 0.24, 0.03);
      }, 2600);
    }
    this.ambientNode = nodes;
  }

  _tone(freq, dur, vol, type = "sine") {
    if (!this.unlocked || !this.ctx || this.volume <= 0.001) return;
    const now = this.ctx.currentTime;
    const osc = this.ctx.createOscillator();
    osc.type = type;
    osc.frequency.value = freq;
    const g = this.ctx.createGain();
    g.gain.setValueAtTime(0.001, now);
    g.gain.linearRampToValueAtTime(vol, now + 0.004);
    g.gain.exponentialRampToValueAtTime(0.001, now + dur);
    osc.connect(g).connect(this.master);
    osc.start(now);
    osc.stop(now + dur + 0.01);
  }

  _sweep(f0, f1, dur, vol) {
    if (!this.unlocked || !this.ctx || this.volume <= 0.001) return;
    const now = this.ctx.currentTime;
    const osc = this.ctx.createOscillator();
    osc.type = "sine";
    osc.frequency.setValueAtTime(f0, now);
    osc.frequency.exponentialRampToValueAtTime(f1, now + dur);
    const g = this.ctx.createGain();
    g.gain.setValueAtTime(0.001, now);
    g.gain.linearRampToValueAtTime(vol, now + 0.01);
    g.gain.exponentialRampToValueAtTime(0.001, now + dur);
    osc.connect(g).connect(this.master);
    osc.start(now);
    osc.stop(now + dur + 0.02);
  }

  play(name, opt = {}) {
    if (!this.unlocked || !this.ctx || this.volume <= 0.001) return;
    const now = this.ctx.currentTime;
    if (name === "letter") {
      const mul = opt.pitchMul || 1.0;
      this._tone((450 + Math.random() * 110) * mul, 0.022, 0.028, "sine");
    } else if (name === "step") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.08);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 260 + Math.random() * 150;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.075 + Math.random() * 0.03, now);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.058);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.07);
    } else if (name === "crunch") {
      for (let i = 0; i < 6; i++) {
        const t = now + i * 0.032 + Math.random() * 0.015;
        const src = this.ctx.createBufferSource();
        src.buffer = this._noiseBuffer(0.04);
        const filt = this.ctx.createBiquadFilter();
        filt.type = "bandpass";
        filt.frequency.value = 1800 + Math.random() * 1400;
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.16, t);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.035);
        src.connect(filt).connect(g).connect(this.master);
        src.start(t);
        src.stop(t + 0.04);
      }
    } else if (name === "click") {
      this._tone(1600, 0.035, 0.12, "square");
    } else if (name === "clink") {
      // Crisp glass cosmetic jar tap
      this._sweep(2400, 1850, 0.048, 0.09);
      this._tone(3120, 0.025, 0.035, "triangle");
    } else if (name === "rattle") {
      // Hollow metallic shutter rattle (two quick bursts)
      for (let i = 0; i < 2; i++) {
        const t = now + i * 0.075;
        const src = this.ctx.createBufferSource();
        src.buffer = this._noiseBuffer(0.06);
        const filt = this.ctx.createBiquadFilter();
        filt.type = "bandpass";
        filt.frequency.value = 480 + i * 110;
        filt.Q.value = 2.0;
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.14, t);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.055);
        src.connect(filt).connect(g).connect(this.master);
        src.start(t);
        src.stop(t + 0.06);
      }
    } else if (name === "focus") {
      // Soft airy resonant hush when tuning myopia echo
      this._sweep(520, 640, 0.34, 0.045);
    } else if (name === "wiper") {
      // Gentle rubber windshield wiper sweep
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.28);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.setValueAtTime(340, now);
      filt.frequency.linearRampToValueAtTime(620, now + 0.14);
      filt.frequency.linearRampToValueAtTime(320, now + 0.27);
      filt.Q.value = 1.6;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.075, now + 0.06);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.27);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.28);
    } else if (name === "ding") {
      this._tone(880, 0.55, 0.14, "sine");
      this._tone(1320, 0.4, 0.05, "sine");
    } else if (name === "beep") {
      this._tone(1980, 0.09, 0.12, "sine");
    } else if (name === "bag") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.16);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = 2400;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.08, now);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.14);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.15);
    } else if (name === "knock") {
      this._sweep(145, 72, 0.08, 0.18);
    } else if (name === "spray") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.16);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "highpass";
      filt.frequency.value = 3200;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.11, now + 0.015);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.14);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.15);
    } else if (name === "shutter") {
      this._tone(2100, 0.018, 0.06, "square");
      setTimeout(() => this._tone(1600, 0.015, 0.04, "square"), 28);
    } else if (name === "chord") {
      // Warm slightly-detuned upright piano C-major triad
      const freqs = [261.6, 331.2, 390.5];
      for (let i = 0; i < freqs.length; i++) {
        const osc = this.ctx.createOscillator();
        osc.type = i === 0 ? "triangle" : "sine";
        osc.frequency.value = freqs[i];
        const g = this.ctx.createGain();
        const t = now + i * 0.022;
        g.gain.setValueAtTime(0.001, t);
        g.gain.linearRampToValueAtTime(i === 0 ? 0.085 : 0.065, t + 0.018);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.92);
        osc.connect(g).connect(this.master);
        osc.start(t);
        osc.stop(t + 0.95);
      }
    } else if (name === "mew") {
      // Soft two-pitch gentle cat chirp
      const osc = this.ctx.createOscillator();
      osc.type = "sine";
      osc.frequency.setValueAtTime(680, now);
      osc.frequency.linearRampToValueAtTime(860, now + 0.055);
      osc.frequency.exponentialRampToValueAtTime(580, now + 0.14);
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.05, now + 0.02);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.14);
      osc.connect(g).connect(this.master);
      osc.start(now);
      osc.stop(now + 0.16);
    } else if (name === "splash") {
      // Bright quick water-droplet noise + soft pop
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.14);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.setValueAtTime(900, now);
      filt.frequency.exponentialRampToValueAtTime(2200, now + 0.12);
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.10, now + 0.01);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.13);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.14);
      this._sweep(520, 940, 0.065, 0.05);
    } else if (name === "honk") {
      // Warm muted 1988 European two-tone car horn
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 920;
      filt.connect(this.master);
      for (const f of [410, 515]) {
        const osc = this.ctx.createOscillator();
        osc.type = "triangle";
        osc.frequency.value = f;
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.001, now);
        g.gain.linearRampToValueAtTime(0.075, now + 0.015);
        g.gain.setValueAtTime(0.065, now + 0.13);
        g.gain.exponentialRampToValueAtTime(0.001, now + 0.19);
        osc.connect(g).connect(filt);
        osc.start(now);
        osc.stop(now + 0.21);
      }
    } else if (name === "radio") {
      // Gentle muffled 3-note vintage FM chime
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 900;
      filt.connect(this.master);
      const notes = [392, 494, 587];
      notes.forEach((f, i) => {
        const t = now + i * 0.14;
        const osc = this.ctx.createOscillator();
        osc.type = "sine";
        osc.frequency.value = f;
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.001, t);
        g.gain.linearRampToValueAtTime(0.036, t + 0.012);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.24);
        osc.connect(g).connect(filt);
        osc.start(t);
        osc.stop(t + 0.26);
      });
    } else if (name === "tumble") {
      // Three staggered hollow wooden block clacks
      const delays = [0, 0.065, 0.145];
      delays.forEach((d, i) => {
        const t = now + d;
        const osc = this.ctx.createOscillator();
        osc.type = "sine";
        osc.frequency.setValueAtTime(220 - i * 32, t);
        osc.frequency.exponentialRampToValueAtTime(92, t + 0.055);
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.001, t);
        g.gain.linearRampToValueAtTime(0.14 - i * 0.02, t + 0.005);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.06);
        osc.connect(g).connect(this.master);
        osc.start(t);
        osc.stop(t + 0.07);
      });
    } else if (name === "pianoNote") {
      // Warm slightly-detuned upright piano single note for playable 1-octave keyboard
      const freq = opt.freq || 261.63;
      const osc1 = this.ctx.createOscillator();
      osc1.type = "triangle";
      osc1.frequency.value = freq;
      const osc2 = this.ctx.createOscillator();
      osc2.type = "sine";
      osc2.frequency.value = freq * 1.0025;
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.setValueAtTime(Math.min(2800, freq * 5.2), now);
      filt.frequency.exponentialRampToValueAtTime(Math.max(420, freq * 1.6), now + 0.72);
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.11, now + 0.012);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.85);
      osc1.connect(filt);
      osc2.connect(filt);
      filt.connect(g).connect(this.master);
      osc1.start(now);
      osc2.start(now);
      osc1.stop(now + 0.88);
      osc2.stop(now + 0.88);
    } else if (name === "tagFlip") {
      // Crisp short fabric/paper flip
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.065);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = 1900;
      filt.Q.value = 1.4;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.09, now + 0.008);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.055);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.06);
    } else if (name === "chatPop") {
      // Quiet soft stream-chat message tick
      this._sweep(760, 920, 0.03, 0.025);
    } else if (name === "pulse") {
      // Quiet double heartbeat (58->42 Hz, 2nd beat +0.22s)
      for (const delay of [0, 0.22]) {
        const t = now + delay;
        const osc = this.ctx.createOscillator();
        osc.type = "sine";
        osc.frequency.setValueAtTime(58, t);
        osc.frequency.exponentialRampToValueAtTime(42, t + 0.14);
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.001, t);
        g.gain.linearRampToValueAtTime(delay === 0 ? 0.06 : 0.045, t + 0.015);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.16);
        osc.connect(g).connect(this.master);
        osc.start(t);
        osc.stop(t + 0.18);
      }
    } else if (name === "stamp") {
      // Heavy passport stamp thud + short bandpass slap
      const osc = this.ctx.createOscillator();
      osc.type = "sine";
      osc.frequency.setValueAtTime(125, now);
      osc.frequency.exponentialRampToValueAtTime(52, now + 0.11);
      const og = this.ctx.createGain();
      og.gain.setValueAtTime(0.001, now);
      og.gain.linearRampToValueAtTime(0.22, now + 0.006);
      og.gain.exponentialRampToValueAtTime(0.001, now + 0.13);
      osc.connect(og).connect(this.master);
      osc.start(now);
      osc.stop(now + 0.14);

      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.07);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = 1150;
      filt.Q.value = 1.2;
      const ng = this.ctx.createGain();
      ng.gain.setValueAtTime(0.14, now);
      ng.gain.exponentialRampToValueAtTime(0.001, now + 0.065);
      src.connect(filt).connect(ng).connect(this.master);
      src.start(now);
      src.stop(now + 0.075);
    } else if (name === "creak") {
      // Slow metallic barrier creak (290->410->340 Hz)
      const osc = this.ctx.createOscillator();
      osc.type = "sawtooth";
      osc.frequency.setValueAtTime(290, now);
      osc.frequency.linearRampToValueAtTime(410, now + 0.32);
      osc.frequency.linearRampToValueAtTime(340, now + 0.65);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = 620;
      filt.Q.value = 3.5;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.04, now + 0.08);
      g.gain.linearRampToValueAtTime(0.032, now + 0.45);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.65);
      osc.connect(filt).connect(g).connect(this.master);
      osc.start(now);
      osc.stop(now + 0.67);
    } else if (name === "hop") {
      this._sweep(210, 370, 0.07, 0.06);
    } else if (name === "land") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.055);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 190;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.05, now);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.045);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.055);
    } else if (name === "combo") {
      // Bright warm 2-note fifth (523 -> 784 Hz)
      for (const [f, d] of [[523.25, 0], [783.99, 0.065]]) {
        const t = now + d;
        const osc = this.ctx.createOscillator();
        osc.type = "triangle";
        osc.frequency.value = f;
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.001, t);
        g.gain.linearRampToValueAtTime(0.08, t + 0.008);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.14);
        osc.connect(g).connect(this.master);
        osc.start(t);
        osc.stop(t + 0.15);
      }
    } else if (name === "miss") {
      const osc = this.ctx.createOscillator();
      osc.type = "sawtooth";
      osc.frequency.setValueAtTime(160, now);
      osc.frequency.linearRampToValueAtTime(110, now + 0.09);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 420;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.07, now);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.09);
      osc.connect(filt).connect(g).connect(this.master);
      osc.start(now);
      osc.stop(now + 0.1);
    } else if (name === "beatKick") {
      const osc = this.ctx.createOscillator();
      osc.type = "sine";
      osc.frequency.setValueAtTime(115, now);
      osc.frequency.exponentialRampToValueAtTime(44, now + 0.11);
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.13, now + 0.006);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.12);
      osc.connect(g).connect(this.master);
      osc.start(now);
      osc.stop(now + 0.13);
    } else if (name === "beatSnare") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.08);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = 1450;
      filt.Q.value = 0.9;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.07, now);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.075);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.08);
    } else if (name === "alert") {
      for (const [f, d] of [[1320, 0], [1760, 0.085]]) {
        const t = now + d;
        const osc = this.ctx.createOscillator();
        osc.type = "square";
        osc.frequency.value = f;
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.001, t);
        g.gain.linearRampToValueAtTime(0.065, t + 0.005);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.07);
        osc.connect(g).connect(this.master);
        osc.start(t);
        osc.stop(t + 0.075);
      }
    } else if (name === "pencil") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.045);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = 2600 + Math.random() * 400;
      filt.Q.value = 1.6;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.05, now);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.04);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.045);
    } else if (name === "curtain") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.11);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = 980;
      filt.Q.value = 1.2;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.05, now + 0.025);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.10);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.11);
    } else if (name === "dash") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.18);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.setValueAtTime(580, now);
      filt.frequency.exponentialRampToValueAtTime(1650, now + 0.14);
      filt.Q.value = 1.4;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.11, now + 0.025);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.16);
      src.connect(filt).connect(g).connect(this.master);
      src.start(now);
      src.stop(now + 0.18);
    } else if (name === "electric") {
      for (let i = 0; i < 3; i++) {
        const t = now + i * 0.048 + Math.random() * 0.015;
        const src = this.ctx.createBufferSource();
        src.buffer = this._noiseBuffer(0.045);
        const filt = this.ctx.createBiquadFilter();
        filt.type = "bandpass";
        filt.frequency.value = 1900 + i * 480;
        filt.Q.value = 2.4;
        const g = this.ctx.createGain();
        g.gain.setValueAtTime(0.13, t);
        g.gain.exponentialRampToValueAtTime(0.001, t + 0.038);
        src.connect(filt).connect(g).connect(this.master);
        src.start(t);
        src.stop(t + 0.045);
      }
      this._sweep(240, 58, 0.22, 0.11);
    } else if (name === "climb") {
      this._sweep(460 + Math.random() * 60, 290, 0.075, 0.07);
      this._tone(880 + Math.random() * 80, 0.045, 0.03, "triangle");
    } else if (name === "demonLow") {
      const osc = this.ctx.createOscillator();
      osc.type = "sine";
      osc.frequency.setValueAtTime(58, now);
      osc.frequency.exponentialRampToValueAtTime(44, now + 0.8);
      const osc2 = this.ctx.createOscillator();
      osc2.type = "triangle";
      osc2.frequency.setValueAtTime(86, now);
      osc2.frequency.exponentialRampToValueAtTime(64, now + 0.8);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 180;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.14, now + 0.14);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.82);
      osc.connect(filt);
      osc2.connect(filt);
      filt.connect(g).connect(this.master);
      osc.start(now);
      osc2.start(now);
      osc.stop(now + 0.85);
      osc2.stop(now + 0.85);
    }
  }
}

export const sound = new SoundEngine();
