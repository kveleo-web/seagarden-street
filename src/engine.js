// Sea Garden v11 — Native 480x270 physical pixel-art engine over 320x180 logical world (ZERO HUD clutter, ZERO crosshairs)
import { getText } from "./text.js";
import { sound } from "./audio.js";

export const VW = 320;
export const VH = 180;
export const PW = 480;
export const PH = 270;
export const S = 1.5;

export const BAYER4 = [
  [0, 8, 2, 10],
  [12, 4, 14, 6],
  [3, 11, 1, 9],
  [15, 7, 13, 5],
];

// Crisp native 5x7 physical pixel bitmap font (480x270 canvas -> exact 1:1 pixels!)
// Uppercase occupies rows 0..6; lowercase occupies rows 2..6 (leaving rows 0..1 clean for accents!).
const G = {
  " ": ["000", "000", "000", "000", "000", "000", "000"],
  ".": ["00", "00", "00", "00", "00", "00", "10"],
  ",": ["00", "00", "00", "00", "00", "01", "10"],
  ":": ["0", "0", "1", "0", "0", "1", "0"],
  ";": ["00", "00", "01", "00", "00", "01", "10"],
  "!": ["1", "1", "1", "1", "1", "0", "1"],
  "?": ["1110", "0001", "0010", "0100", "0100", "0000", "0100"],
  "-": ["000", "000", "000", "111", "000", "000", "000"],
  "–": ["0000", "0000", "0000", "1111", "0000", "0000", "0000"],
  "—": ["00000", "00000", "00000", "11111", "00000", "00000", "00000"],
  "·": ["00", "00", "00", "10", "00", "00", "00"],
  "…": ["00000", "00000", "00000", "00000", "00000", "00000", "10101"],
  "'": ["1", "1", "0", "0", "0", "0", "0"],
  '"': ["101", "101", "000", "000", "000", "000", "000"],
  "„": ["000", "000", "000", "000", "000", "101", "101"],
  "”": ["101", "101", "000", "000", "000", "000", "000"],
  "(": ["01", "10", "10", "10", "10", "10", "01"],
  ")": ["10", "01", "01", "01", "01", "01", "10"],
  "/": ["0001", "0001", "0010", "0010", "0100", "1000", "1000"],
  "\\": ["1000", "1000", "0100", "0100", "0010", "0001", "0001"],
  "&": ["0110", "1001", "0110", "1010", "1001", "1010", "0101"],
  "_": ["0000", "0000", "0000", "0000", "0000", "0000", "1111"],
  "@": ["01110", "10001", "10111", "10101", "10111", "10000", "01110"],
  "←": ["00100", "01000", "11111", "01000", "00100", "00000", "00000"],
  "→": ["00100", "00010", "11111", "00010", "00100", "00000", "00000"],
  "↑": ["00100", "01110", "10101", "00100", "00100", "00100", "00000"],
  "↓": ["00100", "00100", "00100", "10101", "01110", "00100", "00000"],
  "0": ["0110", "1001", "1011", "1101", "1001", "1001", "0110"],
  "1": ["010", "110", "010", "010", "010", "010", "111"],
  "2": ["0110", "1001", "0001", "0010", "0100", "1000", "1111"],
  "3": ["1110", "0001", "0001", "0110", "0001", "0001", "1110"],
  "4": ["0010", "0110", "1010", "1010", "1111", "0010", "0010"],
  "5": ["1111", "1000", "1110", "0001", "0001", "1001", "0110"],
  "6": ["0110", "1000", "1000", "1110", "1001", "1001", "0110"],
  "7": ["1111", "0001", "0010", "0010", "0100", "0100", "0100"],
  "8": ["0110", "1001", "1001", "0110", "1001", "1001", "0110"],
  "9": ["0110", "1001", "1001", "0111", "0001", "0001", "0110"],
  "A": ["0110", "1001", "1001", "1111", "1001", "1001", "1001"],
  "B": ["1110", "1001", "1001", "1110", "1001", "1001", "1110"],
  "C": ["0111", "1000", "1000", "1000", "1000", "1000", "0111"],
  "D": ["1110", "1001", "1001", "1001", "1001", "1001", "1110"],
  "E": ["1111", "1000", "1000", "1110", "1000", "1000", "1111"],
  "F": ["1111", "1000", "1000", "1110", "1000", "1000", "1000"],
  "G": ["0111", "1000", "1000", "1011", "1001", "1001", "0111"],
  "H": ["1001", "1001", "1001", "1111", "1001", "1001", "1001"],
  "I": ["111", "010", "010", "010", "010", "010", "111"],
  "J": ["0001", "0001", "0001", "0001", "1001", "1001", "0110"],
  "K": ["1001", "1010", "1100", "1000", "1100", "1010", "1001"],
  "L": ["1000", "1000", "1000", "1000", "1000", "1000", "1111"],
  "M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
  "N": ["1001", "1101", "1101", "1011", "1011", "1001", "1001"],
  "O": ["0110", "1001", "1001", "1001", "1001", "1001", "0110"],
  "P": ["1110", "1001", "1001", "1110", "1000", "1000", "1000"],
  "Q": ["0110", "1001", "1001", "1001", "1011", "1001", "0111"],
  "R": ["1110", "1001", "1001", "1110", "1010", "1001", "1001"],
  "S": ["0111", "1000", "1000", "0110", "0001", "0001", "1110"],
  "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
  "U": ["1001", "1001", "1001", "1001", "1001", "1001", "0110"],
  "V": ["1001", "1001", "1001", "1001", "1001", "0110", "0110"],
  "W": ["10001", "10001", "10001", "10101", "10101", "11011", "10001"],
  "X": ["1001", "1001", "0110", "0110", "0110", "1001", "1001"],
  "Y": ["10001", "10001", "01010", "00100", "00100", "00100", "00100"],
  "Z": ["1111", "0001", "0010", "0100", "1000", "1000", "1111"],
  "a": ["0000", "0000", "0110", "0001", "0111", "1001", "0111"],
  "b": ["1000", "1000", "1110", "1001", "1001", "1001", "1110"],
  "c": ["0000", "0000", "0111", "1000", "1000", "1000", "0111"],
  "d": ["0001", "0001", "0111", "1001", "1001", "1001", "0111"],
  "e": ["0000", "0000", "0110", "1001", "1111", "1000", "0111"],
  "f": ["011", "100", "111", "100", "100", "100", "100"],
  "g": ["0000", "0000", "0111", "1001", "0111", "0001", "0110"],
  "h": ["1000", "1000", "1110", "1001", "1001", "1001", "1001"],
  "i": ["1", "0", "1", "1", "1", "1", "1"],
  "ı": ["0", "0", "1", "1", "1", "1", "1"],
  "j": ["01", "00", "01", "01", "01", "01", "10"],
  "k": ["1000", "1000", "1001", "1010", "1100", "1010", "1001"],
  "l": ["10", "10", "10", "10", "10", "10", "01"],
  "m": ["00000", "00000", "11010", "10101", "10101", "10101", "10001"],
  "n": ["0000", "0000", "1110", "1001", "1001", "1001", "1001"],
  "o": ["0000", "0000", "0110", "1001", "1001", "1001", "0110"],
  "p": ["0000", "0000", "1110", "1001", "1110", "1000", "1000"],
  "q": ["0000", "0000", "0111", "1001", "0111", "0001", "0001"],
  "r": ["000", "000", "101", "110", "100", "100", "100"],
  "s": ["0000", "0000", "0111", "1000", "0110", "0001", "1110"],
  "t": ["010", "010", "111", "010", "010", "010", "001"],
  "u": ["0000", "0000", "1001", "1001", "1001", "1001", "0111"],
  "v": ["0000", "0000", "1001", "1001", "1001", "0110", "0110"],
  "w": ["00000", "00000", "10001", "10001", "10101", "11011", "10001"],
  "x": ["0000", "0000", "1001", "0110", "0110", "0110", "1001"],
  "y": ["0000", "0000", "1001", "1001", "0111", "0001", "0110"],
  "z": ["0000", "0000", "1111", "0010", "0100", "1000", "1111"],
  "ß": ["0110", "1001", "1001", "1110", "1001", "1001", "1010"],
};

