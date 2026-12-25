// Sea Garden — 3-irányú beszélgetés-ritmus mechanika
// 1. Szünetben szólalsz meg -> meghallanak ("spoke")
// 2. Belevágsz, míg más beszél -> gyerekként elnyomnak (és megy tovább); felnőttként éles kifakadás ("sharp")
// 3. Elfordulsz (← →) vagy csendben maradsz -> lenyelted ("turned_away" / "silent")
// Nincs számláló, nincs villogó jel, nincs helyes/rossz gomb: csak a beszélgetés ritmusa.

export async function runTimingBeat(engine, opts) {
  const {
    steps,               // [{ type: "speak", actor, key, hold }, { type: "pause", sec }]
    bluem,               // actor object
    interruptKey,        // text key when player cuts in
    mode = "child",      // "child" (drowned out, keeps going) | "adult" (sharp outburst, resolves immediately)
    allowTurnAway = true,
    hintKey = "hint_talk",
  } = opts;

  let outcome = null;
  let speaking = false;
  let interruptedThisLine = false;
  let origFlip = bluem ? bluem.flip : false;

  engine.setHint(hintKey);
  engine.clearPendingActions();

  const waitCheck = async (sec) => {
    let t = 0;
    while (t < sec && !outcome) {
      const dt = await engine.nextFrame();
      t += dt;
      if (allowTurnAway && (engine.input.consumeTurn())) {
        if (bluem) bluem.flip = !origFlip;
        outcome = "turned_away";
        return;
      }
      if (engine.input.consumeAction()) {
        if (speaking) {
          if (mode === "adult") {
            outcome = "sharp";
            engine.clearBubbles();
            await engine.say(bluem, interruptKey, { auto: 1.5 });
            return;
          } else if (!interruptedThisLine) {
            interruptedThisLine = true;
            engine.sayHandle(bluem, interruptKey, { auto: 0.55, stack: true });
          }
        } else {
          outcome = "spoke";
          return;
        }
      }
    }
  };

  for (const s of steps) {
    if (outcome) break;
    if (s.type === "speak") {
      speaking = true;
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
    } else if (s.type === "pause") {
      await waitCheck(s.sec);
    }
  }

  engine.setHint("");
  if (bluem && outcome !== "turned_away") bluem.flip = origFlip;
  if (!outcome) outcome = "silent";
  return outcome;
}
