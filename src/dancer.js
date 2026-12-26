// Sea Garden v10 — Articulated pixel-skeleton dancer renderer (320x180 scale)
// Used in Dance Class (ora_terem) & The Solo (tabor_terem).
// Includes Virág's exact Bluem hair-color timeline from age 10 -> 26 (2026-12-26).

export function bluemHairTimeline(ageYears) {
  if (ageYears < 16) return ["#8c7650", "#b89c6a", "#d8c492"];      // blonde / light-brown
  if (ageYears < 18) return ["#7e442c", "#b4603a", "#dc8858"];      // reddish tint balm
  if (ageYears < 19) return ["#8a7450", "#b8a072", "#d8c696"];      // back to blonde
  if (ageYears < 20) return ["#6e1a22", "#b82c34", "#e04c4e"];      // flag red
  if (ageYears < 22) return ["#4a2824", "#703e34", "#945a48"];      // brownish-red / brown
  if (ageYears < 26) return ["#8c7650", "#bca474", "#dfd0a0"];      // blonde
  return ["#5c2a24", "#8a3e32", "#b25e48"];                         // 26: brown-red
}

export const TANCOSNO = {
  torzs: 16, nyak: 3.5, fej: 3.5, comb: 15, lab: 14, lf: 5, kar: 10, alk: 9,
  wt: 5.5, wc: 4.5, wl: 3.0, wk: 2.5,
  skin: ["#9e6a50", "#dfa886", "#f2c4a6"],
  suit: ["#1e1624", "#3e2c42", "#5c4460"],
  tights: ["#a4728c", "#d694a4", "#f0bcc4"],
  hair: ["#2e2420", "#46362c", "#5e4a3c"],
  bun: true, skirt: false,
};

export const ANYU_DANCER = {
  torzs: 16, nyak: 3.5, fej: 3.6, comb: 15, lab: 14, lf: 5, kar: 10, alk: 9,
  wt: 6.2, wc: 5.0, wl: 3.4, wk: 2.7,
  skin: ["#a26e52", "#dfa884", "#f0c2a4"],
  suit: ["#364a62", "#526c88", "#7490ad"],
  tights: ["#282e40", "#3a4258", "#505a74"],
  hair: ["#947c4a", "#c6aa6e", "#e2cb92"],
  bun: false, skirt: false,
};

export function makeGirl(idx) {
  const tops = [
    ["#2c5c36", "#427c48", "#64a064"],
    ["#9c5024", "#d47c38", "#f0aa5e"],
    ["#244060", "#365c84", "#5680a8"],
    ["#74264e", "#a4386c", "#c85e92"],
    ["#5e3444", "#8a5264", "#b07484"],
    ["#8c2434", "#c23848", "#dc5c66"],
  ];
  const hairs = [
    ["#2a221c", "#44362c", "#5c4c3c"],
    ["#6e4c2e", "#a67844", "#cfa068"],
    ["#8a7852", "#b8a272", "#d8c698"],
    ["#1e1620", "#302230", "#463446"],
    ["#643424", "#984e34", "#bc6e4c"],
    ["#8c7650", "#b8a072", "#d8c492"],
  ];
  return {
    torzs: idx === 5 ? 11.5 : 14, nyak: 2.8, fej: 3.2, comb: idx === 5 ? 10 : 12.5, lab: idx === 5 ? 9.5 : 12,
    lf: 4.2, kar: idx === 5 ? 7.5 : 8.8, alk: idx === 5 ? 6.5 : 8.0,
    wt: 5.2, wc: 4.0, wl: 2.8, wk: 2.2,
    skin: ["#a26e52", "#dfa884", "#f0c2a4"],
    suit: tops[idx % tops.length],
    tights: ["#32384c", "#48526a", "#606c86"],
    hair: hairs[idx % hairs.length],
    bun: idx % 2 === 0,
    skirt: idx === 5,
  };
}

