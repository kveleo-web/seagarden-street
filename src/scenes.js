// Sea Garden — gazdag interaktív pixelart jelenetek + játékos mágiás realizmus (nulla szájbarágás!)
import { VW, VH, drawPixelText, measureText } from "./engine.js";
import { runTimingBeat } from "./timing.js";
import { sound } from "./audio.js";
import {
  openPoggelScreen,
  openWorkPhoneScreen,
  openPianoScreen,
  openJogsiScreen,
  openBomidoFocusScreen,
  openFlyerScreen,
  openMarciScreen,
  openNoraScreen,
  openKlaraScreen,
  openZsofiScreen,
  openFlidaCounterScreen,
  openOviCubbyScreen,
  openKonyhaCalScreen,
  openBadacsonyTableScreen,
} from "./fullscreen.js";

// Sétálható tér kezelő sima tehetetlenséggel, Shift futással, ↑ ugrással és porfelhővel
export async function explore(engine, player, {
  minX = 24,
  maxX = 456,
  speed = 46,
  hotspots = [],
  autoCheck = null,
  onTick = null,
  walkAnim = [2, 3, 4, 5, 6, 7],
  idleAnim = [0, 1],
  hintKey = "hint_walk",
  canHop = true,
  hopPower = null,
  hopFrame = null,
  onJump = null,
  dustColor = "rgba(218,206,184,0.68)",
}) {
  engine.hotspots = hotspots;
  engine.setHint(hintKey);
  let curV = 0;
  let distAcc = 0;
  let strideIdx = 0;
  let walking = false;
  let vz = 0;
  let dashT = 0;
  let dashCd = 0;
  let dashDir = 1;
  let dashGhostMask = 0;
  let prevSprint = false;
  player.zOff = 0;
  const grav = 540;
  const jumpV = hopPower ?? (player.fh <= 54 ? 176 : 152);
  const stepPerFrame = walkAnim.length >= 6 ? 4.6 : 6.4;
  const contactA = 0;
  const contactB = walkAnim.length >= 6 ? 3 : Math.floor(walkAnim.length / 2);
  const dust = [];

  const dustOverlay = (ctx, _t, phase) => {
    if (phase === "front" && dust.length > 0) drawSparks(ctx, dust);
  };
  engine.overlays.push(dustOverlay);

  const spawnDust = (x, y, count = 4, spread = 24) => {
    for (let i = 0; i < count; i++) {
      dust.push({
        x: x + (Math.random() - 0.5) * 10,
        y: y - 1,
        vx: (Math.random() - 0.5) * spread,
        vy: -8 - Math.random() * 14,
        grav: 42,
        life: 0.28 + Math.random() * 0.14,
        maxLife: 0.42,
        col: dustColor,
        sz: i % 2 === 0 ? 2 : 1,
      });
    }
  };

  try {
    while (true) {
      const dt = await engine.nextFrame();
      if (engine.paused) continue;

      if (dashCd > 0) dashCd = Math.max(0, dashCd - dt);
      let dir = engine.input.dir();
      if (dir !== 0) {
        engine.input.clickTargetX = null;
      } else if (engine.input.clickTargetX !== null) {
        const dx = engine.input.clickTargetX - player.x;
        if (Math.abs(dx) > 4) dir = dx > 0 ? 1 : -1;
        else engine.input.clickTargetX = null;
      }

      const sprintHeld = engine.input.holdingSprint();
      const sprinting = dir !== 0 && sprintHeld;
      const dashKey = engine.input.consumeDash();
      const sprintTap = sprinting && !prevSprint;
      prevSprint = sprintHeld;

      if ((dashKey || sprintTap) && dashT <= 0 && dashCd <= 0) {
        dashT = 0.18;
        dashCd = 0.38;
        dashDir = dir !== 0 ? dir : (player.flip ? -1 : 1);
        dashGhostMask = 0;
        player.flip = dashDir < 0;
        sound.play("dash");
        engine.addGhost(player, "#8ef0e4", 0.24);
        dashGhostMask = 1;
        spawnDust(player.x, player.y, 6, 38);
      }

      let moveSpeed = speed * (sprinting ? 1.75 : 1.3);
      let targetV = dir * moveSpeed;
      if (dashT > 0) {
        dashT = Math.max(0, dashT - dt);
        curV = dashDir * speed * 2.8;
        targetV = curV;
        if (dashGhostMask === 1 && dashT <= 0.12) {
          engine.addGhost(player, "#8ef0e4", 0.22);
          dashGhostMask = 2;
        } else if (dashGhostMask === 2 && dashT <= 0.06) {
          engine.addGhost(player, "#8ef0e4", 0.18);
          dashGhostMask = 3;
        }
      } else {
        const accel = Math.abs(targetV) > Math.abs(curV) ? 460 : 520;
        if (curV < targetV) curV = Math.min(targetV, curV + accel * dt);
        else if (curV > targetV) curV = Math.max(targetV, curV - accel * dt);
      }

      // Parabolic hop physics (↑ / W)
      if (canHop && engine.input.consumeUp() && player.zOff <= 0.1 && vz === 0) {
        if (onJump) {
          const handled = await onJump(player);
          if (handled) {
            curV = 0; walking = false; dashT = 0;
            continue;
          }
        }
        vz = jumpV;
        sound.play("hop");
        spawnDust(player.x, player.y, 5, 34);
        if (hopFrame !== null) {
          player.timeline = null;
          player.anim = null;
          player.frame = hopFrame;
        }
      }
      if (vz !== 0 || player.zOff > 0) {
        player.zOff += vz * dt;
        vz -= grav * dt;
        if (player.zOff <= 0) {
          player.zOff = 0;
          vz = 0;
          sound.play("land");
          spawnDust(player.x, player.y, 6, 40);
          engine.shake(0.9, 0.06);
          if (!walking) player.setAnim(idleAnim, 1.45);
        }
      }

      if (Math.abs(curV) > 1.5) {
        const prevX = player.x;
        player.x = Math.max(minX, Math.min(maxX, player.x + curV * dt));
        if (dir !== 0 && dashT <= 0) player.flip = dir < 0;
        const moved = Math.abs(player.x - prevX);
        if (moved > 0.05) {
          if (!walking) {
            walking = true;
            if (player.zOff <= 0) {
              player.timeline = null;
              player.anim = null;
              strideIdx = 0;
              player.frame = walkAnim[0];
            }
          }
          distAcc += moved;
          const strideStep = sprinting || dashT > 0 ? stepPerFrame * 0.85 : stepPerFrame;
          if (distAcc >= strideStep) {
            distAcc -= strideStep;
            strideIdx = (strideIdx + 1) % walkAnim.length;
            if (player.zOff <= 0) player.frame = walkAnim[strideIdx];
            if ((strideIdx === contactA || strideIdx === contactB) && player.zOff <= 0) {
              sound.play("step");
              if (sprinting) spawnDust(player.x - (player.flip ? -4 : 4), player.y, 3, 20);
            }
          }
        } else {
          curV = 0;
          dashT = 0;
        }
      } else {
        curV = 0;
        if (walking) {
          walking = false;
          distAcc = 0;
          if (player.zOff <= 0) player.setAnim(idleAnim, 1.45);
        }
      }

      if (onTick) onTick(player, dt);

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
          curV = 0; walking = false; player.zOff = 0; vz = 0;
          player.setAnim(idleAnim, 1.45);
          return await hit();
        }
      }

      const clicked = engine.input.consumeClick();
      const acted = engine.input.consumeAction();
      if (clicked) {
        const hitHot = hotspots.find((h) => !h.done && Math.abs(clicked.x - h.x) <= (h.clickRange ?? 28) && Math.abs(player.x - h.x) <= 72);
        if (hitHot) {
          engine.input.clickTargetX = null;
          curV = 0; walking = false; player.zOff = 0; vz = 0;
          engine.hotspots = [];
          engine.setHint("");
          player.setAnim(idleAnim, 1.45);
          player.flip = hitHot.x < player.x;
          const ret = await hitHot.onUse();
          if (ret === "__exit__") {
            engine.hotspots = [];
            return;
          }
          engine.hotspots = hotspots;
          engine.setHint(hintKey);
          continue;
        }
        engine.input.clickTargetX = clicked.x;
        continue;
      }

      if (acted && near) {
        engine.input.clickTargetX = null;
        curV = 0; walking = false; player.zOff = 0; vz = 0;
        engine.hotspots = [];
        engine.setHint("");
        player.setAnim(idleAnim, 1.45);
        player.flip = near.x < player.x;
        const ret = await near.onUse();
        if (ret === "__exit__") {
          engine.hotspots = [];
          return;
        }
        engine.hotspots = hotspots;
        engine.setHint(hintKey);
      }
    }
  } finally {
    player.zOff = 0;
    engine.overlays = engine.overlays.filter((f) => f !== dustOverlay);
  }
}

