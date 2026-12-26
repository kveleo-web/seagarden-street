// Sea Garden v10 — Main entry point (title screen, 14-scene picker, pause menu, HU/EN, sound)
import { VW, VH, Engine, drawText, measureText, drawSlip } from "./engine.js";
import { sound } from "./audio.js";
import { sceneKantin, sceneAutoHatul, sceneFlida, sceneOviEsKonyha, sceneBomido } from "./ch1.js";
import { sceneLiftEsHalasbode, sceneHomokvar, sceneFolyoso } from "./intermezzo.js";
import { sceneNyaralo, scenePuszta, sceneNemetHivas } from "./ch2.js";
import { sceneLevel, sceneTancora, sceneFiusHaz, sceneTaborEsSzolo, sceneHollandGep } from "./ch3.js";

const SCENE_DEFS = [
  { id: "kantin", key: "sc_kantin", fn: sceneKantin },
  { id: "auto", key: "sc_auto", fn: sceneAutoHatul },
  { id: "flida", key: "sc_flida", fn: sceneFlida },
  { id: "ovi", key: "sc_ovi", fn: sceneOviEsKonyha },
  { id: "bomido", key: "sc_bomido", fn: sceneBomido },
  { id: "bode", key: "sc_bode", fn: sceneLiftEsHalasbode },
  { id: "homokvar", key: "sc_bode", fn: sceneHomokvar, hidden: true },
  { id: "folyoso", key: "sc_bode", fn: sceneFolyoso, hidden: true },
  { id: "nyaralo", key: "sc_nyaralo", fn: sceneNyaralo },
  { id: "puszta", key: "sc_puszta", fn: scenePuszta },
  { id: "nemet", key: "sc_nemet", fn: sceneNemetHivas },
  { id: "level", key: "sc_level", fn: sceneLevel },
  { id: "tanc", key: "sc_tanc", fn: sceneTancora },
  { id: "fius", key: "sc_fius", fn: sceneFiusHaz },
  { id: "tabor", key: "sc_tabor", fn: sceneTaborEsSzolo },
  { id: "gep", key: "sc_gep", fn: sceneHollandGep },
];

const PICKER_SCENES = SCENE_DEFS.filter((s) => !s.hidden);

const SCENE_NAMES = [
  "title", "kantin", "kantin_table_fg", "auto_hatul", "auto_oldal_fg", "flida", "ovi_kint", "ovi", "konyha",
  "bomido", "bomido_counter_fg", "lift", "halasbode", "homokvar", "folyoso", "nyaralo",
  "puszta", "iroda", "iroda_elol", "ablak_tenger", "ora_terem", "ora_ajto_fg", "fius_szoba",
  "tabor_terem", "holland_gep", "este_otthon",
];
const SPRITE_NAMES = [
  "bluem_felnott", "bluem_ovis", "bluem_kamasz", "anyu", "or", "ovono",
  "ovisok", "elado", "terrence", "strand", "nyaralo_csalad", "poni",
];

function loadImage(src) {
  return new Promise((resolve) => {
    const img = new Image();
    img.onload = () => resolve(img);
    img.onerror = () => resolve(null);
    img.src = src;
  });
}

async function loadAssets() {
  const out = {};
  const bundled = window.__SG_ASSETS__ || null;
  const tasks = [];
  for (const k of SCENE_NAMES) {
    const url = bundled ? bundled[k] : `../art/scenes/${k}.png`;
    tasks.push(loadImage(url).then((im) => { out[k] = im; }));
  }
  for (const k of SPRITE_NAMES) {
    const url = bundled ? bundled[k] : `../art/sprites/${k}.png`;
    tasks.push(loadImage(url).then((im) => { out[k] = im; }));
  }
  await Promise.all(tasks);
  return out;
}