const ACCENTS = {
  "á": ["a", "ac"], "é": ["e", "ac"], "í": ["ı", "ac"], "ó": ["o", "ac"], "ú": ["u", "ac"],
  "Á": ["A", "ac"], "É": ["E", "ac"], "Í": ["I", "ac"], "Ó": ["O", "ac"], "Ú": ["U", "ac"],
  "ö": ["o", "um"], "ü": ["u", "um"], "ä": ["a", "um"],
  "Ö": ["O", "um"], "Ü": ["U", "um"], "Ä": ["A", "um"],
  "ő": ["o", "da"], "ű": ["u", "da"],
  "Ő": ["O", "da"], "Ű": ["U", "da"],
};

export const FONT_CHARS = new Set([...Object.keys(G), ...Object.keys(ACCENTS)]);

function glyphOf(ch) {
  if (ACCENTS[ch]) return { base: G[ACCENTS[ch][0]], acc: ACCENTS[ch][1] };
  return { base: G[ch] || G[ch.toUpperCase()] || G[ch.toLowerCase()] || G[" "], acc: null };
}

function measureTextPhys(text, scale = 1) {
  if (!text) return 0;
  let w = 0;
  for (let i = 0; i < text.length; i++) {
    w += (glyphOf(text[i]).base[0].length + 1) * scale;
  }
  return Math.max(0, w - scale);
}

// Logical units (divided by S) so all slips, bubbles, and buttons stay proportioned
export function measureText(text, scale = 1) {
  return measureTextPhys(text, scale) / S;
}

export function wrapText(text, maxW, scale = 1) {
  const out = [];
  for (const para of String(text || "").split("\n")) {
    const words = para.split(" ");
    let line = "";
    for (const w of words) {
      const cand = line ? line + " " + w : w;
      if (measureText(cand, scale) <= maxW) line = cand;
      else {
        if (line) out.push(line);
        line = w;
      }
    }
    if (line || !out.length) out.push(line);
  }
  return out;
}

