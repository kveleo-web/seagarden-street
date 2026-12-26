// Sea Garden v10 — Intermezzo (1987 Badacsony): Lift -> Backlit Halasbódé -> Cellular Homokvár -> Folyosó
import { VW, VH, drawText, drawSlip } from "./engine.js";
import { sound } from "./audio.js";

export async function sceneLiftEsHalasbode(engine) {
  // Part A: BLEIBE OBEN lift — fish smell match-cut straight into glowing sunset Balaton!
  engine.clearScene();
  engine.bg = "lift";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("office");

  const bLift = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 28, fh: 48, x: 162, y: 158, frames: [0, 1], fps: 1.4, z: 12 });
  let floor = 3;
  let liftT = 0;
  const liftDraw = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    ctx.fillStyle = "#1c1e2e";
    ctx.fillRect(146, 26, 28, 12);
    drawText(ctx, `0${floor}`, 155, 29, "#ffaa52");
  };
  engine.drawFns.push(liftDraw);
  await engine.fadeTo(0, 0.55);

  let holdGold = 0;
  while (liftT < 3.6) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    liftT += dt;
    if (liftT > 1.3 && floor === 3) { floor = 2; sound.play("click", { pitch: 0.7 }); }
    if (liftT > 2.5 && floor === 2) { floor = 1; sound.play("click", { pitch: 0.65 }); }
    if (liftT > 2.9) holdGold = Math.min(1, (liftT - 2.9) / 0.7);
    if (engine.input.consumeAction() || engine.input.consumeClick()) break;
  }
  engine.drawFns = engine.drawFns.filter((f) => f !== liftDraw);

  // Part B: Backlit halasbode (1987) — glowing golden sun, giant Bayer fish shadow, tasting closeup!
  engine.clearScene();
  engine.bg = "halasbode";
  engine.backlight = { x: 112, col: "#ffdf92" };
  engine.reflectY = null;
  engine.fade = 0.85;
  sound.setAmbient("balaton");

  const papa = engine.addActor({ id: "papa", sheet: "strand", fw: 28, fh: 44, x: 96, y: 152, frame: 0, frames: [0], z: 11 });
  const nagyi = engine.addActor({ id: "nagyi", sheet: "strand", fw: 28, fh: 44, x: 128, y: 152, frame: 1, frames: [1], z: 11 });
  const bluem = engine.addActor({ id: "bluem", sheet: "strand", fw: 28, fh: 44, x: 164, y: 152, frame: 2, frames: [2], z: 12 });
  const apu = engine.addActor({ id: "apu", sheet: "strand", fw: 28, fh: 44, x: 204, y: 152, flip: true, frame: 3, frames: [3], z: 11 });
  const anyu = engine.addActor({ id: "anyu", sheet: "strand", fw: 28, fh: 44, x: 238, y: 152, flip: true, frame: 4, frames: [4], z: 11 });
  // Long flat deck shadows stretching forward on dry pier planks (never floating over water!)
  let apuTension = 0.72;
  const drawFish = (ctx, t, dt, phase) => {
    if (phase !== "back") return;
    fishX += dt * 11;
    if (fishX > 360) fishX = -70;
    const fx = Math.floor(fishX);
    ctx.save();
    ctx.globalAlpha = 0.16;
    ctx.fillStyle = "#161c30";
    ctx.fillRect(fx, 114, 34, 8);
    ctx.fillRect(fx + 6, 111, 20, 14);
    ctx.fillRect(fx - 8, 112, 8, 12);
    ctx.restore();
    // Long backlit deck shadows along wooden pier
    ctx.save();
    ctx.fillStyle = "rgba(18,12,26,0.36)";
    for (const [ax, w] of [[96, 12], [128, 14], [164, 9], [204, 14 + apuTension * 8], [238, 12]]) {
      ctx.beginPath();
      ctx.moveTo(ax - w / 2, 152);
      ctx.lineTo(ax + w / 2, 152);
      ctx.lineTo(ax + w + 18, 179);
      ctx.lineTo(ax + 6, 179);
      ctx.closePath();
      ctx.fill();
    }
    ctx.restore();
  };
  let fishX = -60;
  engine.drawFns.push(drawFish);

  await engine.fadeTo(0, 0.75, "#ffd078");
  await engine.say(apu, "i_v1");
  await engine.say(bluem, "i_v2");
  await engine.say(apu, "i_v3");
  await engine.say(anyu, "i_v4");
  await engine.say(apu, "i_v5");

  // Tasting closeup: flaking baked fish + sour cucumber + forbidden beer foam!
  const bites = { fish: 2, ubu: 2, foam: 2 };
  let totalBites = 0;
  const plateDraw = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    ctx.fillStyle = "rgba(38,24,22,0.88)";
    ctx.fillRect(28, 36, 264, 108);
    // Warm wooden pier tabletop
    ctx.fillStyle = "#7a5234";
    ctx.fillRect(36, 44, 248, 92);
    // Paper tray with fried fish (zero harsh black outlines!)
    ctx.fillStyle = "#eae2d0";
    ctx.fillRect(62, 66, 98, 52);
    if (bites.fish > 0) {
      ctx.fillStyle = "#a86c2c";
      ctx.fillRect(72, 74, 40 * (bites.fish / 2) + 28, 30);
      ctx.fillStyle = "#d89c46";
      ctx.fillRect(78, 78, 30 * (bites.fish / 2) + 18, 18);
      ctx.fillStyle = "#f4e6c8";
      ctx.fillRect(88, 84, 14, 6);
    }
    // Fermented cucumber dish
    if (bites.ubu > 0) {
      ctx.fillStyle = "#527c44";
      ctx.fillRect(178, 78, 32, 14 + bites.ubu * 4);
      ctx.fillStyle = "#94c47a";
      ctx.fillRect(184, 82, 20, 8);
    }
    // Small beer glass with cream foam
    ctx.fillStyle = "#c8862e";
    ctx.fillRect(228, 74, 28, 44);
    ctx.fillStyle = "#f6efe0";
    ctx.fillRect(226, 66 - (bites.foam * 2), 32, 10 + bites.foam * 3);
    drawSlip(ctx, 74, 122, "hal", bites.fish > 0, 0.9);
    drawSlip(ctx, 174, 122, "uborka", bites.ubu > 0, 0.9);
    drawSlip(ctx, 224, 122, "hab", bites.foam > 0, 0.9);
  };
  engine.drawFns.push(plateDraw);
  engine.input.clear();
  engine.sayNow(nagyi, "i_n1", { auto: 2.2 });

  while (totalBites < 4) {
    await engine.nextFrame();
    if (engine.paused) continue;
    const c = engine.input.consumeClick();
    if (c) {
      if (c.x < 164 && bites.fish > 0) { bites.fish--; totalBites++; sound.play("crunch"); }
      else if (c.x < 218 && bites.ubu > 0) { bites.ubu--; totalBites++; sound.play("crunch"); }
      else if (bites.foam > 0) { bites.foam--; totalBites++; sound.play("splash"); engine.sayNow(papa, "i_p1", { auto: 1.8 }); }
      apuTension = Math.max(0.08, apuTension - 0.16);
    } else if (engine.input.consumeAction()) {
      totalBites++; sound.play("crunch");
      apuTension = Math.max(0.08, apuTension - 0.16);
    }
  }
  await engine.say(nagyi, "i_n2", { auto: 1.8 });
  engine.drawFns = engine.drawFns.filter((f) => f !== plateDraw && f !== drawFish);
  await engine.fadeTo(1, 0.6);
}

