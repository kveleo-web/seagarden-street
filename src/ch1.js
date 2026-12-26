// Sea Garden v10 — 1. fejezet: Kantin, FranChia hátul, FLIDA (1988), Óvoda & Konyha, BOMIDO (ma)
import { VW, VH, BAYER4, drawText, drawSlip, measureText } from "./engine.js";
import { sound } from "./audio.js";

// --- 1. Kantin: uborkaszeletek + match-cut a FranChia hátsó ablakába ---
export async function sceneKantin(engine) {
  engine.clearScene();
  engine.bg = "kantin";
  engine.fg = "kantin_table_fg";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("office");

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 28, fh: 48, x: 108, y: 152, frame: 0, frames: [0, 1], fps: 1.4, z: 12 });
  engine.lights = [{ x: 162, r: 95, col: "#d2dce8" }];
  engine.addParticles("rain", { x: 94, y: 14, w: 214, h: 78 }, 28, ["#92a8c2", "#7288a4"]);

  const slices = [
    { x: 148, y: 142, eaten: false, ox: 0 },
    { x: 160, y: 140, eaten: false, ox: 0 },
    { x: 171, y: 144, eaten: false, ox: 0 },
    { x: 182, y: 142, eaten: false, ox: 0 },
  ];
  let bites = 0;
  let zoom = 0;
  let carX = -52;
  let carShow = false;
  let exit = false;

  const drawLayer = (ctx, t, dt, phase) => {
    if (phase === "back") {
      // Distant FranChia station wagon rolling past after bite 2
      if (carShow) {
        carX += dt * 36;
        const cx = Math.floor(carX);
        ctx.fillStyle = "#824034";
        ctx.fillRect(cx, 72, 34, 8);
        ctx.fillRect(cx + 4, 66, 23, 7);
        ctx.fillStyle = "#9ab0c4";
        ctx.fillRect(cx + 6, 68, 8, 4);
        ctx.fillRect(cx + 16, 68, 8, 4);
        ctx.fillStyle = "#1c1a26";
        ctx.fillRect(cx + 5, 79, 5, 4);
        ctx.fillRect(cx + 24, 79, 5, 4);
        ctx.fillStyle = "#ffe09a";
        ctx.fillRect(cx + 32, 74, 2, 2);
      }
      return;
    }

    // Porcelain plate with cucumber slices resting on the painted foreground tabletop (kantin_table_fg)
    const sc = 1 + zoom * 3.4;
    ctx.save();
    if (zoom > 0.01) {
      ctx.translate(166, 142);
      ctx.scale(sc, sc);
      ctx.translate(-166, -142);
    }
    ctx.fillStyle = "rgba(18,16,30,0.28)";
    ctx.fillRect(140, 147, 52, 5);
    ctx.fillStyle = "#eae4d6";
    ctx.fillRect(141, 139, 50, 9);
    ctx.fillStyle = "#cfc6b4";
    ctx.fillRect(144, 145, 44, 2);

    for (const s of slices) {
      if (s.eaten) continue;
      const sx = Math.floor(s.x + s.ox);
      ctx.fillStyle = "#2f5a34";
      ctx.fillRect(sx - 4, s.y - 2, 8, 6);
      ctx.fillRect(sx - 5, s.y - 1, 10, 4);
      ctx.fillStyle = "#8bc27a";
      ctx.fillRect(sx - 3, s.y - 1, 6, 4);
      ctx.fillRect(sx - 4, s.y, 8, 2);
      ctx.fillStyle = "#cbe4b6";
      ctx.fillRect(sx - 2, s.y, 1, 1);
      ctx.fillRect(sx + 1, s.y + 1, 1, 1);
      ctx.fillRect(sx, s.y - 1, 1, 1);
    }
    ctx.restore();
  };

  engine.drawFns.push(drawLayer);
  engine.setHint("h_bite", 6.0);
  await engine.fadeTo(0, 0.7);
  await engine.wait(0.5);
  engine.sayNow(bluem, "k_1", { auto: 2.3, whisper: true });

  while (!exit) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    if (engine.input.consumeBack() && engine.onPause) { await engine.onPause(); continue; }

    const click = engine.input.consumeClick();
    let act = engine.input.consumeAction();
    if (click) {
      // Check cucumber click (or plate area on foreground tabletop)
      if (click.x >= 134 && click.x <= 198 && click.y >= 130 && click.y <= 162) {
        act = true;
      } else {
        // Playfully nudge nearest slice slightly
        const near = slices.find((s) => !s.eaten);
        if (near) near.ox += (click.x > near.x ? 2 : -2);
      }
    }
    if (act) {
      const next = slices.find((s) => !s.eaten);
      if (next) {
        next.eaten = true;
        bites++;
        bluem.setAnim([6, 0], 4);
        sound.play("crunch");
        engine.shake(bites >= 3 ? 2 : 1, 0.09);
        if (bites === 3) carShow = true;
        if (bites >= 4) {
          exit = true;
        }
      }
    }
  }

  // Smooth zoom into the 4th cucumber crunch -> seamless match-cut overlay into the border car!
  let zt = 0;
  while (zt < 0.75) {
    zt += await engine.nextFrame();
    zoom = Math.min(1, zt / 0.75);
  }
  engine.holdOverlay((ctx) => {
    ctx.fillStyle = "#5c7a52";
    ctx.fillRect(0, 0, VW, VH);
    ctx.fillStyle = "#88aa72";
    ctx.fillRect(28, 22, VW - 56, VH - 44);
  });
  await engine.wait(0.18);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawLayer);
}

