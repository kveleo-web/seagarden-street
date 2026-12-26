// Sea Garden — 480x270 organikus pixelart motor (Canvas 2D, egész pixeles rács)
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
  g: ["0000", "0111", "1001", "1001", "0111", "0001", "0110"],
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
  "|": ["1", "1", "1", "1", "1", "1"],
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
  "↑": ["00100", "01110", "10101", "00100", "00100", "00100"],
  "↓": ["00100", "00100", "00100", "10101", "01110", "00100"],
  "_": ["0000", "0000", "0000", "0000", "0000", "1111"],
  "©": ["01110", "10001", "10111", "10100", "10001", "01110"],
  "°": ["010", "101", "010", "000", "000", "000"],
  ">": ["100", "010", "001", "010", "100", "000"],
  "<": ["001", "010", "100", "010", "001", "000"],
  "[": ["11", "10", "10", "10", "10", "11"],
  "]": ["11", "01", "01", "01", "01", "11"],
  "{": ["011", "010", "100", "010", "010", "011"],
  "}": ["110", "010", "001", "010", "010", "110"],
  "@": ["01110", "10001", "10111", "10101", "10000", "01110"],
  "#": ["01010", "11111", "01010", "11111", "01010", "00000"],
  "%": ["1001", "0001", "0010", "0100", "1000", "1001"],
  "&": ["0110", "1001", "0110", "1011", "1001", "0111"],
  "+": ["000", "010", "111", "010", "000", "000"],
  "=": ["000", "111", "000", "111", "000", "000"],
  " ": ["00", "00", "00", "00", "00", "00"],
};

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
  const isLower = (base >= "a" && base <= "z") || base === "ß" || ch === "," || ch === ";" || ch === "„";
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
    const rowOff = rows.length === 5 ? 1 : 0;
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
      const ay = isLower ? cy : cy - scale;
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

// --- Diegetic non-numeric memory motif icons (Pause & End screens — ZERO scores/XP!) ---
const MOTIF_ORDER = [
  "piano", "cat_sketch", "perfume", "shutter_cat", "glass_echo",
  "footer", "zsofi_ai", "flida_jar", "rocket", "ovi_blocks",
  "bada_foam", "hotfix", "caricature", "dance", "ham", "letter",
];
const MOTIF_ICONS = {
  piano: [
    "1111111",
    "1010101",
    "1010101",
    "1111111",
    "1111111",
    "1000001",
    "1111111",
  ],
  cat_sketch: [
    "1000001",
    "1100011",
    "1111111",
    "1010101",
    "1111111",
    "0111110",
    "0011100",
  ],
  perfume: [
    "0011100",
    "0001000",
    "0111110",
    "1000001",
    "1011101",
    "1000001",
    "0111110",
  ],
  shutter_cat: [
    "1111111",
    "1000001",
    "1111111",
    "1000001",
    "1111111",
    "1010101",
    "1111111",
  ],
  glass_echo: [
    "1111111",
    "1001001",
    "1010001",
    "1000101",
    "1001001",
    "1000001",
    "1111111",
  ],
  footer: [
    "1111111",
    "1000001",
    "1011101",
    "1000001",
    "1111111",
    "1111111",
    "1111111",
  ],
  zsofi_ai: [
    "0111110",
    "1000001",
    "1010101",
    "1000001",
    "0111110",
    "0001000",
    "0011100",
  ],
  flida_jar: [
    "0111110",
    "0101010",
    "0111110",
    "1000001",
    "1010101",
    "1000001",
    "0111110",
  ],
  rocket: [
    "0001000",
    "0011100",
    "0111110",
    "0101010",
    "0111110",
    "1101011",
    "1001001",
  ],
  ovi_blocks: [
    "0011100",
    "0010100",
    "0011100",
    "1110111",
    "1010101",
    "1010101",
    "1110111",
  ],
  bada_foam: [
    "0111110",
    "1111111",
    "1000001",
    "1000011",
    "1000001",
    "1000001",
    "0111110",
  ],
  hotfix: [
    "0001100",
    "0011000",
    "0111110",
    "0001100",
    "0011000",
    "0110000",
    "0100000",
  ],
  caricature: [
    "0000011",
    "0000110",
    "0001100",
    "0011000",
    "0110000",
    "1100000",
    "1111111",
  ],
  dance: [
    "0001000",
    "0010100",
    "0100010",
    "0011100",
    "0001000",
    "0010100",
    "0100010",
  ],
  ham: [
    "0011100",
    "0111110",
    "1101011",
    "1110111",
    "1111111",
    "0111110",
    "0011100",
  ],
  letter: [
    "1111111",
    "1100011",
    "1010101",
    "1001001",
    "1000001",
    "1000001",
    "1111111",
  ],
};

