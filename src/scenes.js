// Sea Garden — az összes jelenet (Antigravity pixelart változat)
import { VW, VH, drawPixelText, measureText } from "./engine.js";
import { runTimingBeat } from "./timing.js";
import { sound } from "./audio.js";

// Segédfüggvény: sétálható tér közös kezelővel (←/→, A/D, kattintás, Gamepad)
async function explore(engine, player, { minX = 24, maxX = 456, speed = 46, hotspots = [], autoCheck = null, walkAnim = [2, 3, 4, 5], idleAnim = [0, 1] }) {
  engine.hotspots = hotspots;
  engine.setHint("hint_walk");
  let stepT = 0;

  while (true) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;

    // Movement input (keyboard/gamepad OR click-to-walk)
    let dir = engine.input.dir();
    if (dir !== 0) {
      engine.input.clickTargetX = null;
    } else if (engine.input.clickTargetX !== null) {
      const dx = engine.input.clickTargetX - player.x;
      if (Math.abs(dx) > 4) dir = dx > 0 ? 1 : -1;
      else engine.input.clickTargetX = null;
    }

    if (dir !== 0) {
      player.x = Math.max(minX, Math.min(maxX, player.x + dir * speed * dt));
      player.flip = dir < 0;
      player.setAnim(walkAnim, 6.5);
      stepT += dt;
      if (stepT > 0.34) {
        stepT = 0;
        sound.play("step");
      }
    } else {
      player.setAnim(idleAnim, 1.8);
    }

    // Highlight nearest active hotspot within reach
    let near = null;
    for (const h of hotspots) {
      h.active = !h.done && Math.abs(player.x - h.x) <= (h.range ?? 28);
      if (h.active && (!near || Math.abs(player.x - h.x) < Math.abs(player.x - near.x))) {
        near = h;
      }
    }

    // Optional proximity auto-trigger
    if (autoCheck) {
      const hit = autoCheck(player);
      if (hit) {
        engine.hotspots = [];
        engine.setHint("");
        return await hit();
      }
    }

    // Handle click directly onto hotspot OR Space/Enter/A near hotspot
    const clicked = engine.input.consumeClick();
    const acted = engine.input.consumeAction();
    if (clicked) {
      // Did player click directly on a hotspot while close enough?
      const hitHot = hotspots.find((h) => !h.done && Math.abs(clicked.x - h.x) <= (h.clickRange ?? 28) && Math.abs(player.x - h.x) <= 58);
      if (hitHot) {
        engine.input.clickTargetX = null;
        engine.setHint("");
        player.setAnim(idleAnim, 1.8);
        player.flip = hitHot.x < player.x;
        const ret = await hitHot.onUse();
        if (ret === "__exit__") {
          engine.hotspots = [];
          return;
        }
        engine.setHint("hint_walk");
        continue;
      }
      // Otherwise let click-to-walk move toward clicked x
      engine.input.clickTargetX = clicked.x;
      continue;
    }

    if (acted && near) {
      engine.input.clickTargetX = null;
      engine.setHint("");
      player.setAnim(idleAnim, 1.8);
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

// --- 1. Lakás · reggel ---
export async function sceneLakasReggel(engine) {
  engine.clearScene();
  engine.bg = "lakas";
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 148, y: 58, w: 74, h: 118 }], 18, ["rgba(182,202,210,0.45)", "rgba(210,224,230,0.28)"]);

  const terrence = engine.addActor({ id: "terrence", sheet: "terrence", fw: 32, fh: 64, x: 266, y: 244, flip: true, z: 10 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 32, fh: 64, x: 148, y: 246, flip: false, z: 22 });

  await engine.fadeTo(0, 0.7);
  await engine.wait(0.35);

  let talkedTerrence = false;
  const hotspots = [
    {
      x: 74, iy: 158, range: 34, done: false,
      onUse: async () => {
        await engine.say(bluem, "l_piano1");
        await engine.say(bluem, "l_piano2");
      },
    },
    {
      x: 306, iy: 158, range: 30, done: false,
      onUse: async () => {
        await engine.say(bluem, "l_perfume1");
        await engine.say(bluem, "l_perfume2");
      },
    },
    {
      x: 266, iy: 176, range: 30, done: false,
      onUse: async () => {
        talkedTerrence = true;
        await engine.say(terrence, "l_t1");
        await engine.say(bluem, "l_b1");
        await engine.say(terrence, "l_t2");
        hotspots[2].done = true;
      },
    },
    {
      x: 412, iy: 170, range: 32, done: false,
      onUse: async () => {
        if (!talkedTerrence) {
          await engine.say(bluem, "l_door_locked");
        }
        await engine.fadeTo(1, 0.65);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 46, maxX: 422, speed: 46, hotspots });
}