export function drawSparks(ctx, list) {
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

// --- 1. Lakás · reggel (9 interaktív tárgy: zongora, szarka, POGGEL, Terrence, parfüm, lámpa, jogsi, farmer, ajtó) ---
export async function sceneLakasReggel(engine) {
  engine.clearScene();
  engine.bg = "lakas";
  engine.setLights([
    { x: 326, y: 138, r: 175, col: [255, 212, 138], str: 0.90 },
    { x: 185, y: 118, r: 145, col: [130, 178, 236], str: 0.56 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 30], strength: 0.30, lights: [{ x: 326, y: 142, r: 165 }, { x: 185, y: 118, r: 120 }] });
  engine.showBanner("ban_lakas");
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
  let crowT = 0; // >0 while hopping crow visits windowsill
  let perfumeHits = 0;
  let terrenceVisits = 0;
  let doorChecked = false;

  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    if (lampOff) {
      ctx.fillStyle = "rgba(18,26,42,0.34)";
      ctx.fillRect(0, 0, VW, VH);
    }
    // Cold-blue blinking tabletop work phone LED (quiet somatic tug)
    ctx.fillStyle = "#18222c";
    ctx.fillRect(284, 184, 8, 4);
    if (Math.sin(time * 2.6) > 0.35) {
      ctx.fillStyle = "#62b8f0";
      ctx.fillRect(287, 185, 2, 2);
      ctx.fillStyle = "rgba(98,184,240,0.22)";
      ctx.fillRect(284, 182, 8, 7);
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
    if (motes.length > 0) drawSparks(ctx, motes);
  });

  await engine.fadeTo(0, 0.7);
  await engine.wait(0.2);

  const hotspots = [
    {
      x: 74, iy: 158, range: 34, done: false,
      onUse: async () => {
        await openPianoScreen(engine);
      },
    },
    {
      x: 185, iy: 128, range: 30, done: false,
      onUse: async () => {
        sound.play("knock");
        crowT = 2.0;
        await engine.wait(0.5);
      },
    },
    {
      x: 248, iy: 186, range: 18, clickRange: 18, done: false,
      onUse: async () => {
        await openPoggelScreen(engine);
      },
    },
    {
      x: 266, iy: 174, range: 18, clickRange: 18, done: false,
      onUse: async () => {
        terrenceVisits++;
        if (terrenceVisits === 1) {
          await engine.say(terrence, "l_t1");
          await engine.say(bluem, "l_b1");
          await engine.say(terrence, "l_t2");
          await engine.say(terrence, "l_t3");
        } else if (terrenceVisits === 2) {
          terrence.setAnim([2, 3, 2, 0], 1.5);
          await engine.say(terrence, "l_t_extra");
          terrence.setTimeline([[0, 2.2, 0.9], [1, 0.85, 0.3], [2, 0.42, 0.1], [3, 0.95, 0.25], [4, 0.12, 0.02]]);
        } else {
          terrence.setAnim([2, 3, 2, 0], 1.5);
          await engine.say(terrence, "l_t_extra2");
          terrence.setTimeline([[0, 2.2, 0.9], [1, 0.85, 0.3], [2, 0.42, 0.1], [3, 0.95, 0.25], [4, 0.12, 0.02]]);
        }
      },
    },
    {
      x: 288, iy: 168, range: 18, clickRange: 18, done: false,
      onUse: async () => {
        await openWorkPhoneScreen(engine);
      },
    },
    {
      x: 306, iy: 158, range: 18, clickRange: 18, done: false,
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
          await engine.say(terrence, "l_perf_empty_t");
          await engine.say(bluem, "l_perf_empty_b");
        } else {
          await engine.say(terrence, "l_perf_t");
        }
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 326, iy: 146, range: 18, clickRange: 18, done: false,
      onUse: async () => {
        sound.play("click");
        lampOff = !lampOff;
        await engine.wait(0.2);
      },
    },
    {
      x: 344, iy: 186, range: 18, clickRange: 18, done: false,
      onUse: async () => {
        await openJogsiScreen(engine);
      },
    },
    {
      x: 368, iy: 186, range: 20, clickRange: 20, done: false,
      onUse: async () => {
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.2);
        await engine.say(bluem, "l_jeans_b");
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 412, iy: 170, range: 28, clickRange: 28, done: false,
      onUse: async () => {
        if (!doorChecked) {
          // Unspoken threshold double-check & glance back at Terrence
          doorChecked = true;
          bluem.flip = false;
          bluem.setAnim([8], 1);
          await engine.wait(0.18);
          sound.play("click");
          bluem.setAnim([11], 1);
          bluem.flip = true;
          await engine.wait(0.45);
          bluem.setAnim([0, 1], 1.45);
          return;
        }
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
  engine.setLights([
    { x: 240, y: 182, r: 195, col: [255, 204, 126], str: 0.92 },
    { x: 140, y: 132, r: 115, col: [255, 224, 148], str: 0.65 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 32], strength: 0.34, lights: [{ x: 240, y: 184, r: 175 }, { x: 140, y: 158, r: 95 }], mist: 0.14, mistY: 204, mistCol: [28, 26, 56] });
  engine.showBanner("ban_utca");
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: 252 }], 68, ["rgba(186,208,224,0.36)", "rgba(218,232,240,0.22)"]);
  engine.addFx("splash", [{ x: 24, y: 242, w: 432, h: 20 }], 18, ["#c6dce8", "#f0cf88"]);

  let echoAlpha = 0;
  let echoHinted = false;
  let shutterShake = 0;
  let shutterHits = 0;
  let catEyesT = 0;
  let catDashX = -40; // >0 while alley cat darts across the wet street
  let blackoutT = 0;
  let capGlintT = 0;
  const fxBurst = [];

  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back" && echoAlpha > 0.01) {
      ctx.save();
      ctx.globalAlpha = echoAlpha;
      ctx.drawImage(engine.assets.utca_flida_echo, 171, 144, 138, 78);
      ctx.restore();
    }
    if (phase === "back") {
      // Wrought-iron streetlamp pole beside left shutter (x: 140, kickable blackout gag!)
      ctx.fillStyle = "#1c222e";
      ctx.fillRect(139, 132, 3, 114);
      ctx.fillRect(136, 240, 9, 6);
      ctx.fillRect(134, 126, 13, 8);
      const lit = blackoutT <= 0 || (blackoutT < 0.55 && Math.sin(time * 38) > 0.1);
      ctx.fillStyle = lit ? "#ffdf88" : "#2e343e";
      ctx.fillRect(136, 128, 9, 5);
      if (lit) {
        ctx.save();
        ctx.fillStyle = "rgba(255,214,126,0.16)";
        ctx.beginPath();
        ctx.moveTo(134, 134);
        ctx.lineTo(147, 134);
        ctx.lineTo(174, 250);
        ctx.lineTo(106, 250);
        ctx.closePath();
        ctx.fill();
        // Subtle wet-puddle amber reflection beneath the lit streetlamp
        ctx.fillStyle = "rgba(255,214,126,0.22)";
        ctx.fillRect(126, 248, 28, 2);
        ctx.fillStyle = "rgba(255,224,148,0.16)";
        ctx.fillRect(131, 251, 18, 2);
        ctx.fillRect(134, 254, 12, 2);
        ctx.restore();
      }
    }
    if (phase === "front") {
      if (blackoutT > 0) {
        blackoutT = Math.max(0, blackoutT - 0.016);
        const flick = blackoutT < 0.55 && Math.sin(time * 42) > 0.15;
        if (!flick) {
          ctx.fillStyle = "rgba(6,10,20,0.52)";
          ctx.fillRect(0, 0, VW, VH);
        }
      }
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
      if (catDashX > 0 && catDashX < 496) {
        catDashX += 3.6;
        const cy = 240 - Math.abs(Math.sin(catDashX * 0.25)) * 5;
        const cx = Math.floor(catDashX);
        ctx.fillStyle = "#161a24";
        ctx.fillRect(cx, cy, 12, 6);
        ctx.fillRect(cx + 10, cy - 3, 5, 5);
        ctx.fillRect(cx - 5, cy - 2 + Math.round(Math.sin(catDashX * 0.4) * 2), 6, 2);
        ctx.fillRect(cx + 11, cy - 5, 1, 2);
        ctx.fillRect(cx + 14, cy - 5, 1, 2);
        ctx.fillStyle = "#f6dc6a";
        ctx.fillRect(cx + 13, cy - 2, 1, 1);
      }
      if (capGlintT > 0) {
        capGlintT = Math.max(0, capGlintT - 0.016);
        ctx.fillStyle = "#f2f6fa";
        ctx.fillRect(78, 252, 3, 2);
        ctx.fillStyle = "#62f0de";
        ctx.fillRect(79, 251, 1, 1);
      }
      if (fxBurst.length > 0) drawSparks(ctx, fxBurst);
    }
  });

  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 52, y: 248, flip: false, z: 22, blinkFrame: 10,
  });
  await engine.fadeTo(0, 0.65);

  const hintEcho = async () => {
    echoHinted = true;
    for (let i = 0; i < 42; i++) {
      await engine.nextFrame();
      echoAlpha = Math.sin((i / 41) * Math.PI) * 0.25;
    }
    echoAlpha = 0;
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
        sound.play("pulse");
        shutterShake = 0.28;
        // Brief unspoken startle recoil (guarded hunched shoulders)
        bluem.setAnim([11], 1);
        engine.tension = 0.25;
        bluem.x = bluem.x < 96 ? Math.max(30, bluem.x - 3) : Math.min(450, bluem.x + 3);
        if (shutterHits === 1) {
          sound.play("mew");
          catDashX = 94;
        }
        if (shutterHits >= 2) {
          await engine.wait(0.25);
          sound.play("mew");
          catEyesT = 1.6;
          engine.motifs.add("shutter_cat");
        }
        let ease = 0;
        while (ease < 0.55) {
          ease += await engine.nextFrame();
          engine.tension = Math.max(0, 0.25 * (1 - ease / 0.55));
        }
        engine.tension = 0;
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 140, iy: 186, range: 22, done: false,
      onUse: async () => {
        bluem.setAnim([8, 9], 4.5);
        await engine.wait(0.14);
        sound.play("electric");
        engine.shake(2.4, 0.14);
        engine.flash("#fff6c8", 0.22, 0.12);
        blackoutT = 1.65;
        for (let i = 0; i < 16; i++) {
          fxBurst.push({ x: 140 + (Math.random() - 0.5) * 6, y: 130, vx: (Math.random() - 0.5) * 70, vy: -20 - Math.random() * 34, grav: 120, life: 0.45 + Math.random() * 0.2, maxLife: 0.65, col: i % 2 === 0 ? "#fff8b8" : "#78f0ff", sz: 2 });
        }
        await engine.wait(0.35);
        bluem.setAnim([0, 1], 1.45);
      },
    },
    {
      x: 240, iy: 184, range: 38, done: false,
      onUse: async () => {
        await openBomidoFocusScreen(engine);
      },
    },
    {
      x: 368, iy: 190, range: 28, done: false,
      onUse: async () => {
        await openFlyerScreen(engine);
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
      if (!echoHinted && Math.abs(p.x - 240) < 22) {
        hintEcho();
      }
      return null;
    },
  });
}