// Draws crisp native 5x7 physical pixels at transform-aware integer coordinates
export function drawText(ctx, text, x, y, col = "#f2ecdc", scale = 1, shadow = null) {
  if (!text) return;
  const m = ctx.getTransform();
  let cx = Math.round(m.a * x + m.e);
  const cy = Math.round(m.d * y + m.f);
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  const drawGlyph = (px, py, base, acc, color, isLower) => {
    ctx.fillStyle = color;
    const gw = base[0].length;
    for (let r = 0; r < base.length; r++) {
      for (let c = 0; c < gw; c++) {
        if (base[r][c] === "1") ctx.fillRect(px + c * scale, py + r * scale, scale, scale);
      }
    }
    const ay = py + (isLower ? 0 : -2 * scale);
    if (acc === "ac") {
      const ax = gw === 1 ? px : px + Math.min(gw - 1, Math.floor(gw / 2)) * scale;
      ctx.fillRect(ax, ay + scale, scale, scale);
      ctx.fillRect(ax + scale, ay, scale, scale);
    } else if (acc === "um") {
      ctx.fillRect(px, ay, scale, scale);
      ctx.fillRect(px + Math.max(1, gw - 1) * scale, ay, scale, scale);
    } else if (acc === "da") {
      ctx.fillRect(px, ay, scale, scale);
      ctx.fillRect(px, ay + scale, scale, scale);
      ctx.fillRect(px + Math.min(gw - 1, 2) * scale, ay, scale, scale);
      ctx.fillRect(px + Math.min(gw - 1, 2) * scale, ay + scale, scale, scale);
    }
  };
  for (let i = 0; i < text.length; i++) {
    const ch = text[i];
    const { base, acc } = glyphOf(ch);
    const isLower = ch !== ch.toUpperCase();
    if (shadow) drawGlyph(cx + scale, cy + scale, base, acc, shadow, isLower);
    drawGlyph(cx, cy, base, acc, col, isLower);
    cx += (base[0].length + 1) * scale;
  }
  ctx.restore();
}

export function drawSlip(ctx, x, y, text, active = false, alpha = 1.0, bgCol = "#ece5d3") {
  const w = measureText(text) + 8;
  const h = 11;
  ctx.save();
  ctx.globalAlpha = alpha;
  ctx.fillStyle = "rgba(12,10,20,0.42)";
  ctx.fillRect(Math.floor(x) + 1, Math.floor(y) + 1, w, h);
  ctx.fillStyle = active ? "#fff6dc" : bgCol;
  ctx.fillRect(Math.floor(x), Math.floor(y), w, h);
  ctx.fillStyle = active ? "#d69244" : "#cfc6b0";
  ctx.fillRect(Math.floor(x), Math.floor(y) + h - 2, w, 2);
  drawText(ctx, text, Math.floor(x) + 4, Math.floor(y) + 3, "#262030");
  ctx.restore();
  return { x, y, w, h };
}

class Input {
  constructor(canvas) {
    this.canvas = canvas;
    this.keys = new Set();
    this.keyQueue = [];
    this.justAction = false;
    this.justBack = false;
    this.justUp = false;
    this.justDown = false;
    this.justLeft = false;
    this.justRight = false;
    this.click = null;
    this.pointerDown = false;
    this.pointerX = -1;
    this.pointerY = -1;
    this.dragMoved = false;

    const toV = (e) => {
      const r = canvas.getBoundingClientRect();
      return {
        x: Math.floor(((e.clientX - r.left) / Math.max(1, r.width)) * VW),
        y: Math.floor(((e.clientY - r.top) / Math.max(1, r.height)) * VH),
      };
    };

    window.addEventListener("keydown", (e) => {
      sound.unlock();
      if (["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "Space", " "].includes(e.key)) {
        e.preventDefault();
      }
      const k = e.code;
      if (!this.keys.has(k)) {
        this.keyQueue.push(k);
        if (k === "Space" || k === "Enter" || k === "KeyE") this.justAction = true;
        if (k === "Escape" || k === "Backspace") this.justBack = true;
        if (k === "ArrowUp" || k === "KeyW") this.justUp = true;
        if (k === "ArrowDown" || k === "KeyS") this.justDown = true;
        if (k === "ArrowLeft" || k === "KeyA") this.justLeft = true;
        if (k === "ArrowRight" || k === "KeyD") this.justRight = true;
      }
      this.keys.add(k);
    });
    window.addEventListener("keyup", (e) => this.keys.delete(e.code));

    canvas.addEventListener("pointerdown", (e) => {
      sound.unlock();
      const pt = toV(e);
      this.pointerDown = true;
      this.pointerX = pt.x;
      this.pointerY = pt.y;
      this.dragMoved = false;
      this.click = pt;
    });
    canvas.addEventListener("pointermove", (e) => {
      const pt = toV(e);
      if (this.pointerDown && (Math.abs(pt.x - this.pointerX) > 1 || Math.abs(pt.y - this.pointerY) > 1)) {
        this.dragMoved = true;
      }
      this.pointerX = pt.x;
      this.pointerY = pt.y;
    });
    window.addEventListener("pointerup", () => {
      this.pointerDown = false;
    });
  }

  dir() {
    let d = 0;
    if (this.keys.has("ArrowLeft") || this.keys.has("KeyA")) d -= 1;
    if (this.keys.has("ArrowRight") || this.keys.has("KeyD")) d += 1;
    return d;
  }
  vdir() {
    let d = 0;
    if (this.keys.has("ArrowUp") || this.keys.has("KeyW")) d -= 1;
    if (this.keys.has("ArrowDown") || this.keys.has("KeyS")) d += 1;
    return d;
  }
  consumeAction() { const v = this.justAction; this.justAction = false; return v; }
  consumeBack() { const v = this.justBack; this.justBack = false; return v; }
  consumeUp() { const v = this.justUp; this.justUp = false; return v; }
  consumeDown() { const v = this.justDown; this.justDown = false; return v; }
  consumeLeft() { const v = this.justLeft; this.justLeft = false; return v; }
  consumeRight() { const v = this.justRight; this.justRight = false; return v; }
  consumeClick() { const c = this.click; this.click = null; return c; }
  consumeKeys() { const a = this.keyQueue.slice(); this.keyQueue.length = 0; return a; }
  clear() {
    this.justAction = this.justBack = this.justUp = this.justDown = this.justLeft = this.justRight = false;
    this.click = null;
    this.keyQueue.length = 0;
  }
}

export class Engine {
  constructor(canvas, assets) {
    this.canvas = canvas;
    this.ctx = canvas.getContext("2d", { alpha: false });
    this.ctx.imageSmoothingEnabled = false;
    this.assets = assets;
    this.input = new Input(canvas);

    this.opts = this._loadOpts();
    sound.setMuted(!!this.opts.muted);

    this.state = this.newState();
    this.bg = null;
    this.fg = null;
    this.scrollX = 0;
    this.actors = [];
    this.shadows = [];
    this.lights = [];
    this.backlight = null; // { x, col, strength }
    this.reflectY = null;
    this.reflectAlpha = 0.22;
    this.particles = [];
    this.bubbles = [];
    this.drawFns = []; // (ctx, time, dt, phase) => {}
    this.fade = 0;
    this.fadeCol = "#141326";
    this.flashA = 0;
    this.flashCol = "#fff2d4";
    this.shakeT = 0;
    this.shakeAmp = 0;
    this.hintKey = "";
    this.hintTimer = 0;
    this.inMenu = false;
    this.paused = false;
    this.onPause = null;
    this.time = 0;
    this.lastTs = 0;
    this._resolvers = [];
    this._rimCache = new Map();
    this._silCache = new Map();
    this._holdLayer = null;

    requestAnimationFrame((ts) => this._loop(ts));
  }

