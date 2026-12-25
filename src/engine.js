// Sea Garden — 480x270 pixelart motor (Canvas 2D, egész pixeles rács, éles rajz)
import { getText, isDraft } from "./text.js";
import { sound } from "./audio.js";

export const VW = 480;
export const VH = 270;

const BAYER4 = [
  0, 8, 2, 10,
  12, 4, 14, 6,
  3, 11, 1, 9,
  15, 7, 13, 5,
];

// --- Crisp 4x6 / 5x6 bitmap font with full Hungarian & German diacritics ---
const FONT_BASE = {
  A: ["0110", "1001", "1001", "1111", "1001", "1001"],
  B: ["1110", "1001", "1110", "1001", "1001", "1110"],
  C: ["0111", "1000", "1000", "1000", "1000", "0111"],
  D: ["1110", "1001", "1001", "1001", "1001", "1110"],
  E: ["1111", "1000", "1110", "1000", "1000", "1111"],
  F: ["1111", "1000", "1110", "1000", "1000", "1000"],
  G: ["0111", "1000", "1000", "1011", "1001", "0111"],
  H: ["1001", "1001", "1111", "1001", "1001", "1001"],
  I: ["111", "010", "010", "010", "010", "111"],
  J: ["0011", "0001", "0001", "0001", "1001", "0110"],
  K: ["1001", "1010", "1100", "1010", "1001", "1001"],
  L: ["1000", "1000", "1000", "1000", "1000", "1111"],
  M: ["10001", "11011", "10101", "10101", "10001", "10001"],
  N: ["1001", "1101", "1101", "1011", "1011", "1001"],
  O: ["0110", "1001", "1001", "1001", "1001", "0110"],
  P: ["1110", "1001", "1001", "1110", "1000", "1000"],
  Q: ["0110", "1001", "1001", "1001", "1010", "0101"],
  R: ["1110", "1001", "1001", "1110", "1010", "1001"],
  S: ["0111", "1000", "0110", "0001", "0001", "1110"],
  T: ["111", "010", "010", "010", "010", "010"],
  U: ["1001", "1001", "1001", "1001", "1001", "0110"],
  V: ["1001", "1001", "1001", "1001", "0110", "0110"],
  W: ["10001", "10001", "10001", "10101", "11011", "10001"],
  X: ["1001", "1001", "0110", "0110", "1001", "1001"],
  Y: ["1001", "1001", "0110", "0100", "0100", "0100"],
  Z: ["1111", "0001", "0010", "0100", "1000", "1111"],

  a: ["0000", "0110", "0001", "0111", "1001", "0111"],
  b: ["1000", "1110", "1001", "1001", "1001", "1110"],
  c: ["0000", "0111", "1000", "1000", "1000", "0111"],
  d: ["0001", "0111", "1001", "1001", "1001", "0111"],
  e: ["0000", "0110", "1001", "1111", "1000", "0111"],
  f: ["0011", "0100", "1110", "0100", "0100", "0100"],
  g: ["0000", "0111", "1001", "0111", "0001", "0110"],
  h: ["1000", "1110", "1001", "1001", "1001", "1001"],
  i: ["01", "00", "01", "01", "01", "01"],
  j: ["001", "000", "001", "001", "101", "010"],
  k: ["1000", "1001", "1010", "1100", "1010", "1001"],
  l: ["10", "10", "10", "10", "10", "01"],
  m: ["00000", "11010", "10101", "10101", "10101", "10001"],
  n: ["0000", "1110", "1001", "1001", "1001", "1001"],
  o: ["0000", "0110", "1001", "1001", "1001", "0110"],
  p: ["0000", "1110", "1001", "1110", "1000", "1000"],
  q: ["0000", "0111", "1001", "0111", "0001", "0001"],
  r: ["000", "101", "110", "100", "100", "100"],
  s: ["0000", "0111", "1000", "0110", "0001", "1110"],
  t: ["010", "111", "010", "010", "010", "001"],
  u: ["0000", "1001", "1001", "1001", "1001", "0111"],
  v: ["0000", "1001", "1001", "1001", "0110", "0110"],
  w: ["00000", "10001", "10001", "10101", "11011", "10001"],
  x: ["0000", "1001", "0110", "0110", "1001", "1001"],
  y: ["0000", "1001", "1001", "0111", "0001", "0110"],
  z: ["0000", "1111", "0010", "0100", "1000", "1111"],
  "ß": ["0110", "1001", "1110", "1001", "1001", "1010"],

  "0": ["0110", "1011", "1011", "1101", "1101", "0110"],
  "1": ["010", "110", "010", "010", "010", "111"],
  "2": ["0110", "1001", "0010", "0100", "1000", "1111"],
  "3": ["1110", "0001", "0110", "0001", "0001", "1110"],
  "4": ["0010", "0110", "1010", "1111", "0010", "0010"],
  "5": ["1111", "1000", "1110", "0001", "0001", "1110"],
  "6": ["0111", "1000", "1110", "1001", "1001", "0110"],
  "7": ["1111", "0001", "0010", "0100", "0100", "0100"],
  "8": ["0110", "1001", "0110", "1001", "1001", "0110"],
  "9": ["0110", "1001", "0111", "0001", "0010", "1100"],

  ".": ["0", "0", "0", "0", "0", "1"],
  ",": ["00", "00", "00", "00", "01", "10"],
  "!": ["1", "1", "1", "1", "0", "1"],
  "?": ["0110", "1001", "0010", "0100", "0000", "0100"],
  ":": ["0", "0", "1", "0", "1", "0"],
  ";": ["00", "00", "01", "00", "01", "10"],
  "-": ["000", "000", "000", "111", "000", "000"],
  "–": ["0000", "0000", "0000", "1111", "0000", "0000"],
  "—": ["00000", "00000", "00000", "11111", "00000", "00000"],
  "/": ["001", "001", "010", "010", "100", "100"],
  "(": ["01", "10", "10", "10", "10", "01"],
  ")": ["10", "01", "01", "01", "01", "10"],
  "'": ["1", "1", "0", "0", "0", "0"],
  "’": ["1", "1", "0", "0", "0", "0"],
  '"': ["101", "101", "000", "000", "000", "000"],
  "„": ["000", "000", "000", "000", "101", "101"],
  "”": ["101", "101", "000", "000", "000", "000"],
  "*": ["000", "101", "010", "101", "000", "000"],
  "·": ["0", "0", "0", "1", "0", "0"],
  "…": ["00000", "00000", "00000", "00000", "00000", "10101"],
  "←": ["0000", "0010", "0100", "1111", "0100", "0010"],
  "→": ["0000", "0100", "0010", "1111", "0010", "0100"],
  " ": ["00", "00", "00", "00", "00", "00"],
};

