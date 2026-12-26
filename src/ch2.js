// Sea Garden v10 — 2. fejezet: Nyaraló (A fogyó félmondatok!), Puszta (ugrós póni + puli), Német hívás
import { VW, VH, drawText, drawSlip } from "./engine.js";
import { sound } from "./audio.js";

export async function sceneNyaralo(engine) {
  engine.clearScene();
  engine.bg = "nyaralo";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("balaton");
  engine.lights = [{ x: 244, r: 120, col: "#ffe09a" }];
  engine.addParticles("petal", { x: 186, y: 20, w: 118, h: 110 }, 18, ["#f6e0ea", "#fff6dc", "#f0b8c8"]);

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_kamasz", fw: 24, fh: 40, x: 126, y: 158, frames: [0, 1], fps: 1.4, z: 12 });
  const ingrid = engine.addActor({ id: "ingrid", sheet: "nyaralo_csalad", fw: 28, fh: 48, x: 198, y: 154, flip: true, frame: 0, frames: [0], z: 11 });
  const heidi = engine.addActor({ id: "heidi", sheet: "nyaralo_csalad", fw: 28, fh: 48, x: 162, y: 154, flip: true, frame: 1, frames: [1], z: 11 });
  const ute = engine.addActor({ id: "ute", sheet: "nyaralo_csalad", fw: 28, fh: 48, x: 236, y: 154, flip: true, frame: 2, frames: [2], z: 11 });
  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 28, fh: 48, x: 38, y: 152, frames: [0, 1], fps: 1.1, z: 10 });

  await engine.fadeTo(0, 0.7);
  await engine.say(ingrid, "n_i1", { foreign: true });
  await engine.say(heidi, "n_h1", { foreign: true });
  await engine.say(ingrid, "n_i2", { foreign: true });
  await engine.say(heidi, "n_h2", { foreign: true });
  await engine.say(ute, "n_u1", { foreign: true });
  await engine.say(anyu, "n_a1");
  await engine.say(anyu, "n_a2");

  // Unifying mechanic: "A fogyó félmondatok" — silenced childhood moments visibly fade & shrink the bold option!
  const sw = engine.state.swallowed;
  const boldAlpha = sw >= 3 ? 0.25 : (sw >= 1 ? 0.56 : 1.0);
  const boldHidden = sw >= 4;

  const opts = [
    ...(boldHidden ? [] : [{ k: "n_opt_bold", alpha: boldAlpha, val: "pony" }]),
    { k: "n_opt_mid", alpha: 1.0, val: "fogat" },
    { k: "n_opt_stay", alpha: 1.0, val: "stay" },
  ];

  let sel = 0;
  const ov = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    opts.forEach((o, i) => {
      const shrink = o.val === "pony" && sw >= 1 ? sw * 6 : 0;
      drawSlip(ctx, 74 + shrink, 118 + i * 16, engine.t(o.k), i === sel, o.alpha);
    });
  };
  engine.drawFns.push(ov);
  engine.input.clear();

  let picked = null;
  while (!picked) {
    await engine.nextFrame();
    if (engine.paused) continue;
    if (engine.input.consumeUp()) sel = (sel + opts.length - 1) % opts.length;
    if (engine.input.consumeDown()) sel = (sel + 1) % opts.length;
    const c = engine.input.consumeClick();
    if (c) {
      const idx = Math.floor((c.y - 118) / 16);
      if (idx >= 0 && idx < opts.length && c.x >= 68 && c.x <= 250) picked = opts[idx].val;
    } else if (engine.input.consumeAction()) picked = opts[sel].val;
  }
  engine.drawFns = engine.drawFns.filter((f) => f !== ov);

  if (picked === "stay") {
    engine.state.tuske = true;
    engine.state.swallowed += 1;
  } else if (picked === "fogat") {
    engine.state.tuske = true;
  } else {
    engine.state.spoken += 1;
    engine.state.tuske = false;
  }
  await engine.fadeTo(1, 0.65);
}