// --- 3. Iroda · hétfő (iroda_fg deskek + ülő kollégák + oldallépéses buborékok + Quality praise toast!) ---
export async function sceneIroda(engine, state) {
  engine.clearScene();
  engine.bg = "iroda";
  engine.fg = "iroda_fg";
  engine.setLights([
    { x: 426, y: 124, r: 180, col: [148, 184, 236], str: 0.62 },
    { x: 198, y: 144, r: 115, col: [98, 224, 206], str: 0.45 },
    { x: 88, y: 92, r: 110, col: [244, 152, 72], str: 0.55 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 30], strength: 0.28, lights: [{ x: 426, y: 124, r: 165 }, { x: 200, y: 150, r: 115 }] });
  engine.showBanner("ban_iroda");
  sound.setAmbient("office");
  engine.addFx("rain", [{ x: 376, y: 46, w: 100, h: 158 }], 18, ["rgba(182,208,224,0.34)"]);

  const marci = engine.addActor({ id: "marci", sheet: "kollegak", fw: 36, fh: 64, x: 116, y: 234, flip: true, z: 10, headH: 48, shadow: false });
  marci.setTimeline([[0, 0.35, 0.14], [1, 0.18, 0.06], [0, 0.22, 0.08], [1, 0.16, 0.05], [0, 1.35, 0.55]]);
  const marciWS = engine.addWallShadow({ actor: marci, wallX: 116, wallY: 204, scale: 1.48, demon: 0.08, alpha: 0.38 });
  const nora = engine.addActor({ id: "nora", sheet: "kollegak", fw: 36, fh: 64, x: 206, y: 234, flip: false, z: 10, headH: 48, shadow: false });
  nora.setTimeline([[3, 1.1, 0.35], [4, 0.48, 0.15], [5, 0.65, 0.2], [4, 0.42, 0.12]]);
  const klara = engine.addActor({ id: "klara", sheet: "kollegak", fw: 36, fh: 64, x: 296, y: 234, flip: true, z: 10, headH: 48, shadow: false });
  klara.setTimeline([[6, 1.8, 0.5], [7, 0.72, 0.15], [8, 1.25, 0.35], [6, 1.1, 0.4]]);
  const zsofi = engine.addActor({ id: "zsofi", sheet: "kollegak", fw: 36, fh: 64, x: 386, y: 234, flip: true, z: 10, headH: 48, shadow: false });
  zsofi.setTimeline([[12, 1.3, 0.4], [13, 0.5, 0.15], [14, 0.9, 0.25], [13, 0.45, 0.12]]);
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 68, y: 254, flip: false, z: 22, headH: 68, blinkFrame: 10,
  });

  let liftReadoutT = 0;
  let plantNoteT = 0;
  let lastKlaraFrame = 6;
  let foosGlow = 0;
  let foosShown = false;
  let planeX = 12;
  const leafBurst = [];

  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      // Auto-lighting glass-walled BLEIBE KIND self-playing foosball room (x: 164..236, y: 106..172)
      const near = Math.abs(bluem.x - 200) < 58;
      foosGlow += ((near ? 1 : 0.12) - foosGlow) * 0.08;
      if (near && !foosShown && foosGlow > 0.65) {
        foosShown = true;
        engine.sayHandle(null, "foos_plaque", { plaque: true, anchor: { x: 200, y: 84 }, auto: 1.9, draft: false });
      }
      if (foosGlow > 0.06) {
        ctx.save();
        ctx.globalAlpha = foosGlow * 0.72;
        ctx.fillStyle = "#1c545c";
        ctx.fillRect(164, 106, 72, 66);
        ctx.fillStyle = "#28765c";
        ctx.fillRect(184, 152, 32, 10);
        // Self-moving foosball rods
        const rOff = Math.round(Math.sin(time * 6.5) * 3);
        ctx.fillStyle = "#d8e6f0";
        for (const rx of [190, 198, 206, 212]) ctx.fillRect(rx, 151 + rOff, 1, 10);
        // Bouncing white ball inside empty booth
        const bx = Math.floor(199 + Math.sin(time * 5.2) * 11);
        const by = Math.floor(156 + Math.cos(time * 7.1) * 3);
        ctx.fillStyle = "#fff8e8";
        ctx.fillRect(bx, by, 2, 2);
        ctx.restore();
      }
      // Paper airplane gliding gently across office ceiling
      planeX = (planeX + 0.36) % 520;
      const px = Math.floor(planeX - 20);
      const py = Math.floor(62 + Math.sin(planeX * 0.04) * 4);
      ctx.fillStyle = "#f2ecdc";
      ctx.fillRect(px, py, 8, 2);
      ctx.fillRect(px + 2, py + 2, 4, 1);
      ctx.fillStyle = "#b8c0d4";
      ctx.fillRect(px + 1, py - 1, 5, 1);
      return;
    }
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
      ctx.fillRect(220, 146, 62, 16);
      ctx.strokeStyle = "#8a7a36";
      ctx.strokeRect(220.5, 146.5, 61, 15);
      drawPixelText(ctx, "NE LOCSOLD", 224, 151, "#322b18");
    }

    if (klara.frame === 7 && lastKlaraFrame !== 7) {
      ctx.fillStyle = "rgba(255,244,196,0.34)";
      ctx.fillRect(Math.floor(klara.x + 8), 182, 16, 16);
    }
    lastKlaraFrame = klara.frame;

    if (leafBurst.length > 0) drawSparks(ctx, leafBurst);
  });

  await engine.fadeTo(0, 0.7);

  // Brief unspoken arrival room-scan glance
  bluem.setAnim([11], 1);
  bluem.flip = false;
  await engine.wait(0.22);
  bluem.flip = true;
  await engine.wait(0.18);
  bluem.flip = false;
  await engine.wait(0.15);
  bluem.setAnim([0, 1], 1.45);

  const stepAsideToDesk = async (deskX) => {
    const side = bluem.x < deskX ? -30 : 30;
    const standX = Math.max(36, Math.min(448, deskX + side));
    await engine.walkTo(bluem, standX, 52);
    bluem.flip = standX > deskX;
  };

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
      x: 116, iy: 184, range: 30, clickRange: 30, done: false,
      onUse: async () => {
        await stepAsideToDesk(116);
        marci.flip = bluem.x < marci.x;
        marci.setAnim([0], 1);
        const res = await openMarciScreen(engine);
        if (res && res.locked) {
          bluem.setAnim([11], 1);
          engine.tension = 0.34;
          engine.setCamera(1.12, 140, 198);
          marciWS.targetDemon = 0.72;
          sound.play("pulse");
          marci.setAnim([2], 1);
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
            onPulse: (isPause, interrupted) => {
              marciWS.targetDemon = interrupted ? 0.98 : (isPause ? 0.24 : 0.78);
            },
          });
          marciWS.targetDemon = 0.06;
          engine.setCamera(1.0);
          state.officeOutcome = out;
          if (out === "spoke") {
            if (state) state.spoken = (state.spoken || 0) + 1;
            await engine.say(bluem, "i_marci_b_pause");
            await engine.say(marci, "i_marci_after_ok");
          } else if (out === "sharp") {
            if (state) state.sharp = (state.sharp || 0) + 1;
            if (state) state.spoken = (state.spoken || 0) + 1;
            await engine.say(marci, "i_marci_reply_sharp");
            await engine.say(bluem, "i_marci_after_sharp");
          } else {
            if (state) state.swallowed = (state.swallowed || 0) + 1;
            await engine.say(marci, "i_marci_after_silent");
          }
          // Unspoken thought after the exchange (cool thought bubble, turning slightly away)
          bluem.flip = true;
          await engine.say(bluem, "i_marci_b_thought", { thought: true, maxW: 118 });
          // Desktop praise toast to Marci for last night's 23:14 fix
          sound.play("beep");
          engine.sayHandle(null, "i_marci_praise", { plaque: true, anchor: { x: 116, y: 152 }, auto: 2.6, draft: false });
          bluem.setAnim([11], 1);
          await engine.wait(0.8);
          bluem.flip = true; // quiet glance left toward elevator exit
          await engine.wait(0.65);
          let et = 0;
          while (et < 0.6) {
            et += await engine.nextFrame();
            engine.tension = Math.max(0, 0.34 * (1 - et / 0.6));
          }
          engine.tension = 0;
          bluem.setAnim([0, 1], 1.45);
          hotspots[1].done = true;
        }
        marci.setTimeline([[0, 0.35, 0.14], [1, 0.18, 0.06], [0, 1.35, 0.55]]);
      },
    },
    {
      x: 206, iy: 184, range: 28, clickRange: 28, done: false,
      onUse: async () => {
        await stepAsideToDesk(206);
        nora.flip = bluem.x < nora.x;
        await openNoraScreen(engine);
        await engine.say(nora, "i_nora_1");
        await engine.say(bluem, "i_nora_b");
        sound.play("beep");
        await engine.say(nora, "i_nora_2");
        hotspots[2].done = true;
      },
    },
    {
      x: 252, iy: 186, range: 24, clickRange: 24, done: false,
      onUse: async () => {
        sound.play("bag");
        plantNoteT = 2.4;
        for (let i = 0; i < 8; i++) {
          leafBurst.push({ x: 246 + Math.random() * 14, y: 176 + Math.random() * 14, vx: (Math.random() - 0.5) * 18, vy: -8 - Math.random() * 10, grav: 28, life: 0.9, maxLife: 0.9, col: "#44aa6a", sz: 2 });
        }
        await engine.wait(0.45);
      },
    },
    {
      x: 296, iy: 184, range: 28, clickRange: 28, done: false,
      onUse: async () => {
        await stepAsideToDesk(296);
        klara.flip = bluem.x < klara.x;
        klara.setAnim([7], 1);
        await openKlaraScreen(engine);
        await engine.say(klara, "i_klara_1");
        await engine.say(bluem, "i_klara_b");
        await engine.say(klara, "i_klara_2");
        klara.setTimeline([[6, 1.8, 0.5], [7, 0.72, 0.15], [8, 1.25, 0.35]]);
        hotspots[4].done = true;
      },
    },
    {
      x: 386, iy: 184, range: 28, clickRange: 28, done: false,
      onUse: async () => {
        await stepAsideToDesk(386);
        zsofi.flip = bluem.x < zsofi.x;
        zsofi.setAnim([13], 1);
        await openZsofiScreen(engine);
        zsofi.setAnim([14], 1);
        await engine.say(zsofi, "i_zsofi_1");
        await engine.say(bluem, "i_zsofi_b");
        await engine.say(zsofi, "i_zsofi_2");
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

// --- 4. Kantin · ebéd (fancy-nyomasztó márvány + 5 falat: fokozódó feszültség, tompított hang, 3. falatnál fényvibrálás!) ---
export async function sceneKantin(engine) {
  engine.clearScene();
  engine.bg = "kantin";
  engine.fg = "kantin_asztal";
  engine.setLights([
    { x: 295, y: 114, r: 220, col: [255, 224, 156], str: 0.78 },
    { x: 230, y: 80, r: 140, col: [255, 212, 138], str: 0.65 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 30], strength: 0.28, lights: [{ x: 230, y: 150, r: 155 }, { x: 372, y: 150, r: 145 }] });
  engine.showBanner("ban_kantin");
  sound.setAmbient("canteen");
  sound.setAmbientMuffle(0);
  const leafLayer = engine.addFx("leaf", [{ x: 34, y: 50, w: 412, h: 140 }], 8, ["#b49658", "#8e784c", "#c8ab6c"]);

  const bluem = engine.addActor({
    id: "bluem_ul", sheet: "bluem_ul", fw: 36, fh: 38,
    x: 214, y: 207, footOff: 1, frames: [0], z: 10, shadow: false,
  });

  let causticVal = 0;
  let rippleT = 0;
  let glassPulse = 0;
  let ringR = 0;
  let ringActive = false;
  let ringFlash = 0;
  engine.overlays.push((ctx, time, phase) => {
    if (phase !== "front") return;
    engine._drawCaustics(ctx, Math.min(1, causticVal + glassPulse * 0.45), time);
    if (glassPulse > 0) glassPulse = Math.max(0, glassPulse - 0.025);
    if (ringFlash > 0) ringFlash = Math.max(0, ringFlash - 0.04);

    // Emerald cucumber ripple rhythm ring above bowl/plate (clears hint strip y=254)
    if (ringActive && rippleT === 0) {
      const rx = 224, ry = 212;
      const inSweet = Math.abs(ringR - 18) <= 6;
      ctx.save();
      // Target ring
      ctx.strokeStyle = inSweet ? "rgba(156,255,226,0.92)" : "rgba(116,220,204,0.45)";
      ctx.lineWidth = inSweet ? 2 : 1;
      ctx.beginPath();
      ctx.arc(rx, ry, 18, 0, Math.PI * 2);
      ctx.stroke();
      // Shrinking outer beat ring
      ctx.strokeStyle = inSweet ? "#d8fff4" : "#78e6cc";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.arc(rx, ry, Math.max(6, ringR), 0, Math.PI * 2);
      ctx.stroke();
      ctx.restore();
    }
    if (ringFlash > 0.02) {
      ctx.save();
      ctx.globalAlpha = ringFlash * 0.65;
      ctx.strokeStyle = "#b8fff0";
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.arc(224, 212, 18 + (1 - ringFlash) * 18, 0, Math.PI * 2);
      ctx.stroke();
      ctx.restore();
    }

    if (rippleT > 0) {
      const cx = 224, cy = 214, maxR = 340, r = rippleT * maxR;
      ctx.save();
      ctx.globalAlpha = Math.min(1, rippleT * 1.15);
      ctx.fillStyle = "#14222c";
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

  const tensions = [0.12, 0.28, 0.48, 0.68, 0.85];
  for (let i = 0; i < 5; i++) {
    const startC = causticVal;
    const targetC = (i + 1) / 5;
    let waitT = 0;
    let cycleT = 0;
    const fallback = i === 0 ? 4.8 : 4.2;
    let bitOnBeat = false;
    ringActive = true;
    while (waitT < fallback) {
      const dt = await engine.nextFrame();
      waitT += dt;
      cycleT = (cycleT + dt) % 1.45;
      ringR = 40 - (cycleT / 1.45) * 30;
      causticVal = Math.max(causticVal, startC + (targetC - startC) * Math.min(0.45, waitT / fallback));
      if (engine.flicker > 0) engine.flicker = Math.max(0, engine.flicker - dt * 5.0);
      const clk = engine.input.consumeClick();
      if (clk) {
        if (clk.x >= 268 && clk.x <= 292 && clk.y >= 198 && clk.y <= 226) {
          sound.play("clink");
          glassPulse = 1.0;
          continue;
        }
        if (clk.y < 180) {
          for (const lf of leafLayer.items) { lf.vx += 32; }
          sound.play("spray");
          continue;
        }
        bitOnBeat = Math.abs(ringR - 18) <= 6;
        break;
      }
      if (engine.input.consumeAction()) {
        bitOnBeat = Math.abs(ringR - 18) <= 6;
        break;
      }
    }
    ringActive = false;
    if (i === 0) engine.setHint("");
    causticVal = targetC;
    engine.tension = tensions[i];
    sound.setAmbientMuffle(i / 4);
    if (bitOnBeat) {
      sound.play("combo");
      glassPulse = 1.25;
      ringFlash = 1.0;
      engine.shake(1.5, 0.08);
      engine.flash("#a8ffe8", 0.14, 0.12);
    }
    if (i === 2) {
      engine.flicker = 0.72;
      sound.play("pulse");
    }
    bluem.frame = 1;
    await engine.wait(0.12);
    bluem.frame = 2;
    sound.play("crunch");
    let holdT = 0;
    while (holdT < 0.28) {
      const dt = await engine.nextFrame();
      holdT += dt;
      if (engine.flicker > 0) engine.flicker = Math.max(0, engine.flicker - dt * 5.0);
    }
    if (i < 4) {
      bluem.frame = 1;
      await engine.wait(0.12);
      bluem.frame = 0;
    }
  }

  engine.flicker = 0;
  sound.setAmbientMuffle(0);
  sound.setAmbient("rain");
  let rt = 0;
  while (rt < 1.25) {
    rt += await engine.nextFrame();
    rippleT = Math.min(1, rt / 1.25);
  }
  engine.tension = 0;
}

// --- 5. Átcsúszás · 1988-as Dacia 1300 belső térben (eső a szélvédőn, ablaktörlő, or_arny morphing őr, pecsét, sorompó!) ---
export async function sceneAtcsuszas(engine) {
  engine.clearScene();
  engine.bg = "dacia_belul";
  engine.fg = null;
  engine.reflectY = null;
  engine.setLights([
    { x: 240, y: 112, r: 225, col: [192, 206, 232], str: 0.42 },
    { x: 340, y: 92, r: 95, col: [242, 82, 86], str: 0.68 },
  ]);
  engine.setAtmosphere({ tint: [10, 10, 26], strength: 0.34, lights: [{ x: 240, y: 112, r: 210 }] });
  engine.showBanner("ban_dacia");
  sound.setAmbient("motor");
  sound.setAmbientMuffle(0.18);

  let prog = 0; // 0 approach start -> 1 stopped at red border light
  let carSpeed = 0;
  let stage = 0; // 0 approach, 1 guard inspection, 2 rolling under lifted barrier
  let signalGreen = false;
  let barrierAngle = 0; // 0 horizontal closed, +72° lifted upward (negative-X arm)
  let flashTargetX = 240;
  let flashOn = false;
  let shudder = 0;
  let whisperStage = 0;
  let wipersPaused = false;
  let wiperPhase = 0;
  let wiperSidePrev = 1;
  let exitProg = 0;
  let guardActive = false;
  let guardX = 302;
  let guardMorph = 0; // 0 horned indigo demon-guard -> 9 human flat-capped guard
  let guardFlip = true;
  let guardFlipVisible = false;

  // Virtual anchor actor for guard speech bubble placement
  const guardAnchor = engine.addActor({
    id: "border_or_anchor", sheet: "or_arny", fw: 64, fh: 96,
    x: 272, y: 148, footOff: 4, headH: 72, flip: true, z: 10,
  });
  guardAnchor.visible = false;

  // Rain drops strictly inside windshield & right side glass
  const windDrops = Array.from({ length: 46 }, () => ({
    x: 52 + Math.random() * 376,
    y: 28 + Math.random() * 134,
    vy: 82 + Math.random() * 58,
    len: 3 + Math.floor(Math.random() * 4),
  }));

  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      // Traffic signal lights directly inside the painted booth housing (x:334..346, y:84..114)
      ctx.fillStyle = signalGreen ? "#2c181a" : "#f04c52";
      ctx.fillRect(337, 89, 6, 6);
      ctx.fillStyle = signalGreen ? "#58e882" : "#182c1e";
      ctx.fillRect(337, 102, 6, 6);
      ctx.fillStyle = signalGreen ? "rgba(88,232,130,0.28)" : "rgba(240,76,82,0.32)";
      ctx.fillRect(331, signalGreen ? 96 : 83, 18, 18);

      // Subtle stop-zone bracket on wet asphalt inside windshield when approaching
      if (stage === 0) {
        const pulse = 0.42 + 0.3 * Math.sin(time * 4.5);
        ctx.save();
        ctx.globalAlpha = pulse;
        ctx.fillStyle = prog >= 0.85 ? "#8cf0b4" : "#f2cf74";
        ctx.fillRect(222, 152, 36, 2);
        ctx.fillRect(222, 146, 2, 8);
        ctx.fillRect(256, 146, 2, 8);
        ctx.restore();
      }

      // Morphing border guard (or_arny: 64x96, foot_y=92) BEHIND closed barrier, clipped inside windshield
      if (guardActive && guardFlipVisible && engine.assets.or_arny) {
        const f = Math.max(0, Math.min(9, Math.round(guardMorph)));
        ctx.save();
        ctx.beginPath();
        ctx.rect(48, 26, 384, 140);
        ctx.clip();
        const gx = Math.round(guardX);
        const gy = 148;
        ctx.translate(gx, gy);
        if (guardFlip) ctx.scale(-1, 1);
        ctx.drawImage(engine.assets.or_arny, f * 64, 0, 64, 96, -32, -92, 64, 96);
        ctx.restore();
      }

      // Pivoting red-white barrier at post x:358, y:112 IN FRONT of guard!
      ctx.save();
      ctx.translate(358, 112);
      ctx.rotate((barrierAngle * Math.PI) / 180);
      for (let i = 0; i < 11; i++) {
        ctx.fillStyle = i % 2 === 0 ? "#d8464c" : "#ebeae4";
        ctx.fillRect(-i * 14 - 14, -2, 14, 4);
      }
      ctx.restore();
      ctx.fillStyle = "#485266";
      ctx.fillRect(356, 108, 6, 26);

      // Subtle cabin rain streaks strictly clipped to windshield (48,26,384,140)
      ctx.save();
      ctx.beginPath();
      ctx.rect(48, 26, 384, 140);
      ctx.clip();
      const dtSim = 0.016;
      ctx.fillStyle = "rgba(186,214,234,0.42)";
      for (const d of windDrops) {
        d.y += d.vy * dtSim;
        d.x -= 16 * dtSim;
        if (d.y > 168) { d.y = 26; d.x = 48 + Math.random() * 410; }
        ctx.fillRect(Math.floor(d.x), Math.floor(d.y), 1, d.len);
      }

      // Twin animated Dacia 1300 windshield wipers sweeping glass
      const wAng = Math.sin(wiperPhase) * 0.92;
      const drawWiper = (px, py, len) => {
        ctx.save();
        ctx.translate(px, py);
        ctx.rotate(wAng - 0.12);
        ctx.fillStyle = "#1c222e";
        ctx.fillRect(-1, -len, 2, len);
        ctx.fillStyle = "#5c6880";
        ctx.fillRect(0, -len + 4, 1, len - 10);
        ctx.restore();
      };
      drawWiper(146, 166, 84);
      drawWiper(306, 166, 84);

      // Guard flashlight beam sweeping inside cabin windshield
      if (flashOn && guardActive) {
        ctx.fillStyle = "rgba(255,238,186,0.22)";
        ctx.beginPath();
        ctx.moveTo(guardX - 10, 114);
        ctx.lineTo(flashTargetX - 28, 164);
        ctx.lineTo(flashTargetX + 28, 164);
        ctx.closePath();
        ctx.fill();
      }
      ctx.restore();

      // Subtle sandwich glow highlight on backseat shelf (clickable flavour cue)
      if (stage === 0 && prog < 0.25) {
        ctx.fillStyle = "rgba(250,224,158,0.16)";
        ctx.fillRect(210, 236, 60, 16);
      }
    }

    if (phase === "front") {
      // Micro jitter overlay when impatient gas pressed
      if (shudder > 0) {
        ctx.fillStyle = "rgba(232,92,84,0.08)";
        ctx.fillRect(0, 0, VW, VH);
      }
      // Subtle headlight rollout flash exiting border
      if (exitProg > 0) {
        ctx.fillStyle = `rgba(210,226,244,${(exitProg * 0.26).toFixed(2)})`;
        ctx.fillRect(48, 26, 384, 140);
      }
    }
  });

  engine.fade = 0.35;
  engine.fadeColor = "#121a24";
  engine.fadeTo(0, 0.55, "#121a24");
  engine.setHint("hint_drive");

  // Brief Mama & Papa lines inside the cabin so player sees the 1988 family scene clearly
  engine.sayHandle(null, "car_mama", { anchor: { x: 341, y: 122 }, speakerCol: "#e8b48c", auto: 2.1, draft: false });

  // Stage 1: Creep forward through rain toward red checkpoint (zoom 1.0 -> 1.07)
  while (prog < 1.0) {
    const dt = await engine.nextFrame();
    if (!wipersPaused) {
      wiperPhase += dt * (stage === 0 ? 2.4 : 1.9);
      const side = Math.sin(wiperPhase) >= 0 ? 1 : -1;
      if (side !== wiperSidePrev) {
        wiperSidePrev = side;
        sound.play("wiper");
      }
    }
    if (engine.flicker > 0) engine.flicker = Math.max(0, engine.flicker - dt * 6);
    const holding = engine.input.holdingDrive();
    const targetSpd = holding ? 0.34 : 0.11;
    carSpeed += (targetSpd - carSpeed) * Math.min(1, dt * 3.5);
    sound.setMotorSpeed(0.65 + (carSpeed / 0.34) * 1.15);
    prog = Math.min(1.0, prog + carSpeed * dt);
    engine.setCamera(1.0 + prog * 0.07, 256, 118);
    engine.tension = Math.min(0.36, prog * 0.36);

    if (whisperStage === 0 && prog > 0.24) {
      whisperStage = 1;
      engine.clearBubbles();
      engine.sayHandle(null, "car_papa", { anchor: { x: 139, y: 118 }, speakerCol: "#a8c0d4", auto: 2.0, draft: false });
    } else if (whisperStage === 1 && prog > 0.48) {
      whisperStage = 2;
      engine.clearBubbles();
      engine.sayHandle(null, "car_w1", { whisper: true, draft: false, anchor: { x: 240, y: 40 }, auto: 1.9 });
    } else if (whisperStage === 2 && prog > 0.72) {
      whisperStage = 3;
      engine.clearBubbles();
      engine.flicker = 0.55;
      engine.sayHandle(null, "car_w2", { whisper: true, draft: false, anchor: { x: 240, y: 40 }, auto: 1.9 });
    } else if (whisperStage === 3 && prog > 0.88) {
      whisperStage = 4;
      engine.clearBubbles();
      engine.sayHandle(null, "car_w3", { whisper: true, draft: false, anchor: { x: 240, y: 40 }, auto: 1.8 });
    }
  }

  // Smooth stealth stop reward if driver eased off right at red line
  if (!engine.input.holdingDrive()) {
    sound.play("combo");
    engine.flash("#a4f0ca", 0.12, 0.12);
  }

  // Stage 2: Red light halt + or_arny emerges beside booth & morphs demon -> human!
  stage = 1;
  carSpeed = 0;
  sound.setMotorSpeed(0.62);
  engine.tension = 0.48;
  sound.setAmbientMuffle(0.45);
  engine.setHint("");

  let stoppedPrompt = false;
  guardActive = true;
  guardFlipVisible = true;
  guardFlip = true;
  guardX = 302;
  guardMorph = 0;
  sound.play("demonLow");
  engine.flicker = 0.65;

  const checkImpatient = () => {
    if (engine.input.consumeRight() || engine.input.consumeAction()) {
      shudder = 0.25;
      sound.play("knock");
      engine.shake(2.0, 0.12);
      engine.flash("#e85c54", 0.12, 0.10);
      if (!stoppedPrompt) {
        stoppedPrompt = true;
        engine.clearBubbles();
        engine.sayHandle(null, "car_stop", { whisper: true, draft: false, anchor: { x: 240, y: 40 }, auto: 1.6 });
      }
    }
  };

  while (guardX > 250) {
    const dt = await engine.nextFrame();
    if (!wipersPaused) wiperPhase += dt * 1.4;
    if (shudder > 0) shudder = Math.max(0, shudder - dt);
    if (engine.flicker > 0) engine.flicker = Math.max(0, engine.flicker - dt * 2.2);
    checkImpatient();
    guardX = Math.max(250, guardX - 28 * dt);
    const tMorph = Math.max(0, Math.min(1, (302 - guardX) / 52));
    guardMorph = tMorph * 9;
    guardAnchor.x = guardX;
  }
  guardMorph = 9;
  flashOn = true;

  engine.clearBubbles();
  engine.sayHandle(null, "", {
    rawText: engine.opts.lang === "en" ? "…stay still…" : "…maradj mozdulatlan…",
    whisper: true,
    draft: false,
    anchor: { x: 240, y: 40 },
    auto: 1.1,
  });

  // Sweep flashlight across windshield into cabin
  let swT = 0;
  while (swT < 1.15) {
    const dt = await engine.nextFrame();
    swT += dt;
    if (!wipersPaused) wiperPhase += dt * 1.2;
    if (shudder > 0) shudder = Math.max(0, shudder - dt);
    checkImpatient();
    flashTargetX = 240 + Math.sin(swT * 2.8) * 76;
  }
  engine.clearBubbles();
  await engine.say(guardAnchor, "car_g1", { foreign: true, draft: false });
  await engine.say(guardAnchor, "car_g2", { foreign: true, draft: false });

  // 1.1s tense rain silence (pause wipers!) + heartbeat pulse
  wipersPaused = true;
  engine.tension = 0.68;
  engine.flicker = 0.68;
  sound.play("pulse");
  let silT = 0;
  while (silT < 1.1) {
    const dt = await engine.nextFrame();
    silT += dt;
    if (engine.flicker > 0) engine.flicker = Math.max(0, engine.flicker - dt * 5.0);
    if (shudder > 0) shudder = Math.max(0, shudder - dt);
    checkImpatient();
  }

  // Heavy passport stamp!
  sound.play("stamp");
  engine.shake(2.4, 0.16);
  await engine.wait(0.45);
  flashOn = false;
  wipersPaused = false;

  // Guard steps back beside booth
  guardFlip = false;
  while (guardX < 306) {
    const dt = await engine.nextFrame();
    wiperPhase += dt * 2.0;
    guardX = Math.min(306, guardX + 30 * dt);
  }
  guardFlipVisible = false;

  // Signal clicks GREEN, barrier lifts UPWARD (+72°)!
  sound.play("click");
  signalGreen = true;
  engine.setLights([
    { x: 240, y: 112, r: 225, col: [192, 206, 232], str: 0.42 },
    { x: 340, y: 105, r: 105, col: [88, 232, 130], str: 0.72 },
  ]);
  sound.play("creak");
  let bt = 0;
  while (bt < 0.9) {
    const dt = await engine.nextFrame();
    bt += dt;
    wiperPhase += dt * 2.3;
    barrierAngle = 72 * Math.min(1, bt / 0.9);
    engine.tension = Math.max(0.2, 0.68 - (bt / 0.9) * 0.42);
  }
  barrierAngle = 72;

  // Stage 3: Roll forward through lifted barrier into FLIDA 1988 (zoom 1.07 -> 1.15)
  stage = 2;
  engine.setHint("hint_drive");
  let rollT = 0;
  while (rollT < 1.55) {
    const dt = await engine.nextFrame();
    wiperPhase += dt * 3.1;
    const holding = engine.input.holdingDrive();
    rollT += dt * (holding ? 1.45 : 0.85);
    exitProg = Math.min(1, rollT / 1.55);
    sound.setMotorSpeed(0.95 + exitProg * 1.4);
    engine.setCamera(1.07 + exitProg * 0.08, 256, 114);
    engine.tension = Math.max(0, 0.24 * (1 - exitProg));
    sound.setAmbientMuffle(Math.max(0, 0.45 * (1 - exitProg)));
  }

  engine.tension = 0;
  engine.flicker = 0;
  sound.setAmbientMuffle(0);
  engine.setHint("");
  sound.play("wiper");
  await engine.fadeTo(1, 0.75, "#142028");
}

// --- 6. FLIDA, Oberpullendorf, 1988 (7 tárgy + CCTV monitor + 5-slot teszter-pult!) ---
export async function sceneFlida(engine, state = null) {
  engine.clearScene();
  engine.bg = "flida";
  engine.setLights([
    { x: 378, y: 108, r: 195, col: [255, 214, 142], str: 0.96 },
    { x: 64, y: 120, r: 135, col: [118, 168, 224], str: 0.48 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 28], strength: 0.28, lights: [{ x: 378, y: 112, r: 185 }, { x: 64, y: 126, r: 120 }] });
  engine.showBanner("ban_flida");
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
  let cctvFlash = 0;
  let dogShakeT = 0;

  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      // Shivering wet stray dog tied outside left rainy window (x: 34, y: 196)
      if (dogShakeT > 0) dogShakeT = Math.max(0, dogShakeT - 0.016);
      const sh = Math.sin(time * (dogShakeT > 0 ? 46 : 18)) > 0.35 ? 1 : 0;
      const dx = 34 + sh;
      const dy = 196;
      // Leash tied to window frame edge
      ctx.strokeStyle = "#485266";
      ctx.beginPath();
      ctx.moveTo(14, 184);
      ctx.lineTo(dx + 14, dy + 4);
      ctx.stroke();
      // Wet brown-slate dog silhouette (back legs, body, head, floppy ears, tucked tail)
      ctx.fillStyle = "#1c2230";
      ctx.fillRect(dx, dy + 3, 14, 7);
      ctx.fillRect(dx + 1, dy + 10, 3, 5);
      ctx.fillRect(dx + 10, dy + 10, 3, 5);
      ctx.fillRect(dx - 3, dy + 7, 3, 2); // tucked tail
      ctx.fillRect(dx + 11, dy - 2, 7, 7); // head
      ctx.fillRect(dx + 16, dy + 1, 3, 3); // snout
      ctx.fillRect(dx + 10, dy - 1, 2, 5); // floppy ear
      ctx.fillStyle = "#46586e"; // damp coat rim sheen
      ctx.fillRect(dx + 2, dy + 3, 10, 1);
      ctx.fillRect(dx + 12, dy - 2, 5, 1);
      ctx.fillStyle = "#8ea8c4"; // tiny blinking eye
      if (Math.sin(time * 2.1) > -0.88) ctx.fillRect(dx + 15, dy, 1, 1);
      return;
    }
    if (phase !== "front") return;

    // Small glowing cyan CCTV monitor mounted above right checkout corner
    ctx.fillStyle = "#161d24";
    ctx.fillRect(422, 122, 32, 22);
    ctx.fillStyle = cctvFlash > 0 ? "#24545c" : "#102830";
    ctx.fillRect(424, 124, 28, 18);
    if (cctvFlash > 0) cctvFlash = Math.max(0, cctvFlash - 0.016);
    // Live tiny silhouettes mapped to Bluem & Anyu positions
    const bx = Math.floor(426 + (bluem.x / 480) * 24);
    const ax = Math.floor(426 + (anyu.x / 480) * 24);
    ctx.fillStyle = "#7cf2ea";
    ctx.fillRect(bx, 134, 2, 6);
    ctx.fillRect(ax, 132, 2, 8);
    // Scanline bar
    const sl = Math.floor((time * 18) % 18);
    ctx.fillStyle = "rgba(130,248,240,0.22)";
    ctx.fillRect(424, 124 + sl, 28, 2);
    if (Math.sin(time * 4) > 0.2) {
      ctx.fillStyle = "#ff5c58";
      ctx.fillRect(449, 126, 2, 2);
    }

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
  });

  await engine.fadeTo(0, 0.7);

  const momWalk = (async () => {
    await engine.wait(0.25);
    await engine.walkTo(anyu, 392, 48, [0, 1], [2, 3, 4, 3]);
    anyu.flip = false;
    engine.sayHandle(anyu, "f_a1", { auto: 1.7 });
  })();

  const shelfUse = async (x, plaqueKey, color, sneeze = false) => {
    if (state && Array.isArray(state.flidaWords) && !state.flidaWords.includes(plaqueKey)) {
      state.flidaWords.push(plaqueKey);
    }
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
        dogShakeT = 0.95;
        sound.play("splash");
        for (let i = 0; i < 8; i++) {
          scent.push({ x: 40 + Math.random() * 12, y: 196 + Math.random() * 6, vx: (Math.random() - 0.5) * 32, vy: -18 - Math.random() * 18, grav: 90, life: 0.55, maxLife: 0.55, col: "#b6d8f2", sz: 1 });
        }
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
      x: 438, iy: 134, range: 28, clickRange: 26, done: false,
      onUse: async () => {
        cctvFlash = 1.2;
        sound.play("beep");
        await engine.say(null, "flida_cctv", { plaque: true, anchor: { x: 422, y: 108 }, auto: 1.5, draft: false });
      },
    },
    {
      x: 382, iy: 184, range: 28, done: false,
      onUse: async () => {
        if (guardTriggered) return;
        guardTriggered = true;
        await momWalk;
        await engine.walkTo(bluem, 366, 36);
        bluem.flip = false;
        await engine.say(anyu, "f_a2");

        await openFlidaCounterScreen(engine);

        anyu.setAnim([5], 1);
        await engine.wait(0.25);

        const or = engine.addActor({ id: "or", sheet: "or", fw: 36, fh: 64, x: -18, y: 244, z: 16 });
        const orWS = engine.addWallShadow({ actor: or, wallX: -18, wallY: 224, scale: 1.65, demon: 0.85, alpha: 0.55 });
        sound.play("demonLow");
        await engine.walkTo(or, 326, 50, [0, 1], [2, 3, 4, 3]);
        orWS.wallX = 326;
        orWS.targetDemon = 0.25;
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
        orWS.targetDemon = 0;
        await engine.wait(0.8);
        await engine.fadeTo(1, 0.8);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, { minX: 30, maxX: 446, speed: 38, hotspots });
}

