// Sea Garden — gazdag interaktív pixelart jelenetek + játékos mágiás realizmus (nulla szájbarágás!)
import { VW, VH, drawPixelText, measureText } from "./engine.js";
import { runTimingBeat } from "./timing.js";
import { sound } from "./audio.js";

// Sétálható tér kezelő sima tehetetlenséggel (accel/decel), távolságarányos 6-képkockás lépéssel
async function explore(engine, player, { minX = 24, maxX = 456, speed = 46, hotspots = [], autoCheck = null, walkAnim = [2, 3, 4, 5, 6, 7], idleAnim = [0, 1], hintKey = "hint_walk" }) {
  engine.hotspots = hotspots;
  engine.setHint(hintKey);
  let curV = 0;
  let distAcc = 0;
  let strideIdx = 0;
  let walking = false;
  const stepPerFrame = walkAnim.length >= 6 ? 4.6 : 6.4;
  const contactA = 0;
  const contactB = walkAnim.length >= 6 ? 3 : Math.floor(walkAnim.length / 2);

  while (true) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;

    let dir = engine.input.dir();
    if (dir !== 0) {
      engine.input.clickTargetX = null;
    } else if (engine.input.clickTargetX !== null) {
      const dx = engine.input.clickTargetX - player.x;
      if (Math.abs(dx) > 4) dir = dx > 0 ? 1 : -1;
      else engine.input.clickTargetX = null;
    }

    const targetV = dir * speed;
    const accel = Math.abs(targetV) > Math.abs(curV) ? 360 : 420;
    if (curV < targetV) curV = Math.min(targetV, curV + accel * dt);
    else if (curV > targetV) curV = Math.max(targetV, curV - accel * dt);

    if (Math.abs(curV) > 1.5) {
      const prevX = player.x;
      player.x = Math.max(minX, Math.min(maxX, player.x + curV * dt));
      if (dir !== 0) player.flip = dir < 0;
      const moved = Math.abs(player.x - prevX);
      if (moved > 0.05) {
        if (!walking) {
          walking = true;
          player.timeline = null;
          player.anim = null;
          strideIdx = 0;
          player.frame = walkAnim[0];
        }
        distAcc += moved;
        if (distAcc >= stepPerFrame) {
          distAcc -= stepPerFrame;
          strideIdx = (strideIdx + 1) % walkAnim.length;
          player.frame = walkAnim[strideIdx];
          if (strideIdx === contactA || strideIdx === contactB) sound.play("step");
        }
      } else {
        curV = 0;
      }
    } else {
      curV = 0;
      if (walking) {
        walking = false;
        distAcc = 0;
        player.setAnim(idleAnim, 1.45);
      }
    }

    let near = null;
    for (const h of hotspots) {
      h.active = !h.done && Math.abs(player.x - h.x) <= (h.range ?? 28);
      if (h.active && (!near || Math.abs(player.x - h.x) < Math.abs(player.x - near.x))) {
        near = h;
      }
    }

    if (autoCheck) {
      const hit = autoCheck(player, dt);
      if (hit) {
        engine.hotspots = [];
        engine.setHint("");
        curV = 0; walking = false;
        player.setAnim(idleAnim, 1.45);
        return await hit();
      }
    }

    const clicked = engine.input.consumeClick();
    const acted = engine.input.consumeAction();
    if (clicked) {
      const hitHot = hotspots.find((h) => !h.done && Math.abs(clicked.x - h.x) <= (h.clickRange ?? 28) && Math.abs(player.x - h.x) <= 64);
      if (hitHot) {
        engine.input.clickTargetX = null;
        curV = 0; walking = false;
        engine.setHint("");
        player.setAnim(idleAnim, 1.45);
        player.flip = hitHot.x < player.x;
        const ret = await hitHot.onUse();
        if (ret === "__exit__") {
          engine.hotspots = [];
          return;
        }
        engine.setHint(hintKey);
        continue;
      }
      engine.input.clickTargetX = clicked.x;
      continue;
    }

    if (acted && near) {
      engine.input.clickTargetX = null;
      curV = 0; walking = false;
      engine.setHint("");
      player.setAnim(idleAnim, 1.45);
      player.flip = near.x < player.x;
      const ret = await near.onUse();
      if (ret === "__exit__") {
        engine.hotspots = [];
        return;
      }
      engine.setHint(hintKey);
    }
  }
}

// Helper: középkori trombitás macska kártya ("POGGEL") a lakásban
function drawMedievalCatCard(ctx, ix, iy) {
  const w = 74, h = 76;
  ctx.fillStyle = "rgba(14,16,22,0.92)";
  ctx.fillRect(ix, iy, w, h);
  ctx.strokeStyle = "#c9a65a";
  ctx.lineWidth = 1;
  ctx.strokeRect(ix + 0.5, iy + 0.5, w - 1, h - 1);
  // Warm parchment background
  ctx.fillStyle = "#e6d6b0";
  ctx.fillRect(ix + 3, iy + 3, w - 6, h - 18);
  // Simple medieval crimson border stripe
  ctx.strokeStyle = "#984446";
  ctx.strokeRect(ix + 5.5, iy + 5.5, w - 11, h - 23);
  // Grumpy cat body & cloak
  ctx.fillStyle = "#524a52";
  ctx.fillRect(ix + 24, iy + 36, 22, 18);
  ctx.fillStyle = "#3c363e";
  ctx.fillRect(ix + 22, iy + 20, 22, 16);
  // Pointy ears
  ctx.fillRect(ix + 22, iy + 15, 5, 5);
  ctx.fillRect(ix + 39, iy + 15, 5, 5);
  // Tiny crooked golden crown
  ctx.fillStyle = "#d8a842";
  ctx.fillRect(ix + 27, iy + 11, 12, 4);
  ctx.fillRect(ix + 27, iy + 9, 2, 2);
  ctx.fillRect(ix + 32, iy + 8, 2, 3);
  ctx.fillRect(ix + 37, iy + 9, 2, 2);
  // Grumpy eyes & nose
  ctx.fillStyle = "#f4dc74";
  ctx.fillRect(ix + 26, iy + 24, 4, 3);
  ctx.fillRect(ix + 35, iy + 24, 4, 3);
  ctx.fillStyle = "#1c181e";
  ctx.fillRect(ix + 28, iy + 25, 2, 2);
  ctx.fillRect(ix + 37, iy + 25, 2, 2);
  ctx.fillRect(ix + 31, iy + 29, 3, 2);
  // Tiny brass trumpet sticking right
  ctx.fillStyle = "#cfa03c";
  ctx.fillRect(ix + 44, iy + 32, 14, 2);
  ctx.fillRect(ix + 56, iy + 29, 4, 8);
  // Label
  const lbl = "POGGEL";
  drawPixelText(ctx, lbl, ix + Math.floor(w / 2 - measureText(lbl) / 2), iy + h - 12, "#f0dfae");
}

function drawSparks(ctx, list) {
  for (let i = list.length - 1; i >= 0; i--) {
    const m = list[i];
    m.x += m.vx * 0.016;
    m.y += m.vy * 0.016;
    if (m.grav) m.vy += m.grav * 0.016;
    m.life -= 0.016;
    if (m.life <= 0) { list.splice(i, 1); continue; }
    ctx.save();
    ctx.globalAlpha = Math.max(0, Math.min(1, m.life / m.maxLife));
    ctx.fillStyle = m.col;
    ctx.fillRect(Math.floor(m.x), Math.floor(m.y), m.sz, m.sz);
    ctx.restore();
  }
}

async function waitDismiss(engine, maxSec = 2.4) {
  let wt = 0;
  engine.clearPendingActions();
  while (wt < maxSec) {
    wt += await engine.nextFrame();
    if (engine.input.consumeAction() || engine.input.consumeClick()) break;
  }
}