  newState() {
    return {
      feloldas: 3,
      szavak: [],
      koszont: true,
      szenya: false,
      tuske: false,
      patko: false,
      swallowed: 0,
      spoken: 0,
      drawing: null, // 32x24 array of color indices (0..4) saved from Dutch computer
    };
  }

  _loadOpts() {
    try {
      const o = JSON.parse(localStorage.getItem("seagarden_v10_opts") || "{}");
      return { lang: o.lang === "en" ? "en" : "hu", muted: !!o.muted };
    } catch (_) {
      return { lang: "hu", muted: false };
    }
  }
  saveOpts() {
    try { localStorage.setItem("seagarden_v10_opts", JSON.stringify(this.opts)); } catch (_) {}
    sound.setMuted(!!this.opts.muted);
  }

  t(key) { return getText(key, this.opts.lang); }

  setHint(key, dur = 5.5) {
    this.hintKey = key || "";
    this.hintTimer = key ? dur : 0;
  }

  clearScene() {
    this.bg = null;
    this.fg = null;
    this.scrollX = 0;
    this.actors = [];
    this.shadows = [];
    this.lights = [];
    this.backlight = null;
    this.reflectY = null;
    this.particles = [];
    this.bubbles = [];
    this.drawFns = [];
    this.hintKey = "";
    this.hintTimer = 0;
    this._rimCache.clear();
    this._silCache.clear();
    this.input.clear();
  }

  holdOverlay(fn) { this._holdLayer = fn; }

  addActor({ id, sheet, fw, fh, x, y, flip = false, frame = 0, frames = [0, 1], fps = 1.6, z = 10, headH = null }) {
    const a = {
      id, sheet, img: this.assets[sheet], fw, fh,
      x, y, zOff: 0, flip, frame,
      anim: frames, animIdx: 0, animT: Math.random() * 0.4, fps,
      z, headH: headH ?? Math.floor(fh * 0.88), visible: true,
      tint: null,
      setAnim(list, newFps = 6) {
        if (this.anim === list && this.fps === newFps) return;
        this.anim = list; this.animIdx = 0; this.animT = 0; this.fps = newFps; this.frame = list[0];
      },
    };
    this.actors.push(a);
    return a;
  }

  addShadow({ actor, wallX, wallY = null, scale = 1.45, demon = 0, alpha = 0.44, tint = "#161028" }) {
    const s = { actor, wallX, wallY, scale, demon, targetDemon: demon, alpha, tint, visible: true };
    this.shadows.push(s);
    return s;
  }

  addParticles(kind, rect, count, cols) {
    const items = [];
    for (let i = 0; i < count; i++) {
      items.push({
        x: rect.x + Math.random() * rect.w,
        y: rect.y + Math.random() * rect.h,
        vx: kind === "rain" ? -18 - Math.random() * 14 : (kind === "petal" ? -6 + Math.random() * 12 : (Math.random() - 0.5) * 6),
        vy: kind === "rain" ? 95 + Math.random() * 35 : (kind === "steam" ? -8 - Math.random() * 6 : (kind === "petal" ? 8 + Math.random() * 10 : -2 - Math.random() * 3)),
        ph: Math.random() * Math.PI * 2,
        len: kind === "rain" ? 3 + Math.floor(Math.random() * 3) : 1,
        col: cols[i % cols.length],
      });
    }
    this.particles.push({ kind, rect, items });
  }