// Diacritic map: [baseChar, accentType] ("acute", "umlaut", "dacute")
const DIACRITICS = {
  "á": ["a", "acute"], "é": ["e", "acute"], "í": ["i", "acute"], "ó": ["o", "acute"], "ú": ["u", "acute"],
  "ö": ["o", "umlaut"], "ü": ["u", "umlaut"], "ä": ["a", "umlaut"],
  "ő": ["o", "dacute"], "ű": ["u", "dacute"],
  "Á": ["A", "acute"], "É": ["E", "acute"], "Í": ["I", "acute"], "Ó": ["O", "acute"], "Ú": ["U", "acute"],
  "Ö": ["O", "umlaut"], "Ü": ["U", "umlaut"], "Ä": ["A", "umlaut"],
  "Ő": ["O", "dacute"], "Ű": ["U", "dacute"],
};

function glyphInfo(ch) {
  const d = DIACRITICS[ch];
  const base = d ? d[0] : ch;
  const rows = FONT_BASE[base] || FONT_BASE["?"];
  const w = rows[0].length;
  const isLower = base >= "a" && base <= "z" || base === "ß" || ch === "," || ch === ";" || ch === "„";
  return { rows, w, isLower, accent: d ? d[1] : null, isUpper: !isLower };
}

export function measureText(str, scale = 1) {
  let w = 0;
  for (let i = 0; i < str.length; i++) {
    const g = glyphInfo(str[i]);
    w += (g.w + (i < str.length - 1 ? 1 : 0)) * scale;
  }
  return w;
}

export function wrapText(str, maxW, scale = 1) {
  const words = str.split(" ");
  const lines = [];
  let cur = "";
  for (const wd of words) {
    const cand = cur ? cur + " " + wd : wd;
    if (measureText(cand, scale) <= maxW || !cur) {
      cur = cand;
    } else {
      lines.push(cur);
      cur = wd;
    }
  }
  if (cur) lines.push(cur);
  return lines;
}

export function drawPixelText(ctx, str, x, y, color, scale = 1) {
  ctx.fillStyle = color;
  let cx = Math.floor(x);
  const cy = Math.floor(y);
  for (let i = 0; i < str.length; i++) {
    const ch = str[i];
    const { rows, w, isLower, accent } = glyphInfo(ch);
    const hasDotlessI = ch === "í";
    const rowOff = rows.length === 5 ? 1 : 0; // align cap height smoothly with lowercase
    for (let ry = 0; ry < rows.length; ry++) {
      if (hasDotlessI && ry === 0) continue;
      const r = rows[ry];
      for (let rx = 0; rx < r.length; rx++) {
        if (r[rx] === "1") {
          ctx.fillRect(cx + rx * scale, cy + (ry + rowOff + 1) * scale, scale, scale);
        }
      }
    }
    if (accent) {
      const ay = isLower ? (ch === "í" ? cy : cy) : cy - scale;
      const mid = Math.floor(w / 2);
      if (accent === "acute") {
        ctx.fillRect(cx + mid * scale, ay + scale, scale, scale);
        ctx.fillRect(cx + Math.min(w - 1, mid + 1) * scale, ay, scale, scale);
      } else if (accent === "umlaut") {
        ctx.fillRect(cx + Math.max(0, mid - 1) * scale, ay, scale, scale);
        ctx.fillRect(cx + Math.min(w - 1, mid + 1) * scale, ay, scale, scale);
      } else if (accent === "dacute") {
        ctx.fillRect(cx + Math.max(0, mid - 1) * scale, ay + scale, scale, scale);
        ctx.fillRect(cx + mid * scale, ay, scale, scale);
        ctx.fillRect(cx + Math.min(w - 1, mid + 1) * scale, ay + scale, scale, scale);
        ctx.fillRect(cx + Math.min(w - 1, mid + 2) * scale, ay, scale, scale);
      }
    }
    cx += (w + 1) * scale;
  }
}