async function runTitle(engine) {
  engine.clearScene();
  engine.inMenu = true;
  engine.bg = "title";
  engine.fade = 0;
  sound.stopMusic();
  sound.setAmbient("rain");
  engine.addParticles("rain", { x: 0, y: 0, w: VW, h: VH }, 34, ["#8da4c2", "#6c84a2"]);

  let mode = "main"; // main | picker
  let sel = 0;
  let pickSel = 0;

  const drawMenu = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    if (mode === "main") {
      // Quiet breathing title & menu anchored cleanly in the dark twilight sky above BOMIDO
      const title = engine.t("title");
      drawText(ctx, title, Math.floor(VW / 2 - measureText(title, 2) / 2), 14, "#f4e6c8", 2, "#121022");
      const items = [
        engine.t("menu_start"),
        engine.t("menu_scenes"),
        `${engine.t("menu_lang")}: ${engine.opts.lang.toUpperCase()}`,
        `${engine.t("menu_sound")}: ${engine.t(engine.opts.muted ? "menu_off" : "menu_on")}`,
      ];
      ctx.fillStyle = "rgba(18,16,34,0.68)";
      ctx.fillRect(Math.floor(VW / 2 - 48), 33, 96, 54);
      items.forEach((lbl, i) => {
        const w = measureText(lbl) + 12;
        const bx = Math.floor(VW / 2 - w / 2);
        const by = 37 + i * 12;
        if (i === sel) {
          ctx.fillStyle = "rgba(232,162,74,0.34)";
          ctx.fillRect(bx, by - 1, w, 9);
        }
        drawText(ctx, lbl, bx + 6, by + 1, i === sel ? "#ffe0a4" : "#ece4d4", 1, "#100e1c");
      });
    } else {
      ctx.fillStyle = "rgba(16,14,28,0.88)";
      ctx.fillRect(0, 0, VW, VH);
      drawText(ctx, engine.t("menu_scenes"), 20, 12, "#f4e0b4");
      PICKER_SCENES.forEach((sc, i) => {
        const col = i < 7 ? 0 : 1;
        const row = i % 7;
        const bx = 18 + col * 146;
        const by = 30 + row * 17;
        if (i === pickSel) {
          ctx.fillStyle = "#d68a3e";
          ctx.fillRect(bx - 3, by - 2, 138, 12);
        }
        drawText(ctx, engine.t(sc.key), bx, by + 1, i === pickSel ? "#fff8e8" : "#d8d0c0");
      });
      drawSlip(ctx, 250, 156, engine.t("menu_back"), false, 0.96);
    }
  };

  engine.drawFns.push(drawMenu);
  engine.input.clear();

  let chosenIdx = -1;
  while (chosenIdx < 0) {
    await engine.nextFrame();
    if (window.__SG_CANCEL_TITLE__) {
      engine.drawFns = engine.drawFns.filter((f) => f !== drawMenu);
      engine.inMenu = false;
      return -2;
    }
    const click = engine.input.consumeClick();
    if (mode === "main") {
      if (engine.input.consumeUp()) sel = (sel + 3) % 4;
      if (engine.input.consumeDown()) sel = (sel + 1) % 4;
      let fire = -1;
      if (click) {
        const row = Math.floor((click.y - 36) / 12);
        if (row >= 0 && row < 4 && click.x >= 96 && click.x <= 224) { sel = row; fire = row; }
      } else if (engine.input.consumeAction()) fire = sel;

      if (fire === 0) { sound.play("click"); chosenIdx = 0; }
      else if (fire === 1) { sound.play("click"); mode = "picker"; }
      else if (fire === 2) { engine.opts.lang = engine.opts.lang === "hu" ? "en" : "hu"; engine.saveOpts(); sound.play("click"); }
      else if (fire === 3) { engine.opts.muted = !engine.opts.muted; engine.saveOpts(); sound.play("click"); }
    } else {
      if (engine.input.consumeUp()) pickSel = (pickSel + PICKER_SCENES.length - 1) % PICKER_SCENES.length;
      if (engine.input.consumeDown()) pickSel = (pickSel + 1) % PICKER_SCENES.length;
      if (engine.input.consumeLeft() || engine.input.consumeRight()) pickSel = (pickSel + 7) % PICKER_SCENES.length;
      if (engine.input.consumeBack()) { mode = "main"; sound.play("click"); continue; }
      if (click) {
        if (click.y >= 152 && click.x >= 244) { mode = "main"; sound.play("click"); continue; }
        const col = click.x >= 164 ? 1 : 0;
        const row = Math.floor((click.y - 28) / 17);
        const idx = col * 7 + row;
        if (idx >= 0 && idx < PICKER_SCENES.length && click.y >= 28 && click.y <= 150) {
          pickSel = idx;
          chosenIdx = SCENE_DEFS.findIndex((s) => s.id === PICKER_SCENES[idx].id);
          sound.play("click");
        }
      } else if (engine.input.consumeAction()) {
        chosenIdx = SCENE_DEFS.findIndex((s) => s.id === PICKER_SCENES[pickSel].id);
        sound.play("click");
      }
    }
  }
  engine.drawFns = engine.drawFns.filter((f) => f !== drawMenu);
  engine.inMenu = false;
  return chosenIdx;
}