// --- 2. Utca · reggel (BOMIDO kirakat, 1988-as FLIDA villanás-visszhang) ---
export async function sceneUtcaReggel(engine) {
  engine.clearScene();
  engine.bg = "utca_plaza";
  engine.reflectY = 248;
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: 252 }], 60, ["rgba(182,202,212,0.34)", "rgba(210,224,230,0.22)"]);

  let echoAlpha = 0;
  let echoDone = false;
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "back" || echoAlpha <= 0.01) return;
    ctx.save();
    ctx.globalAlpha = echoAlpha;
    ctx.drawImage(engine.assets.utca_flida_echo, 171, 144, 138, 78);
    ctx.restore();
  });

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 32, fh: 64, x: 52, y: 248, flip: false, z: 22 });
  await engine.fadeTo(0, 0.65);

  const hotspots = [
    {
      x: 96, iy: 196, range: 30, done: false,
      onUse: async () => {
        await engine.say(bluem, "u_shutter");
      },
    },
    {
      x: 240, iy: 184, range: 34, done: false,
      onUse: async () => {
        // Subtle Twin Peaks / Oxenfree window reflection flicker (no glitch, just quiet echo!)
        for (let i = 0; i < 20; i++) {
          await engine.nextFrame();
          echoAlpha = Math.sin((i / 19) * Math.PI) * 0.72;
        }
        echoAlpha = 0;
        echoDone = true;
        await engine.say(bluem, "u_echo_1");
        await engine.say(bluem, "u_echo_2");
        hotspots[1].done = true;
      },
    },
    {
      x: 446, iy: 196, range: 28, done: false,
      onUse: async () => {
        if (!echoDone) await engine.say(bluem, "u_go", { auto: 1.0 });
        await engine.fadeTo(1, 0.65);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, {
    minX: 28, maxX: 458, speed: 48, hotspots,
    autoCheck: (p) => {
      if (!echoDone && Math.abs(p.x - 240) < 18) {
        echoDone = true;
        // Soft passive glimpse as Bluem walks past the glass
        (async () => {
          for (let i = 0; i < 26; i++) {
            await engine.nextFrame();
            echoAlpha = Math.sin((i / 25) * Math.PI) * 0.62;
          }
          echoAlpha = 0;
        })();
      }
      return null;
    },
  });
}

// --- 3. Iroda · hétfő (átírt kollégák: Marci, Nóra, Klára + 3-irányú felnőtt ritmus) ---
export async function sceneIroda(engine, state) {
  engine.clearScene();
  engine.bg = "iroda";
  sound.setAmbient("office");
  engine.addFx("rain", [{ x: 372, y: 50, w: 104, h: 150 }], 16, ["rgba(182,202,212,0.3)"]);

  const marci = engine.addActor({ id: "marci", sheet: "kollegak", fw: 32, fh: 64, x: 168, y: 242, flip: true, frames: [0, 1], z: 10 });
  const nora = engine.addActor({ id: "nora", sheet: "kollegak", fw: 32, fh: 64, x: 268, y: 242, flip: false, frames: [2, 3], z: 10 });
  const klara = engine.addActor({ id: "klara", sheet: "kollegak", fw: 32, fh: 64, x: 344, y: 242, flip: true, frames: [4, 5], z: 10 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 32, fh: 64, x: 76, y: 244, flip: false, z: 22 });

  await engine.fadeTo(0, 0.7);
  let talkedMarci = false;

  const hotspots = [
    {
      x: 168, iy: 174, range: 32, done: false,
      onUse: async () => {
        talkedMarci = true;
        marci.flip = bluem.x < marci.x;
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
        hotspots[0].done = true;
      },
    },
    {
      x: 268, iy: 176, range: 30, done: false,
      onUse: async () => {
        nora.flip = bluem.x < nora.x;
        await engine.say(nora, "i_nora_1");
        await engine.say(nora, "i_nora_2");
        await engine.say(bluem, "i_nora_b");
        await engine.say(nora, "i_nora_3");
        hotspots[1].done = true;
      },
    },
    {
      x: 344, iy: 176, range: 30, done: false,
      onUse: async () => {
        klara.flip = bluem.x < klara.x;
        await engine.say(klara, "i_klara_1");
        await engine.say(klara, "i_klara_2");
        await engine.say(bluem, "i_klara_b");
        hotspots[2].done = true;
      },
    },
    {
      x: 440, iy: 186, range: 28, done: false,
      onUse: async () => {
        if (!talkedMarci) await engine.say(bluem, "i_win");
        await engine.fadeTo(1, 0.7);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 52, maxX: 452, speed: 46, hotspots });
}

// --- 4. Kantin · ebéd (szöveg nélküli ritmus + vízfény az asztalon) ---
export async function sceneKantin(engine) {
  engine.clearScene();
  engine.bg = "kantin";
  engine.fg = "kantin_asztal";
  sound.setAmbient("canteen");
  engine.addFx("leaf", [{ x: 10, y: 50, w: 460, h: 140 }], 8, ["#9c8962", "#86775a", "#b09c70"]);

  const bluem = engine.addActor({
    id: "bluem_ul", sheet: "bluem_ul", fw: 32, fh: 36,
    x: 214, y: 206, footOff: 1, frames: [0], z: 10, shadow: false,
  });

  let causticVal = 0;
  const drawFront = (ctx, time, phase) => {
    if (phase === "front") engine._drawCaustics(ctx, causticVal, time);
  };
  engine.overlays.push(drawFront);

  await engine.fadeTo(0, 0.8);

  // Accelerating stress bites: [pause, moveDur]
  const bites = [
    [1.35, 0.17],
    [0.85, 0.14],
    [0.48, 0.11],
    [0.32, 0.09],
  ];
  for (let i = 0; i < bites.length; i++) {
    const [pause, move] = bites[i];
    const startC = causticVal;
    const targetC = (i + 1) / bites.length;
    let t = 0;
    while (t < pause) {
      t += await engine.nextFrame();
      causticVal = startC + (targetC - startC) * Math.min(1, t / pause);
    }
    causticVal = targetC;
    bluem.frame = 1;
    await engine.wait(move);
    bluem.frame = 2;
    if (i === bites.length - 1) {
      sound.play("crunch");
      await engine.wait(0.28);
      break;
    }
    sound.play("crunch");
    await engine.wait(0.3);
    bluem.frame = 1;
    await engine.wait(move);
    bluem.frame = 0;
  }
}

// --- 5. Átcsúszás (Virág 3 eredeti rajza ködön át + okker FranChia) ---
export async function sceneAtcsuszas(engine) {
  engine.clearScene();
  engine.bg = "ref_uborka";
  engine.fade = 0;
  sound.setAmbient("canteen");
  await engine.wait(0.75);

  const dissolve = async (imgA, imgB, fogA, fogB, dur) => {
    engine.fogDissolve = { imgA, imgB, fogA, fogB, progress: 0 };
    let t = 0;
    while (t < dur) {
      t += await engine.nextFrame();
      if (!engine.fogDissolve) return;
      engine.fogDissolve.progress = Math.min(1, t / dur);
    }
    engine.fogDissolve = null;
    engine.bg = imgB;
  };

  // uborka -> tavacska (soft sage -> misty cyan)
  await dissolve("ref_uborka", "ref_tavacska", [176, 188, 174], [148, 188, 190], 2.2);
  await engine.wait(0.45);
  sound.setAmbient("rain");
  // tavacska -> esős szélvédő
  await dissolve("ref_tavacska", "ref_szelvedo", [148, 188, 190], [116, 146, 148], 2.2);
  await engine.wait(0.5);
  sound.setAmbient("motor");
  // szélvédő -> sárga-okker FranChia kívülről
  await dissolve("ref_szelvedo", "auto_taj", [116, 146, 148], [134, 152, 154], 1.8);
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: VH }], 40, ["rgba(196,214,218,0.28)"]);
  await engine.wait(1.9);
  await engine.fadeTo(1, 0.9);
}