// --- Settings persistence ---
export function loadSettings() {
  try {
    const s = JSON.parse(localStorage.getItem("seagarden_opts") || "{}");
    return {
      lang: s.lang === "en" ? "en" : "hu",
      vol: typeof s.vol === "number" ? Math.max(0, Math.min(10, s.vol)) : 7,
      tempo: typeof s.tempo === "number" ? Math.max(0, Math.min(2, s.tempo)) : 1,
    };
  } catch {
    return { lang: "hu", vol: 7, tempo: 1 };
  }
}

export function saveSettings(opts) {
  try {
    localStorage.setItem("seagarden_opts", JSON.stringify(opts));
  } catch {}
}

// --- Input manager (Keyboard + Mouse + Gamepad API) ---
class InputManager {
  constructor(canvas) {
    this.canvas = canvas;
    this.keys = new Set();
    this.justAction = false;
    this.justBack = false;
    this.justUp = false;
    this.justDown = false;
    this.justLeft = false;
    this.justRight = false;
    this.turnTriggered = false;
    this.pointerX = null;
    this.pointerY = null;
    this.clickTargetX = null;
    this.clickRaw = false;
    this.padPrev = {};

    window.addEventListener("keydown", (e) => {
      sound.unlock();
      if (["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "Space", " "].includes(e.key)) {
        e.preventDefault();
      }
      const k = e.code;
      if (!this.keys.has(k)) {
        if (k === "Space" || k === "Enter" || k === "KeyE") this.justAction = true;
        if (k === "Escape" || k === "Backspace") this.justBack = true;
        if (k === "ArrowUp" || k === "KeyW") this.justUp = true;
        if (k === "ArrowDown" || k === "KeyS") this.justDown = true;
        if (k === "ArrowLeft" || k === "KeyA") { this.justLeft = true; this.turnTriggered = true; }
        if (k === "ArrowRight" || k === "KeyD") { this.justRight = true; this.turnTriggered = true; }
      }
      this.keys.add(k);
    });
    window.addEventListener("keyup", (e) => {
      this.keys.delete(e.code);
    });
    window.addEventListener("blur", () => this.keys.clear());

    canvas.addEventListener("pointerdown", (e) => {
      sound.unlock();
      const r = canvas.getBoundingClientRect();
      const px = Math.floor(((e.clientX - r.left) / r.width) * VW);
      const py = Math.floor(((e.clientY - r.top) / r.height) * VH);
      this.pointerX = px;
      this.pointerY = py;
      this.clickTargetX = px;
      this.clickRaw = true;
      this.justAction = true;
    });
  }

  pollGamepad() {
    const pads = navigator.getGamepads ? navigator.getGamepads() : [];
    const gp = pads && pads[0];
    if (!gp) return;
    const btn = (i) => !!(gp.buttons[i] && gp.buttons[i].pressed);
    const ax = gp.axes[0] || 0;
    const ay = gp.axes[1] || 0;
    const cur = {
      a: btn(0),
      b: btn(1),
      start: btn(9),
      up: btn(12) || ay < -0.5,
      down: btn(13) || ay > 0.5,
      left: btn(14) || ax < -0.5,
      right: btn(15) || ax > 0.5,
    };
    const p = this.padPrev;
    if (cur.a && !p.a) this.justAction = true;
    if ((cur.b && !p.b) || (cur.start && !p.start)) this.justBack = true;
    if (cur.up && !p.up) this.justUp = true;
    if (cur.down && !p.down) this.justDown = true;
    if (cur.left && !p.left) { this.justLeft = true; this.turnTriggered = true; }
    if (cur.right && !p.right) { this.justRight = true; this.turnTriggered = true; }
    this.padLeft = cur.left;
    this.padRight = cur.right;
    this.padPrev = cur;
  }

  dir() {
    let d = 0;
    if (this.keys.has("ArrowLeft") || this.keys.has("KeyA") || this.padLeft) d -= 1;
    if (this.keys.has("ArrowRight") || this.keys.has("KeyD") || this.padRight) d += 1;
    return d;
  }

  consumeAction() {
    if (this.justAction) { this.justAction = false; return true; }
    return false;
  }
  consumeBack() {
    if (this.justBack) { this.justBack = false; return true; }
    return false;
  }
  consumeUp() {
    if (this.justUp) { this.justUp = false; return true; }
    return false;
  }
  consumeDown() {
    if (this.justDown) { this.justDown = false; return true; }
    return false;
  }
  consumeLeft() {
    if (this.justLeft) { this.justLeft = false; return true; }
    return false;
  }
  consumeRight() {
    if (this.justRight) { this.justRight = false; return true; }
    return false;
  }
  consumeTurn() {
    if (this.turnTriggered) { this.turnTriggered = false; return true; }
    return false;
  }
  consumeClick() {
    if (this.clickRaw) {
      this.clickRaw = false;
      return { x: this.pointerX, y: this.pointerY };
    }
    return null;
  }
  clearEdges() {
    this.justAction = false;
    this.justBack = false;
    this.justUp = false;
    this.justDown = false;
    this.justLeft = false;
    this.justRight = false;
    this.turnTriggered = false;
    this.clickRaw = false;
  }
}

// --- Particle effects (rain, leaves, steam) ---
class FxLayer {
  constructor(kind, rects, count, colors) {
    this.kind = kind;
    this.rects = rects;
    this.colors = colors;
    this.items = [];
    for (let i = 0; i < count; i++) this.items.push(this._spawn(true));
  }
  _spawn(randY = false) {
    const r = this.rects[Math.floor(Math.random() * this.rects.length)];
    const col = this.colors[Math.floor(Math.random() * this.colors.length)];
    if (this.kind === "rain") {
      return { r, x: r.x + Math.random() * r.w, y: randY ? r.y + Math.random() * r.h : r.y - 4, vx: -18 - Math.random() * 14, vy: 110 + Math.random() * 45, len: 4 + Math.floor(Math.random() * 4), col };
    } else if (this.kind === "leaf") {
      return { r, x: r.x + Math.random() * r.w, y: randY ? r.y + Math.random() * r.h : r.y, vx: 6 + Math.random() * 8, vy: 10 + Math.random() * 8, ph: Math.random() * 6.28, col };
    } else {
      return { r, x: r.x + r.w * 0.5 + (Math.random() - 0.5) * r.w * 0.6, y: r.y + r.h - Math.random() * (randY ? r.h : 2), vx: (Math.random() - 0.5) * 4, vy: -8 - Math.random() * 8, life: randY ? Math.random() : 0, col };
    }
  }
  update(dt, time) {
    for (let i = 0; i < this.items.length; i++) {
      const p = this.items[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      if (this.kind === "leaf") p.x += Math.sin(time * 2.1 + p.ph) * 8 * dt;
      if (this.kind === "steam") {
        p.life += dt * 0.45;
        if (p.life > 1 || p.y < p.r.y) this.items[i] = this._spawn(false);
      } else {
        if (p.y > p.r.y + p.r.h) this.items[i] = this._spawn(false);
        if (p.x < p.r.x - 4) p.x = p.r.x + p.r.w;
        if (p.x > p.r.x + p.r.w + 4) p.x = p.r.x;
      }
    }
  }
  draw(ctx) {
    for (const p of this.items) {
      ctx.fillStyle = p.col;
      const ix = Math.floor(p.x);
      const iy = Math.floor(p.y);
      if (ix < p.r.x || ix > p.r.x + p.r.w || iy < p.r.y || iy > p.r.y + p.r.h) continue;
      if (this.kind === "rain") {
        for (let k = 0; k < p.len; k++) ctx.fillRect(ix - Math.floor(k * 0.2), iy + k, 1, 1);
      } else if (this.kind === "leaf") {
        ctx.fillRect(ix, iy, 2, 1);
      } else {
        if (p.life < 0.9) ctx.fillRect(ix, iy, p.life > 0.4 ? 2 : 1, 1);
      }
    }
  }
}

export class Engine {
  constructor(canvas, assets) {
    this.display = canvas;
    this.dctx = canvas.getContext("2d");
    this.buf = document.createElement("canvas");
    this.buf.width = VW;
    this.buf.height = VH;
    this.ctx = this.buf.getContext("2d");
    this.ctx.imageSmoothingEnabled = false;

    this.assets = assets;
    this.input = new InputManager(canvas);
    this.opts = loadSettings();
    sound.setVolume(this.opts.vol);

    this.time = 0;
    this.lastTs = 0;
    this.fade = 1.0;        // 0 = clear, 1 = opaque darkColor
    this.fadeColor = "#0d1a1e";

    this.bg = null;
    this.fg = null;
    this.actors = [];
    this.fx = [];
    this.overlays = [];     // custom draw(ctx, time) callbacks
    this.bubbles = [];
    this.hint = "";
    this.hintKey = "";
    this.hotspots = [];
    this.reflectY = null;   // if set, draw subtle broken horizontal scanline reflection below this Y
    this.fogDissolve = null;// { imgA, imgB, progress, fogA, fogB }
    this.caustics = 0;      // 0..1 water caustics on canteen table
    this.paused = false;
    this.inMenu = false;
    this.onPauseRequest = null;

    this._frameResolvers = [];
    this._loop = this._loop.bind(this);
    this._pixelCache = new Map();
    this._dissolveCanvas = document.createElement("canvas");
    this._dissolveCanvas.width = VW;
    this._dissolveCanvas.height = VH;
    this._dissolveCtx = this._dissolveCanvas.getContext("2d");
    this._dissolveOut = this._dissolveCtx.createImageData(VW, VH);

    requestAnimationFrame(this._loop);
  }

