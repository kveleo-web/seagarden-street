// Sea Garden v10 — Bleibe Akadémia (a Sonka Ottó-mérce!)
// Konfetti, "Szintet léptél" és Bubi a kabala KIZÁRÓLAG itt él (a cég tananyagában), a játékban sehol máshol.
import { VW, VH, drawText, measureText, wrapText } from "./engine.js";
import { sound } from "./audio.js";

function drawBubi(ctx, cx, footY, t) {
  const hop = Math.round(Math.abs(Math.sin(t * 4.5)) * 3);
  const y = footY - hop;
  ctx.fillStyle = "#22283e";
  ctx.fillRect(cx - 4, y - 5, 2, 5);
  ctx.fillRect(cx + 2, y - 5, 2, 5);
  ctx.fillRect(cx - 10, y - 11, 4, 2);
  ctx.fillRect(cx + 6, y - 14 - Math.round(Math.sin(t * 8) * 2), 4, 2);
  ctx.fillStyle = "#e07c36";
  ctx.fillRect(cx - 7, y - 18, 14, 13);
  ctx.fillRect(cx - 6, y - 19, 12, 15);
  ctx.fillStyle = "#fff6e4";
  ctx.fillRect(cx - 3, y - 15, 2, 7);
  ctx.fillRect(cx - 1, y - 12, 3, 2);
  ctx.fillRect(cx - 1, y - 9, 3, 1);
  ctx.fillRect(cx + 2, y - 11, 2, 3);
}

function drawHam(ctx, cx, cy) {
  ctx.fillStyle = "#ebe4d6";
  ctx.fillRect(cx - 16, cy + 8, 32, 3);
  ctx.fillStyle = "#f4ece0";
  ctx.fillRect(cx + 8, cy + 2, 7, 3);
  ctx.fillRect(cx + 14, cy, 3, 3);
  ctx.fillRect(cx + 14, cy + 4, 3, 3);
  ctx.fillStyle = "#c84c5e";
  ctx.fillRect(cx - 10, cy - 3, 19, 11);
  ctx.fillRect(cx - 8, cy - 5, 15, 15);
  ctx.fillStyle = "#f09ea8";
  ctx.fillRect(cx - 8, cy - 1, 7, 7);
  ctx.fillStyle = "#489ea4";
  ctx.fillRect(cx - 2, cy - 7, 4, 2);
}

function drawHookMail(ctx, cx, cy, t) {
  ctx.fillStyle = "#f4ecdc";
  ctx.fillRect(cx - 13, cy + 2, 26, 16);
  ctx.fillStyle = "#d89c6a";
  ctx.fillRect(cx - 13, cy + 2, 26, 1);
  ctx.fillRect(cx - 13, cy + 17, 26, 1);
  const bob = Math.round(Math.sin(t * 3) * 3);
  ctx.fillStyle = "#88c8d8";
  ctx.fillRect(cx, cy - 16, 1, 14 + bob);
  ctx.fillRect(cx - 3, cy - 2 + bob, 4, 1);
  ctx.fillRect(cx - 3, cy - 5 + bob, 1, 3);
  drawText(ctx, "b1", cx - 4, cy + 7, "#b83642");
}

function drawToasterFire(ctx, cx, cy, t) {
  ctx.fillStyle = "#52628a";
  ctx.fillRect(cx - 11, cy + 6, 22, 8);
  ctx.fillStyle = "#24283e";
  ctx.fillRect(cx - 11, cy + 9, 22, 1);
  for (let i = 0; i < 4; i++) {
    const h = 7 + Math.round(Math.abs(Math.sin(t * 8 + i * 1.4)) * 7);
    ctx.fillStyle = i % 2 === 0 ? "#e0383e" : "#f09234";
    ctx.fillRect(cx - 8 + i * 4, cy + 6 - h, 4, h);
    ctx.fillStyle = "#ffdf78";
    ctx.fillRect(cx - 7 + i * 4, cy + 6 - Math.floor(h * 0.55), 2, Math.floor(h * 0.55));
  }
}