  nextFrame() {
    return new Promise((res) => this._resolvers.push(res));
  }

  async wait(sec) {
    let e = 0;
    while (e < sec) e += await this.nextFrame();
  }

  async fadeTo(target, dur = 0.55, col = "#141326") {
    this.fadeCol = col;
    const s = this.fade;
    let t = 0;
    while (t < dur) {
      t += await this.nextFrame();
      this.fade = s + (target - s) * Math.min(1, t / dur);
    }
    this.fade = target;
  }

  shake(amp = 2, dur = 0.14) { this.shakeAmp = amp; this.shakeT = dur; }
  flash(col = "#fff2d4", alpha = 0.28) { this.flashCol = col; this.flashA = alpha; }

  async walkTo(actor, targetX, speed = 46, walkFrames = [2, 3, 4, 5], idleFrames = [0, 1]) {
    if (Math.abs(targetX - actor.x) < 1) return;
    actor.flip = targetX < actor.x;
    actor.setAnim(walkFrames, 6.2);
    let stepT = 0;
    while (Math.abs(targetX - actor.x) > 1.0) {
      const dt = await this.nextFrame();
      const d = targetX - actor.x;
      const step = Math.sign(d) * Math.min(Math.abs(d), speed * dt);
      actor.x += step;
      stepT += dt;
      if (stepT > 0.28) { stepT = 0; sound.play("step", { pitch: 0.9 + Math.random() * 0.2 }); }
    }
    actor.x = targetX;
    actor.setAnim(idleFrames, 1.5);
  }

  sayNow(actorOrPos, keyOrText, opt = {}) {
    const text = opt.raw ? keyOrText : this.t(keyOrText);
    const isActor = !!(actorOrPos && typeof actorOrPos.headH === "number");
    const b = {
      actor: isActor ? actorOrPos : null,
      pos: !isActor && actorOrPos && typeof actorOrPos.x === "number" ? { x: actorOrPos.x, y: actorOrPos.y } : null,
      text, shown: opt.instant ? text.length : 0,
      auto: opt.auto || 0, elapsed: 0,
      foreign: !!opt.foreign, whisper: !!opt.whisper, col: opt.col || (opt.foreign ? "#c8d0e2" : "#f6eedc"),
      bg: opt.bg || (opt.whisper ? null : (opt.foreign ? "rgba(22,22,38,0.68)" : "rgba(20,18,34,0.88)")),
      done: false,
    };
    this.bubbles.push(b);
    return b;
  }

  clearBubbles() { this.bubbles.length = 0; }

  async say(actorOrPos, keyOrText, opt = {}) {
    if (!opt.keepOthers) this.clearBubbles();
    const b = this.sayNow(actorOrPos, keyOrText, opt);
    const waitAuto = opt.auto || 0;
    this.input.clear();
    let age = 0;
    while (!b.done) {
      const dt = await this.nextFrame();
      if (this.paused) continue;
      age += dt;
      if (b.shown < b.text.length) {
        const prev = Math.floor(b.shown);
        b.shown = Math.min(b.text.length, b.shown + dt * 34);
        if (Math.floor(b.shown) > prev && Math.floor(b.shown) % 3 === 0) sound.play("letter");
      }
      if (waitAuto > 0 && age >= waitAuto) break;
      if (this.input.consumeAction() || this.input.consumeClick()) {
        if (b.shown < b.text.length) b.shown = b.text.length;
        else break;
      }
    }
    this.bubbles = this.bubbles.filter((x) => x !== b);
  }

  // Unified explore loop: left/right walk + click-to-walk/interact (NO floating + crosshairs!)
  async explore(actor, { minX = 16, maxX = VW - 16, speed = 48, walkFrames = [2, 3, 4, 5], idleFrames = [0, 1], spots = [], scrollMax = 0, onTick = null }) {
    let targetX = null;
    let pendingSpot = null;
    let stepT = 0;
    while (true) {
      const dt = await this.nextFrame();
      if (this.paused) continue;
      if (this.input.consumeBack() && this.onPause) { await this.onPause(); continue; }

      const click = this.input.consumeClick();
      if (click) {
        const wx = click.x + this.scrollX;
        const hit = spots.find((sp) => !sp.done && Math.abs(wx - sp.x) <= (sp.cw || 20) && Math.abs(click.y - (sp.y ?? actor.y - 18)) <= (sp.ch || 34));
        if (hit && hit.immediate) {
          const r = await hit.use();
          if (r === "__exit__") return;
          continue;
        }
        targetX = Math.max(minX, Math.min(maxX, hit ? hit.x : wx));
        pendingSpot = hit || null;
      }

      const d = this.input.dir();
      if (d !== 0) {
        targetX = null; pendingSpot = null;
        actor.flip = d < 0;
        actor.x = Math.max(minX, Math.min(maxX, actor.x + d * speed * dt));
        actor.setAnim(walkFrames, 6.2);
        stepT += dt;
        if (stepT > 0.28) { stepT = 0; sound.play("step", { pitch: 0.9 + Math.random() * 0.2 }); }
      } else if (targetX !== null) {
        const diff = targetX - actor.x;
        if (Math.abs(diff) <= 2.2) {
          actor.x = targetX;
          targetX = null;
          actor.setAnim(idleFrames, 1.5);
          if (pendingSpot) {
            const sp = pendingSpot; pendingSpot = null;
            const r = await sp.use();
            if (r === "__exit__") return;
          }
        } else {
          actor.flip = diff < 0;
          actor.x += Math.sign(diff) * Math.min(Math.abs(diff), speed * dt);
          actor.setAnim(walkFrames, 6.2);
          stepT += dt;
          if (stepT > 0.28) { stepT = 0; sound.play("step", { pitch: 0.9 + Math.random() * 0.2 }); }
        }
      } else {
        actor.setAnim(idleFrames, 1.5);
      }

      if (this.input.consumeAction()) {
        const near = spots.filter((sp) => !sp.done && Math.abs(actor.x - sp.x) <= (sp.range || 24))
          .sort((a, b) => Math.abs(actor.x - a.x) - Math.abs(actor.x - b.x))[0];
        if (near) {
          actor.setAnim(idleFrames, 1.5);
          const r = await near.use();
          if (r === "__exit__") return;
        }
      }

      if (scrollMax > 0) {
        const desired = Math.max(0, Math.min(scrollMax, actor.x - VW * 0.45));
        this.scrollX += (desired - this.scrollX) * Math.min(1, dt * 5.0);
      }

      if (onTick) {
        const r = await onTick(dt);
        if (r === "__exit__") return;
      }
    }
  }