  t(key) {
    return getText(key, this.opts.lang);
  }

  textSpeed() {
    return [18, 28, 44][this.opts.tempo] || 28;
  }

  clearScene() {
    this.bg = null;
    this.fg = null;
    this.actors = [];
    this.fx = [];
    this.overlays = [];
    this.bubbles = [];
    this.hotspots = [];
    this.reflectY = null;
    this.fogDissolve = null;
    this.caustics = 0;
    this.hintKey = "";
    this.hint = "";
    this.input.clickTargetX = null;
  }

  clearBubbles() {
    for (const b of this.bubbles) b.cancelled = true;
    this.bubbles = [];
  }

  clearPendingActions() {
    this.input.clearEdges();
  }

  setHint(key) {
    this.hintKey = key || "";
    this.hint = key ? this.t(key) : "";
  }

  addActor({ id, sheet, fw, fh, x, y, flip = false, frame = 0, frames = [0, 1], fps = 1.6, z = 10, headH = null, footOff = 2 }) {
    const a = {
      id,
      img: this.assets[sheet],
      fw, fh,
      x, y,
      flip,
      frame,
      anim: frames,
      animIdx: 0,
      animT: Math.random() * 0.5,
      fps,
      z,
      footOff,
      headH: headH ?? (fh === 40 ? 34 : 52),
      visible: true,
      shadow: true,
      setAnim(list, newFps = 6) {
        if (this.anim === list) return;
        this.anim = list;
        this.animIdx = 0;
        this.animT = 0;
        this.fps = newFps;
        this.frame = list[0];
      },
    };
    this.actors.push(a);
    return a;
  }

