// Sea Garden — 2. és 3. fejezet interaktív minijátékok (480x270)
// Minden nem-exportált segédfüggvény/konstans mg_ előtagot kap a single-file IIFE miatt.
import { VW, VH, drawPixelText, measureText, wrapText } from "./engine.js";
import { runFullscreen } from "./fullscreen.js";
import { sound } from "./audio.js";

function mg_drawBtn(ctx, x, y, w, h, label, hover, active = false, accent = "#dfb864") {
  ctx.fillStyle = active ? "#384850" : (hover ? "#293640" : "#1a222a");
  ctx.fillRect(x, y, w, h);
  ctx.strokeStyle = active || hover ? accent : "#566876";
  ctx.strokeRect(x + 0.5, y + 0.5, w - 1, h - 1);
  const tw = measureText(label);
  drawPixelText(ctx, label, x + Math.floor(w / 2 - tw / 2), y + Math.floor(h / 2 - 4), active || hover ? "#f8f0dc" : "#cad4d8");
}

function mg_sparks(ctx, list, dt) {
  for (let i = list.length - 1; i >= 0; i--) {
    const m = list[i];
    m.x += m.vx * dt;
    m.y += m.vy * dt;
    if (m.grav) m.vy += m.grav * dt;
    m.life -= dt;
    if (m.life <= 0) {
      list.splice(i, 1);
      continue;
    }
    ctx.save();
    ctx.globalAlpha = Math.max(0, Math.min(1, m.life / m.maxLife));
    ctx.fillStyle = m.col;
    ctx.fillRect(Math.floor(m.x), Math.floor(m.y), m.sz || 2, m.sz || 2);
    ctx.restore();
  }
}

// =========================================================================
// 1. Esti ügyelet — 3-hullámos P1 tűzoltás (18s) + hűlő vacsora + [ Laptop lecsukása ]
// =========================================================================
const MG_TRIAGE_WAVES = [
  { lbl: "u2_w1_lbl", err: "ERR: auth-pool exhausted · EU-W3", rows: ["u2_w1_1", "u2_w1_2", "u2_w1_3", "u2_w1_4"], ans: 1 },
  { lbl: "u2_w2_lbl", err: "ERR: NaN date_parse() · SLA", rows: ["u2_row_1", "u2_row_2", "u2_row_3", "u2_row_4"], ans: 1 },
  { lbl: "u2_w3_lbl", err: "WARN: rollout canary v4.12", rows: ["u2_w3_1", "u2_w3_2", "u2_w3_3", "u2_w3_4"], ans: 2 },
];
const MG_TRACE_LINES = [
  "at parseDate (auth/tok.js:114:9)",
  "at validateSession (edge.js:88:3)",
  "WARN pool timeout > 5000ms eu-w3",
  "ERR 502 upstream reset by peer",
  "retry #4 backoff=250ms fail",
  "at handler (api/login.js:42:17)",
];