// --- 1. Lakás · reggel (8 interaktív tárgy: zongora, szarka, POGGEL rajz, Terrence, parfüm, lámpa, farmer, ajtó) ---
export async function sceneLakasReggel(engine) {
  engine.clearScene();
  engine.bg = "lakas";
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 148, y: 58, w: 74, h: 118 }], 20, ["rgba(182,208,224,0.48)", "rgba(214,230,238,0.28)"]);
  engine.addFx("mote", [{ x: 248, y: 98, w: 120, h: 108 }], 10, ["#f4dba0", "#ecd092"]);

  const terrence = engine.addActor({
    id: "terrence", sheet: "terrence", fw: 36, fh: 64,
    x: 266, y: 244, flip: true, z: 10, blinkFrame: 4,
  });
  terrence.setTimeline([
    [0, 2.2, 0.9], [1, 0.85, 0.3], [2, 0.42, 0.1], [3, 0.95, 0.25], [2, 0.35, 0.1], [0, 1.4, 0.6], [4, 0.12, 0.02],
  ]);
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 152, y: 246, flip: false, z: 22, blinkFrame: 10,
  });
  engine.addFx("steam", [{ x: 254, y: 196, w: 8, h: 18 }], 5, ["rgba(240,230,210,0.48)"]);

  const motes = [];
  let lampOff = false;
  let showCatCard = false;
  let crowT = 0; // >0 while hopping crow visits windowsill
  let pianoHits = 0;
  let perfumeHits = 0;
  let talkedTerrence = false;

  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front") return;
    if (lampOff) {
      ctx.fillStyle = "rgba(18,26,42,0.34)";
      ctx.fillRect(0, 0, VW, VH);
    }
    if (crowT > 0) {
      crowT = Math.max(0, crowT - 0.016);
      const hop = crowT > 1.0 && crowT < 1.3 ? -3 : (crowT < 0.4 ? -4 : 0);
      const cx = Math.floor(178 + (crowT < 0.4 ? (0.4 - crowT) * 40 : 0));
      const cy = 166 + hop;
      ctx.fillStyle = "#1a1e26";
      ctx.fillRect(cx, cy, 8, 5);
      ctx.fillRect(cx + 5, cy - 3, 4, 4);
      ctx.fillStyle = "#d8dce2"; // magpie belly glint
      ctx.fillRect(cx + 2, cy + 2, 4, 2);
      ctx.fillStyle = "#d4a64a"; // beak
      ctx.fillRect(cx + 9, cy - 2, 2, 1);
      ctx.fillStyle = "#e8e8e8"; // eye
      ctx.fillRect(cx + 7, cy - 2, 1, 1);
    }
    if (showCatCard) drawMedievalCatCard(ctx, 198, 72);
    if (motes.length > 0) drawSparks(ctx, motes);
  });

  await engine.fadeTo(0, 0.7);
  await engine.wait(0.2);

  const hotspots = [
    {
      x: 74, iy: 158, range: 36, done: false,
      onUse: async () => {
        pianoHits++;
        bluem.flip = true;
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.28);
        if (pianoHits % 2 === 1) {
          sound.play("knock");
          for (let i = 0; i < 10; i++) {
            motes.push({ x: 58 + Math.random() * 32, y: 162 + Math.random() * 6, vx: (Math.random() - 0.5) * 8, vy: -9 - Math.random() * 8, life: 1.2 + Math.random() * 0.6, maxLife: 1.7, col: "#e8dcc4", sz: 1 });
          }
        } else {
          // Magical-realist surprise: silent piano suddenly rings warm & true!
          sound.play("chord");
          engine.motifs.add("piano");
          for (let i = 0; i < 14; i++) {
            motes.push({ x: 56 + Math.random() * 36, y: 160 + Math.random() * 6, vx: (Math.random() - 0.5) * 14, vy: -14 - Math.random() * 12, life: 1.3 + Math.random() * 0.5, maxLife: 1.8, col: i % 2 === 0 ? "#f8da84" : "#fff4ce", sz: i % 3 === 0 ? 2 : 1 });
          }
          terrence.flip = true;
          if (pianoHits === 2) await engine.say(terrence, "l_piano_t");
        }
        await engine.wait(0.5);
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 185, iy: 128, range: 32, done: false,
      onUse: async () => {
        sound.play("knock");
        crowT = 2.0;
        await engine.wait(0.5);
      },
    },
    {
      x: 248, iy: 186, range: 24, done: false,
      onUse: async () => {
        sound.play("mew");
        showCatCard = true;
        engine.motifs.add("cat_sketch");
        engine.setHint("hint_next");
        await waitDismiss(engine, 2.2);
        engine.setHint("");
        await engine.say(terrence, "l_cat_t");
        showCatCard = false;
      },
    },
    {
      x: 266, iy: 174, range: 28, done: false,
      onUse: async () => {
        if (!talkedTerrence) {
          talkedTerrence = true;
          await engine.say(terrence, "l_t1");
          await engine.say(bluem, "l_b1");
          await engine.say(terrence, "l_t2");
          await engine.say(terrence, "l_t3");
        } else {
          terrence.setAnim([2, 3, 2, 0], 1.5);
          await engine.say(terrence, "l_t_extra");
          terrence.setTimeline([[0, 2.2, 0.9], [1, 0.85, 0.3], [2, 0.42, 0.1], [3, 0.95, 0.25], [4, 0.12, 0.02]]);
        }
      },
    },
    {
      x: 306, iy: 158, range: 26, done: false,
      onUse: async () => {
        perfumeHits++;
        bluem.flip = false;
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.24);
        sound.play("spray");
        engine.motifs.add("perfume");
        for (let i = 0; i < 12; i++) {
          motes.push({ x: 303 + Math.random() * 4, y: 158 + Math.random() * 3, vx: -16 - Math.random() * 14, vy: -7 - Math.random() * 6, life: 0.85 + Math.random() * 0.45, maxLife: 1.2, col: i % 2 === 0 ? "#8cf0e0" : "#f8e8be", sz: i % 3 === 0 ? 2 : 1 });
        }
        if (perfumeHits === 1) {
          await engine.say(null, "SALTED COCONUT", { rawText: "SALTED COCONUT", plaque: true, anchor: { x: 306, y: 132 }, auto: 1.3, draft: false });
        } else {
          await engine.say(terrence, "l_perf_t");
        }
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 326, iy: 146, range: 26, done: false,
      onUse: async () => {
        sound.play("click");
        lampOff = !lampOff;
        await engine.wait(0.2);
      },
    },
    {
      x: 358, iy: 186, range: 26, done: false,
      onUse: async () => {
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.2);
        await engine.say(bluem, "l_jeans_b");
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 412, iy: 170, range: 32, done: false,
      onUse: async () => {
        sound.play("click");
        await engine.fadeTo(1, 0.65);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 46, maxX: 422, speed: 46, hotspots });
}