  addFx(kind, rects, count, colors) {
    const layer = new FxLayer(kind, rects, count, colors);
    this.fx.push(layer);
    return layer;
  }

  nextFrame() {
    return new Promise((res) => {
      this._frameResolvers.push(res);
    });
  }

  async wait(sec) {
    let t = 0;
    while (t < sec) {
      t += await this.nextFrame();
    }
  }

  async fadeTo(target, dur = 0.7, color = "#0d1a1e") {
    this.fadeColor = color;
    const start = this.fade;
    let t = 0;
    while (t < dur) {
      t += await this.nextFrame();
      const k = Math.min(1, t / dur);
      this.fade = start + (target - start) * k;
    }
    this.fade = target;
  }

  async walkTo(actor, targetX, speed = 42, idleAnim = [0, 1], walkAnim = [2, 3, 4, 5]) {
    if (Math.abs(targetX - actor.x) < 1) return;
    actor.flip = targetX < actor.x;
    actor.setAnim(walkAnim, 6.5);
    let stepT = 0;
    while (Math.abs(targetX - actor.x) > 1.2) {
      const dt = await this.nextFrame();
      const dir = targetX > actor.x ? 1 : -1;
      actor.x += dir * speed * dt;
      if ((dir > 0 && actor.x > targetX) || (dir < 0 && actor.x < targetX)) actor.x = targetX;
      stepT += dt;
      if (stepT > 0.34) {
        stepT = 0;
        sound.play("step");
      }
    }
    actor.x = targetX;
    actor.setAnim(idleAnim, 1.8);
  }

  sayHandle(actor, key, opt = {}) {
    const text = opt.rawText ?? this.t(key);
    const bubble = {
      actor,
      key,
      text,
      lines: wrapText(text, opt.maxW || 176, 1),
      total: text.length,
      shown: opt.instant ? text.length : 0,
      lastSfx: 0,
      alpha: 0,
      auto: opt.auto ?? -1,
      waitTimer: 0,
      foreign: !!opt.foreign,
      plaque: !!opt.plaque,
      whisper: !!opt.whisper,
      draft: opt.draft !== undefined ? opt.draft : isDraft(key),
      anchor: opt.anchor || null,
      skippable: opt.skippable !== false,
      done: false,
      cancelled: false,
      resolve: null,
    };
    const promise = new Promise((res) => { bubble.resolve = res; });
    if (!opt.stack) this.bubbles = this.bubbles.filter((b) => b.whisper);
    this.bubbles.push(bubble);
    return {
      promise,
      get done() { return bubble.done || bubble.cancelled; },
      cancel: () => {
        bubble.cancelled = true;
        bubble.done = true;
        this.bubbles = this.bubbles.filter((b) => b !== bubble);
        if (bubble.resolve) bubble.resolve();
      },
    };
  }

  say(actor, key, opt = {}) {
    return this.sayHandle(actor, key, opt).promise;
  }

