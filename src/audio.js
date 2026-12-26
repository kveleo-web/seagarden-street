// Sea Garden v10 — WebAudio hang- és zeneszintetizátor (nulla külső hangfájl)
// Tartalmazza a retro gyerektorna-zenét (torna) és a lassú, kísérteties szóló-témát (szolo).

class SoundEngine {
  constructor() {
    this.ctx = null;
    this.master = null;
    this.ambGain = null;
    this.ambStop = null;
    this.ambName = null;
    this.loopTimer = null;
    this.muted = false;
    this.volume = 0.65;
  }

  unlock() {
    if (this.ctx) {
      if (this.ctx.state === "suspended") this.ctx.resume().catch(() => {});
      return;
    }
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    this.ctx = new AC();
    this.master = this.ctx.createGain();
    this.master.gain.value = this.muted ? 0 : this.volume;
    this.master.connect(this.ctx.destination);
  }

  setMuted(m) {
    this.muted = !!m;
    if (this.master && this.ctx) {
      this.master.gain.setTargetAtTime(this.muted ? 0 : this.volume, this.ctx.currentTime, 0.04);
    }
  }

  _noise(dur = 1.0) {
    const sr = this.ctx.sampleRate;
    const len = Math.max(1, Math.floor(sr * dur));
    const buf = this.ctx.createBuffer(1, len, sr);
    const d = buf.getChannelData(0);
    for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    return buf;
  }

  stopAmbient() {
    if (this.ambStop) {
      try { this.ambStop(); } catch (_) {}
      this.ambStop = null;
    }
    this.ambName = null;
  }

  stopMusic() {
    if (this.loopTimer) {
      clearInterval(this.loopTimer);
      this.loopTimer = null;
    }
  }

  setAmbient(name) {
    if (!name) { this.stopAmbient(); return; }
    if (this.ambName === name) return;
    this.stopAmbient();
    if (!this.ctx || !this.master) { this.ambName = name; return; }
    const ctx = this.ctx;
    const out = ctx.createGain();
    out.gain.setValueAtTime(0.001, ctx.currentTime);
    out.gain.linearRampToValueAtTime(1.0, ctx.currentTime + 0.5);
    out.connect(this.master);
    const nodes = [];

    if (name === "rain" || name === "balaton" || name === "wind") {
      const src = ctx.createBufferSource();
      src.buffer = this._noise(2.2);
      src.loop = true;
      const filt = ctx.createBiquadFilter();
      filt.type = "bandpass";
      filt.frequency.value = name === "rain" ? 1350 : (name === "balaton" ? 520 : 680);
      filt.Q.value = name === "wind" ? 1.8 : 0.7;
      const g = ctx.createGain();
      g.gain.value = name === "rain" ? 0.08 : 0.05;
      src.connect(filt); filt.connect(g); g.connect(out);
      src.start();
      nodes.push(src);
    } else if (name === "motor") {
      const osc = ctx.createOscillator();
      osc.type = "sawtooth";
      osc.frequency.value = 54;
      const lp = ctx.createBiquadFilter();
      lp.type = "lowpass"; lp.frequency.value = 130;
      const g = ctx.createGain(); g.gain.value = 0.08;
      osc.connect(lp); lp.connect(g); g.connect(out);
      osc.start();
      nodes.push(osc);
    } else if (name === "office" || name === "mall") {
      const osc = ctx.createOscillator();
      osc.type = "triangle";
      osc.frequency.value = name === "office" ? 100 : 120;
      const g = ctx.createGain(); g.gain.value = 0.018;
      osc.connect(g); g.connect(out); osc.start();
      nodes.push(osc);
      const src = ctx.createBufferSource();
      src.buffer = this._noise(2.0); src.loop = true;
      const lp = ctx.createBiquadFilter(); lp.type = "lowpass"; lp.frequency.value = 420;
      const gn = ctx.createGain(); gn.gain.value = 0.028;
      src.connect(lp); lp.connect(gn); gn.connect(out); src.start();
      nodes.push(src);
    }

    this.ambName = name;
    this.ambGain = out;
    this.ambStop = () => {
      try {
        out.gain.setTargetAtTime(0.001, ctx.currentTime, 0.12);
        setTimeout(() => {
          nodes.forEach((n) => { try { n.stop(); } catch (_) {} });
          try { out.disconnect(); } catch (_) {}
        }, 280);
      } catch (_) {}
    };
  }

  _tone(freq, dur, type = "sine", vol = 0.1, slideTo = null) {
    if (!this.ctx || !this.master || this.muted) return;
    const t = this.ctx.currentTime;
    const osc = this.ctx.createOscillator();
    osc.type = type;
    osc.frequency.setValueAtTime(freq, t);
    if (slideTo) osc.frequency.exponentialRampToValueAtTime(slideTo, t + dur);
    const g = this.ctx.createGain();
    g.gain.setValueAtTime(0.0001, t);
    g.gain.linearRampToValueAtTime(vol, t + 0.012);
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    osc.connect(g); g.connect(this.master);
    osc.start(t); osc.stop(t + dur + 0.02);
  }