// --- 2. Utca · reggel (6 tárgy: pocsolya, kóbor macskás redőny, FLIDA visszhang + integető kisgyerek, szórólap, csatorna, kijárat) ---
export async function sceneUtcaReggel(engine) {
  engine.clearScene();
  engine.bg = "utca_plaza";
  engine.reflectY = 248;
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: 252 }], 68, ["rgba(186,208,224,0.36)", "rgba(218,232,240,0.22)"]);
  engine.addFx("splash", [{ x: 24, y: 242, w: 432, h: 20 }], 18, ["#c6dce8", "#f0cf88"]);

  let echoAlpha = 0;
  let echoDone = false;
  let shutterShake = 0;
  let shutterHits = 0;
  let catEyesT = 0;
  let focusGlow = 0;
  let capGlintT = 0;
  let showFlyer = false;
  const fxBurst = [];

  engine.overlays.push((ctx, _t, phase) => {
    if (phase === "back" && echoAlpha > 0.01) {
      ctx.save();
      ctx.globalAlpha = echoAlpha;
      ctx.drawImage(engine.assets.utca_flida_echo, 171, 144, 138, 78);
      // Tiny ghostly silhouette of 4yo Bluem in red dress waving from inside the 1988 reflection!
      const wave = Math.sin(_t * 8) > 0 ? 0 : 1;
      ctx.fillStyle = "#d24c50";
      ctx.fillRect(236, 198, 6, 9);
      ctx.fillStyle = "#e8c49c";
      ctx.fillRect(237, 192, 4, 5);
      ctx.fillStyle = "#e8c49c";
      ctx.fillRect(242, 196 + wave, 2, 2);
      ctx.restore();
    }
    if (phase === "front") {
      if (shutterShake > 0.01) {
        shutterShake = Math.max(0, shutterShake - 0.04);
        ctx.fillStyle = "rgba(18,24,34,0.45)";
        ctx.fillRect(66 + (Math.random() > 0.5 ? 1 : -1), 152, 60, 68);
      }
      if (catEyesT > 0) {
        catEyesT = Math.max(0, catEyesT - 0.016);
        ctx.fillStyle = "#0e1218";
        ctx.fillRect(88, 212, 14, 7);
        ctx.fillStyle = "#f2d864";
        ctx.fillRect(90, 214, 2, 2);
        ctx.fillRect(96, 214, 2, 2);
      }
      if (capGlintT > 0) {
        capGlintT = Math.max(0, capGlintT - 0.016);
        ctx.fillStyle = "#f2f6fa";
        ctx.fillRect(78, 252, 3, 2);
        ctx.fillStyle = "#62f0de";
        ctx.fillRect(79, 251, 1, 1);
      }
      if (focusGlow > 0.01) {
        ctx.save();
        ctx.globalAlpha = focusGlow * 0.42;
        ctx.fillStyle = "#081018";
        ctx.fillRect(0, 0, VW, 130);
        ctx.fillRect(0, 232, VW, VH - 232);
        ctx.fillRect(0, 130, 152, 102);
        ctx.fillRect(328, 130, VW - 328, 102);
        ctx.restore();
      }
      if (showFlyer) {
        const fx = 286, fy = 92, fw = 116, fh = 68;
        ctx.fillStyle = "rgba(16,20,26,0.92)";
        ctx.fillRect(fx, fy, fw, fh);
        ctx.strokeStyle = "#c9a65a";
        ctx.strokeRect(fx + 0.5, fy + 0.5, fw - 1, fh - 1);
        ctx.fillStyle = "#e8dfc6";
        ctx.fillRect(fx + 4, fy + 4, fw - 8, fh - 18);
        drawPixelText(ctx, "TÁNCSTÚDIÓ", fx + 24, fy + 14, "#2c2228");
        drawPixelText(ctx, "19:00 · PÉNTEK", fx + 18, fy + 28, "#8e4246");
        for (let s = 0; s < 5; s++) {
          ctx.fillStyle = "#d8cfa8";
          ctx.fillRect(fx + 8 + s * 20, fy + fh - 12, 14, 10);
        }
      }
      if (fxBurst.length > 0) drawSparks(ctx, fxBurst);
    }
  });

  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 52, y: 248, flip: false, z: 22, blinkFrame: 10,
  });
  await engine.fadeTo(0, 0.65);

  const playEcho = async () => {
    echoDone = true;
    engine.motifs.add("glass_echo");
    sound.play("focus");
    bluem.setAnim([0, 1], 1.4);
    for (let i = 0; i < 68; i++) {
      await engine.nextFrame();
      const k = Math.sin((i / 67) * Math.PI);
      echoAlpha = k * 0.80;
      focusGlow = k;
    }
    echoAlpha = 0;
    focusGlow = 0;
  };

  const hotspots = [
    {
      x: 78, iy: 244, range: 26, done: false,
      onUse: async () => {
        sound.play("splash");
        capGlintT = 1.4;
        for (let i = 0; i < 12; i++) {
          fxBurst.push({ x: 76 + Math.random() * 12, y: 248, vx: (Math.random() - 0.5) * 44, vy: -24 - Math.random() * 28, grav: 90, life: 0.6, maxLife: 0.6, col: i % 2 === 0 ? "#8ef6ea" : "#e8f6ff", sz: i % 3 === 0 ? 2 : 1 });
        }
        await engine.wait(0.45);
      },
    },
    {
      x: 96, iy: 196, range: 28, done: false,
      onUse: async () => {
        shutterHits++;
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.2);
        sound.play("rattle");
        shutterShake = 0.28;
        if (shutterHits >= 2) {
          await engine.wait(0.25);
          sound.play("mew");
          catEyesT = 1.6;
          engine.motifs.add("shutter_cat");
        }
        await engine.wait(0.42);
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 240, iy: 184, range: 36, done: false,
      onUse: async () => {
        await playEcho();
        hotspots[2].done = true;
      },
    },
    {
      x: 368, iy: 190, range: 28, done: false,
      onUse: async () => {
        sound.play("click");
        showFlyer = true;
        engine.setHint("hint_next");
        await waitDismiss(engine, 2.2);
        showFlyer = false;
      },
    },
    {
      x: 412, iy: 196, range: 26, done: false,
      onUse: async () => {
        sound.play("knock");
        for (let i = 0; i < 14; i++) {
          fxBurst.push({ x: 398 + Math.random() * 24, y: 112 + Math.random() * 32, vx: -18 - Math.random() * 22, vy: 12 + Math.random() * 24, grav: 12, life: 1.5, maxLife: 1.5, col: i % 2 === 0 ? "#d49a42" : "#b8683c", sz: 2 });
        }
        await engine.wait(0.45);
      },
    },
    {
      x: 446, iy: 196, range: 28, done: false,
      onUse: async () => {
        await engine.fadeTo(1, 0.65);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, {
    minX: 28, maxX: 458, speed: 48, hotspots,
    autoCheck: (p) => {
      if (!echoDone && Math.abs(p.x - 240) < 16) {
        hotspots[2].done = true;
        playEcho();
      }
      return null;
    },
  });
}

// --- 3. Iroda · hétfő (7 tárgy + 4 kolléga: Marci 2-soros footer, ficus jegyzet, Nóra, Klára preset, Zsófi 30°C!) ---
export async function sceneIroda(engine, state) {
  engine.clearScene();
  engine.bg = "iroda";
  sound.setAmbient("office");
  engine.addFx("rain", [{ x: 376, y: 46, w: 100, h: 158 }], 18, ["rgba(182,208,224,0.34)"]);

  const marci = engine.addActor({ id: "marci", sheet: "kollegak", fw: 36, fh: 64, x: 148, y: 242, flip: true, z: 10 });
  marci.setTimeline([[0, 0.35, 0.14], [1, 0.18, 0.06], [0, 0.22, 0.08], [1, 0.16, 0.05], [0, 1.35, 0.55]]);
  const nora = engine.addActor({ id: "nora", sheet: "kollegak", fw: 36, fh: 64, x: 256, y: 242, flip: false, z: 10 });
  nora.setTimeline([[3, 1.1, 0.35], [4, 0.48, 0.15], [5, 0.65, 0.2], [4, 0.42, 0.12]]);
  const klara = engine.addActor({ id: "klara", sheet: "kollegak", fw: 36, fh: 64, x: 326, y: 242, flip: true, z: 10 });
  klara.setTimeline([[6, 1.8, 0.5], [7, 0.72, 0.15], [8, 1.25, 0.35], [6, 1.1, 0.4]]);
  const zsofi = engine.addActor({ id: "zsofi", sheet: "kollegak", fw: 36, fh: 64, x: 394, y: 242, flip: true, z: 10 });
  zsofi.setTimeline([[12, 1.3, 0.4], [13, 0.5, 0.15], [14, 0.9, 0.25], [13, 0.45, 0.12]]);
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 72, y: 244, flip: false, z: 22, blinkFrame: 10,
  });

  let marciInset = null;  // { stage: 0..2, row: 0..1, date: "2026-10-12", okFlash: 0 }
  let klaraInset = null;  // { mode: 0..1, t }
  let zsofiInset = null;  // { step: 0..1 }
  let liftReadoutT = 0;
  let plantNoteT = 0;
  let noraSlot = 0;
  let noraTimer = 0;
  let lastKlaraFrame = 6;
  const noraTimes = ["12:00", "12:17", "12:24", "12:26"];
  const leafBurst = [];

  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;

    // Lift LED readout
    if (liftReadoutT > 0) {
      liftReadoutT = Math.max(0, liftReadoutT - 0.016);
      ctx.fillStyle = "#161c24";
      ctx.fillRect(10, 146, 36, 12);
      ctx.fillStyle = "#f2b84c";
      ctx.fillRect(12, 159, 4, 4);
      drawPixelText(ctx, "4F→1F", 13, 149, "#f6d27a");
    }

    // Ficus sticky note
    if (plantNoteT > 0) {
      plantNoteT = Math.max(0, plantNoteT - 0.016);
      ctx.fillStyle = "#f2dc72";
      ctx.fillRect(198, 126, 62, 16);
      ctx.strokeStyle = "#8a7a36";
      ctx.strokeRect(198.5, 126.5, 61, 15);
      drawPixelText(ctx, "NE LOCSOLD", 202, 131, "#322b18");
    }

    // Live shifting schedule chip above Nora
    noraTimer += 0.016;
    if (noraSlot < 3 && noraTimer > 2.2) { noraTimer = 0; noraSlot = (noraSlot + 1) % 3; }
    const nx = Math.floor(nora.x - 16), ny = 166;
    ctx.fillStyle = "rgba(18,22,28,0.82)";
    ctx.fillRect(nx, ny, 32, 17);
    drawPixelText(ctx, noraTimes[noraSlot], nx + 4, ny + 2, noraSlot >= 2 ? "#f4c868" : "#cfd6d6");
    for (let i = 0; i < 3; i++) {
      ctx.fillStyle = i === Math.min(2, noraSlot) ? "#f4c868" : "#4b565e";
      ctx.fillRect(nx + 4 + i * 8, ny + 11, 6, 3);
    }

    if (klara.frame === 7 && lastKlaraFrame !== 7) {
      ctx.fillStyle = "rgba(255,244,196,0.34)";
      ctx.fillRect(Math.floor(klara.x - 20), 184, 14, 14);
    }
    lastKlaraFrame = klara.frame;

    // 1. Marci 2-row interactive inc_tool.html inset
    if (marciInset) {
      const w = 166, h = 98;
      const ix = 64, iy = 34;
      ctx.fillStyle = "rgba(14,18,24,0.94)";
      ctx.fillRect(ix, iy, w, h);
      ctx.strokeStyle = marciInset.stage === 2 ? "#a85c62" : "#6c767d";
      ctx.strokeRect(ix + 0.5, iy + 0.5, w - 1, h - 1);
      ctx.fillStyle = "#303840";
      ctx.fillRect(ix + 1, iy + 1, w - 2, 12);
      drawPixelText(ctx, "inc_tool.html", ix + 6, iy + 4, "#d0d8de");

      if (marciInset.stage === 2) {
        ctx.fillStyle = "#402228";
        ctx.fillRect(ix + 6, iy + 18, w - 12, 54);
        ctx.strokeStyle = "#b8646a";
        ctx.strokeRect(ix + 6.5, iy + 18.5, w - 13, 53);
        const m1 = "TAMPERED WITH";
        drawPixelText(ctx, m1, ix + Math.floor(w / 2 - measureText(m1) / 2), iy + 34, "#f0bcc0");
        const m2 = "LOCKED";
        drawPixelText(ctx, m2, ix + Math.floor(w / 2 - measureText(m2) / 2), iy + 48, "#cc989c");
      } else {
        ctx.fillStyle = "#202a32";
        ctx.fillRect(ix + 6, iy + 18, w - 12, 54);
        // Selectable Row 0: date field
        if (marciInset.row === 0) {
          ctx.fillStyle = "rgba(242,216,150,0.16)";
          ctx.fillRect(ix + 9, iy + 25, w - 18, 12);
        }
        drawPixelText(ctx, "date: " + marciInset.date, ix + 12, iy + 28, marciInset.okFlash > 0 ? "#8cf09a" : "#c8d6dc");
        if (marciInset.okFlash > 0) {
          marciInset.okFlash = Math.max(0, marciInset.okFlash - 0.016);
          drawPixelText(ctx, "OK", ix + w - 28, iy + 28, "#8cf09a");
        }
        ctx.fillStyle = "#34424a";
        ctx.fillRect(ix + 12, iy + 43, 118, 5);
        ctx.fillRect(ix + 12, iy + 54, 86, 5);
      }

      // Selectable Row 1: Footer strip
      ctx.fillStyle = marciInset.stage >= 1 ? "#4c2c34" : (marciInset.row === 1 ? "#3e3c34" : "#2c343c");
      ctx.fillRect(ix + 1, iy + h - 16, w - 2, 15);
      const foot = marciInset.stage === 0 ? "© Marci" : (marciInset.stage === 1 ? "Mar" : "___");
      drawPixelText(ctx, foot, ix + 8, iy + h - 11, marciInset.stage === 2 ? "#e88c92" : "#e2ba64");
      if (Math.floor(time * 4) % 2 === 0 && marciInset.stage < 2) {
        ctx.fillStyle = "#f2ecdc";
        ctx.fillRect(ix + 10 + measureText(foot), iy + h - 12, 1, 8);
      }
      if (marciInset.stage === 0 && marciInset.row === 1 && Math.floor(time * 3) % 2 === 0) {
        ctx.fillStyle = "#f2d896";
        ctx.fillRect(ix + w - 12, iy + h - 9, 4, 2);
      }
    }

    // 2. Klára phone card inset w/ SUNSET / PARIS preset toggle
    if (klaraInset) {
      klaraInset.t += 0.016;
      const w = 68, h = 86;
      const ix = 336, iy = 66;
      ctx.fillStyle = "#181c22";
      ctx.fillRect(ix, iy, w, h);
      ctx.strokeStyle = "#767e84";
      ctx.strokeRect(ix + 0.5, iy + 0.5, w - 1, h - 1);
      for (let y = 0; y < 66; y++) {
        const k = y / 66;
        ctx.fillStyle = klaraInset.mode === 0
          ? `rgb(${Math.round(238 - k * 54)},${Math.round(182 - k * 66)},${Math.round(104 - k * 50)})`
          : `rgb(${Math.round(92 - k * 34)},${Math.round(112 - k * 46)},${Math.round(168 - k * 44)})`;
        ctx.fillRect(ix + 4, iy + 5 + y, w - 8, 1);
      }
      ctx.fillStyle = klaraInset.mode === 0 ? "#fae4b2" : "#dce8ff";
      ctx.fillRect(ix + 18, iy + 18, 32, 30);
      ctx.fillStyle = "#3c2824";
      ctx.fillRect(ix + 21, iy + 20, 26, 40);
      ctx.fillStyle = "#eab88e";
      ctx.fillRect(ix + 25, iy + 24, 18, 22);
      ctx.fillStyle = "#2e2220";
      ctx.fillRect(ix + 29, iy + 32, 2, 2);
      ctx.fillRect(ix + 37, iy + 32, 2, 2);
      ctx.fillStyle = "#cf6c6e";
      ctx.fillRect(ix + 31, iy + 40, 6, 1);
      ctx.fillStyle = "#2c2224";
      ctx.fillRect(ix + 14, iy + 50, 40, 21);
      ctx.fillStyle = "#fff8dc";
      ctx.fillRect(ix + 12, iy + 12, 2, 2);
      ctx.fillRect(ix + 52, iy + 20, 2, 2);
      if (klaraInset.mode === 1) ctx.fillRect(ix + 46, iy + 10, 1, 1);
      const tag = klaraInset.mode === 0 ? "SUNSET" : "PARIS";
      drawPixelText(ctx, tag, ix + Math.floor(w / 2 - measureText(tag) / 2), iy + h - 11, "#e8e4d4");
    }

    // 3. Zsófi AI chat inset (dynamically sized, uses '>' and '°' glyphs — ZERO '?'!)
    if (zsofiInset) {
      const q = engine.t("i_zsofi_q");
      const w = Math.max(152, measureText(q) + 16);
      const h = 58;
      const ix = Math.min(VW - 6 - w, 304);
      const iy = 86;
      ctx.fillStyle = "rgba(14,20,26,0.94)";
      ctx.fillRect(ix, iy, w, h);
      ctx.strokeStyle = "#48b6ae";
      ctx.strokeRect(ix + 0.5, iy + 0.5, w - 1, h - 1);
      drawPixelText(ctx, q, ix + 8, iy + 10, "#9ad8d4");
      if (zsofiInset.step >= 1) {
        ctx.fillStyle = "rgba(72,182,174,0.18)";
        ctx.fillRect(ix + 8, iy + 28, 42, 16);
        drawPixelText(ctx, engine.t("i_zsofi_a"), ix + 16, iy + 33, "#f2f8f6");
      } else {
        drawPixelText(ctx, "…", ix + 8, iy + 32, "#7ab6b2");
      }
    }

    if (leafBurst.length > 0) drawSparks(ctx, leafBurst);
  });

  await engine.fadeTo(0, 0.7);

  const hotspots = [
    {
      x: 26, iy: 162, range: 26, done: false,
      onUse: async () => {
        sound.play("ding");
        liftReadoutT = 2.0;
        await engine.wait(0.35);
      },
    },
    {
      x: 148, iy: 172, range: 30, done: false,
      onUse: async () => {
        marci.flip = bluem.x < marci.x;
        marci.setAnim([0], 1);
        marciInset = { stage: 0, row: 1, date: "2026-10-12", okFlash: 0 };
        engine.setHint("hint_next");
        engine.clearPendingActions();
        let wt = 0;
        let locked = false;
        while (!locked && wt < 2.4) {
          const dt = await engine.nextFrame();
          wt += dt;
          if (engine.input.consumeUp()) { marciInset.row = 0; sound.play("clink"); wt = 0; }
          if (engine.input.consumeDown()) { marciInset.row = 1; sound.play("clink"); wt = 0; }
          const click = engine.input.consumeClick();
          const act = engine.input.consumeAction();
          if (click || act) {
            const pickRow = click ? (click.y < 104 ? 0 : 1) : marciInset.row;
            if (pickRow === 0 && marciInset.date === "2026-10-12") {
              marciInset.date = "2026-10-19";
              marciInset.okFlash = 0.8;
              sound.play("click");
              marciInset.row = 1;
              wt = 0;
            } else {
              locked = true;
            }
          }
        }
        engine.setHint("");
        marciInset.stage = 1;
        sound.play("click");
        await engine.wait(0.5);
        marciInset.stage = 2;
        marci.setAnim([2], 1);
        sound.play("beep");
        engine.motifs.add("footer");
        await engine.wait(0.95);

        await engine.say(marci, "i_marci_1");
        const out = await runTimingBeat(engine, {
          steps: [
            { type: "speak", actor: marci, key: "i_marci_2", hold: 0.7 },
            { type: "pause", sec: 1.8 },
            { type: "speak", actor: marci, key: "i_marci_3", hold: 0.6 },
            { type: "pause", sec: 1.2 },
            { type: "speak", actor: marci, key: "i_marci_4", hold: 0.7 },
          ],
          bluem,
          interruptKey: "i_marci_b_sharp",
          mode: "adult",
        });
        state.officeOutcome = out;
        if (out === "spoke") {
          await engine.say(bluem, "i_marci_b_pause");
          await engine.say(marci, "i_marci_after_ok");
        } else if (out === "sharp") {
          await engine.say(marci, "i_marci_reply_sharp");
          await engine.say(bluem, "i_marci_after_sharp");
        } else {
          await engine.say(marci, "i_marci_after_silent");
        }
        marciInset = null;
        marci.setTimeline([[0, 0.35, 0.14], [1, 0.18, 0.06], [0, 1.35, 0.55]]);
        hotspots[1].done = true;
      },
    },
    {
      x: 222, iy: 168, range: 26, done: false,
      onUse: async () => {
        sound.play("bag");
        plantNoteT = 2.4;
        for (let i = 0; i < 8; i++) {
          leafBurst.push({ x: 250 + Math.random() * 14, y: 152 + Math.random() * 16, vx: (Math.random() - 0.5) * 18, vy: -8 - Math.random() * 10, grav: 28, life: 0.9, maxLife: 0.9, col: "#44aa6a", sz: 2 });
        }
        await engine.wait(0.45);
      },
    },
    {
      x: 256, iy: 170, range: 28, done: false,
      onUse: async () => {
        nora.flip = bluem.x < nora.x;
        sound.play("click");
        noraSlot = 2;
        await engine.say(nora, "i_nora_1");
        await engine.say(bluem, "i_nora_b");
        noraSlot = 3;
        sound.play("beep");
        await engine.say(nora, "i_nora_2");
        hotspots[3].done = true;
      },
    },
    {
      x: 326, iy: 174, range: 28, done: false,
      onUse: async () => {
        klara.flip = bluem.x < klara.x;
        klara.setAnim([7], 1);
        sound.play("shutter");
        klaraInset = { mode: 0, t: 0 };
        await engine.wait(0.7);
        klaraInset.mode = 1;
        sound.play("shutter");
        await engine.wait(0.55);
        await engine.say(klara, "i_klara_1");
        await engine.say(bluem, "i_klara_b");
        await engine.say(klara, "i_klara_2");
        klaraInset = null;
        klara.setTimeline([[6, 1.8, 0.5], [7, 0.72, 0.15], [8, 1.25, 0.35]]);
        hotspots[4].done = true;
      },
    },
    {
      x: 394, iy: 172, range: 28, done: false,
      onUse: async () => {
        zsofi.flip = bluem.x < zsofi.x;
        zsofi.setAnim([13], 1);
        zsofiInset = { step: 0 };
        sound.play("click");
        await engine.wait(0.75);
        zsofiInset.step = 1;
        zsofi.setAnim([14], 1);
        sound.play("ding");
        engine.motifs.add("zsofi_ai");
        await engine.wait(0.95);
        await engine.say(zsofi, "i_zsofi_1");
        await engine.say(bluem, "i_zsofi_b");
        await engine.say(zsofi, "i_zsofi_2");
        zsofiInset = null;
        zsofi.setTimeline([[12, 1.3, 0.4], [13, 0.5, 0.15], [14, 0.9, 0.25]]);
        hotspots[5].done = true;
      },
    },
    {
      x: 452, iy: 186, range: 26, done: false,
      onUse: async () => {
        await engine.fadeTo(1, 0.7);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 30, maxX: 458, speed: 46, hotspots });
}