// --- 6b. Panelovi udvar, 1988 (esős udvar: mászható rakéta, homokozó, sarok-néni, ajtó!) ---
export async function sceneOviKint(engine, _state = null) {
  engine.clearScene();
  engine.bg = "ovi_kint";
  engine.reflectY = 236;
  engine.setLights([
    { x: 320, y: 180, r: 145, col: [255, 218, 146], str: 0.85 },
    { x: 428, y: 180, r: 140, col: [255, 214, 138], str: 0.72 },
    { x: 132, y: 145, r: 115, col: [224, 98, 92], str: 0.35 },
  ]);
  engine.setAtmosphere({ tint: [10, 12, 28], strength: 0.30, lights: [{ x: 320, y: 180, r: 130 }, { x: 372, y: 184, r: 115 }] });
  engine.showBanner("ban_ovi_kint");
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: 248 }], 62, ["rgba(186,210,228,0.34)", "rgba(218,232,244,0.20)"]);
  engine.addFx("splash", [{ x: 20, y: 230, w: 440, h: 18 }], 16, ["#bfd8e6", "#e4c496"]);

  const neigh = engine.addActor({ id: "neigh", sheet: "ovono", fw: 36, fh: 64, x: 56, y: 222, flip: false, z: 10, blinkFrame: 2 });
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44,
    x: 268, y: 224, flip: true, z: 22, blinkFrame: 8,
  });

  let cakes = 0;
  let momOut = false;
  let anyu = null;
  let climbing = false;
  let greeted = false;
  let winPalmT = 0;
  const fx = [];

  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      // Lonely child silhouette inside warm left window right pane (x: 320..337, y: 162..198) tracking Bluem
      const track = Math.max(-3, Math.min(3, Math.round((bluem.x - 328) * 0.03)));
      const cx = 328 + track;
      const bob = Math.round(Math.sin(time * 1.4) * 0.8);
      ctx.fillStyle = "rgba(64,46,42,0.78)";
      ctx.fillRect(cx - 4, 174 + bob, 8, 8); // head
      ctx.fillRect(cx - 6, 182 + bob, 12, 16); // shoulders
      ctx.fillRect(cx + (track >= 0 ? 5 : -8), 182 + bob, 3, 6); // small hand on glass
      if (winPalmT > 0) {
        winPalmT = Math.max(0, winPalmT - 0.008);
        ctx.save();
        ctx.globalAlpha = Math.min(0.68, winPalmT);
        ctx.fillStyle = "#f8f0dc";
        ctx.fillRect(cx - 2, 179, 5, 5);
        ctx.fillRect(cx - 3, 176, 1, 3);
        ctx.fillRect(cx - 1, 175, 1, 4);
        ctx.fillRect(cx + 1, 175, 1, 4);
        ctx.fillRect(cx + 3, 176, 1, 3);
        ctx.restore();
      }
      return;
    }
    if (phase !== "front") return;
    // Sand-cakes piled inside the sandbox (x: 188..224, y: 204)
    for (let i = 0; i < cakes; i++) {
      const cx = 190 + i * 13;
      const cy = 205;
      ctx.fillStyle = "#c8a060";
      ctx.fillRect(cx, cy, 8, 5);
      ctx.fillStyle = "#e8c484";
      ctx.fillRect(cx + 1, cy - 2, 6, 3);
      ctx.fillStyle = "#f4dca6";
      ctx.fillRect(cx + 2, cy - 2, 4, 1);
    }
    if (climbing && bluem.zOff >= 70) {
      if (Math.sin(time * 5.2) > 0) {
        ctx.fillStyle = "#fff6cc";
        ctx.fillRect(131, 92, 3, 3);
      }
    }
    if (fx.length > 0) drawSparks(ctx, fx);
  });

  await engine.fadeTo(0, 0.7);

  const runRocketClimb = async () => {
    climbing = true;
    bluem.x = 132;
    bluem.flip = false;
    bluem.setAnim([9], 0.5);
    let wasMoving = false;
    engine.hotspots = [];
    engine.setHint("hint_climb");
    let climbY = Math.max(4, bluem.zOff || 0);
    let topTime = 0;
    let stepSfxT = 0;
    const prevMomTask = { started: false };

    while (true) {
      const dt = await engine.nextFrame();
      if (engine.paused) continue;
      stepSfxT = Math.max(0, stepSfxT - dt);
      const up = engine.input.keys.has("ArrowUp") || engine.input.keys.has("KeyW");
      const down = engine.input.keys.has("ArrowDown") || engine.input.keys.has("KeyS");
      const leftRight = engine.input.dir();
      const moving = up || down;

      if (moving && !wasMoving) {
        bluem.setAnim([9, 10, 11, 12], 5.6);
        wasMoving = true;
      } else if (!moving && wasMoving) {
        bluem.setAnim([9], 0.5);
        wasMoving = false;
      }

      if (up) {
        climbY = Math.min(82, climbY + 68 * dt);
        if (stepSfxT <= 0) {
          sound.play("climb");
          stepSfxT = 0.22;
        }
      } else if (down) {
        climbY = Math.max(0, climbY - 72 * dt);
        if (stepSfxT <= 0) {
          sound.play("climb");
          stepSfxT = 0.24;
        }
      }
      bluem.zOff = climbY;

      if (climbY >= 70) {
        engine.motifs.add("rocket");
        topTime += dt;
        engine.setCamera(1.10, 146, 152);
        if (topTime > 2.5 && !momOut && !prevMomTask.started) {
          prevMomTask.started = true;
          momOut = true;
          anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 36, fh: 64, x: 370, y: 222, flip: true, z: 16 });
          (async () => {
            await engine.walkTo(anyu, 166, 62, [0, 1], [2, 3, 4, 3]);
            anyu.flip = true;
            anyu.setAnim([5], 1);
          })();
        }
      } else {
        engine.setCamera(1.0);
      }

      if ((leftRight !== 0 && climbY >= 0) || (down && climbY <= 1)) {
        // Safe hop down off the rocket
        bluem.x = leftRight > 0 ? 158 : (leftRight < 0 ? 106 : 132);
        while (bluem.zOff > 0) {
          const fdt = await engine.nextFrame();
          bluem.zOff = Math.max(0, bluem.zOff - 190 * fdt);
        }
        sound.play("land");
        engine.shake(1.1, 0.08);
        for (let i = 0; i < 6; i++) {
          fx.push({ x: bluem.x + (Math.random() - 0.5) * 10, y: 223, vx: (Math.random() - 0.5) * 32, vy: -14 - Math.random() * 14, grav: 70, life: 0.35, maxLife: 0.35, col: "#cde4ee", sz: 2 });
        }
        break;
      }
    }

    climbing = false;
    engine.setCamera(1.0);
    bluem.setAnim([0, 1], 1.45);
    engine.setHint("hint_walk");
  };

  const hotspots = [
    {
      x: 58, iy: 178, range: 26, done: false,
      onUse: async () => {
        if (greeted) return;
        greeted = true;
        await engine.say(bluem, "ok_greet_b");
        await engine.say(neigh, "ok_greet_n");
        hotspots[0].done = true;
      },
    },
    {
      x: 132, iy: 174, range: 28, clickRange: 26, done: false,
      onUse: async () => {
        await runRocketClimb();
      },
    },
    {
      x: 206, iy: 206, range: 28, done: false,
      onUse: async () => {
        if (cakes < 3) {
          cakes++;
          sound.play("knock");
          for (let i = 0; i < 6; i++) {
            fx.push({ x: 190 + (cakes - 1) * 13 + 4, y: 203, vx: (Math.random() - 0.5) * 24, vy: -16 - Math.random() * 10, grav: 80, life: 0.4, maxLife: 0.4, col: "#e6be78", sz: 2 });
          }
          if (cakes === 3) hotspots[2].done = true;
          await engine.wait(0.28);
        }
      },
    },
    {
      x: 320, iy: 180, range: 28, clickRange: 26, done: false,
      onUse: async () => {
        winPalmT = 1.6;
        sound.play("focus");
        await engine.say(null, "ovi_win_lbl", { plaque: true, anchor: { x: 320, y: 152 }, auto: 1.5, draft: false });
      },
    },
    {
      x: 370, iy: 184, range: 32, clickRange: 30, done: false,
      onUse: async () => {
        sound.play("click");
        await engine.fadeTo(1, 0.7);
        return "__exit__";
      },
    },
  ];

  await explore(engine, bluem, {
    minX: 28, maxX: 438, speed: 42, hotspots,
    onJump: async (p) => {
      if (Math.abs(p.x - 132) <= 22) {
        await runRocketClimb();
        return true;
      }
      return false;
    },
  });
}

