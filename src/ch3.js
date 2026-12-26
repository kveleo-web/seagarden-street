// Sea Garden v10 — 3. fejezet: A levél (Bleibe 3×), Táncóra, A fiús ház (1993 8-bit), Tábor & Szóló, Holland gép & Saját árnyék
import { VW, VH, drawText, drawSlip, measureText } from "./engine.js";
import { sound } from "./audio.js";
import { runBleibeModule } from "./bleibe.js";
import { TANCOSNO, ANYU_DANCER, makeGirl, bluemDancer, drawDancer } from "./dancer.js";

// --- 1. A levél + 3× Bleibe Akadémia megszakítás + parfüm tenger-délibáb + 6 felálló kolléga ---
export async function sceneLevel(engine) {
  engine.clearScene();
  engine.bg = "iroda";
  engine.fg = "iroda_elol";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("office");
  engine.addParticles("rain", { x: 10, y: 22, w: 86, h: 84 }, 24, ["#92a8c2", "#6e84a2"]);

  let seaMirage = 0;
  let leafY = 82;
  let leafFall = false;
  let sentEarly = false;
  let parts = { a: 0, b: 0, c: 0, att: false };
  const narrowed = engine.state.swallowed >= 2;
  const partA = ["lv_a1", "lv_a2"];
  const partB = narrowed ? ["lv_b1"] : ["lv_b1", "lv_b2"];
  const partC = ["lv_c1", "lv_c2"];
  let colsStand = 0; // 0..1 six colleagues rise in sync behind partition

  const drawOffice = (ctx, t, dt, phase) => {
    if (phase === "back") {
      // Crisp calendar text (HÉT / 01)
      ctx.fillStyle = "#efe8d8";
      ctx.fillRect(216, 36, 26, 18);
      drawText(ctx, "HÉT", 220, 39, "#36384e");
      drawText(ctx, "01", 224, 47, "#b8363c");
      // Lucky horseshoe on desk if won on Puszta!
      if (engine.state.patko) {
        ctx.fillStyle = "#d8b468";
        ctx.fillRect(258, 94, 7, 2);
        ctx.fillRect(257, 96, 2, 5);
        ctx.fillRect(264, 96, 2, 5);
      }
      // Perfume mirage overlay inside office window (86x84 EXACT!)
      if (seaMirage > 0.02 && engine.assets.ablak_tenger) {
        ctx.save();
        ctx.globalAlpha = seaMirage;
        ctx.drawImage(engine.assets.ablak_tenger, 10, 22, 86, 84);
        ctx.restore();
        seaMirage = Math.max(0, seaMirage - dt * 0.14);
      }
      // Falling ficus leaf
      if (leafFall && leafY < 146) leafY += dt * 18;
      ctx.fillStyle = "#487446";
      ctx.fillRect(112, Math.floor(leafY), 4, 2);
      // 6 colleagues standing silently behind partition right before dance-class cut
      if (colsStand > 0.02) {
        const rise = Math.floor(colsStand * 22);
        for (let i = 0; i < 6; i++) {
          const cx = 42 + i * 44;
          ctx.fillStyle = ["#2c384e", "#3a2e46", "#304842", "#4e3838", "#343e52", "#463a2e"][i];
          ctx.fillRect(cx, 114 - rise, 16, 24);
          ctx.fillStyle = "#cfa080";
          ctx.fillRect(cx + 4, 105 - rise, 8, 9);
        }
      }
      return;
    }

    // Minimalist email composer window when active
    if (showMail) {
      ctx.fillStyle = "#f2ede0";
      ctx.fillRect(58, 22, 204, 128);
      ctx.fillStyle = "#48607e";
      ctx.fillRect(58, 22, 204, 14);
      drawText(ctx, engine.t("lv_subj"), 64, 26, "#f6eedc");
      drawText(ctx, engine.t("lv_to"), 64, 42, "#565a6e");
      ctx.fillStyle = "#cfc6b4";
      ctx.fillRect(62, 52, 196, 1);

      const line = `${engine.t(partA[parts.a])}${engine.t(partB[parts.b % partB.length])}${engine.t(partC[parts.c])}`;
      drawText(ctx, line.slice(0, 42), 64, 62, "#222030");
      if (line.length > 42) drawText(ctx, line.slice(42, 84), 64, 71, "#222030");

      drawSlip(ctx, 64, 92, "A", false, 0.9);
      drawSlip(ctx, 88, 92, "B", !narrowed, narrowed ? 0.45 : 0.9);
      drawSlip(ctx, 112, 92, "C", false, 0.9);
      drawSlip(ctx, 148, 92, `${engine.t("lv_att")} ${engine.t(parts.att ? "lv_f1" : "lv_f0")}`, parts.att, 0.94);
      drawSlip(ctx, 196, 128, engine.t("lv_send"), true, 0.98);
    }
  };

  let showMail = true;
  engine.drawFns.push(drawOffice);
  await engine.fadeTo(0, 0.65);

  const runReminder = async (modIdx) => {
    showMail = false;
    // Sudden focus-stealing corporate popup!
    const pop = (ctx, t, dt, phase) => {
      if (phase !== "front") return;
      ctx.fillStyle = "#f4efe4";
      ctx.fillRect(68, 58, 184, 54);
      ctx.fillStyle = "#e07c36";
      ctx.fillRect(68, 58, 184, 14);
      drawText(ctx, engine.t("lv_elm_t"), 74, 62, "#fff8ec");
      drawSlip(ctx, 118, 86, engine.t("lv_elm_b"), true, 1);
    };
    engine.drawFns.push(pop);
    sound.play("beep", { pitch: 0.85 });
    let waited = 0;
    while (waited < 2.2) {
      waited += await engine.nextFrame();
      if (engine.input.consumeClick() || engine.input.consumeAction()) break;
    }
    engine.drawFns = engine.drawFns.filter((f) => f !== pop);
    await runBleibeModule(engine, modIdx);
    showMail = true;
  };

  // Run all 3 deadpan Bleibe Academy trainings interrupting the email!
  let doneMods = 0;
  let idleT = 0;
  while (doneMods < 3) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    idleT += dt;
    const c = engine.input.consumeClick();
    if (c) {
      // Clicking perfume area left triggers sea mirage inside rainy window!
      if (c.x < 56 && c.y >= 22 && c.y <= 110) { seaMirage = 1.0; sound.play("spray"); continue; }
      if (c.x >= 106 && c.x <= 122) { leafFall = true; continue; }
      if (c.x >= 60 && c.x <= 84 && c.y >= 88 && c.y <= 106) { parts.a = (parts.a + 1) % partA.length; sound.play("click"); }
      else if (c.x >= 84 && c.x <= 108 && c.y >= 88 && c.y <= 106) { parts.b = (parts.b + 1) % partB.length; sound.play("click"); }
      else if (c.x >= 108 && c.x <= 132 && c.y >= 88 && c.y <= 106) { parts.c = (parts.c + 1) % partC.length; sound.play("click"); }
      else if (c.x >= 144 && c.x <= 254 && c.y >= 88 && c.y <= 106) { parts.att = !parts.att; sound.play("click"); }
      else if (c.x >= 190 && c.x <= 256 && c.y >= 122 && c.y <= 144) {
        sentEarly = true;
        await runReminder(doneMods);
        doneMods++;
      }
    }
    if (idleT > 1.8 || engine.input.consumeAction()) {
      idleT = 0;
      await runReminder(doneMods);
      doneMods++;
    }
  }

  // Brief Sent / Recall beat before 6 colleagues rise silently
  showMail = false;
  await engine.say({ x: 160, y: 80 }, sentEarly ? "lv_sent" : "lv_recalled", { auto: 1.8 });
  let rt = 0;
  while (rt < 1.2) {
    rt += await engine.nextFrame();
    colsStand = Math.min(1, rt / 0.9);
  }
  await engine.wait(0.35);
  await engine.fadeTo(1, 0.55);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawOffice);
}