// --- 4. Kantin · ebéd (kattintható pohár + ablaklomb + 4 falat -> koncentrikus vízgyűrű áttűnés) ---
export async function sceneKantin(engine) {
  engine.clearScene();
  engine.bg = "kantin";
  engine.fg = "kantin_asztal";
  sound.setAmbient("canteen");
  const leafLayer = engine.addFx("leaf", [{ x: 10, y: 50, w: 460, h: 140 }], 8, ["#b49658", "#8e784c", "#c8ab6c"]);

  const bluem = engine.addActor({
    id: "bluem_ul", sheet: "bluem_ul", fw: 36, fh: 38,
    x: 214, y: 207, footOff: 1, frames: [0], z: 10, shadow: false,
  });

  let causticVal = 0;
  let rippleT = 0;
  let glassPulse = 0;
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    engine._drawCaustics(ctx, Math.min(1, causticVal + glassPulse * 0.45), time);
    if (glassPulse > 0) glassPulse = Math.max(0, glassPulse - 0.025);
    if (rippleT > 0) {
      const cx = 224, cy = 214, maxR = 340, r = rippleT * maxR;
      ctx.save();
      ctx.globalAlpha = Math.min(1, rippleT * 1.15);
      ctx.fillStyle = "#183038";
      ctx.beginPath();
      ctx.arc(cx, cy, r, 0, Math.PI * 2);
      ctx.fill();
      for (let k = 0; k < 3; k++) {
        const rr = Math.floor(r - k * 22);
        if (rr > 6) {
          ctx.strokeStyle = k === 0 ? "rgba(148,238,224,0.68)" : "rgba(116,196,204,0.34)";
          ctx.lineWidth = 2;
          ctx.beginPath();
          ctx.arc(cx, cy, rr, 0, Math.PI * 2);
          ctx.stroke();
        }
      }
      ctx.restore();
    }
  });

  await engine.fadeTo(0, 0.75);
  engine.setHint("hint_kantin");
  engine.clearPendingActions();

  for (let i = 0; i < 4; i++) {
    const startC = causticVal;
    const targetC = (i + 1) / 4;
    let waitT = 0;
    const fallback = i === 0 ? 4.8 : 4.2;
    while (waitT < fallback) {
      const dt = await engine.nextFrame();
      waitT += dt;
      causticVal = Math.max(causticVal, startC + (targetC - startC) * Math.min(0.45, waitT / fallback));
      const clk = engine.input.consumeClick();
      if (clk) {
        if (clk.x >= 268 && clk.x <= 292 && clk.y >= 198 && clk.y <= 226) {
          sound.play("clink");
          glassPulse = 1.0;
          continue;
        }
        if (clk.y < 180) {
          // Swirl autumn leaves across glass
          for (const lf of leafLayer.items) { lf.vx += 32; }
          sound.play("spray");
          continue;
        }
        break;
      }
      if (engine.input.consumeAction()) break;
    }
    if (i === 0) engine.setHint("");
    causticVal = targetC;
    bluem.frame = 1;
    await engine.wait(0.12);
    bluem.frame = 2;
    sound.play("crunch");
    await engine.wait(0.28);
    if (i < 3) {
      bluem.frame = 1;
      await engine.wait(0.12);
      bluem.frame = 0;
    }
  }

  sound.setAmbient("rain");
  let rt = 0;
  while (rt < 1.25) {
    rt += await engine.nextFrame();
    rippleT = Math.min(1, rt / 1.25);
  }
}