// --- Cellular falling-sand Homokvár (200-column heightfield, blue bucket, heavy D-handle spade + ladybird!) ---
export async function sceneHomokvar(engine) {
  engine.clearScene();
  engine.bg = "homokvar";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("balaton");

  const COLS = 200;
  const OX = 60;
  const BASE = 142;
  const sandH = new Float32Array(COLS);
  const wet = new Float32Array(COLS);
  for (let i = 0; i < COLS; i++) {
    const d = (i - 100) / 56;
    sandH[i] = Math.max(4, 18 * Math.exp(-d * d * 1.4));
  }

  let tool = "shovel"; // shovel | bucket | spade
  let calls = 0;
  let ladyX = 112;
  let ladyY = 116;
  let ladyFly = 0;
  let dusk = 0;
  let exit = false;

  const drawSand = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    // Cellular gravity settling
    for (let pass = 0; pass < 2; pass++) {
      for (let i = 1; i < COLS - 1; i++) {
        const slope = 1.4 + wet[i] * 2.2;
        if (sandH[i] - sandH[i - 1] > slope) { sandH[i] -= 0.45; sandH[i - 1] += 0.45; }
        if (sandH[i] - sandH[i + 1] > slope) { sandH[i] -= 0.45; sandH[i + 1] += 0.45; }
      }
    }
    // Draw golden dry / dark damp sand columns
    for (let i = 0; i < COLS; i++) {
      const h = Math.floor(sandH[i]);
      const isW = wet[i] > 0.35;
      ctx.fillStyle = isW ? "#9e7c50" : "#e6c68a";
      ctx.fillRect(OX + i, BASE - h, 1, h);
      ctx.fillStyle = isW ? "#bc9866" : "#f4dca6";
      ctx.fillRect(OX + i, BASE - h, 1, 2);
    }
    // Ladybird sitting or hopping across wet sand tower
    const lx = Math.floor(ladyX);
    const ly = Math.floor(ladyY - Math.sin(ladyFly * Math.PI) * 14);
    if (ladyFly > 0) ladyFly = Math.max(0, ladyFly - dt * 2.0);
    ctx.fillStyle = "#c83034";
    ctx.fillRect(lx, ly + 1, 5, 2);
    ctx.fillRect(lx + 1, ly, 3, 4);
    ctx.fillStyle = "#1a1420";
    ctx.fillRect(lx + 2, ly, 1, 4);
    ctx.fillRect(lx + 1, ly + 2, 1, 1);
    ctx.fillRect(lx + 3, ly + 1, 1, 1);

    // Subtle sunset cooling tint as player keeps calling Anyu
    if (dusk > 0.01) {
      ctx.fillStyle = `rgba(38,24,56,${dusk * 0.42})`;
      ctx.fillRect(0, 0, VW, VH);
    }

    // Minimal tool slips cleanly above bottom hint bar
    drawSlip(ctx, 22, 148, "lapát", tool === "shovel", 0.94);
    drawSlip(ctx, 74, 148, "vödör", tool === "bucket", 0.94);
    drawSlip(ctx, 128, 148, "ásó", tool === "spade", 0.94);
    drawSlip(ctx, 240, 148, engine.t("i_h1"), calls > 0, 0.96);
  };
  engine.drawFns.push(drawSand);
  engine.setHint("h_sand", 6.5);
  await engine.fadeTo(0, 0.65);

  while (!exit) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;
    if (engine.input.consumeBack() && engine.onPause) { await engine.onPause(); continue; }
    const click = engine.input.consumeClick();
    if (click) {
      if (click.y >= 144) {
        if (click.x < 68) { tool = "shovel"; sound.play("click"); }
        else if (click.x < 122) { tool = "bucket"; sound.play("click"); }
        else if (click.x < 176) { tool = "spade"; sound.play("click"); }
        else if (click.x >= 230) {
          calls++;
          dusk = Math.min(1, calls * 0.34);
          await engine.say({ x: 256, y: 146 }, "i_h1", { auto: 1.1 });
          if (calls === 1) await engine.say({ x: 180, y: 66 }, "i_h2", { auto: 1.6 });
          else if (calls === 2) await engine.say({ x: 180, y: 66 }, "i_h3", { auto: 1.8 });
          else {
            await engine.say({ x: 180, y: 66 }, "i_h4", { auto: 2.2 });
            exit = true;
          }
        }
        continue;
      }
      const ci = Math.max(4, Math.min(COLS - 5, click.x - OX));
      if (tool === "shovel") {
        sound.play("sand");
        for (let k = -9; k <= 9; k++) sandH[ci + k] = Math.min(72, sandH[ci + k] + Math.max(0, 7 - Math.abs(k) * 0.7));
      } else if (tool === "bucket") {
        sound.play("splash");
        for (let k = -12; k <= 12; k++) wet[ci + k] = 1.0;
      } else {
        sound.play("sand", { pitch: 0.75 });
        for (let k = -14; k <= 14; k++) sandH[ci + k] = Math.min(82, sandH[ci + k] + Math.max(0, 12 - Math.abs(k) * 0.8));
        ladyX = OX + ci;
        ladyY = BASE - sandH[ci] - 4;
        ladyFly = 1.0;
      }
    }
    if (engine.input.consumeAction()) {
      calls++;
      if (calls >= 3) exit = true;
      else await engine.say({ x: 180, y: 66 }, "i_h2", { auto: 1.4 });
    }
  }
  await engine.fadeTo(1, 0.7);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawSand);
}

