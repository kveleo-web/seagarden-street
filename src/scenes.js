// Sea Garden — organikus pixelart jelenetek + diegetikus gamifikáció (nulla szájbarágás!)
import { VW, VH, drawPixelText, measureText } from "./engine.js";
import { runTimingBeat } from "./timing.js";
import { sound } from "./audio.js";

// Sétálható tér kezelő sima tehetetlenséggel (accel/decel), távolságarányos 6-képkockás lépéssel
async function explore(engine, player, { minX = 24, maxX = 456, speed = 46, hotspots = [], autoCheck = null, walkAnim = [2, 3, 4, 5, 6, 7], idleAnim = [0, 1] }) {
  engine.hotspots = hotspots;
  engine.setHint("hint_walk");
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
      const hit = autoCheck(player);
      if (hit) {
        engine.hotspots = [];
        engine.setHint("");
        return await hit();
      }
    }

    const clicked = engine.input.consumeClick();
    const acted = engine.input.consumeAction();
    if (clicked) {
      const hitHot = hotspots.find((h) => !h.done && Math.abs(clicked.x - h.x) <= (h.clickRange ?? 28) && Math.abs(player.x - h.x) <= 58);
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
        engine.setHint("hint_walk");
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
      engine.setHint("hint_walk");
    }
  }
}

// --- 1. Lakás · reggel (Terrence organikus kortyolás + pislogás, szó nélküli zongora & parfüm) ---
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
  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front" || motes.length === 0) return;
    for (let i = motes.length - 1; i >= 0; i--) {
      const m = motes[i];
      m.x += m.vx * 0.016;
      m.y += m.vy * 0.016;
      m.life -= 0.016;
      if (m.life <= 0) { motes.splice(i, 1); continue; }
      ctx.save();
      ctx.globalAlpha = Math.max(0, Math.min(1, m.life / m.maxLife));
      ctx.fillStyle = m.col;
      ctx.fillRect(Math.floor(m.x), Math.floor(m.y), m.sz, m.sz);
      ctx.restore();
    }
  });

  await engine.fadeTo(0, 0.7);
  await engine.wait(0.25);

  const hotspots = [
    {
      x: 74, iy: 158, range: 36, done: false,
      onUse: async () => {
        bluem.flip = true;
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.3);
        sound.play("knock");
        engine.motifs.add("piano");
        for (let i = 0; i < 10; i++) {
          motes.push({
            x: 58 + Math.random() * 32, y: 162 + Math.random() * 6,
            vx: (Math.random() - 0.5) * 8, vy: -9 - Math.random() * 8,
            life: 1.2 + Math.random() * 0.7, maxLife: 1.7,
            col: "#e8dcc4", sz: 1,
          });
        }
        await engine.wait(0.75);
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 306, iy: 158, range: 30, done: false,
      onUse: async () => {
        bluem.flip = false;
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.26);
        sound.play("spray");
        engine.motifs.add("perfume");
        for (let i = 0; i < 9; i++) {
          motes.push({
            x: 303 + Math.random() * 4, y: 158 + Math.random() * 3,
            vx: -14 - Math.random() * 14, vy: -6 - Math.random() * 5,
            life: 0.78 + Math.random() * 0.48, maxLife: 1.15,
            col: i % 2 === 0 ? "#f8e8be" : "#ffffff", sz: i % 3 === 0 ? 2 : 1,
          });
        }
        await engine.wait(0.65);
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 266, iy: 174, range: 30, done: false,
      onUse: async () => {
        await engine.say(terrence, "l_t1");
        await engine.say(bluem, "l_b1");
        await engine.say(terrence, "l_t2");
        hotspots[2].done = true;
      },
    },
    {
      x: 412, iy: 170, range: 32, done: false,
      onUse: async () => {
        await engine.fadeTo(1, 0.65);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 46, maxX: 422, speed: 46, hotspots });
}

