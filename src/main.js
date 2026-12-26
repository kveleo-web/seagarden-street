// Sea Garden — belépési pont, címkép, beállítások, jelenetválasztó és játékmenet-folyam
import { Engine, VW, VH, drawPixelText, measureText, drawMotifStrip, saveSettings } from "./engine.js";
import { sound } from "./audio.js";
import {
  sceneLakasReggel,
  sceneUtcaReggel,
  sceneIroda,
  sceneKantin,
  sceneAtcsuszas,
  sceneFlida,
  sceneOviKint,
  sceneOvi,
  sceneKonyha,
  sceneBomidoEste,
  sceneLakasEste,
  sceneIntermezzo,
} from "./scenes.js";

import {
  sceneEstiUgyelet,
  sceneKisvaros1994,
  sceneTancstudio,
  sceneToborzo,
  sceneEnding,
} from "./chapters23.js";

const ASSET_KEYS = [
  "title_street", "lakas", "lakas_este", "utca_plaza", "utca_plaza_fg",
  "utca_flida_echo", "iroda", "iroda_fg", "kantin", "kantin_asztal", "dacia_belul", "auto_taj", "dacia_1300",
  "flida", "ovi_kint", "ovi", "konyha", "bomido_belul", "lift", "badacsony",
  "nappali_1994", "kisvaros_1994", "tancstudio", "masik_varos", "feher_szoba",
  "bluem_felnott", "bluem_ul", "bluem_ovis", "bluem_kamasz", "anyu", "or", "or_arny",
  "ovono", "ovisok", "kollegak", "terrence",
];

function loadImage(src) {
  return new Promise((res, rej) => {
    const img = new Image();
    img.onload = () => res(img);
    img.onerror = () => rej(new Error("Failed to load " + src));
    img.src = src;
  });
}

async function loadAllAssets() {
  const inline = window.__SG_ASSETS__;
  const out = {};
  await Promise.all(
    ASSET_KEYS.map(async (k) => {
      if (inline && inline[k]) {
        out[k] = await loadImage(inline[k]);
      } else {
        const sub = k.startsWith("bluem") || ["anyu", "or", "or_arny", "ovono", "ovisok", "kollegak", "terrence"].includes(k)
          ? "art/sprites/"
          : "art/scenes/";
        out[k] = await loadImage(`../${sub}${k}.png`);
      }
    })
  );
  return out;
}

function drawMenuBox(ctx, lines, sel, title, footer, motifs = null) {
  const boxW = 216;
  const lineH = lines.length > 13 ? 11 : (lines.length > 10 ? 12 : 14);
  const motifH = motifs ? 18 : 0;
  const boxH = 26 + lines.length * lineH + motifH + (footer ? 14 : 4);
  const bx = Math.floor(VW / 2 - boxW / 2);
  const by = Math.floor(VH / 2 - boxH / 2 + (lines.length > 10 ? 2 : 10));

  ctx.fillStyle = "rgba(10,16,22,0.88)";
  ctx.fillRect(bx, by, boxW, boxH);
  ctx.strokeStyle = "#6d787a";
  ctx.lineWidth = 1;
  ctx.strokeRect(bx + 0.5, by + 0.5, boxW - 1, boxH - 1);

  if (title) {
    const tw = measureText(title);
    drawPixelText(ctx, title, Math.floor(VW / 2 - tw / 2), by + 7, "#d8b264");
  }
  for (let i = 0; i < lines.length; i++) {
    const ly = by + 22 + i * lineH;
    const isSel = i === sel;
    if (isSel) {
      ctx.fillStyle = "rgba(180,196,196,0.16)";
      ctx.fillRect(bx + 6, ly - 2, boxW - 12, lineH - 2);
    }
    const label = lines[i];
    drawPixelText(ctx, (isSel ? "→ " : "  ") + label, bx + 12, ly, isSel ? "#f2ecdc" : "#b2b6b0");
  }
  if (motifs) {
    drawMotifStrip(ctx, motifs, by + 26 + lines.length * lineH + 2);
  }
  if (footer) {
    const fw = measureText(footer);
    drawPixelText(ctx, footer, Math.floor(VW / 2 - fw / 2), by + boxH - 12, "#8e9492");
  }
}