// --- Folyosó: homokos lábnyomok + 4 éves tükörkép az üvegben -> kártyacsippanásra eltűnik ---
export async function sceneFolyoso(engine) {
  engine.clearScene();
  engine.bg = "folyoso";
  engine.fade = 1;
  sound.stopMusic();
  sound.setAmbient("office");

  const bluem = engine.addActor({ id: "bluem", sheet: "bluem_felnott", fw: 28, fh: 48, x: 46, y: 158, frames: [0, 1], fps: 1.4, z: 12 });
  const footprints = [];
  let lastFoot = 46;
  let ghostGone = false;

  const drawF = (ctx, t, dt, phase) => {
    if (phase === "back") {
      // Wet sandy footprints fading slowly behind adult Bluem
      ctx.fillStyle = "rgba(218,186,130,0.45)";
      for (const fx of footprints) ctx.fillRect(Math.floor(fx), 156, 5, 2);
      // 4-year-old self walking half-step ahead inside the cool glass reflection!
      if (!ghostGone && engine.assets.bluem_ovis) {
        ctx.save();
        ctx.globalAlpha = 0.36;
        const gx = Math.floor(bluem.x + 18);
        const f = Math.floor(t * 5) % 4 + 2;
        ctx.drawImage(engine.assets.bluem_ovis, f * 22, 0, 22, 34, gx - 11, 108, 22, 34);
        ctx.restore();
      }
    }
  };
  engine.drawFns.push(drawF);
  await engine.fadeTo(0, 0.6);

  await engine.explore(bluem, {
    minX: 28, maxX: 278, speed: 56,
    spots: [
      {
        x: 274, y: 132, range: 26, cw: 30, ch: 50,
        use: async () => {
          sound.play("cardBeep");
          ghostGone = true;
          engine.flash("#fff6e8", 0.72);
          await engine.wait(0.65);
          return "__exit__";
        },
      },
    ],
    onTick: () => {
      if (Math.abs(bluem.x - lastFoot) > 14) {
        footprints.push(bluem.x - 4);
        lastFoot = bluem.x;
        if (footprints.length > 12) footprints.shift();
      }
    },
  });
  await engine.fadeTo(1, 0.55);
  engine.drawFns = engine.drawFns.filter((f) => f !== drawF);
}