// --- 2. Utca · reggel (esőcseppek + fémredőny csörrenés + rövidlátás-fókusz FLIDA-visszhang!) ---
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
  let focusGlow = 0;
  engine.overlays.push((ctx, _t, phase) => {
    if (phase === "back" && echoAlpha > 0.01) {
      ctx.save();
      ctx.globalAlpha = echoAlpha;
      ctx.drawImage(engine.assets.utca_flida_echo, 171, 144, 138, 78);
      ctx.restore();
    }
    if (phase === "front") {
      if (shutterShake > 0.01) {
        shutterShake = Math.max(0, shutterShake - 0.04);
        ctx.fillStyle = "rgba(18,24,34,0.45)";
        ctx.fillRect(66 + (Math.random() > 0.5 ? 1 : -1), 152, 60, 68);
      }
      if (focusGlow > 0.01) {
        // Subtle myopia-focus vignette around the amber storefront glass
        ctx.save();
        ctx.globalAlpha = focusGlow * 0.42;
        ctx.fillStyle = "#081018";
        ctx.fillRect(0, 0, VW, 130);
        ctx.fillRect(0, 232, VW, VH - 232);
        ctx.fillRect(0, 130, 152, 102);
        ctx.fillRect(328, 130, VW - 328, 102);
        ctx.restore();
      }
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
    for (let i = 0; i < 64; i++) {
      await engine.nextFrame();
      const k = Math.sin((i / 63) * Math.PI);
      echoAlpha = k * 0.78;
      focusGlow = k;
    }
    echoAlpha = 0;
    focusGlow = 0;
  };

  const hotspots = [
    {
      x: 96, iy: 196, range: 30, done: false,
      onUse: async () => {
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.24);
        sound.play("rattle");
        shutterShake = 0.28;
        engine.motifs.add("shutter");
        await engine.wait(0.42);
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 240, iy: 184, range: 36, done: false,
      onUse: async () => {
        await playEcho();
        hotspots[1].done = true;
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
        hotspots[1].done = true;
        playEcho();
      }
      return null;
    },
  });
}