  _getPixels(name) {
    if (this._pixelCache.has(name)) return this._pixelCache.get(name);
    const img = this.assets[name];
    const c = document.createElement("canvas");
    c.width = VW; c.height = VH;
    const cx = c.getContext("2d");
    cx.drawImage(img, 0, 0, VW, VH);
    const data = cx.getImageData(0, 0, VW, VH).data;
    this._pixelCache.set(name, data);
    return data;
  }

  _renderFogDissolve(ctx, d) {
    const a = this._getPixels(d.imgA);
    const b = this._getPixels(d.imgB);
    const out = this._dissolveOut.data;
    const p = d.progress;
    const mixK = Math.max(0, Math.min(1, (p - 0.35) / 0.3));
    const smMix = mixK * mixK * (3 - 2 * mixK);
    const fr = d.fogA[0] + (d.fogB[0] - d.fogA[0]) * smMix;
    const fg = d.fogA[1] + (d.fogB[1] - d.fogA[1]) * smMix;
    const fb = d.fogA[2] + (d.fogB[2] - d.fogA[2]) * smMix;

    const qoRaw = Math.max(0, Math.min(1, p / 0.44));
    const qo = qoRaw * qoRaw * (3 - 2 * qoRaw);
    const qiRaw = Math.max(0, Math.min(1, (p - 0.56) / 0.44));
    const qi = qiRaw * qiRaw * (3 - 2 * qiRaw);
    const first = p < 0.5;

    for (let y = 0; y < VH; y++) {
      const row = (y & 3) * 4;
      for (let x = 0; x < VW; x++) {
        const idx = (y * VW + x) * 4;
        const bayer = (BAYER4[row + (x & 3)] + 0.5) / 16.0;
        if (first) {
          const r = a[idx], g = a[idx + 1], bl = a[idx + 2];
          const lum = (r * 0.299 + g * 0.587 + bl * 0.114) / 255.0;
          let f = Math.max(0, Math.min(1, qo * 1.62 - lum * 0.62));
          f = Math.max(0, Math.min(1, Math.floor(f * 4 + bayer) / 4));
          out[idx] = r + (fr - r) * f;
          out[idx + 1] = g + (fg - g) * f;
          out[idx + 2] = bl + (fb - bl) * f;
          out[idx + 3] = 255;
        } else {
          const r = b[idx], g = b[idx + 1], bl = b[idx + 2];
          const lum = (r * 0.299 + g * 0.587 + bl * 0.114) / 255.0;
          let f = 1 - Math.max(0, Math.min(1, qi * 1.62 - lum * 0.62));
          f = Math.max(0, Math.min(1, Math.floor(f * 4 + bayer) / 4));
          out[idx] = r + (fr - r) * f;
          out[idx + 1] = g + (fg - g) * f;
          out[idx + 2] = bl + (fb - bl) * f;
          out[idx + 3] = 255;
        }
      }
    }
    this._dissolveCtx.putImageData(this._dissolveOut, 0, 0);
    ctx.drawImage(this._dissolveCanvas, 0, 0);
  }

  _drawCaustics(ctx, strength, time) {
    if (strength <= 0.01) return;
    const x0 = 176, y0 = 204, x1 = 266, y1 = 231;
    const t = time * 1.05;
    const mr = Math.round(255 + (158 - 255) * strength);
    const mg = Math.round(240 + (245 - 240) * strength);
    const mb = Math.round(194 + (219 - 194) * strength);
    ctx.fillStyle = `rgba(${mr},${mg},${mb},0.62)`;
    for (let y = y0; y < y1; y++) {
      const left = 186 - (y - 204) * 0.44;
      const right = left + 70;
      const row = (y & 3) * 4;
      for (let x = Math.floor(left); x < Math.ceil(right); x++) {
        if (x < x0 || x > x1) continue;
        const c = Math.sin(x * 0.30 + t + 1.6 * Math.sin(y * 0.55 - t * 0.7))
                + Math.sin(y * 0.45 - t * 0.8 + 1.3 * Math.sin(x * 0.22 + t * 0.5));
        const line = 1 - Math.min(1, Math.abs(c) / 0.42);
        if (line > 0.42) {
          const dx = (x - 274) / 86;
          const dy = (y - 214) / 38;
          const near = Math.max(0, 1 - Math.sqrt(dx * dx + dy * dy));
          const bayer = (BAYER4[row + (x & 3)] + 0.5) / 16.0;
          if (strength * (0.55 + 0.9 * near) > bayer) {
            ctx.fillRect(x, y, 1, 1);
          }
        }
      }
    }
  }