// --- 7. Óvoda, 1988 (előjáték: fakockák, radiátor, vitorlás jelem, biciklis gyerek -> körjáték!) ---
export async function sceneOvi(engine, state) {
  engine.clearScene();
  engine.bg = "ovi";
  engine.setLights([
    { x: 136, y: 88, r: 165, col: [162, 194, 238], str: 0.56 },
    { x: 340, y: 88, r: 165, col: [162, 194, 238], str: 0.56 },
    { x: 240, y: 120, r: 195, col: [255, 224, 160], str: 0.68 },
  ]);
  engine.setAtmosphere({ tint: [14, 12, 28], strength: 0.24, lights: [{ x: 240, y: 132, r: 195 }] });
  engine.showBanner("ban_ovi");
  sound.setAmbient("clock");
  engine.addFx("leaf", [{ x: 102, y: 50, w: 68, h: 80 }, { x: 306, y: 50, w: 68, h: 80 }], 6, ["#c89c4c", "#a47e3e", "#e0bc6c"]);

  const ovono = engine.addActor({ id: "ovono", sheet: "ovono", fw: 36, fh: 64, x: 132, y: 246, z: 10, blinkFrame: 2 });
  const ovonoWS = engine.addWallShadow({ actor: ovono, wallX: 132, wallY: 222, scale: 1.54, demon: 0.12, alpha: 0.44 });
  const a = engine.addActor({ id: "oa", sheet: "ovisok", fw: 28, fh: 44, x: 186, y: 250, flip: true, frames: [0, 1], z: 12 });
  const b = engine.addActor({ id: "ob", sheet: "ovisok", fw: 28, fh: 44, x: 224, y: 246, flip: true, frames: [2, 3], z: 11 });
  const c = engine.addActor({ id: "oc", sheet: "ovisok", fw: 28, fh: 44, x: 316, y: 248, flip: true, frames: [4, 5], z: 12 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44, x: 366, y: 250, flip: true, z: 22, blinkFrame: 8 });

  let blockState = 0; // 0 normal, 1 extra stacked, 2 toppled!
  let heatT = 0;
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
        await openOviCubbyScreen(engine);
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

  if (state && Array.isArray(state.flidaWords) && state.flidaWords.length > 0) {
    engine.sayHandle(null, state.flidaWords[0], { whisper: true, draft: false, anchor: { x: 240, y: 120 }, auto: 1.5 });
  }
  engine.setCamera(1.10, 210, 198);
  ovonoWS.targetDemon = 0.68;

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
    wordTiles: ["tile_ovi_1", "tile_ovi_2", "tile_ovi_3"],
    onPulse: (isPause, interrupted) => {
      ovonoWS.targetDemon = interrupted ? 0.96 : (isPause ? 0.22 : 0.72);
    },
  });
  ovonoWS.targetDemon = 0.05;
  engine.setCamera(1.0);

  if (out === "spoke") {
    state.resolution = 1;
    if (state) state.spoken = (state.spoken || 0) + 1;
    await engine.say(bluem, "o_jo1");
    await engine.say(bluem, "o_jo2");
    a.flip = true;
    b.flip = true;
    await engine.say(ovono, "o_jo3");
  } else {
    if (state) state.swallowed = (state.swallowed || 0) + 1;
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
  engine.setLights([{ x: 248, y: 66, r: 225, col: [255, 212, 132], str: 1.05 }]);
  engine.setAtmosphere({ tint: [10, 10, 26], strength: 0.42, lights: [{ x: 248, y: 122, r: 185 }] });
  engine.showBanner("ban_konyha");
  sound.setAmbient("drip");
  engine.addFx("rain", [{ x: 34, y: 46, w: 88, h: 92 }], 16, ["rgba(154,182,224,0.38)"]);
  engine.addFx("steam", [{ x: 214, y: 108, w: 20, h: 28 }], 10, ["rgba(242,236,224,0.48)"]);
  engine.addFx("mote", [{ x: 332, y: 102, w: 112, h: 112 }], 8, ["#f6dca0", "#ecd092"]);

  const anyu = engine.addActor({ id: "anyu", sheet: "anyu", fw: 36, fh: 64, x: 122, y: 244, flip: true, z: 10 });
  const anyuWS = engine.addWallShadow({ actor: anyu, wallX: 122, wallY: 222, scale: 1.56, demon: 0.14, alpha: 0.44 });
  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44, x: 332, y: 246, flip: true, z: 22, blinkFrame: 8 });

  let tableShimmer = 0;
  let potHop = 0;
  let heatT = 0;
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
        await openKonyhaCalScreen(engine);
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

        if (state && Array.isArray(state.flidaWords) && state.flidaWords.length > 0) {
          const wk = state.flidaWords[1] || state.flidaWords[0];
          engine.sayHandle(null, wk, { whisper: true, draft: false, anchor: { x: 240, y: 120 }, auto: 1.5 });
        }
        engine.setCamera(1.10, 210, 198);
        anyuWS.targetDemon = 0.76;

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
          wordTiles: ["tile_konyha_1", "tile_konyha_2", "tile_konyha_3"],
          onPulse: (isPause, interrupted) => {
            anyuWS.targetDemon = interrupted ? 0.98 : (isPause ? 0.24 : 0.82);
          },
        });
        anyuWS.targetDemon = 0.08;
        engine.setCamera(1.0);

        if (outcome === "spoke") {
          if (state.resolution !== 1) state.resolution = 2;
          if (state) state.spoken = (state.spoken || 0) + 1;
          await engine.say(bluem, "h_jo1");
          await engine.say(bluem, "h_jo2");
          await engine.wait(0.45);
          await engine.say(anyu, "h_jo3");
        } else {
          if (state.resolution !== 1) state.resolution = 3;
          if (state) state.swallowed = (state.swallowed || 0) + 1;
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

// --- 9. BOMIDO · este (belső tér: bomido_belul.png, lopásgátló kapu téves riasztása, pult mögötti eladó -> 1., 2. vagy 3. ág!) ---
export async function sceneBomidoEste(engine, state) {
  engine.clearScene();
  engine.bg = "bomido_belul";
  engine.fg = null;
  engine.reflectY = null;
  engine.setLights([
    { x: 228, y: 84, r: 190, col: [255, 224, 158], str: 0.72 },
    { x: 398, y: 120, r: 155, col: [255, 206, 134], str: 0.68 },
    { x: 56, y: 142, r: 118, col: [118, 166, 224], str: 0.46 },
  ]);
  engine.setAtmosphere({ tint: [12, 12, 28], strength: 0.28, lights: [{ x: 228, y: 128, r: 175 }, { x: 398, y: 154, r: 135 }] });
  engine.showBanner("ban_bomido");
  sound.setAmbient("mall");
  engine.addFx("rain", [{ x: 18, y: 72, w: 74, h: 140 }], 16, ["rgba(186,208,224,0.34)"]);

  // Virtual anchor actor for clerk speech bubbles (rendered clipped BEHIND wooden counter y<=167!)
  const clerk = engine.addActor({
    id: "clerk", sheet: "kollegak", fw: 36, fh: 64,
    x: 398, y: 202, flip: true, frames: [9, 10], fps: 1.0, z: 10, headH: 56, shadow: false,
  });
  clerk.visible = false;
  let clerkFrame = 9;

  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64,
    x: 42, y: 242, flip: false, z: 22, blinkFrame: 10,
  });

  const fx = [];
  let gateTriggered = false;
  let gateAlarmT = 0;

  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      // Render clerk upper body cleanly behind counter surface (y <= 167)
      if (engine.assets.kollegak) {
        ctx.save();
        ctx.beginPath();
        ctx.rect(344, 104, 108, 63);
        ctx.clip();
        const cx = Math.round(clerk.x);
        const cy = Math.round(clerk.y);
        const f = clerkFrame;
        ctx.translate(cx, cy);
        ctx.scale(-1, 1);
        ctx.drawImage(engine.assets.kollegak, f * 36, 0, 36, 64, -18, -62, 36, 64);
        ctx.restore();
      }
      // Subtle ambient LED dot on anti-theft gate pillars (x:55, x:95, y:138)
      const alarmOn = gateAlarmT > 0 && Math.sin(time * 28) > 0;
      const ledCol = alarmOn ? "#ff4e52" : "#782830";
      ctx.fillStyle = ledCol;
      ctx.fillRect(54, 137, 2, 3);
      ctx.fillRect(94, 137, 2, 3);
      if (alarmOn) {
        ctx.fillStyle = "rgba(255,78,82,0.34)";
        ctx.fillRect(48, 131, 14, 14);
        ctx.fillRect(88, 131, 14, 14);
      }
      return;
    }
    if (phase !== "front") return;
    if (gateAlarmT > 0) gateAlarmT = Math.max(0, gateAlarmT - 0.016);
    if (!gateTriggered && bluem.x >= 76) {
      gateTriggered = true;
      gateAlarmT = 1.1;
      sound.play("beep");
      engine.sayHandle(null, "gate_beep", { plaque: true, anchor: { x: 75, y: 112 }, auto: 1.4, draft: false });
    }
    if (fx.length > 0) drawSparks(ctx, fx);
  });

  const res = state.resolution || 3;
  await engine.fadeTo(0, 0.7);

  if (res === 1) {
    // Calm step inside through gate, browse TESTER shelf, clerk check + timing beat + checkout
    await engine.walkTo(bluem, 90, 44);
    await engine.wait(0.35);
    await engine.walkTo(bluem, 228, 42);
    bluem.setAnim([8, 9], 3.2);
    for (let i = 0; i < 8; i++) {
      fx.push({ x: 228 + (Math.random() - 0.5) * 18, y: 162, vx: (Math.random() - 0.5) * 16, vy: -12 - Math.random() * 14, life: 0.9, maxLife: 0.9, col: i % 2 === 0 ? "#8ef6ea" : "#f6dca0", sz: 1 });
    }
    await engine.wait(0.75);
    clerkFrame = 11;
    await engine.say(clerk, "b_c1");
    engine.flicker = 0.55;
    const out = await runTimingBeat(engine, {
      steps: [
        { type: "speak", actor: clerk, key: "b_c2", hold: 0.7 },
        { type: "pause", sec: 1.8 },
      ],
      bluem,
      interruptKey: "b_p1_sharp",
      mode: "adult",
    });
    engine.flicker = 0;
    if (out === "spoke") {
      if (state) state.spoken = (state.spoken || 0) + 1;
      await engine.say(bluem, "b_p1_ok");
      await engine.say(clerk, "b_c_ok");
    } else if (out === "sharp") {
      if (state) state.sharp = (state.sharp || 0) + 1;
      if (state) state.spoken = (state.spoken || 0) + 1;
      await engine.say(clerk, "b_c_sharp");
    } else {
      if (state) state.swallowed = (state.swallowed || 0) + 1;
    }
    clerkFrame = 9;
    bluem.setAnim([0, 1], 1.45);
    await engine.walkTo(bluem, 356, 48);
    sound.play("bag");
    await engine.wait(0.5);
    await engine.fadeTo(1, 0.8);
    return "done";
  } else if (res === 2) {
    // Fast rush straight past gate to TESTER -> grab & checkout -> exit!
    bluem.setAnim([11], 1);
    engine.tension = 0.35;
    await engine.wait(0.3);
    await engine.walkTo(bluem, 228, 72);
    bluem.setAnim([9], 1);
    await engine.wait(0.45);
    sound.play("bag");
    bluem.setAnim([0, 1], 2);
    engine.tension = 0;
    await engine.wait(0.25);
    await engine.walkTo(bluem, 356, 72);
    await engine.wait(0.35);
    await engine.fadeTo(1, 0.8);
    return "done";
  } else {
    // Freeze right inside anti-theft gate after false alarm, glance twice, slip back out!
    await engine.walkTo(bluem, 92, 42);
    bluem.setAnim([11], 1);
    engine.tension = 0.45;
    sound.play("pulse");
    await engine.wait(0.95);
    bluem.flip = true;
    await engine.wait(0.75);
    bluem.flip = false;
    await engine.wait(0.45);
    bluem.flip = true;
    engine.tension = 0.18;
    await engine.walkTo(bluem, 18, 42);
    engine.tension = 0;
    await engine.fadeTo(1, 0.8);
    return "home";
  }
}