// --- 6. FLIDA, Oberpullendorf, 1988 ---
export async function sceneFlida(engine) {
  engine.clearScene();
  engine.bg = "flida";
  sound.setAmbient("mall");
  engine.addFx("rain", [{ x: 6, y: 20, w: 108, h: 200 }], 22, ["rgba(202,216,224,0.34)"]);

  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 32, fh: 64, x: 146, y: 244, z: 10 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 24, fh: 40, x: 112, y: 248, z: 22 });
  await engine.fadeTo(0, 0.7);

  // Mom gently strolls right to the lit cream counter
  const momWalk = (async () => {
    await engine.wait(0.4);
    await engine.walkTo(anyu, 392, 32, [0, 1], [0, 2, 1, 2]);
    anyu.flip = false;
    engine.sayHandle(anyu, "f_a1", { auto: 2.1 });
  })();

  const shelfUse = async (x, plaqueKey, lineKey) => {
    await engine.say(null, plaqueKey, { plaque: true, anchor: { x, y: 122 }, auto: 1.5, draft: false });
    await engine.say(bluem, lineKey);
  };

  let guardTriggered = false;
  const hotspots = [
    { x: 56, iy: 186, range: 28, done: false, onUse: async () => engine.say(bluem, "f_ablak") },
    { x: 138, iy: 208, range: 24, done: false, onUse: async () => engine.say(bluem, "f_kosar") },
    { x: 196, iy: 174, range: 24, done: false, onUse: async () => shelfUse(196, "f_c1", "f_p1") },
    { x: 246, iy: 174, range: 24, done: false, onUse: async () => shelfUse(246, "f_c2", "f_p2") },
    { x: 298, iy: 174, range: 24, done: false, onUse: async () => shelfUse(298, "f_c3", "f_p3") },
    {
      x: 374, iy: 184, range: 30, done: false,
      onUse: async () => {
        if (guardTriggered) return;
        guardTriggered = true;
        await momWalk;
        await engine.walkTo(bluem, 366, 36);
        bluem.flip = false;
        await engine.say(anyu, "f_a2");
        await engine.say(anyu, "f_a3");
        anyu.setAnim([3], 1);
        await engine.wait(0.65);
        sound.play("click");
        await engine.wait(0.55);

        const or = engine.addActor({ id: "or", sheet: "or", fw: 32, fh: 64, x: -18, y: 244, z: 16 });
        await engine.walkTo(or, 326, 48, [0, 1], [2, 0, 3, 1]);
        or.flip = false;
        bluem.flip = true;
        await engine.say(or, "f_o1", { foreign: true, draft: false });
        anyu.setAnim([0, 1], 1.5);
        anyu.flip = true;
        await engine.say(anyu, "f_a4", { foreign: true, draft: false });
        await engine.say(or, "f_o2", { foreign: true, draft: false });
        bluem.flip = false;
        await engine.say(anyu, "f_a5", { foreign: true, draft: false });
        bluem.flip = true;
        await engine.say(or, "f_o3", { foreign: true, draft: false });
        await engine.wait(0.9);
        await engine.fadeTo(1, 0.8);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 30, maxX: 400, speed: 38, hotspots });
}