// --- 3. Iroda · hétfő (3 élő minianimáció + interaktív HTML footer!) ---
export async function sceneIroda(engine, state) {
  engine.clearScene();
  engine.bg = "iroda";
  sound.setAmbient("office");
  engine.addFx("rain", [{ x: 376, y: 46, w: 100, h: 158 }], 18, ["rgba(182,208,224,0.34)"]);

  const marci = engine.addActor({ id: "marci", sheet: "kollegak", fw: 36, fh: 64, x: 168, y: 242, flip: true, z: 10 });
  marci.setTimeline([[0, 0.35, 0.14], [1, 0.18, 0.06], [0, 0.22, 0.08], [1, 0.16, 0.05], [0, 1.35, 0.55]]);
  const nora = engine.addActor({ id: "nora", sheet: "kollegak", fw: 36, fh: 64, x: 268, y: 242, flip: false, z: 10 });
  nora.setTimeline([[3, 1.1, 0.35], [4, 0.48, 0.15], [5, 0.65, 0.2], [4, 0.42, 0.12]]);
  const klara = engine.addActor({ id: "klara", sheet: "kollegak", fw: 36, fh: 64, x: 344, y: 242, flip: true, z: 10 });
  klara.setTimeline([[6, 1.8, 0.5], [7, 0.72, 0.15], [8, 1.25, 0.35], [6, 1.1, 0.4]]);
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 76, y: 244, flip: false, z: 22, blinkFrame: 10,
  });

  // Live visual insets
  let marciInset = null;  // { stage: 0..2, t }
  let klaraInset = null;  // { t }
  let noraSlot = 0;       // 12:00 -> 12:17 -> 12:24
  let noraTimer = 0;
  let lastKlaraFrame = 6;
  const noraTimes = ["12:00", "12:17", "12:24"];

  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;

    // 1. Live shifting schedule chip above Nora's phone (zero words needed!)
    noraTimer += 0.016;
    if (noraTimer > 2.1) { noraTimer = 0; noraSlot = (noraSlot + 1) % 3; }
    const nx = Math.floor(nora.x - 16), ny = 166;
    ctx.fillStyle = "rgba(18,22,28,0.80)";
    ctx.fillRect(nx, ny, 32, 17);
    drawPixelText(ctx, noraTimes[noraSlot], nx + 4, ny + 2, noraSlot === 2 ? "#f4c868" : "#cfd6d6");
    for (let i = 0; i < 3; i++) {
      ctx.fillStyle = i === noraSlot ? "#f4c868" : "#4b565e";
      ctx.fillRect(nx + 4 + i * 8, ny + 11, 6, 3);
    }

    // Subtle shutter glint when Klara hits selfie frame 7
    if (klara.frame === 7 && lastKlaraFrame !== 7) {
      ctx.fillStyle = "rgba(255,244,196,0.34)";
      ctx.fillRect(Math.floor(klara.x - 20), 184, 14, 14);
    }
    lastKlaraFrame = klara.frame;

    // 2. Interactive Marci laptop-browser inset ("inc_tool.html" -> "© Marci" -> "TAMPERED WITH / LOCKED")
    if (marciInset) {
      marciInset.t += 0.016;
      const w = 158, h = 90;
      const ix = 76, iy = 40;
      ctx.fillStyle = "rgba(14,18,24,0.94)";
      ctx.fillRect(ix, iy, w, h);
      ctx.strokeStyle = marciInset.stage === 2 ? "#a85c62" : "#6c767d";
      ctx.lineWidth = 1;
      ctx.strokeRect(ix + 0.5, iy + 0.5, w - 1, h - 1);

      ctx.fillStyle = "#303840";
      ctx.fillRect(ix + 1, iy + 1, w - 2, 12);
      drawPixelText(ctx, "inc_tool.html", ix + 6, iy + 4, "#d0d8de");

      if (marciInset.stage === 2) {
        ctx.fillStyle = "#402228";
        ctx.fillRect(ix + 6, iy + 18, w - 12, 48);
        ctx.strokeStyle = "#b8646a";
        ctx.strokeRect(ix + 6.5, iy + 18.5, w - 13, 47);
        const m1 = "TAMPERED WITH";
        drawPixelText(ctx, m1, ix + Math.floor(w / 2 - measureText(m1) / 2), iy + 32, "#f0bcc0");
        const m2 = "LOCKED";
        drawPixelText(ctx, m2, ix + Math.floor(w / 2 - measureText(m2) / 2), iy + 46, "#cc989c");
      } else {
        ctx.fillStyle = "#202a32";
        ctx.fillRect(ix + 6, iy + 18, w - 12, 48);
        for (let r = 0; r < 4; r++) {
          ctx.fillStyle = r === 0 ? "#4a5e68" : "#34424a";
          ctx.fillRect(ix + 12, iy + 24 + r * 10, r === 2 ? 78 : 112, 5);
        }
      }

      // Highlighted bottom footer strip — visually interactive, never explained!
      ctx.fillStyle = marciInset.stage >= 1 ? "#4c2c34" : "#2c343c";
      ctx.fillRect(ix + 1, iy + h - 15, w - 2, 14);
      const foot = marciInset.stage === 0 ? "© Marci" : (marciInset.stage === 1 ? "Mar" : "___");
      drawPixelText(ctx, foot, ix + 8, iy + h - 11, marciInset.stage === 2 ? "#e88c92" : "#e2ba64");
      if (Math.floor(time * 4) % 2 === 0 && marciInset.stage < 2) {
        ctx.fillStyle = "#f2ecdc";
        ctx.fillRect(ix + 10 + measureText(foot), iy + h - 12, 1, 8);
      }
      // Subtle blinking focus bracket on footer strip while waiting to delete
      if (marciInset.stage === 0 && Math.floor(time * 3) % 2 === 0) {
        ctx.fillStyle = "#f2d896";
        ctx.fillRect(ix + w - 12, iy + h - 9, 4, 2);
      }
    }

    // 3. Klara's vivid golden-hour selfie phone-card inset
    if (klaraInset) {
      klaraInset.t += 0.016;
      const w = 68, h = 82;
      const ix = 356, iy = 70;
      ctx.fillStyle = "#181c22";
      ctx.fillRect(ix, iy, w, h);
      ctx.strokeStyle = "#767e84";
      ctx.strokeRect(ix + 0.5, iy + 0.5, w - 1, h - 1);
      if (klaraInset.t < 0.6) {
        drawPixelText(ctx, "…", ix + 31, iy + 36, "#c6cfd4");
      } else {
        for (let y = 0; y < 68; y++) {
          const k = y / 68;
          ctx.fillStyle = `rgb(${Math.round(238 - k * 54)},${Math.round(182 - k * 66)},${Math.round(104 - k * 50)})`;
          ctx.fillRect(ix + 4, iy + 5 + y, w - 8, 1);
        }
        ctx.fillStyle = "#fae4b2";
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
        ctx.fillRect(ix + 14, iy + 52, 40, 21);
        ctx.fillStyle = "#fff8dc";
        ctx.fillRect(ix + 14, iy + 14, 2, 2);
        ctx.fillRect(ix + 50, iy + 22, 2, 2);
      }
      ctx.fillStyle = "#3a4046";
      ctx.fillRect(ix + 26, iy + h - 5, 16, 2);
    }
  });

  await engine.fadeTo(0, 0.7);

  const hotspots = [
    {
      x: 168, iy: 172, range: 34, done: false,
      onUse: async () => {
        marci.flip = bluem.x < marci.x;
        marci.setAnim([0], 1);
        marciInset = { stage: 0, t: 0 };
        engine.setHint("hint_next");
        // Wait up to 1.8s OR player Space/click deletes the footer interactively!
        let wt = 0;
        engine.clearPendingActions();
        while (wt < 1.8) {
          wt += await engine.nextFrame();
          if (engine.input.consumeAction() || engine.input.consumeClick()) break;
        }
        engine.setHint("");
        marciInset.stage = 1;
        sound.play("click");
        await engine.wait(0.55);
        marciInset.stage = 2;
        marci.setAnim([2], 1); // Defensive hunch!
        sound.play("beep");
        engine.motifs.add("footer");
        await engine.wait(1.0);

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
        hotspots[0].done = true;
      },
    },
    {
      x: 268, iy: 170, range: 30, done: false,
      onUse: async () => {
        nora.flip = bluem.x < nora.x;
        sound.play("click");
        noraSlot = 2;
        await engine.say(nora, "i_nora_1");
        hotspots[1].done = true;
      },
    },
    {
      x: 344, iy: 174, range: 30, done: false,
      onUse: async () => {
        klara.flip = bluem.x < klara.x;
        klara.setAnim([7], 1);
        sound.play("shutter");
        klaraInset = { t: 0 };
        await engine.wait(1.0);
        await engine.say(klara, "i_klara_1");
        await engine.say(bluem, "i_klara_b");
        klaraInset = null;
        klara.setTimeline([[6, 1.8, 0.5], [7, 0.72, 0.15], [8, 1.25, 0.35]]);
        hotspots[2].done = true;
      },
    },
    {
      x: 440, iy: 186, range: 28, done: false,
      onUse: async () => {
        await engine.fadeTo(1, 0.7);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 52, maxX: 452, speed: 46, hotspots });
}