// --- 2. Táncóra (src/dancer.js): Anyu elől a napos ajtóban -> tánc után elmegy, a lányok leülnek, ablakhoz fordulás ---
export async function sceneTancora(engine) {
  engine.clearScene();
  engine.bg = "ora_terem";
  engine.fg = "ora_ajto_fg";
  engine.fade = 1;
  sound.startTorna();
  sound.setAmbient(null);

  const anyuD = ANYU_DANCER;
  const bluemD = bluemDancer(10);
  const girls = [0, 1, 2, 3, 4, 5].map((i) => makeGirl(i));
  const POSES = [
    { tilt: -4, a1: 24, a2: -24, l1: 12, l2: -10 },   // neutral
    { tilt: -14, a1: -110, a2: -20, l1: 20, l2: -10 }, // left
    { tilt: 2, a1: -158, a2: -152, l1: 8, l2: -8, lift: 6 }, // up
    { tilt: 16, a1: -45, a2: 40, l1: -12, l2: 18, sit: 0.45 }, // down
    { tilt: 14, a1: 95, a2: -40, l1: 18, l2: -14 },   // right
  ];

  let poseIdx = 0;
  let anyuHere = true;
  let seated = false;
  let bluemWin = false;
  let beat = 0;
  let moves = 0;

  const drawClass = (ctx, t, dt, phase) => {
    if (phase !== "back") return;
    // Wall clock stops subtly once Anyu leaves
    const ang = anyuHere ? t * 2.2 : 1.1;
    ctx.strokeStyle = "#222436";
    ctx.beginPath();
    ctx.moveTo(208, 40);
    ctx.lineTo(208 + Math.sin(ang) * 6, 40 - Math.cos(ang) * 6);
    ctx.stroke();

    const p = POSES[poseIdx];
    const bounce = Math.sin(t * 7.2) * 1.4;
    // Girls in mirror background reflection (clipped strictly inside mirror glass 114..252, 58..122)
    ctx.save();
    ctx.beginPath();
    ctx.rect(114, 58, 138, 64);
    ctx.clip();
    for (let i = 0; i < 6; i++) {
      const gx = 122 + i * 22;
      const gp = seated ? { sit: i === 5 ? 0 : 1, a1: 12, a2: -10 } : p;
      drawDancer(ctx, gx, 140 + (seated ? 0 : bounce), girls[i], gp, { alpha: 0.22, scale: 0.8, shadow: "#62728e" });
    }
    ctx.restore();
    // Real girls standing in front of wooden barre
    for (let i = 0; i < 6; i++) {
      const gx = 122 + i * 22;
      const gp = seated ? { sit: i === 5 ? 0 : 1, a1: 12, a2: -10 } : p;
      drawDancer(ctx, gx, 148 + (seated ? 0 : bounce), girls[i], gp, { scale: 0.85 });
    }
    // Bluem center-left
    const bp = bluemWin ? { tilt: -6, a1: -145, a2: 12, l1: 6, l2: -6 } : p;
    drawDancer(ctx, bluemWin ? 88 : 96, 154, bluemD, bp, { scale: 0.92, flip: bluemWin });

    // Teacher left foreground
    drawDancer(ctx, 48, 154, TANCOSNO, seated ? { a1: 18, a2: -18 } : p, { scale: 0.96 });

    // Anyu silhouetted inside bright doorway on far right (x: 286)
    if (anyuHere) {
      drawDancer(ctx, 286, 144, anyuD, { tilt: 0, a1: 16, a2: -16 }, { scale: 0.92, flip: true });
    }
  };
  engine.drawFns.push(drawClass);
  engine.setHint("h_dance", 5.5);
  await engine.fadeTo(0, 0.6);

  while (moves < 6) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    beat += dt;
    if (engine.input.consumeLeft()) { poseIdx = 1; moves++; sound.play("step"); }
    else if (engine.input.consumeUp()) { poseIdx = 2; moves++; sound.play("jump"); }
    else if (engine.input.consumeDown()) { poseIdx = 3; moves++; sound.play("step", { pitch: 0.8 }); }
    else if (engine.input.consumeRight()) { poseIdx = 4; moves++; sound.play("step", { pitch: 1.1 }); }
    else if (engine.input.consumeClick() || engine.input.consumeAction()) {
      poseIdx = 1 + (poseIdx % 4);
      moves++;
      sound.play("step");
    }
  }

  // Anyu slips out -> girls sit & lose interest -> Bluem turns toward window & lifts arm -> THUD -> Anyu returns!
  await engine.say({ x: 64, y: 80 }, "to_q", { auto: 2.0 });
  await engine.say({ x: 266, y: 74 }, "to_a", { auto: 1.6 });
  anyuHere = false;
  seated = true;
  sound.stopMusic();
  await engine.wait(1.0);
  bluemWin = true;
  await engine.wait(1.4);
  sound.play("thud");
  engine.shake(2, 0.22);
  anyuHere = true;
  await engine.wait(1.1);
  await engine.fadeTo(1, 0.65);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawClass);
}