  _burst(dur, freq, q, vol = 0.1) {
    if (!this.ctx || !this.master || this.muted) return;
    const t = this.ctx.currentTime;
    const src = this.ctx.createBufferSource();
    src.buffer = this._noise(dur + 0.05);
    const f = this.ctx.createBiquadFilter();
    f.type = "bandpass"; f.frequency.value = freq; f.Q.value = q;
    const g = this.ctx.createGain();
    g.gain.setValueAtTime(vol, t);
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    src.connect(f); f.connect(g); g.connect(this.master);
    src.start(t); src.stop(t + dur + 0.02);
  }

  play(name, opt = {}) {
    if (!this.ctx || !this.master || this.muted) return;
    const p = opt.pitch || 1.0;
    if (name === "letter") this._tone(520 * p, 0.035, "triangle", 0.022);
    else if (name === "step") this._burst(0.045, 380 * p, 1.4, 0.055);
    else if (name === "click") this._tone(740 * p, 0.05, "square", 0.04, 520 * p);
    else if (name === "crunch") { this._burst(0.11, 2100, 1.1, 0.15); this._tone(280, 0.08, "triangle", 0.06, 120); }
    else if (name === "wiper") this._burst(0.24, 640, 2.2, 0.035);
    else if (name === "radio") { this._burst(0.16, 1600, 3.0, 0.05); this._tone(880, 0.06, "sine", 0.03); }
    else if (name === "beep") this._tone(1040 * p, 0.11, "square", 0.06);
    else if (name === "cardBeep") { this._tone(1420, 0.08, "sine", 0.08); setTimeout(() => this._tone(1820, 0.12, "sine", 0.07), 90); }
    else if (name === "splash") this._burst(0.22, 1100, 0.8, 0.09);
    else if (name === "spray") this._burst(0.16, 3600, 0.7, 0.06);
    else if (name === "sand") this._burst(0.14, 1700, 0.9, 0.045);
    else if (name === "jump") this._tone(220 * p, 0.14, "square", 0.05, 520 * p);
    else if (name === "hit8bit") this._tone(180, 0.22, "sawtooth", 0.08, 52);
    else if (name === "coin") { this._tone(660, 0.08, "square", 0.05); setTimeout(() => this._tone(990, 0.14, "square", 0.05), 75); }
    else if (name === "curtain") this._burst(0.38, 420, 1.0, 0.06);
    else if (name === "thud") this._tone(95, 0.2, "triangle", 0.16, 38);
    else if (name === "fanfare") {
      [523.25, 659.25, 783.99, 1046.5].forEach((f, i) => setTimeout(() => this._tone(f, 0.16, "square", 0.045), i * 75));
    } else if (name === "wrong") {
      this._tone(210, 0.18, "sawtooth", 0.06, 140);
    } else if (name === "wizardHum") {
      this._tone(146.8, 0.28, "triangle", 0.05, 196);
    }
  }

  // Retro kids' gymnastics keyboard groove (ora.gd)
  startTorna() {
    this.stopMusic();
    let step = 0;
    const bass = [130.81, 130.81, 146.83, 146.83, 164.81, 164.81, 196.0, 146.83];
    const lead = [523.25, 0, 659.25, 587.33, 523.25, 0, 392.0, 440.0];
    this.loopTimer = setInterval(() => {
      if (!this.ctx || this.muted) return;
      if (step % 2 === 0) this._tone(110, 0.09, "sine", 0.09, 44);
      else this._burst(0.05, 2200, 1.5, 0.035);
      this._tone(bass[step % bass.length], 0.18, "triangle", 0.055);
      const lf = lead[step % lead.length];
      if (lf > 0) this._tone(lf, 0.14, "square", 0.025);
      step++;
    }, 260);
  }

  // Slow dreamy twilight solo theme (low bass + soft vibraphone arpeggio, szolo mood)
  startSzolo() {
    this.stopMusic();
    let step = 0;
    const chords = [
      [110.0, 220.0, 261.63, 329.63],  // Am
      [87.31, 174.61, 220.0, 261.63],  // F
      [130.81, 261.63, 329.63, 392.0], // C
      [98.0, 196.0, 246.94, 293.66],   // G
    ];
    this.loopTimer = setInterval(() => {
      if (!this.ctx || this.muted) return;
      const bar = Math.floor(step / 8) % chords.length;
      const beat = step % 8;
      const ch = chords[bar];
      if (beat === 0) this._tone(ch[0], 2.1, "sine", 0.085);
      if (beat === 0 || beat === 4) this._burst(0.09, 1400, 0.9, 0.015);
      const arp = ch[1 + (beat % 3)];
      this._tone(arp * (beat >= 6 ? 1.5 : 1.0), 1.35, "sine", 0.042);
      if (beat === 3) this._tone(arp * 2, 0.9, "triangle", 0.018);
      step++;
    }, 460);
  }
}

export const sound = new SoundEngine();
