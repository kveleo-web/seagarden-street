// Sea Garden — 2. és 3. fejezet + 3 befejezés (Kilépés / Partner / Csend)
// Minden nem-exportált segédfüggvény/konstans ch2_ előtagot kap a single-file IIFE miatt.
import { VW, VH, drawPixelText, measureText } from "./engine.js";
import { runTimingBeat } from "./timing.js";
import { sound } from "./audio.js";
import { explore, drawSparks } from "./scenes.js";
import {
  openIncidentTriageScreen,
  openCaricatureScreen,
  openDanceRhythmScreen,
  openResignationScreen,
  openBleibeTrainingScreen,
} from "./minigames.js";

function ch2_inc(state, field) {
  if (!state) return;
  state[field] = (state[field] || 0) + 1;
}

// =========================================================================
// 2. fejezet · 1. jelenet: Esti ügyelet (23:14, hűlő vacsora, Terrence)
// =========================================================================
export async function sceneEstiUgyelet(engine, state) {
  engine.clearScene();
  engine.bg = "lakas_este";
  engine.setLights([
    { x: 326, y: 138, r: 175, col: [255, 212, 138], str: 0.92 },
    { x: 185, y: 118, r: 145, col: [132, 178, 236], str: 0.45 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 30], strength: 0.36, lights: [{ x: 326, y: 142, r: 155 }] });
  engine.showBanner("ban_ugyelet");
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 151, y: 60, w: 68, h: 112 }], 22, ["rgba(146,178,224,0.44)"]);
  engine.addFx("steam", [{ x: 268, y: 196, w: 12, h: 18 }], 5, ["rgba(246,232,208,0.44)"]);

  const terrence = engine.addActor({
    id: "terrence", sheet: "terrence", fw: 36, fh: 64,
    x: 266, y: 244, flip: false, z: 10, blinkFrame: 4,
  });
  terrence.setTimeline([[0, 2.2, 0.8], [1, 0.9, 0.3], [4, 0.12, 0.02]]);
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 368, y: 246, flip: true, z: 22, blinkFrame: 10,
  });

  let handled = false;
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    // Blinking P1 alert laptop glow on desk right
    ctx.fillStyle = "#18222c";
    ctx.fillRect(326, 186, 14, 7);
    if (!handled && Math.sin(time * 8.5) > 0) {
      ctx.fillStyle = "#f0625a";
      ctx.fillRect(328, 188, 10, 3);
      ctx.fillStyle = "rgba(240,98,90,0.22)";
      ctx.fillRect(322, 180, 22, 14);
    } else if (handled) {
      ctx.fillStyle = "#62b494";
      ctx.fillRect(328, 188, 10, 2);
    }
  });

  await engine.fadeTo(0, 0.7);
  sound.play("alert");

  const hotspots = [
    {
      x: 332, iy: 182, range: 32, clickRange: 32, done: false,
      onUse: async () => {
        if (handled) return "__exit__";
        handled = true;
        const res = await openIncidentTriageScreen(engine);
        if (res.choice === "closed") {
          ch2_inc(state, "spoken");
          engine.tension = 0;
          await engine.walkTo(bluem, 304, 48);
          bluem.flip = true;
          await engine.say(terrence, "u2_t_closed");
        } else {
          ch2_inc(state, "swallowed");
          engine.tension = 0.28;
          await engine.sayHandle(null, "u2_plate_cold", { whisper: true, draft: false, anchor: { x: 266, y: 170 }, auto: 1.8 });
          await engine.say(terrence, "u2_t1");
          await engine.say(terrence, "u2_t2");
          await engine.say(bluem, "u2_b_sorry");
          await engine.say(terrence, "u2_t3");
          engine.tension = 0;
        }
        await engine.wait(0.5);
        await engine.fadeTo(1, 0.75);
        return "__exit__";
      },
    },
    {
      x: 266, iy: 174, range: 26, done: false,
      onUse: async () => {
        await engine.say(terrence, "u2_t1");
      },
    },
  ];

  await explore(engine, bluem, { minX: 48, maxX: 422, speed: 48, hotspots });
}