  // Cached silhouette for backlighting & wall shadows (480x270 physical pixels)
  _getSil(a, colHex) {
    const key = `${a.sheet}_${a.frame}_${colHex}`;
    if (this._silCache.has(key)) return this._silCache.get(key);
    const pfw = Math.round(a.fw * S), pfh = Math.round(a.fh * S);
    const c = document.createElement("canvas");
    c.width = pfw; c.height = pfh;
    const x = c.getContext("2d");
    x.imageSmoothingEnabled = false;
    x.drawImage(a.img, a.frame * pfw, 0, pfw, pfh, 0, 0, pfw, pfh);
    x.globalCompositeOperation = "source-in";
    x.fillStyle = colHex;
    x.fillRect(0, 0, pfw, pfh);
    // Scan actual top opaque pixel & head center so shadow horns sit cleanly on the head
    const d = x.getImageData(0, 0, pfw, pfh).data;
    let topY = -1;
    for (let py = 0; py < pfh && topY < 0; py++) {
      for (let px = 0; px < pfw; px++) {
        if (d[(py * pfw + px) * 4 + 3] >= 128) { topY = py; break; }
      }
    }
    if (topY < 0) topY = 9;
    let sumX = 0, cnt = 0;
    for (let py = topY; py < Math.min(pfh, topY + 6); py++) {
      for (let px = 0; px < pfw; px++) {
        if (d[(py * pfw + px) * 4 + 3] >= 128) { sumX += px; cnt++; }
      }
    }
    c._topY = topY;
    c._headCx = cnt > 0 ? Math.round(sumX / cnt) : Math.round(pfw / 2);
    this._silCache.set(key, c);
    return c;
  }

  // Cached 1-px directional rim highlight in physical 480x270 space (elfeny)
  _getRim(a, dirX, colHex) {
    const key = `${a.sheet}_${a.frame}_${dirX}_${colHex}`;
    if (this._rimCache.has(key)) return this._rimCache.get(key);
    const pfw = Math.round(a.fw * S), pfh = Math.round(a.fh * S);
    const src = document.createElement("canvas");
    src.width = pfw; src.height = pfh;
    const sx = src.getContext("2d");
    sx.imageSmoothingEnabled = false;
    sx.drawImage(a.img, a.frame * pfw, 0, pfw, pfh, 0, 0, pfw, pfh);
    const d = sx.getImageData(0, 0, pfw, pfh).data;
    const out = document.createElement("canvas");
    out.width = pfw; out.height = pfh;
    const ox = out.getContext("2d");
    ox.fillStyle = colHex;
    for (let y = 0; y < pfh; y++) {
      for (let x = 0; x < pfw; x++) {
        const i = (y * pfw + x) * 4;
        if (d[i + 3] < 128) continue;
        const nx = x + dirX;
        const empty = nx < 0 || nx >= pfw || d[(y * pfw + nx) * 4 + 3] < 128;
        if (empty) ox.fillRect(x, y, 1, 1);
      }
    }
    this._rimCache.set(key, out);
    return out;
  }