// --- 2. FranChia hátul (1988 határ): első-személyű nézelődés, párás ablak, Kossuth rádió, szendvics ---
export async function sceneAutoHatul(engine) {
  engine.clearScene();
  engine.bg = "auto_hatul";
  sound.stopMusic();
  sound.setAmbient("motor");

  // Offscreen foggy window buffer for the left window (x:24..296, y:18..146 = 272x128 1:1 logical!)
  const fogC = document.createElement("canvas");
  fogC.width = 272;
  fogC.height = 128;
  const fctx = fogC.getContext("2d");
  fctx.fillStyle = "rgba(182,196,216,0.78)";
  fctx.fillRect(0, 0, 272, 128);
  let lastFog = null;

  let pan = 0; // -1 = left side window, 0 = front windshield, 1 = right Papa/Nagyi
  let smoothPan = 0;
  let wiperT = 0;
  let wiperDone = 0;
  let radioIdx = 0;
  let radioOn = true;
  let radioT = 0;
  let guardT = 0;
  let guardX = -26;
  let guardSaw = false;
  let sandwichStage = 0; // 0 idle, 1 offered, 2 refused once, 3 turned away, 4 taken
  let eyelid = 0;
  let elapsed = 0;
  let exit = false;

  const radioLines = ["r_1", "r_2", "r_3", "r_4"];

  // Drop the cucumber match-cut overlay smoothly into the dark car interior
  let drop = 1.0;
  engine.holdOverlay((ctx, t, dt) => {
    drop = Math.max(0, drop - dt * 2.2);
    if (drop <= 0.01) { engine.holdOverlay(null); return; }
    ctx.save();
    ctx.globalAlpha = drop;
    ctx.fillStyle = "#486048";
    ctx.fillRect(0, 0, VW, VH);
    ctx.restore();
  });

  const drawLayer = (ctx, t, dt, phase) => {
    if (phase !== "front") return;

    // Smooth camera pan across center / left / right views
    if (smoothPan < -0.5) {
      // Left side window (rainy border gate + soft fog drawing + border guard passing with flashlight!)
      ctx.fillStyle = "#1c2236";
      ctx.fillRect(0, 0, VW, VH);
      // Rainy twilight sky & distant pine hill silhouette
      ctx.fillStyle = "#2b344e";
      ctx.fillRect(24, 18, 272, 74);
      ctx.fillStyle = "#20273b";
      ctx.fillRect(24, 62, 160, 30);
      ctx.fillRect(42, 54, 48, 12);
      ctx.fillRect(108, 56, 36, 10);
      // Border booth building w/ sloped roof awning & glowing windows
      ctx.fillStyle = "#3c435c";
      ctx.fillRect(178, 46, 104, 52);
      ctx.fillStyle = "#262b40";
      ctx.fillRect(170, 40, 120, 8);
      ctx.fillStyle = "#f2be68";
      ctx.fillRect(194, 60, 18, 16);
      ctx.fillRect(224, 60, 18, 16);
      ctx.fillRect(256, 62, 14, 24);
      ctx.fillStyle = "rgba(255,212,130,0.18)";
      ctx.fillRect(184, 96, 98, 20);
      // Wet dark asphalt foreground
      ctx.fillStyle = "#202638";
      ctx.fillRect(24, 98, 272, 48);
      // Distant approaching headlights reflected on asphalt
      ctx.fillStyle = "#ffdf9a";
      ctx.fillRect(62, 82, 4, 3);
      ctx.fillRect(76, 82, 4, 3);
      ctx.fillStyle = "rgba(255,222,150,0.16)";
      ctx.fillRect(58, 98, 26, 22);
      // Red-white border barrier pole + post
      ctx.fillStyle = "#363c54";
      ctx.fillRect(38, 72, 6, 34);
      ctx.fillStyle = "#dce0ea";
      ctx.fillRect(44, 84, 134, 4);
      ctx.fillStyle = "#b83c44";
      for (let bx = 44; bx < 176; bx += 22) ctx.fillRect(bx, 84, 11, 4);
      // Passing border guard silhouette + flashlight sweep
      if (guardX > -24 && guardX < 310) {
        const gx = Math.floor(guardX);
        ctx.fillStyle = "#161a28";
        ctx.fillRect(gx, 66, 18, 52);
        ctx.fillRect(gx + 3, 56, 12, 12);
        ctx.fillRect(gx + 1, 54, 16, 4);
        ctx.fillStyle = "rgba(255,232,168,0.22)";
        ctx.beginPath();
        ctx.moveTo(gx + 18, 86);
        ctx.lineTo(gx + 76, 68);
        ctx.lineTo(gx + 76, 112);
        ctx.closePath();
        ctx.fill();
        ctx.fillStyle = "#fff0ba";
        ctx.fillRect(gx + 17, 84, 3, 3);
      }
      // Subtle rain outside
      ctx.fillStyle = "rgba(182,204,228,0.45)";
      for (let i = 0; i < 24; i++) {
        const rx = 26 + ((i * 37 + Math.floor(t * 28)) % 268);
        const ry = 20 + ((i * 23 + Math.floor(t * 95)) % 120);
        ctx.fillRect(rx, ry, 1, 4);
      }
      // Foggy glass canvas (player wipes with pointer drag!)
      ctx.drawImage(fogC, 24, 18, 272, 128);
      // Curved car door frame overlay on top
      if (engine.assets.auto_oldal_fg) ctx.drawImage(engine.assets.auto_oldal_fg, 0, 0, VW, VH);
    } else if (smoothPan > 0.5) {
      // Right side: Papa & Nagyi inside dim rainy car, persistent sandwich hand
      ctx.fillStyle = "#1c1e30";
      ctx.fillRect(0, 0, VW, VH);
      ctx.fillStyle = "#2d354e";
      ctx.fillRect(14, 16, 292, 68);
      ctx.fillStyle = "#485470";
      ctx.fillRect(40, 26, 240, 44);
      // Rain streaks outside right window
      ctx.fillStyle = "rgba(176,196,220,0.4)";
      for (let i = 0; i < 16; i++) {
        const rx = 42 + ((i * 41 + Math.floor(t * 16)) % 236);
        const ry = 28 + ((i * 19 + Math.floor(t * 88)) % 40);
        ctx.fillRect(rx, ry, 1, 4);
      }
      // Seat backrest
      ctx.fillStyle = "#3e3440";
      ctx.fillRect(20, 88, 280, 92);
      ctx.fillStyle = "#524452";
      ctx.fillRect(26, 92, 268, 8);
      // Papa left-back silhouette
      ctx.fillStyle = "#2e2836";
      ctx.fillRect(62, 64, 52, 68);
      ctx.fillStyle = "#c89674";
      ctx.fillRect(76, 40, 24, 24);
      ctx.fillStyle = "#7a767a";
      ctx.fillRect(74, 38, 28, 9);
      ctx.fillStyle = "#1e2030";
      ctx.fillRect(74, 48, 24, 4);
      // Nagyi center-right with warm knitted sweater
      ctx.fillStyle = "#6e4648";
      ctx.fillRect(168, 68, 62, 74);
      ctx.fillStyle = "#d8a888";
      ctx.fillRect(184, 42, 26, 26);
      ctx.fillStyle = "#a89ea2";
      ctx.fillRect(182, 38, 30, 12);
      // Offered foil-wrapped sandwich hand reaching forward
      if (sandwichStage >= 1 && sandwichStage < 4) {
        const reach = Math.round(Math.sin(t * 2) * 2);
        ctx.fillStyle = "#6e4648";
        ctx.fillRect(142, 102 + reach, 34, 14);
        ctx.fillStyle = "#d8a888";
        ctx.fillRect(126, 100 + reach, 18, 16);
        ctx.fillStyle = "#c8ccd6";
        ctx.fillRect(112, 92 + reach, 26, 22);
        ctx.fillStyle = "#e8e0cc";
        ctx.fillRect(116, 98 + reach, 16, 10);
      }
      // Choice slips when sandwich is offered
      if (sandwichStage >= 1 && sandwichStage < 4) {
        drawSlip(ctx, 24, 146, engine.t("a_b_nem"), false, 0.92);
        drawSlip(ctx, 118, 146, engine.t("a_b_vesz"), false, 0.92);
        drawSlip(ctx, 206, 146, engine.t("a_b_fordul"), false, 0.92);
      }
    } else {
      // Center windshield overlay: animated rain, sweeping wipers, glowing green radio dial
      const ang = -0.35 + Math.sin(wiperT * 3.1) * 0.85;
      ctx.save();
      ctx.strokeStyle = "#181624";
      ctx.lineWidth = 2;
      for (const wx of [108, 212]) {
        ctx.beginPath();
        ctx.moveTo(wx, 94);
        ctx.lineTo(wx + Math.sin(ang) * 44, 94 - Math.cos(ang) * 40);
        ctx.stroke();
      }
      ctx.restore();
      // Rain drops on center windshield
      ctx.fillStyle = "rgba(182,202,226,0.42)";
      for (let i = 0; i < 20; i++) {
        const rx = 56 + ((i * 29 + Math.floor(t * 20)) % 208);
        const ry = 24 + ((i * 17 + Math.floor(t * 90)) % 68);
        ctx.fillRect(rx, ry, 1, 3);
      }
      // Subtle radio dial pulse on dash
      ctx.fillStyle = radioOn ? "#8ce08e" : "#3a4448";
      ctx.fillRect(146, 114, 28, 4);
      if (radioOn) {
        const needle = 148 + Math.floor((Math.sin(t * 0.7) * 0.5 + 0.5) * 22);
        ctx.fillStyle = "#e05844";
        ctx.fillRect(needle, 113, 1, 6);
      }
      // Apu/Anyu silhouettes subtle breathing
      const br = Math.round(Math.sin(t * 1.4));
      ctx.fillStyle = "#222436";
      ctx.fillRect(88, 72 + br, 28, 26);
      ctx.fillRect(204, 74 + br, 26, 24);
    }

    // Subtle pan arrow whispers on edges (disappear as eyelids close)
    if (eyelid < 0.3) {
      if (smoothPan > -0.5) drawText(ctx, "←", 8, 88, "rgba(230,224,206,0.65)");
      if (smoothPan < 0.5) drawText(ctx, "→", VW - 14, 88, "rgba(230,224,206,0.65)");
    }

    // Drowsy closing eyelids at the end
    if (eyelid > 0.01) {
      const h = Math.floor(eyelid * (VH / 2 + 4));
      ctx.fillStyle = "#100e1c";
      ctx.fillRect(0, 0, VW, h);
      ctx.fillRect(0, VH - h, VW, h);
    }
  };

  engine.drawFns.push(drawLayer);
  engine.setHint("h_pan", 7.0);
  engine.sayNow({ x: 160, y: 126 }, "r_1", { auto: 3.0, whisper: true, col: "#9cd6a2" });
  sound.play("radio");

  let stepDialog = 0;
  let stepT = 0;

  while (!exit) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    if (engine.input.consumeBack() && engine.onPause) { await engine.onPause(); continue; }

    elapsed += dt;
    wiperT += dt;
    if (Math.floor(wiperT / 2.0) > wiperDone) {
      wiperDone++;
      if (smoothPan >= -0.5 && smoothPan <= 0.5) sound.play("wiper");
    }

    if (engine.input.consumeLeft()) { pan = Math.max(-1, pan - 1); sound.play("click", { pitch: 0.8 }); }
    if (engine.input.consumeRight()) { pan = Math.min(1, pan + 1); sound.play("click", { pitch: 0.9 }); }
    smoothPan += (pan - smoothPan) * Math.min(1, dt * 8);

    // Wipe fog on left window via pointer drag (continuous 1:1 feathered finger streak!)
    if (smoothPan < -0.5 && engine.input.pointerDown) {
      const fx = Math.floor(engine.input.pointerX - 24);
      const fy = Math.floor(engine.input.pointerY - 18);
      if (fx >= 0 && fx < 272 && fy >= 0 && fy < 128) {
        const stamp = (sx, sy) => {
          fctx.globalCompositeOperation = "destination-out";
          const g = fctx.createRadialGradient(sx, sy, 1, sx, sy, 11);
          g.addColorStop(0, "rgba(0,0,0,0.92)");
          g.addColorStop(0.55, "rgba(0,0,0,0.92)");
          g.addColorStop(1, "rgba(0,0,0,0)");
          fctx.fillStyle = g;
          fctx.beginPath();
          fctx.arc(sx, sy, 11, 0, Math.PI * 2);
          fctx.fill();
          fctx.globalCompositeOperation = "source-over";
        };
        if (lastFog) {
          const dist = Math.hypot(fx - lastFog.x, fy - lastFog.y);
          const steps = Math.max(1, Math.ceil(dist / 3));
          for (let i = 1; i <= steps; i++) {
            stamp(lastFog.x + ((fx - lastFog.x) * i) / steps, lastFog.y + ((fy - lastFog.y) * i) / steps);
          }
        } else {
          stamp(fx, fy);
        }
        lastFog = { x: fx, y: fy };
      } else {
        lastFog = null;
      }
    } else {
      lastFog = null;
    }

    // Passing border guard silhouette after 3s (faster if looking left)
    guardT += dt;
    if (guardT > 3.5 && !guardSaw) {
      guardX += dt * 42;
      if (guardX > 140 && !guardSaw && smoothPan < -0.5) { guardSaw = true; }
      if (guardX > 320) guardSaw = true;
    }

    // Kossuth radio ambient murmurs
    radioT += dt;
    if (radioOn && radioT > 4.2 && smoothPan >= -0.5 && smoothPan <= 0.5 && stepDialog >= 2) {
      radioT = 0;
      radioIdx = (radioIdx + 1) % radioLines.length;
      engine.sayNow({ x: 160, y: 126 }, radioLines[radioIdx], { auto: 2.6, whisper: true, col: "#9cd6a2" });
    }

    // Paced ambient car dialogue
    stepT += dt;
    if (stepDialog === 0 && stepT > 2.4) {
      stepDialog = 1; stepT = 0;
      await engine.say({ x: 102, y: 54 }, "a_apu1", { auto: 2.4 });
    } else if (stepDialog === 1 && stepT > 1.2) {
      stepDialog = 2; stepT = 0;
      await engine.say({ x: 214, y: 56 }, "a_anyu1", { auto: 2.8, foreign: true });
    } else if (stepDialog === 2 && stepT > 1.2) {
      stepDialog = 3; stepT = 0;
      await engine.say({ x: 96, y: 34 }, "a_papa1", { auto: 2.4 });
    } else if (stepDialog === 3 && stepT > 1.2) {
      stepDialog = 4; stepT = 0;
      await engine.say({ x: 214, y: 56 }, "a_anyu2", { auto: 2.6, foreign: true });
      sandwichStage = 1;
      pan = 1;
    } else if (stepDialog === 4 && sandwichStage === 1 && stepT > 1.0) {
      stepDialog = 5;
      engine.sayNow({ x: 196, y: 26 }, "a_nagyi1", { auto: 3.0 });
    }

    // Click interactions
    const click = engine.input.consumeClick();
    if (click) {
      if (click.x < 28 && smoothPan > -0.5) { pan = Math.max(-1, pan - 1); }
      else if (click.x > VW - 28 && smoothPan < 0.5) { pan = Math.min(1, pan + 1); }
      else if (smoothPan >= -0.5 && smoothPan <= 0.5 && click.y > 106 && click.y < 126 && click.x > 134 && click.x < 186) {
        radioOn = !radioOn; sound.play("radio");
      } else if (smoothPan > 0.5 && sandwichStage >= 1 && sandwichStage < 4 && click.y >= 142 && click.y <= 162) {
        if (click.x < 110) {
          sound.play("click");
          engine.state.swallowed += 1;
          sandwichStage = Math.min(3, sandwichStage + 1);
          await engine.say({ x: 196, y: 26 }, sandwichStage === 2 ? "a_nagyi2" : "a_nagyi3", { auto: 2.2 });
        } else if (click.x < 198) {
          sound.play("crunch");
          sandwichStage = 4;
          await engine.say({ x: 196, y: 26 }, "a_nagyi_na", { auto: 2.0 });
        } else {
          sound.play("click");
          engine.state.swallowed += 1;
          sandwichStage = 4;
        }
      }
    }

    if (sandwichStage === 4 || elapsed > 26) {
      exit = true;
    }
  }

  // Eyelids close gently into rain outside FLIDA
  await engine.say({ x: 102, y: 54 }, "a_apu3", { auto: 2.2 });
  let et = 0;
  while (et < 1.1) {
    et += await engine.nextFrame();
    eyelid = Math.min(1, et / 1.1);
  }
  engine.drawFns = engine.drawFns.filter((f) => f !== drawLayer);
}