// --- 9b. Lakás · este (3. ág: meghitt játszható este Terrence-szel) ---
export async function sceneLakasEste(engine) {
  engine.clearScene();
  engine.bg = "lakas_este";
  engine.setLights([
    { x: 326, y: 138, r: 195, col: [255, 206, 126], str: 0.96 },
    { x: 185, y: 118, r: 145, col: [110, 152, 224], str: 0.56 },
  ]);
  engine.setAtmosphere({ tint: [10, 10, 26], strength: 0.38, lights: [{ x: 326, y: 146, r: 185 }] });
  engine.showBanner("ban_lakas_este");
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
  engine.overlays.push((ctx, _t, phase) => {
    if (phase !== "front") return;
    if (lampOff) { ctx.fillStyle = "rgba(8,14,26,0.45)"; ctx.fillRect(0, 0, VW, VH); }
  });

  await engine.fadeTo(0, 0.85);
  await engine.walkTo(bluem, 326, 38);
  bluem.flip = true;
  await engine.say(terrence, "l_t_p3_1");
  await engine.say(bluem, "l_b_p3_1");
  await engine.say(terrence, "l_t_p3_2");
  await engine.say(bluem, "l_b_p3_2");

  // Cozy playable evening moment: fullscreen piano, POGGEL shirt/chat, lamp toggle, honey tea, or rest!
  const hotspots = [
    {
      x: 74, iy: 158, range: 36, done: false,
      onUse: async () => {
        await openPianoScreen(engine);
      },
    },
    {
      x: 248, iy: 186, range: 24, done: false,
      onUse: async () => {
        await openPoggelScreen(engine);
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
  engine.setLights([{ x: 240, y: 66, r: 180, col: [176, 204, 218], str: 0.65 }]);
  engine.setAtmosphere({ tint: [12, 14, 28], strength: 0.36, lights: [{ x: 240, y: 130, r: 140 }] });
  engine.showBanner("ban_lift");
  sound.setAmbient("office");
  const liftBluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 36, fh: 64, x: 240, y: 236, z: 20, shadow: false, blinkFrame: 10 });
  await engine.fadeTo(0, 0.8);
  engine.tension = 0.45;
  await engine.wait(1.3);
  liftBluem.setAnim([11], 1);
  engine.flicker = 0.65;
  sound.play("pulse");
  let lfT = 0;
  while (lfT < 0.7) {
    const dt = await engine.nextFrame();
    lfT += dt;
    if (engine.flicker > 0) engine.flicker = Math.max(0, engine.flicker - dt * 5.2);
  }
  engine.flicker = 0;
  engine.tension = 0;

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
  engine.setLights([
    { x: 330, y: 104, r: 360, col: [255, 198, 118], str: 0.95, back: true },
    { x: 84, y: 146, r: 135, col: [255, 218, 148], str: 0.56 },
  ]);
  engine.setAtmosphere({ tint: [28, 14, 30], strength: 0.16, lights: [{ x: 330, y: 118, r: 280 }, { x: 84, y: 146, r: 120 }] });
  engine.showBanner("ban_badacsony");
  const bluem = engine.addActor({
    id: "bluem", sheet: "bluem_ovis", fw: 28, fh: 44,
    x: 128, y: 235, flip: false, z: 22, blinkFrame: 8,
  });
  let tableVisited = false;
  let fishX = 468;
  let ladyT = 0;
  engine.addFx("mote", [{ x: 180, y: 40, w: 260, h: 140 }], 14, ["#ffefc0", "#ffd684"]);
  engine.overlays.push((ctx, time, phase) => {
    if (phase === "back") {
      // Sun shimmer across Balaton horizon
      ctx.fillStyle = "rgba(255,244,194,0.52)";
      for (let i = 0; i < 16; i++) {
        const y = 128 + (i * 5) % 44;
        const x = Math.floor(295 + Math.sin(time * 1.4 + i * 1.7) * 28 + (i % 3) * 14);
        ctx.fillRect(x, y, 4 + (i % 5), 1);
      }

      // Giant Bayer-dithered underwater fish shadow gliding lazily beneath right pier
      fishX -= 0.18;
      if (fishX < -96) fishX = 504;
      const fx0 = Math.floor(fishX);
      const fy0 = 238 + Math.round(Math.sin(time * 0.9) * 3);
      ctx.fillStyle = "rgba(16,38,48,0.42)";
      for (let dy = -12; dy <= 12; dy += 2) {
        const w = Math.floor(Math.sqrt(Math.max(0, 144 - dy * dy)) * 2.2);
        for (let dx = -w; dx <= w; dx += 4) {
          if (((dx + dy) & 3) === 0) continue; // subtle Bayer checkerboard dither
          ctx.fillRect(fx0 + dx, fy0 + dy, 3, 2);
        }
      }
      // Sweeping fish tail fin
      const wag = Math.round(Math.sin(time * 2.6) * 4);
      ctx.fillRect(fx0 + 28, fy0 - 6 + wag, 14, 12);
      ctx.fillRect(fx0 + 40, fy0 - 9 + wag, 8, 18);

      // Faint unspoken shack-corner shadow that fades once Bluem visits the table
      if (!tableVisited) {
        const sa = 0.24 + 0.08 * Math.sin(time * 1.8);
        ctx.fillStyle = `rgba(14,16,32,${sa.toFixed(2)})`;
        ctx.fillRect(62, 124, 24, 72);
        ctx.fillRect(58, 114, 5, 12);
        ctx.fillRect(82, 112, 5, 14);
      }

      // Solo sandcastle & yellow shovel resting on sand patch (x: 284, y: 224)
      ctx.fillStyle = "#b88a52";
      ctx.fillRect(274, 217, 18, 9);
      ctx.fillStyle = "#e0b876";
      ctx.fillRect(274, 214, 4, 3);
      ctx.fillRect(281, 214, 4, 3);
      ctx.fillRect(288, 214, 4, 3);
      ctx.fillStyle = "#5c3e26";
      ctx.fillRect(281, 221, 4, 5); // little dark archway
      // Yellow shovel stuck in sand beside castle
      ctx.fillStyle = "#f2d256";
      ctx.fillRect(295, 215, 2, 11);
      ctx.fillRect(294, 213, 4, 2);
      ctx.fillStyle = "#d4a63a";
      ctx.fillRect(294, 223, 4, 3);
      // Animated 3px red ladybird crawling across parapet!
      if (ladyT > 0) {
        ladyT = Math.max(0, ladyT - 0.008);
        const lx = Math.floor(274 + (1 - ladyT / 1.8) * 16);
        const ly = 212 + ((lx & 1) === 0 ? 0 : 1);
        ctx.fillStyle = "#e23e42";
        ctx.fillRect(lx, ly, 3, 2);
        ctx.fillStyle = "#18141a";
        ctx.fillRect(lx + 1, ly, 1, 1);
      }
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
      x: 184, iy: 196, range: 38, done: false,
      onUse: async () => {
        tableVisited = true;
        await openBadacsonyTableScreen(engine);
      },
    },
    {
      x: 284, iy: 214, range: 28, done: false,
      onUse: async () => {
        ladyT = 1.8;
        sound.play("focus");
        await engine.say(null, "bada_castle_lbl", { whisper: true, anchor: { x: 284, y: 194 }, auto: 1.5, draft: false });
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
      if (p.x >= 372 || idleSec > 24) {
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