async function runPause(engine) {
  engine.paused = true;
  let sel = 0;
  let done = false;
  let restart = false;
  const ov = (ctx, t, dt, phase) => {
    if (phase !== "front") return;
    ctx.fillStyle = "rgba(16,14,28,0.78)";
    ctx.fillRect(92, 46, 136, 86);
    const items = [
      engine.t("menu_resume"),
      `${engine.t("menu_lang")}: ${engine.opts.lang.toUpperCase()}`,
      `${engine.t("menu_sound")}: ${engine.t(engine.opts.muted ? "menu_off" : "menu_on")}`,
      engine.t("menu_restart"),
    ];
    items.forEach((lbl, i) => {
      drawText(ctx, lbl, 108, 58 + i * 16, i === sel ? "#ffe0a4" : "#dad2c2");
    });
  };
  engine.drawFns.push(ov);
  engine.input.clear();
  while (!done) {
    await engine.nextFrame();
    if (engine.input.consumeBack()) done = true;
    if (engine.input.consumeUp()) sel = (sel + 3) % 4;
    if (engine.input.consumeDown()) sel = (sel + 1) % 4;
    const c = engine.input.consumeClick();
    let fire = -1;
    if (c) {
      const idx = Math.floor((c.y - 54) / 16);
      if (idx >= 0 && idx < 4 && c.x >= 92 && c.x <= 228) fire = idx;
    } else if (engine.input.consumeAction()) fire = sel;
    if (fire === 0) done = true;
    else if (fire === 1) { engine.opts.lang = engine.opts.lang === "hu" ? "en" : "hu"; engine.saveOpts(); }
    else if (fire === 2) { engine.opts.muted = !engine.opts.muted; engine.saveOpts(); }
    else if (fire === 3) { restart = true; done = true; }
  }
  engine.drawFns = engine.drawFns.filter((f) => f !== ov);
  engine.paused = false;
  if (restart) location.reload();
}

async function boot() {
  const canvas = document.getElementById("game");
  const assets = await loadAssets();
  const engine = new Engine(canvas, assets);
  engine.onPause = () => runPause(engine);
  window.__SG_ENGINE__ = engine;

  // Expose scene jump helper for QA (stops title menu loop cleanly)
  window.__SG_JUMP__ = async (id) => {
    const idx = SCENE_DEFS.findIndex((s) => s.id === id);
    if (idx < 0) return;
    window.__SG_CANCEL_TITLE__ = true;
    await engine.wait(0.06);
    engine.clearBubbles();
    engine.inMenu = false;
    await SCENE_DEFS[idx].fn(engine);
  };

  while (true) {
    window.__SG_CANCEL_TITLE__ = false;
    const startIdx = await runTitle(engine);
    if (startIdx < 0) {
      // Jumped externally; stop auto-advancing loop
      return;
    }
    engine.state = engine.newState();
    for (let i = startIdx; i < SCENE_DEFS.length; i++) {
      await SCENE_DEFS[i].fn(engine);
    }
  }
}

boot();