// --- 7. Óvoda, 1988 (3-irányú beszélgetés-ritmus) ---
export async function sceneOvi(engine, state) {
  engine.clearScene();
  engine.bg = "ovi";
  sound.setAmbient("clock");
  engine.addFx("leaf", [{ x: 102, y: 50, w: 68, h: 80 }, { x: 306, y: 50, w: 68, h: 80 }], 6, ["#b89452", "#9c7d48", "#ccb06c"]);

  const ovono = engine.addActor({ id: "ovono", sheet: "ovono", fw: 32, fh: 64, x: 132, y: 246, z: 10 });
  const a = engine.addActor({ id: "oa", sheet: "ovisok", fw: 24, fh: 40, x: 186, y: 250, flip: true, frames: [0, 1], z: 12 });
  const b = engine.addActor({ id: "ob", sheet: "ovisok", fw: 24, fh: 40, x: 224, y: 246, flip: true, frames: [2, 3], z: 11 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 24, fh: 40, x: 274, y: 250, flip: true, z: 22 });
  const c = engine.addActor({ id: "oc", sheet: "ovisok", fw: 24, fh: 40, x: 316, y: 248, flip: true, frames: [4, 5], z: 12 });

  await engine.fadeTo(0, 0.7);
  await engine.wait(0.6);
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
    await engine.say(b, "o_jo4");
  } else {
    await engine.say(ovono, "o_rossz");
  }
  await engine.wait(0.8);
  await engine.fadeTo(1, 0.8);
  return out === "spoke";
}