// =========================================================================
// 2. fejezet · 2. jelenet: 1994 Nappali (vendégek, ablakban elsuhanó néni, rajzolás!)
// =========================================================================
export async function sceneKisvaros1994(engine, state) {
  engine.clearScene();
  engine.bg = "nappali_1994";
  engine.setLights([
    { x: 316, y: 134, r: 175, col: [255, 212, 138], str: 0.90 },
    { x: 82, y: 108, r: 120, col: [152, 178, 236], str: 0.48 },
  ]);
  engine.setAtmosphere({ tint: [14, 12, 32], strength: 0.34, lights: [{ x: 316, y: 136, r: 165 }] });
  engine.showBanner("ban_nappali");
  sound.setAmbient("clock");
  engine.addFx("mote", [{ x: 250, y: 90, w: 120, h: 100 }], 8, ["#f6dca0", "#ecd092"]);

  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 36, fh: 64, x: 196, y: 242, flip: false, z: 12 });
  const anyuWS = engine.addWallShadow({ actor: anyu, wallX: 196, wallY: 214, scale: 1.48, demon: 0.14, alpha: 0.40 });
  const bluem = engine.addActor({
    id: "bluem_kamasz", sheet: "bluem_kamasz", fw: 36, fh: 54,
    x: 132, y: 246, flip: false, z: 22, headH: 46, blinkFrame: 9,
  });

  let auntPassT = 0;
  let auntDone = false;
  let padDone = false;

  const ch2WinOverlay = (ctx, time, phase) => {
    if (phase !== "back") return;
    // Winking aunt silhouette strolling softly past the shuttered left window (x: 38..126, y: 56..158)
    auntPassT = (auntPassT + 0.016) % 8.5;
    if (auntPassT < 3.6) {
      const ax = Math.floor(44 + (auntPassT / 3.6) * 70);
      ctx.save();
      ctx.beginPath();
      ctx.rect(38, 56, 88, 102);
      ctx.clip();
      ctx.fillStyle = "rgba(18,16,34,0.88)";
      ctx.fillRect(ax + 1, 95, 8, 8);   // head
      ctx.fillRect(ax - 1, 93, 4, 4);   // hair bun
      ctx.fillRect(ax - 1, 104, 12, 18); // coat shoulders & torso
      ctx.fillRect(ax - 3, 122, 16, 22); // flared coat hem
      ctx.fillRect(ax + 1, 144, 3, 12);  // legs
      ctx.fillRect(ax + 6, 144, 3, 12);
      // Warm rim edge on window side
      ctx.fillStyle = "rgba(162,184,224,0.34)";
      ctx.fillRect(ax + 9, 104, 1, 18);
      if (Math.sin(time * 4.5) > 0.45) {
        ctx.fillStyle = "#ffe084";
        ctx.fillRect(ax + 6, 98, 2, 1); // quick wink
      }
      ctx.restore();
    }
    // Soft glowing prompt spark above coffee table sketchpad (x: 282, y: 194)
    if (!padDone && Math.sin(time * 4) > 0.1) {
      ctx.fillStyle = "#ffe28a";
      ctx.fillRect(284, 186, 3, 3);
    }
  };
  engine.overlays.push(ch2WinOverlay);

  await engine.fadeTo(0, 0.7);
  engine.sayHandle(null, "kv_aunt_plaque", { plaque: true, anchor: { x: 82, y: 46 }, auto: 2.3, draft: false });

  const hotspots = [
    {
      x: 86, iy: 112, range: 36, clickRange: 34, done: false,
      onUse: async () => {
        if (auntDone) return;
        auntDone = true;
        engine.setCamera(1.08, 124, 178);
        anyuWS.targetDemon = 0.62;
        await engine.say(anyu, "nv_aunt_win");
        const out = await runTimingBeat(engine, {
          steps: [
            { type: "speak", actor: anyu, key: "kv_aunt_2", hold: 0.7 },
            { type: "pause", sec: 1.6 },
          ],
          bluem,
          interruptKey: "kv_aunt_b_ok",
          mode: "child",
          onPulse: (isPause, interrupted) => {
            anyuWS.targetDemon = interrupted ? 0.90 : (isPause ? 0.25 : 0.70);
          },
        });
        anyuWS.targetDemon = 0.08;
        engine.setCamera(1.0);
        if (out === "spoke" || out === "sharp") {
          ch2_inc(state, "spoken");
          await engine.say(bluem, "kv_aunt_b_ok");
          sound.play("combo");
        } else {
          ch2_inc(state, "swallowed");
          await engine.say(bluem, "kv_aunt_b_skip");
        }
        hotspots[0].done = true;
      },
    },
    {
      x: 374, iy: 128, range: 34, done: false,
      onUse: async () => {
        await engine.say(null, "nv_uncle", { anchor: { x: 374, y: 122 }, auto: 2.0 });
        hotspots[1].done = true;
      },
    },
    {
      x: 282, iy: 192, range: 44, clickRange: 44, done: false,
      onUse: async () => {
        if (padDone) return "__exit__";
        padDone = true;
        bluem.flip = false;
        await engine.say(anyu, "kv_mom_1");
        await engine.say(anyu, "kv_mom_2");
        const drawChoice = await openCaricatureScreen(engine);
        if (drawChoice === "polite") {
          ch2_inc(state, "swallowed");
          await engine.say(anyu, "kv_mom_3");
        } else {
          ch2_inc(state, "spoken");
          await engine.say(anyu, "kv_guest_cat");
        }
        await engine.sayHandle(null, "kv_mama_gp", { whisper: true, draft: false, anchor: { x: 240, y: 64 }, auto: 2.6 });
        await engine.wait(0.8);
        await engine.fadeTo(1, 0.8);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, {
    minX: 48, maxX: 416, speed: 46, hotspots,
    hopFrame: 8, hopPower: 182,
  });
}

// =========================================================================
// 2. fejezet · 3. jelenet: Táncstúdió Pest (élő tükörkép, belső reflektorfényes ritmusjáték)
// =========================================================================
export async function sceneTancstudio(engine, state) {
  engine.clearScene();
  engine.bg = "tancstudio";
  engine.setLights([
    { x: 74, y: 118, r: 155, col: [148, 182, 236], str: 0.72 },
    { x: 292, y: 132, r: 195, col: [255, 224, 156], str: 0.52 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 30], strength: 0.30, lights: [{ x: 230, y: 154, r: 185 }] });
  engine.showBanner("ban_tanc");
  sound.setAmbient("office");
  engine.addFx("mote", [{ x: 80, y: 40, w: 320, h: 120 }], 12, ["#f6e4b8", "#ecd298"]);

  const teacher = engine.addActor({
    id: "teacher", sheet: "ovono", fw: 36, fh: 64,
    x: 342, y: 232, flip: true, frames: [0, 1], fps: 1.2, z: 16, blinkFrame: 2,
  });
  const teacherWS = engine.addWallShadow({ actor: teacher, wallX: 342, wallY: 202, scale: 1.38, demon: 0.12, alpha: 0.42 });
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 186, y: 232, flip: false, z: 22, blinkFrame: 10,
  });
  if (state && (state.swallowed || 0) >= 2) engine.thornActor = bluem;

  // Live mirrored reflection inside mirror glass (x: 152..433, y: 66..202), behind wooden barre (y: 163)!
  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "back") return;
    if (!bluem.visible || !bluem.img) return;
    ctx.save();
    ctx.beginPath();
    ctx.rect(153, 67, 279, 134);
    ctx.clip();
    ctx.globalAlpha = 0.28;
    const renderFrame = bluem.blinkT > 0 && bluem.blinkFrame !== null ? bluem.blinkFrame : bluem.frame;
    const sx = renderFrame * bluem.fw;
    const mx = Math.floor(bluem.x - bluem.fw / 2);
    const my = Math.floor(200 - (bluem.fh - 2) - (bluem.zOff || 0) * 0.85);
    if (!bluem.flip) {
      ctx.translate(mx + bluem.fw, my);
      ctx.scale(-1, 1);
      ctx.drawImage(bluem.img, sx, 0, bluem.fw, bluem.fh, 0, 0, bluem.fw, bluem.fh);
    } else {
      ctx.drawImage(bluem.img, sx, 0, bluem.fw, bluem.fh, mx, my, bluem.fw, bluem.fh);
    }
    ctx.restore();

    ctx.fillStyle = "#8a5c36";
    ctx.fillRect(152, 163, 281, 4);
    ctx.fillStyle = "#c29262";
    ctx.fillRect(152, 163, 281, 1);
  });

  await engine.fadeTo(0, 0.7);

  let danced = false;
  const hotspots = [
    {
      x: 452, iy: 192, range: 36, done: false,
      onUse: async () => {
        sound.play("bag");
        await engine.say(null, "tc_bar_plaque", { plaque: true, anchor: { x: 404, y: 156 }, auto: 2.0, draft: false });
      },
    },
    {
      x: 342, iy: 156, range: 44, clickRange: 42, done: false,
      onUse: async () => {
        if (danced) return "__exit__";
        danced = true;
        await engine.say(teacher, "tc_t1");
        bluem.visible = false;
        const r = await openDanceRhythmScreen(engine);
        bluem.visible = true;
        if (r.hits >= 8) {
          sound.play("combo");
          engine.flash("#ffecc4", 0.16, 0.15);
        }
        engine.setCamera(1.10, 290, 198);
        teacherWS.targetDemon = 0.72;
        const out = await runTimingBeat(engine, {
          steps: [
            { type: "speak", actor: teacher, key: "tc_verdict_1", hold: 0.7 },
            { type: "speak", actor: teacher, key: "tc_verdict_2", hold: 0.7 },
            { type: "pause", sec: 1.7 },
            { type: "speak", actor: teacher, key: "tc_verdict_3", hold: 0.7 },
          ],
          bluem,
          interruptKey: "tc_b_sharp",
          mode: "adult",
          onPulse: (isPause, interrupted) => {
            teacherWS.targetDemon = interrupted ? 0.96 : (isPause ? 0.25 : 0.78);
          },
        });
        teacherWS.targetDemon = 0.08;
        engine.setCamera(1.0);
        if (out === "sharp") {
          ch2_inc(state, "sharp");
          ch2_inc(state, "spoken");
          await engine.say(teacher, "tc_t_after_sharp");
        } else if (out === "spoke") {
          ch2_inc(state, "spoken");
          await engine.say(bluem, "tc_b_ok");
          await engine.say(teacher, "tc_t_after_ok");
        } else {
          ch2_inc(state, "swallowed");
          await engine.say(teacher, "tc_t_after_ok");
        }
        await engine.wait(0.6);
        await engine.fadeTo(1, 0.8);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 110, maxX: 448, speed: 50, hotspots });
}

