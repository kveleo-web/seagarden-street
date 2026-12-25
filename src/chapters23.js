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
// 2. fejezet · 2. jelenet: Kisváros, 1994 (kacsintós néni, függönyök, karikatúra)
// =========================================================================
export async function sceneKisvaros1994(engine, state) {
  engine.clearScene();
  engine.bg = "kisvaros_1994";
  sound.setAmbient("clock");
  engine.addFx("leaf", [{ x: 20, y: 40, w: 440, h: 160 }], 12, ["#c88e42", "#9e5c3a", "#e6b868"]);

  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 36, fh: 64, x: 408, y: 236, flip: true, z: 10 });
  const aunt = engine.addActor({ id: "aunt", sheet: "ovono", fw: 36, fh: 64, x: 86, y: 236, flip: false, z: 10, blinkFrame: 2 });
  const auntWS = engine.addWallShadow({ actor: aunt, wallX: 86, wallY: 222, scale: 1.48, demon: 0.14, alpha: 0.42 });
  const bluem = engine.addActor({
    id: "bluem_kamasz", sheet: "bluem_kamasz", fw: 36, fh: 54,
    x: 158, y: 238, flip: false, z: 22, headH: 46, blinkFrame: 9,
  });

  // 3 twitching shuttered windows aligned to v8 kisvaros_1994.png (wx-19..wx+19, y: 151..188)
  const curtainX = [113, 238, 342];
  let activeCurtain = 1;
  let curtainTimer = 1.6;
  let greeted = 0;
  let auntDone = false;
  let padDone = false;

  const ch2CurtainOverlay = (ctx, time, phase) => {
    if (phase !== "front") return;
    for (let i = 0; i < curtainX.length; i++) {
      const wx = curtainX[i];
      const open = i === activeCurtain;
      const shift = open ? 6 + Math.round(Math.sin(time * 7) * 1) : 0;

      // Sweeping amber spotlight cone + warm glow behind active curtain
      if (open) {
        ctx.save();
        ctx.fillStyle = "rgba(255,216,128,0.14)";
        ctx.beginPath();
        ctx.moveTo(wx - 14, 152);
        ctx.lineTo(wx + 14, 152);
        ctx.lineTo(wx + 34 + Math.sin(time * 3) * 6, 232);
        ctx.lineTo(wx - 34 + Math.sin(time * 3) * 6, 232);
        ctx.closePath();
        ctx.fill();
        ctx.restore();

        ctx.fillStyle = "#c89c54";
        ctx.fillRect(wx + 1, 153, 15, 33);
        ctx.fillStyle = "#3a2e26";
        ctx.fillRect(wx + 3, 168, 6, 10);
        ctx.fillStyle = "#221a16";
        ctx.fillRect(wx + 5, 171, 2, 2);
      }

      // Paired sheer ivory curtains inside panes (wx-17..wx+17, y: 152..187)
      ctx.save();
      ctx.beginPath();
      ctx.rect(wx - 17, 152, 35, 35);
      ctx.clip();
      ctx.fillStyle = "rgba(232,226,210,0.72)";
      ctx.fillRect(wx - 17, 152, 16, 35);
      ctx.fillRect(wx + 2 + shift, 152, 16, 35);
      ctx.fillStyle = "rgba(182,172,150,0.52)";
      for (const fx of [-13, -9, -5]) ctx.fillRect(wx + fx, 152, 1, 35);
      for (const fx of [5, 9, 13]) ctx.fillRect(wx + fx + shift, 152, 1, 35);
      ctx.restore();

      // Redraw wooden cross mullions ON TOP so curtains sit cleanly behind panes
      ctx.fillStyle = "#4a382c";
      ctx.fillRect(wx - 1, 151, 3, 37);
      ctx.fillRect(wx - 18, 167, 36, 3);

      // Subtle winking golden spark above open curtain
      if (open && Math.sin(time * 6) > 0.25) {
        ctx.fillStyle = "#ffe084";
        ctx.fillRect(wx + 3, 141, 3, 3);
      }
    }
  };
  engine.overlays.push(ch2CurtainOverlay);

  await engine.fadeTo(0, 0.7);
  engine.sayHandle(null, "kv_aunt_plaque", { plaque: true, anchor: { x: 112, y: 120 }, auto: 2.3, draft: false });

  const hotspots = [
    {
      x: 86, iy: 162, range: 32, clickRange: 30, done: false,
      onUse: async () => {
        if (auntDone) return;
        auntDone = true;
        engine.setCamera(1.10, 118, 198);
        auntWS.targetDemon = 0.65;
        await engine.say(aunt, "kv_aunt_1");
        const out = await runTimingBeat(engine, {
          steps: [
            { type: "speak", actor: aunt, key: "kv_aunt_2", hold: 0.75 },
            { type: "pause", sec: 1.7 },
          ],
          bluem,
          interruptKey: "kv_aunt_b_ok",
          mode: "child",
          onPulse: (isPause, interrupted) => {
            auntWS.targetDemon = interrupted ? 0.92 : (isPause ? 0.28 : 0.72);
          },
        });
        auntWS.targetDemon = 0.08;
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
      x: 238, iy: 168, range: 34, done: false,
      onUse: async () => {
        if (activeCurtain >= 0) {
          greeted++;
          sound.play("combo");
          engine.flash("#fff0cc", 0.14, 0.1);
          await engine.say(bluem, "kv_aunt_b_ok");
          if (greeted >= 1) hotspots[1].done = true;
        }
      },
    },
    {
      x: 408, iy: 162, range: 36, clickRange: 34, done: false,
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
    minX: 44, maxX: 428, speed: 46, hotspots,
    hopFrame: 8, hopPower: 182,
    onTick: (_p, dt) => {
      curtainTimer -= dt;
      if (curtainTimer <= 0) {
        curtainTimer = 2.0 + Math.random() * 1.4;
        activeCurtain = (activeCurtain + 1) % curtainX.length;
        sound.play("curtain");
      }
    },
  });
}