async function runMenuList(engine, titleKey, itemKeys, allowBack = true, motifs = null) {
  const prevMenu = engine.inMenu;
  engine.inMenu = true;
  let sel = 0;
  let result = null;
  const overlay = (ctx, _t, phase) => {
    if (phase !== "front") return;
    const labels = itemKeys.map((k) => (typeof k === "function" ? k() : engine.t(k)));
    drawMenuBox(ctx, labels, sel, titleKey ? engine.t(titleKey) : null, null, motifs);
  };
  engine.overlays.push(overlay);
  engine.input.clearEdges();
  while (result === null) {
    await engine.nextFrame();
    if (engine.input.consumeUp()) sel = (sel + itemKeys.length - 1) % itemKeys.length;
    if (engine.input.consumeDown()) sel = (sel + 1) % itemKeys.length;
    if (engine.input.consumeBack() && allowBack) { result = -1; break; }
    const click = engine.input.consumeClick();
    if (click) {
      const lineH = itemKeys.length > 13 ? 11 : (itemKeys.length > 10 ? 12 : 14);
      const motifH = motifs ? 18 : 0;
      const boxH = 26 + itemKeys.length * lineH + motifH + 4;
      const by = Math.floor(VH / 2 - boxH / 2 + (itemKeys.length > 10 ? 2 : 10));
      const bx = Math.floor(VW / 2 - 108);
      if (click.x >= bx && click.x <= bx + 216) {
        const idx = Math.floor((click.y - (by + 20)) / lineH);
        if (idx >= 0 && idx < itemKeys.length) { result = idx; break; }
      }
    } else if (engine.input.consumeAction()) {
      result = sel;
    }
  }
  engine.overlays = engine.overlays.filter((f) => f !== overlay);
  engine.inMenu = prevMenu;
  engine.input.clearEdges();
  return result;
}

async function runOptionsMenu(engine) {
  const prevMenu = engine.inMenu;
  engine.inMenu = true;
  let sel = 0;
  const overlay = (ctx, _t, phase) => {
    if (phase !== "front") return;
    const langVal = engine.opts.lang === "hu" ? engine.t("opt_lang_hu") : engine.t("opt_lang_en");
    const tempoVal = engine.t("opt_tempo_" + engine.opts.tempo);
    const lines = [
      `${engine.t("opt_lang")}: ${langVal}`,
      `${engine.t("opt_vol")}: ${engine.opts.vol}/10`,
      `${engine.t("opt_tempo")}: ${tempoVal}`,
      engine.t("menu_back"),
    ];
    drawMenuBox(ctx, lines, sel, engine.t("menu_options"), "← → / Enter");
  };
  engine.overlays.push(overlay);
  engine.input.clearEdges();
  while (true) {
    await engine.nextFrame();
    if (engine.input.consumeUp()) sel = (sel + 3) % 4;
    if (engine.input.consumeDown()) sel = (sel + 1) % 4;
    if (engine.input.consumeBack()) break;
    const left = engine.input.consumeLeft();
    const right = engine.input.consumeRight();
    const act = engine.input.consumeAction();
    if (sel === 0 && (left || right || act)) {
      engine.opts.lang = engine.opts.lang === "hu" ? "en" : "hu";
      saveSettings(engine.opts);
    } else if (sel === 1 && (left || right || act)) {
      const delta = left ? -1 : 1;
      engine.opts.vol = (engine.opts.vol + delta + 11) % 11;
      sound.setVolume(engine.opts.vol);
      saveSettings(engine.opts);
      sound.play("letter");
    } else if (sel === 2 && (left || right || act)) {
      const delta = left ? -1 : 1;
      engine.opts.tempo = (engine.opts.tempo + delta + 3) % 3;
      saveSettings(engine.opts);
    } else if (sel === 3 && act) {
      break;
    }
  }
  engine.overlays = engine.overlays.filter((f) => f !== overlay);
  engine.inMenu = prevMenu;
  engine.input.clearEdges();
}

