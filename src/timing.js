// Sea Garden — 3-irányú beszélgetés-ritmus mechanika + diszkrét légzés-ritmus jel
// 1. Szünetben szólalsz meg -> meghallanak ("spoke")
// 2. Belevágsz, míg más beszél -> gyerekként elnyomnak; felnőttként éles kifakadás ("sharp")
// 3. Elfordulsz (← →) vagy csendben maradsz -> lenyelted ("turned_away" / "silent")

export async function runTimingBeat(engine, opts) {
  const {
    steps,               // [{ type: "speak", actor, key, hold }, { type: "pause", sec }]
    bluem,               // actor object
    interruptKey,        // text key when player cuts in
    mode = "child",      // "child" | "adult"
    allowTurnAway = true,
    hintKey = "hint_talk",
  } = opts;

  let outcome = null;
  let speaking = false;
  let speaker = null;
  let inPause = false;
  let interruptedThisLine = false;
  const origFlip = bluem ? bluem.flip : false;

  // Ultra-subtle diegetic breath-rhythm cue (zero countdown bar, zero red flash!)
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