// --- 8. Otthon, 1988 este (konyha) ---
export async function sceneKonyha(engine, state) {
  engine.clearScene();
  engine.bg = "konyha";
  sound.setAmbient("drip");
  engine.addFx("rain", [{ x: 28, y: 40, w: 96, h: 100 }], 16, ["rgba(154,174,212,0.34)"]);
  engine.addFx("steam", [{ x: 214, y: 108, w: 20, h: 28 }], 10, ["rgba(242,236,224,0.48)"]);

  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 32, fh: 64, x: 122, y: 244, flip: true, z: 10 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 24, fh: 40, x: 332, y: 246, flip: true, z: 22 });

  await engine.fadeTo(0, 0.7);
  let outcome = "silent";

  const hotspots = [
    { x: 386, iy: 158, range: 36, done: false, onUse: async () => engine.say(bluem, "h_asztal") },
    {
      x: 138, iy: 176, range: 36, done: false,
      onUse: async () => {
        bluem.flip = true;
        await engine.say(anyu, "h_1");
        await engine.say(bluem, "h_2");
        await engine.say(anyu, "h_3");
        await engine.say(bluem, "h_4");
        await engine.wait(0.35);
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
          await engine.wait(0.5);
          await engine.say(anyu, "h_jo3");
        } else {
          state.resolution = 3;
          await engine.say(anyu, "h_r1");
          await engine.say(anyu, "h_r2");
          await engine.wait(0.6);
          await engine.say(bluem, "h_r3");
        }
        await engine.wait(0.9);
        await engine.fadeTo(1, 0.8);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 108, maxX: 430, speed: 38, hotspots });
}

// --- 9. BOMIDO · este (VÍZSZINTES következmények — 1., 2. és 3. ág!) ---
export async function sceneBomidoEste(engine, state) {
  engine.clearScene();
  engine.bg = "utca_plaza";
  engine.fg = "utca_plaza_fg";
  engine.reflectY = 248;
  sound.setAmbient("mall");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: 252 }], 48, ["rgba(182,202,212,0.32)"]);

  const clerk = engine.addActor({ id: "clerk", sheet: "kollegak", fw: 32, fh: 64, x: 288, y: 224, flip: true, frames: [6, 7], z: 10, shadow: false });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 32, fh: 64, x: 80, y: 248, flip: false, z: 22 });

  const res = state.resolution || 3;
  await engine.fadeTo(0, 0.7);
  await engine.walkTo(bluem, 198, 44);

  if (res === 1) {
    // 1. ág: nyugodtan bemegy, kipróbálja a tesztert — és az eladó megszólítja (valós ár, nem mese!)
    await engine.walkTo(bluem, 240, 40);
    bluem.z = 12; // Behind storefront glass mullions!
    bluem.y = 234;
    await engine.wait(0.25);
    bluem.y = 222;
    await engine.walkTo(bluem, 244, 34);
    bluem.setAnim([6, 7], 3);
    await engine.wait(0.8);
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
    bluem.setAnim([0, 1], 1.8);
    await engine.wait(0.8);
    bluem.z = 22;
    bluem.y = 248;
    await engine.walkTo(bluem, 466, 44);
    await engine.fadeTo(1, 0.8);
    return "done";
  } else if (res === 2) {
    // 2. ág: gyorsan beszalad, alig néz körül, lekap valamit, sietve ki
    await engine.walkTo(bluem, 240, 68);
    bluem.z = 12;
    bluem.y = 222;
    await engine.walkTo(bluem, 266, 74);
    bluem.setAnim([7], 1);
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
    // 3. ág (Virág eredeti útja): megáll a küszöbön, visszafordul — és hazamegy Terrence-hez!
    await engine.wait(1.1);
    bluem.flip = true;
    await engine.wait(0.9);
    bluem.flip = false;
    await engine.wait(0.5);
    bluem.flip = true;
    await engine.walkTo(bluem, 16, 44);
    await engine.fadeTo(1, 0.8);
    return "home";
  }
}