// --- 4. Kantin · ebéd (játszható falat-ritmus + táguló akvamarin vízgyűrű áttűnés!) ---
export async function sceneKantin(engine) {
  engine.clearScene();
  engine.bg = "kantin";
  engine.fg = "kantin_asztal";
  sound.setAmbient("canteen");
  engine.addFx("leaf", [{ x: 10, y: 50, w: 460, h: 140 }], 8, ["#b49658", "#8e784c", "#c8ab6c"]);

  const bluem = engine.addActor({
    id: "bluem_ul", sheet: "bluem_ul", fw: 36, fh: 38,
    x: 214, y: 207, footOff: 1, frames: [0], z: 10, shadow: false,
  });

  let causticVal = 0;
  let rippleT = 0; // 0..1 radial water-ripple wipe after 4th bite
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    engine._drawCaustics(ctx, causticVal, time);
    if (rippleT > 0) {
      // Concentric aquamarine water-ripple & rain wash expanding from cucumber bowl (224, 214)
      const cx = 224, cy = 214;
      const maxR = 340;
      const r = rippleT * maxR;
      ctx.save();
      ctx.globalAlpha = Math.min(1, rippleT * 1.15);
      ctx.fillStyle = "#183038";
      ctx.beginPath();
      ctx.arc(cx, cy, r, 0, Math.PI * 2);
      ctx.fill();
      // Subtle pixel rings expanding outward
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
      if (engine.input.consumeAction() || engine.input.consumeClick()) break;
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

  // Smooth concentric aquamarine water-ripple wipe straight into rainy highway drive!
  sound.setAmbient("rain");
  let rt = 0;
  while (rt < 1.25) {
    rt += await engine.nextFrame();
    rippleT = Math.min(1, rt / 1.25);
  }
}

// --- 5. Átcsúszás · játszható esős 1988-as autóút (saját parallax + ablaktörlő + gáz!) ---
export async function sceneAtcsuszas(engine) {
  engine.clearScene();
  engine.bg = "auto_taj";
  sound.setAmbient("motor");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: VH }], 64, ["rgba(186,214,228,0.34)", "rgba(220,236,244,0.20)"]);
  engine.addFx("splash", [{ x: 0, y: 222, w: VW, h: 36 }], 14, ["#b6ced8", "#e87872"]);

  let dist = 0;         // 0..100 journey progress
  let carSpeed = 0.78;  // 0.72 idle cruise .. 2.6 accelerating
  let wiperPhase = 0;   // periodic translucent wiper arc
  let lastWipe = -1;
  let roadOff = 0;
  let treeOff = 0;
  let wheelT = 0;
  const totalDist = 100;

  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    // Roadside kilometer delineator posts gliding past (distant shoulder + rushing foreground curb)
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

    // Subtle animated road stripe scrolling beneath the ochre sedan
    ctx.fillStyle = "rgba(184,202,212,0.52)";
    for (let i = 0; i < 10; i++) {
      const sx = Math.floor(((i * 58 - roadOff) % 580 + 580) % 580) - 40;
      ctx.fillRect(sx, 217, 24, 2);
      ctx.fillRect(sx + 10, 246, 30, 1);
    }

    // Spinning hubcap tick glints matching car wheels (x=172, 326, y=214)
    const ang = wheelT;
    ctx.fillStyle = "rgba(220,228,232,0.55)";
    for (const wx of [172, 326]) {
      ctx.fillRect(wx + Math.round(Math.cos(ang) * 5), 214 + Math.round(Math.sin(ang) * 5), 2, 2);
      ctx.fillRect(wx + Math.round(Math.cos(ang + Math.PI) * 5), 214 + Math.round(Math.sin(ang + Math.PI) * 5), 2, 2);
    }

    // Subtle coral brake/taillight shimmer halo pulsing gently
    ctx.fillStyle = `rgba(242,84,84,${(0.16 + 0.08 * Math.sin(time * 5.2)).toFixed(2)})`;
    ctx.fillRect(104, 192, 12, 12);

    // Vintage border signpost gliding past around 68..86% progress ("OBERPULLENDORF")
    if (dist > 58 && dist < 96) {
      const signX = Math.floor(VW + 30 - ((dist - 58) / 38) * (VW + 120));
      ctx.fillStyle = "#223430";
      ctx.fillRect(signX + 38, 128, 3, 72);
      ctx.fillStyle = "#22463a";
      ctx.fillRect(signX, 108, 82, 22);
      ctx.strokeStyle = "#d8e0d4";
      ctx.lineWidth = 1;
      ctx.strokeRect(signX + 0.5, 108.5, 81, 21);
      drawPixelText(ctx, "OBERPULLENDORF", signX + 5, 113, "#eaece4");
      drawPixelText(ctx, "← H   |   A →", signX + 12, 122, "#c6d2c8");
    }

    // Rhythmic windshield wiper sweep arc across the screen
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
    const holding = engine.input.holdingDrive();
    const targetSpd = holding ? 2.55 : 0.72;
    carSpeed += (targetSpd - carSpeed) * Math.min(1, dt * 3.8);
    sound.setMotorSpeed(carSpeed);

    const step = carSpeed * 16.5 * dt;
    dist += step;
    roadOff += carSpeed * 145 * dt;
    treeOff += carSpeed * 58 * dt;
    wheelT += carSpeed * 9.0 * dt;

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