// --- 5. Átcsúszás · játszható esős 1988-as autóút (gáz + ↑ duda + ↓ ablaktörlő + Ö3 rádió!) ---
export async function sceneAtcsuszas(engine) {
  engine.clearScene();
  engine.bg = "auto_taj";
  sound.setAmbient("motor");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: VH }], 64, ["rgba(186,214,228,0.34)", "rgba(220,236,244,0.20)"]);
  engine.addFx("splash", [{ x: 0, y: 222, w: VW, h: 36 }], 14, ["#b6ced8", "#e87872"]);

  let dist = 0;
  let carSpeed = 0.78;
  let wiperPhase = 0;
  let lastWipe = -1;
  let roadOff = 0;
  let treeOff = 0;
  let wheelT = 0;
  let honkFlareT = 0;
  let radioPlayed = false;
  const totalDist = 100;

  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    for (let i = 0; i < 4; i++) {
      const px = Math.floor(((i * 150 - treeOff * 1.15) % 600 + 600) % 600) - 40;
      ctx.fillStyle = "#c8d0d2";
      ctx.fillRect(px, 193, 2, 9);
      ctx.fillStyle = "#1c242c";
      ctx.fillRect(px, 195, 2, 2);
      ctx.fillStyle = "#e87872";
      ctx.fillRect(px, 196, 1, 1);
    }
    for (let i = 0; i < 2; i++) {
      const fx = Math.floor(((i * 320 - roadOff * 1.35) % 640 + 640) % 640) - 30;
      ctx.fillStyle = "rgba(24,32,40,0.72)";
      ctx.fillRect(fx, 240, 3, 18);
      ctx.fillStyle = "rgba(232,238,240,0.72)";
      ctx.fillRect(fx, 244, 3, 2);
    }

    ctx.fillStyle = "rgba(184,202,212,0.52)";
    for (let i = 0; i < 10; i++) {
      const sx = Math.floor(((i * 58 - roadOff) % 580 + 580) % 580) - 40;
      ctx.fillRect(sx, 217, 24, 2);
      ctx.fillRect(sx + 10, 246, 30, 1);
    }

    ctx.fillStyle = "rgba(220,228,232,0.55)";
    for (const wx of [172, 326]) {
      ctx.fillRect(wx + Math.round(Math.cos(wheelT) * 5), 214 + Math.round(Math.sin(wheelT) * 5), 2, 2);
      ctx.fillRect(wx + Math.round(Math.cos(wheelT + Math.PI) * 5), 214 + Math.round(Math.sin(wheelT + Math.PI) * 5), 2, 2);
    }

    ctx.fillStyle = `rgba(242,84,84,${(0.16 + 0.08 * Math.sin(time * 5.2)).toFixed(2)})`;
    ctx.fillRect(104, 192, 12, 12);

    if (honkFlareT > 0) {
      honkFlareT = Math.max(0, honkFlareT - 0.016);
      ctx.fillStyle = `rgba(255,232,162,${(honkFlareT * 0.55).toFixed(2)})`;
      ctx.beginPath();
      ctx.moveTo(356, 206);
      ctx.lineTo(476, 182);
      ctx.lineTo(476, 236);
      ctx.closePath();
      ctx.fill();
    }

    // Vintage FM radio dial glow mid-drive ("Ö3 · 89.2")
    if (dist > 34 && dist < 58) {
      ctx.fillStyle = "rgba(12,20,18,0.78)";
      ctx.fillRect(14, 14, 62, 14);
      ctx.strokeStyle = "#4c8a68";
      ctx.strokeRect(14.5, 14.5, 61, 13);
      drawPixelText(ctx, "Ö3 · 89.2", 20, 18, "#8cf0b2");
    }

    if (dist > 58 && dist < 96) {
      const signX = Math.floor(VW + 30 - ((dist - 58) / 38) * (VW + 120));
      ctx.fillStyle = "#223430";
      ctx.fillRect(signX + 38, 128, 3, 72);
      ctx.fillStyle = "#22463a";
      ctx.fillRect(signX, 108, 82, 22);
      ctx.strokeStyle = "#d8e0d4";
      ctx.strokeRect(signX + 0.5, 108.5, 81, 21);
      drawPixelText(ctx, "OBERPULLENDORF", signX + 5, 113, "#eaece4");
      drawPixelText(ctx, "← H   |   A →", signX + 12, 122, "#c6d2c8");
    }

    const wp = Math.sin(wiperPhase);
    const bladeAng = -Math.PI * 0.85 + (wp * 0.5 + 0.5) * Math.PI * 0.7;
    const pivotX = VW * 0.5, pivotY = VH + 18;
    const tipX = pivotX + Math.cos(bladeAng) * 320;
    const tipY = pivotY + Math.sin(bladeAng) * 265;
    ctx.save();
    ctx.strokeStyle = "rgba(18,26,34,0.44)";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.moveTo(pivotX, pivotY);
    ctx.lineTo(tipX, tipY);
    ctx.stroke();
    ctx.strokeStyle = "rgba(198,224,234,0.16)";
    ctx.lineWidth = 10;
    ctx.beginPath();
    ctx.moveTo(pivotX, pivotY);
    ctx.lineTo(tipX, tipY);
    ctx.stroke();
    ctx.restore();
  });

  engine.fade = 0.2;
  engine.fadeColor = "#183038";
  engine.fadeTo(0, 0.45, "#183038");
  engine.setHint("hint_drive");

  while (dist < totalDist) {
    const dt = await engine.nextFrame();
    if (engine.input.consumeUp()) { sound.play("honk"); honkFlareT = 0.45; }
    if (engine.input.consumeDown()) { sound.play("wiper"); wiperPhase += Math.PI * 0.9; }
    const holding = engine.input.holdingDrive();
    const targetSpd = holding ? 2.55 : 0.72;
    carSpeed += (targetSpd - carSpeed) * Math.min(1, dt * 3.8);
    sound.setMotorSpeed(carSpeed);

    dist += carSpeed * 16.5 * dt;
    roadOff += carSpeed * 145 * dt;
    treeOff += carSpeed * 58 * dt;
    wheelT += carSpeed * 9.0 * dt;

    if (!radioPlayed && dist > 35) {
      radioPlayed = true;
      sound.play("radio");
    }

    wiperPhase += dt * (1.7 + carSpeed * 0.42);
    const cycle = Math.floor(wiperPhase / Math.PI);
    if (cycle !== lastWipe) {
      lastWipe = cycle;
      if (cycle > 0) sound.play("wiper");
    }
  }

  engine.setHint("");
  sound.play("wiper");
  await engine.fadeTo(1, 0.75, "#142028");
}

// --- 6. FLIDA, Oberpullendorf, 1988 (7 tárgy + 5-slot teszter-pult!) ---
export async function sceneFlida(engine) {
  engine.clearScene();
  engine.bg = "flida";
  sound.setAmbient("mall");
  engine.addFx("rain", [{ x: 6, y: 20, w: 108, h: 200 }], 24, ["rgba(196,220,236,0.38)"]);

  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 36, fh: 64, x: 146, y: 244, z: 10 });
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44,
    x: 112, y: 248, z: 22, blinkFrame: 8,
  });

  const scent = [];
  let fogPuff = 0;
  let fogKind = 0; // 0 spiral, 1 cat face, 2 sun
  let basketHop = 0;
  let tray = null; // { sel: 0..4, msg: "", sealedTries: 0, wobble: -1, lidPop: 0 }

  const JARS = [
    { label: "Tagescreme", kind: "box", col: "#d25a62", cap: "#f0e2c4", sealed: true },
    { label: "Nachtcreme", kind: "jar", col: "#e4dcd0", cap: "#f2ece0", sealed: false, askew: true },
    { label: "Handcreme", kind: "bottle", col: "#44a87e", cap: "#d8b464", sealed: true },
    { label: "Balsam", kind: "jar", col: "#d89c3c", cap: "#4c3c30", sealed: true },
  ];

  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front") return;

    if (fogPuff > 0.01) {
      fogPuff = Math.max(0, fogPuff - 0.007);
      ctx.save();
      ctx.globalAlpha = Math.min(0.68, fogPuff);
      ctx.fillStyle = "#e4eef2";
      ctx.fillRect(46, 174, 22, 16);
      ctx.fillRect(49, 171, 16, 22);
      ctx.fillStyle = "#688298";
      if (fogKind === 0) {
        ctx.fillRect(54, 179, 5, 1); ctx.fillRect(59, 180, 1, 5); ctx.fillRect(54, 185, 5, 1); ctx.fillRect(53, 182, 1, 3);
      } else if (fogKind === 1) {
        ctx.fillRect(53, 179, 2, 2); ctx.fillRect(59, 179, 2, 2); ctx.fillRect(56, 183, 2, 2);
        ctx.fillRect(52, 176, 2, 2); ctx.fillRect(60, 176, 2, 2);
      } else {
        ctx.fillRect(55, 179, 4, 4);
        ctx.fillRect(56, 176, 2, 1); ctx.fillRect(56, 185, 2, 1); ctx.fillRect(52, 180, 1, 2); ctx.fillRect(61, 180, 1, 2);
      }
      ctx.restore();
    }

    if (basketHop > 0) {
      basketHop = Math.max(0, basketHop - 0.06);
      ctx.fillStyle = "#c87848";
      ctx.fillRect(132, Math.floor(218 - Math.sin(basketHop * Math.PI) * 5), 14, 10);
      ctx.fillStyle = "#e6a468";
      ctx.fillRect(133, Math.floor(219 - Math.sin(basketHop * Math.PI) * 5), 12, 2);
    }

    if (scent.length > 0) drawSparks(ctx, scent);

    if (tray) {
      const tx = 86, ty = 58, tw = 308, th = 142;
      ctx.fillStyle = "rgba(18,22,28,0.92)";
      ctx.fillRect(tx, ty, tw, th);
      ctx.strokeStyle = "#8e8268";
      ctx.strokeRect(tx + 0.5, ty + 0.5, tw - 1, th - 1);
      ctx.fillStyle = "#3a322c";
      ctx.fillRect(tx + 2, ty + 92, tw - 4, 48);
      ctx.fillStyle = "#52463c";
      ctx.fillRect(tx + 2, ty + 92, tw - 4, 2);

      // Slot 4: cropped "Tester →" card
      const cardSel = tray.sel === 4;
      ctx.fillStyle = cardSel ? "#68563a" : "#483f38";
      ctx.fillRect(tx + tw - 56, ty + 8, 54, 14);
      if (cardSel) {
        ctx.strokeStyle = "#f2d896";
        ctx.strokeRect(tx + tw - 56.5, ty + 7.5, 55, 15);
      }
      drawPixelText(ctx, "Tester →", tx + tw - 50, ty + 12, cardSel ? "#fff2c8" : "#cbb888");

      for (let i = 0; i < JARS.length; i++) {
        const j = JARS[i];
        const jx = tx + 44 + i * 68;
        const jy = ty + 86;
        const isSel = i === tray.sel;
        const wob = tray.wobble === i ? Math.round(Math.sin(_t * 40) * 2) : 0;
        if (isSel) {
          ctx.fillStyle = "rgba(244,218,144,0.14)";
          ctx.fillRect(jx - 26, ty + 28, 52, 92);
          ctx.strokeStyle = "#f2d896";
          ctx.strokeRect(jx - 26.5, ty + 28.5, 53, 91);
        }
        ctx.fillStyle = "rgba(14,12,10,0.45)";
        ctx.fillRect(jx - 16, jy + 10, 32, 4);

        const cx = jx + wob;
        if (j.kind === "box") {
          ctx.fillStyle = j.col;
          ctx.fillRect(cx - 14, jy - 28, 28, 38);
          ctx.fillStyle = j.cap;
          ctx.fillRect(cx - 14, jy - 28, 28, 8);
          ctx.fillStyle = "#e8c86c";
          ctx.fillRect(cx - 15, jy - 12, 30, 3);
        } else if (j.kind === "bottle") {
          ctx.fillStyle = j.col;
          ctx.fillRect(cx - 10, jy - 24, 20, 34);
          ctx.fillRect(cx - 6, jy - 34, 12, 10);
          ctx.fillStyle = j.cap;
          ctx.fillRect(cx - 7, jy - 38, 14, 6);
          ctx.fillRect(cx - 6, jy - 24, 12, 2);
          ctx.fillStyle = "rgba(255,255,255,0.28)";
          ctx.fillRect(cx - 7, jy - 20, 2, 24);
        } else {
          ctx.fillStyle = j.col;
          ctx.fillRect(cx - 14, jy - 16, 28, 26);
          ctx.fillStyle = "rgba(255,255,255,0.24)";
          ctx.fillRect(cx - 11, jy - 12, 3, 18);
          const capShift = j.askew ? 2 : 0;
          const popY = j.askew ? -tray.lidPop : 0;
          ctx.fillStyle = j.cap;
          ctx.fillRect(cx - 15 + capShift, jy - 24 + popY, 30, 9);
          if (j.askew) {
            ctx.fillStyle = "#2a221c";
            ctx.fillRect(cx - 14, jy - 16, 12, 2);
            ctx.fillStyle = "rgba(255,232,210,0.65)";
            ctx.fillRect(cx + 4, jy - 21 + popY, 5, 3);
          } else {
            ctx.fillStyle = "#d86464";
            ctx.fillRect(cx + 4, jy - 11, 8, 5);
          }
        }
        drawPixelText(ctx, j.label, jx - Math.floor(measureText(j.label) / 2), ty + 104, isSel ? "#f8f0dc" : "#c8c0b4");
      }

      if (tray.msg) {
        drawPixelText(ctx, tray.msg, tx + Math.floor(tw / 2 - measureText(tray.msg) / 2), ty + 122, "#e8c882");
      }
    }
  });

  await engine.fadeTo(0, 0.7);

  const momWalk = (async () => {
    await engine.wait(0.25);
    await engine.walkTo(anyu, 392, 48, [0, 1], [2, 3, 4, 3]);
    anyu.flip = false;
    engine.sayHandle(anyu, "f_a1", { auto: 1.7 });
  })();

  const shelfUse = async (x, plaqueKey, color, sneeze = false) => {
    sound.play("spray");
    for (let i = 0; i < 12; i++) {
      scent.push({ x: x + (Math.random() - 0.5) * 18, y: 170 + Math.random() * 10, vx: (Math.random() - 0.5) * 12, vy: -10 - Math.random() * 12, life: 0.9 + Math.random() * 0.5, maxLife: 1.35, col: color, sz: i % 3 === 0 ? 2 : 1 });
    }
    await engine.say(null, plaqueKey, { plaque: true, anchor: { x, y: 122 }, auto: 1.35, draft: false });
    if (sneeze) {
      sound.play("spray");
      await engine.say(bluem, "f_sneeze", { auto: 0.7, draft: false });
    }
  };

  let guardTriggered = false;
  const hotspots = [
    {
      x: 56, iy: 186, range: 28, done: false,
      onUse: async () => {
        fogPuff = 0.95;
        fogKind = (fogKind + 1) % 3;
        await engine.wait(0.55);
      },
    },
    {
      x: 138, iy: 208, range: 24, done: false,
      onUse: async () => {
        sound.play("click");
        basketHop = 1.0;
        await engine.wait(0.32);
      },
    },
    { x: 196, iy: 174, range: 24, done: false, onUse: async () => shelfUse(196, "f_c1", "#f4889a") },
    { x: 246, iy: 174, range: 24, done: false, onUse: async () => shelfUse(246, "f_c2", "#f4d678") },
    { x: 298, iy: 174, range: 24, done: false, onUse: async () => shelfUse(298, "f_c3", "#d8e4f0", true) },
    {
      x: 358, iy: 172, range: 22, done: false,
      onUse: async () => {
        sound.play("focus");
        for (let i = 0; i < 10; i++) {
          scent.push({ x: 360 + (Math.random() - 0.5) * 8, y: 164, vx: (Math.random() - 0.5) * 18, vy: -14 - Math.random() * 10, life: 0.9, maxLife: 0.9, col: i % 2 === 0 ? "#88b4ff" : "#f6e4a8", sz: 1 });
        }
        await engine.wait(0.45);
      },
    },
    {
      x: 382, iy: 184, range: 30, done: false,
      onUse: async () => {
        if (guardTriggered) return;
        guardTriggered = true;
        await momWalk;
        await engine.walkTo(bluem, 366, 36);
        bluem.flip = false;
        await engine.say(anyu, "f_a2");

        tray = { sel: 1, msg: "", sealedTries: 0, wobble: -1, lidPop: 0 };
        engine.setHint("hint_flida_tray");
        engine.clearPendingActions();
        let picked = false;
        while (!picked) {
          await engine.nextFrame();
          if (engine.input.consumeLeft()) { tray.sel = (tray.sel + 4) % 5; sound.play("clink"); }
          if (engine.input.consumeRight()) { tray.sel = (tray.sel + 1) % 5; sound.play("clink"); }
          const click = engine.input.consumeClick();
          let choose = false;
          if (click) {
            for (let i = 0; i < 4; i++) {
              const jx = 86 + 44 + i * 68;
              if (click.x >= jx - 28 && click.x <= jx + 28 && click.y >= 84 && click.y <= 184) {
                tray.sel = i;
                choose = true;
                break;
              }
            }
            if (!choose && click.x > 330 && click.y < 86) {
              tray.sel = 4;
              choose = true;
            }
          } else if (engine.input.consumeAction()) {
            choose = true;
          }
          if (!choose) continue;
          if (tray.sel === 4) {
            // Player spotted "Tester →", but Mom already popped Jar 2 ("Hopp…")!
            tray.sel = 1;
            tray.lidPop = 4;
            tray.msg = engine.t("f_oops");
            sound.play("click");
            engine.motifs.add("flida_jar");
            picked = true;
          } else if (JARS[tray.sel].sealed && tray.sealedTries === 0) {
            tray.sealedTries++;
            tray.wobble = tray.sel;
            sound.play("clink");
            tray.msg = engine.t("f_sealed");
            setTimeout(() => { if (tray) tray.wobble = -1; }, 260);
          } else {
            tray.lidPop = 4;
            sound.play("click");
            engine.motifs.add("flida_jar");
            picked = true;
          }
        }
        engine.setHint("");
        await engine.wait(0.45);
        tray = null;

        anyu.setAnim([5], 1);
        await engine.wait(0.35);
        sound.play("click");
        await engine.wait(0.4);

        const or = engine.addActor({ id: "or", sheet: "or", fw: 36, fh: 64, x: -18, y: 244, z: 16 });
        await engine.walkTo(or, 326, 50, [0, 1], [2, 3, 4, 3]);
        or.flip = false;
        or.setAnim([5], 1);
        bluem.flip = true;
        await engine.say(or, "f_o1", { foreign: true, draft: false });
        or.setAnim([0, 1], 1.4);
        anyu.setAnim([0, 1], 1.4);
        anyu.flip = true;
        await engine.say(anyu, "f_a4", { foreign: true, draft: false });
        await engine.say(or, "f_o2", { foreign: true, draft: false });
        bluem.flip = false;
        await engine.say(anyu, "f_a5", { foreign: true, draft: false });
        bluem.flip = true;
        await engine.say(or, "f_o3", { foreign: true, draft: false });
        await engine.wait(0.8);
        await engine.fadeTo(1, 0.8);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 30, maxX: 400, speed: 38, hotspots });
}