// =========================================================================
// 3. fejezet · Bleibe iroda este (csocsószoba, Bleibe kötelező oktatás, Marci 6 ügynöke, felmondás)
// =========================================================================
export async function sceneToborzo(engine, state) {
  engine.clearScene();
  engine.bg = "iroda";
  engine.fg = "iroda_fg";
  engine.setLights([
    { x: 426, y: 124, r: 175, col: [142, 178, 232], str: 0.58 },
    { x: 218, y: 158, r: 115, col: [244, 152, 72], str: 0.65 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 32], strength: 0.36, lights: [{ x: 218, y: 154, r: 125 }, { x: 426, y: 124, r: 145 }] });
  engine.showBanner("ban_toborzo");
  sound.setAmbient("office");
  engine.addFx("rain", [{ x: 376, y: 46, w: 100, h: 158 }], 20, ["rgba(182,208,224,0.34)"]);

  const marci = engine.addActor({ id: "marci", sheet: "kollegak", fw: 36, fh: 64, x: 116, y: 234, flip: true, z: 10, headH: 48, shadow: false });
  marci.setTimeline([[0, 0.35, 0.14], [1, 0.18, 0.06], [0, 1.1, 0.45]]);
  const marciWS = engine.addWallShadow({ actor: marci, wallX: 116, wallY: 204, scale: 1.4, demon: 0.25, alpha: 0.38 });
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 68, y: 254, flip: false, z: 22, headH: 68, blinkFrame: 10,
  });
  if (state && (state.swallowed || 0) >= 2) engine.thornActor = bluem;

  let foosGlow = 0;
  let planeX = 48;
  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      // Self-playing glass-walled BLEIBE KIND foosball booth (x: 164..236, y: 106..172)
      const near = Math.abs(bluem.x - 200) < 58;
      foosGlow += ((near ? 1 : 0.18) - foosGlow) * 0.08;
      if (foosGlow > 0.08) {
        ctx.save();
        ctx.globalAlpha = foosGlow * 0.65;
        ctx.fillStyle = "#1c4a52";
        ctx.fillRect(164, 106, 72, 66);
        ctx.fillStyle = "#286e58";
        ctx.fillRect(184, 152, 32, 10);
        // Self-moving tiny rods + bouncing white ball
        const ballX = Math.floor(199 + Math.sin(time * 5.2) * 11);
        const ballY = Math.floor(156 + Math.cos(time * 7.1) * 3);
        ctx.fillStyle = "#fff8e8";
        ctx.fillRect(ballX, ballY, 2, 2);
        ctx.restore();
      }
      // Drifting paper airplane across upper office air
      planeX = (planeX + 0.35) % 520;
      const px = Math.floor(planeX - 20);
      const py = Math.floor(66 + Math.sin(planeX * 0.04) * 5);
      ctx.fillStyle = "#f2ecdc";
      ctx.fillRect(px, py, 8, 2);
      ctx.fillRect(px + 2, py + 2, 4, 1);
      ctx.fillStyle = "#b8c0d4";
      ctx.fillRect(px + 1, py - 1, 5, 1);
    }
    if (phase !== "front") return;
    // 6 glowing green AI-agent dots humming above Marci's screen
    for (let i = 0; i < 6; i++) {
      const gx = 98 + i * 7;
      const gy = 178 + Math.round(Math.sin(time * 6 + i * 1.1) * 1);
      ctx.fillStyle = Math.sin(time * 7 + i) > -0.2 ? "#68f09c" : "#28583e";
      ctx.fillRect(gx, gy, 3, 3);
    }
    // Orange blinking Bleibe mandatory training badge above desk 2 (x: 218)
    if (Math.sin(time * 5) > -0.1) {
      ctx.fillStyle = "#e47a32";
      ctx.fillRect(214, 178, 8, 5);
      ctx.fillStyle = "#fff4dc";
      ctx.fillRect(216, 179, 4, 3);
    }
    // Soft mint recruiter ping over right desk (x: 328)
    if (Math.sin(time * 3.8) > 0.2) {
      ctx.fillStyle = "#62f0d4";
      ctx.fillRect(326, 178, 5, 4);
    }
  });

  await engine.fadeTo(0, 0.7);
  let talkedMarci = false;

  const hotspots = [
    {
      x: 116, iy: 184, range: 32, clickRange: 30, done: false,
      onUse: async () => {
        if (talkedMarci) return;
        talkedMarci = true;
        marciWS.targetDemon = 0.55;
        engine.setCamera(1.08, 128, 198);
        await engine.say(marci, "ch3_m1");
        await engine.say(marci, "ch3_m2");
        await engine.say(marci, "ch3_m3");
        await engine.say(bluem, "ch3_b_1");
        marciWS.targetDemon = 0.1;
        engine.setCamera(1.0);
        hotspots[0].done = true;
      },
    },
    {
      x: 218, iy: 184, range: 28, clickRange: 28, done: false,
      onUse: async () => {
        await openBleibeTrainingScreen(engine);
      },
    },
    {
      x: 328, iy: 184, range: 36, clickRange: 36, done: false,
      onUse: async () => {
        const choice = await openResignationScreen(engine);
        if (choice === "send") {
          if (state) state.ending = "kilepes";
        } else {
          if (choice === "tickets") ch2_inc(state, "swallowed");
          if (state && (state.swallowed || 0) >= 4) state.ending = "csend";
          else if (state) state.ending = "partner";
        }
        await engine.fadeTo(1, 0.9);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 34, maxX: 444, speed: 48, hotspots });
}