export async function openIncidentTriageScreen(engine) {
  const res = await runFullscreen(engine, {
    title: engine.t("u2_hdr"),
    hintKey: "hint_triage",
    allowBack: false,
    init: () => ({
      timeLeft: 18.0,
      wave: 0,
      wrongRow: -1,
      wrongT: 0,
      waveFlashT: 0,
      resolved: false,
      resT: 0,
      choice: "timeout",
      alertTick: 0.4,
      sparks: [],
      dt: 0.016,
    }),
    onEnter: (_st, api) => {
      sound.play("alert");
      api.say("", "INC-4082 · P1 · 23:14 · " + engine.t("u2_w1_lbl"), { isKey: false, draft: false, col: "#f0b8a8" });
    },
    update: (dt, st, api, click) => {
      st.dt = dt;
      if (st.wrongT > 0) {
        st.wrongT = Math.max(0, st.wrongT - dt);
        if (st.wrongT === 0) st.wrongRow = -1;
      }
      if (st.waveFlashT > 0) st.waveFlashT = Math.max(0, st.waveFlashT - dt);

      if (st.resolved) {
        st.resT += dt;
        if (st.resT >= 0.85) {
          api.close({ choice: st.choice, patched: st.choice === "patched" });
        }
        return;
      }

      st.timeLeft = Math.max(0, st.timeLeft - dt);
      st.alertTick -= dt;
      if (st.alertTick <= 0 && st.timeLeft < 7.0 && st.timeLeft > 0) {
        st.alertTick = 0.9;
        sound.play("alert");
      }
      if (st.timeLeft <= 0) {
        st.resolved = true;
        st.choice = "timeout";
        sound.play("miss");
        api.say("", engine.t("u2_missed"), { isKey: false, draft: false, col: "#d8a498" });
        return;
      }

      const pickRow = (idx) => {
        const w = MG_TRIAGE_WAVES[st.wave];
        if (idx === w.ans) {
          const ry = 72 + idx * 31 + 12;
          for (let i = 0; i < 16; i++) {
            st.sparks.push({
              x: 200 + Math.random() * 220,
              y: ry,
              vx: (Math.random() - 0.5) * 52,
              vy: -26 - Math.random() * 26,
              life: 0.65,
              maxLife: 0.65,
              col: i % 2 === 0 ? "#8cf6bc" : "#fff4d0",
              sz: 2,
            });
          }
          if (st.wave < 2) {
            st.wave++;
            st.wrongRow = -1;
            st.waveFlashT = 0.35;
            st.timeLeft = Math.min(18.0, st.timeLeft + 1.6);
            sound.play("combo");
            engine.hitstop(0.05);
            engine.shake(1.6, 0.08);
            engine.flash("#6ce2a4", 0.20, 0.14);
            const nw = MG_TRIAGE_WAVES[st.wave];
            api.say("", "INC-4082 · " + engine.t(nw.lbl), { isKey: false, draft: false, col: "#a8f4c8" });
          } else {
            st.resolved = true;
            st.choice = "patched";
            engine.motifs.add("hotfix");
            sound.play("combo");
            engine.hitstop(0.06);
            engine.shake(2.0, 0.12);
            engine.flash("#6ce2a4", 0.26, 0.20);
            api.say("", engine.t("u2_saved"), { isKey: false, draft: false, col: "#92f2bc" });
          }
        } else {
          st.wrongRow = idx;
          st.wrongT = 0.42;
          st.timeLeft = Math.max(0.5, st.timeLeft - 1.6);
          sound.play("miss");
          engine.shake(2.6, 0.14);
        }
      };

      const codes = engine.input.consumeKeyCodes();
      for (const c of codes) {
        if (c === "Digit1") { pickRow(0); return; }
        if (c === "Digit2") { pickRow(1); return; }
        if (c === "Digit3") { pickRow(2); return; }
        if (c === "Digit4") { pickRow(3); return; }
        if (c === "Escape") {
          sound.play("click");
          api.close({ choice: "closed", patched: false });
          return;
        }
      }

      if (click) {
        if (api.inRect(click, 24, 174, 118, 24)) {
          sound.play("click");
          api.close({ choice: "closed", patched: false });
          return;
        }
        for (let i = 0; i < 4; i++) {
          if (api.inRect(click, 168, 72 + i * 31, 286, 25)) {
            pickRow(i);
            return;
          }
        }
      }
    },
    draw: (ctx, time, st, api) => {
      const k = st.timeLeft / 18.0;
      const w = MG_TRIAGE_WAVES[st.wave];
      // Left panel: cooling dinner plate + steam wisps + close laptop button
      ctx.fillStyle = "#18161a";
      ctx.fillRect(16, 24, 134, 184);
      ctx.strokeStyle = "#484044";
      ctx.strokeRect(16.5, 24.5, 133, 183);
      drawPixelText(ctx, engine.t("u2_dinner_lbl"), 24, 32, "#c8b89e");

      // Crisp elliptical ceramic dinner plate + stew + silver fork
      ctx.save();
      ctx.fillStyle = "#e0d8cc";
      ctx.beginPath();
      ctx.ellipse(78, 110, 42, 20, 0, 0, Math.PI * 2);
      ctx.fill();
      ctx.strokeStyle = "#988e80";
      ctx.lineWidth = 1;
      ctx.stroke();
      ctx.fillStyle = "#c8bfb2";
      ctx.beginPath();
      ctx.ellipse(78, 110, 32, 14, 0, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = k > 0.4 ? "#c86c3e" : "#7e5e54";
      ctx.beginPath();
      ctx.ellipse(78, 109, 25, 10, 0, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = k > 0.4 ? "#e69e56" : "#9c7e6c";
      ctx.beginPath();
      ctx.ellipse(72, 107, 10, 4, -0.2, 0, Math.PI * 2);
      ctx.fill();
      ctx.beginPath();
      ctx.ellipse(86, 112, 8, 3, 0.15, 0, Math.PI * 2);
      ctx.fill();
      // Small silver fork resting to the right
      ctx.fillStyle = "#aeb8c0";
      ctx.fillRect(126, 98, 2, 26);
      ctx.fillRect(124, 94, 6, 4);
      ctx.fillStyle = "#18161a";
      ctx.fillRect(126, 94, 1, 2);
      ctx.fillRect(128, 94, 1, 2);
      ctx.restore();

      // Steam wisps fading as plate cools
      if (k > 0.14) {
        ctx.save();
        ctx.globalAlpha = Math.min(0.65, k * 0.72);
        ctx.fillStyle = "#f2ece0";
        for (let i = 0; i < 4; i++) {
          const sy = Math.floor(82 - (((time * 18 + i * 11) % 30)) * k);
          const sx = 58 + i * 16 + Math.round(Math.sin(time * 2.4 + i) * 3);
          ctx.fillRect(sx, sy, 2, 5);
        }
        ctx.restore();
      }
      // Temperature strip
      ctx.fillStyle = "#101218";
      ctx.fillRect(30, 146, 106, 6);
      ctx.fillStyle = k > 0.45 ? "#e6924e" : (k > 0.2 ? "#a27e68" : "#647a8e");
      ctx.fillRect(31, 147, Math.floor(104 * k), 4);
      if (k < 0.25) {
        drawPixelText(ctx, engine.t("u2_plate_cold"), 56, 156, "#8ea4b4");
      }

      mg_drawBtn(
        ctx, 24, 174, 118, 24,
        engine.t("u2_close_btn"),
        api.isHover(24, 174, 118, 24),
        false,
        "#e6be68"
      );

      // Right terminal panel: 3-wave P1 incident firefight
      ctx.fillStyle = "#10161e";
      ctx.fillRect(158, 24, 306, 184);

      // Scrolling faint red stacktrace backdrop clipped inside terminal
      ctx.save();
      ctx.beginPath();
      ctx.rect(160, 26, 302, 180);
      ctx.clip();
      ctx.globalAlpha = st.resolved && st.choice === "patched" ? 0.05 : 0.14;
      const scroll = (time * 28) % 24;
      for (let i = 0; i < 9; i++) {
        const ly = Math.floor(24 + i * 24 - scroll);
        drawPixelText(ctx, MG_TRACE_LINES[i % MG_TRACE_LINES.length], 168, ly, "#e86258");
      }
      ctx.restore();

      ctx.strokeStyle = st.resolved && st.choice === "patched"
        ? "#72e4a8"
        : (st.waveFlashT > 0 ? "#8cf6bc" : (k < 0.35 && Math.sin(time * 12) > 0 ? "#e8645a" : "#445868"));
      ctx.strokeRect(158.5, 24.5, 305, 183);

      // Countdown bar (x: 168..406) + 3 wave status LEDs (x: 416, 428, 440)
      ctx.fillStyle = "#1a222c";
      ctx.fillRect(168, 36, 238, 10);
      ctx.fillStyle = st.resolved && st.choice === "patched" ? "#6ce2a4" : (k > 0.38 ? "#e6aa54" : "#e65e54");
      ctx.fillRect(169, 37, Math.floor(236 * k), 8);
      for (let i = 0; i < 3; i++) {
        const lx = 416 + i * 13;
        const cleared = st.resolved && st.choice === "patched" ? true : i < st.wave;
        const cur = !st.resolved && i === st.wave;
        ctx.fillStyle = cleared ? "#6ce2a4" : (cur ? (Math.sin(time * 10) > 0 ? "#f2cc64" : "#e06458") : "#28323e");
        ctx.fillRect(lx, 37, 8, 8);
        ctx.strokeStyle = cleared ? "#a8ffd0" : "#4a5c6c";
        ctx.strokeRect(lx + 0.5, 37.5, 7, 7);
      }

      drawPixelText(ctx, w.err, 170, 52, st.resolved && st.choice === "patched" ? "#8cf4be" : "#e2988c");
      const waveTag = engine.t(w.lbl);
      drawPixelText(ctx, waveTag, 452 - measureText(waveTag), 52, "#c8d6dc");

      for (let i = 0; i < 4; i++) {
        const ry = 72 + i * 31;
        const hov = api.isHover(168, ry, 286, 25);
        const isWrong = st.wrongRow === i;
        const isWin = st.resolved && st.choice === "patched" && i === w.ans;
        ctx.fillStyle = isWin ? "#224a38" : (isWrong ? "#4c2226" : (hov ? "rgba(36,52,64,0.95)" : "rgba(24,34,44,0.92)"));
        ctx.fillRect(168, ry, 286, 25);
        ctx.strokeStyle = isWin ? "#80f0b4" : (isWrong ? "#e8645a" : (hov ? "#dfc076" : "#3a4c5c"));
        ctx.strokeRect(168.5, ry + 0.5, 285, 24);
        drawPixelText(ctx, engine.t(w.rows[i]), 178, ry + 9, isWin ? "#d6ffe6" : (hov ? "#f8f0dc" : "#c6d2d8"));
      }

      if (st.sparks.length > 0) mg_sparks(ctx, st.sparks, st.dt);
    },
  });
  return res || { choice: "closed", patched: false };
}

// =========================================================================
// 2. Kisváros 1994 — Vendég-karikatúra vázlatfüzet (3 pötty vs. macska)
// =========================================================================
const MG_TRACE_DOTS = [
  { x: 196, y: 86 },
  { x: 240, y: 112 },
  { x: 284, y: 86 },
];

export async function openCaricatureScreen(engine) {
  const res = await runFullscreen(engine, {
    title: engine.t("kv_pad_title"),
    hintKey: "hint_fs_click",
    allowBack: false,
    init: () => ({
      strokes: [],
      drawing: false,
      lastPt: null,
      sfxT: 0,
      hitDots: [false, false, false],
      mode: "free", // "free" | "polite" | "cat"
      finishT: 0,
      finishing: false,
      result: "cat",
    }),
    update: (dt, st, api, click) => {
      if (st.sfxT > 0) st.sfxT = Math.max(0, st.sfxT - dt);
      if (st.finishing) {
        st.finishT += dt;
        if (st.finishT >= 0.72) api.close(st.result);
        return;
      }

      const drawCat = () => {
        st.mode = "cat";
        st.strokes = [
          // Cat head + ears + grumpy eyes + whiskers
          [[202, 74], [202, 134], [278, 134], [278, 74]],
          [[202, 74], [218, 52], [230, 74], [250, 74], [262, 52], [278, 74]],
          [[222, 98], [228, 98]],
          [[252, 98], [258, 98]],
          [[236, 112], [244, 112], [240, 118], [236, 112]],
          [[182, 108], [210, 112]],
          [[182, 118], [210, 116]],
          [[270, 112], [298, 108]],
          [[270, 116], [298, 118]],
        ];
        sound.play("mew");
        engine.motifs.add("caricature");
        st.result = "cat";
        st.finishing = true;
        st.finishT = 0;
        api.say("", engine.t("kv_guest_cat"), { isKey: false, draft: false, col: "#d8dce0" });
      };

      const drawPolite = () => {
        st.mode = "polite";
        st.hitDots = [true, true, true];
        st.strokes = [
          [[188, 78], [208, 78], [208, 94], [188, 94], [188, 78]],
          [[272, 78], [292, 78], [292, 94], [272, 94], [272, 78]],
          [[208, 86], [272, 86]],
          [[240, 86], [236, 114], [246, 114]],
          [[214, 130], [230, 126], [240, 132], [250, 126], [266, 130]],
          [[176, 62], [212, 50], [268, 50], [304, 66]],
        ];
        sound.play("combo");
        engine.motifs.add("caricature");
        st.result = "polite";
        st.finishing = true;
        st.finishT = 0;
        api.say("", engine.t("kv_guest_ok"), { isKey: false, draft: false, col: "#f2d888" });
      };

      if (click) {
        if (api.inRect(click, 78, 188, 82, 20)) { drawPolite(); return; }
        if (api.inRect(click, 168, 188, 108, 20)) { drawCat(); return; }
        if (api.inRect(click, 284, 188, 52, 20)) {
          st.strokes = [];
          st.hitDots = [false, false, false];
          sound.play("bag");
          return;
        }
        if (api.inRect(click, 344, 188, 58, 20)) {
          const hits = st.hitDots.filter(Boolean).length;
          if (hits >= 2) drawPolite();
          else drawCat();
          return;
        }
        // Start free pencil stroke inside cream pad
        if (api.inRect(click, 82, 28, 316, 150)) {
          st.drawing = true;
          st.lastPt = [click.x, click.y];
          st.strokes.push([[click.x, click.y]]);
          sound.play("pencil");
          st.sfxT = 0.09;
        }
      }

      if (engine.input.pointerDown && st.drawing) {
        const px = Math.max(84, Math.min(396, engine.input.hoverX));
        const py = Math.max(30, Math.min(176, engine.input.hoverY));
        const dx = px - st.lastPt[0];
        const dy = py - st.lastPt[1];
        if (dx * dx + dy * dy >= 9) {
          st.strokes[st.strokes.length - 1].push([px, py]);
          st.lastPt = [px, py];
          if (st.sfxT <= 0) {
            sound.play("pencil");
            st.sfxT = 0.09;
          }
          for (let i = 0; i < MG_TRACE_DOTS.length; i++) {
            const d = MG_TRACE_DOTS[i];
            if ((px - d.x) ** 2 + (py - d.y) ** 2 <= 18 * 18) st.hitDots[i] = true;
          }
        }
      } else if (!engine.input.pointerDown) {
        st.drawing = false;
      }
    },
    draw: (ctx, time, st, api) => {
      // Warm table background
      ctx.fillStyle = "#2b1f19";
      ctx.fillRect(0, 18, VW, 198);
      // Cream spiral sketchpad
      ctx.fillStyle = "#18120e";
      ctx.fillRect(82, 30, 320, 152);
      ctx.fillStyle = "#efe6ce";
      ctx.fillRect(78, 26, 320, 152);
      ctx.strokeStyle = "#8a7a62";
      ctx.strokeRect(78.5, 26.5, 319, 151);
      // Spiral rings along top
      for (let i = 0; i < 12; i++) {
        ctx.fillStyle = "#5c5448";
        ctx.fillRect(94 + i * 26, 22, 4, 9);
      }

      // Faint uncle silhouette guide beneath the 3 golden trace dots
      ctx.save();
      ctx.fillStyle = "rgba(182,166,138,0.28)";
      ctx.fillRect(200, 62, 80, 74);
      ctx.fillRect(184, 72, 16, 44);
      ctx.fillRect(280, 72, 16, 44);
      ctx.fillRect(172, 136, 136, 40);
      ctx.strokeStyle = "rgba(150,132,106,0.42)";
      ctx.strokeRect(190.5, 76.5, 22, 18);
      ctx.strokeRect(268.5, 76.5, 22, 18);
      ctx.beginPath();
      ctx.moveTo(212, 85);
      ctx.lineTo(268, 85);
      ctx.stroke();
      ctx.restore();

      // 3 golden trace dots
      for (let i = 0; i < MG_TRACE_DOTS.length; i++) {
        const d = MG_TRACE_DOTS[i];
        const hit = st.hitDots[i];
        const r = hit ? 4 : 3 + Math.round(Math.sin(time * 4 + i) * 0.6);
        ctx.fillStyle = hit ? "#58b878" : "#d9a83c";
        ctx.fillRect(d.x - r, d.y - r, r * 2, r * 2);
      }

      // Thickened 3px crisp graphite pencil strokes
      ctx.strokeStyle = "#242026";
      ctx.lineWidth = 3;
      ctx.lineCap = "square";
      ctx.lineJoin = "miter";
      for (const s of st.strokes) {
        if (s.length === 1) {
          ctx.fillStyle = "#242026";
          ctx.fillRect(Math.floor(s[0][0] - 1), Math.floor(s[0][1] - 1), 3, 3);
          continue;
        }
        ctx.beginPath();
        ctx.moveTo(s[0][0], s[0][1]);
        for (let i = 1; i < s.length; i++) ctx.lineTo(s[i][0], s[i][1]);
        ctx.stroke();
      }
      ctx.lineWidth = 1;

      mg_drawBtn(ctx, 78, 188, 82, 20, engine.t("kv_pad_polite"), api.isHover(78, 188, 82, 20), false, "#e6be68");
      mg_drawBtn(ctx, 168, 188, 108, 20, engine.t("kv_pad_cat"), api.isHover(168, 188, 108, 20), false, "#84d2c8");
      mg_drawBtn(ctx, 284, 188, 52, 20, engine.t("kv_pad_clear"), api.isHover(284, 188, 52, 20), false, "#8a98a2");
      mg_drawBtn(ctx, 344, 188, 58, 20, engine.t("kv_pad_done"), api.isHover(344, 188, 58, 20), false, "#8ce69c");
    },
  });
  return res || "cat";
}

// =========================================================================
// 3. Táncstúdió Pest — 4-sávos ritmusjáték valódi Bluem sprite-tal (16 ütem)
// =========================================================================
const MG_LANE_CHARS = ["←", "↑", "↓", "→"];
const MG_LANE_COLS = ["#7cb8e8", "#f2cc64", "#78d6a6", "#e88c98"];
const MG_BEAT_PATTERN = [0, 3, 1, 2, 0, 2, 3, 1, 0, 1, 2, 3, 2, 0, 3, 1];
const MG_LANE_CODES = [
  ["ArrowLeft", "KeyA"],
  ["ArrowUp", "KeyW"],
  ["ArrowDown", "KeyS"],
  ["ArrowRight", "KeyD"],
];

function mg_drawBluemSprite(ctx, img, cx, footY, pose, hop, alpha, mirrored = false, scale = 1.5) {
  if (!img) return;
  const fw = 36;
  const fh = 64;
  // Map dance pose (0 idle, 1 left, 2 up, 3 down, 4 right) to real bluem_felnott frames
  const frameMap = [0, 3, 8, 9, 6];
  const frame = frameMap[pose] ?? 0;
  const leanX = pose === 1 ? -5 : (pose === 4 ? 5 : 0);
  const dw = Math.round(fw * scale);
  const dh = Math.round(fh * scale);
  const dx = Math.floor(cx - dw / 2 + leanX);
  const dy = Math.floor(footY - dh - hop);
  ctx.save();
  ctx.imageSmoothingEnabled = false;
  ctx.globalAlpha = alpha;
  if (mirrored) {
    ctx.translate(dx + dw, dy);
    ctx.scale(-1, 1);
    ctx.drawImage(img, frame * fw, 0, fw, fh, 0, 0, dw, dh);
  } else {
    ctx.drawImage(img, frame * fw, 0, fw, fh, dx, dy, dw, dh);
  }
  ctx.restore();
}

export async function openDanceRhythmScreen(engine) {
  const res = await runFullscreen(engine, {
    title: engine.t("tc_hdr"),
    hintKey: "hint_dance",
    allowBack: false,
    init: () => ({
      elapsed: 0,
      beatIdx: 0,
      notes: MG_BEAT_PATTERN.map((lane, i) => ({
        lane,
        t: 1.1 + i * 0.52,
        judged: false,
        hit: false,
      })),
      hits: 0,
      streak: 0,
      pose: 0,
      poseT: 0,
      hop: 0,
      laneFlash: [0, 0, 0, 0],
      sparks: [],
      dt: 0.016,
      doneHold: 0,
    }),
    update: (dt, st, api, click) => {
      st.dt = dt;
      st.elapsed += dt;
      if (st.poseT > 0) {
        st.poseT = Math.max(0, st.poseT - dt);
        if (st.poseT === 0) st.pose = 0;
      }
      st.hop = Math.max(0, st.hop - dt * 34);
      for (let i = 0; i < 4; i++) st.laneFlash[i] = Math.max(0, st.laneFlash[i] - dt * 4.5);

      // Kick / snare / subtle bass groove on each beat
      while (st.beatIdx < st.notes.length && st.elapsed >= st.notes[st.beatIdx].t) {
        sound.play(st.beatIdx % 2 === 0 ? "beatKick" : "beatSnare");
        if (st.beatIdx % 4 === 0) {
          sound.play("pianoNote", { freq: st.beatIdx % 8 === 0 ? 110 : 130.81 });
        }
        st.beatIdx++;
      }

      // Mark missed notes past window
      for (const n of st.notes) {
        if (!n.judged && st.elapsed > n.t + 0.22) {
          n.judged = true;
          n.hit = false;
          st.streak = 0;
        }
      }

      const pressLane = (lane) => {
        st.laneFlash[lane] = 1.0;
        st.pose = lane + 1;
        st.poseT = 0.26;
        const cand = st.notes.find((n) => !n.judged && n.lane === lane && Math.abs(n.t - st.elapsed) <= 0.22);
        const lx = 224 + lane * 56 + 22;
        if (cand) {
          cand.judged = true;
          cand.hit = true;
          st.hits++;
          st.streak++;
          st.hop = Math.min(13, 8 + st.streak * 0.6);
          sound.play("combo");
          if (st.streak >= 4) engine.flash("#ffecc0", 0.12, 0.10);
          engine.shake(st.streak >= 4 ? 1.8 : 1.2, 0.06);
          for (let i = 0; i < 12; i++) {
            st.sparks.push({
              x: lx + (Math.random() - 0.5) * 20,
              y: 170,
              vx: (Math.random() - 0.5) * 52,
              vy: -32 - Math.random() * 28,
              life: 0.45,
              maxLife: 0.45,
              col: MG_LANE_COLS[lane],
              sz: 2,
            });
          }
        } else {
          st.streak = 0;
          sound.play("miss");
        }
      };

      const codes = engine.input.consumeKeyCodes();
      for (const c of codes) {
        for (let lane = 0; lane < 4; lane++) {
          if (MG_LANE_CODES[lane].includes(c)) {
            pressLane(lane);
            break;
          }
        }
      }
      if (click) {
        for (let lane = 0; lane < 4; lane++) {
          const lx = 224 + lane * 56;
          if (api.inRect(click, lx, 148, 46, 56)) {
            pressLane(lane);
            break;
          }
        }
      }

      if (st.notes.every((n) => n.judged)) {
        st.doneHold += dt;
        if (st.doneHold >= 0.65) {
          engine.motifs.add("dance");
          api.close({ hits: st.hits, total: st.notes.length });
        }
      }
    },
    draw: (ctx, time, st) => {
      // Left mirror stage
      ctx.fillStyle = "#1a222c";
      ctx.fillRect(16, 24, 190, 184);
      ctx.fillStyle = "#2b3844";
      ctx.fillRect(28, 32, 166, 134);

      // Sweeping combo streak spotlights behind mirror & dancer
      if (st.streak >= 2) {
        const beamAlpha = Math.min(0.28, 0.08 + st.streak * 0.03);
        ctx.save();
        ctx.beginPath();
        ctx.rect(16, 24, 190, 184);
        ctx.clip();
        const sw = Math.sin(time * 4.2) * 28;
        ctx.fillStyle = st.streak >= 6 ? `rgba(255,226,132,${beamAlpha})` : `rgba(128,228,220,${beamAlpha})`;
        ctx.beginPath();
        ctx.moveTo(64 + sw, 24);
        ctx.lineTo(104 + sw, 24);
        ctx.lineTo(156, 208);
        ctx.lineTo(18, 208);
        ctx.closePath();
        ctx.fill();
        ctx.restore();
      }

      ctx.strokeStyle = st.streak >= 4 ? "#f2cc64" : "#7a90a0";
      ctx.strokeRect(28.5, 32.5, 165, 133);

      // Real bluem_felnott mirror reflection clipped inside mirror, behind wooden barre
      ctx.save();
      ctx.beginPath();
      ctx.rect(29, 33, 164, 132);
      ctx.clip();
      mg_drawBluemSprite(ctx, engine.assets.bluem_felnott, 138, 162, st.pose, Math.round(st.hop * 0.78), 0.36, true, 1.45);
      ctx.restore();

      // Warm wooden barre & oak floor drawn on top of reflection
      ctx.fillStyle = "#6c4830";
      ctx.fillRect(28, 128, 166, 4);
      ctx.fillStyle = "#986a44";
      ctx.fillRect(28, 128, 166, 1);
      ctx.fillStyle = "#5c4028";
      ctx.fillRect(16, 166, 190, 42);
      // Soft stage shadow under foreground dancer
      ctx.fillStyle = "rgba(18,14,12,0.4)";
      ctx.fillRect(62, 198, 40, 4);
      // Real foreground bluem_felnott sprite separated left (x: 82, footY: 202)
      mg_drawBluemSprite(ctx, engine.assets.bluem_felnott, 82, 202, st.pose, Math.round(st.hop), 1.0, false, 1.5);

      // Right 4-lane rhythm grid (x: 216..456)
      ctx.fillStyle = "#10161e";
      ctx.fillRect(216, 24, 248, 184);
      ctx.strokeStyle = st.streak >= 4 ? "#f2cc64" : "#485a6a";
      ctx.strokeRect(216.5, 24.5, 247, 183);

      // 16 non-numeric beat dots along top
      for (let i = 0; i < st.notes.length; i++) {
        const n = st.notes[i];
        const dx = 224 + i * 14.5;
        ctx.fillStyle = !n.judged ? "#283440" : (n.hit ? "#86f0b0" : "#563038");
        ctx.fillRect(Math.floor(dx), 32, 11, 5);
      }

      // Lanes & hit line at y=170
      for (let lane = 0; lane < 4; lane++) {
        const lx = 224 + lane * 56;
        ctx.fillStyle = st.laneFlash[lane] > 0.1 ? "rgba(255,244,200,0.16)" : "#151d26";
        ctx.fillRect(lx, 44, 46, 154);
        ctx.strokeStyle = st.laneFlash[lane] > 0.1 ? MG_LANE_COLS[lane] : "#2b3844";
        ctx.strokeRect(lx + 0.5, 44.5, 45, 153);

        // Target pad at y:162..192
        ctx.fillStyle = st.laneFlash[lane] > 0.1 ? MG_LANE_COLS[lane] : "#222e38";
        ctx.fillRect(lx + 4, 162, 38, 28);
        ctx.strokeStyle = MG_LANE_COLS[lane];
        ctx.strokeRect(lx + 4.5, 162.5, 37, 27);
        drawPixelText(ctx, MG_LANE_CHARS[lane], lx + 20, 173, st.laneFlash[lane] > 0.1 ? "#12161c" : MG_LANE_COLS[lane]);
      }

      // Scrolling beat bars
      const hitY = 170;
      const speed = 112; // px/sec
      for (const n of st.notes) {
        if (n.judged && n.hit) continue;
        const ny = hitY - (n.t - st.elapsed) * speed;
        if (ny < 46 || ny > 196) continue;
        const lx = 224 + n.lane * 56;
        ctx.save();
        if (n.judged) ctx.globalAlpha = 0.25;
        ctx.fillStyle = MG_LANE_COLS[n.lane];
        ctx.fillRect(lx + 6, Math.floor(ny - 6), 34, 12);
        ctx.fillStyle = "#ffffff";
        ctx.fillRect(lx + 8, Math.floor(ny - 4), 30, 2);
        drawPixelText(ctx, MG_LANE_CHARS[n.lane], lx + 20, Math.floor(ny - 3), "#141820");
        ctx.restore();
      }

      if (st.sparks.length > 0) mg_sparks(ctx, st.sparks, st.dt);
    },
  });
  return res || { hits: 0, total: 16 };
}

// =========================================================================
// 4. 3. fejezet — Felmondás hold-to-send ellenállás sávval + 2 betörő ping
// =========================================================================
export async function openResignationScreen(engine) {
  const res = await runFullscreen(engine, {
    title: engine.t("ch3_draft_title"),
    hintKey: "hint_fs_click",
    allowBack: false,
    init: () => ({
      hold: 0, // 0..1.8s
      pulseTick: 0,
      sent: false,
      sentT: 0,
      ping1: 0, // 0 hidden, 1 active, 2 shattered
      ping2: 0,
      pingT1: 0,
      pingT2: 0,
      sparks: [],
      dt: 0.016,
    }),
    update: (dt, st, api, click) => {
      st.dt = dt;
      if (st.sent) {
        st.sentT += dt;
        if (st.sentT >= 0.75) api.close("send");
        return;
      }

      const overSend = api.isHover(212, 146, 232, 22);
      const holdingKey = engine.input.keys.has("Space") || engine.input.keys.has("Enter");
      const holding = (engine.input.pointerDown && overSend) || holdingKey;

      const shatterPing = (px, py, col) => {
        sound.play("combo");
        engine.flash("#fff4d0", 0.14, 0.10);
        for (let i = 0; i < 16; i++) {
          st.sparks.push({
            x: px + Math.random() * 90,
            y: py + Math.random() * 16,
            vx: (Math.random() - 0.5) * 90,
            vy: -38 - Math.random() * 44,
            grav: 110,
            life: 0.55,
            maxLife: 0.55,
            col: i % 2 === 0 ? "#ffe282" : col,
            sz: 2,
          });
        }
      };

      if (holding) {
        st.hold = Math.min(1.8, st.hold + dt);
        const prog = st.hold / 1.8;
        st.pulseTick -= dt;
        if (st.pulseTick <= 0) {
          st.pulseTick = Math.max(0.18, 0.42 - st.hold * 0.14);
          sound.play("pulse");
        }
        // Interrupting work pings at 35% and 70% hold
        if (st.ping1 === 0 && prog >= 0.35) {
          st.ping1 = 1;
          st.pingT1 = 0;
          sound.play("alert");
          engine.shake(1.8, 0.10);
        }
        if (st.ping1 === 1) {
          st.pingT1 += dt;
          if (prog >= 0.50) {
            st.ping1 = 2;
            shatterPing(294, 52, "#f07268");
          }
        }
        if (st.ping2 === 0 && prog >= 0.70) {
          st.ping2 = 1;
          st.pingT2 = 0;
          sound.play("alert");
          engine.shake(2.2, 0.12);
        }
        if (st.ping2 === 1) {
          st.pingT2 += dt;
          if (prog >= 0.86) {
            st.ping2 = 2;
            shatterPing(238, 108, "#f2b864");
          }
        }
        if (st.hold >= 1.8) {
          st.sent = true;
          st.sentT = 0;
          engine.motifs.add("letter");
          sound.play("combo");
          engine.hitstop(0.06);
          engine.flash("#fff6d8", 0.34, 0.24);
          api.say("", engine.opts.lang === "en" ? "SENT." : "ELKÜLDVE.", { isKey: false, draft: false, col: "#92f2bc" });
        }
      } else {
        st.hold = Math.max(0, st.hold - dt * 1.15);
      }

      if (click) {
        if (api.inRect(click, 212, 176, 114, 20)) {
          sound.play("click");
          api.close("tickets");
          return;
        }
        if (api.inRect(click, 332, 176, 112, 20)) {
          sound.play("click");
          api.close("put_down");
          return;
        }
      }
    },
    draw: (ctx, time, st, api) => {
      // Left card: Recruiter message
      ctx.fillStyle = "#162028";
      ctx.fillRect(20, 28, 162, 176);
      ctx.strokeStyle = "#5aa89a";
      ctx.strokeRect(20.5, 28.5, 161, 175);
      ctx.fillStyle = "#1e3038";
      ctx.fillRect(21, 29, 160, 22);
      ctx.fillStyle = "#6ce2c8";
      ctx.fillRect(28, 37, 5, 5);
      const fromLines = wrapText(engine.t("ch3_rec_from"), 138, 1);
      drawPixelText(ctx, fromLines[0] || "", 38, 36, "#c2f0e4");
      const bodyLines = wrapText(engine.t("ch3_rec_body"), 142, 1);
      let by = 72;
      for (const ln of bodyLines) {
        drawPixelText(ctx, ln, 30, by, "#e4ecea");
        by += 13;
      }

      // Right card: Resignation draft + hold-to-send resistance bar
      ctx.fillStyle = "#181e28";
      ctx.fillRect(198, 28, 260, 176);
      ctx.strokeStyle = st.sent ? "#84f2b2" : "#647686";
      ctx.strokeRect(198.5, 28.5, 259, 175);
      ctx.fillStyle = "#222c38";
      ctx.fillRect(199, 29, 258, 20);
      drawPixelText(ctx, engine.t("ch3_draft_to"), 210, 35, "#9ab2c6");

      drawPixelText(ctx, engine.t("ch3_draft_line1"), 212, 62, "#e8e4d8");
      const d2 = wrapText(engine.t("ch3_draft_line2"), 234, 1);
      let dy = 78;
      for (const ln of d2) {
        drawPixelText(ctx, ln, 212, dy, "#e8e4d8");
        dy += 12;
      }
      const d3 = wrapText(engine.t("ch3_draft_line3"), 234, 1);
      for (const ln of d3) {
        drawPixelText(ctx, ln, 212, dy + 4, "#cad2d8");
        dy += 12;
      }

      // Interrupting ping toasts (shatter into golden sparks when pushed through!)
      if (st.ping1 === 1) {
        const jx = Math.round(Math.sin(time * 42) * 2);
        const lbl = engine.t("ch3_ping_1");
        const pw = measureText(lbl) + 18;
        ctx.fillStyle = "#481c20";
        ctx.fillRect(450 - pw + jx, 52, pw, 18);
        ctx.strokeStyle = "#f06c64";
        ctx.strokeRect(450 - pw + jx + 0.5, 52.5, pw - 1, 17);
        ctx.fillStyle = "#ff786e";
        ctx.fillRect(450 - pw + jx + 5, 59, 4, 4);
        drawPixelText(ctx, lbl, 450 - pw + jx + 12, 57, "#ffe4de");
      }
      if (st.ping2 === 1) {
        const jx = Math.round(Math.sin(time * 46 + 1) * 2);
        const lbl = engine.t("ch3_ping_2");
        const pw = measureText(lbl) + 18;
        ctx.fillStyle = "#2d281a";
        ctx.fillRect(216 + jx, 114, pw, 18);
        ctx.strokeStyle = "#f2c664";
        ctx.strokeRect(216 + jx + 0.5, 114.5, pw - 1, 17);
        ctx.fillStyle = "#ffd668";
        ctx.fillRect(216 + jx + 5, 121, 4, 4);
        drawPixelText(ctx, lbl, 216 + jx + 12, 119, "#fff2d0");
      }

      // Hold-to-send trembling button with progress bar fill
      const prog = st.hold / 1.8;
      const trem = prog > 0.05 && !st.sent ? Math.round(Math.sin(time * 58) * (1 + prog * 1.5)) : 0;
      const sx = 212 + trem;
      ctx.fillStyle = st.sent ? "#26543c" : "#1c2630";
      ctx.fillRect(sx, 146, 232, 22);
      if (prog > 0) {
        ctx.fillStyle = st.sent ? "#6ce2a4" : (prog > 0.65 ? "#f2cc64" : "#d89248");
        ctx.fillRect(sx + 1, 147, Math.floor(230 * prog), 20);
      }
      ctx.strokeStyle = st.sent ? "#8cf6bc" : (api.isHover(212, 146, 232, 22) ? "#f2d888" : "#647888");
      ctx.strokeRect(sx + 0.5, 146.5, 231, 21);
      const sendLbl = st.sent ? (engine.opts.lang === "en" ? "SENT" : "ELKÜLDVE") : engine.t("ch3_btn_send");
      drawPixelText(ctx, sendLbl, sx + Math.floor(116 - measureText(sendLbl) / 2), 154, prog > 0.48 || st.sent ? "#141a20" : "#f2ecdc");

      mg_drawBtn(ctx, 212, 176, 114, 20, engine.t("ch3_btn_tickets"), api.isHover(212, 176, 114, 20), false, "#8a98a2");
      mg_drawBtn(ctx, 332, 176, 112, 20, engine.t("ch3_btn_putdown"), api.isHover(332, 176, 112, 20), false, "#e6be68");

      if (st.sparks.length > 0) mg_sparks(ctx, st.sparks, st.dt);
    },
  });
  return res || "put_down";
}