// --- 3. FLIDA (1988, 480px görgethető): ázott kutya, Szócetlik, 6 egyforma krémes tégely, őr ---
export async function sceneFlida(engine) {
  engine.clearScene();
  engine.bg = "flida";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("rain");

  engine.lights = [
    { x: 162, r: 95, col: "#ffd894" },
    { x: 416, r: 110, col: "#ffdaa0" },
  ];
  engine.addParticles("rain", { x: 0, y: 0, w: 124, h: 164 }, 40, ["#96adc8", "#748ca8"]);

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 22, fh: 34, x: 76, y: 158, frames: [0, 1], fps: 1.5, z: 12 });
  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 28, fh: 48, x: 196, y: 156, frames: [0, 1], fps: 1.3, z: 11 });
  const or = engine.addActor({ id: "or", sheet: "or", fw: 30, fh: 50, x: 492, y: 158, frames: [0, 1], fps: 1.2, z: 13 });
  or.visible = false;

  // Slip collector helper (Szócetlik stored in state.szavak)
  const addSlip = (key) => {
    if (!engine.state.szavak.includes(key)) {
      engine.state.szavak.push(key);
      sound.play("click", { pitch: 1.25 });
      slipToast = { key, t: 2.2 };
    }
  };
  let slipToast = null;
  let dogWag = 0;
  let dogPet = false;
  let testerDone = false;
  let inspected = new Set();

  const drawLayer = (ctx, t, dt, phase) => {
    const sx = Math.floor(engine.scrollX);
    if (phase === "back") {
      // Wet tied stray dog outside FLIDA door (x: 40, y: 146)
      const dx = 40 - sx;
      if (dx > -24 && dx < VW + 24) {
        const shiver = Math.sin(t * 22) > 0.4 ? 1 : 0;
        const wag = dogWag > 0 ? Math.round(Math.sin(t * 20) * 2) : 0;
        // Diagonal rope tied from tree trunk to the dog's red collar
        ctx.fillStyle = "#8a7860";
        for (let i = 0; i <= 18; i++) {
          ctx.fillRect(dx - 8 + i, 130 + Math.round((i * 16) / 18), 1, 1);
        }
        // Body, chest, snout, floppy wet ears, legs, wet fur highlight & collar
        ctx.fillStyle = "#5a4838";
        ctx.fillRect(dx - 1 + shiver, 145, 13, 6);
        ctx.fillRect(dx + 1 + shiver, 144, 10, 2);
        ctx.fillStyle = "#76604c";
        ctx.fillRect(dx + 1 + shiver, 144, 8, 1);
        ctx.fillStyle = "#5a4838";
        ctx.fillRect(dx + 10 + shiver, 140, 6, 6);
        ctx.fillRect(dx + 15 + shiver, 142, 3, 3);
        ctx.fillStyle = "#943c38";
        ctx.fillRect(dx + 9 + shiver, 145, 4, 2); // collar
        ctx.fillStyle = "#2b2018";
        ctx.fillRect(dx + 10 + shiver, 141, 2, 4); // floppy ear
        ctx.fillRect(dx + 17 + shiver, 142, 1, 1); // nose
        ctx.fillStyle = "#c8c2b6";
        ctx.fillRect(dx + 14 + shiver, 142, 1, 1); // eye glint
        ctx.fillStyle = "#48382a";
        ctx.fillRect(dx + shiver, 151, 2, 5);
        ctx.fillRect(dx + 9 + shiver, 151, 2, 5);
        // Curved drooping wet tail (slightly wagging when petted)
        ctx.fillStyle = "#6e5844";
        ctx.fillRect(dx - 3 + shiver, 145 + wag, 2, 2);
        ctx.fillRect(dx - 5 + shiver, 147 + wag, 2, 2);
      }
      return;
    }

    // Subtle rising slip notification when collecting a word-slip
    if (slipToast && slipToast.t > 0) {
      slipToast.t -= dt;
      const alpha = Math.min(1, slipToast.t * 1.6);
      const txt = engine.t(slipToast.key);
      drawSlip(ctx, Math.floor(VW / 2 - (measureText(txt) + 8) / 2), 18, txt, true, alpha);
    }
  };
  engine.drawFns.push(drawLayer);

  const runTesterShowcase = async () => {
    // Full-screen quiet closeup of 6 ambiguous glass cream jars (no "TESTER" text!)
    const jars = [
      { key: "f_t0", word: "w_nyitva", col: "#c8584e", cap: "#ebe4d6", loose: true },
      { key: "f_t1", word: "w_egyforma", col: "#3e6c88", cap: "#cfd4dc", loose: false },
      { key: "f_t2", word: "w_csoki", col: "#6e4636", cap: "#e2b878", loose: false },
      { key: "f_t3", word: "w_nemtudtuk", col: "#b4363e", cap: "#f2eadc", loose: false },
      { key: "f_t4", word: "w_egyforma", col: "#4c7a62", cap: "#ece6d8", loose: false },
      { key: "f_t5", word: "w_sok_betu", col: "#483a64", cap: "#d8cca8", loose: false },
    ];
    let picked = -1;
    let choiceMode = false;
    const jarDraw = (ctx, t, dt, phase) => {
      if (phase !== "front") return;
      ctx.fillStyle = "rgba(18,16,30,0.92)";
      ctx.fillRect(0, 0, VW, VH);
      ctx.fillStyle = "#483e3e";
      ctx.fillRect(24, 114, 272, 46);
      ctx.fillStyle = "#5c4c4a";
      ctx.fillRect(24, 112, 272, 4);
      for (let i = 0; i < 6; i++) {
        const j = jars[i];
        const jx = 46 + i * 42;
        const jy = 86 + (i === picked ? -6 : 0);
        const wobble = j.loose ? Math.round(Math.sin(t * 7) * 1) : 0;
        ctx.fillStyle = j.col;
        ctx.fillRect(jx - 11, jy, 22, 26);
        ctx.fillStyle = "rgba(255,244,216,0.22)";
        ctx.fillRect(jx - 8, jy + 3, 4, 20);
        // Lid
        ctx.fillStyle = j.cap;
        ctx.fillRect(jx - 12 + wobble, jy - 7, 24, 7);
        // Dot or tiny label lines
        if (i === 4) { ctx.fillStyle = "#e07c36"; ctx.fillRect(jx - 2, jy + 10, 4, 4); }
        if (i === 5) {
          ctx.fillStyle = "rgba(240,234,216,0.7)";
          for (let r = 0; r < 4; r++) ctx.fillRect(jx - 7, jy + 6 + r * 4, 14, 1);
        }
      }
      if (picked >= 0 && choiceMode) {
        drawSlip(ctx, 84, 136, engine.t("f_give"), true, 1);
        drawSlip(ctx, 174, 136, engine.t("f_back"), false, 1);
      }
    };
    engine.drawFns.push(jarDraw);
    engine.input.clear();
    await engine.say({ x: 160, y: 38 }, "f_a2", { auto: 2.6 });

    let handed = false;
    while (!handed) {
      await engine.nextFrame();
      if (engine.paused) continue;
      const click = engine.input.consumeClick();
      if (click) {
        if (choiceMode && click.y >= 132 && click.y <= 152) {
          if (click.x >= 80 && click.x <= 162) { handed = true; sound.play("click"); }
          else if (click.x >= 170 && click.x <= 252) { choiceMode = false; picked = -1; sound.play("click"); }
          continue;
        }
        const idx = Math.floor((click.x - 28) / 42);
        if (idx >= 0 && idx < 6 && click.y >= 64 && click.y <= 118) {
          picked = idx;
          inspected.add(idx);
          addSlip(jars[idx].word);
          await engine.say({ x: 46 + idx * 42, y: 54 }, jars[idx].key, { auto: 1.9 });
          if (inspected.size >= 2 || idx === 0) {
            choiceMode = true;
            if (idx === 0) await engine.say({ x: 160, y: 38 }, "f_a3", { auto: 2.1 });
          }
        }
      }
    }
    engine.drawFns = engine.drawFns.filter((f) => f !== jarDraw);
    addSlip("w_nemtudtuk");
    testerDone = true;
  };

  engine.setHint("h_walk", 6.0);
  await engine.fadeTo(0, 0.7);
  await engine.say(bluem, "f_ablak", { auto: 2.0 });

  const spots = [
    {
      x: 42, y: 146, range: 26, cw: 24, ch: 28,
      use: async () => {
        dogWag = 2.8; dogPet = true;
        sound.play("click", { pitch: 1.1 });
        addSlip("w_csakneztuk");
      },
    },
    {
      x: 162, y: 132, range: 28, cw: 24, ch: 40,
      use: async () => {
        await engine.say(bluem, "f_kosar");
        addSlip("w_kosar");
      },
    },
    {
      x: 248, y: 122, range: 28, cw: 26, ch: 36,
      use: async () => { await engine.say(bluem, "f_polc1"); addSlip("w_eper"); },
    },
    {
      x: 298, y: 122, range: 28, cw: 26, ch: 36,
      use: async () => { await engine.say(bluem, "f_polc2"); addSlip("w_virag"); },
    },
    {
      x: 344, y: 122, range: 28, cw: 26, ch: 36,
      use: async () => { await engine.say(bluem, "f_polc3"); addSlip("w_csillog"); },
    },
    {
      x: 408, y: 128, range: 38, cw: 42, ch: 42,
      use: async () => {
        await engine.say(anyu, "f_a1");
        await runTesterShowcase();
        return "__exit__";
      },
    },
  ];

  await engine.explore(bluem, {
    minX: 28, maxX: 454, speed: 58, scrollMax: 160, spots,
    onTick: (dt) => {
      if (dogWag > 0) dogWag = Math.max(0, dogWag - dt);
      if (bluem.x > 165 && sound.ambName === "rain") sound.setAmbient("mall");
    },
  });

  // Security guard enters smoothly from right!
  or.visible = true;
  or.flip = true;
  await engine.walkTo(or, 434, 48, [2, 3, 4], [5]);
  engine.shake(2, 0.14);
  sound.play("thud");
  bluem.flip = false;
  anyu.x = 368;
  anyu.flip = false;
  anyu.setAnim([5], 1);
  await engine.say(or, "f_o1", { foreign: true });
  await engine.say(anyu, "f_a4", { foreign: true });
  await engine.say(or, "f_o2", { foreign: true });
  await engine.say(anyu, "f_a5", { foreign: true });
  await engine.say(or, "f_o3", { foreign: true });
  await engine.fadeTo(1, 0.8);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawLayer);
}