// =========================================================================
// 3 befejezés: Kilépés (A) · Partner (B) · Csend (C)
// =========================================================================
export async function sceneEnding(engine, state) {
  const ending = (state && state.ending) || "partner";
  engine.clearScene();
  engine.tension = 0;
  engine.flicker = 0;

  if (ending === "kilepes") {
    engine.bg = "masik_varos";
    engine.setLights([{ x: 240, y: 74, r: 300, col: [255, 232, 186], str: 0.42 }]);
    sound.setAmbient("balaton");
    engine.addFx("leaf", [{ x: 16, y: 30, w: 448, h: 170 }], 12, ["#e0b052", "#c8863c", "#f0cf7a"]);
    const bluem = engine.addActor({
      id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
      x: 136, y: 214, flip: false, z: 22, blinkFrame: 10,
    });
    engine.overlays.push((ctx, time, phase) => {
      if (phase !== "front") return;
      if (Math.sin(time * 2.5) > 0) {
        ctx.fillStyle = "rgba(255,250,232,0.52)";
        ctx.fillRect(132, 232, 218, 2);
      }
    });
    await engine.fadeTo(0, 0.9);
    await engine.sayHandle(null, "end_a_plaque", { plaque: true, anchor: { x: 240, y: 54 }, auto: 2.6, draft: false });
    await engine.walkTo(bluem, 240, 42);
    await engine.say(null, "end_a_sign", { plaque: true, anchor: { x: 240, y: 186 }, auto: 2.0, draft: false });
    await engine.say(bluem, "end_a_b");
    await engine.wait(1.0);
    await engine.fadeTo(1, 1.0);
  } else if (ending === "csend") {
    engine.bg = "feher_szoba";
    engine.setLights([{ x: 304, y: 108, r: 240, col: [248, 246, 232], str: 0.40 }]);
    sound.stopAmbient();
    engine.addFx("steam", [{ x: 169, y: 140, w: 12, h: 20 }], 6, ["rgba(248,242,232,0.62)"]);
    engine.addFx("mote", [{ x: 180, y: 40, w: 220, h: 140 }], 10, ["#f8f0dc", "#e8dec8"]);
    await engine.fadeTo(0, 1.0, "#dce2e6");
    await engine.sayHandle(null, "end_c_plaque", { plaque: true, anchor: { x: 240, y: 54 }, auto: 2.6, draft: false });
    await engine.wait(0.8);
    sound.play("step");
    await engine.wait(0.75);
    sound.play("step");
    await engine.wait(0.7);
    await engine.say(null, "end_c_line", { whisper: true, draft: false, anchor: { x: 240, y: 108 }, auto: 2.6 });
    await engine.wait(1.4);
    await engine.fadeTo(1, 1.2, "#dce2e6");
  } else {
    engine.bg = "lakas_este";
    engine.setLights([
      { x: 326, y: 138, r: 175, col: [255, 212, 138], str: 0.90 },
      { x: 185, y: 118, r: 130, col: [132, 178, 236], str: 0.42 },
    ]);
    engine.setAtmosphere({ tint: [12, 12, 30], strength: 0.34, lights: [{ x: 326, y: 142, r: 165 }] });
    sound.setAmbient("rain");
    engine.addFx("rain", [{ x: 151, y: 60, w: 68, h: 112 }], 14, ["rgba(146,178,224,0.34)"]);
    engine.addFx("steam", [{ x: 274, y: 196, w: 8, h: 18 }], 5, ["rgba(246,232,208,0.48)"]);
    engine.addFx("mote", [{ x: 256, y: 108, w: 114, h: 98 }], 12, ["#f8de96", "#ecb86a"]);
    const terrence = engine.addActor({
      id: "terrence", sheet: "terrence", fw: 36, fh: 64,
      x: 266, y: 244, flip: false, z: 10, blinkFrame: 4,
    });
    const bluem = engine.addActor({
      id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
      x: 320, y: 246, flip: true, z: 22, blinkFrame: 10,
    });
    await engine.fadeTo(0, 0.9);
    await engine.say(terrence, "end_b_t1");
    await engine.say(terrence, "end_b_t2");
    await engine.say(bluem, "end_b_b");
    await engine.say(terrence, "end_b_t3");
    await engine.wait(1.2);
    await engine.fadeTo(1, 1.1);
  }
}