// =========================================================================
// 2. fejezet · 3. jelenet: Táncstúdió Pest (élő tükörkép, 4-sávos ritmusjáték)
// =========================================================================
export async function sceneTancstudio(engine, state) {
  engine.clearScene();
  engine.bg = "tancstudio";
  sound.setAmbient("office");
  engine.addFx("mote", [{ x: 80, y: 40, w: 320, h: 120 }], 12, ["#f6e4b8", "#ecd298"]);

  // Standing teacher (ovono standing frames [0, 1], grounded on parquet!)
  const teacher = engine.addActor({
    id: "teacher", sheet: "ovono", fw: 36, fh: 64,
    x: 342, y: 232, flip: true, frames: [0, 1], fps: 1.2, z: 16, blinkFrame: 2,
  });
  const teacherWS = engine.addWallShadow({ actor: teacher, wallX: 342, wallY: 202, scale: 1.38, demon: 0.12, alpha: 0.42 });
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 186, y: 232, flip: false, z: 22, blinkFrame: 10,
  });

  // Live mirrored reflection inside v8 mirror glass (x: 152..433, y: 66..202), behind wooden barre (y: 163)!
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

    // Redraw horizontal oak ballet barre ON TOP of reflection so Bluem reflects behind it
    ctx.fillStyle = "#8a5c36";
    ctx.fillRect(152, 163, 281, 4);
    ctx.fillStyle = "#b28252";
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
        const r = await openDanceRhythmScreen(engine);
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
// 3. fejezet · Marci 6 AI-ügynöke, toborzó levél, hold-to-send felmondás
// =========================================================================
export async function sceneToborzo(engine, state) {
  engine.clearScene();
  engine.bg = "iroda";
  engine.fg = "iroda_fg";
  sound.setAmbient("office");
  engine.addFx("rain", [{ x: 376, y: 46, w: 100, h: 158 }], 20, ["rgba(182,208,224,0.34)"]);

  const marci = engine.addActor({ id: "marci", sheet: "kollegak", fw: 36, fh: 64, x: 116, y: 234, flip: true, z: 10, headH: 48, shadow: false });
  marci.setTimeline([[0, 0.35, 0.14], [1, 0.18, 0.06], [0, 1.1, 0.45]]);
  const marciWS = engine.addWallShadow({ actor: marci, wallX: 116, wallY: 204, scale: 1.4, demon: 0.25, alpha: 0.38 });
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 68, y: 254, flip: false, z: 22, headH: 68, blinkFrame: 10,
  });

  // Dusk shade + 6 tiny glowing green AI-agent dots humming above Marci's screen
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    ctx.fillStyle = "rgba(14,18,34,0.22)";
    ctx.fillRect(0, 0, VW, VH);
    for (let i = 0; i < 6; i++) {
      const gx = 98 + i * 7;
      const gy = 178 + Math.round(Math.sin(time * 6 + i * 1.1) * 1);
      ctx.fillStyle = Math.sin(time * 7 + i) > -0.2 ? "#68f09c" : "#28583e";
      ctx.fillRect(gx, gy, 3, 3);
    }
    // Soft mint recruiter ping over right desk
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