// --- 4. Óvoda udvar (rakéta mászóka, ablakban álló gyerek, sarki néni) + Óvoda + Konyha (MINDIG lejátszódik!) ---
export async function sceneOviEsKonyha(engine) {
  // Part A: ovi_kint
  engine.clearScene();
  engine.bg = "ovi_kint";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("wind");
  engine.lights = [{ x: 214, r: 64, col: "#ffd890" }, { x: 251, r: 48, col: "#ffd890" }];

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 22, fh: 34, x: 32, y: 156, frames: [0, 1], fps: 1.5, z: 12 });
  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 28, fh: 48, x: 24, y: 156, frames: [0, 1], fps: 1.4, z: 11 });
  const ovono = engine.addActor({ id: "ovono", sheet: "ovono", fw: 28, fh: 48, x: 288, y: 156, flip: true, frames: [0, 1], fps: 1.2, z: 11 });

  let climbing = false;
  let climbY = 152;
  let waveT = 0;
  let greeted = false;
  let palmPrint = false;

  const drawExt = (ctx, t, dt, phase) => {
    if (phase === "back") {
      // Lonely child peeking from warm window (x:216..226, y:110..130, clear of mullion at 213..215!)
      const cx = 221;
      const mirror = Math.abs(bluem.x - 214) < 34;
      ctx.fillStyle = "#5c3c48";
      ctx.fillRect(cx - 4, 120, 8, 11);
      ctx.fillStyle = "#e6b692";
      ctx.fillRect(cx - 3, 113, 6, 7);
      ctx.fillStyle = "#6c4832";
      ctx.fillRect(cx - 4, 112, 8, 3);
      if (mirror || waveT > 0) {
        const w = Math.round(Math.sin(t * 9) * 1.5);
        ctx.fillStyle = "#e6b692";
        ctx.fillRect(cx - 6, 117 + w, 2, 4);
        palmPrint = true;
      }
      if (palmPrint) {
        ctx.fillStyle = "rgba(255,232,190,0.45)";
        ctx.fillRect(cx - 6, 119, 2, 2);
      }
    }
  };
  engine.drawFns.push(drawExt);
  engine.setHint("h_walk", 5.5);
  await engine.fadeTo(0, 0.65);

  const extSpots = [
    {
      x: 88, y: 114, range: 26, cw: 26, ch: 68,
      use: async () => {
        // Rear-view red rocket climb ([6,7,8,9] frames!)
        climbing = true;
        bluem.x = 88;
        climbY = 148;
        bluem.setAnim([6, 7, 8, 9], 5);
        engine.setHint("h_climb", 4.5);
        while (climbing) {
          const dt = await engine.nextFrame();
          if (engine.paused) continue;
          const v = engine.input.vdir();
          const h = engine.input.dir();
          if (v !== 0) {
            climbY = Math.max(82, Math.min(148, climbY + v * 42 * dt));
            bluem.y = climbY;
            bluem.setAnim([6, 7, 8, 9], 6);
          } else {
            bluem.setAnim([6], 1);
          }
          if (h !== 0 || engine.input.consumeAction() || engine.input.consumeClick()) {
            climbing = false;
            bluem.y = 156;
            bluem.setAnim([0, 1], 1.5);
            bluem.x = h > 0 ? 108 : 68;
          }
        }
      },
    },
    {
      x: 214, y: 128, range: 30, cw: 30, ch: 36,
      use: async () => {
        waveT = 2.5;
        bluem.setAnim([0, 1], 1.5);
        sound.play("click", { pitch: 1.3 });
        await engine.wait(0.8);
      },
    },
    {
      x: 288, y: 140, range: 26, cw: 24, ch: 40,
      use: async () => {
        if (!greeted) {
          greeted = true;
          engine.state.koszont = true;
          await engine.say(bluem, "ok_b");
          await engine.say(ovono, "ok_n");
        }
      },
    },
    {
      x: 251, y: 136, range: 22, cw: 24, ch: 42,
      use: async () => "__exit__",
    },
  ];
  await engine.explore(bluem, { minX: 24, maxX: 296, speed: 54, spots: extSpots, onTick: (dt) => {
    if (waveT > 0) waveT = Math.max(0, waveT - dt);
  }});
  if (!greeted) engine.state.koszont = false;
  engine.drawFns = engine.drawFns.filter((f) => f !== drawExt);

  // Part B: ovi (sentence-building with collected Szócetlik nudged by kids' chatter!)
  await engine.fadeTo(1, 0.45);
  engine.clearScene();
  engine.bg = "ovi";
  sound.setAmbient("office");

  const tOvi = engine.addActor({ id: "ovono", sheet: "ovono", fw: 28, fh: 48, x: 162, y: 142, frames: [0, 1], fps: 1.3, z: 10 });
  const bOvi = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 22, fh: 34, x: 132, y: 158, frames: [0, 1], fps: 1.5, z: 12 });
  const k1 = engine.addActor({ id: "k1", sheet: "ovisok", fw: 22, fh: 34, x: 76, y: 156, frames: [0, 1], fps: 1.2, z: 11 });
  const k2 = engine.addActor({ id: "k2", sheet: "ovisok", fw: 22, fh: 34, x: 214, y: 156, flip: true, frames: [2, 3], fps: 1.4, z: 11 });
  const k3 = engine.addActor({ id: "k3", sheet: "ovisok", fw: 22, fh: 34, x: 256, y: 154, flip: true, frames: [4, 5], fps: 1.3, z: 11 });

  await engine.fadeTo(0, 0.45);
  await engine.say(tOvi, "o_1");
  await engine.say(k2, "o_2");
  await engine.say(tOvi, "o_3");
  await engine.say(bOvi, "o_4");
  await engine.say(k1, "o_5");

  const pool = engine.state.szavak.length >= 2
    ? engine.state.szavak.slice(0, 4)
    : ["w_nyitva", "w_nemtudtuk", "w_csakneztuk"];
  if (!pool.includes("w_tolvaj")) pool.push("w_tolvaj");

  const pickSlip = async (chatterKeys, actorList) => {
    let sel = 0;
    let chatterT = 0;
    let ci = 0;
    const boxes = pool.map((k, i) => ({ k, x: 24 + (i % 2) * 140, y: 130 + Math.floor(i / 2) * 18, w: 132, h: 13 }));
    const ov = (ctx, t, dt, phase) => {
      if (phase !== "front") return;
      for (let i = 0; i < boxes.length; i++) {
        const bx = boxes[i];
        drawSlip(ctx, bx.x, bx.y, engine.t(bx.k), i === sel, 0.96);
      }
    };
    engine.drawFns.push(ov);
    engine.input.clear();
    let chosen = null;
    while (!chosen) {
      const dt = await engine.nextFrame();
      if (engine.paused) continue;
      chatterT += dt;
      if (chatterT > 2.2) {
        chatterT = 0;
        const ac = actorList[ci % actorList.length];
        engine.sayNow(ac, chatterKeys[ci % chatterKeys.length], { auto: 2.0, whisper: true, keepOthers: true });
        ci++;
      }
      if (engine.input.consumeLeft() || engine.input.consumeUp()) sel = (sel + boxes.length - 1) % boxes.length;
      if (engine.input.consumeRight() || engine.input.consumeDown()) sel = (sel + 1) % boxes.length;
      const click = engine.input.consumeClick();
      if (click) {
        const hit = boxes.findIndex((b) => click.x >= b.x && click.x <= b.x + b.w && click.y >= b.y && click.y <= b.y + b.h);
        if (hit >= 0) chosen = boxes[hit].k;
      } else if (engine.input.consumeAction()) {
        chosen = boxes[sel].k;
      }
    }
    engine.drawFns = engine.drawFns.filter((f) => f !== ov);
    engine.clearBubbles();
    return chosen;
  };

  const oChoice = await pickSlip(["o_z1", "o_z2", "o_z3"], [k1, k2, k3]);
  if (oChoice === "w_nyitva" || oChoice === "w_nemtudtuk" || oChoice === "w_csakneztuk") {
    engine.state.spoken += 1;
    await engine.say(tOvi, "o_jo");
  } else {
    engine.state.swallowed += 1;
    await engine.say(tOvi, "o_rossz");
  }

  // Part C: konyha (1988 evening) — ALWAYS plays! Warm golden lamp + horned Anyu wall shadow!
  await engine.fadeTo(1, 0.55);
  engine.clearScene();
  engine.bg = "konyha";
  sound.setAmbient("rain");
  engine.lights = [{ x: 238, r: 96, col: "#ffd488" }];
  engine.addParticles("rain", { x: 22, y: 22, w: 66, h: 26 }, 22, ["#8fa6c2", "#6c82a0"]);

  const bK = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 22, fh: 34, x: 222, y: 158, frames: [0, 1], fps: 1.5, z: 12 });
  const aK = engine.addActor({ id: "anyu", sheet: "anyu", fw: 28, fh: 48, x: 146, y: 154, frames: [0, 1], fps: 1.3, z: 11 });
  const aShadow = engine.addShadow({ actor: aK, wallX: 102, wallY: 156, scale: 1.24, demon: 0.08, alpha: 0.4 });

  await engine.fadeTo(0, 0.65);
  await engine.say(aK, "h_1");
  if (!engine.state.koszont) {
    aShadow.targetDemon = 0.55;
    await engine.say(aK, "h_neni");
  } else {
    await engine.say(aK, "h_peace");
  }

  await engine.say(aK, "h_2");
  aShadow.targetDemon = 0.88;
  const kChoice = await pickSlip(["h_z1", "h_z2", "h_z3"], [aK, aK, aK]);
  if (kChoice === "w_nyitva" || kChoice === "w_nemtudtuk" || kChoice === "w_csakneztuk") {
    aShadow.targetDemon = 0.05;
    engine.state.spoken += 1;
    await engine.say(aK, "h_jo");
    await engine.say(aK, "h_r1");
    await engine.say(aK, "h_r2");
    await engine.say(bK, "h_r3");
  } else {
    aShadow.targetDemon = 0.96;
    engine.state.swallowed += 1;
    await engine.say(aK, "h_z1");
    await engine.say(bK, "h_r3");
  }
  await engine.fadeTo(1, 0.7);
}