  _drawActor(ctx, a, alpha = 1, flipY = false) {
    if (!a.visible || !a.img) return;
    const sx = a.frame * a.fw;
    const drawX = Math.floor(a.x - a.fw / 2);
    const drawY = Math.floor(a.y - (a.fh - a.footOff));
    ctx.save();
    ctx.globalAlpha = alpha;
    if (flipY) {
      ctx.translate(drawX + (a.flip ? a.fw : 0), Math.floor(a.y * 2 - drawY));
      ctx.scale(a.flip ? -1 : 1, -1);
      // Simple broken scanline reflection bands
      for (let band = 0; band < a.fh; band += 2) {
        const wave = Math.round(Math.sin(this.time * 2.5 + band * 0.45) * 1.1);
        ctx.drawImage(a.img, sx, band, a.fw, 2, wave, band, a.fw, 2);
      }
    } else {
      if (a.shadow) {
        ctx.fillStyle = "rgba(18,22,28,0.34)";
        const sw = a.fh === 40 ? 12 : 16;
        ctx.fillRect(Math.floor(a.x - sw / 2), Math.floor(a.y - 1), sw, 3);
      }
      if (a.flip) {
        ctx.translate(drawX + a.fw, drawY);
        ctx.scale(-1, 1);
        ctx.drawImage(a.img, sx, 0, a.fw, a.fh, 0, 0, a.fw, a.fh);
      } else {
        ctx.drawImage(a.img, sx, 0, a.fw, a.fh, drawX, drawY, a.fw, a.fh);
      }
    }
    ctx.restore();
  }

  _drawBubbles(ctx) {
    for (const b of this.bubbles) {
      const padX = 6, padY = 5, lh = 10;
      let maxLw = 0;
      for (const l of b.lines) maxLw = Math.max(maxLw, measureText(l));
      const w = maxLw + padX * 2 + (b.draft ? 3 : 0);
      const h = b.lines.length * lh + padY * 2 - 1;
      const ax = b.anchor ? b.anchor.x : (b.actor ? b.actor.x : VW / 2);
      const ay = b.anchor ? b.anchor.y : (b.actor ? b.actor.y - b.actor.headH - 4 : 90);
      const x = Math.floor(Math.max(5, Math.min(VW - 5 - w, ax - w / 2)));
      const y = Math.floor(Math.max(5, ay - h - (b.plaque ? 0 : 4)));
      const tailX = Math.floor(Math.max(x + 5, Math.min(x + w - 6, ax)));

      ctx.save();
      ctx.globalAlpha = b.whisper ? b.alpha * 0.78 : b.alpha;

      if (b.whisper) {
        // Bare atmospheric murmur text (Badacsony "…forma-1…") — no clunky box!
        drawPixelText(ctx, b.text, x + padX + 1, y + padY + 1, "rgba(38,32,26,0.55)");
        drawPixelText(ctx, b.text, x + padX, y + padY, "#efe6cf");
        ctx.restore();
        continue;
      }

      const bg = b.plaque ? "#28232e" : (b.foreign ? "#d6d2c8" : "#f2ecdc");
      const fg = b.plaque ? "#efe6d0" : (b.foreign ? "#5c5762" : "#28232e");
      const rim = b.plaque ? "#6d6574" : "#2a2430";

      // Soft drop shadow
      ctx.fillStyle = "rgba(14,18,22,0.3)";
      ctx.fillRect(x + 1, y + 2, w, h);

      // Rounded-corner 1px pixel box
      ctx.fillStyle = rim;
      ctx.fillRect(x + 1, y, w - 2, h);
      ctx.fillRect(x, y + 1, w, h - 2);
      ctx.fillStyle = bg;
      ctx.fillRect(x + 1, y + 1, w - 2, h - 2);

      // Speech tail
      if (!b.plaque && b.actor) {
        ctx.fillStyle = rim;
        ctx.fillRect(tailX - 2, y + h, 5, 1);
        ctx.fillRect(tailX - 1, y + h + 1, 3, 2);
        ctx.fillStyle = bg;
        ctx.fillRect(tailX - 1, y + h - 1, 3, 2);
        ctx.fillRect(tailX, y + h + 1, 1, 1);
      }

      // Subtle muted gold draft dot (top-right corner) for Virag's rewrites
      if (b.draft) {
        ctx.fillStyle = "#c9a65a";
        ctx.fillRect(x + w - 4, y + 2, 2, 2);
      }

      // Revealed text
      let rem = Math.floor(b.shown);
      for (let i = 0; i < b.lines.length; i++) {
        const line = b.lines[i];
        if (rem <= 0) break;
        const part = line.slice(0, rem);
        drawPixelText(ctx, part, x + padX, y + padY + 1 + i * lh, fg);
        rem -= line.length + 1;
      }
      ctx.restore();
    }
  }