// --- 6. FLIDA, Oberpullendorf, 1988 (szó nélküli polc-illatok + JÁTSZHATÓ 4-tégelyes teszter-pult!) ---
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

  // Scent motes, window breath puff, and interactive 4-jar cosmetic counter mini-puzzle!
  const scent = [];
  let fogPuff = 0;
  let tray = null; // { sel: 0..3, msg: "", sealedTries: 0 }

  const JARS = [
    { label: "Tagescreme", sub: "24h", kind: "box", col: "#d25a62", cap: "#f0e2c4", sealed: true },
    { label: "Nachtcreme", sub: "?", kind: "jar", col: "#e4dcd0", cap: "#f2ece0", sealed: false, askew: true },
    { label: "Handcreme", sub: "Kamille", kind: "bottle", col: "#44a87e", cap: "#d8b464", sealed: true },
    { label: "Balsam", sub: "Neu", kind: "jar", col: "#d89c3c", cap: "#4c3c30", sealed: true },
  ];

  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;

    // Breath condensation puff & tiny spiral doodle on rainy window
    if (fogPuff > 0.01) {
      fogPuff = Math.max(0, fogPuff - 0.008);
      ctx.save();
      ctx.globalAlpha = Math.min(0.65, fogPuff);
      ctx.fillStyle = "#e4eef2";
      ctx.fillRect(46, 174, 22, 16);
      ctx.fillRect(49, 171, 16, 22);
      ctx.fillStyle = "#7892a4";
      ctx.fillRect(54, 179, 5, 1);
      ctx.fillRect(59, 180, 1, 5);
      ctx.fillRect(54, 185, 5, 1);
      ctx.fillRect(53, 182, 1, 3);
      ctx.restore();
    }

    // Vivid scent motes from cosmetic shelves
    for (let i = scent.length - 1; i >= 0; i--) {
      const m = scent[i];
      m.x += m.vx * 0.016;
      m.y += m.vy * 0.016;
      m.life -= 0.016;
      if (m.life <= 0) { scent.splice(i, 1); continue; }
      ctx.save();
      ctx.globalAlpha = Math.max(0, Math.min(1, m.life / m.maxLife));
      ctx.fillStyle = m.col;
      ctx.fillRect(Math.floor(m.x), Math.floor(m.y), m.sz, m.sz);
      ctx.restore();
    }

    // Playable close-up FLIDA tester-counter tray!
    if (tray) {
      const tx = 86, ty = 58, tw = 308, th = 142;
      ctx.fillStyle = "rgba(18,22,28,0.92)";
      ctx.fillRect(tx, ty, tw, th);
      ctx.strokeStyle = "#8e8268";
      ctx.lineWidth = 1;
      ctx.strokeRect(tx + 0.5, ty + 0.5, tw - 1, th - 1);

      // Warm amber counter tabletop
      ctx.fillStyle = "#3a322c";
      ctx.fillRect(tx + 2, ty + 92, tw - 4, 48);
      ctx.fillStyle = "#52463c";
      ctx.fillRect(tx + 2, ty + 92, tw - 4, 2);

      // Partially cropped "Tester →" card teasing off the far top-right edge!
      ctx.fillStyle = "#483f38";
      ctx.fillRect(tx + tw - 54, ty + 8, 52, 14);
      drawPixelText(ctx, "Tester →", tx + tw - 48, ty + 12, "#cbb888");

      // 4 crisp hand-pixelated cosmetic jars
      for (let i = 0; i < JARS.length; i++) {
        const j = JARS[i];
        const jx = tx + 44 + i * 68;
        const jy = ty + 86;
        const isSel = i === tray.sel;
        if (isSel) {
          ctx.fillStyle = "rgba(244,218,144,0.14)";
          ctx.fillRect(jx - 26, ty + 28, 52, 92);
          ctx.strokeStyle = "#f2d896";
          ctx.strokeRect(jx - 26.5, ty + 28.5, 53, 91);
        }
        // Soft shadow on counter
        ctx.fillStyle = "rgba(14,12,10,0.45)";
        ctx.fillRect(jx - 16, jy + 10, 32, 4);

        if (j.kind === "box") {
          ctx.fillStyle = j.col;
          ctx.fillRect(jx - 14, jy - 28, 28, 38);
          ctx.fillStyle = j.cap;
          ctx.fillRect(jx - 14, jy - 28, 28, 8);
          // Intact gold ribbon seal!
          ctx.fillStyle = "#e8c86c";
          ctx.fillRect(jx - 15, jy - 12, 30, 3);
        } else if (j.kind === "bottle") {
          ctx.fillStyle = j.col;
          ctx.fillRect(jx - 10, jy - 24, 20, 34);
          ctx.fillRect(jx - 6, jy - 34, 12, 10);
          // Intact gold foil neck seal
          ctx.fillStyle = j.cap;
          ctx.fillRect(jx - 7, jy - 38, 14, 6);
          ctx.fillRect(jx - 6, jy - 24, 12, 2);
          ctx.fillStyle = "rgba(255,255,255,0.28)";
          ctx.fillRect(jx - 7, jy - 20, 2, 24);
        } else {
          // Glass jar (Jar 2 has 1px askew lid & tiny fingertip smudge!)
          ctx.fillStyle = j.col;
          ctx.fillRect(jx - 14, jy - 16, 28, 26);
          ctx.fillStyle = "rgba(255,255,255,0.24)";
          ctx.fillRect(jx - 11, jy - 12, 3, 18);
          const capShift = j.askew ? 2 : 0;
          ctx.fillStyle = j.cap;
          ctx.fillRect(jx - 15 + capShift, jy - 24, 30, 9);
          if (j.askew) {
            // Subtle dark crack under slightly unscrewed lid + pale smudge
            ctx.fillStyle = "#2a221c";
            ctx.fillRect(jx - 14, jy - 16, 12, 2);
            ctx.fillStyle = "rgba(255,232,210,0.65)";
            ctx.fillRect(jx + 4, jy - 21, 5, 3);
          } else {
            // Tiny "Neu" sticker
            ctx.fillStyle = "#d86464";
            ctx.fillRect(jx + 4, jy - 11, 8, 5);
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

  const shelfUse = async (x, plaqueKey, color) => {
    sound.play("spray");
    for (let i = 0; i < 12; i++) {
      scent.push({
        x: x + (Math.random() - 0.5) * 18, y: 170 + Math.random() * 10,
        vx: (Math.random() - 0.5) * 12, vy: -10 - Math.random() * 12,
        life: 0.9 + Math.random() * 0.5, maxLife: 1.35,
        col: color, sz: i % 3 === 0 ? 2 : 1,
      });
    }
    await engine.say(null, plaqueKey, { plaque: true, anchor: { x, y: 122 }, auto: 1.45, draft: false });
  };

  let guardTriggered = false;
  const hotspots = [
    {
      x: 56, iy: 186, range: 28, done: false,
      onUse: async () => {
        fogPuff = 0.85;
        await engine.wait(0.65);
      },
    },
    {
      x: 138, iy: 208, range: 24, done: false,
      onUse: async () => {
        sound.play("click");
        await engine.wait(0.28);
      },
    },
    { x: 196, iy: 174, range: 24, done: false, onUse: async () => shelfUse(196, "f_c1", "#f4889a") },
    { x: 246, iy: 174, range: 24, done: false, onUse: async () => shelfUse(246, "f_c2", "#f4d678") },
    { x: 298, iy: 174, range: 24, done: false, onUse: async () => shelfUse(298, "f_c3", "#d8e4f0") },
    {
      x: 374, iy: 184, range: 32, done: false,
      onUse: async () => {
        if (guardTriggered) return;
        guardTriggered = true;
        await momWalk;
        await engine.walkTo(bluem, 366, 36);
        bluem.flip = false;
        await engine.say(anyu, "f_a2");

        // Open playable 4-jar cosmetic tester tray!
        tray = { sel: 1, msg: "", sealedTries: 0 };
        engine.setHint("hint_flida_tray");
        engine.clearPendingActions();
        let picked = false;
        while (!picked) {
          await engine.nextFrame();
          if (engine.input.consumeLeft()) { tray.sel = (tray.sel + 3) % 4; sound.play("clink"); }
          if (engine.input.consumeRight()) { tray.sel = (tray.sel + 1) % 4; sound.play("clink"); }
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
              // Clicked cropped "Tester →" card — Mom still misses it and opens the askew jar!
              tray.sel = 1;
              choose = true;
            }
          } else if (engine.input.consumeAction()) {
            choose = true;
          }
          if (!choose) continue;
          const jar = JARS[tray.sel];
          if (jar.sealed && tray.sealedTries === 0) {
            tray.sealedTries++;
            sound.play("clink");
            tray.msg = engine.t("f_sealed");
          } else {
            // Sharp click on the ambiguous askew lid -> Guard hears!
            sound.play("click");
            engine.motifs.add("flida_jar");
            picked = true;
          }
        }
        engine.setHint("");
        await engine.wait(0.3);
        tray = null;

        anyu.setAnim([5], 1);
        await engine.wait(0.45);
        sound.play("click");
        await engine.wait(0.45);

        const or = engine.addActor({ id: "or", sheet: "or", fw: 36, fh: 64, x: -18, y: 244, z: 16 });
        await engine.walkTo(or, 326, 50, [0, 1], [2, 3, 4, 3]);
        or.flip = false;
        or.setAnim([5], 1); // Stern raised halt hand!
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

// --- 7. Óvoda, 1988 (3-irányú beszélgetés-ritmus + pislogás) ---
export async function sceneOvi(engine, state) {
  engine.clearScene();
  engine.bg = "ovi";
  sound.setAmbient("clock");
  engine.addFx("leaf", [{ x: 102, y: 50, w: 68, h: 80 }, { x: 306, y: 50, w: 68, h: 80 }], 6, ["#c89c4c", "#a47e3e", "#e0bc6c"]);

  const ovono = engine.addActor({ id: "ovono", sheet: "ovono", fw: 36, fh: 64, x: 132, y: 246, z: 10, blinkFrame: 2 });
  const a = engine.addActor({ id: "oa", sheet: "ovisok", fw: 28, fh: 44, x: 186, y: 250, flip: true, frames: [0, 1], z: 12 });
  const b = engine.addActor({ id: "ob", sheet: "ovisok", fw: 28, fh: 44, x: 224, y: 246, flip: true, frames: [2, 3], z: 11 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44, x: 274, y: 250, flip: true, z: 22, blinkFrame: 8 });
  const c = engine.addActor({ id: "oc", sheet: "ovisok", fw: 28, fh: 44, x: 316, y: 248, flip: true, frames: [4, 5], z: 12 });

  await engine.fadeTo(0, 0.7);
  await engine.wait(0.5);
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

// --- 8. Konyha, 1988 este (szó nélküli uborkaroppanás vízfénnyel + sűrített ritmus) ---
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
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front" || tableShimmer <= 0.01) return;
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
  });

  await engine.fadeTo(0, 0.7);
  let outcome = "silent";

  const hotspots = [
    {
      x: 386, iy: 158, range: 36, done: false,
      onUse: async () => {
        sound.play("crunch");
        tableShimmer = 1.0;
        engine.motifs.add("cucumber_bite");
        await engine.wait(0.7);
      },
    },
    {
      x: 138, iy: 176, range: 36, done: false,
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

// --- 9. BOMIDO · este (1., 2. és 3. ág!) ---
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

  const res = state.resolution || 3;
  await engine.fadeTo(0, 0.7);
  await engine.walkTo(bluem, 198, 44);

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

// --- 9b. Lakás · este (3. ág: kobalt eső vs meleg lámpafény + Terrence teával) ---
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

  await engine.fadeTo(0, 0.85);
  await engine.walkTo(bluem, 326, 38);
  bluem.flip = true;
  await engine.say(terrence, "l_t_p3_1");
  await engine.say(bluem, "l_b_p3_1");
  await engine.say(terrence, "l_t_p3_2");
  await engine.say(bluem, "l_b_p3_2");
  await engine.wait(1.1);
  await engine.fadeTo(1, 0.9);
}

// --- 10. Intermezzo: lift -> arany napfény-áttűnés -> Badacsony 1987 -> zöld LED csippanás ---
export async function sceneIntermezzo(engine) {
  engine.clearScene();
  engine.bg = "lift";
  sound.setAmbient("office");
  engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64, x: 240, y: 236, z: 20, shadow: false, blinkFrame: 10 });
  await engine.fadeTo(0, 0.8);
  await engine.wait(2.2);

  // Warm horizontal golden-sunlight wipe straight into 1987 Badacsony!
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
  while (wt < 0.9) {
    wt += await engine.nextFrame();
    wipe = Math.min(1, wt / 0.9);
  }

  engine.actors = [];
  engine.bg = "badacsony";
  engine.addFx("mote", [{ x: 180, y: 40, w: 260, h: 140 }], 14, ["#ffefc0", "#ffd684"]);
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "back") return;
    ctx.fillStyle = "rgba(255,244,194,0.52)";
    for (let i = 0; i < 16; i++) {
      const y = 128 + (i * 5) % 44;
      const x = Math.floor(295 + Math.sin(time * 1.4 + i * 1.7) * 28 + (i % 3) * 14);
      const w = 4 + (i % 5);
      ctx.fillRect(x, y, w, 1);
    }
  });

  // Unfold sunlit veil back into Balaton golden hour
  wt = 0;
  while (wt < 1.0) {
    wt += await engine.nextFrame();
    wipe = Math.max(0, 1 - wt / 1.0);
  }
  engine.overlays = engine.overlays.filter((f) => f !== wipeOverlay);

  await engine.wait(1.4);
  engine.sayHandle(null, "bada_murmur", { whisper: true, draft: false, anchor: { x: 112, y: 118 }, auto: 2.2 });
  await engine.wait(3.8);

  sound.play("ding");
  await engine.fadeTo(1, 0.9, "#141a20");
  engine.clearScene();
  engine.fade = 0;
  await engine.wait(0.45);
  // Silent dark void + tiny emerald-amber badge-reader LED blink + crisp beep (NO "*csipp*" text!)
  sound.play("beep");
  let ledT = 0;
  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front" || ledT <= 0) return;
    ctx.fillStyle = ledT > 0.35 ? "#6ce28c" : "#e8b45c";
    ctx.fillRect(VW / 2 - 2, VH / 2 - 2, 4, 4);
  });
  ledT = 0.7;
  while (ledT > 0) {
    ledT -= await engine.nextFrame();
  }
  await engine.wait(0.5);
}