// --- 5. BOMIDO (ma): hamis csipogás, eladó a pult mögött (bomido_counter_fg!), krém-eldörzsölés ---
export async function sceneBomido(engine) {
  engine.clearScene();
  engine.bg = "bomido";
  engine.fg = "bomido_counter_fg";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("mall");
  engine.lights = [{ x: 160, r: 96, col: "#ffdcb0" }];
  engine.addParticles("rain", { x: 8, y: 12, w: 46, h: 120 }, 18, ["#94acc4", "#7088a4"]);

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 28, fh: 48, x: 40, y: 158, frames: [0, 1], fps: 1.4, z: 12 });
  const elado = engine.addActor({ id: "elado", sheet: "elado", fw: 28, fh: 48, x: 290, y: 128, flip: true, frames: [0, 1], fps: 1.2, z: 8 });
  let beeped = false;
  let gateFlash = 0;

  const drawBom = (ctx, t, dt, phase) => {
    if (phase === "front" && gateFlash > 0) {
      gateFlash = Math.max(0, gateFlash - dt * 2);
      ctx.fillStyle = `rgba(224,62,68,${gateFlash * 0.65})`;
      ctx.fillRect(24, 72, 4, 66);
      ctx.fillRect(48, 72, 4, 66);
    }
  };
  engine.drawFns.push(drawBom);
  engine.setHint("h_walk", 5.0);
  await engine.fadeTo(0, 0.65);

  const runHandCream = async () => {
    // Tactile close-up rubbing a white dab of cream smoothly onto Bluem's hand!
    const creamC = document.createElement("canvas");
    creamC.width = 64;
    creamC.height = 48;
    const cctx = creamC.getContext("2d");
    cctx.fillStyle = "#f4efe4";
    cctx.beginPath();
    cctx.arc(32, 24, 10, 0, Math.PI * 2);
    cctx.fill();
    let rubs = 0;
    const ov = (ctx, t, dt, phase) => {
      if (phase !== "front") return;
      ctx.fillStyle = "rgba(18,16,30,0.88)";
      ctx.fillRect(0, 0, VW, VH);
      // Warm hand closeup
      ctx.fillStyle = "#c89070";
      ctx.fillRect(92, 62, 136, 62);
      ctx.fillStyle = "#dca482";
      ctx.fillRect(98, 68, 122, 50);
      ctx.drawImage(creamC, 96, 48, 128, 96);
      drawSlip(ctx, 120, 146, engine.t("h_cream"), rubs >= 8, 0.94);
    };
    engine.drawFns.push(ov);
    engine.input.clear();
    sound.play("spray");
    while (true) {
      await engine.nextFrame();
      if (engine.paused) continue;
      if (engine.input.pointerDown) {
        const cx = Math.floor((engine.input.pointerX - 96) / 2);
        const cy = Math.floor((engine.input.pointerY - 48) / 2);
        if (cx >= 0 && cx < 64 && cy >= 0 && cy < 48) {
          cctx.globalCompositeOperation = "destination-out";
          cctx.fillStyle = "rgba(0,0,0,0.22)";
          cctx.beginPath();
          cctx.arc(cx, cy, 8, 0, Math.PI * 2);
          cctx.fill();
          cctx.globalCompositeOperation = "source-over";
          rubs++;
        }
      }
      const click = engine.input.consumeClick();
      if (engine.input.consumeAction() || (click && click.y > 140)) break;
    }
    engine.drawFns = engine.drawFns.filter((f) => f !== ov);
  };

  let done = false;
  await engine.explore(bluem, {
    minX: 28, maxX: 238, speed: 56,
    spots: [
      {
        x: 160, y: 126, range: 30, cw: 38, ch: 38,
        use: async () => {
          elado.setAnim([2, 3], 3);
          await engine.say(elado, "b_elado");
          // 3 calm response slips
          let sel = 0;
          const opts = ["b_1", "b_2", "b_3"];
          const ov = (ctx, t, dt, phase) => {
            if (phase !== "front") return;
            opts.forEach((k, i) => drawSlip(ctx, 44, 118 + i * 16, engine.t(k), i === sel, 0.96));
          };
          engine.drawFns.push(ov);
          engine.input.clear();
          let picked = -1;
          while (picked < 0) {
            await engine.nextFrame();
            if (engine.input.consumeUp()) sel = (sel + 2) % 3;
            if (engine.input.consumeDown()) sel = (sel + 1) % 3;
            const c = engine.input.consumeClick();
            if (c) {
              const idx = Math.floor((c.y - 118) / 16);
              if (idx >= 0 && idx < 3 && c.x >= 40 && c.x <= 220) picked = idx;
            } else if (engine.input.consumeAction()) picked = sel;
          }
          engine.drawFns = engine.drawFns.filter((f) => f !== ov);
          elado.setAnim([0, 1], 1.2);
          if (picked === 0) {
            engine.state.feloldas = 1;
            engine.state.spoken += 1;
            await runHandCream();
          } else if (picked === 1) {
            engine.state.feloldas = 2;
            await engine.walkTo(bluem, 232, 62);
            sound.play("coin");
          } else {
            engine.state.feloldas = 3;
            engine.state.swallowed += 1;
            await engine.walkTo(bluem, 36, 56);
          }
          done = true;
          return "__exit__";
        },
      },
    ],
    onTick: () => {
      if (!beeped && bluem.x > 64) {
        beeped = true;
        gateFlash = 1.0;
        sound.play("beep");
        engine.sayNow({ x: 38, y: 62 }, "b_beep", { auto: 1.5, col: "#ff9a92" });
      }
    },
  });

  if (done) await engine.fadeTo(1, 0.75);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawBom);
}