// --- 7. Óvoda, 1988 (előjáték: fakockák, radiátor, vitorlás jelem, biciklis gyerek -> körjáték!) ---
export async function sceneOvi(engine, state) {
  engine.clearScene();
  engine.bg = "ovi";
  sound.setAmbient("clock");
  engine.addFx("leaf", [{ x: 102, y: 50, w: 68, h: 80 }, { x: 306, y: 50, w: 68, h: 80 }], 6, ["#c89c4c", "#a47e3e", "#e0bc6c"]);

  const ovono = engine.addActor({ id: "ovono", sheet: "ovono", fw: 36, fh: 64, x: 132, y: 246, z: 10, blinkFrame: 2 });
  const a = engine.addActor({ id: "oa", sheet: "ovisok", fw: 28, fh: 44, x: 186, y: 250, flip: true, frames: [0, 1], z: 12 });
  const b = engine.addActor({ id: "ob", sheet: "ovisok", fw: 28, fh: 44, x: 224, y: 246, flip: true, frames: [2, 3], z: 11 });
  const c = engine.addActor({ id: "oc", sheet: "ovisok", fw: 28, fh: 44, x: 316, y: 248, flip: true, frames: [4, 5], z: 12 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44, x: 366, y: 250, flip: true, z: 22, blinkFrame: 8 });

  let blockState = 0; // 0 normal, 1 extra stacked, 2 toppled!
  let heatT = 0;
  let showCubby = false;
  const debris = [];

  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front") return;
    if (blockState === 1) {
      ctx.fillStyle = "#c89c66";
      ctx.fillRect(422, 182, 8, 8);
      ctx.strokeStyle = "#5c4228";
      ctx.strokeRect(422.5, 182.5, 7, 7);
    }
    if (heatT > 0) {
      heatT = Math.max(0, heatT - 0.016);
      ctx.fillStyle = "rgba(255,232,188,0.42)";
      for (let i = 0; i < 6; i++) {
        const y = Math.floor(156 + ((i * 7 - _t * 18) % 24 + 24) % 24);
        ctx.fillRect(322 + i * 7, y, 2, 1);
      }
    }
    if (showCubby) {
      // Crisp 34x34 wooden cubby emblem: blue sailboat on waves (Sea Garden nod!)
      const cx = 194, cy = 104;
      ctx.fillStyle = "#3a2e24";
      ctx.fillRect(cx, cy, 34, 34);
      ctx.fillStyle = "#e8dfc6";
      ctx.fillRect(cx + 3, cy + 3, 28, 28);
      // Waves
      ctx.fillStyle = "#4896b8";
      ctx.fillRect(cx + 5, cy + 23, 24, 6);
      ctx.fillStyle = "#8cd4ec";
      ctx.fillRect(cx + 7, cy + 24, 6, 1);
      ctx.fillRect(cx + 18, cy + 25, 6, 1);
      // Boat hull + mast + sail
      ctx.fillStyle = "#98503c";
      ctx.fillRect(cx + 10, cy + 20, 14, 4);
      ctx.fillStyle = "#5c422c";
      ctx.fillRect(cx + 16, cy + 9, 2, 11);
      ctx.fillStyle = "#4482c8";
      ctx.beginPath();
      ctx.moveTo(cx + 18, cy + 10);
      ctx.lineTo(cx + 25, cy + 18);
      ctx.lineTo(cx + 18, cy + 18);
      ctx.closePath();
      ctx.fill();
    }
    if (debris.length > 0) drawSparks(ctx, debris);
  });

  await engine.fadeTo(0, 0.7);

  // Brief warm-up exploration before circle time starts!
  const hotspots = [
    {
      x: 416, iy: 192, range: 30, done: false,
      onUse: async () => {
        if (blockState === 0) {
          blockState = 1;
          sound.play("knock");
        } else {
          blockState = 2;
          sound.play("tumble");
          engine.motifs.add("ovi_blocks");
          for (let i = 0; i < 8; i++) {
            debris.push({ x: 422 + Math.random() * 8, y: 186, vx: (Math.random() - 0.5) * 44, vy: -26 - Math.random() * 18, grav: 110, life: 0.7, maxLife: 0.7, col: i % 2 === 0 ? "#c89c66" : "#9c6c44", sz: 4 });
          }
          hotspots[0].done = true;
        }
        await engine.wait(0.35);
      },
    },
    {
      x: 344, iy: 196, range: 26, done: false,
      onUse: async () => {
        sound.play("rattle");
        heatT = 1.6;
        await engine.wait(0.35);
      },
    },
    {
      x: 210, iy: 162, range: 26, done: false,
      onUse: async () => {
        sound.play("click");
        showCubby = true;
        engine.setHint("hint_next");
        await waitDismiss(engine, 1.8);
        showCubby = false;
      },
    },
    {
      x: 186, iy: 204, range: 24, done: false,
      onUse: async () => {
        await engine.say(a, "o_kid_bike");
        await engine.say(bluem, "o_kid_b");
        hotspots[3].done = true;
      },
    },
    {
      x: 146, iy: 184, range: 36, done: false,
      onUse: async () => "__exit__",
    },
  ];

  await explore(engine, bluem, { minX: 118, maxX: 432, speed: 40, hotspots });

  // Move Bluem into her circle spot smoothly and run circle dialogue + timing beat
  await engine.walkTo(bluem, 274, 42);
  bluem.flip = true;
  await engine.wait(0.35);
  await engine.say(ovono, "o_1");
  await engine.say(a, "o_2");
  await engine.say(ovono, "o_3");
  await engine.say(bluem, "o_4");
  await engine.say(bluem, "o_5");
  b.flip = false;
  await engine.say(b, "o_6");
  await engine.say(bluem, "o_7");
  c.flip = true;
  await engine.say(c, "o_8");
  a.flip = false;
  b.flip = false;

  const out = await runTimingBeat(engine, {
    steps: [
      { type: "speak", actor: b, key: "o_z1", hold: 0.55 },
      { type: "pause", sec: 1.9 },
      { type: "speak", actor: a, key: "o_z2", hold: 0.45 },
      { type: "speak", actor: c, key: "o_z3", hold: 0.5 },
      { type: "pause", sec: 1.35 },
      { type: "speak", actor: b, key: "o_z4", hold: 0.45 },
      { type: "speak", actor: ovono, key: "o_z5", hold: 0.5 },
      { type: "pause", sec: 0.95 },
      { type: "speak", actor: c, key: "o_z6", hold: 0.75 },
    ],
    bluem,
    interruptKey: "o_nem",
    mode: "child",
  });

  if (out === "spoke") {
    state.resolution = 1;
    await engine.say(bluem, "o_jo1");
    await engine.say(bluem, "o_jo2");
    a.flip = true;
    b.flip = true;
    await engine.say(ovono, "o_jo3");
  } else {
    await engine.say(ovono, "o_rossz");
  }
  await engine.wait(0.75);
  await engine.fadeTo(1, 0.8);
  return out === "spoke";
}