// --- 3. A fiús ház (1993): igazi 80x52 5-színű CRT platformer -> match-cut az éjszakai kocsiablakba! ---
export async function sceneFiusHaz(engine) {
  engine.clearScene();
  engine.bg = "fius_szoba";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("office");

  // 80x52 5-color arcade canvas inside fius_szoba CRT screen (x:80..239, y:20..123 = 160x104 exact 2x!)
  const PW = 80, PH = 52;
  const PAL = ["#10101e", "#4e5676", "#b63c48", "#e2be68", "#f0e6cc"];
  const plats = [
    { x: 0, y: 40, w: 26, h: 12 },
    { x: 34, y: 36, w: 14, h: 4, crumble: true },
    { x: 56, y: 34, w: 24, h: 18 },
  ];
  let px = 8, py = 36, vx = 0, vy = 0, grounded = true;
  let deaths = 0;
  let stage = 0; // 0 boy demo, 1 player plays, 2 midnight car rooftops
  let carT = 0;
  let roofX = 0;
  let runnerY = 78;

  const drawCrt = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    if (stage < 2) {
      // Inner CRT screen 160x104 at (80, 20)
      ctx.save();
      ctx.translate(80, 20);
      ctx.scale(2, 2);
      ctx.fillStyle = PAL[0];
      ctx.fillRect(0, 0, PW, PH);
      // Platforms
      for (const p of plats) {
        ctx.fillStyle = p.crumble ? PAL[2] : PAL[1];
        ctx.fillRect(p.x, p.y, p.w, p.h);
        ctx.fillStyle = PAL[4];
        ctx.fillRect(p.x, p.y, p.w, 1);
      }
      // Spikes in pit
      ctx.fillStyle = PAL[2];
      for (let sx = 28; sx < 54; sx += 4) ctx.fillRect(sx, 48, 2, 4);
      // Gate / goal flag right
      ctx.fillStyle = PAL[3];
      ctx.fillRect(72, 22, 2, 12);
      ctx.fillRect(74, 22, 5, 5);
      // Tiny runner sprite
      ctx.fillStyle = PAL[4];
      ctx.fillRect(Math.floor(px), Math.floor(py) - 6, 4, 6);
      ctx.fillStyle = PAL[3];
      ctx.fillRect(Math.floor(px) + 1, Math.floor(py) - 8, 3, 2);
      ctx.restore();
      // Subtle scanlines
      ctx.fillStyle = "rgba(10,8,20,0.18)";
      for (let sy = 20; sy < 124; sy += 2) ctx.fillRect(80, sy, 160, 1);
    } else {
      // Match-cut: Midnight car window with the tiny 8-bit runner leaping across passing roofs!
      ctx.fillStyle = "#121226";
      ctx.fillRect(0, 0, VW, VH);
      // Distant moon & stars
      ctx.fillStyle = "#efe6cc";
      ctx.fillRect(250, 26, 12, 12);
      ctx.fillStyle = "#121226";
      ctx.fillRect(254, 24, 12, 12);
      for (let i = 0; i < 16; i++) {
        ctx.fillStyle = "rgba(232,226,204,0.5)";
        ctx.fillRect((i * 41) % VW, 12 + (i * 19) % 44, 1, 1);
      }
      // Passing dark village rooftops
      for (let i = 0; i < 9; i++) {
        const bx = ((i * 52 - Math.floor(roofX)) % 468 + 468) % 468 - 52;
        const bh = 42 + (i % 3) * 14;
        ctx.fillStyle = "#1e1f34";
        ctx.fillRect(bx, VH - bh - 16, 44, bh);
        ctx.fillStyle = "#2b2842";
        ctx.fillRect(bx - 2, VH - bh - 20, 48, 5);
        if (i % 2 === 0) { ctx.fillStyle = "#d89c46"; ctx.fillRect(bx + 14, VH - bh + 2, 6, 8); }
      }
      // Tiny glowing 8-bit runner leaping effortlessly from roof to roof
      const ry = Math.floor(110 - Math.abs(Math.sin(t * 5.2)) * 24);
      ctx.fillStyle = "#f2e8cc";
      ctx.fillRect(156, ry - 8, 6, 8);
      ctx.fillStyle = "#f2ca68";
      ctx.fillRect(158, ry - 11, 4, 3);
      // Dark car window frame around foreground
      ctx.fillStyle = "#0e0c18";
      ctx.fillRect(0, 0, VW, 18);
      ctx.fillRect(0, 152, VW, 28);
    }
  };
  engine.drawFns.push(drawCrt);
  engine.setHint("h_arcade", 5.5);
  await engine.fadeTo(0, 0.6);

  // Brief demo by the boy (he jumps & falls once, passes stick!)
  await engine.say({ x: 160, y: 140 }, "fh_1", { auto: 1.8 });
  let dtT = 0;
  while (dtT < 1.3) {
    const dt = await engine.nextFrame();
    dtT += dt;
    px = Math.min(30, px + dt * 20);
  }
  sound.play("hit8bit");
  px = 8; py = 36;
  await engine.say({ x: 160, y: 140 }, "fh_2", { auto: 1.8 });
  stage = 1;

  while (stage === 1) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    const d = engine.input.dir();
    vx = d * 36;
    if ((engine.input.consumeAction() || engine.input.consumeUp() || engine.input.consumeClick()) && grounded) {
      vy = -88; grounded = false; sound.play("jump", { pitch: 1.25 });
    }
    px = Math.max(2, Math.min(74, px + vx * dt));
    vy += 210 * dt;
    py += vy * dt;
    grounded = false;
    for (const p of plats) {
      if (px + 4 > p.x && px < p.x + p.w && py >= p.y && py <= p.y + 6 && vy >= 0) {
        py = p.y; vy = 0; grounded = true;
      }
    }
    if (py > 52) {
      deaths++;
      sound.play("hit8bit");
      px = 8; py = 36; vy = 0;
      if (deaths === 2) await engine.say({ x: 160, y: 140 }, "fh_3", { auto: 1.8 });
      if (deaths >= 3) break;
    }
    if (px >= 70 && py <= 36) {
      sound.play("coin");
      break;
    }
  }
  await engine.say({ x: 256, y: 140 }, "fh_4", { auto: 1.8 });

  // Match-cut into midnight car window w/ 8-bit rooftop runner!
  stage = 2;
  engine.flash("#fff0cc", 0.35);
  sound.startSzolo();
  while (carT < 4.5) {
    const dt = await engine.nextFrame();
    carT += dt;
    roofX += dt * 78;
    if (engine.input.consumeAction() || engine.input.consumeClick()) break;
  }
  await engine.fadeTo(1, 0.7);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawCrt);
}