export function bluemDancer(ageYears = 10) {
  const k = Math.max(0, Math.min(1, (ageYears - 10) / 16));
  return {
    torzs: 11.5 + k * 4.5, nyak: 2.6 + k * 1.0, fej: 3.3 + k * 0.4,
    comb: 9.5 + k * 5.2, lab: 9.0 + k * 5.0, lf: 4.0 + k * 1.2,
    kar: 7.0 + k * 3.0, alk: 6.4 + k * 2.6,
    wt: 5.0 + k * 0.8, wc: 3.8 + k * 0.9, wl: 2.6 + k * 0.6, wk: 2.1 + k * 0.4,
    skin: ["#a26e52", "#dfa884", "#f0c2a4"],
    suit: ageYears < 14 ? ["#7c2434", "#b63c48", "#d86068"] : ["#2e3c4e", "#465c72", "#68829a"],
    tights: ["#343a4e", "#4a546e", "#64708c"],
    hair: bluemHairTimeline(ageYears),
    bun: false,
    skirt: ageYears < 14,
  };
}

function seg(ctx, x0, y0, x1, y1, w, col, colHi = null) {
  const n = Math.max(1, Math.ceil(Math.hypot(x1 - x0, y1 - y0) * 1.4));
  const r = w / 2;
  const wi = Math.max(1, Math.round(w));
  ctx.fillStyle = col;
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    ctx.fillRect(Math.round(x0 + (x1 - x0) * t - r), Math.round(y0 + (y1 - y0) * t - r), wi, wi);
  }
  if (colHi && wi >= 3) {
    ctx.fillStyle = colHi;
    for (let i = 0; i <= n; i++) {
      const t = i / n;
      ctx.fillRect(Math.round(x0 + (x1 - x0) * t - r), Math.round(y0 + (y1 - y0) * t - r), 1, 1);
    }
  }
}