  _drawActor(ctx, a, sxOff = 0) {
    if (!a.visible || !a.img) return;
    const pfw = Math.round(a.fw * S), pfh = Math.round(a.fh * S);
    const dx = Math.round((a.x - sxOff) * S);
    const dy = Math.round((a.y - a.zOff) * S);
    // Soft ground contact oval
    ctx.fillStyle = "rgba(14,12,24,0.34)";
    ctx.fillRect(dx - 9, Math.round(a.y * S) - 3, 18, 4);

    // Optional broken reflection on wet floor/water
    if (this.reflectY !== null && (a.y - a.zOff) >= this.reflectY - 6) {
      ctx.save();
      ctx.globalAlpha = this.reflectAlpha;
      ctx.translate(dx, Math.round((this.reflectY + (this.reflectY - a.y) * 0.4) * S));
      ctx.scale(a.flip ? -1 : 1, -0.55);
      ctx.drawImage(a.img, a.frame * pfw, 0, pfw, pfh, -Math.round(pfw / 2), -pfh + 3, pfw, pfh);
      ctx.restore();
    }

    ctx.save();
    ctx.translate(dx, dy);
    if (a.flip) ctx.scale(-1, 1);
    if (this.backlight) {
      // Strong backlit dark silhouette with golden sun edge (halasbode!)
      const sil = this._getSil(a, "#1c1526");
      ctx.drawImage(sil, -Math.round(pfw / 2), -pfh + 3);
      const side = (a.x < this.backlight.x ? 1 : -1) * (a.flip ? -1 : 1);
      const rim = this._getRim(a, side, this.backlight.col || "#ffe296");
      ctx.drawImage(rim, -Math.round(pfw / 2), -pfh + 3);
    } else {
      ctx.drawImage(a.img, a.frame * pfw, 0, pfw, pfh, -Math.round(pfw / 2), -pfh + 3, pfw, pfh);
      // Soft upper rim-light facing nearest active light source (clipped above legs)
      if (this.lights.length > 0) {
        let best = null, bestD = 9999;
        for (const l of this.lights) {
          const dist = Math.abs(l.x - a.x);
          if (dist < l.r && dist < bestD) { bestD = dist; best = l; }
        }
        if (best) {
          const side = (best.x > a.x ? 1 : -1) * (a.flip ? -1 : 1);
          const rim = this._getRim(a, side, best.col || "#ffe0a4");
          ctx.save();
          ctx.beginPath();
          ctx.rect(-Math.round(pfw / 2), -pfh + 3, pfw, Math.round(pfh * 0.62));
          ctx.clip();
          ctx.globalAlpha = Math.min(0.22, (1 - bestD / best.r) * 0.30);
          ctx.drawImage(rim, -Math.round(pfw / 2), -pfh + 3);
          ctx.restore();
        }
      }
    }
    ctx.restore();
  }

  _drawShadows(ctx, sxOff) {
    for (const s of this.shadows) {
      if (!s.visible || !s.actor || !s.actor.img) continue;
      s.demon += (s.targetDemon - s.demon) * 0.08;
      const sc = s.scale + s.demon * 0.52;
      const pfw = Math.round(s.actor.fw * S), pfh = Math.round(s.actor.fh * S);
      const wx = Math.round((s.wallX - sxOff) * S);
      const wy = Math.round((s.wallY ?? s.actor.y) * S);
      const sil = this._getSil(s.actor, s.tint);
      ctx.save();
      ctx.globalAlpha = Math.min(0.75, s.alpha + s.demon * 0.24);
      ctx.translate(wx, wy);
      ctx.scale(s.actor.flip ? -sc * 0.96 : sc * 0.96, sc);
      ctx.drawImage(sil, -Math.round(pfw / 2), -pfh + 3);
      // Curved demon horns rooted cleanly on the silhouette head
      if (s.demon > 0.25) {
        const hh = Math.round((s.demon - 0.2) * 9 * S);
        const hy = -pfh + 3 + (sil._topY ?? 9);
        const hcx = -Math.round(pfw / 2) + (sil._headCx ?? Math.round(pfw / 2));
        ctx.fillStyle = s.tint;
        ctx.fillRect(hcx - 7, hy - hh + 2, 3, hh + 2);
        ctx.fillRect(hcx - 9, hy - hh - 1, 2, Math.max(2, Math.round(hh * 0.5)));
        ctx.fillRect(hcx + 4, hy - hh + 2, 3, hh + 2);
        ctx.fillRect(hcx + 7, hy - hh - 1, 2, Math.max(2, Math.round(hh * 0.5)));
      }
      ctx.restore();
    }
  }

  _drawParticles(ctx, dt, sxOff) {
    for (const layer of this.particles) {
      ctx.save();
      if (layer.kind === "rain") {
        ctx.beginPath();
        ctx.rect(Math.floor(layer.rect.x - sxOff), Math.floor(layer.rect.y), Math.floor(layer.rect.w), Math.floor(layer.rect.h));
        ctx.clip();
      }
      for (const p of layer.items) {
        if (layer.kind === "petal") {
          p.ph += dt * 2.2;
          p.x += (p.vx + Math.sin(p.ph) * 8) * dt;
          p.y += p.vy * dt;
        } else {
          p.x += p.vx * dt;
          p.y += p.vy * dt;
        }
        if (p.y > layer.rect.y + layer.rect.h + 4) {
          p.y = layer.rect.y - 2; p.x = layer.rect.x + Math.random() * layer.rect.w;
        }
        if (p.y < layer.rect.y - 6) {
          p.y = layer.rect.y + layer.rect.h; p.x = layer.rect.x + Math.random() * layer.rect.w;
        }
        if (p.x < layer.rect.x - 4) p.x = layer.rect.x + layer.rect.w;
        if (p.x > layer.rect.x + layer.rect.w + 4) p.x = layer.rect.x;
        ctx.fillStyle = p.col;
        const px = Math.floor(p.x - sxOff);
        const py = Math.floor(p.y);
        if (layer.kind === "rain") ctx.fillRect(px, py, 1, p.len);
        else if (layer.kind === "steam") ctx.fillRect(px, py, 2, 2);
        else ctx.fillRect(px, py, 1, 1);
      }
      ctx.restore();
    }
  }