// --- 8. Konyha, 1988 este (6 tárgy: csap, fazék, radiátor, 1988 októberi naptár, uborka, anya) ---
export async function sceneKonyha(engine, state) {
  engine.clearScene();
  engine.bg = "konyha";
  sound.setAmbient("drip");
  engine.addFx("rain", [{ x: 34, y: 46, w: 88, h: 92 }], 16, ["rgba(154,182,224,0.38)"]);
  engine.addFx("steam", [{ x: 214, y: 108, w: 20, h: 28 }], 10, ["rgba(242,236,224,0.48)"]);
  engine.addFx("mote", [{ x: 332, y: 102, w: 112, h: 112 }], 8, ["#f6dca0", "#ecd092"]);

  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 36, fh: 64, x: 122, y: 244, flip: true, z: 10 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44, x: 332, y: 246, flip: true, z: 22, blinkFrame: 8 });

  let tableShimmer = 0;
  let potHop = 0;
  let heatT = 0;
  let showCal = false;
  let stealHits = 0;
  const drops = [];

  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    if (tableShimmer > 0.01) {
      tableShimmer = Math.max(0, tableShimmer - 0.015);
      ctx.save();
      ctx.globalAlpha = tableShimmer * 0.55;
      ctx.fillStyle = "#9ef4e2";
      for (let i = 0; i < 12; i++) {
        const x = Math.floor(358 + Math.sin(time * 3.1 + i * 1.3) * 26 + (i % 4) * 8);
        const y = 166 + (i % 3) * 3;
        ctx.fillRect(x, y, 3, 1);
      }
      ctx.restore();
    }
    if (potHop > 0) {
      potHop = Math.max(0, potHop - 0.05);
      ctx.fillStyle = "#a8b4ba";
      ctx.fillRect(216, Math.floor(144 - Math.sin(potHop * Math.PI) * 4), 16, 3);
    }
    if (heatT > 0) {
      heatT = Math.max(0, heatT - 0.016);
      ctx.fillStyle = "rgba(255,228,184,0.4)";
      for (let i = 0; i < 5; i++) {
        ctx.fillRect(262 + i * 7, Math.floor(164 + ((i * 5 - time * 16) % 18 + 18) % 18), 2, 1);
      }
    }
    if (showCal) {
      const cx = 266, cy = 72, cw = 96, ch = 66;
      ctx.fillStyle = "rgba(18,22,28,0.92)";
      ctx.fillRect(cx, cy, cw, ch);
      ctx.strokeStyle = "#b8a684";
      ctx.strokeRect(cx + 0.5, cy + 0.5, cw - 1, ch - 1);
      ctx.fillStyle = "#ece2ca";
      ctx.fillRect(cx + 4, cy + 4, cw - 8, ch - 8);
      ctx.fillStyle = "#8a3c42";
      ctx.fillRect(cx + 4, cy + 4, cw - 8, 14);
      drawPixelText(ctx, "1988 · OKTÓBER", cx + 10, cy + 8, "#f6eedc");
      drawPixelText(ctx, "23", cx + 38, cy + 28, "#8a282e");
      ctx.strokeStyle = "#b8363c";
      ctx.strokeRect(cx + 35.5, cy + 25.5, 16, 12);
      drawPixelText(ctx, "AUSZTRIA", cx + 22, cy + 46, "#46403c");
    }
    if (drops.length > 0) drawSparks(ctx, drops);
  });

  await engine.fadeTo(0, 0.7);
  let outcome = "silent";

  const hotspots = [
    {
      x: 78, iy: 170, range: 26, done: false,
      onUse: async () => {
        sound.play("splash");
        for (let i = 0; i < 8; i++) {
          drops.push({ x: 78 + (Math.random() - 0.5) * 8, y: 162, vx: (Math.random() - 0.5) * 20, vy: -14 - Math.random() * 14, grav: 90, life: 0.5, maxLife: 0.5, col: "#7ac6ff", sz: 2 });
        }
        await engine.wait(0.35);
      },
    },
    {
      x: 224, iy: 158, range: 26, done: false,
      onUse: async () => {
        sound.play("clink");
        potHop = 1.0;
        for (let i = 0; i < 10; i++) {
          drops.push({ x: 214 + Math.random() * 20, y: 140, vx: (Math.random() - 0.5) * 14, vy: -18 - Math.random() * 14, grav: -8, life: 0.9, maxLife: 0.9, col: "#f2eee2", sz: 2 });
        }
        await engine.wait(0.45);
      },
    },
    {
      x: 278, iy: 192, range: 24, done: false,
      onUse: async () => {
        sound.play("clink");
        heatT = 1.5;
        await engine.wait(0.3);
      },
    },
    {
      x: 318, iy: 122, range: 28, done: false,
      onUse: async () => {
        sound.play("click");
        showCal = true;
        engine.setHint("hint_next");
        await waitDismiss(engine, 2.2);
        showCal = false;
      },
    },
    {
      x: 388, iy: 162, range: 32, done: false,
      onUse: async () => {
        stealHits++;
        sound.play("crunch");
        tableShimmer = 1.0;
        if (stealHits >= 2) await engine.say(anyu, "h_mom_steal");
        else await engine.wait(0.45);
      },
    },
    {
      x: 138, iy: 176, range: 32, done: false,
      onUse: async () => {
        bluem.flip = true;
        await engine.say(anyu, "h_1");
        await engine.say(bluem, "h_2");
        await engine.say(anyu, "h_3");
        await engine.say(bluem, "h_4");
        await engine.wait(0.32);
        anyu.flip = false;
        await engine.say(anyu, "h_5");

        outcome = await runTimingBeat(engine, {
          steps: [
            { type: "speak", actor: anyu, key: "h_z1", hold: 0.6 },
            { type: "pause", sec: 1.7 },
            { type: "speak", actor: anyu, key: "h_z2", hold: 0.55 },
            { type: "pause", sec: 1.2 },
            { type: "speak", actor: anyu, key: "h_z3", hold: 0.5 },
            { type: "pause", sec: 0.85 },
            { type: "speak", actor: anyu, key: "h_z4", hold: 0.75 },
          ],
          bluem,
          interruptKey: "h_nem",
          mode: "child",
        });

        if (outcome === "spoke") {
          state.resolution = 2;
          await engine.say(bluem, "h_jo1");
          await engine.say(bluem, "h_jo2");
          await engine.wait(0.45);
          await engine.say(anyu, "h_jo3");
        } else {
          state.resolution = 3;
          await engine.say(anyu, "h_r1");
          await engine.say(anyu, "h_r2");
          await engine.wait(0.55);
          await engine.say(bluem, "h_r3");
        }
        await engine.wait(0.85);
        await engine.fadeTo(1, 0.8);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 108, maxX: 430, speed: 38, hotspots });
}

