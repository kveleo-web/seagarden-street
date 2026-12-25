// Sea Garden — egyszerű, halk procedurális WebAudio hangtér (külső fájl nélkül)

class SoundEngine {
  constructor() {
    this.ctx = null;
    this.master = null;
    this.volume = 0.65;
    this.ambientNode = null;
    this.ambientGain = null;
    this.ambientName = null;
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
    this.ambientName = null;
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
    out.connect(this.master);
    this.ambientGain = out;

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
      makeNoise(280, 0.4, 0.09);
      out.gain.setTargetAtTime(0.6, ctx.currentTime, 0.6);
    } else if (name === "clock") {
      makeNoise(350, 0.4, 0.03);
      out.gain.setTargetAtTime(0.6, ctx.currentTime, 0.4);
      this.timerId = setInterval(() => {
        if (!this.ctx || this.ambientName !== "clock") return;
        this._tone(2400, 0.014, 0.025, "triangle");
      }, 1000);
    } else if (name === "drip") {
      makeNoise(650, 0.4, 0.05);
      out.gain.setTargetAtTime(0.6, ctx.currentTime, 0.5);
      this.timerId = setInterval(() => {
        if (!this.ctx || this.ambientName !== "drip") return;
        this._sweep(880, 1460, 0.055, 0.045);
      }, 2200);
    } else if (name === "balaton") {
      makeNoise(520, 0.35, 0.11);
      // Warm very faint low-pass harmonic breeze
      const osc = ctx.createOscillator();
      osc.type = "sine";
      osc.frequency.value = 196;
      const hg = ctx.createGain();
      hg.gain.value = 0.012;
      osc.connect(hg).connect(out);
      osc.start();
      nodes.push(osc);
      out.gain.setTargetAtTime(0.7, ctx.currentTime, 0.8);
      // Occasional distant muffled adult murmur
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

  play(name) {
    if (!this.unlocked || !this.ctx || this.volume <= 0.001) return;
    const now = this.ctx.currentTime;
    if (name === "letter") {
      this._tone(480 + Math.random() * 80, 0.024, 0.032, "sine");
    } else if (name === "step") {
      const src = this.ctx.createBufferSource();
      src.buffer = this._noiseBuffer(0.08);
      const filt = this.ctx.createBiquadFilter();
      filt.type = "lowpass";
      filt.frequency.value = 320;
      const g = this.ctx.createGain();
      g.gain.setValueAtTime(0.09, now);
      g.gain.exponentialRampToValueAtTime(0.001, now + 0.06);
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
    }
  }
}

export const sound = new SoundEngine();