async function runTitle(engine) {
  engine.clearScene();
  engine.inMenu = true;
  engine.bg = "title_street";
  engine.reflectY = 250;
  sound.setAmbient("rain");
  engine.addFx("rain", [{ x: 0, y: 0, w: VW, h: VH }], 74, ["rgba(186,210,226,0.38)", "rgba(216,230,240,0.24)"]);
  engine.addFx("splash", [{ x: 18, y: 242, w: 444, h: 22 }], 22, ["#b8d2e2", "#f2cf84"]);
  engine.fade = 0;

  let sel = 0;
  const items = ["menu_start", "menu_scenes", "menu_options"];
  const overlay = (ctx, _t, phase) => {
    if (phase !== "front") return;
    const title = engine.t("title");
    const tw = measureText(title, 3);
    const tx = Math.floor(VW / 2 - tw / 2);
    drawPixelText(ctx, title, tx + 2, 34, "rgba(8,14,20,0.75)", 3);
    drawPixelText(ctx, title, tx, 32, "#f4ebd4", 3);

    const sub = engine.t("subtitle");
    const sw = measureText(sub);
    drawPixelText(ctx, sub, Math.floor(VW / 2 - sw / 2), 62, "#bac4c4");

    const menuY = 234;
    const totalW = items.reduce((s, k) => s + measureText(engine.t(k)) + 26, -12);
    let mx = Math.floor(VW / 2 - totalW / 2);
    ctx.fillStyle = "rgba(10,16,24,0.82)";
    ctx.fillRect(mx - 10, menuY - 4, totalW + 20, 18);
    ctx.strokeStyle = "#5f7078";
    ctx.strokeRect(mx - 10 + 0.5, menuY - 4 + 0.5, totalW + 19, 17);
    for (let i = 0; i < items.length; i++) {
      const label = engine.t(items[i]);
      const lw = measureText(label);
      const isSel = i === sel;
      if (isSel) {
        ctx.fillStyle = "#dfb864";
        ctx.fillRect(mx, menuY + 9, lw, 1);
      }
      drawPixelText(ctx, label, mx, menuY + 1, isSel ? "#f8f0dc" : "#9ca6aa");
      mx += lw + 26;
    }

    const langTag = engine.opts.lang.toUpperCase();
    drawPixelText(ctx, langTag, VW - 20, 8, "#aebcc2");
  };
  engine.overlays.push(overlay);
  engine.input.clearEdges();

  while (true) {
    await engine.nextFrame();
    if (engine.input.consumeLeft() || engine.input.consumeUp()) sel = (sel + items.length - 1) % items.length;
    if (engine.input.consumeRight() || engine.input.consumeDown()) sel = (sel + 1) % items.length;
    const click = engine.input.consumeClick();
    let chosen = null;
    if (click) {
      if (click.x > VW - 32 && click.y < 24) {
        engine.opts.lang = engine.opts.lang === "hu" ? "en" : "hu";
        saveSettings(engine.opts);
        continue;
      }
      const totalW = items.reduce((s, k) => s + measureText(engine.t(k)) + 26, -12);
      let mx = Math.floor(VW / 2 - totalW / 2);
      let hit = false;
      for (let i = 0; i < items.length; i++) {
        const lw = measureText(engine.t(items[i]));
        if (click.x >= mx - 6 && click.x <= mx + lw + 6 && click.y >= 224 && click.y <= 254) {
          chosen = i;
          hit = true;
          break;
        }
        mx += lw + 26;
      }
      if (!hit) continue;
    } else if (engine.input.consumeAction()) {
      chosen = sel;
    }

    if (chosen === 0) {
      engine.overlays = engine.overlays.filter((f) => f !== overlay);
      await engine.fadeTo(1, 0.6);
      engine.inMenu = false;
      return { mode: "play", startAt: "lakas_reggel" };
    } else if (chosen === 1) {
      engine.overlays = engine.overlays.filter((f) => f !== overlay);
      const pick = await runMenuList(engine, "menu_scenes", [
        "sc_lakas", "sc_utca", "sc_iroda", "sc_kantin",
        "sc_flida", "sc_ovi_kint", "sc_ovi", "sc_konyha", "sc_bomido",
        "sc_lakas_este", "sc_intermezzo",
        "sc_ugyelet", "sc_kisvaros", "sc_tanc", "sc_toborzo",
      ]);
      if (pick >= 0) {
        await engine.fadeTo(1, 0.5);
        engine.inMenu = false;
        const ids = [
          "lakas_reggel", "utca_reggel", "iroda", "kantin",
          "flida", "ovi_kint", "ovi", "konyha", "bomido_este",
          "lakas_este", "intermezzo",
          "esti_ugyelet", "kisvaros_1994", "tancstudio", "toborzo",
        ];
        return { mode: "play", startAt: ids[pick] };
      }
      engine.overlays.push(overlay);
      engine.input.clearEdges();
    } else if (chosen === 2) {
      engine.overlays = engine.overlays.filter((f) => f !== overlay);
      await runOptionsMenu(engine);
      engine.overlays.push(overlay);
      engine.input.clearEdges();
    }
  }
}