// Pose angles in degrees: renders natively in 480x270 physical pixels (1.5x over logical coords)
export function drawDancer(ctx, x, footY, def, pose = {}, opt = {}) {
  const S = 1.5;
  const shadowCol = opt.shadow || null;
  const alpha = opt.alpha ?? 1.0;
  const scale = (opt.scale ?? 1.0) * S;
  const flip = !!opt.flip;
  const tilt = ((pose.tilt || 0) * Math.PI) / 180;
  const a1 = ((pose.a1 ?? 16) * Math.PI) / 180;
  const a2 = ((pose.a2 ?? -14) * Math.PI) / 180;
  const b1 = ((pose.b1 ?? a1 * 57 + 12) * Math.PI) / 180;
  const b2 = ((pose.b2 ?? a2 * 57 - 12) * Math.PI) / 180;
  const l1 = ((pose.l1 ?? 6) * Math.PI) / 180;
  const l2 = ((pose.l2 ?? -6) * Math.PI) / 180;
  const sit = pose.sit || 0;
  const lift = pose.lift || 0;

  const m = ctx.getTransform();
  const px = Math.round(m.a * x + m.e);
  const py = Math.round(m.d * (footY - lift) + m.f);

  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.globalAlpha = alpha;
  ctx.translate(px, py);
  ctx.scale((flip ? -1 : 1) * scale, scale);

  const hipY = -(def.comb + def.lab) * (1 - sit * 0.48);
  const shX = Math.sin(tilt) * def.torzs;
  const shY = hipY - Math.cos(tilt) * def.torzs;
  const headX = shX + Math.sin(tilt * 0.5) * (def.nyak + def.fej);
  const headY = shY - Math.cos(tilt * 0.5) * (def.nyak + def.fej);

  const pick = (c) => shadowCol || c;

  // Back leg + shoe
  const kx2 = Math.sin(l2) * def.comb;
  const ky2 = hipY + Math.cos(l2) * def.comb * (1 - sit * 0.45);
  const fx2 = kx2 + Math.sin(l2 + (sit ? 0.8 : -0.1)) * def.lab * (1 - sit * 0.15);
  const fy2 = sit ? -2 : 0;
  seg(ctx, -1.5, hipY, kx2 - 1, ky2, def.wc, pick(def.tights[0]));
  seg(ctx, kx2 - 1, ky2, fx2 - 1, fy2 - 1, def.wl, pick(def.tights[0]));
  ctx.fillStyle = pick("#221c2a");
  ctx.fillRect(Math.round(fx2 - 2), Math.round(fy2 - 1.5), 4, 2);

  // Back arm
  const ex2 = shX - 2.2 + Math.sin(a2) * def.kar;
  const ey2 = shY + 1 + Math.cos(a2) * def.kar;
  const hx2 = ex2 + Math.sin(b2) * def.alk;
  const hy2 = ey2 + Math.cos(b2) * def.alk;
  seg(ctx, shX - 2.2, shY + 1, ex2, ey2, def.wk, pick(def.skin[0]));
  seg(ctx, ex2, ey2, hx2, hy2, Math.max(1.5, def.wk - 0.4), pick(def.skin[0]));

  // Front leg + shoe
  const kx1 = Math.sin(l1) * def.comb;
  const ky1 = hipY + Math.cos(l1) * def.comb * (1 - sit * 0.45);
  const fx1 = kx1 + Math.sin(l1 + (sit ? 0.7 : 0.05)) * def.lab * (1 - sit * 0.15);
  const fy1 = sit ? -2 : 0;
  seg(ctx, 1.5, hipY, kx1 + 1, ky1, def.wc, pick(def.tights[1]), shadowCol ? null : def.tights[2]);
  seg(ctx, kx1 + 1, ky1, fx1 + 1, fy1 - 1, def.wl, pick(def.tights[1]), shadowCol ? null : def.tights[2]);
  ctx.fillStyle = pick("#2b2234");
  ctx.fillRect(Math.round(fx1 - 0.5), Math.round(fy1 - 1.5), 4.5, 2);

  // Torso w/ shaded edge + skirt folds
  seg(ctx, 0, hipY, shX, shY, def.wt, pick(def.suit[1]), shadowCol ? null : def.suit[2]);
  if (def.skirt) {
    ctx.fillStyle = pick(def.suit[0]);
    ctx.fillRect(Math.round(-def.wt * 0.95), Math.round(hipY - 3), Math.round(def.wt * 1.9), 5.5);
    ctx.fillStyle = pick(def.suit[1]);
    ctx.fillRect(Math.round(-def.wt * 0.7), Math.round(hipY - 2.5), Math.round(def.wt * 1.4), 4.5);
  }

  // Head + Hair w/ crown highlight
  ctx.fillStyle = pick(def.skin[1]);
  ctx.fillRect(Math.round(headX - def.fej * 0.8), Math.round(headY - def.fej * 0.9), Math.round(def.fej * 1.6), Math.round(def.fej * 1.8));
  ctx.fillStyle = pick(def.hair[1]);
  ctx.fillRect(Math.round(headX - def.fej * 0.95), Math.round(headY - def.fej * 1.05), Math.round(def.fej * 1.9), Math.round(def.fej * 0.95));
  if (!shadowCol) {
    ctx.fillStyle = def.hair[2];
    ctx.fillRect(Math.round(headX - def.fej * 0.6), Math.round(headY - def.fej * 1.05), Math.round(def.fej * 1.1), 1.2);
  }
  if (def.bun) {
    ctx.fillStyle = pick(def.hair[0]);
    ctx.fillRect(Math.round(headX - def.fej * 1.3), Math.round(headY - def.fej * 1.15), 3.2, 3.2);
  } else {
    ctx.fillStyle = pick(def.hair[0]);
    ctx.fillRect(Math.round(headX - def.fej * 1.05), Math.round(headY - 1), 2.2, Math.round(def.torzs * 0.52));
  }

  // Front arm w/ highlight
  const ex1 = shX + 2.2 + Math.sin(a1) * def.kar;
  const ey1 = shY + 1 + Math.cos(a1) * def.kar;
  const hx1 = ex1 + Math.sin(b1) * def.alk;
  const hy1 = ey1 + Math.cos(b1) * def.alk;
  seg(ctx, shX + 2.2, shY + 1, ex1, ey1, def.wk, pick(def.skin[1]), shadowCol ? null : def.skin[2]);
  seg(ctx, ex1, ey1, hx1, hy1, Math.max(1.5, def.wk - 0.4), pick(def.skin[2]));

  ctx.restore();
}