// --- Puszta: playable 2D pony gallop over puddles/bales w/ chasing black puli! ---
export async function scenePuszta(engine) {
  engine.clearScene();
  engine.bg = "puszta";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("wind");

  let px = 78, py = 148, vy = 0, jumping = false;
  let dist = 0;
  let hits = 0;
  let puliX = 42;
  const obs = [
    { x: 240, w: 18, h: 12, kind: "bale", hit: false },
    { x: 356, w: 28, h: 6, kind: "puddle", hit: false },
    { x: 472, w: 18, h: 14, kind: "bale", hit: false },
    { x: 588, w: 20, h: 12, kind: "bale", hit: false },
    { x: 700, w: 28, h: 6, kind: "puddle", hit: false },
  ];

  const drawRun = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    // Scrolling sandy track dashes
    ctx.fillStyle = "rgba(126,98,62,0.38)";
    for (let i = 0; i < 14; i++) {
      const rx = ((i * 28 - Math.floor(dist * 0.9)) % 340 + 340) % 340 - 10;
      ctx.fillRect(rx, 152 + (i % 3) * 4, 12, 2);
    }
    // Obstacles
    for (const o of obs) {
      const ox = Math.floor(o.x - dist);
      if (ox < -32 || ox > VW + 32) continue;
      if (o.kind === "bale") {
        ctx.fillStyle = "#b88e44";
        ctx.fillRect(ox, 148 - o.h, o.w, o.h);
        ctx.fillStyle = "#d8b468";
        ctx.fillRect(ox + 2, 148 - o.h + 2, o.w - 4, 4);
      } else {
        ctx.fillStyle = "#6c96ac";
        ctx.fillRect(ox, 145, o.w, 6);
        ctx.fillStyle = "#a6cadc";
        ctx.fillRect(ox + 4, 146, o.w - 10, 2);
      }
    }
    // Chasing black puli dog ([4, 5])
    if (engine.assets.poni) {
      const pf = Math.floor(t * 9) % 2 + 4;
      ctx.drawImage(engine.assets.poni, pf * 44, 0, 44, 36, Math.floor(puliX) - 22, 114, 44, 36);
      // Pony ([1, 2] gallop, [3] jump)
      const f = jumping ? 3 : (Math.floor(t * 8) % 2 + 1);
      ctx.drawImage(engine.assets.poni, f * 44, 0, 44, 36, Math.floor(px) - 22, Math.floor(py) - 34, 44, 36);
    }
  };
  engine.drawFns.push(drawRun);
  engine.setHint("h_pony", 5.5);
  await engine.fadeTo(0, 0.6);
  engine.sayNow({ x: 160, y: 40 }, "p_1", { auto: 2.2, foreign: true });

  while (dist < 620) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    if (engine.input.consumeBack() && engine.onPause) { await engine.onPause(); continue; }
    dist += dt * 76;
    puliX = 40 + Math.sin(engine.time * 2.4) * 8;

    if ((engine.input.consumeAction() || engine.input.consumeClick() || engine.input.consumeUp()) && !jumping) {
      vy = -175; jumping = true; sound.play("jump", { pitch: 0.78 });
    }
    if (jumping) {
      vy += 420 * dt;
      py += vy * dt;
      if (py >= 148) { py = 148; vy = 0; jumping = false; sound.play("step", { pitch: 0.7 }); }
    }
    for (const o of obs) {
      const ox = o.x - dist;
      if (!o.hit && ox < px + 10 && ox + o.w > px - 10 && py > 148 - o.h + 2) {
        o.hit = true; hits++;
        sound.play("thud");
        engine.shake(2, 0.14);
      }
    }
  }
  await engine.say({ x: 160, y: 40 }, "p_2", { auto: 2.1, foreign: true });
  if (hits <= 1) {
    engine.state.patko = true;
    sound.play("coin");
  }
  await engine.fadeTo(1, 0.65);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawRun);
}

// --- Német hívás: esős ablak, veréb, villogó neon, csökkenő félmondat-válaszok ---
export async function sceneNemetHivas(engine) {
  engine.clearScene();
  engine.bg = "iroda";
  engine.fg = "iroda_elol";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("office");
  engine.addParticles("rain", { x: 10, y: 22, w: 86, h: 84 }, 26, ["#92a8c2", "#6e84a2"]);

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 28, fh: 48, x: 158, y: 154, frames: [0, 1], fps: 1.4, z: 12 });
  let birdHere = true;
  let birdX = 48, birdY = 98;
  const drawCall = (ctx, t, dt, phase) => {
    if (phase === "back") {
      // Crisp calendar text over painted office calendar (x:214..244, y:26..56)
      ctx.fillStyle = "#efe8d8";
      ctx.fillRect(216, 36, 26, 18);
      drawText(ctx, "HÉT", 220, 39, "#36384e");
      drawText(ctx, "01", 224, 47, "#b8363c");
      // Wet sparrow perched on office windowsill
      if (birdHere) {
        ctx.fillStyle = "#5c4a3c";
        ctx.fillRect(Math.floor(birdX), Math.floor(birdY), 6, 4);
        ctx.fillStyle = "#22202c";
        ctx.fillRect(Math.floor(birdX) + 5, Math.floor(birdY) + 1, 2, 1);
      } else if (birdY > 12) {
        birdX -= dt * 34; birdY -= dt * 42;
        ctx.fillStyle = "#483a30";
        ctx.fillRect(Math.floor(birdX), Math.floor(birdY), 6, 3);
      }
    }
    if (phase === "front" && Math.sin(t * 28) > 0.94) {
      ctx.fillStyle = "rgba(218,228,246,0.08)";
      ctx.fillRect(0, 0, VW, VH);
    }
  };
  engine.drawFns.push(drawCall);
  await engine.fadeTo(0, 0.6);

  await engine.say({ x: 162, y: 54 }, "call_g1", { foreign: true });

  // Response clarity reacts subtly to swallowed/tuske history
  const shaky = engine.state.tuske || engine.state.swallowed >= 2;
  const opts = shaky
    ? ["call_o2", "call_o3", "call_o4"]
    : ["call_o1", "call_o2", "call_o4"];
  let sel = 0;
  const ov = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    opts.forEach((k, i) => drawSlip(ctx, 76, 120 + i * 16, engine.t(k), i === sel, i === 0 && shaky ? 0.85 : 0.96));
  };
  engine.drawFns.push(ov);
  engine.input.clear();
  let chosen = -1;
  while (chosen < 0) {
    await engine.nextFrame();
    if (engine.input.consumeUp()) sel = (sel + opts.length - 1) % opts.length;
    if (engine.input.consumeDown()) sel = (sel + 1) % opts.length;
    const c = engine.input.consumeClick();
    if (c) {
      if (c.x >= 10 && c.x <= 96 && c.y >= 22 && c.y <= 106) { birdHere = false; sound.play("splash"); continue; }
      const idx = Math.floor((c.y - 120) / 16);
      if (idx >= 0 && idx < opts.length && c.x >= 70 && c.x <= 250) chosen = idx;
    } else if (engine.input.consumeAction()) chosen = sel;
  }
  engine.drawFns = engine.drawFns.filter((f) => f !== ov);
  if (chosen === 0 && !shaky) engine.state.spoken += 1;
  else engine.state.swallowed += 1;
  await engine.say({ x: 162, y: 54 }, "call_g2", { foreign: true, auto: 2.0 });
  await engine.fadeTo(1, 0.65);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawCall);
}
