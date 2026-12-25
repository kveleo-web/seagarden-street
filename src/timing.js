// Sea Garden — kinetikus hanghullám & szünet-zseb ritmusjáték (egér + billentyűzet)
// 1. Szünet-zsebben szólalsz meg -> meghallanak ("spoke" + combo)
// 2. Belevágsz, míg más beszél -> gyerekként elnyomnak; felnőttként éles kifakadás ("sharp" + shake)
// 3. Elfordulsz (← →) vagy csendben maradsz -> lenyelted ("turned_away" / "silent")

import { VW, measureText, drawPixelText } from "./engine.js";
import { sound } from "./audio.js";

export async function runTimingBeat(engine, opts) {
  const {
    steps,               // [{ type: "speak", actor, key, hold }, { type: "pause", sec }]
    bluem,               // actor object
    interruptKey,        // text key when player cuts in
    mode = "child",      // "child" | "adult"
    allowTurnAway = true,
    hintKey = "hint_talk",
    wordTiles = null,    // optional array of 2-3 text keys shown as clickable szócetlik
    onPulse = null,      // optional (isPause, interrupted) => void for wall-shadow syncing
  } = opts;

  let outcome = null;
  let speaking = false;
  let speaker = null;
  let inPause = false;
  let pauseElapsed = 0;
  let pauseDur = 1;
  let interruptedThisLine = false;
  let shoveT = 0;
  let liftAnim = 0; // 0 = pushed down, 1 = raised crisp during pause
  let hitFlashT = 0;
  const origFlip = bluem ? bluem.flip : false;

  const computeTileRects = () => {
    if (!wordTiles || wordTiles.length === 0 || mode !== "child") return [];
    const labels = wordTiles.map((k) => engine.t(k));
    const padX = 7;
    const gap = 8;
    const widths = labels.map((l) => measureText(l) + padX * 2);
    const totalW = widths.reduce((a, b) => a + b, 0) + gap * (labels.length - 1);
    const trayW = Math.min(448, totalW + 18);
    const trayX = Math.floor(VW / 2 - trayW / 2);
    const trayY = 222;
    let cx = Math.floor(VW / 2 - totalW / 2);
    const items = [];
    for (let i = 0; i < labels.length; i++) {
      items.push({ x: cx, y: trayY + 7, w: widths[i], h: 15, label: labels[i], padX });
      cx += widths[i] + gap;
    }
    return { trayX, trayY, trayW, items };
  };

  const cueOverlay = (ctx, time, phase) => {
    if (phase !== "front" || outcome) return;
    if (shoveT > 0) shoveT = Math.max(0, shoveT - 0.016);
    if (hitFlashT > 0) hitFlashT = Math.max(0, hitFlashT - 0.016);

    if (speaking && speaker) {
      // Quiet slate undulating voice dots below speaker's head height
      const sx = Math.floor(speaker.x - 4);
      const sy = Math.floor(speaker.y - speaker.headH - 2);
      ctx.fillStyle = "rgba(130,144,154,0.78)";
      for (let i = 0; i < 3; i++) {
        const dy = Math.round(Math.sin(time * 8.5 + i * 1.4) * 1.1);
        ctx.fillRect(sx + i * 4, sy + dy, 2, 1);
      }
    } else if (inPause && bluem) {
      // Soft pulsing warm ivory breath dot beside Bluem's shoulder during pause pocket
      const side = bluem.flip ? -14 : 11;
      const bx = Math.floor(bluem.x + side);
      const by = Math.floor(bluem.y - (bluem.fh <= 46 ? 26 : 38) - (bluem.zOff || 0));
      const pulse = 0.55 + 0.45 * Math.sin(time * 5.8);
      ctx.save();
      ctx.globalAlpha = pulse;
      ctx.fillStyle = "#262c34";
      ctx.fillRect(bx - 1, by - 1, 5, 5);
      ctx.fillStyle = "#f8eac2";
      ctx.fillRect(bx, by, 3, 3);
      ctx.restore();
    }

    // Dedicated bottom kinetic waveform & breath-pocket bar (x: 96..384, y: 218..248)
    const barX = 96;
    const barW = 288;
    const barY = 218;
    const barH = wordTiles && wordTiles.length > 0 && mode === "child" ? 31 : 24;

    if (!wordTiles || wordTiles.length === 0 || mode !== "child") {
      ctx.save();
      ctx.fillStyle = "rgba(10,14,20,0.78)";
      ctx.fillRect(barX, barY, barW, barH);
      const borderCol = inPause
        ? `rgba(242,204,108,${(0.75 + 0.25 * Math.sin(time * 7)).toFixed(2)})`
        : (shoveT > 0 ? "rgba(226,96,96,0.92)" : "rgba(104,120,132,0.52)");
      ctx.strokeStyle = borderCol;
      ctx.strokeRect(barX + 0.5, barY + 0.5, barW - 1, barH - 1);

      if (inPause) {
        // Glowing warm-ivory pause pocket + center sweet-spot zone + moving golden cursor
        const prog = Math.min(1, pauseElapsed / Math.max(0.05, pauseDur));
        const rem = Math.max(0, 1 - prog);
        const zoneW = 58;
        const zoneX = Math.floor(barX + barW / 2 - zoneW / 2);
        const cursorX = Math.floor(barX + 6 + (barW - 16) * (0.5 + 0.48 * Math.sin(time * 5.2)));
        const inSweet = cursorX >= zoneX && cursorX <= zoneX + zoneW;
        ctx.fillStyle = "rgba(242,204,108,0.18)";
        ctx.fillRect(barX + 2, barY + 2, Math.floor((barW - 4) * rem), barH - 4);
        ctx.fillStyle = inSweet ? "rgba(255,232,148,0.34)" : "rgba(242,204,108,0.22)";
        ctx.fillRect(zoneX, barY + 2, zoneW, barH - 4);
        ctx.fillStyle = "#f6dc8a";
        ctx.fillRect(barX + 2, barY + barH - 3, Math.floor((barW - 4) * rem), 2);
        // Moving golden sweet-spot cursor bar
        ctx.fillStyle = inSweet ? "#fffdf0" : "#f6cc5e";
        ctx.fillRect(cursorX, barY + 1, 4, barH - 2);
        const prompt = "[ Space ]";
        const pw = measureText(prompt);
        const pulse = 0.78 + 0.22 * Math.sin(time * 8.0);
        ctx.globalAlpha = pulse;
        drawPixelText(ctx, prompt, Math.floor(VW / 2 - pw / 2), barY + 8, "#fff2c6");
      } else {
        // Kinetic animated voice bars + red-slate interference ticks during speech
        const bars = 32;
        const step = (barW - 16) / bars;
        const midY = barY + Math.floor(barH / 2);
        for (let i = 0; i < bars; i++) {
          const amp = speaking
            ? Math.max(2, Math.round(3 + 6 * Math.abs(Math.sin(time * 11 + i * 0.65) * Math.cos(time * 5.2 - i * 0.25))))
            : 1;
          const isTick = speaking && ((i + Math.floor(time * 9)) % 7 === 0);
          ctx.fillStyle = shoveT > 0 ? "#e06c6c" : (isTick ? "#9e5e64" : (speaking ? "#8ca2b4" : "#4a5866"));
          ctx.fillRect(Math.floor(barX + 8 + i * step), midY - Math.floor(amp / 2), 4, amp);
        }
        // Subtle red-slate interference tick marks along top/bottom rail while speaking
        if (speaking) {
          ctx.fillStyle = shoveT > 0 ? "rgba(232,102,102,0.85)" : "rgba(176,102,110,0.48)";
          for (let i = 0; i < 6; i++) {
            const tx = Math.floor(barX + 18 + ((time * 42 + i * 44) % (barW - 36)));
            ctx.fillRect(tx, barY + 1, 2, 3);
            ctx.fillRect(barX + barW - (tx - barX) - 2, barY + barH - 4, 2, 3);
          }
        }
      }
      ctx.restore();
      return;
    }

    // Child word-tiles (szócetlik) tray with integrated sweep progress & moving golden cursor during pause
    const targetLift = inPause ? 1 : 0;
    liftAnim += (targetLift - liftAnim) * 0.24;
    const layout = computeTileRects();
    const { trayX, trayY, trayW, items } = layout;

    ctx.save();
    ctx.fillStyle = "rgba(10,14,20,0.74)";
    ctx.fillRect(trayX, trayY, trayW, 29);
    ctx.strokeStyle = inPause ? "rgba(242,204,108,0.78)" : (shoveT > 0 ? "rgba(226,96,96,0.88)" : "rgba(104,116,126,0.36)");
    ctx.strokeRect(trayX + 0.5, trayY + 0.5, trayW - 1, 28);

    if (inPause) {
      const rem = Math.max(0, 1 - pauseElapsed / Math.max(0.05, pauseDur));
      ctx.fillStyle = "rgba(242,204,108,0.52)";
      ctx.fillRect(trayX + 2, trayY + 26, Math.floor((trayW - 4) * rem), 2);
      const curX = Math.floor(trayX + 4 + (trayW - 12) * (0.5 + 0.48 * Math.sin(time * 5.0)));
      ctx.fillStyle = "#fff8dc";
      ctx.fillRect(curX, trayY + 24, 5, 4);
    } else if (speaking) {
      ctx.fillStyle = shoveT > 0 ? "rgba(232,102,102,0.78)" : "rgba(168,98,106,0.42)";
      for (let i = 0; i < 5; i++) {
        const tx = Math.floor(trayX + 12 + ((time * 36 + i * 52) % Math.max(24, trayW - 24)));
        ctx.fillRect(tx, trayY + 26, 4, 2);
      }
    }

    const alpha = 0.44 + liftAnim * 0.56;
    const baseOffY = Math.round(5 - liftAnim * 7);
    const shoveAmp = shoveT > 0 ? Math.sin(time * 58) * 3.0 * (shoveT / 0.45) : 0;
    const speakJit = speaking ? Math.sin(time * 16) * 0.9 : 0;

    ctx.globalAlpha = alpha;
    for (let i = 0; i < items.length; i++) {
      const it = items[i];
      const jx = Math.round(it.x + shoveAmp + speakJit * (i % 2 === 0 ? 1 : -1));
      const jy = it.y + baseOffY + (shoveT > 0 && i % 2 === 1 ? 2 : 0);

      ctx.fillStyle = "rgba(8,10,14,0.48)";
      ctx.fillRect(jx + 1, jy + 2, it.w, it.h);

      const hover = inPause && engine.input.hoverX >= jx && engine.input.hoverX <= jx + it.w && engine.input.hoverY >= jy && engine.input.hoverY <= jy + it.h;
      const pulseGlow = inPause ? (0.55 + 0.45 * Math.sin(time * 5.2 + i * 0.6)) : 0;
      ctx.fillStyle = inPause ? (hover ? "#fff8e6" : "#f6eed8") : "#dcd3be";
      ctx.fillRect(jx, jy, it.w, it.h);
      ctx.strokeStyle = inPause
        ? `rgba(242,204,108,${(hover ? 1 : (0.7 + 0.3 * pulseGlow)).toFixed(2)})`
        : "#4a423a";
      ctx.strokeRect(jx + 0.5, jy + 0.5, it.w - 1, it.h - 1);

      drawPixelText(ctx, it.label, jx + it.padX, jy + 4, inPause ? "#221c1a" : "#4a423c");
    }
    ctx.restore();
  };
  engine.overlays.push(cueOverlay);

  engine.setHint(hintKey);
  engine.clearPendingActions();

  const hitAnyTile = (pt) => {
    if (!pt || !wordTiles || wordTiles.length === 0 || mode !== "child") return false;
    const layout = computeTileRects();
    return pt.y >= layout.trayY - 4 && pt.y <= layout.trayY + 33 && pt.x >= layout.trayX && pt.x <= layout.trayX + layout.trayW;
  };

  const waitCheck = async (sec) => {
    inPause = true;
    pauseElapsed = 0;
    pauseDur = sec;
    if (onPulse) onPulse(true, false);
    while (pauseElapsed < sec && !outcome) {
      const dt = await engine.nextFrame();
      pauseElapsed += dt;
      if (allowTurnAway && engine.input.consumeTurn()) {
        if (bluem) bluem.flip = !origFlip;
        outcome = "turned_away";
        break;
      }
      const clk = engine.input.consumeClick();
      const acted = engine.input.consumeAction();
      if (acted || (clk && (hitAnyTile(clk) || clk.y >= 210 || !wordTiles))) {
        sound.play("combo");
        engine.hitstop(0.05);
        engine.shake(1.8, 0.09);
        engine.flash("#fff4d0", 0.18, 0.14);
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
      if (onPulse) onPulse(false, false);
      const p = engine.sayHandle(s.actor, s.key, { auto: s.hold ?? 0.6, skippable: false });
      while (!p.done && !outcome) {
        await engine.nextFrame();
        if (allowTurnAway && engine.input.consumeTurn()) {
          if (bluem) bluem.flip = !origFlip;
          p.cancel();
          outcome = "turned_away";
          break;
        }
        const clk = engine.input.consumeClick();
        const acted = engine.input.consumeAction();
        if (acted || clk) {
          engine.shake(3, 0.14);
          sound.play("miss");
          if (onPulse) onPulse(false, true);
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