// --- 9. BOMIDO · este (sétálható esős küszöb -> 1., 2. vagy 3. ág!) ---
export async function sceneBomidoEste(engine, state) {
  engine.clearScene();
  engine.bg = "utca_plaza";
  engine.fg = "utca_plaza_fg";
  engine.reflectY = 248;
  sound.setAmbient("mall");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: 252 }], 52, ["rgba(186,208,224,0.34)"]);
  engine.addFx("splash", [{ x: 24, y: 242, w: 432, h: 20 }], 16, ["#c6dce8", "#f0cf88"]);

  const clerk = engine.addActor({
    id: "clerk", sheet: "kollegak", fw: 36, fh: 64,
    x: 288, y: 222, flip: true, frames: [9, 10], fps: 1.0, z: 10, shadow: false,
  });
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 80, y: 248, flip: false, z: 22, blinkFrame: 10,
  });

  const fx = [];
  let catEyesT = 0;
  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front") return;
    if (catEyesT > 0) {
      catEyesT = Math.max(0, catEyesT - 0.016);
      ctx.fillStyle = "#0e1218";
      ctx.fillRect(88, 212, 14, 7);
      ctx.fillStyle = "#f2d864";
      ctx.fillRect(90, 214, 2, 2);
      ctx.fillRect(96, 214, 2, 2);
    }
    if (fx.length > 0) drawSparks(ctx, fx);
  });

  const res = state.resolution || 3;
  await engine.fadeTo(0, 0.7);

  // Brief interactive walk up to the BOMIDO threshold (can still splash puddle / rattle shutter!)
  const hotspots = [
    {
      x: 78, iy: 244, range: 24, done: false,
      onUse: async () => {
        sound.play("splash");
        for (let i = 0; i < 10; i++) fx.push({ x: 78, y: 248, vx: (Math.random() - 0.5) * 36, vy: -22 - Math.random() * 18, grav: 90, life: 0.5, maxLife: 0.5, col: "#8ef6ea", sz: 2 });
        await engine.wait(0.3);
      },
    },
    {
      x: 112, iy: 196, range: 24, done: false,
      onUse: async () => {
        sound.play("rattle");
        sound.play("mew");
        catEyesT = 1.4;
        await engine.wait(0.4);
      },
    },
    {
      x: 224, iy: 184, range: 32, done: false,
      onUse: async () => "__exit__",
    },
  ];
  await explore(engine, bluem, {
    minX: 28, maxX: 226, speed: 46, hotspots,
    autoCheck: (p) => (p.x >= 202 ? async () => "__exit__" : null),
  });

  if (res === 1) {
    await engine.walkTo(bluem, 240, 40);
    bluem.z = 12;
    bluem.y = 234;
    await engine.wait(0.25);
    bluem.y = 222;
    await engine.walkTo(bluem, 244, 34);
    bluem.setAnim([8, 9], 3.5);
    await engine.wait(0.7);
    clerk.setAnim([11], 1);
    await engine.say(clerk, "b_c1");
    const out = await runTimingBeat(engine, {
      steps: [
        { type: "speak", actor: clerk, key: "b_c2", hold: 0.7 },
        { type: "pause", sec: 1.8 },
      ],
      bluem,
      interruptKey: "b_p1_sharp",
      mode: "adult",
    });
    if (out === "spoke") {
      await engine.say(bluem, "b_p1_ok");
      await engine.say(clerk, "b_c_ok");
    } else if (out === "sharp") {
      await engine.say(clerk, "b_c_sharp");
    }
    clerk.setAnim([9, 10], 1.0);
    bluem.setAnim([0, 1], 1.45);
    await engine.wait(0.75);
    bluem.z = 22;
    bluem.y = 248;
    await engine.walkTo(bluem, 466, 44);
    await engine.fadeTo(1, 0.8);
    return "done";
  } else if (res === 2) {
    await engine.walkTo(bluem, 240, 68);
    bluem.z = 12;
    bluem.y = 222;
    await engine.walkTo(bluem, 266, 74);
    bluem.setAnim([9], 1);
    await engine.wait(0.45);
    sound.play("bag");
    bluem.setAnim([0, 1], 2);
    await engine.wait(0.25);
    await engine.walkTo(bluem, 240, 74);
    bluem.z = 22;
    bluem.y = 248;
    await engine.walkTo(bluem, 470, 74);
    await engine.fadeTo(1, 0.8);
    return "done";
  } else {
    await engine.wait(1.0);
    bluem.flip = true;
    await engine.wait(0.85);
    bluem.flip = false;
    await engine.wait(0.45);
    bluem.flip = true;
    await engine.walkTo(bluem, 16, 44);
    await engine.fadeTo(1, 0.8);
    return "home";
  }
}

// --- 9b. Lakás · este (3. ág: meghitt játszható este Terrence-szel) ---
export async function sceneLakasEste(engine) {
  engine.clearScene();
  engine.bg = "lakas_este";
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 151, y: 60, w: 68, h: 112 }], 18, ["rgba(146,178,224,0.42)"]);
  engine.addFx("steam", [{ x: 274, y: 196, w: 8, h: 18 }], 5, ["rgba(246,232,208,0.48)"]);
  engine.addFx("mote", [{ x: 256, y: 108, w: 114, h: 98 }], 10, ["#f6d892", "#eab86a"]);

  const terrence = engine.addActor({
    id: "terrence", sheet: "terrence", fw: 36, fh: 64,
    x: 266, y: 244, flip: false, z: 10, blinkFrame: 4,
  });
  terrence.setTimeline([
    [0, 2.4, 0.9], [1, 0.85, 0.3], [2, 0.45, 0.1], [3, 0.95, 0.25], [2, 0.35, 0.1], [4, 0.12, 0.02],
  ]);
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 396, y: 246, flip: true, z: 22, blinkFrame: 10,
  });

  let lampOff = false;
  let showCatCard = false;
  const sparks = [];
  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front") return;
    if (lampOff) { ctx.fillStyle = "rgba(8,14,26,0.45)"; ctx.fillRect(0, 0, VW, VH); }
    if (showCatCard) drawMedievalCatCard(ctx, 198, 72);
    if (sparks.length > 0) drawSparks(ctx, sparks);
  });

  await engine.fadeTo(0, 0.85);
  await engine.walkTo(bluem, 326, 38);
  bluem.flip = true;
  await engine.say(terrence, "l_t_p3_1");
  await engine.say(bluem, "l_b_p3_1");
  await engine.say(terrence, "l_t_p3_2");
  await engine.say(bluem, "l_b_p3_2");

  // Cozy playable evening moment: piano chord, cat sketch, lamp toggle, honey tea, or rest!
  const hotspots = [
    {
      x: 74, iy: 158, range: 36, done: false,
      onUse: async () => {
        sound.play("chord");
        engine.motifs.add("piano");
        for (let i = 0; i < 12; i++) sparks.push({ x: 64 + Math.random() * 24, y: 162, vx: (Math.random() - 0.5) * 14, vy: -14 - Math.random() * 10, life: 1.2, maxLife: 1.2, col: "#f6d884", sz: 1 });
        await engine.wait(0.6);
      },
    },
    {
      x: 248, iy: 186, range: 24, done: false,
      onUse: async () => {
        sound.play("mew");
        showCatCard = true;
        engine.motifs.add("cat_sketch");
        await waitDismiss(engine, 2.0);
        showCatCard = false;
      },
    },
    {
      x: 266, iy: 174, range: 26, done: false,
      onUse: async () => {
        await engine.say(terrence, "l_t_p3_extra");
        await engine.say(bluem, "l_b_p3_extra");
      },
    },
    {
      x: 326, iy: 146, range: 26, done: false,
      onUse: async () => {
        sound.play("click");
        lampOff = !lampOff;
        await engine.wait(0.2);
      },
    },
    {
      x: 378, iy: 178, range: 32, done: false,
      onUse: async () => {
        await engine.fadeTo(1, 0.9);
        return "__exit__";
      },
    },
  ];
  await explore(engine, bluem, { minX: 48, maxX: 416, speed: 42, hotspots, hintKey: "hint_rest" });
}

// --- 10. Intermezzo: lift -> arany napfény-áttűnés -> JÁTSZHATÓ 1987 Badacsony stég -> LED csippanás ---
export async function sceneIntermezzo(engine) {
  engine.clearScene();
  engine.bg = "lift";
  sound.setAmbient("office");
  engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64, x: 240, y: 236, z: 20, shadow: false, blinkFrame: 10 });
  await engine.fadeTo(0, 0.8);
  await engine.wait(2.0);

  let wipe = 0;
  sound.setAmbient("balaton");
  const wipeOverlay = (ctx, _t, phase) => {
    if (phase !== "front" || wipe <= 0) return;
    const hBand = Math.floor(VH * wipe);
    const y0 = Math.floor(VH / 2 - hBand / 2);
    ctx.save();
    ctx.fillStyle = `rgba(248,208,124,${Math.min(0.95, wipe * 1.15)})`;
    ctx.fillRect(0, y0, VW, hBand);
    ctx.restore();
  };
  engine.overlays.push(wipeOverlay);
  let wt = 0;
  while (wt < 0.85) { wt += await engine.nextFrame(); wipe = Math.min(1, wt / 0.85); }

  engine.actors = [];
  engine.bg = "badacsony";
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44,
    x: 128, y: 244, flip: false, z: 22, blinkFrame: 8,
  });
  engine.addFx("mote", [{ x: 180, y: 40, w: 260, h: 140 }], 14, ["#ffefc0", "#ffd684"]);
  const pops = [];
  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      ctx.fillStyle = "rgba(255,244,194,0.52)";
      for (let i = 0; i < 16; i++) {
        const y = 128 + (i * 5) % 44;
        const x = Math.floor(295 + Math.sin(time * 1.4 + i * 1.7) * 28 + (i % 3) * 14);
        ctx.fillRect(x, y, 4 + (i % 5), 1);
      }
    } else if (phase === "front" && pops.length > 0) {
      drawSparks(ctx, pops);
    }
  });

  wt = 0;
  while (wt < 0.9) { wt += await engine.nextFrame(); wipe = Math.max(0, 1 - wt / 0.9); }
  engine.overlays = engine.overlays.filter((f) => f !== wipeOverlay);

  let murmurIdx = 0;
  const whispers = ["bada_murmur_1", "bada_murmur_2", "bada_murmur_3"];
  engine.sayHandle(null, whispers[0], { whisper: true, draft: false, anchor: { x: 112, y: 118 }, auto: 2.2 });
  murmurIdx = 1;

  let idleSec = 0;
  const hotspots = [
    {
      x: 84, iy: 146, range: 32, done: false,
      onUse: async () => {
        const key = whispers[murmurIdx % whispers.length];
        murmurIdx++;
        engine.sayHandle(null, key, { whisper: true, draft: false, anchor: { x: 112, y: 118 }, auto: 2.1 });
        await engine.wait(0.6);
      },
    },
    {
      x: 164, iy: 198, range: 26, done: false,
      onUse: async () => {
        sound.play("splash");
        engine.motifs.add("bada_foam");
        for (let i = 0; i < 10; i++) pops.push({ x: 162 + (Math.random() - 0.5) * 8, y: 196, vx: (Math.random() - 0.5) * 24, vy: -18 - Math.random() * 14, grav: 60, life: 0.6, maxLife: 0.6, col: "#fffcf0", sz: 2 });
        await engine.say(bluem, "bada_foam", { auto: 0.85, draft: false });
      },
    },
    {
      x: 204, iy: 196, range: 26, done: false,
      onUse: async () => {
        sound.play("crunch");
        for (let i = 0; i < 10; i++) pops.push({ x: 204 + (Math.random() - 0.5) * 10, y: 196, vx: (Math.random() - 0.5) * 20, vy: -14 - Math.random() * 12, grav: 30, life: 0.7, maxLife: 0.7, col: i % 2 === 0 ? "#8cf06c" : "#ffe68c", sz: 2 });
        await engine.wait(0.5);
      },
    },
    {
      x: 386, iy: 168, range: 36, done: false,
      onUse: async () => {
        sound.play("knock");
        await engine.wait(0.9);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, {
    minX: 64, maxX: 404, speed: 38, hotspots,
    autoCheck: (p, dt) => {
      idleSec += dt;
      if (p.x >= 372 || idleSec > 18) {
        return async () => {
          sound.play("knock");
          await engine.wait(0.9);
        };
      }
      return null;
    },
  });

  sound.play("ding");
  await engine.fadeTo(1, 0.9, "#141a20");
  engine.clearScene();
  engine.fade = 0;
  await engine.wait(0.45);
  sound.play("beep");
  let ledT = 0.7;
  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front" || ledT <= 0) return;
    ctx.fillStyle = ledT > 0.35 ? "#6ce28c" : "#e8b45c";
    ctx.fillRect(VW / 2 - 2, VH / 2 - 2, 4, 4);
  });
  while (ledT > 0) ledT -= await engine.nextFrame();
  await engine.wait(0.5);
}
