// Sea Garden — 3-irányú beszélgetés-ritmus mechanika + diszkrét légzés-ritmus jel
// 1. Szünetben szólalsz meg -> meghallanak ("spoke")
// 2. Belevágsz, míg más beszél -> gyerekként elnyomnak; felnőttként éles kifakadás ("sharp")
// 3. Elfordulsz (← →) vagy csendben maradsz -> lenyelted ("turned_away" / "silent")

import { VW, measureText, drawPixelText } from "./engine.js";

export async function runTimingBeat(engine, opts) {
  const {
    steps,               // [{ type: "speak", actor, key, hold }, { type: "pause", sec }]
    bluem,               // actor object
    interruptKey,        // text key when player cuts in
    mode = "child",      // "child" | "adult"
    allowTurnAway = true,
    hintKey = "hint_talk",
    wordTiles = null,    // optional array of 2-3 text keys shown as szócetlik in bottom tray
  } = opts;

  let outcome = null;
  let speaking = false;
  let speaker = null;
  let inPause = false;
  let interruptedThisLine = false;
  let shoveT = 0;
  let liftAnim = 0; // 0 = pushed down, 1 = raised crisp during pause
  const origFlip = bluem ? bluem.flip : false;

  // Ultra-subtle diegetic breath-rhythm cue + optional Ovi/Konyha word-tiles tray (y: 224..248)
  const cueOverlay = (ctx, time, phase) => {
    if (phase !== "front" || outcome) return;
    if (speaking && speaker) {
      // Three quiet muted-slate undulating pixels beneath the speaker's head height
      const sx = Math.floor(speaker.x - 4);
      const sy = Math.floor(speaker.y - speaker.headH - 2);
      ctx.fillStyle = "rgba(130,144,154,0.72)";
      for (let i = 0; i < 3; i++) {
        const dy = Math.round(Math.sin(time * 7.5 + i * 1.4) * 0.9);
        ctx.fillRect(sx + i * 4, sy + dy, 2, 1);
      }
    } else if (inPause && bluem) {
      // Soft pulsing 3x3 warm ivory breath dot beside Bluem's shoulder during natural pause
      const side = bluem.flip ? -14 : 11;
      const bx = Math.floor(bluem.x + side);
      const by = Math.floor(bluem.y - (bluem.fh <= 46 ? 26 : 38));
      const pulse = 0.45 + 0.5 * Math.sin(time * 4.8);
      ctx.save();
      ctx.globalAlpha = pulse;
      ctx.fillStyle = "#262c34";
      ctx.fillRect(bx - 1, by - 1, 5, 5);
      ctx.fillStyle = "#f4e6be";
      ctx.fillRect(bx, by, 3, 3);
      ctx.restore();
    }

    // Dedicated bottom visual word-tiles tray (y: 224..248, strictly clear of sprites & bubbles!)
    if (wordTiles && wordTiles.length > 0 && mode === "child") {
      const targetLift = inPause ? 1 : 0;
      liftAnim += (targetLift - liftAnim) * 0.22;
      if (shoveT > 0) shoveT = Math.max(0, shoveT - 0.016);

      const labels = wordTiles.map((k) => engine.t(k));
      const padX = 7;
      const gap = 8;
      const widths = labels.map((l) => measureText(l) + padX * 2);
      const totalW = widths.reduce((a, b) => a + b, 0) + gap * (labels.length - 1);
      const trayW = Math.min(448, totalW + 18);
      const trayX = Math.floor(VW / 2 - trayW / 2);
      const trayY = 222;

      ctx.save();
      ctx.fillStyle = "rgba(10,14,20,0.64)";
      ctx.fillRect(trayX, trayY, trayW, 29);
      ctx.strokeStyle = inPause ? "rgba(232,190,102,0.52)" : "rgba(104,116,126,0.34)";
      ctx.strokeRect(trayX + 0.5, trayY + 0.5, trayW - 1, 28);

      let cx = Math.floor(VW / 2 - totalW / 2);
      const alpha = 0.42 + liftAnim * 0.58;
      const baseOffY = Math.round(5 - liftAnim * 7); // +5px sunk while others speak -> -2px lifted on pause
      const shoveAmp = shoveT > 0 ? Math.sin(time * 58) * 3.0 * (shoveT / 0.45) : 0;
      const speakJit = speaking ? Math.sin(time * 16) * 0.9 : 0;

      ctx.globalAlpha = alpha;
      for (let i = 0; i < labels.length; i++) {
        const w = widths[i];
        const h = 15;
        const jx = Math.round(cx + shoveAmp + speakJit * (i % 2 === 0 ? 1 : -1));
        const jy = trayY + 7 + baseOffY + (shoveT > 0 && i % 2 === 1 ? 2 : 0);

        // Pixel drop shadow
        ctx.fillStyle = "rgba(8,10,14,0.48)";
        ctx.fillRect(jx + 1, jy + 2, w, h);

        // Cream paper slip
        const pulseGlow = inPause ? (0.55 + 0.45 * Math.sin(time * 5.2 + i * 0.6)) : 0;
        ctx.fillStyle = inPause ? "#f6eed8" : "#dcd3be";
        ctx.fillRect(jx, jy, w, h);
        ctx.strokeStyle = inPause
          ? `rgba(232,190,102,${(0.7 + 0.3 * pulseGlow).toFixed(2)})`
          : "#4a423a";
        ctx.strokeRect(jx + 0.5, jy + 0.5, w - 1, h - 1);

        drawPixelText(ctx, labels[i], jx + padX, jy + 4, inPause ? "#221c1a" : "#4a423c");
        cx += w + gap;
      }
      ctx.restore();
    }
  };
  engine.overlays.push(cueOverlay);

  engine.setHint(hintKey);
  engine.clearPendingActions();

  const waitCheck = async (sec) => {
    inPause = true;
    let t = 0;
    while (t < sec && !outcome) {
      const dt = await engine.nextFrame();
      t += dt;
      if (allowTurnAway && engine.input.consumeTurn()) {
        if (bluem) bluem.flip = !origFlip;
        outcome = "turned_away";
        break;
      }
      if (engine.input.consumeAction()) {
        outcome = "spoke";
        break;
      }
    }
    inPause = false;
  };

  for (const s of steps) {
    if (outcome) break;
    if (s.type === "speak") {
      speaking = true;
      speaker = s.actor;
      interruptedThisLine = false;
      const p = engine.sayHandle(s.actor, s.key, { auto: s.hold ?? 0.6, skippable: false });
      while (!p.done && !outcome) {
        await engine.nextFrame();
        if (allowTurnAway && engine.input.consumeTurn()) {
          if (bluem) bluem.flip = !origFlip;
          p.cancel();
          outcome = "turned_away";
          break;
        }
        if (engine.input.consumeAction()) {
          if (mode === "adult") {
            p.cancel();
            engine.clearBubbles();
            await engine.say(bluem, interruptKey, { auto: 1.5 });
            outcome = "sharp";
            break;
          } else if (!interruptedThisLine) {
            interruptedThisLine = true;
            shoveT = 0.45;
            engine.sayHandle(bluem, interruptKey, { auto: 0.55, stack: true });
          }
        }
      }
      speaking = false;
      speaker = null;
    } else if (s.type === "pause") {
      await waitCheck(s.sec);
    }
  }

  engine.overlays = engine.overlays.filter((f) => f !== cueOverlay);
  engine.setHint("");
  if (bluem && outcome !== "turned_away") bluem.flip = origFlip;
  if (!outcome) outcome = "silent";
  return outcome;
}