// --- 4. Tábor (szöveges hint nélkül sötétítés + 2 nap film) & Szóló (10 -> 26 éves Bluem haj-idővonal!) ---
export async function sceneTaborEsSzolo(engine) {
  engine.clearScene();
  engine.bg = "tabor_terem";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("wind");

  let screenDown = 0; // 0 rolled, 1 pulled down
  let blanket = 0; // 0 window bright, 1 draped dark
  let phaseMode = "darken"; // darken | movie | solo
  let movieIdx = 0;
  let soloT = 0;

  const drawCamp = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    if (phaseMode === "darken" || phaseMode === "movie") {
      // Pull-down screen (x:52..220, y:19 -> 19 + 86)
      if (screenDown > 0.01) {
        const sh = Math.floor(screenDown * 86);
        ctx.fillStyle = "#ece6d8";
        ctx.fillRect(52, 18, 168, sh);
        if (phaseMode === "movie" && sh > 60) {
          // Warm flickering film frame (original silhouette scene, zero copyrighted titles!)
          const fl = Math.sin(t * 24) * 6;
          ctx.fillStyle = `rgb(${38 + fl},${48 + fl},${82 + fl})`;
          ctx.fillRect(56, 22, 160, 78);
          // Horizon & distant hills
          ctx.fillStyle = "#262844";
          ctx.fillRect(56, 70, 160, 30);
          ctx.fillRect(62, 62, 48, 12);
          ctx.fillRect(156, 58, 56, 16);
          // Warm lit screen doorway/figure silhouettes
          ctx.fillStyle = "#d8b468";
          ctx.fillRect(108, 42, 34, 38);
          ctx.fillStyle = "#241f34";
          ctx.fillRect(120, 56, 10, 24);
          ctx.fillRect(122, 48, 6, 7);
          ctx.fillStyle = "#5c3c48";
          ctx.fillRect(160, 62, 12, 18);
          ctx.fillRect(162, 54, 8, 8);
          // Soft subtle film flicker scan bar
          const gy = 22 + Math.floor((t * 40) % 74);
          ctx.fillStyle = "rgba(255,244,210,0.08)";
          ctx.fillRect(56, gy, 160, 2);
          // Hand shadow waving subtly across projector cone
          const hx = 92 + Math.round(Math.sin(t * 2.1) * 14);
          ctx.fillStyle = "rgba(18,16,30,0.45)";
          ctx.fillRect(hx, 68, 10, 20);
          ctx.fillRect(hx + 2, 62, 6, 6);
        }
      }
      // Little clay head sitting on left craft table
      ctx.fillStyle = "#9c7258";
      ctx.fillRect(28, 118, 10, 12);
      ctx.fillStyle = "#b88e72";
      ctx.fillRect(29, 119, 8, 7);
      // Blanket over bright right window (x:276..310, y:26..108)
      if (blanket > 0.01) {
        ctx.fillStyle = "#3c2838";
        ctx.fillRect(274, 24, 38, Math.floor(blanket * 88));
      }
      if (phaseMode === "movie") {
        ctx.fillStyle = "rgba(14,12,26,0.34)";
        ctx.fillRect(0, 0, VW, VH);
      }
    } else if (phaseMode === "solo") {
      // Silent twilight Solo: ballet girl shadow lingers behind Bluem aging 10 -> 26 with exact hair timeline!
      ctx.fillStyle = "#161428";
      ctx.fillRect(0, 0, VW, VH);
      const beam = ctx.createRadialGradient(160, 84, 8, 160, 108, 120);
      beam.addColorStop(0, "rgba(255,214,152,0.28)");
      beam.addColorStop(1, "rgba(22,20,40,0)");
      ctx.fillStyle = beam;
      ctx.fillRect(0, 0, VW, VH);
      ctx.fillStyle = "#262238";
      ctx.fillRect(0, 146, VW, 34);

      const age = 10 + Math.min(16, (soloT / 8.0) * 16);
      const bd = bluemDancer(age);
      const sway = Math.sin(t * 1.45) * 14;
      const pose = {
        tilt: Math.sin(t * 1.1) * 10,
        a1: -110 + sway * 1.6,
        a2: -20 - sway * 1.4,
        l1: 10 + Math.sin(t * 1.45) * 6,
        l2: -8 - Math.sin(t * 1.45) * 6,
      };
      // Lingering ballet shadow on wall behind her
      drawDancer(ctx, 178, 142, makeGirl(5), { tilt: -6, a1: -135, a2: -45 }, { shadow: "#2d2848", alpha: 0.55, scale: 1.35 });
      // Bluem growing naturally across the exact hair colors
      drawDancer(ctx, 152, 148, bd, pose, { scale: 1.15 });
    }
  };
  engine.drawFns.push(drawCamp);
  await engine.fadeTo(0, 0.7);
  await engine.say({ x: 112, y: 120 }, "tb_ask", { auto: 1.8 });
  await engine.say({ x: 184, y: 120 }, "tb_no", { auto: 1.8 });

  // Zero text hints — click screen bar top or right window to darken the room!
  while (screenDown < 0.9 || blanket < 0.9) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    const c = engine.input.consumeClick();
    if (c) {
      if (c.x >= 50 && c.x <= 224 && c.y <= 90) { screenDown = 1; sound.play("curtain"); }
      if (c.x >= 260 && c.y >= 20 && c.y <= 120) { blanket = 1; sound.play("curtain"); }
    }
    if (engine.input.consumeAction()) {
      if (screenDown < 1) { screenDown = 1; sound.play("curtain"); }
      else { blanket = 1; sound.play("curtain"); }
    }
  }

  // Call-and-response dubbed movie lines
  phaseMode = "movie";
  const pairs = [["tb_a1", "tb_r1", "tb_ch1"], ["tb_a2", "tb_r2", "tb_ch2"], ["tb_a3", "tb_r3", "tb_ch3"]];
  for (let i = 0; i < pairs.length; i++) {
    movieIdx = i;
    await engine.say({ x: 136, y: 80 }, pairs[i][0], { auto: 2.0 });
    await engine.say({ x: 136, y: 118 }, pairs[i][1], { auto: 1.6 });
    await engine.say({ x: 196, y: 138 }, pairs[i][2], { auto: 1.6, whisper: true });
  }

  // Transition cleanly into the Solo (age 10 -> 26 hair timeline!)
  phaseMode = "solo";
  sound.startSzolo();
  while (soloT < 8.5) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    soloT += dt;
    if (soloT > 2.2 && (engine.input.consumeAction() || engine.input.consumeClick())) break;
  }
  await engine.fadeTo(1, 0.8);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawCamp);
}

