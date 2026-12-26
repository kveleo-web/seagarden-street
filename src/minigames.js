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
      // Spiral sketchpad floats cleanly over the live 1994 living room!
      ctx.fillStyle = "rgba(12,12,26,0.52)";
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
      // LIVE IN-ROOM tancstudio.png shows right behind!
      // Warm golden szolo spotlight beam falling onto dance floor (x: 112)
      ctx.save();
      const sw = Math.sin(time * 2.2) * (st.streak >= 2 ? 12 : 4);
      ctx.fillStyle = st.streak >= 4 ? "rgba(255,222,132,0.20)" : "rgba(248,208,128,0.14)";
      ctx.beginPath();
      ctx.moveTo(92 + sw, 18);
      ctx.lineTo(136 + sw, 18);
      ctx.lineTo(192, 214);
      ctx.lineTo(36, 214);
      ctx.closePath();
      ctx.fill();
      ctx.restore();

      // Graceful taller wall-shadow dancing freely on mirror wall behind Bluem
      const shadowHop = Math.round(st.hop * 1.45 + Math.sin(time * 4.0) * 2);
      ctx.save();
      ctx.globalAlpha = 0.28 + Math.min(0.18, st.streak * 0.03);
      mg_drawBluemSprite(ctx, engine.assets.bluem_felnott, 134 + Math.round(sw * 0.45), 186, st.pose, shadowHop, 0.34, true, 1.72);
      ctx.restore();

      // Soft contact shadow + real dancing bluem_felnott sprite in spotlight!
      ctx.fillStyle = "rgba(12,12,26,0.44)";
      ctx.fillRect(92, 204, 38, 4);
      mg_drawBluemSprite(ctx, engine.assets.bluem_felnott, 112, 208, st.pose, Math.round(st.hop), 1.0, false, 1.5);

      // Compact translucent 4-lane rhythm strip on the right over the mirror
      ctx.fillStyle = "rgba(14,16,32,0.72)";
      ctx.fillRect(220, 26, 240, 180);
      ctx.strokeStyle = st.streak >= 4 ? "#f2cc64" : "#4e5a7a";
      ctx.strokeRect(220.5, 26.5, 239, 179);

      // 16 non-numeric beat dots along top
      for (let i = 0; i < st.notes.length; i++) {
        const n = st.notes[i];
        const dx = 228 + i * 14.2;
        ctx.fillStyle = !n.judged ? "#28304c" : (n.hit ? "#86f0b0" : "#5e3044");
        ctx.fillRect(Math.floor(dx), 34, 11, 5);
      }

      // Lanes & hit line at y=170
      for (let lane = 0; lane < 4; lane++) {
        const lx = 226 + lane * 56;
        ctx.fillStyle = st.laneFlash[lane] > 0.1 ? "rgba(255,244,200,0.18)" : "rgba(20,24,46,0.68)";
        ctx.fillRect(lx, 46, 46, 152);
        ctx.strokeStyle = st.laneFlash[lane] > 0.1 ? MG_LANE_COLS[lane] : "#343e5e";
        ctx.strokeRect(lx + 0.5, 46.5, 45, 151);

        ctx.fillStyle = st.laneFlash[lane] > 0.1 ? MG_LANE_COLS[lane] : "#222a46";
        ctx.fillRect(lx + 4, 162, 38, 28);
        ctx.strokeStyle = MG_LANE_COLS[lane];
        ctx.strokeRect(lx + 4.5, 162.5, 37, 27);
        drawPixelText(ctx, MG_LANE_CHARS[lane], lx + 20, 173, st.laneFlash[lane] > 0.1 ? "#12161c" : MG_LANE_COLS[lane]);
      }

      const hitY = 170;
      const speed = 112;
      for (const n of st.notes) {
        if (n.judged && n.hit) continue;
        const ny = hitY - (n.t - st.elapsed) * speed;
        if (ny < 48 || ny > 196) continue;
        const lx = 226 + n.lane * 56;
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

// =========================================================================
// 5. Bleibe Akadémia — Kötelező oktatás (Sonka Ottó / b1eibe / Lángos Lajos)
// =========================================================================
export async function openBleibeTrainingScreen(engine) {
  const res = await runFullscreen(engine, {
    title: engine.t("bt_hdr"),
    hintKey: "hint_fs_click",
    allowBack: true,
    keepRoomBehind: true,
    init: () => ({
      step: 0, // 0 Sonka, 1 b1eibe phish, 2 fire safety, 3 certificate
      wrongT: 0,
      wrongMsg: "",
      okT: 0,
      okMsg: "",
      sparks: [],
      dt: 0.016,
    }),
    update: (dt, st, api, click) => {
      st.dt = dt;
      if (st.wrongT > 0) st.wrongT = Math.max(0, st.wrongT - dt);
      if (st.okT > 0) {
        st.okT = Math.max(0, st.okT - dt);
        if (st.okT === 0 && st.step < 3) {
          st.step++;
          st.okMsg = "";
          if (st.step === 3) {
            engine.motifs.add("ham");
            engine.flash("#ffd892", 0.22, 0.16);
            sound.play("combo");
            for (let i = 0; i < 20; i++) {
              st.sparks.push({
                x: 240 + (Math.random() - 0.5) * 140,
                y: 96 + (Math.random() - 0.5) * 40,
                vx: (Math.random() - 0.5) * 80,
                vy: -36 - Math.random() * 30,
                grav: 84,
                life: 0.8,
                maxLife: 0.8,
                col: i % 2 === 0 ? "#f09242" : "#ffe89a",
                sz: 2,
              });
            }
          }
        }
      }

      const answer = (idx) => {
        if (st.okT > 0) return;
        if (st.step === 3) {
          sound.play("click");
          api.close({ done: true });
          return;
        }
        const correctIdx = st.step === 0 ? 0 : (st.step === 1 ? 1 : 1);
        if (idx === correctIdx) {
          sound.play("combo");
          st.wrongT = 0;
          st.okT = 0.52;
          st.okMsg = st.step === 0 ? engine.t("bt_s_ok") : (st.step === 1 ? engine.t("bt_p_ok") : "OK!");
          api.say("", st.okMsg, { isKey: false, draft: false, col: "#8cf0b8" });
        } else {
          sound.play("miss");
          engine.shake(2.0, 0.10);
          st.wrongT = 1.6;
          st.wrongMsg = st.step === 1 ? engine.t("bt_p_huba") : engine.t("bt_bubi_wrong");
          api.say("", st.wrongMsg, { isKey: false, draft: false, col: "#ffb068" });
        }
      };

      const codes = engine.input.consumeKeyCodes();
      for (const c of codes) {
        if (c === "Digit1") { answer(0); return; }
        if (c === "Digit2") { answer(1); return; }
        if ((c === "Space" || c === "Enter") && st.step === 3) { answer(0); return; }
      }
      if (click) {
        if (st.step === 3 && api.inRect(click, 176, 152, 128, 24)) {
          answer(0);
          return;
        }
        if (st.step < 3) {
          if (api.inRect(click, 168, 124, 256, 26)) { answer(0); return; }
          if (api.inRect(click, 168, 158, 256, 26)) { answer(1); return; }
        }
      }
    },
    draw: (ctx, time, st, api) => {
      // Translucent orange-framed Bleibe training laptop window over the live office!
      const jx = st.wrongT > 0 ? Math.round(Math.sin(time * 48) * 2) : 0;
      const wx = 34 + jx, wy = 28, ww = 412, wh = 176;
      ctx.fillStyle = "rgba(18,20,38,0.92)";
      ctx.fillRect(wx, wy, ww, wh);
      ctx.strokeStyle = "#e47a32";
      ctx.strokeRect(wx + 0.5, wy + 0.5, ww - 1, wh - 1);
      ctx.fillStyle = "#e47a32";
      ctx.fillRect(wx + 1, wy + 1, ww - 2, 22);

      // White 'b' badge
      ctx.fillStyle = "#fff4e4";
      ctx.fillRect(wx + 8, wy + 4, 15, 15);
      drawPixelText(ctx, "b", wx + 13, wy + 7, "#e47a32");
      const titles = ["bt_s_title", "bt_p_title", "bt_f_title", "bt_cert_title"];
      drawPixelText(ctx, engine.t(titles[st.step]), wx + 30, wy + 8, "#fff8ec");

      // Step dots
      for (let i = 0; i < 3; i++) {
        ctx.fillStyle = i < st.step ? "#86f0b0" : (i === st.step ? "#fff4dc" : "#9c4e1c");
        ctx.fillRect(wx + ww - 46 + i * 12, wy + 9, 8, 6);
      }

      if (st.step === 3) {
        // Certificate card
        ctx.fillStyle = "#22203e";
        ctx.fillRect(wx + 24, wy + 34, ww - 48, 128);
        ctx.strokeStyle = "#f2cc64";
        ctx.strokeRect(wx + 24.5, wy + 34.5, ww - 49, 127);
        // Cute orange smiling bubble mascot "Bubi"
        const bob = Math.round(Math.sin(time * 3.5) * 2);
        ctx.fillStyle = "#f09242";
        ctx.fillRect(222, wy + 46 + bob, 36, 30);
        ctx.fillRect(226, wy + 42 + bob, 28, 38);
        ctx.fillStyle = "#fff8ec";
        ctx.fillRect(232, wy + 54 + bob, 4, 4);
        ctx.fillRect(244, wy + 54 + bob, 4, 4);
        ctx.fillRect(234, wy + 64 + bob, 12, 3);
        const badge = engine.t("bt_cert_badge");
        drawPixelText(ctx, badge, Math.floor(VW / 2 - measureText(badge) / 2), wy + 94, "#ffe28c");
        mg_drawBtn(ctx, 176, 152, 128, 24, engine.t("bt_cert_btn"), api.isHover(176, 152, 128, 24), false, "#86f0b0");
        if (st.sparks.length > 0) mg_sparks(ctx, st.sparks, st.dt);
        return;
      }

      // Left mascot / prop illustration box
      ctx.fillStyle = "#181a34";
      ctx.fillRect(wx + 16, wy + 36, 106, 122);
      ctx.strokeStyle = "#3c4468";
      ctx.strokeRect(wx + 16.5, wy + 36.5, 105, 121);
      if (st.step === 0) {
        // Rounded cartoon smoked ham on ceramic platter w/ bone knob & parsley leaf
        ctx.fillStyle = "#cfc4b6";
        ctx.fillRect(wx + 28, wy + 114, 82, 6);
        ctx.fillStyle = "#efe8dc";
        ctx.fillRect(wx + 30, wy + 109, 78, 6);
        // Ham bone shaft & knob
        ctx.fillStyle = "#f4eadc";
        ctx.fillRect(wx + 86, wy + 86, 18, 8);
        ctx.fillRect(wx + 100, wy + 82, 6, 6);
        ctx.fillRect(wx + 100, wy + 92, 6, 6);
        // Outer rind / contour
        ctx.fillStyle = "#8a2e3e";
        ctx.fillRect(wx + 40, wy + 68, 44, 41);
        ctx.fillRect(wx + 34, wy + 74, 56, 30);
        // Warm smoked body & highlight
        ctx.fillStyle = "#c84c5c";
        ctx.fillRect(wx + 38, wy + 74, 48, 29);
        ctx.fillRect(wx + 44, wy + 70, 36, 37);
        ctx.fillStyle = "#f498a2";
        ctx.fillRect(wx + 42, wy + 76, 16, 20);
        ctx.fillRect(wx + 46, wy + 73, 12, 8);
        ctx.fillStyle = "#f8d4d4";
        ctx.fillRect(wx + 40, wy + 78, 4, 16); // sliced fat ring
        // Tiny green parsley leaf
        ctx.fillStyle = "#5aa468";
        ctx.fillRect(wx + 32, wy + 104, 10, 5);
        ctx.fillRect(wx + 35, wy + 101, 5, 4);
      } else if (st.step === 1) {
        // Phishing hook dangling toward envelope
        ctx.fillStyle = "#f4eadc";
        ctx.fillRect(wx + 34, wy + 86, 68, 42);
        ctx.strokeStyle = "#e47a32";
        ctx.strokeRect(wx + 34.5, wy + 86.5, 67, 41);
        ctx.fillStyle = "#88d4e8";
        const hy = wy + 52 + Math.round(Math.sin(time * 3) * 4);
        ctx.fillRect(wx + 66, wy + 40, 2, hy - wy - 40);
        ctx.fillRect(wx + 62, hy, 8, 2);
        ctx.fillRect(wx + 62, hy - 6, 2, 6);
        drawPixelText(ctx, "b1eibe", wx + 46, wy + 102, "#c83842");
      } else {
        // Little orange desk flame + alarm bell
        const fl = Math.round(Math.sin(time * 12) * 3);
        ctx.fillStyle = "#f0683c";
        ctx.fillRect(wx + 48, wy + 68 - fl, 40, 44 + fl);
        ctx.fillStyle = "#ffd668";
        ctx.fillRect(wx + 58, wy + 80 - fl, 20, 32 + fl);
        ctx.fillStyle = "#6c5244";
        ctx.fillRect(wx + 32, wy + 112, 72, 12);
      }

      // Prompt lines + 2 interactive choice buttons
      if (st.step === 0) {
        drawPixelText(ctx, engine.t("bt_s_line1"), 168, 72, "#f4ecdc");
        drawPixelText(ctx, engine.t("bt_s_line2"), 168, 92, "#d0d8ec");
        mg_drawBtn(ctx, 168, 124, 256, 26, engine.t("bt_s_opt1"), api.isHover(168, 124, 256, 26), false, "#86f0b0");
        mg_drawBtn(ctx, 168, 158, 256, 26, engine.t("bt_s_opt2"), api.isHover(168, 158, 256, 26), false, "#e47a32");
      } else if (st.step === 1) {
        drawPixelText(ctx, engine.t("bt_p_from"), 168, 66, "#ff8878");
        drawPixelText(ctx, engine.t("bt_p_subj"), 168, 82, "#f4ecdc");
        drawPixelText(ctx, engine.t("bt_p_body"), 168, 98, "#b8c4da");
        mg_drawBtn(ctx, 168, 124, 256, 26, engine.t("bt_p_open"), api.isHover(168, 124, 256, 26), false, "#f06868");
        mg_drawBtn(ctx, 168, 158, 256, 26, engine.t("bt_p_rep"), api.isHover(168, 158, 256, 26), false, "#86f0b0");
      } else {
        const l1 = wrapText(engine.t("bt_f_line1"), 252, 1);
        for (let i = 0; i < l1.length; i++) drawPixelText(ctx, l1[i], 168, 74 + i * 12, "#f4ecdc");
        mg_drawBtn(ctx, 168, 124, 256, 26, engine.t("bt_f_opt1"), api.isHover(168, 124, 256, 26), false, "#e47a32");
        mg_drawBtn(ctx, 168, 158, 256, 26, engine.t("bt_f_opt2"), api.isHover(168, 158, 256, 26), false, "#86f0b0");
      }

      if (st.sparks.length > 0) mg_sparks(ctx, st.sparks, st.dt);
    },
  });
  return res || { done: false };
}