// --- 9b. Lakás · este (csak a 3. ágon — azonos súlyú, csendes lámpafényes jelenet!) ---
export async function sceneLakasEste(engine) {
  engine.clearScene();
  engine.bg = "lakas_este";
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 148, y: 58, w: 74, h: 118 }], 18, ["rgba(146,170,210,0.4)"]);

  const terrence = engine.addActor({ id: "terrence", sheet: "terrence", fw: 32, fh: 64, x: 266, y: 244, flip: false, z: 10 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 32, fh: 64, x: 396, y: 246, flip: true, z: 22 });

  await engine.fadeTo(0, 0.85);
  await engine.walkTo(bluem, 326, 38);
  bluem.flip = true;
  await engine.say(terrence, "l_t_p3_1");
  await engine.say(bluem, "l_b_p3_1");
  await engine.say(terrence, "l_t_p3_2");
  await engine.say(bluem, "l_b_p3_2");
  await engine.wait(1.2);
  await engine.fadeTo(1, 0.9);
}

// --- 10. Intermezzo: túlzsúfolt lift -> 1987 Badacsony halasbódé -> csippanás ---
export async function sceneIntermezzo(engine) {
  engine.clearScene();
  engine.bg = "lift";
  sound.setAmbient("office");
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 32, fh: 64, x: 240, y: 236, z: 20, shadow: false });
  await engine.fadeTo(0, 0.85);
  await engine.wait(2.4);

  // Slow warm fog dissolve straight to 1987 Badacsony lakeside!
  sound.setAmbient("balaton");
  engine.actors = [];
  engine.fogDissolve = {
    imgA: "lift",
    imgB: "badacsony",
    fogA: [120, 130, 126],
    fogB: [222, 198, 152],
    progress: 0,
  };
  let t = 0;
  while (t < 2.4) {
    t += await engine.nextFrame();
    engine.fogDissolve.progress = Math.min(1, t / 2.4);
  }
  engine.fogDissolve = null;
  engine.bg = "badacsony";

  // Subtle shimmering water glints across Lake Balaton
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "back") return;
    ctx.fillStyle = "rgba(255,244,204,0.45)";
    for (let i = 0; i < 14; i++) {
      const y = 128 + (i * 5) % 44;
      const x = Math.floor(295 + Math.sin(time * 1.4 + i * 1.7) * 28 + (i % 3) * 14);
      const w = 4 + (i % 5);
      ctx.fillRect(x, y, w, 1);
    }
  });

  await engine.wait(1.6);
  // Wordless warm memory — only a faint muffled word breaking through adult murmur
  engine.sayHandle(null, "bada_murmur", { whisper: true, draft: false, anchor: { x: 112, y: 118 }, auto: 2.2 });
  await engine.wait(3.8);

  // Return to office elevator ding + keycard beep
  sound.play("ding");
  await engine.fadeTo(1, 0.9, "#1c2226");
  engine.clearScene();
  await engine.wait(0.45);
  sound.play("beep");
  engine.sayHandle(null, "lift_beep", { whisper: true, draft: false, anchor: { x: VW / 2, y: 136 }, auto: 1.0 });
  await engine.wait(1.4);
}