  _drawBubbles(ctx, sxOff) {
    for (const b of this.bubbles) {
      const txt = b.text.slice(0, Math.floor(b.shown));
      if (!txt) continue;
      const lines = wrapText(txt, 176, 1);
      const maxW = Math.max(...lines.map((l) => measureText(l)), 12);
      const bw = maxW + 10;
      const bh = lines.length * 8 + 6;
      let cx = b.pos ? b.pos.x : (b.actor ? b.actor.x - sxOff : VW / 2);
      let cy = b.pos ? b.pos.y : (b.actor ? b.actor.y - b.actor.headH - bh - 4 : 34);
      const bx = Math.max(6, Math.min(VW - bw - 6, Math.floor(cx - bw / 2)));
      const by = Math.max(6, Math.min(VH - bh - 12, Math.floor(cy)));
      if (b.bg) {
        ctx.fillStyle = b.bg;
        ctx.fillRect(bx, by, bw, bh);
        ctx.fillStyle = b.foreign ? "#6c7692" : "#9c94aa";
        ctx.fillRect(bx, by + bh - 1, bw, 1);
      }
      for (let i = 0; i < lines.length; i++) {
        drawText(ctx, lines[i], bx + 5, by + 4 + i * 8, b.col, 1, b.whisper ? "rgba(10,10,20,0.8)" : null);
      }
    }
  }

  _loop(ts) {
    if (!this.lastTs) this.lastTs = ts;
    const dt = Math.min(0.05, Math.max(0.001, (ts - this.lastTs) / 1000));
    this.lastTs = ts;

    if (!this.paused) {
      this.time += dt;
      if (this.shakeT > 0) this.shakeT = Math.max(0, this.shakeT - dt);
      if (this.flashA > 0) this.flashA = Math.max(0, this.flashA - dt * 1.4);
      if (this.hintTimer > 0) this.hintTimer = Math.max(0, this.hintTimer - dt);
      for (const a of this.actors) {
        if (a.anim && a.anim.length > 1) {
          a.animT += dt * a.fps;
          if (a.animT >= 1) { a.animT -= 1; a.animIdx = (a.animIdx + 1) % a.anim.length; a.frame = a.anim[a.animIdx]; }
        } else if (a.anim && a.anim.length === 1) {
          a.frame = a.anim[0];
        }
      }
    }

    const ctx = this.ctx;
    ctx.save();
    if (this.shakeT > 0) {
      ctx.translate(
        Math.round((Math.random() - 0.5) * this.shakeAmp * 2 * S),
        Math.round((Math.random() - 0.5) * this.shakeAmp * 2 * S),
      );
    }

    const sxOff = Math.floor(this.scrollX);
    if (this.bg && this.assets[this.bg]) {
      ctx.drawImage(this.assets[this.bg], -Math.round(sxOff * S), 0);
    } else {
      ctx.fillStyle = "#141326";
      ctx.fillRect(0, 0, PW, PH);
    }

    ctx.save();
    ctx.scale(S, S);
    for (const fn of this.drawFns) fn(ctx, this.time, dt, "back");
    ctx.restore();

    this._drawShadows(ctx, sxOff);

    const sorted = this.actors.slice().sort((a, b) => a.z - b.z || a.y - b.y);
    for (const a of sorted) this._drawActor(ctx, a, sxOff);

    if (this.fg && this.assets[this.fg]) ctx.drawImage(this.assets[this.fg], -Math.round(sxOff * S), 0);

    ctx.save();
    ctx.scale(S, S);
    this._drawParticles(ctx, dt, sxOff);
    for (const fn of this.drawFns) fn(ctx, this.time, dt, "front");
    this._drawBubbles(ctx, sxOff);

    if (this._holdLayer) this._holdLayer(ctx, this.time, dt);

    // Subtle whisper-hint at bottom ONLY while learning
    if (this.hintKey && this.hintTimer > 0 && !this.inMenu) {
      const h = this.t(this.hintKey);
      const a = Math.min(1, this.hintTimer * 1.2) * 0.85;
      if (h) {
        const hw = measureText(h) + 10;
        ctx.save();
        ctx.globalAlpha = a;
        ctx.fillStyle = "rgba(16,15,28,0.72)";
        ctx.fillRect(Math.floor(VW / 2 - hw / 2), VH - 14, hw, 10);
        drawText(ctx, h, Math.floor(VW / 2 - measureText(h) / 2), VH - 11, "#dcd4c4");
        ctx.restore();
      }
    }

    if (this.flashA > 0.01) {
      ctx.save();
      ctx.globalAlpha = this.flashA;
      ctx.fillStyle = this.flashCol;
      ctx.fillRect(0, 0, VW, VH);
      ctx.restore();
    }
    if (this.fade > 0.005) {
      ctx.save();
      ctx.globalAlpha = Math.min(1, this.fade);
      ctx.fillStyle = this.fadeCol;
      ctx.fillRect(0, 0, VW, VH);
      ctx.restore();
    }
    ctx.restore();
    ctx.restore();

    const list = this._resolvers.splice(0, this._resolvers.length);
    for (const r of list) r(dt);
    requestAnimationFrame((t) => this._loop(t));
  }
}