export async function runBleibeModule(engine, modIdx) {
  const ox = 40, oy = 24, ow = 240, oh = 132;
  let stage = modIdx === 1 ? "phish" : "quiz"; // mod 1 starts w/ test email trap!
  let sel = 0;
  let wrong = new Set();
  let msg = "";
  let msgT = 0;
  let done = false;
  let conf = [];

  const optRects = [0, 1, 2].map((i) => ({ x: ox + 88, y: oy + 54 + i * 18, w: 142, h: 15 }));
  const phishBtns = [{ x: ox + 50, y: oy + 82, w: 66, h: 16 }, { x: ox + 124, y: oy + 82, w: 66, h: 16 }];
  const okBtn = { x: ox + 70, y: oy + 104, w: 100, h: 16 };
  const inR = (pt, r) => pt.x >= r.x && pt.x <= r.x + r.w && pt.y >= r.y && pt.y <= r.y + r.h;

  const overlay = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    ctx.fillStyle = "rgba(14,12,24,0.52)";
    ctx.fillRect(0, 0, VW, VH);
    // Corporate training window (orange header, bright cream card)
    ctx.fillStyle = "#f4efe4";
    ctx.fillRect(ox, oy, ow, oh);
    ctx.fillStyle = "#e07c36";
    ctx.fillRect(ox, oy, ow, 16);
    ctx.fillStyle = "#fff6e4";
    ctx.fillRect(ox + 4, oy + 3, 10, 10);
    drawText(ctx, "b", ox + 7, oy + 5, "#e07c36");
    drawText(ctx, engine.t("bk_hdr"), ox + 18, oy + 5, "#fff6e4");
    drawText(ctx, `${modIdx + 1}/3`, ox + ow - 18, oy + 5, "#ffe4c0");

    if (stage === "phish") {
      ctx.fillStyle = "#ffffff";
      ctx.fillRect(ox + 16, oy + 26, ow - 32, 46);
      ctx.fillStyle = "#d0c8bc";
      ctx.fillRect(ox + 16, oy + 38, ow - 32, 1);
      drawText(ctx, engine.t("bk_p_from"), ox + 22, oy + 29, "#a63038");
      drawText(ctx, engine.t("bk_p_subj"), ox + 22, oy + 44, "#22283e");
      drawText(ctx, "we beliBE in you", ox + 22, oy + 58, "#b0a698");
      for (let i = 0; i < 2; i++) {
        const b = phishBtns[i];
        ctx.fillStyle = i === sel ? "#e07c36" : "#dfd8cc";
        ctx.fillRect(b.x, b.y, b.w, b.h);
        const lbl = engine.t(i === 0 ? "bk_p_b1" : "bk_p_b2");
        drawText(ctx, lbl, b.x + Math.floor(b.w / 2 - measureText(lbl) / 2), b.y + 5, i === sel ? "#fff8ec" : "#22283e");
      }
      return;
    }

    if (stage === "cert") {
      ctx.fillStyle = "#ffffff";
      ctx.fillRect(ox + 16, oy + 24, ow - 32, 72);
      ctx.fillStyle = "#e07c36";
      ctx.fillRect(ox + 16, oy + 24, ow - 32, 2);
      ctx.fillRect(ox + 16, oy + 94, ow - 32, 2);
      const t1 = engine.t("bk_cert");
      const t2 = engine.t("bk_lvl");
      drawText(ctx, t1, ox + Math.floor(ow / 2 - measureText(t1) / 2), oy + 32, "#a85a1e");
      drawText(ctx, t2, ox + Math.floor(ow / 2 - measureText(t2) / 2), oy + 46, "#22283e");
      drawBubi(ctx, ox + 46, oy + 88, t);
      drawText(ctx, "we beliBE in you", ox + 98, oy + 68, "#e08a2a");
      ctx.fillStyle = "#e07c36";
      ctx.fillRect(okBtn.x, okBtn.y, okBtn.w, okBtn.h);
      const doneLbl = engine.t("bk_done");
      drawText(ctx, doneLbl, okBtn.x + Math.floor(okBtn.w / 2 - measureText(doneLbl) / 2), okBtn.y + 5, "#fff8ec");
      for (const k of conf) {
        k.vy += 85 * dt;
        k.x += k.vx * dt; k.y += k.vy * dt;
        if (k.y > oy + 16 && k.y < oy + oh - 2 && k.x > ox && k.x < ox + ow) {
          ctx.fillStyle = k.c;
          ctx.fillRect(Math.floor(k.x), Math.floor(k.y), 2, 2);
        }
      }
      return;
    }

    // Quiz view w/ cartoon mascot box on left
    ctx.fillStyle = "#e8e2d6";
    ctx.fillRect(ox + 10, oy + 24, 68, 86);
    if (modIdx === 0) drawHam(ctx, ox + 44, oy + 66);
    else if (modIdx === 1) drawHookMail(ctx, ox + 44, oy + 64, t);
    else drawToasterFire(ctx, ox + 44, oy + 66, t);
    const title = engine.t(`bk_${modIdx}_t`);
    drawText(ctx, title, ox + 88, oy + 22, "#a85a1e");
    const qLines = wrapText(engine.t(`bk_${modIdx}_q`), 144, 1);
    for (let i = 0; i < qLines.length; i++) drawText(ctx, qLines[i], ox + 88, oy + 32 + i * 7, "#22283e");

    for (let i = 0; i < 3; i++) {
      const r = optRects[i];
      const bad = wrong.has(i);
      ctx.fillStyle = bad ? "#ddd7cb" : (i === sel ? "#e07c36" : "#f4d4ae");
      ctx.fillRect(r.x, r.y, r.w, r.h);
      drawText(ctx, engine.t(`bk_${modIdx}_a${i + 1}`), r.x + 5, r.y + 5, bad ? "#989088" : (i === sel ? "#fff8ec" : "#22283e"));
    }
    if (msgT > 0) drawText(ctx, msg, ox + 88, oy + 114, "#9c2838");
  };

  engine.drawFns.push(overlay);
  engine.input.clear();

  const triggerCert = () => {
    stage = "cert";
    sound.play("fanfare");
    conf = Array.from({ length: 28 }, (_, i) => ({
      x: ox + ow / 2 + (Math.random() - 0.5) * 80,
      y: oy + 40,
      vx: (Math.random() - 0.5) * 75,
      vy: -35 - Math.random() * 35,
      c: ["#e0303c", "#4aa4aa", "#e07c36", "#3f7e44"][i % 4],
    }));
  };

  while (!done) {
    const dt = await engine.nextFrame();
    if (msgT > 0) msgT = Math.max(0, msgT - dt);
    const click = engine.input.consumeClick();

    if (stage === "phish") {
      if (engine.input.consumeLeft()) sel = 0;
      if (engine.input.consumeRight()) sel = 1;
      if (click) {
        if (inR(click, phishBtns[0])) { sel = 0; stage = "quiz"; sound.play("wrong"); }
        else if (inR(click, phishBtns[1])) { sel = 1; stage = "quiz"; sound.play("coin"); }
      } else if (engine.input.consumeAction()) {
        stage = "quiz";
        sound.play(sel === 1 ? "coin" : "wrong");
      }
    } else if (stage === "quiz") {
      if (engine.input.consumeUp()) sel = (sel + 2) % 3;
      if (engine.input.consumeDown()) sel = (sel + 1) % 3;
      let chosen = -1;
      if (click) chosen = optRects.findIndex((r) => inR(click, r));
      else if (engine.input.consumeAction()) chosen = sel;
      if (chosen >= 0) {
        if (chosen === 0) { sound.play("coin"); triggerCert(); }
        else { wrong.add(chosen); msg = engine.t("bk_wrong"); msgT = 2.0; sound.play("wrong"); }
      }
    } else if (stage === "cert") {
      if (engine.input.consumeAction() || (click && inR(click, okBtn))) {
        sound.play("click");
        done = true;
      }
    }
  }

  engine.drawFns = engine.drawFns.filter((f) => f !== overlay);
  engine.input.clear();
}