async function runEndScreen(engine, state = null) {
  engine.clearScene();
  engine.inMenu = true;
  sound.stopAmbient();
  engine.fade = 0;
  const endKey = state && state.ending === "kilepes"
    ? "end_a_title"
    : (state && state.ending === "csend" ? "end_c_title" : "end_b_title");
  const overlay = (ctx, _t, phase) => {
    if (phase !== "front") return;
    const t1 = engine.t("title");
    drawPixelText(ctx, t1, Math.floor(VW / 2 - measureText(t1, 2) / 2), 82, "#f2e8cf", 2);
    const te = engine.t(endKey);
    drawPixelText(ctx, te, Math.floor(VW / 2 - measureText(te) / 2), 108, "#e2c478");
    const t2 = engine.t("end_line");
    drawPixelText(ctx, t2, Math.floor(VW / 2 - measureText(t2) / 2), 126, "#9aa6a8");
    // Minimal non-numeric motif strip (zero scores, zero meta text!)
    drawMotifStrip(ctx, engine.motifs, 152);
    const t4 = engine.t("hint_next");
    drawPixelText(ctx, t4, Math.floor(VW / 2 - measureText(t4) / 2), 218, "#6e7a7e");
  };
  engine.overlays.push(overlay);
  await engine.wait(0.8);
  engine.input.clearEdges();
  while (true) {
    await engine.nextFrame();
    if (engine.input.consumeAction() || engine.input.consumeClick()) break;
  }
  engine.overlays = engine.overlays.filter((f) => f !== overlay);
}

async function main() {
  const canvas = document.getElementById("game");
  const assets = await loadAllAssets();
  const engine = new Engine(canvas, assets);
  window.__SG_ENGINE__ = engine;

  let inPauseMenu = false;
  engine.onPauseRequest = async () => {
    if (inPauseMenu) return;
    inPauseMenu = true;
    engine.paused = true;
    const prev = [...engine.overlays];
    const pOverlay = (ctx, _t, phase) => {
      if (phase !== "front") return;
      ctx.fillStyle = "rgba(8,12,18,0.58)";
      ctx.fillRect(0, 0, VW, VH);
    };
    engine.overlays.push(pOverlay);
    const pick = await runMenuList(engine, "hint_pause", ["menu_resume", "menu_options", "menu_restart"], true, engine.motifs);
    engine.overlays = prev;
    if (pick === 1) {
      await runOptionsMenu(engine);
    } else if (pick === 2) {
      location.reload();
      return;
    }
    engine.paused = false;
    inPauseMenu = false;
    engine.input.clearEdges();
  };

  while (true) {
    const start = await runTitle(engine);
    const state = {
      resolution: 3,
      officeOutcome: "silent",
      spoken: 0,
      swallowed: 0,
      sharp: 0,
      ending: "partner",
      flidaWords: [],
    };
    engine.motifs.clear();
    const order = [
      "lakas_reggel", "utca_reggel", "iroda", "kantin", "atcsuszas",
      "flida", "ovi", "konyha", "bomido_este", "lakas_este", "intermezzo",
      "esti_ugyelet", "kisvaros_1994", "tancstudio", "toborzo", "ending",
    ];
    let idx = order.indexOf(start.startAt);
    if (start.startAt === "ovi_kint") {
      await sceneOviKint(engine, state);
      idx = order.indexOf("ovi");
    } else if (idx < 0) {
      idx = 0;
    }

    while (idx < order.length) {
      const id = order[idx];
      if (id === "lakas_reggel") await sceneLakasReggel(engine);
      else if (id === "utca_reggel") await sceneUtcaReggel(engine);
      else if (id === "iroda") await sceneIroda(engine, state);
      else if (id === "kantin") await sceneKantin(engine);
      else if (id === "atcsuszas") await sceneAtcsuszas(engine);
      else if (id === "flida") await sceneFlida(engine, state);
      else if (id === "ovi_kint") await sceneOviKint(engine, state);
      else if (id === "ovi") {
        const solved = await sceneOvi(engine, state);
        if (solved) state.resolution = 1;
      } else if (id === "konyha") {
        await sceneKonyha(engine, state);
      } else if (id === "bomido_este") {
        const next = await sceneBomidoEste(engine, state);
        if (next === "done") {
          idx = order.indexOf("intermezzo");
          continue;
        }
      } else if (id === "lakas_este") {
        await sceneLakasEste(engine);
      } else if (id === "intermezzo") {
        await sceneIntermezzo(engine);
      } else if (id === "esti_ugyelet") {
        await sceneEstiUgyelet(engine, state);
      } else if (id === "kisvaros_1994") {
        await sceneKisvaros1994(engine, state);
      } else if (id === "tancstudio") {
        await sceneTancstudio(engine, state);
      } else if (id === "toborzo") {
        await sceneToborzo(engine, state);
      } else if (id === "ending") {
        await sceneEnding(engine, state);
      }
      idx++;
    }
    await runEndScreen(engine, state);
  }
}

main().catch((err) => {
  console.error("Sea Garden fatal:", err);
});