// --- 5. A holland gép (3 lemez: hiba, lebegő varázsló, IGAZI 32x24 5-színű rajzprogram!) -> Saját árnyék finálé ---
export async function sceneHollandGep(engine) {
  engine.clearScene();
  engine.bg = "holland_gep";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("rain");
  engine.addParticles("rain", { x: 12, y: 20, w: 50, h: 66 }, 16, ["#8ea4c2", "#687e9e"]);

  let mode = "menu"; // menu | err | wiz | paint
  let diskSel = 0;
  let wizX = 160, wizY = 74, wizVy = 0;
  let colorIdx = 2;
  const PAINT_PAL = ["#141326", "#f2e8cc", "#d86c36", "#5894a8", "#487c4a"];
  if (!engine.state.drawing) {
    engine.state.drawing = Array.from({ length: 24 }, () => Array(32).fill(0));
    // Gentle starting motif hint (tiny sun horizon) — player freely paints over it!
    for (let x = 0; x < 32; x++) engine.state.drawing[19][x] = 3;
    for (let y = 12; y <= 16; y++) for (let x = 13; x <= 18; x++) engine.state.drawing[y][x] = 2;
  }
  const drawGrid = engine.state.drawing;
  let finished = false;

  const drawPC = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    // Inner CRT screen exact 160x104 at (80, 18)
    ctx.fillStyle = "#10121e";
    ctx.fillRect(80, 18, 160, 104);

    if (mode === "menu") {
      drawText(ctx, engine.t("hg_menu"), 92, 28, "#8ce08e");
      const items = ["hg_d1", "hg_d2", "hg_d3"];
      items.forEach((k, i) => {
        if (i === diskSel) { ctx.fillStyle = "#22462e"; ctx.fillRect(88, 46 + i * 16, 136, 12); }
        drawText(ctx, engine.t(k), 94, 49 + i * 16, i === diskSel ? "#d4f8c8" : "#7cb882");
      });
      drawSlip(ctx, 180, 148, engine.t("hg_exit"), false, 0.92);
    } else if (mode === "err") {
      drawText(ctx, engine.t("hg_err").split("\n")[0], 92, 46, "#e8685a");
      drawText(ctx, engine.t("hg_err").split("\n")[1], 92, 60, "#c89088");
      drawSlip(ctx, 124, 92, "OK", true, 1);
    } else if (mode === "wiz") {
      // Cauldron w/ bubbling green steam & floating wizard!
      ctx.fillStyle = "#222638";
      ctx.fillRect(142, 92, 36, 22);
      ctx.fillStyle = "#52c872";
      for (let i = 0; i < 6; i++) {
        const sy = 90 - ((Math.floor(t * 24) + i * 11) % 34);
        ctx.fillRect(148 + (i * 5) % 24, sy, 2, 2);
      }
      // Floating wizard silhouette
      const wx = Math.floor(wizX), wy = Math.floor(wizY);
      ctx.fillStyle = "#584476";
      ctx.fillRect(wx - 5, wy, 10, 14);
      ctx.fillRect(wx - 6, wy - 4, 12, 3);
      ctx.fillRect(wx - 3, wy - 10, 6, 6);
      ctx.fillStyle = "#e8c88c";
      ctx.fillRect(wx - 3, wy - 1, 6, 4);
      drawText(ctx, engine.t("hg_wiz"), 90, 24, "#9cd8b4");
      drawSlip(ctx, 188, 148, engine.t("menu_back"), false, 0.92);
    } else if (mode === "paint") {
      // Real 32x24 5-color pixel paint program centered at (96, 22), 4x4 px cells = 128x96!
      for (let r = 0; r < 24; r++) {
        for (let c = 0; c < 32; c++) {
          ctx.fillStyle = PAL_SAFE(PAINT_PAL, drawGrid[r][c]);
          ctx.fillRect(96 + c * 4, 22 + r * 4, 4, 4);
        }
      }
      // 5 color swatches bottom left & Done button bottom right (cleanly above bottom hint pill)
      PAINT_PAL.forEach((col, i) => {
        ctx.fillStyle = i === colorIdx ? "#fff6dc" : "#403c4e";
        ctx.fillRect(88 + i * 18, 136, 16, 16);
        ctx.fillStyle = col;
        ctx.fillRect(90 + i * 18, 138, 12, 12);
      });
      drawSlip(ctx, 198, 138, engine.t("hg_done"), true, 1);
    }
  };
  const PAL_SAFE = (arr, i) => arr[i % arr.length];

  engine.drawFns.push(drawPC);
  engine.setHint("h_paint", 6.0);
  await engine.fadeTo(0, 0.7);

  while (!finished) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    const c = engine.input.consumeClick();

    if (mode === "menu") {
      if (engine.input.consumeUp()) diskSel = (diskSel + 2) % 3;
      if (engine.input.consumeDown()) diskSel = (diskSel + 1) % 3;
      if (c) {
        if (c.y >= 144 && c.x >= 170) { finished = true; break; }
        const row = Math.floor((c.y - 44) / 16);
        if (row >= 0 && row < 3 && c.x >= 80 && c.x <= 240) { diskSel = row; mode = ["err", "wiz", "paint"][row]; sound.play("click"); }
      } else if (engine.input.consumeAction()) {
        mode = ["err", "wiz", "paint"][diskSel]; sound.play("click");
      }
    } else if (mode === "err") {
      if (c || engine.input.consumeAction() || engine.input.consumeBack()) { mode = "menu"; sound.play("click"); }
    } else if (mode === "wiz") {
      wizX = Math.max(92, Math.min(226, wizX + engine.input.dir() * 48 * dt));
      if (engine.input.keys.has("Space") || engine.input.keys.has("ArrowUp") || engine.input.pointerDown) {
        wizVy = -44; sound.play("wizardHum");
      } else {
        wizVy = Math.min(34, wizVy + 60 * dt);
      }
      wizY = Math.max(36, Math.min(92, wizY + wizVy * dt));
      if ((c && c.y >= 144 && c.x >= 176) || engine.input.consumeBack()) { mode = "menu"; sound.play("click"); }
    } else if (mode === "paint") {
      if (engine.input.pointerDown) {
        const px = Math.floor((engine.input.pointerX - 96) / 4);
        const py = Math.floor((engine.input.pointerY - 22) / 4);
        if (px >= 0 && px < 32 && py >= 0 && py < 24) drawGrid[py][px] = colorIdx;
      }
      if (c) {
        if (c.y >= 134 && c.y <= 156 && c.x >= 194) { finished = true; sound.play("coin"); }
        else if (c.y >= 134 && c.y <= 156 && c.x >= 88 && c.x <= 180) { colorIdx = Math.floor((c.x - 88) / 18); sound.play("click"); }
      } else if (engine.input.consumeAction()) {
        finished = true; sound.play("coin");
      }
    }
  }

  engine.drawFns = engine.drawFns.filter((f) => f !== drawPC);
  await engine.fadeTo(1, 0.7);

  // FINALE: "A saját árnyék" (este_otthon.png) — player's exact 32x24 artwork framed on wall (x:199..230, y:51..74)
  // Bluem raises her hand beside Terrence pouring tea; her OWN shadow moves cleanly in sync with her!
  engine.clearScene();
  engine.bg = "este_otthon";
  sound.startSzolo();
  sound.setAmbient("rain");
  engine.lights = [{ x: 120, r: 108, col: "#ffd488" }];
  engine.addParticles("rain", { x: 18, y: 20, w: 68, h: 74 }, 22, ["#8fa6c2", "#6c82a0"]);

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 28, fh: 48, x: 148, y: 158, frames: [0, 1], fps: 1.4, z: 12 });
  const terr = engine.addActor({ id: "terrence", sheet: "terrence", fw: 30, fh: 50, x: 266, y: 156, flip: true, frames: [0, 1], fps: 1.2, z: 11 });
  // Bluem's own clean, hornless shadow moving synchronously in warm floor-lamp light!
  const ownSh = engine.addShadow({ actor: bluem, wallX: 162, wallY: 144, scale: 1.32, demon: 0, alpha: 0.36, tint: "#2e2234" });

  const drawFinale = (ctx, t, dt, phase) => {
    if (phase !== "back") return;
    // Exact 32x24 player artwork mounted at crisp 2x2 physical pixels inside frame (290..353, 70..117)
    const art = engine.state.drawing;
    if (art) {
      ctx.save();
      ctx.setTransform(1, 0, 0, 1, 0, 0);
      for (let r = 0; r < 24; r++) {
        for (let c = 0; c < 32; c++) {
          ctx.fillStyle = PAL_SAFE(PAINT_PAL, art[r][c]);
          ctx.fillRect(290 + c * 2, 70 + r * 2, 2, 2);
        }
      }
      ctx.restore();
    }
    // Warm rising tea steam from Terrence's mug
    const sy = 128 - Math.floor((t * 8) % 14);
    ctx.fillStyle = "rgba(246,238,220,0.45)";
    ctx.fillRect(256, sy, 2, 2);
  };
  engine.drawFns.push(drawFinale);
  await engine.fadeTo(0, 0.9);
  await engine.say(terr, "es_t1", { auto: 2.8 });
  await engine.say(terr, "es_t2", { auto: 2.8 });
  bluem.setAnim([6, 0], 1.5);

  let hold = 0;
  while (hold < 5.5) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    hold += dt;
    ownSh.wallX = 162 + (bluem.x - 148) * 1.15;
    const d = engine.input.dir();
    if (d !== 0) {
      bluem.flip = d < 0;
      bluem.x = Math.max(96, Math.min(220, bluem.x + d * 40 * dt));
      bluem.setAnim([2, 3, 4, 5], 6);
    } else if (hold > 2.2) {
      bluem.setAnim([6], 1);
    }
    if (hold > 1.8 && (engine.input.consumeAction() || engine.input.consumeClick())) break;
  }

  // Quiet ending card
  await engine.fadeTo(0.88, 1.2, "#141326");
  const endDraw = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    const lbl = engine.t("vege_sub");
    drawText(ctx, lbl, Math.floor(VW / 2 - measureText(lbl) / 2), 84, "#efe6d4");
  };
  engine.drawFns.push(endDraw);
  await engine.wait(2.4);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawFinale && f !== endDraw);
  sound.stopMusic();
}