  _loop(ts) {
    if (!this.lastTs) this.lastTs = ts;
    const rawDt = (ts - this.lastTs) / 1000;
    this.lastTs = ts;
    const dt = Math.min(0.05, Math.max(0.001, rawDt));

    this.input.pollGamepad();
    if (!this.paused) this.time += dt;

    // Update actors
    if (!this.paused) {
      for (const a of this.actors) {
        if (a.anim && a.anim.length > 1) {
          a.animT += dt;
          if (a.animT >= 1 / a.fps) {
            a.animT = 0;
            a.animIdx = (a.animIdx + 1) % a.anim.length;
            a.frame = a.anim[a.animIdx];
          }
        }
      }
      for (const f of this.fx) f.update(dt, this.time);

      // Update speech bubbles
      const spd = this.textSpeed();
      for (let i = this.bubbles.length - 1; i >= 0; i--) {
        const b = this.bubbles[i];
        b.alpha = Math.min(1, b.alpha + dt * 7);
        if (b.shown < b.total) {
          b.shown = Math.min(b.total, b.shown + dt * spd);
          if (Math.floor(b.shown) - b.lastSfx >= 3 && !b.whisper) {
            b.lastSfx = Math.floor(b.shown);
            sound.play("letter");
          }
        } else if (b.auto >= 0) {
          b.waitTimer += dt;
          if (b.waitTimer >= b.auto) {
            b.done = true;
            this.bubbles.splice(i, 1);
            if (b.resolve) b.resolve();
            continue;
          }
        }
        if (b.skippable && b.auto < 0 && this.input.consumeAction()) {
          if (b.shown < b.total) {
            b.shown = b.total;
          } else {
            b.done = true;
            this.bubbles.splice(i, 1);
            if (b.resolve) b.resolve();
          }
        }
      }
    }

    // Pause toggle only during gameplay (never over title/options/scene menus)
    if (!this.inMenu && this.onPauseRequest && this.input.consumeBack()) {
      this.onPauseRequest();
    }

    // --- Render 480x270 frame ---
    const ctx = this.ctx;
    ctx.fillStyle = "#0d1a1e";
    ctx.fillRect(0, 0, VW, VH);

    if (this.fogDissolve) {
      this._renderFogDissolve(ctx, this.fogDissolve);
    } else if (this.bg && this.assets[this.bg]) {
      ctx.drawImage(this.assets[this.bg], 0, 0, VW, VH);
    }

    // Pre-actor overlays (e.g., FLIDA glass echo, canteen water caustics)
    if (this.caustics > 0) this._drawCaustics(ctx, this.caustics, this.time);
    for (const fn of this.overlays) fn(ctx, this.time, "back");

    // Subtle wet-surface broken reflections below reflectY
    const sorted = [...this.actors].sort((a, b) => a.z - b.z || a.y - b.y);
    if (this.reflectY !== null) {
      for (const a of sorted) {
        if (a.z < 30) this._drawActor(ctx, a, 0.24, true);
      }
    }

    // Draw background actors (z < 20)
    for (const a of sorted) if (a.z < 20) this._drawActor(ctx, a);

    // Optional foreground mask (e.g. BOMIDO storefront glass mullions so Bluem steps inside!)
    if (this.fg && this.assets[this.fg]) {
      ctx.drawImage(this.assets[this.fg], 0, 0, VW, VH);
    }

    // Draw foreground actors (z >= 20)
    for (const a of sorted) if (a.z >= 20) this._drawActor(ctx, a);

    // Particle FX
    for (const f of this.fx) f.draw(ctx);

    // Quiet hotspot indicator dots (zero neon/bounce!)
    for (const h of this.hotspots) {
      if (h.active && !h.done) {
        const pulse = 0.55 + 0.35 * Math.sin(this.time * 2.8);
        ctx.save();
        ctx.globalAlpha = pulse;
        ctx.fillStyle = "#2a2430";
        ctx.fillRect(Math.floor(h.x - 2), Math.floor(h.iy - 2), 5, 5);
        ctx.fillStyle = "#efe6d0";
        ctx.fillRect(Math.floor(h.x - 1), Math.floor(h.iy - 1), 3, 3);
        ctx.restore();
      }
    }

    // Speech bubbles
    this._drawBubbles(ctx);

    // Subtle top/bottom UI overlays (title/menu/end/options)
    for (const fn of this.overlays) fn(ctx, this.time, "front");

    // Quiet minimal bottom-center hint bar (only when active)
    if (this.hint) {
      const tw = measureText(this.hint);
      const hx = Math.floor(VW / 2 - tw / 2);
      ctx.save();
      ctx.fillStyle = "rgba(18,22,26,0.58)";
      ctx.fillRect(hx - 6, VH - 16, tw + 12, 12);
      drawPixelText(ctx, this.hint, hx, VH - 13, "#dfd7c4");
      ctx.restore();
    }

    // Fade curtain
    if (this.fade > 0.005) {
      ctx.save();
      ctx.globalAlpha = Math.min(1, this.fade);
      ctx.fillStyle = this.fadeColor;
      ctx.fillRect(0, 0, VW, VH);
      ctx.restore();
    }

    // Blit crisp nearest-neighbor to display canvas
    this.dctx.imageSmoothingEnabled = false;
    this.dctx.drawImage(this.buf, 0, 0, this.display.width, this.display.height);

    // Advance scene coroutines
    if (!this.paused) {
      const list = this._frameResolvers;
      this._frameResolvers = [];
      for (const r of list) r(dt);
    }

    requestAnimationFrame(this._loop);
  }
}