export function drawMotifStrip(ctx, motifs, y) {
  const gap = 11;
  const totalW = MOTIF_ORDER.length * 7 + (MOTIF_ORDER.length - 1) * (gap - 7);
  let x = Math.floor(VW / 2 - totalW / 2);
  for (const key of MOTIF_ORDER) {
    const lit = motifs && motifs.has(key);
    const grid = MOTIF_ICONS[key];
    ctx.fillStyle = lit ? "#d9b060" : "rgba(104,116,124,0.38)";
    for (let ry = 0; ry < grid.length; ry++) {
      for (let rx = 0; rx < grid[ry].length; rx++) {
        if (grid[ry][rx] === "1") ctx.fillRect(x + rx, y + ry, 1, 1);
      }
    }
    x += gap;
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
    this.pointerDown = false;
    this.justAction = false;
    this.justBack = false;
    this.justUp = false;
    this.justDown = false;
    this.justLeft = false;
    this.justRight = false;
    this.justDash = false;
    this.lastTapDir = 0;
    this.lastTapTs = 0;
    this.turnTriggered = false;
    this.pointerX = null;
    this.pointerY = null;
    this.hoverX = -1;
    this.hoverY = -1;
    this.keyQueue = [];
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
        this.keyQueue.push(k);
        if (k === "Space" || k === "Enter" || k === "KeyE") this.justAction = true;
        if (k === "Escape" || k === "Backspace") this.justBack = true;
        if (k === "ArrowUp" || k === "KeyW") this.justUp = true;
        if (k === "ArrowDown" || k === "KeyS") this.justDown = true;
        if (k === "KeyC") this.justDash = true;
        if (k === "ArrowLeft" || k === "KeyA") {
          const nowTs = performance.now();
          if (this.lastTapDir === -1 && nowTs - this.lastTapTs < 260) this.justDash = true;
          this.lastTapDir = -1; this.lastTapTs = nowTs;
          this.justLeft = true; this.turnTriggered = true;
        }
        if (k === "ArrowRight" || k === "KeyD") {
          const nowTs = performance.now();
          if (this.lastTapDir === 1 && nowTs - this.lastTapTs < 260) this.justDash = true;
          this.lastTapDir = 1; this.lastTapTs = nowTs;
          this.justRight = true; this.turnTriggered = true;
        }
      }
      this.keys.add(k);
    });
    window.addEventListener("keyup", (e) => {
      this.keys.delete(e.code);
    });
    window.addEventListener("blur", () => {
      this.keys.clear();
      this.pointerDown = false;
    });

    canvas.addEventListener("pointerdown", (e) => {
      sound.unlock();
      this.pointerDown = true;
      const r = canvas.getBoundingClientRect();
      const px = Math.floor(((e.clientX - r.left) / r.width) * VW);
      const py = Math.floor(((e.clientY - r.top) / r.height) * VH);
      this.pointerX = px;
      this.pointerY = py;
      this.hoverX = px;
      this.hoverY = py;
      this.clickTargetX = px;
      this.clickRaw = true;
      this.justAction = true;
    });
    canvas.addEventListener("pointermove", (e) => {
      const r = canvas.getBoundingClientRect();
      this.hoverX = Math.floor(((e.clientX - r.left) / r.width) * VW);
      this.hoverY = Math.floor(((e.clientY - r.top) / r.height) * VH);
    });
    window.addEventListener("pointerup", () => {
      this.pointerDown = false;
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
    this.padA = cur.a;
    this.padPrev = cur;
  }

  holdingDrive() {
    return (
      this.keys.has("ArrowRight") ||
      this.keys.has("KeyD") ||
      this.keys.has("Space") ||
      this.keys.has("Enter") ||
      this.pointerDown ||
      !!this.padRight ||
      !!this.padA
    );
  }

  holdingSprint() {
    return this.keys.has("ShiftLeft") || this.keys.has("ShiftRight");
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
  consumeDash() {
    if (this.justDash) { this.justDash = false; return true; }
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
  consumeKeyCodes() {
    if (this.keyQueue.length === 0) return [];
    const out = this.keyQueue.slice();
    this.keyQueue.length = 0;
    return out;
  }
  clearEdges() {
    this.justAction = false;
    this.justBack = false;
    this.justUp = false;
    this.justDown = false;
    this.justLeft = false;
    this.justRight = false;
    this.justDash = false;
    this.turnTriggered = false;
    this.clickRaw = false;
    this.keyQueue.length = 0;
  }
}

// --- Organic particle effects (rain w/ wind gusts, leaves, curling steam, puddle splashes, warm motes) ---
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
      return { r, x: r.x + Math.random() * r.w, y: randY ? r.y + Math.random() * r.h : r.y - 4, vx: -18 - Math.random() * 14, vy: 112 + Math.random() * 48, len: 4 + Math.floor(Math.random() * 4), col };
    } else if (this.kind === "leaf") {
      return { r, x: r.x + Math.random() * r.w, y: randY ? r.y + Math.random() * r.h : r.y, vx: 6 + Math.random() * 8, vy: 10 + Math.random() * 8, ph: Math.random() * 6.28, col };
    } else if (this.kind === "splash") {
      return { r, x: r.x + Math.random() * r.w, y: r.y + Math.random() * r.h, life: randY ? Math.random() : 0, maxLife: 0.34 + Math.random() * 0.24, col };
    } else if (this.kind === "mote") {
      return {
        r,
        x: r.x + Math.random() * r.w,
        y: r.y + Math.random() * r.h,
        vx: (Math.random() - 0.5) * 4,
        vy: -2.2 - Math.random() * 3.0,
        ph: Math.random() * 6.28,
        life: randY ? Math.random() : 0,
        maxLife: 4.0 + Math.random() * 4.0,
        col,
      };
    } else {
      // curling steam wisp
      return {
        r,
        x: r.x + r.w * 0.5 + (Math.random() - 0.5) * r.w * 0.55,
        y: r.y + r.h - Math.random() * (randY ? r.h : 2),
        vx: (Math.random() - 0.5) * 3,
        vy: -7.5 - Math.random() * 6.5,
        ph: Math.random() * 6.28,
        life: randY ? Math.random() : 0,
        col,
      };
    }
  }
  update(dt, time) {
    const gust = this.kind === "rain" ? Math.sin(time * 0.7) * 14 : 0;
    for (let i = 0; i < this.items.length; i++) {
      const p = this.items[i];
      if (this.kind === "splash") {
        p.life += dt;
        if (p.life >= p.maxLife) this.items[i] = this._spawn(false);
        continue;
      }
      if (this.kind === "mote") {
        p.x += (p.vx + Math.sin(time * 0.9 + p.ph) * 4.5) * dt;
        p.y += (p.vy + Math.cos(time * 0.6 + p.ph) * 2.0) * dt;
        p.life += dt;
        if (p.life > p.maxLife || p.y < p.r.y - 4 || p.x < p.r.x - 4 || p.x > p.r.x + p.r.w + 4) {
          this.items[i] = this._spawn(false);
        }
        continue;
      }
      p.x += (p.vx + gust) * dt;
      p.y += p.vy * dt;
      if (this.kind === "leaf") p.x += Math.sin(time * 2.1 + p.ph) * 8 * dt;
      if (this.kind === "steam") {
        p.x += Math.sin(time * 2.6 + p.ph + p.life * 4.2) * 5.2 * dt;
        p.life += dt * 0.44;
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
      const ix = Math.floor(p.x);
      const iy = Math.floor(p.y);
      if (this.kind === "splash") {
        const k = p.life / p.maxLife;
        const span = 1 + Math.floor(k * 5);
        ctx.save();
        ctx.globalAlpha = Math.max(0, (1 - k) * 0.72);
        ctx.fillStyle = p.col;
        ctx.fillRect(ix - Math.floor(span / 2), iy, span, 1);
        ctx.restore();
        continue;
      }
      if (this.kind === "mote") {
        const k = p.life / p.maxLife;
        const fade = Math.sin(Math.min(1, k) * Math.PI);
        ctx.save();
        ctx.globalAlpha = fade * 0.75;
        ctx.fillStyle = p.col;
        ctx.fillRect(ix, iy, 1, 1);
        ctx.restore();
        continue;
      }
      ctx.fillStyle = p.col;
      if (ix < p.r.x || ix > p.r.x + p.r.w || iy < p.r.y || iy > p.r.y + p.r.h) continue;
      if (this.kind === "rain") {
        for (let k = 0; k < p.len; k++) ctx.fillRect(ix - Math.floor(k * 0.25), iy + k, 1, 1);
      } else if (this.kind === "leaf") {
        ctx.fillRect(ix, iy, 2, 1);
      } else {
        if (p.life < 0.92) ctx.fillRect(ix, iy, p.life > 0.38 ? 2 : 1, 1);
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
    this.fade = 1.0;
    this.fadeColor = "#0d1a1e";

    this.bg = null;
    this.fg = null;
    this.actors = [];
    this.fx = [];
    this.overlays = [];
    this.bubbles = [];
    this.hint = "";
    this.hintKey = "";
    this.hotspots = [];
    this.reflectY = null;
    this.caustics = 0;
    this.tension = 0;
    this.flicker = 0;
    this.shakeT = 0;
    this.shakeAmp = 0;
    this.hitstopT = 0;
    this.flashT = 0;
    this.flashDur = 0.16;
    this.flashCol = "#fff8dc";
    this.flashAlpha = 0;
    this.camZoom = 1.0;
    this.camX = VW / 2;
    this.camY = VH / 2;
    this.camTargetZoom = 1.0;
    this.camTargetX = VW / 2;
    this.camTargetY = VH / 2;
    this.wallShadows = [];
    this.lightPool = null;
    this.lights = [];
    this._rimCache = new Map();
    this.atmosphere = null;
    this._atmoCanvas = null;
    this.thornActor = null;
    this.banner = null;
    this.keepRoomBehind = false;
    this.ghosts = [];
    this.paused = false;
    this.inMenu = false;
    this.fullscreenMode = false;
    this.onPauseRequest = null;
    this.motifs = new Set();

    this._frameResolvers = [];
    this._loop = this._loop.bind(this);
    requestAnimationFrame(this._loop);
  }

  setLights(arr) {
    this.lights = Array.isArray(arr) ? arr : [];
    this._rimCache.clear();
  }

  setAtmosphere(cfg) {
    this.atmosphere = cfg || null;
    this._atmoCanvas = cfg ? this._bakeAtmosphere(cfg) : null;
  }

  showBanner(keyOrText, dur = 2.6, isRaw = false) {
    const txt = isRaw ? keyOrText : this.t(keyOrText);
    if (!txt) return;
    this.banner = { text: txt, t: 0, dur };
  }

  _bakeAtmosphere(cfg) {
    const cv = document.createElement("canvas");
    cv.width = VW;
    cv.height = VH;
    const c = cv.getContext("2d");
    const img = c.createImageData(VW, VH);
    const d = img.data;
    const tint = cfg.tint || [12, 12, 32];
    const str = cfg.strength ?? 0.36;
    const lights = cfg.lights || [];
    for (let y = 0; y < VH; y++) {
      const ny = (y - VH * 0.48) / (VH * 0.62);
      const rowB = (y & 3) * 4;
      for (let x = 0; x < VW; x++) {
        const nx = (x - VW * 0.5) / (VW * 0.6);
        let dark = Math.min(1, Math.max(0, (nx * nx + ny * ny - 0.16) * 0.92)) * str;
        for (let i = 0; i < lights.length; i++) {
          const L = lights[i];
          const dx = (x - L.x) / L.r;
          const dy = (y - L.y) / (L.ry || L.r);
          const dist = Math.sqrt(dx * dx + dy * dy);
          if (dist < 1.0) {
            dark *= Math.min(1, dist * dist * 1.15);
          }
        }
        if (dark > 0.03) {
          const bayer = (BAYER4[rowB + (x & 3)] + 0.5) / 16.0;
          if (dark * 1.55 > bayer) {
            const idx = (y * VW + x) * 4;
            d[idx] = tint[0];
            d[idx + 1] = tint[1];
            d[idx + 2] = tint[2];
            d[idx + 3] = dark > 0.32 ? 128 : (dark > 0.18 ? 82 : 46);
          }
        }
      }
    }
    c.putImageData(img, 0, 0);
    return cv;
  }

  shake(amp = 3, dur = 0.14) {
    this.shakeAmp = Math.max(this.shakeAmp, amp);
    this.shakeT = Math.max(this.shakeT, dur);
  }

  hitstop(sec = 0.05) {
    this.hitstopT = Math.max(this.hitstopT, sec);
  }

  flash(col = "#fff8dc", alpha = 0.30, dur = 0.16) {
    this.flashCol = col;
    this.flashAlpha = alpha;
    this.flashDur = Math.max(0.02, dur);
    this.flashT = this.flashDur;
  }

  setCamera(zoom = 1.0, cx = VW / 2, cy = VH / 2) {
    const z = Math.max(1.0, Math.min(1.18, zoom));
    this.camTargetZoom = z;
    this.camTargetX = Math.max(VW / (2 * z), Math.min(VW - VW / (2 * z), cx));
    this.camTargetY = Math.max(VH / (2 * z), Math.min(VH - VH / (2 * z), cy));
  }

  addWallShadow({ actor, wallX, wallY = null, scale = 1.55, demon = 0, alpha = 0.56, flipOffset = 0 }) {
    const ws = { actor, wallX, wallY, scale, demon, targetDemon: demon, alpha, flipOffset, visible: true };
    this.wallShadows.push(ws);
    return ws;
  }

  addGhost(actor, col = "#8ef0e4", life = 0.24) {
    if (!actor || !actor.img) return;
    this.ghosts.push({
      img: actor.img,
      fw: actor.fw,
      fh: actor.fh,
      frame: actor.frame,
      x: actor.x,
      y: actor.y,
      zOff: actor.zOff || 0,
      footOff: actor.footOff,
      flip: actor.flip,
      life,
      maxLife: life,
      col,
    });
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
    this.caustics = 0;
    this.tension = 0;
    this.flicker = 0;
    this.shakeT = 0;
    this.shakeAmp = 0;
    this.hitstopT = 0;
    this.flashT = 0;
    this.camZoom = 1.0;
    this.camX = VW / 2;
    this.camY = VH / 2;
    this.camTargetZoom = 1.0;
    this.camTargetX = VW / 2;
    this.camTargetY = VH / 2;
    this.wallShadows = [];
    this.lightPool = null;
    this.lights = [];
    this._rimCache.clear();
    this.atmosphere = null;
    this._atmoCanvas = null;
    this.thornActor = null;
    this.banner = null;
    this.keepRoomBehind = false;
    this.ghosts = [];
    this.fullscreenMode = false;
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

  addActor({ id, sheet, fw, fh, x, y, flip = false, frame = 0, frames = [0, 1], fps = 1.6, z = 10, headH = null, footOff = 2, blinkFrame = null }) {
    const a = {
      id,
      img: this.assets[sheet],
      fw, fh,
      x, y,
      zOff: 0,
      vx: 0,
      flip,
      frame,
      anim: frames,
      animIdx: 0,
      animT: Math.random() * 0.45,
      timeline: null,
      tlIdx: 0,
      tlWait: 0,
      fps,
      z,
      footOff,
      headH: headH ?? (fh <= 46 ? 37 : 56),
      blinkFrame,
      blinkWait: 2.8 + Math.random() * 3.8,
      blinkT: 0,
      visible: true,
      shadow: true,
      setAnim(list, newFps = 6) {
        if (this.timeline === null && this.anim === list && this.fps === newFps) return;
        this.timeline = null;
        this.anim = list;
        this.animIdx = 0;
        this.animT = 0;
        this.fps = newFps;
        this.frame = list[0];
      },
      setTimeline(steps) {
        this.timeline = steps;
        this.anim = null;
        this.tlIdx = 0;
        this.frame = steps[0][0];
        this.tlWait = steps[0][1] + (steps[0][2] ? (Math.random() * 2 - 1) * steps[0][2] : 0);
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

  async walkTo(actor, targetX, speed = 44, idleAnim = [0, 1], walkAnim = [2, 3, 4, 5, 6, 7]) {
    if (Math.abs(targetX - actor.x) < 1) return;
    actor.flip = targetX < actor.x;
    actor.timeline = null;
    actor.anim = null;
    let idx = 0;
    actor.frame = walkAnim[0];
    let distAcc = 0;
    let curV = 0;
    const stepPerFrame = walkAnim.length >= 6 ? 4.6 : 6.4;
    const contactA = 0;
    const contactB = walkAnim.length >= 6 ? 3 : Math.floor(walkAnim.length / 2);

    while (Math.abs(targetX - actor.x) > 0.8) {
      const dt = await this.nextFrame();
      const diff = targetX - actor.x;
      const dir = diff > 0 ? 1 : -1;
      const dist = Math.abs(diff);
      // Smooth ease-in acceleration & ease-out braking near destination
      const desiredV = dist < 14 ? Math.max(12, speed * (dist / 14)) : speed;
      const accel = desiredV > curV ? 260 : 340;
      if (curV < desiredV) curV = Math.min(desiredV, curV + accel * dt);
      else curV = Math.max(desiredV, curV - accel * dt);
      const move = Math.min(dist, curV * dt);
      actor.x += dir * move;
      distAcc += move;
      if (distAcc >= stepPerFrame) {
        distAcc -= stepPerFrame;
        idx = (idx + 1) % walkAnim.length;
        actor.frame = walkAnim[idx];
        if (idx === contactA || idx === contactB) sound.play("step");
      }
    }
    actor.x = targetX;
    actor.vx = 0;
    actor.setAnim(idleAnim, 1.5);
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
      pauseT: 0,
      slideT: 0,
      alpha: 0,
      auto: opt.auto ?? -1,
      waitTimer: 0,
      foreign: !!opt.foreign,
      plaque: !!opt.plaque,
      whisper: !!opt.whisper,
      thought: !!opt.thought,
      pitchMul: opt.pitchMul ?? (actor && actor.fh <= 46 ? 1.18 : 1.0),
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

  _drawCaustics(ctx, strength, time) {
    if (strength <= 0.01) return;
    const x0 = 152, y0 = 204, x1 = 328, y1 = 231;
    const t = time * 1.15;
    const mr = Math.round(210 + (116 - 210) * strength);
    const mg = Math.round(248 + (242 - 248) * strength);
    const mb = Math.round(230 + (226 - 230) * strength);
    ctx.fillStyle = `rgba(${mr},${mg},${mb},${Math.min(0.82, 0.42 + strength * 0.36)})`;
    const halfSpread = 40 + strength * 68;
    for (let y = y0; y < y1; y++) {
      const cx = 238 + (y - 204) * 0.4;
      const left = Math.max(x0, Math.floor(cx - halfSpread));
      const right = Math.min(x1, Math.ceil(cx + halfSpread));
      const row = (y & 3) * 4;
      for (let x = left; x < right; x++) {
        const c = Math.sin(x * 0.30 + t + 1.6 * Math.sin(y * 0.55 - t * 0.7))
                + Math.sin(y * 0.45 - t * 0.8 + 1.3 * Math.sin(x * 0.22 + t * 0.5));
        const line = 1 - Math.min(1, Math.abs(c) / 0.44);
        if (line > 0.38) {
          const dx = (x - 274) / (76 + strength * 40);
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
    const renderFrame = a.blinkT > 0 && a.blinkFrame !== null ? a.blinkFrame : a.frame;
    const sx = renderFrame * a.fw;
    const zOff = a.zOff || 0;
    const drawX = Math.floor(a.x - a.fw / 2);
    const drawY = Math.floor(a.y - (a.fh - a.footOff) - zOff);
    ctx.save();
    ctx.globalAlpha = alpha;
    if (flipY) {
      ctx.translate(drawX + (a.flip ? a.fw : 0), Math.floor(a.y * 2 - drawY));
      ctx.scale(a.flip ? -1 : 1, -1);
      for (let band = 0; band < a.fh; band += 2) {
        const wave = Math.round(Math.sin(this.time * 2.5 + band * 0.45) * 1.1);
        ctx.drawImage(a.img, sx, band, a.fw, 2, wave, band, a.fw, 2);
      }
    } else {
      if (a.shadow) {
        const sScale = Math.max(0.55, 1 - zOff / 36);
        const sw = Math.round((a.fh <= 46 ? 14 : 18) * sScale);
        ctx.fillStyle = "rgba(12,16,22,0.24)";
        ctx.fillRect(Math.floor(a.x - sw / 2) - 1, Math.floor(a.y - 1), sw + 2, 3);
        ctx.fillStyle = "rgba(10,14,20,0.38)";
        ctx.fillRect(Math.floor(a.x - sw / 2) + 2, Math.floor(a.y - 1), Math.max(2, sw - 4), 2);
      }
      if (a.flip) {
        ctx.translate(drawX + a.fw, drawY);
        ctx.scale(-1, 1);
        ctx.drawImage(a.img, sx, 0, a.fw, a.fh, 0, 0, a.fw, a.fh);
      } else {
        ctx.drawImage(a.img, sx, 0, a.fw, a.fh, drawX, drawY, a.fw, a.fh);
      }
      ctx.restore();
      if (this.lights.length > 0) {
        this._drawActorRim(ctx, a, renderFrame, drawX, drawY);
      }
      if (this.thornActor === a && a.visible) {
        const pulse = 0.55 + 0.45 * Math.sin(this.time * 2.8);
        const tx = Math.floor(a.x + (a.flip ? -2 : 2));
        const ty = Math.floor(a.y - 36 - zOff);
        ctx.save();
        ctx.globalAlpha = pulse;
        ctx.fillStyle = "#ffffff";
        ctx.fillRect(tx, ty, 1, 1);
        if (pulse > 0.72) {
          ctx.globalAlpha = pulse * 0.55;
          ctx.fillRect(tx - 1, ty, 1, 1);
          ctx.fillRect(tx + 1, ty, 1, 1);
          ctx.fillRect(tx, ty - 1, 1, 1);
          ctx.fillRect(tx, ty + 1, 1, 1);
        }
        ctx.restore();
      }
      return;
    }
    ctx.restore();
  }

  _drawActorRim(ctx, a, frame, drawX, drawY) {
    let bestIdx = -1;
    let bestAtt = 0;
    let bestDx = 0;
    let bestDy = 0;
    let bestBack = false;
    const ay = a.y - a.fh * 0.45;
    for (let i = 0; i < this.lights.length; i++) {
      const L = this.lights[i];
      const dx = L.x - a.x;
      const dy = L.y - ay;
      const dist = Math.sqrt(dx * dx + dy * dy);
      if (dist >= L.r) continue;
      const att = (1 - dist / L.r) * (L.str ?? 0.75);
      if (att > bestAtt) {
        bestAtt = att;
        bestIdx = i;
        bestDx = dx;
        bestDy = dy;
        bestBack = !!L.back;
      }
    }
    if (bestIdx < 0 || bestAtt < 0.08) return;
    const L = this.lights[bestIdx];
    const angBin = (Math.round(Math.atan2(bestDy, bestDx) / (Math.PI / 4)) + 8) & 7;
    const strBin = Math.max(1, Math.min(4, Math.round(bestAtt * 4)));
    const key = `${a.id}|${frame}|${a.flip ? 1 : 0}|${bestIdx}|${angBin}|${strBin}`;
    let rimCv = this._rimCache.get(key);
    if (!rimCv) {
      if (this._rimCache.size >= 180) {
        const firstKey = this._rimCache.keys().next().value;
        this._rimCache.delete(firstKey);
      }
      const fw = Math.min(64, a.fw);
      const fh = Math.min(96, a.fh);
      if (!this._rimScratch) {
        this._rimScratch = document.createElement("canvas");
        this._rimScratch.width = 64;
        this._rimScratch.height = 96;
        this._rimSCtx = this._rimScratch.getContext("2d", { willReadFrequently: true });
      }
      const sc = this._rimSCtx;
      sc.clearRect(0, 0, 64, 96);
      sc.save();
      if (a.flip) {
        sc.translate(fw, 0);
        sc.scale(-1, 1);
      }
      sc.drawImage(a.img, frame * a.fw, 0, a.fw, a.fh, 0, 0, fw, fh);
      sc.restore();
      const src = sc.getImageData(0, 0, fw, fh);
      const sd = src.data;

      rimCv = document.createElement("canvas");
      rimCv.width = fw;
      rimCv.height = fh;
      const rc = rimCv.getContext("2d");
      const out = rc.createImageData(fw, fh);
      const od = out.data;
      const ang = angBin * (Math.PI / 4);
      const ox = Math.round(Math.cos(ang));
      const oy = Math.round(Math.sin(ang));
      const col = L.col || [255, 212, 138];
      const alpha = Math.round(Math.min(220, (0.34 + (strBin / 4) * 0.50) * 255));

      for (let y = 0; y < fh; y++) {
        for (let x = 0; x < fw; x++) {
          const i = (y * fw + x) * 4;
          if (sd[i + 3] < 128) continue;
          let edge = false;
          const nx = x + ox;
          const ny = y + oy;
          if (nx < 0 || nx >= fw || ny < 0 || ny >= fh || sd[(ny * fw + nx) * 4 + 3] < 128) {
            edge = true;
          } else if (bestBack) {
            if (x === 0 || x === fw - 1 || y === 0 || sd[(y * fw + x - 1) * 4 + 3] < 128 || sd[(y * fw + x + 1) * 4 + 3] < 128 || sd[((y - 1) * fw + x) * 4 + 3] < 128) {
              edge = true;
            }
          }
          if (edge) {
            od[i] = Math.round(sd[i] * 0.35 + col[0] * 0.65);
            od[i + 1] = Math.round(sd[i + 1] * 0.35 + col[1] * 0.65);
            od[i + 2] = Math.round(sd[i + 2] * 0.35 + col[2] * 0.65);
            od[i + 3] = bestBack ? alpha : Math.round(alpha * 0.85);
          }
        }
      }
      rc.putImageData(out, 0, 0);
      this._rimCache.set(key, rimCv);
    }
    ctx.drawImage(rimCv, drawX, drawY);
  }

  _drawWallShadows(ctx) {
    if (this.wallShadows.length === 0) return;
    if (!this._silCanvas) {
      this._silCanvas = document.createElement("canvas");
      this._silCanvas.width = 48;
      this._silCanvas.height = 80;
      this._silCtx = this._silCanvas.getContext("2d", { willReadFrequently: true });
      this._silCtx.imageSmoothingEnabled = false;
    }
    const sc = this._silCtx;
    for (const ws of this.wallShadows) {
      if (!ws.visible || !ws.actor || !ws.actor.visible || !ws.actor.img) continue;
      const a = ws.actor;
      const frame = a.blinkT > 0 && a.blinkFrame !== null ? a.blinkFrame : a.frame;
      sc.clearRect(0, 0, 48, 80);
      sc.globalCompositeOperation = "source-over";
      sc.drawImage(a.img, frame * a.fw, 0, a.fw, a.fh, 6, 12, a.fw, a.fh);
      sc.globalCompositeOperation = "source-in";
      sc.fillStyle = "#0c0c20";
      sc.fillRect(0, 0, 48, 80);
      sc.globalCompositeOperation = "source-over";

      // 4x4 Bayer vertical fade mask on shadow silhouette (falarnyek parity)
      const imgData = sc.getImageData(0, 0, 48, 80);
      const dd = imgData.data;
      for (let sy = 0; sy < 80; sy++) {
        const keep = 0.42 + (sy / 80) * 0.58;
        const rb = (sy & 3) * 4;
        for (let sx = 0; sx < 48; sx++) {
          const idx = (sy * 48 + sx) * 4;
          if (dd[idx + 3] > 0 && keep < (BAYER4[rb + (sx & 3)] + 0.5) / 16.0) {
            dd[idx + 3] = 0;
          }
        }
      }
      sc.putImageData(imgData, 0, 0);

      const grow = ws.scale * (1 + ws.demon * 0.42);
      const dw = Math.round(48 * grow);
      const dh = Math.round(80 * grow);
      const baseX = ws.wallX !== null && ws.wallX !== undefined ? ws.wallX : a.x;
      const baseY = ws.wallY !== null && ws.wallY !== undefined ? ws.wallY : a.y;
      const dx = Math.floor(baseX - dw / 2 + (a.flip ? -ws.flipOffset : ws.flipOffset));
      const dy = Math.floor(baseY - (a.fh - a.footOff + 12) * grow);

      ctx.save();
      ctx.globalAlpha = Math.min(0.84, ws.alpha + ws.demon * 0.24);
      if (a.flip) {
        ctx.translate(dx + dw, dy);
        ctx.scale(-1, 1);
        ctx.drawImage(this._silCanvas, 0, 0, 48, 80, 0, 0, dw, dh);
      } else {
        ctx.drawImage(this._silCanvas, 0, 0, 48, 80, dx, dy, dw, dh);
      }
      ctx.restore();

      // Curved indigo demon horns + elongated shadow claws
      if (ws.demon > 0.02) {
        const pulse = 1 + Math.sin(this.time * 4.2) * 0.06;
        const demonAmt = Math.min(1, ws.demon) * pulse;
        const crownX = Math.floor(baseX + (a.flip ? -ws.flipOffset : ws.flipOffset));
        const crownY = Math.floor(dy + 22 * grow);
        ctx.save();
        ctx.globalAlpha = Math.min(0.86, 0.35 + ws.demon * 0.52);
        ctx.fillStyle = "#0c0c20";
        for (const side of [-1, 1]) {
          for (let i = 0; i <= 14; i++) {
            const u = i / 14;
            if (u > demonAmt) break;
            const x0 = side * 4 * grow, y0 = 2 * grow;
            const x1 = side * 15 * grow, y1 = -4 * grow;
            const x2 = side * 8 * grow, y2 = -20 * grow;
            const qx = (1 - u) * (1 - u) * x0 + 2 * (1 - u) * u * x1 + u * u * x2;
            const qy = (1 - u) * (1 - u) * y0 + 2 * (1 - u) * u * y1 + u * u * y2;
            const rad = Math.max(1, Math.round((1 - u * 0.72) * 2.6 * grow * 0.65));
            ctx.fillRect(Math.floor(crownX + qx - rad * 0.5), Math.floor(crownY + qy - rad * 0.5), rad, rad);
          }
        }
        const dir = a.flip ? -1 : 1;
        const handX = crownX + dir * Math.round(12 * grow);
        const handY = crownY + Math.round(20 * grow);
        for (let f = 0; f < 3; f++) {
          const ang = (f - 1) * 0.28 + 0.1;
          const len = (10 + f * 3) * grow * demonAmt;
          for (let s = 0; s < len; s += 2) {
            const fx = Math.floor(handX + dir * Math.cos(ang) * s);
            const fy = Math.floor(handY + Math.sin(ang) * s);
            if (((fx + fy) & 1) === 0 || s < len * 0.65) ctx.fillRect(fx, fy, 2, 2);
          }
        }
        ctx.restore();
      }
    }
  }

  _drawGhosts(ctx) {
    for (let i = this.ghosts.length - 1; i >= 0; i--) {
      const g = this.ghosts[i];
      if (!g.img) continue;
      const alpha = Math.max(0, (g.life / g.maxLife) * 0.42);
      const drawX = Math.floor(g.x - g.fw / 2);
      const drawY = Math.floor(g.y - (g.fh - g.footOff) - g.zOff);
      ctx.save();
      ctx.globalAlpha = alpha;
      if (g.flip) {
        ctx.translate(drawX + g.fw, drawY);
        ctx.scale(-1, 1);
        ctx.drawImage(g.img, g.frame * g.fw, 0, g.fw, g.fh, 0, 0, g.fw, g.fh);
      } else {
        ctx.drawImage(g.img, g.frame * g.fw, 0, g.fw, g.fh, drawX, drawY, g.fw, g.fh);
      }
      ctx.restore();
    }
  }

  _drawStarGlint(ctx, x, y, active, time) {
    const px = Math.floor(x);
    const py = Math.floor(y);
    const len = active
      ? (Math.sin(time * 6.5) > 0 ? 6 : 5)
      : (Math.sin(time * 2.2 + px * 0.17) > 0.62 ? 3 : 2);
    const a = active ? 1.0 : 0.68;
    ctx.save();
    // Subtle dark backing shadow so glint pops over bright windows/paper too
    ctx.fillStyle = `rgba(10,13,28,${(0.55 * a).toFixed(2)})`;
    ctx.fillRect(px - 2, py - 1, 5, 3);
    ctx.fillRect(px - 1, py - 2, 3, 5);
    for (let i = 1; i <= len; i++) {
      const ra = a * (1 - 0.72 * ((i - 1) / len));
      ctx.fillStyle = `rgba(255,255,255,${ra.toFixed(2)})`;
      ctx.fillRect(px + i, py, 1, 1);
      ctx.fillRect(px - i, py, 1, 1);
      ctx.fillRect(px, py + i, 1, 1);
      ctx.fillRect(px, py - i, 1, 1);
    }
    if (active) {
      ctx.fillStyle = "rgba(255,255,255,0.72)";
      ctx.fillRect(px + 1, py + 1, 1, 1);
      ctx.fillRect(px - 1, py + 1, 1, 1);
      ctx.fillRect(px + 1, py - 1, 1, 1);
      ctx.fillRect(px - 1, py - 1, 1, 1);
    }
    ctx.fillStyle = `rgba(255,255,255,${a})`;
    ctx.fillRect(px, py, 1, 1);
    ctx.restore();
  }

  _drawBubbles(ctx) {
    const placed = [];
    const projX = (wx) => (wx - this.camX) * this.camZoom + VW / 2;
    const projY = (wy) => (wy - this.camY) * this.camZoom + VH / 2;
    for (const b of this.bubbles) {
      const padX = 6, padY = 5, lh = 10;
      let maxLw = 0;
      for (const l of b.lines) maxLw = Math.max(maxLw, measureText(l));
      const w = maxLw + padX * 2 + (b.draft ? 3 : 0);
      const h = b.lines.length * lh + padY * 2 - 1;
      const wax = b.anchor ? b.anchor.x : (b.actor ? b.actor.x : VW / 2);
      const way = b.anchor ? b.anchor.y : (b.actor ? b.actor.y - b.actor.headH - 7 - (b.actor.zOff || 0) : 90);
      const ax = projX(wax);
      const ay = projY(way);
      // Cubic ease-out vertical slide-in (+3px -> 0px)
      const sk = Math.min(1, b.slideT / 0.14);
      const slideOff = Math.round((1 - (1 - Math.pow(1 - sk, 3))) * 3);
      let x = Math.floor(Math.max(5, Math.min(VW - 5 - w, ax - w / 2)));
      let y = Math.floor(Math.max(5, ay - h - (b.plaque ? 0 : (b.thought ? 8 : 4)) + slideOff));

      // Anti-overlap collision resolution (up to 4 passes)
      for (let pass = 0; pass < 4; pass++) {
        const hit = placed.find(
          (p) => x < p.x + p.w + 3 && x + w + 3 > p.x && y < p.y + p.h + 4 && y + h + 4 > p.y
        );
        if (!hit) break;
        const candY = hit.y - h - 5;
        if (candY >= 4) {
          y = candY;
        } else {
          const rightX = hit.x + hit.w + 5;
          const leftX = hit.x - w - 5;
          if (rightX + w <= VW - 5) x = rightX;
          else if (leftX >= 5) x = leftX;
          else y = Math.min(VH - 32 - h, hit.y + hit.h + 5);
        }
      }
      placed.push({ x, y, w, h });
      const tailX = Math.floor(Math.max(x + 5, Math.min(x + w - 6, ax)));

      ctx.save();
      ctx.globalAlpha = b.whisper ? b.alpha * 0.78 : b.alpha;

      if (b.whisper) {
        drawPixelText(ctx, b.text, x + padX + 1, y + padY + 1, "rgba(28,24,20,0.62)");
        drawPixelText(ctx, b.text, x + padX, y + padY, "#f2e6c8");
        ctx.restore();
        continue;
      }

      const bg = b.plaque ? "#21262e" : (b.thought ? "#e4e8ee" : (b.foreign ? "#d4d0c6" : "#f2ecdc"));
      const fg = b.plaque ? "#f2e8cf" : (b.thought ? "#3a4250" : (b.foreign ? "#4e4a56" : "#24202c"));
      const rim = b.plaque ? "#737c86" : (b.thought ? "#5a6676" : "#24202c");

      ctx.fillStyle = "rgba(10,14,20,0.34)";
      ctx.fillRect(x + 1, y + 2, w, h);

      ctx.fillStyle = rim;
      ctx.fillRect(x + 1, y, w - 2, h);
      ctx.fillRect(x, y + 1, w, h - 2);
      ctx.fillStyle = bg;
      ctx.fillRect(x + 1, y + 1, w - 2, h - 2);

      if (!b.plaque && b.actor) {
        if (b.thought) {
          // Two tiny trailing thought-bubble dots
          ctx.fillStyle = rim;
          ctx.fillRect(tailX - 1, y + h + 2, 3, 3);
          ctx.fillStyle = bg;
          ctx.fillRect(tailX, y + h + 3, 1, 1);
          ctx.fillStyle = rim;
          ctx.fillRect(tailX, y + h + 6, 2, 2);
        } else {
          ctx.fillStyle = rim;
          ctx.fillRect(tailX - 2, y + h, 5, 1);
          ctx.fillRect(tailX - 1, y + h + 1, 3, 2);
          ctx.fillStyle = bg;
          ctx.fillRect(tailX - 1, y + h - 1, 3, 2);
          ctx.fillRect(tailX, y + h + 1, 1, 1);
        }
      }

      if (b.draft) {
        ctx.fillStyle = "#c9a65a";
        ctx.fillRect(x + w - 4, y + 2, 2, 2);
      }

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
    if (!this.paused) {
      this.time += dt;
      if (this.shakeT > 0) this.shakeT = Math.max(0, this.shakeT - dt);
      if (this.flashT > 0) this.flashT = Math.max(0, this.flashT - dt);
      if (this.hitstopT > 0) this.hitstopT = Math.max(0, this.hitstopT - dt);
      // Smooth camera easing
      const ck = 1 - Math.exp(-5.5 * dt);
      this.camZoom += (this.camTargetZoom - this.camZoom) * ck;
      this.camX += (this.camTargetX - this.camX) * ck;
      this.camY += (this.camTargetY - this.camY) * ck;
      for (const ws of this.wallShadows) {
        ws.demon += (ws.targetDemon - ws.demon) * Math.min(1, dt * 2.8);
      }
      if (this.banner) {
        this.banner.t += dt;
        if (this.banner.t >= this.banner.dur) this.banner = null;
      }
      for (let i = this.ghosts.length - 1; i >= 0; i--) {
        this.ghosts[i].life -= dt;
        if (this.ghosts[i].life <= 0) this.ghosts.splice(i, 1);
      }
    }

    if (!this.paused && this.hitstopT <= 0) {
      for (const a of this.actors) {
        if (a.timeline && a.timeline.length > 0) {
          a.tlWait -= dt;
          if (a.tlWait <= 0) {
            a.tlIdx = (a.tlIdx + 1) % a.timeline.length;
            const st = a.timeline[a.tlIdx];
            a.frame = st[0];
            a.tlWait = Math.max(0.06, st[1] + (st[2] ? (Math.random() * 2 - 1) * st[2] : 0));
          }
        } else if (a.anim && a.anim.length > 1) {
          a.animT += dt;
          if (a.animT >= 1 / a.fps) {
            a.animT = 0;
            a.animIdx = (a.animIdx + 1) % a.anim.length;
            a.frame = a.anim[a.animIdx];
          }
        }
        // Independent organic quiet eye-blinks while resting on idle frames 0 or 1
        if (a.blinkFrame !== null) {
          if (a.blinkT > 0) {
            a.blinkT = Math.max(0, a.blinkT - dt);
          } else if (a.frame === 0 || a.frame === 1) {
            a.blinkWait -= dt;
            if (a.blinkWait <= 0) {
              a.blinkT = 0.11;
              a.blinkWait = 3.2 + Math.random() * 3.6;
            }
          }
        }
      }
      for (const f of this.fx) f.update(dt, this.time);

      const spd = this.textSpeed();
      const tempoScale = 28 / spd;
      for (let i = this.bubbles.length - 1; i >= 0; i--) {
        const b = this.bubbles[i];
        b.alpha = Math.min(1, b.alpha + dt * 8);
        b.slideT += dt;
        if (b.shown < b.total) {
          if (b.pauseT > 0) {
            b.pauseT -= dt;
          } else {
            const prevIdx = Math.floor(b.shown);
            b.shown = Math.min(b.total, b.shown + dt * spd);
            const curIdx = Math.floor(b.shown);
            if (curIdx > prevIdx) {
              const ch = b.text[curIdx - 1];
              if (ch === ",") b.pauseT = 0.10 * tempoScale;
              else if (ch === "." || ch === "!" || ch === "?") b.pauseT = 0.19 * tempoScale;
              else if (ch === "…" || ch === "—") b.pauseT = 0.16 * tempoScale;
              if (curIdx - b.lastSfx >= 3 && !b.whisper && ch !== " ") {
                b.lastSfx = curIdx;
                sound.play("letter", { pitchMul: b.pitchMul });
              }
            }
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

    if (!this.inMenu && !this.fullscreenMode && this.onPauseRequest && this.input.consumeBack()) {
      this.onPauseRequest();
    }

    const ctx = this.ctx;
    ctx.fillStyle = "#0c0c1e";
    ctx.fillRect(0, 0, VW, VH);

    const sx = this.shakeT > 0 ? Math.round((Math.random() * 2 - 1) * this.shakeAmp * Math.min(1, this.shakeT * 10)) : 0;
    const sy = this.shakeT > 0 ? Math.round((Math.random() * 2 - 1) * this.shakeAmp * Math.min(1, this.shakeT * 10)) : 0;

    const renderWorld = () => {
      ctx.save();
      ctx.translate(Math.round(VW / 2 + sx), Math.round(VH / 2 + sy));
      ctx.scale(this.camZoom, this.camZoom);
      ctx.translate(-Math.round(this.camX), -Math.round(this.camY));

      if (this.bg && this.assets[this.bg]) {
        ctx.drawImage(this.assets[this.bg], 0, 0, VW, VH);
      }
      if (this.caustics > 0) this._drawCaustics(ctx, this.caustics, this.time);
      this._drawWallShadows(ctx);
      for (const fn of this.overlays) fn(ctx, this.time, "back");

      const sorted = [...this.actors].sort((a, b) => a.z - b.z || a.y - b.y);
      if (this.reflectY !== null) {
        for (const a of sorted) {
          if (a.z < 30) this._drawActor(ctx, a, 0.24, true);
        }
      }
      this._drawGhosts(ctx);
      for (const a of sorted) if (a.z < 20) this._drawActor(ctx, a);
      if (this.fg && this.assets[this.fg]) {
        ctx.drawImage(this.assets[this.fg], 0, 0, VW, VH);
      }
      for (const a of sorted) if (a.z >= 20) this._drawActor(ctx, a);
      for (const f of this.fx) f.draw(ctx);

      if (!this.fullscreenMode) {
        for (const h of this.hotspots) {
          if (!h.done) {
            this._drawStarGlint(ctx, h.x, h.iy, !!h.active, this.time);
          }
        }
      }
      ctx.restore();

      if (this._atmoCanvas) {
        ctx.drawImage(this._atmoCanvas, 0, 0);
      }
      if (this.atmosphere && this.atmosphere.mist > 0.01) {
        const mc = this.atmosphere.mistCol || [34, 30, 62];
        const my0 = this.atmosphere.mistY || 202;
        ctx.save();
        ctx.fillStyle = `rgba(${mc[0]},${mc[1]},${mc[2]},${Math.min(0.45, this.atmosphere.mist).toFixed(2)})`;
        for (let my = my0; my < VH; my += 4) {
          const shift = Math.floor(Math.sin(this.time * 0.42 + my * 0.25) * 18);
          for (let mx = -16; mx < VW + 16; mx += 12) {
            if ((((mx + shift) >> 2) + (my >> 2)) & 1) continue;
            ctx.fillRect(mx + shift, my, 8, 2);
          }
        }
        ctx.restore();
      }
    };

    if (this.fullscreenMode) {
      if (this.keepRoomBehind) {
        renderWorld();
        ctx.save();
        ctx.fillStyle = "rgba(10,12,26,0.52)";
        ctx.fillRect(0, 0, VW, VH);
        ctx.restore();
      }
      ctx.save();
      if (sx !== 0 || sy !== 0) ctx.translate(sx, sy);
      for (const fn of this.overlays) fn(ctx, this.time, "fullscreen");
      ctx.restore();
    } else {
      renderWorld();

      if (this.lightPool && !this._atmoCanvas) {
        const lp = this.lightPool;
        const gr = ctx.createRadialGradient(lp.x, lp.y, Math.min(lp.rx, lp.ry) * 0.35, lp.x, lp.y, Math.max(lp.rx, lp.ry));
        gr.addColorStop(0, "rgba(0,0,0,0)");
        gr.addColorStop(1, `rgba(11,14,30,${lp.darkness ?? 0.34})`);
        ctx.save();
        ctx.fillStyle = gr;
        ctx.fillRect(0, 0, VW, VH);
        ctx.restore();
      }

      if (this.flicker > 0.01) {
        ctx.save();
        ctx.fillStyle = `rgba(10,16,24,${Math.min(0.9, this.flicker * 0.42).toFixed(3)})`;
        ctx.fillRect(0, 0, VW, VH);
        ctx.restore();
      }
      if (this.tension > 0.01) {
        const pulse = this.tension * (1 + 0.06 * Math.sin(this.time * 2.4));
        const bands = [
          [10, 0.24],
          [22, 0.15],
          [38, 0.09],
          [56, 0.05],
        ];
        ctx.save();
        for (const [b, baseA] of bands) {
          ctx.fillStyle = `rgba(12,18,28,${Math.min(0.58, baseA * pulse).toFixed(3)})`;
          ctx.fillRect(0, 0, VW, b);
          ctx.fillRect(0, VH - b, VW, b);
          ctx.fillRect(0, b, b, VH - b * 2);
          ctx.fillRect(VW - b, b, b, VH - b * 2);
        }
        ctx.restore();
      }

      this._drawBubbles(ctx);
      ctx.save();
      if (sx !== 0 || sy !== 0) ctx.translate(sx, sy);
      for (const fn of this.overlays) fn(ctx, this.time, "front");
      ctx.restore();

      if (this.banner) {
        const { text, t, dur } = this.banner;
        const alpha = t < 0.28 ? t / 0.28 : (t > dur - 0.55 ? Math.max(0, (dur - t) / 0.55) : 1);
        const bw = measureText(text) + 14;
        const slideX = t < 0.28 ? Math.round((1 - t / 0.28) * -8) : 0;
        ctx.save();
        ctx.globalAlpha = alpha;
        ctx.fillStyle = "rgba(12,12,28,0.86)";
        ctx.fillRect(10 + slideX, 8, bw, 14);
        ctx.fillStyle = "#e4a448";
        ctx.fillRect(10 + slideX, 8, 2, 14);
        drawPixelText(ctx, text, 16 + slideX, 12, "#f4ecd8");
        ctx.restore();
      }
    }

    if (this.hint) {
      const tw = measureText(this.hint);
      const hx = Math.floor(VW / 2 - tw / 2);
      ctx.save();
      ctx.fillStyle = "rgba(12,12,28,0.74)";
      ctx.fillRect(hx - 6, VH - 16, tw + 12, 12);
      drawPixelText(ctx, this.hint, hx, VH - 13, "#e4dcc6");
      ctx.restore();
    }

    if (this.flashT > 0.005) {
      ctx.save();
      ctx.globalAlpha = Math.max(0, Math.min(1, (this.flashT / Math.max(0.01, this.flashDur)) * this.flashAlpha));
      ctx.fillStyle = this.flashCol;
      ctx.fillRect(0, 0, VW, VH);
      ctx.restore();
    }

    if (this.fade > 0.005) {
      ctx.save();
      ctx.globalAlpha = Math.min(1, this.fade);
      ctx.fillStyle = this.fadeColor;
      ctx.fillRect(0, 0, VW, VH);
      ctx.restore();
    }

    this.dctx.imageSmoothingEnabled = false;
    this.dctx.drawImage(this.buf, 0, 0, this.display.width, this.display.height);

    if (!this.paused) {
      const list = this._frameResolvers;
      this._frameResolvers = [];
      for (const r of list) r(dt);
    }

    requestAnimationFrame(this._loop);
  }
}
