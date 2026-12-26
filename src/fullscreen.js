// Sea Garden — 480x270 teljes képernyős interaktív közelik (zéró szöveg/akció ütközés!)
// Minden nem-exportált segédfüggvény/konstans fs_ előtagot kap a single-file IIFE miatt.
import { VW, VH, drawPixelText, measureText, wrapText } from "./engine.js";
import { isDraft } from "./text.js";
import { sound } from "./audio.js";

function fs_inRect(pt, x, y, w, h) {
  return pt && pt.x >= x && pt.x <= x + w && pt.y >= y && pt.y <= y + h;
}

function fs_drawSparks(ctx, list, dt) {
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
    ctx.fillRect(Math.floor(m.x), Math.floor(m.y), m.sz || 1, m.sz || 1);
    ctx.restore();
  }
}

function fs_drawButton(ctx, x, y, w, h, label, hover, active = false, accent = "#dfb864") {
  ctx.fillStyle = active ? "#38464c" : (hover ? "#2b3640" : "#1b242c");
  ctx.fillRect(x, y, w, h);
  ctx.strokeStyle = active || hover ? accent : "#566876";
  ctx.strokeRect(x + 0.5, y + 0.5, w - 1, h - 1);
  const tw = measureText(label);
  drawPixelText(ctx, label, x + Math.floor(w / 2 - tw / 2), y + Math.floor(h / 2 - 4), active || hover ? "#f8f0dc" : "#cad4d8");
}

function fs_drawPortraitBase(ctx, cx, cy, lighting) {
  // Dignified portrait used identically for Monday reflection & AI glam studio (strictly lighting/backdrop distance!)
  // Shoulders & dark blouse
  ctx.fillStyle = lighting.coat || "#2a3038";
  ctx.fillRect(cx - 28, cy + 28, 56, 44);
  ctx.fillStyle = lighting.shirt || "#4a5864";
  ctx.fillRect(cx - 12, cy + 28, 24, 44);
  // Hair back
  ctx.fillStyle = "#3a2824";
  ctx.fillRect(cx - 19, cy - 20, 38, 46);
  ctx.fillRect(cx - 21, cy - 10, 42, 34);
  // Neck
  ctx.fillStyle = lighting.skinDark || "#c4987e";
  ctx.fillRect(cx - 6, cy + 16, 12, 14);
  // Face oval
  ctx.fillStyle = lighting.skin || "#deb296";
  ctx.fillRect(cx - 14, cy - 14, 28, 30);
  ctx.fillRect(cx - 11, cy - 17, 22, 4);
  ctx.fillRect(cx - 11, cy + 15, 22, 4);
  // Side hair bangs
  ctx.fillStyle = "#48302a";
  ctx.fillRect(cx - 16, cy - 16, 10, 12);
  ctx.fillRect(cx + 6, cy - 16, 10, 10);
  ctx.fillRect(cx - 18, cy - 6, 4, 26);
  ctx.fillRect(cx + 14, cy - 6, 4, 26);
  if (lighting.rim) {
    ctx.fillStyle = lighting.rim;
    ctx.fillRect(cx - 14, cy - 14, 2, 26);
    ctx.fillRect(cx + 12, cy - 14, 2, 26);
    ctx.fillRect(cx - 18, cy - 16, 2, 12);
    ctx.fillRect(cx + 16, cy - 16, 2, 12);
  }
  // Eyes & brows
  ctx.fillStyle = "#382622";
  ctx.fillRect(cx - 9, cy - 4, 6, 1);
  ctx.fillRect(cx + 3, cy - 4, 6, 1);
  ctx.fillStyle = "#221c1e";
  ctx.fillRect(cx - 7, cy - 1, 3, 3);
  ctx.fillRect(cx + 4, cy - 1, 3, 3);
  if (lighting.eyeShine) {
    ctx.fillStyle = "#fffaf0";
    ctx.fillRect(cx - 6, cy - 1, 1, 1);
    ctx.fillRect(cx + 5, cy - 1, 1, 1);
  }
  // Nose shadow & calm mouth
  ctx.fillStyle = lighting.skinDark || "#b88a70";
  ctx.fillRect(cx - 1, cy + 3, 2, 4);
  ctx.fillStyle = lighting.lip || "#9e6a6a";
  ctx.fillRect(cx - 4, cy + 11, 8, 2);
}

// --- Core unobstructed 480x270 fullscreen runner ---
// Spatial bands:
//   y:   0..17  header bar + clickable [ Vissza ]
//   y:  18..215 interactive visual stage
//   y: 216..253 dedicated caption / dialogue strip (zero collision!)
//   y: 254..270 engine bottom hint bar
export async function runFullscreen(engine, cfg) {
  const prevHint = engine.hintKey;
  engine.clearBubbles();
  engine.fullscreenMode = true;
  engine.keepRoomBehind = cfg.keepRoomBehind !== false;
  engine.setHint(cfg.hintKey || "hint_fs_close");
  engine.input.clearEdges();

  const st = cfg.init ? cfg.init() : {};
  st._cap = null;
  st._done = false;
  st._allowBack = cfg.allowBack !== false;

  const backLabel = engine.opts.lang === "en" ? "Back" : "Vissza";
  const backW = Math.max(46, measureText(backLabel) + 16);
  const backX = VW - backW - 6;
  const backY = 2;
  const backH = 13;

  const api = {
    inRect: fs_inRect,
    setAllowBack(v) {
      st._allowBack = !!v;
    },
    say(speaker, textOrKey, opt = {}) {
      const isKey = opt.isKey !== false;
      const text = isKey ? engine.t(textOrKey) : textOrKey;
      const draft = opt.draft !== undefined ? opt.draft : (isKey ? isDraft(textOrKey) : false);
      st._cap = {
        speaker: speaker || "",
        speakerCol: opt.speakerCol || "#dfb864",
        text,
        col: opt.col || "#f2ecdc",
        draft,
        shown: opt.instant ? text.length : 0,
        lastSfx: 0,
      };
    },
    clearCaption() {
      st._cap = null;
    },
    close(val) {
      st._result = val;
      st._done = true;
    },
    isHover(x, y, w, h) {
      const hx = engine.input.hoverX;
      const hy = engine.input.hoverY;
      return hx >= x && hx <= x + w && hy >= y && hy <= y + h;
    },
  };

  if (cfg.onEnter) cfg.onEnter(st, api);

  const overlay = (ctx, time, phase) => {
    if (phase !== "fullscreen") return;

    // 1. Solid moody backdrop only if caller opts out of live room
    if (!engine.keepRoomBehind) {
      ctx.fillStyle = "#0c0c1e";
      ctx.fillRect(0, 0, VW, VH);
    }

    // 2. Main visual interactive stage (strictly inside y: 18..215)
    ctx.save();
    ctx.beginPath();
    ctx.rect(0, 18, VW, 198);
    ctx.clip();
    cfg.draw(ctx, time, st, api);
    ctx.restore();

    // 3. Header bar (y: 0..17)
    ctx.fillStyle = "rgba(14,16,32,0.88)";
    ctx.fillRect(0, 0, VW, 17);
    ctx.fillStyle = "#3c4664";
    ctx.fillRect(0, 17, VW, 1);
    const title = typeof cfg.title === "function" ? cfg.title(st) : cfg.title;
    drawPixelText(ctx, title || "", 8, 5, "#e6c478");
    if (st._allowBack) {
      fs_drawButton(ctx, backX, backY, backW, backH, backLabel, api.isHover(backX, backY, backW, backH));
    }

    // 4. Dedicated bottom caption / dialogue strip (y: 216..253)
    ctx.fillStyle = "rgba(14,16,32,0.88)";
    ctx.fillRect(0, 216, VW, 38);
    ctx.fillStyle = "#46506e";
    ctx.fillRect(0, 216, VW, 1);

    if (st._cap) {
      const cap = st._cap;
      if (cap.draft) {
        ctx.fillStyle = "#c9a65a";
        ctx.fillRect(VW - 8, 220, 2, 2);
      }
      const leftX = 12;
      const prefix = cap.speaker ? cap.speaker + ": " : "";
      const prefW = prefix ? measureText(prefix) : 0;
      if (prefix) {
        drawPixelText(ctx, prefix, leftX, 223, cap.speakerCol);
      }
      const maxW = VW - leftX - prefW - 18;
      const lines = wrapText(cap.text, Math.max(160, maxW), 1).slice(0, 2);
      let rem = Math.floor(cap.shown);
      for (let i = 0; i < lines.length; i++) {
        if (rem <= 0) break;
        const part = lines[i].slice(0, rem);
        drawPixelText(ctx, part, leftX + (i === 0 ? prefW : 0), 223 + i * 12, cap.col);
        rem -= lines[i].length + 1;
      }
    }
  };

  engine.overlays.push(overlay);

  while (!st._done) {
    const dt = await engine.nextFrame();
    if (engine.paused) continue;

    // Advance caption typewriter gently
    if (st._cap && st._cap.shown < st._cap.text.length) {
      const prev = Math.floor(st._cap.shown);
      st._cap.shown = Math.min(st._cap.text.length, st._cap.shown + dt * engine.textSpeed() * 1.15);
      const cur = Math.floor(st._cap.shown);
      if (cur - st._cap.lastSfx >= 4 && st._cap.text[cur - 1] !== " ") {
        st._cap.lastSfx = cur;
        sound.play("letter", { pitchMul: 1.04 });
      }
    }

    if (st._allowBack && engine.input.consumeBack()) {
      break;
    }

    const click = engine.input.consumeClick();
    if (click) engine.input.justAction = false;
    if (click && st._allowBack && fs_inRect(click, backX, backY, backW, backH)) {
      sound.play("click");
      break;
    }

    if (cfg.update) {
      await cfg.update(dt, st, api, click);
    }
  }

  engine.overlays = engine.overlays.filter((f) => f !== overlay);
  engine.fullscreenMode = false;
  engine.keepRoomBehind = false;
  engine.input.clearEdges();
  engine.setHint(prevHint);
  return st._result;
}

// =========================================================================
// 1. Lakás — POGGEL Medieval Cat T-Shirt Mockup + Live Stream Chat
// =========================================================================
const FS_SHIRT_SWATCHES = [
  { name: "charcoal", base: "#22262e", shade: "#181b22", hi: "#323844" },
  { name: "forest", base: "#284038", shade: "#1c2e28", hi: "#38564c" },
  { name: "burgundy", base: "#5a2832", shade: "#421c24", hi: "#723642" },
];
const FS_POGGEL_CHAT = [
  ["lovag_07", "5000 Ft · család!!", "#f0d46a", true],
  ["miau_hd", "a macskás póló zseni", "#e6b874", true],
  ["farkas_88", "ki rajzolta?? jöjjön chatre!", "#9ee4a8", true],
  ["poggel", "üdv a családban mindenkinek!", "#f0d46a", false],
  ["lilla_k", "vettem kettőt lol", "#e8a4bc", true],
  ["bori_99", "2. rész mikor??", "#b4c8e8", true],
];

function fs_drawGoldStar(ctx, x, y, col = "#f2cc58") {
  ctx.fillStyle = col;
  ctx.fillRect(x + 2, y, 1, 5);
  ctx.fillRect(x, y + 2, 5, 1);
  ctx.fillRect(x + 1, y + 1, 3, 3);
}

export async function openPoggelScreen(engine) {
  const isEn = engine.opts.lang === "en";
  engine.motifs.add("cat_sketch");
  const draftTarget = isEn ? "hey, I drew the cat…" : "sziasztok, én rajzoltam…";
  const lines = [
    ["Terrence", "l_cat_t", "#dfb864"],
    ["Bluem", "l_cat_b", "#b8d0dc"],
    ["Terrence", "l_cat_t2", "#dfb864"],
    ["Bluem", "l_cat_b2", "#b8d0dc"],
  ];
  await runFullscreen(engine, {
    title: "POGGEL · MERCH & CHAT",
    hintKey: "hint_fs_click",
    init: () => ({
      swatch: 0,
      chat: [FS_POGGEL_CHAT[0], FS_POGGEL_CHAT[1], FS_POGGEL_CHAT[2], FS_POGGEL_CHAT[3]],
      chatIdx: 4,
      chatTimer: 2.2,
      blinkT: 0,
      tootT: 0,
      lineIdx: 0,
      tagOpen: false,
      tagShake: 0,
      tagDelay: 0,
      draftMode: "idle", // "idle" | "typing" | "ready" | "pause" | "deleting"
      draftLen: 0,
      draftTimer: 0,
      sparks: [],
      dt: 0.016,
    }),
    onEnter: (_st, api) => {
      sound.play("mew");
      api.say(lines[0][0], lines[0][1], { speakerCol: lines[0][2] });
    },
    update: (dt, st, api, click) => {
      st.dt = dt;
      if (st.blinkT > 0) st.blinkT = Math.max(0, st.blinkT - dt);
      if (st.tootT > 0) st.tootT = Math.max(0, st.tootT - dt);
      if (st.tagShake > 0) st.tagShake = Math.max(0, st.tagShake - dt);
      if (st.tagDelay > 0) {
        st.tagDelay -= dt;
        if (st.tagDelay <= 0) {
          sound.play("clink");
          st.tagOpen = false;
        }
      }

      st.chatTimer -= dt;
      if (st.chatTimer <= 0) {
        st.chatTimer = 2.4;
        st.chat.push(FS_POGGEL_CHAT[st.chatIdx % FS_POGGEL_CHAT.length]);
        st.chatIdx++;
        if (st.chat.length > 4) st.chat.shift();
        sound.play("chatPop");
      }

      // Hesitant draft typing -> pause -> delete back to empty
      if (st.draftMode === "typing") {
        st.draftTimer += dt;
        if (st.draftTimer >= 0.055) {
          st.draftTimer = 0;
          st.draftLen = Math.min(draftTarget.length, st.draftLen + 1);
          sound.play("letter", { pitchMul: 1.08 });
          if (st.draftLen >= draftTarget.length) st.draftMode = "ready";
        }
      } else if (st.draftMode === "pause") {
        st.draftTimer += dt;
        if (st.draftTimer >= 0.35) {
          st.draftTimer = 0;
          st.draftMode = "deleting";
          sound.play("clink");
        }
      } else if (st.draftMode === "deleting") {
        st.draftTimer += dt;
        if (st.draftTimer >= 0.035) {
          st.draftTimer = 0;
          st.draftLen = Math.max(0, st.draftLen - 1);
          if (st.draftLen === 0) st.draftMode = "idle";
        }
      }

      if (click) {
        // Color swatches
        for (let i = 0; i < FS_SHIRT_SWATCHES.length; i++) {
          if (api.inRect(click, 74 + i * 28, 190, 20, 14)) {
            st.swatch = i;
            sound.play("tagFlip");
            return;
          }
        }
        // Trumpet hit box
        if (api.inRect(click, 134, 96, 46, 26)) {
          st.tootT = 0.55;
          sound.play("honk");
          for (let i = 0; i < 8; i++) {
            st.sparks.push({ x: 170, y: 108, vx: 18 + Math.random() * 24, vy: (Math.random() - 0.5) * 26, life: 0.65, maxLife: 0.65, col: "#f6d86c", sz: 2 });
          }
          return;
        }
        // Cat face hit box
        if (api.inRect(click, 78, 70, 58, 78)) {
          st.blinkT = 0.35;
          sound.play("mew");
          return;
        }
        // Inline membership bar "[ Belépés ]" / "[ Join ]"
        if (st.tagOpen && api.inRect(click, 392, 126, 68, 18)) {
          st.tagShake = 0.25;
          st.tagDelay = 0.28;
          return;
        }
        // Status row "[ Tag ]" / "[ Join ]" toggle button
        if (api.inRect(click, 416, 150, 46, 16)) {
          st.tagOpen = !st.tagOpen;
          sound.play("click");
          return;
        }
        // Chat input box
        if (api.inRect(click, 244, 174, 168, 24)) {
          if (st.draftMode === "idle") {
            st.draftMode = "typing";
            st.draftLen = 0;
            st.draftTimer = 0;
          } else if (st.draftMode === "ready") {
            st.draftMode = "pause";
            st.draftTimer = 0;
          }
          return;
        }
        // Chat "[ Küldés ]" / "[ Send ]" button
        if (api.inRect(click, 416, 174, 46, 24)) {
          if (st.draftLen > 0) {
            st.draftMode = "pause";
            st.draftTimer = 0;
          } else {
            sound.play("clink");
          }
          return;
        }
        // Cycle boyfriend/girlfriend dialogue on caption strip / elsewhere
        st.lineIdx = (st.lineIdx + 1) % lines.length;
        api.say(lines[st.lineIdx][0], lines[st.lineIdx][1], { speakerCol: lines[st.lineIdx][2] });
      } else if (engine.input.consumeAction()) {
        st.lineIdx = (st.lineIdx + 1) % lines.length;
        api.say(lines[st.lineIdx][0], lines[st.lineIdx][1], { speakerCol: lines[st.lineIdx][2] });
      }
    },
    draw: (ctx, time, st, api) => {
      const sw = FS_SHIRT_SWATCHES[st.swatch];
      // Left panel background
      ctx.fillStyle = "#161e26";
      ctx.fillRect(14, 24, 214, 186);
      ctx.strokeStyle = "#3a4a58";
      ctx.strokeRect(14.5, 24.5, 213, 185);

      // T-shirt silhouette
      ctx.fillStyle = sw.shade;
      ctx.fillRect(58, 36, 126, 146);
      ctx.fillRect(28, 42, 34, 48);
      ctx.fillRect(180, 42, 34, 48);
      ctx.fillStyle = sw.base;
      ctx.fillRect(62, 38, 118, 140);
      ctx.fillRect(32, 44, 32, 42);
      ctx.fillRect(178, 44, 32, 42);
      // Collar
      ctx.fillStyle = "#0e141a";
      ctx.fillRect(98, 34, 46, 10);
      ctx.fillStyle = sw.hi;
      ctx.fillRect(96, 44, 50, 2);

      // Printed parchment medieval card on shirt
      const px = 76, py = 60, pw = 90, ph = 98;
      ctx.fillStyle = "#e6d6b0";
      ctx.fillRect(px, py, pw, ph);
      ctx.strokeStyle = "#984446";
      ctx.strokeRect(px + 2.5, py + 2.5, pw - 5, ph - 5);

      // Grumpy cat in royal cloak
      ctx.fillStyle = "#7a2c34";
      ctx.fillRect(px + 20, py + 52, 44, 30);
      ctx.fillStyle = "#d8c492";
      ctx.fillRect(px + 20, py + 52, 44, 4);
      ctx.fillStyle = "#544c54";
      ctx.fillRect(px + 24, py + 32, 34, 24);
      ctx.fillRect(px + 22, py + 22, 9, 10);
      ctx.fillRect(px + 51, py + 22, 9, 10);
      ctx.fillStyle = "#b8787c";
      ctx.fillRect(px + 25, py + 25, 4, 5);
      ctx.fillRect(px + 53, py + 25, 4, 5);
      // Crooked golden crown
      ctx.fillStyle = "#e2b242";
      ctx.fillRect(px + 31, py + 14, 20, 8);
      ctx.fillRect(px + 31, py + 10, 4, 4);
      ctx.fillRect(px + 39, py + 8, 4, 6);
      ctx.fillRect(px + 47, py + 11, 4, 3);
      ctx.fillStyle = "#c8464c";
      ctx.fillRect(px + 40, py + 17, 2, 2);
      // Eyes (wider when clicked)
      const eh = st.blinkT > 0 ? 7 : 5;
      ctx.fillStyle = "#f8e06c";
      ctx.fillRect(px + 29, py + 37, 8, eh);
      ctx.fillRect(px + 45, py + 37, 8, eh);
      ctx.fillStyle = "#1c181e";
      ctx.fillRect(px + 32, py + 39, 3, 3);
      ctx.fillRect(px + 48, py + 39, 3, 3);
      ctx.fillRect(px + 39, py + 45, 4, 3);
      ctx.fillRect(px + 36, py + 49, 10, 1);

      // Brass trumpet
      const txOff = st.tootT > 0 ? 2 : 0;
      ctx.fillStyle = "#d8a63c";
      ctx.fillRect(px + 52, py + 46, 26 + txOff, 4);
      ctx.fillRect(px + 76 + txOff, py + 41, 8, 14);
      ctx.fillStyle = "#f8dc7c";
      ctx.fillRect(px + 54, py + 47, 20 + txOff, 1);
      const lbl = "POGGEL";
      drawPixelText(ctx, lbl, px + Math.floor(pw / 2 - measureText(lbl) / 2), py + ph - 12, "#382a24");

      // Color swatches
      for (let i = 0; i < FS_SHIRT_SWATCHES.length; i++) {
        const sx = 74 + i * 28;
        ctx.fillStyle = FS_SHIRT_SWATCHES[i].base;
        ctx.fillRect(sx, 190, 20, 14);
        ctx.strokeStyle = st.swatch === i ? "#f2d896" : "#566470";
        ctx.strokeRect(sx + 0.5, 190.5, 19, 13);
      }

      // Right panel: Live stream chat ("család") + Bluem silent-lurker footer
      ctx.fillStyle = "#11161e";
      ctx.fillRect(238, 24, 228, 186);
      ctx.strokeStyle = "#3a4a58";
      ctx.strokeRect(238.5, 24.5, 227, 185);
      ctx.fillStyle = "#1e2632";
      ctx.fillRect(239, 25, 226, 18);
      ctx.fillStyle = "#d84c54";
      ctx.fillRect(247, 31, 5, 5);
      drawPixelText(ctx, "POGGEL LIVE · 1.4k", 256, 30, "#eae4d4");

      // Compact golden donor banner (y: 44..58)
      ctx.fillStyle = "#2b2416";
      ctx.fillRect(242, 44, 220, 14);
      ctx.strokeStyle = "#8a6d32";
      ctx.strokeRect(242.5, 44.5, 219, 13);
      fs_drawGoldStar(ctx, 248, 48, "#f2cc58");
      drawPixelText(ctx, "lovag_07 · 5000 Ft", 258, 48, "#f6d882");

      // Capped 4-line chat stream (y: 62..144) — zero overlap with viewer bar
      let cy = 65;
      for (const [user, msg, ucol, badge] of st.chat) {
        let tx = 245;
        if (badge) {
          fs_drawGoldStar(ctx, tx, cy + 1, "#e8c252");
          tx += 8;
        }
        const uStr = user + ": ";
        drawPixelText(ctx, uStr, tx, cy, ucol);
        const remW = 460 - (tx + measureText(uStr));
        const clip = wrapText(msg, Math.max(40, remW), 1)[0] || "";
        drawPixelText(ctx, clip, tx + measureText(uStr), cy, "#dce2e6");
        cy += 19;
      }

      // Optional inline membership bar overlay when "[ Tag ]" clicked
      if (st.tagOpen) {
        const shakeX = st.tagShake > 0 ? (Math.floor(time * 40) % 2 === 0 ? -1 : 1) : 0;
        ctx.fillStyle = "#1c242c";
        ctx.fillRect(242, 122, 220, 26);
        ctx.strokeStyle = "#8a6d32";
        ctx.strokeRect(242.5, 122.5, 219, 25);
        drawPixelText(ctx, isEn ? "Family · 1490 Ft/mo" : "Család · 1490 Ft/hó", 248, 132, "#cfd4d6");
        fs_drawButton(
          ctx, 392 + shakeX, 126, 66, 18,
          isEn ? "Join" : "Belépés",
          api.isHover(392, 126, 66, 18),
          false,
          "#9c8856"
        );
      }

      // Divider above Bluem's silent-lurker status + input
      ctx.fillStyle = "#2b3642";
      ctx.fillRect(242, 148, 220, 1);

      // Status row (y: 152): muted dash + 0 Ft / 0 üzenet + [ Tag ]
      drawPixelText(ctx, isEn ? "— bluem · 0 Ft · 0 msgs" : "— bluem · 0 Ft · 0 üzenet", 245, 155, "#849098");
      fs_drawButton(
        ctx, 416, 151, 46, 16,
        isEn ? "Join" : "Tag",
        api.isHover(416, 151, 46, 16),
        st.tagOpen,
        "#8a98a2"
      );

      // Hesitant draft input box (y: 174..198) + muted [ Küldés ]
      const hovIn = api.isHover(244, 174, 168, 24);
      ctx.fillStyle = "#0b1016";
      ctx.fillRect(244, 174, 168, 24);
      ctx.strokeStyle = st.draftLen > 0 ? "#8a98a2" : (hovIn ? "#647684" : "#3a4854");
      ctx.strokeRect(244.5, 174.5, 167, 23);
      if (st.draftLen > 0) {
        const shown = draftTarget.slice(0, st.draftLen);
        drawPixelText(ctx, shown, 250, 182, "#cad2d8");
        if (Math.floor(time * 2.5) % 2 === 0) {
          ctx.fillStyle = "#cad2d8";
          ctx.fillRect(251 + measureText(shown), 181, 1, 9);
        }
      } else {
        drawPixelText(ctx, isEn ? "Type in chat…" : "Írj a chatbe…", 250, 182, "#56626c");
        if (hovIn && Math.floor(time * 2.5) % 2 === 0) {
          ctx.fillStyle = "#6e7c86";
          ctx.fillRect(249, 181, 1, 9);
        }
      }
      fs_drawButton(
        ctx, 416, 174, 46, 24,
        isEn ? "Send" : "Küldés",
        api.isHover(416, 174, 46, 24),
        false,
        "#687882"
      );

      if (st.sparks.length > 0) fs_drawSparks(ctx, st.sparks, st.dt);
    },
  });
}

// =========================================================================
// 1b. Lakás — Cold-Blue Morning Work Phone (INC-4082, Resignation Draft, Mom)
// =========================================================================
export async function openWorkPhoneScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: engine.t("l_phone_title"),
    hintKey: "hint_fs_click",
    init: () => ({ open: -1, sendShake: 0 }),
    update: (dt, st, api, click) => {
      if (st.sendShake > 0) st.sendShake = Math.max(0, st.sendShake - dt);
      if (click) {
        // Card 0: On-call INC-4082
        if (api.inRect(click, 128, 52, 224, 40)) {
          st.open = st.open === 0 ? -1 : 0;
          sound.play("click");
          return;
        }
        // Send button inside expanded draft card
        if (st.open === 1 && api.inRect(click, 288, 128, 56, 17)) {
          st.sendShake = 0.25;
          sound.play("clink");
          return;
        }
        // Card 1: Drafts · Resignation
        if (api.inRect(click, 128, 98, 224, st.open === 1 ? 52 : 38)) {
          st.open = st.open === 1 ? -1 : 1;
          sound.play("click");
          return;
        }
        // Card 2: Mom · 1 unread
        const c2y = st.open === 1 ? 156 : 144;
        if (api.inRect(click, 128, c2y, 224, 42)) {
          st.open = st.open === 2 ? -1 : 2;
          sound.play("click");
          return;
        }
      } else if (engine.input.consumeAction()) {
        st.open = (st.open + 2) % 4 - 1;
        sound.play("click");
      }
    },
    draw: (ctx, time, st, api) => {
      // Centered dark smartphone bezel (x: 112..368, y: 24..208)
      ctx.fillStyle = "#161d24";
      ctx.fillRect(112, 24, 256, 184);
      ctx.strokeStyle = "#4d6172";
      ctx.strokeRect(112.5, 24.5, 255, 183);
      ctx.fillStyle = "#0e151d";
      ctx.fillRect(120, 32, 240, 168);
      // Speaker notch & cold blue status bar
      ctx.fillStyle = "#2b3844";
      ctx.fillRect(220, 27, 40, 3);
      ctx.fillStyle = "#182430";
      ctx.fillRect(120, 32, 240, 15);
      drawPixelText(ctx, "07:12", 128, 36, "#9ab6cc");
      drawPixelText(ctx, "4G", 340, 36, "#7e98ac");
      ctx.fillStyle = "#62a8d8";
      ctx.fillRect(326, 38, 6, 4);

      // Card 0: ÜGYELET 23:14 · INC-4082
      const h0 = api.isHover(128, 52, 224, 40);
      ctx.fillStyle = st.open === 0 ? "#242a34" : (h0 ? "#1c242e" : "#151d26");
      ctx.fillRect(128, 52, 224, 40);
      ctx.strokeStyle = st.open === 0 ? "#d88a54" : "#3a4c5c";
      ctx.strokeRect(128.5, 52.5, 223, 39);
      ctx.fillStyle = "#e0645c";
      ctx.fillRect(136, 61, 5, 5);
      drawPixelText(ctx, engine.t("l_phone_p1"), 146, 59, "#e8d6c4");
      drawPixelText(ctx, st.open === 0 ? "inc_tool.html · datum · 00:48" : engine.t("l_phone_p1_sub"), 146, 74, st.open === 0 ? "#9ec4d8" : "#8094a4");

      // Card 1: Piszkozatok · Felmondás
      const c1h = st.open === 1 ? 52 : 38;
      const h1 = api.isHover(128, 98, 224, c1h);
      ctx.fillStyle = st.open === 1 ? "#202832" : (h1 ? "#1c242e" : "#151d26");
      ctx.fillRect(128, 98, 224, c1h);
      ctx.strokeStyle = st.open === 1 ? "#8a9aa8" : "#3a4c5c";
      ctx.strokeRect(128.5, 98.5, 223, c1h - 1);
      drawPixelText(ctx, engine.t("l_phone_draft_subj"), 138, 106, "#c6d0d6");
      if (st.open === 1) {
        drawPixelText(ctx, engine.t("l_phone_draft_body"), 138, 120, "#7c8a96");
        const shakeX = st.sendShake > 0 ? (Math.floor(time * 42) % 2 === 0 ? -2 : 2) : 0;
        fs_drawButton(
          ctx, 288 + shakeX, 128, 56, 17,
          engine.t("l_phone_send"),
          api.isHover(288, 128, 56, 17),
          false,
          "#5a6874"
        );
      } else {
        drawPixelText(ctx, "…", 138, 120, "#5e6c78");
      }

      // Card 2: Anyu · 1 olvasatlan
      const c2y = st.open === 1 ? 156 : 144;
      const h2 = api.isHover(128, c2y, 224, 42);
      ctx.fillStyle = st.open === 2 ? "#222934" : (h2 ? "#1c242e" : "#151d26");
      ctx.fillRect(128, c2y, 224, 42);
      ctx.strokeStyle = st.open === 2 ? "#7aa4c8" : "#3a4c5c";
      ctx.strokeRect(128.5, c2y + 0.5, 223, 41);
      if (st.open !== 2) {
        ctx.fillStyle = "#68b0e2";
        ctx.fillRect(136, c2y + 11, 5, 5);
      }
      drawPixelText(ctx, engine.t("l_phone_mom"), 146, c2y + 8, "#d4e2ee");
      if (st.open === 2) {
        drawPixelText(ctx, engine.t("l_phone_mom_msg"), 138, c2y + 24, "#94a8b8");
      }
    },
  });
}

// =========================================================================
// 2. Lakás — Playable 1-Octave Dusty Upright Piano
// =========================================================================
const FS_WHITE_KEYS = [
  { note: "C", key: "1", code: "Digit1", alt: "KeyA", freq: 261.63 },
  { note: "D", key: "2", code: "Digit2", alt: "KeyS", freq: 293.66 },
  { note: "E", key: "3", code: "Digit3", alt: "KeyD", freq: 329.63 },
  { note: "F", key: "4", code: "Digit4", alt: "KeyF", freq: 349.23 },
  { note: "G", key: "5", code: "Digit5", alt: "KeyG", freq: 392.00 },
  { note: "A", key: "6", code: "Digit6", alt: "KeyH", freq: 440.00 },
  { note: "B", key: "7", code: "Digit7", alt: "KeyJ", freq: 493.88 },
  { note: "C", key: "8", code: "Digit8", alt: "KeyK", freq: 523.25 },
];
const FS_BLACK_KEYS = [
  { after: 0, freq: 277.18 },
  { after: 1, freq: 311.13 },
  { after: 3, freq: 369.99 },
  { after: 4, freq: 415.30 },
  { after: 5, freq: 466.16 },
];

const FS_GUIDE_SEQ = [0, 2, 4, 5]; // C - E - G - A

export async function openPianoScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "PIANO · SILENT 7 YEARS" : "ZONGORA · 7 ÉVE CSENDBEN",
    hintKey: "hint_fs_piano",
    init: () => ({
      hits: 0,
      awake: false,
      melodyIdx: 0,
      melodyDone: false,
      activeWhite: -1,
      activeBlack: -1,
      activeT: 0,
      sparks: [],
      dt: 0.016,
      dustAlpha: 0.72,
    }),
    update: (dt, st, api, click) => {
      st.dt = dt;
      if (st.activeT > 0) {
        st.activeT -= dt;
        if (st.activeT <= 0) {
          st.activeWhite = -1;
          st.activeBlack = -1;
        }
      }

      const pressNote = (freq, px, whiteIdx, blackIdx) => {
        st.hits++;
        st.activeWhite = whiteIdx;
        st.activeBlack = blackIdx;
        st.activeT = 0.22;
        if (st.hits <= 2) {
          sound.play("knock");
          st.dustAlpha = Math.max(0.25, st.dustAlpha - 0.16);
          engine.shake(1.2, 0.06);
          for (let i = 0; i < 12; i++) {
            st.sparks.push({
              x: px + (Math.random() - 0.5) * 32,
              y: 120 + (Math.random() - 0.5) * 20,
              vx: (Math.random() - 0.5) * 18,
              vy: -16 - Math.random() * 14,
              life: 0.9,
              maxLife: 0.9,
              col: "#e8dcc4",
              sz: 2,
            });
          }
        } else {
          if (!st.awake) {
            st.awake = true;
            st.dustAlpha = 0.08;
            engine.motifs.add("piano");
          }
          sound.play("pianoNote", { freq });
          let matched = false;
          if (!st.melodyDone && whiteIdx === FS_GUIDE_SEQ[st.melodyIdx]) {
            matched = true;
            st.melodyIdx++;
            if (st.melodyIdx >= FS_GUIDE_SEQ.length) {
              st.melodyDone = true;
              sound.play("chord");
              sound.play("combo");
              engine.flash("#fff4d0", 0.24, 0.22);
              api.say("Terrence", "l_piano_t");
              for (let i = 0; i < 24; i++) {
                st.sparks.push({
                  x: 80 + Math.random() * 320,
                  y: 94 + (Math.random() - 0.5) * 16,
                  vx: (Math.random() - 0.5) * 44,
                  vy: -28 - Math.random() * 32,
                  life: 1.05,
                  maxLife: 1.05,
                  col: i % 2 === 0 ? "#ffe28a" : "#ffffff",
                  sz: i % 3 === 0 ? 3 : 2,
                });
              }
            }
          }
          for (let i = 0; i < (matched ? 14 : 8); i++) {
            st.sparks.push({
              x: px + (Math.random() - 0.5) * 20,
              y: 96,
              vx: (Math.random() - 0.5) * 26,
              vy: -24 - Math.random() * 20,
              life: 0.85,
              maxLife: 0.85,
              col: matched ? (i % 2 === 0 ? "#ffe28a" : "#fff8e0") : (i % 2 === 0 ? "#f8da84" : "#fff4ce"),
              sz: i % 3 === 0 ? 2 : 1,
            });
          }
        }
      };

      const kx0 = 56, kw = 46;
      const codes = engine.input.consumeKeyCodes();
      for (const c of codes) {
        const wi = FS_WHITE_KEYS.findIndex((k) => k.code === c || k.alt === c);
        if (wi >= 0) {
          pressNote(FS_WHITE_KEYS[wi].freq, kx0 + wi * kw + kw / 2, wi, -1);
          return;
        }
      }

      if (click) {
        // Check black keys first
        for (let i = 0; i < FS_BLACK_KEYS.length; i++) {
          const bx = kx0 + (FS_BLACK_KEYS[i].after + 1) * kw - 13;
          if (api.inRect(click, bx, 64, 26, 86)) {
            pressNote(FS_BLACK_KEYS[i].freq, bx + 13, -1, i);
            return;
          }
        }
        // Check white keys
        for (let i = 0; i < FS_WHITE_KEYS.length; i++) {
          const wx = kx0 + i * kw;
          if (api.inRect(click, wx, 64, kw - 2, 140)) {
            pressNote(FS_WHITE_KEYS[i].freq, wx + kw / 2, i, -1);
            return;
          }
        }
      }
    },
    draw: (ctx, time, st) => {
      // Mahogany piano fallboard
      ctx.fillStyle = "#3a2218";
      ctx.fillRect(42, 24, 396, 40);
      ctx.fillStyle = "#563222";
      ctx.fillRect(46, 28, 388, 12);
      ctx.fillStyle = "#26140e";
      ctx.fillRect(42, 58, 396, 6);
      // Brass emblem & hinges
      ctx.fillStyle = "#c8a048";
      ctx.fillRect(216, 42, 48, 4);
      ctx.fillRect(88, 56, 18, 4);
      ctx.fillRect(374, 56, 18, 4);

      // Subtle 4-note guide progress lamps on fallboard
      for (let i = 0; i < FS_GUIDE_SEQ.length; i++) {
        const lx = 212 + i * 16;
        ctx.fillStyle = i < st.melodyIdx ? "#f8d86c" : "#261812";
        ctx.fillRect(lx, 32, 8, 5);
        ctx.strokeStyle = i < st.melodyIdx ? "#fff2c0" : "#6c4832";
        ctx.strokeRect(lx + 0.5, 32.5, 7, 4);
      }

      // Red felt strip above keys
      ctx.fillStyle = "#7a242c";
      ctx.fillRect(54, 62, 372, 4);

      const kx0 = 56, kw = 46;
      // Side cheeks
      ctx.fillStyle = "#2c1812";
      ctx.fillRect(42, 64, 14, 144);
      ctx.fillRect(424, 64, 14, 144);
      ctx.fillRect(42, 204, 396, 8);

      const guideTarget = !st.melodyDone ? FS_GUIDE_SEQ[st.melodyIdx] : -1;

      // White keys
      for (let i = 0; i < FS_WHITE_KEYS.length; i++) {
        const wx = kx0 + i * kw;
        const down = st.activeWhite === i;
        const isGuide = i === guideTarget;
        ctx.fillStyle = down ? "#dcd0b0" : (isGuide ? "#faf0d4" : "#f2ead6");
        ctx.fillRect(wx, 66 + (down ? 3 : 0), kw - 2, 138 - (down ? 3 : 0));
        ctx.fillStyle = down ? "#b8aa88" : (isGuide ? "#e6ca7a" : "#d0c4a8");
        ctx.fillRect(wx, 196, kw - 2, 8);
        if (isGuide) {
          const pulse = 0.55 + 0.45 * Math.sin(time * 5.4);
          ctx.save();
          ctx.globalAlpha = pulse;
          ctx.fillStyle = "#f2c64c";
          ctx.fillRect(wx + 18, 152 + (down ? 2 : 0), 8, 8);
          ctx.fillStyle = "#fff8dc";
          ctx.fillRect(wx + 20, 154 + (down ? 2 : 0), 4, 4);
          ctx.restore();
        }
        ctx.fillStyle = "#5c5448";
        drawPixelText(ctx, FS_WHITE_KEYS[i].key, wx + 19, 178 + (down ? 2 : 0), isGuide ? "#5c4214" : "#787066");
        drawPixelText(ctx, FS_WHITE_KEYS[i].note, wx + 19, 166 + (down ? 2 : 0), isGuide ? "#9a6c1c" : "#a89e8c");
      }

      // Black keys
      for (let i = 0; i < FS_BLACK_KEYS.length; i++) {
        const bx = kx0 + (FS_BLACK_KEYS[i].after + 1) * kw - 13;
        const down = st.activeBlack === i;
        ctx.fillStyle = down ? "#2e323c" : "#181a20";
        ctx.fillRect(bx, 66 + (down ? 3 : 0), 26, 84 - (down ? 3 : 0));
        ctx.fillStyle = down ? "#444854" : "#343640";
        ctx.fillRect(bx + 3, 68 + (down ? 3 : 0), 6, 70);
      }

      // Subtle resting dust veil across keys
      if (st.dustAlpha > 0.05) {
        ctx.save();
        ctx.globalAlpha = st.dustAlpha * 0.45;
        ctx.fillStyle = "#c8c0b4";
        for (let i = 0; i < 42; i++) {
          ctx.fillRect(62 + (i * 29) % 356, 78 + (i * 47) % 108, i % 3 === 0 ? 3 : 1, 1);
        }
        ctx.restore();
      }

      if (st.sparks.length > 0) fs_drawSparks(ctx, st.sparks, st.dt);
    },
  });
}

// =========================================================================
// 3. Lakás — Expired 2009 Driver's License
// =========================================================================
export async function openJogsiScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "DRIVER'S LICENSE" : "VEZETŐI ENGEDÉLY",
    hintKey: "hint_fs_click",
    init: () => ({ glint: 0 }),
    onEnter: (_st, api) => {
      sound.play("tagFlip");
      api.say("Bluem", "l_jogsi_b", { speakerCol: "#b8d0dc" });
    },
    update: (dt, st, _api, click) => {
      if (st.glint > 0) st.glint = Math.max(0, st.glint - dt * 1.4);
      if (click || engine.input.consumeAction()) {
        st.glint = 1.0;
        sound.play("clink");
      }
    },
    draw: (ctx, time, st) => {
      // Subtle translucent vignette around laminated card (room remains visible behind)
      ctx.fillStyle = "rgba(12,14,26,0.22)";
      ctx.fillRect(0, 18, VW, 198);
      // Drop shadow
      ctx.fillStyle = "rgba(0,0,0,0.45)";
      ctx.fillRect(116, 46, 256, 152);
      // Pale-pink laminated Hungarian card
      const cx = 112, cy = 42, cw = 256, ch = 152;
      ctx.fillStyle = "#e8cfd2";
      ctx.fillRect(cx, cy, cw, ch);
      ctx.fillStyle = "#d8b8be";
      ctx.fillRect(cx + 2, cy + 2, cw - 4, 24);
      ctx.strokeStyle = "#8e6c72";
      ctx.strokeRect(cx + 0.5, cy + 0.5, cw - 1, ch - 1);

      // EU-like muted blue badge
      ctx.fillStyle = "#2c4c8e";
      ctx.fillRect(cx + 12, cy + 6, 24, 16);
      drawPixelText(ctx, "H", cx + 22, cy + 11, "#f2eee0");
      drawPixelText(ctx, isEn ? "DRIVER'S LICENSE" : "VEZETŐI ENGEDÉLY", cx + 48, cy + 11, "#442830");

      // Tiny portrait frame
      ctx.fillStyle = "#c8d0d6";
      ctx.fillRect(cx + 16, cy + 38, 54, 72);
      ctx.strokeStyle = "#6e5c62";
      ctx.strokeRect(cx + 16.5, cy + 38.5, 53, 71);
      // Simplified pixel bust
      ctx.fillStyle = "#3c463c";
      ctx.fillRect(cx + 24, cy + 84, 38, 24);
      ctx.fillStyle = "#7a3c2a";
      ctx.fillRect(cx + 29, cy + 48, 28, 36);
      ctx.fillStyle = "#dcb294";
      ctx.fillRect(cx + 33, cy + 54, 20, 22);
      ctx.fillStyle = "#241c1a";
      ctx.fillRect(cx + 37, cy + 62, 2, 2);
      ctx.fillRect(cx + 46, cy + 62, 2, 2);

      // Details
      drawPixelText(ctx, "BLUEM", cx + 84, cy + 42, "#2c2226");
      drawPixelText(ctx, "KAT: B", cx + 84, cy + 58, "#4a383e");
      ctx.fillStyle = "#c4a8ae";
      ctx.fillRect(cx + 84, cy + 72, 118, 2);
      ctx.fillRect(cx + 84, cy + 82, 88, 2);

      // Prominent expired date stamp!
      ctx.fillStyle = "#f4e6e6";
      ctx.fillRect(cx + 80, cy + 100, 158, 26);
      ctx.strokeStyle = "#a83840";
      ctx.strokeRect(cx + 80.5, cy + 100.5, 157, 25);
      drawPixelText(ctx, isEn ? "EXP: 2009.06.14" : "ÉRVÉNYES: 2009.06.14", cx + 88, cy + 110, "#9e262e");

      // Hologram stripe
      const hx = cx + 16 + Math.floor((Math.sin(time * 1.4) * 0.5 + 0.5) * 180);
      ctx.save();
      ctx.globalAlpha = st.glint > 0 ? 0.55 : 0.22;
      ctx.fillStyle = st.glint > 0 ? "#8ef6ea" : "#b8e6f0";
      ctx.fillRect(hx, cy + 28, 18, ch - 30);
      ctx.restore();
    },
  });
}

// =========================================================================
// 4. Utca — BOMIDO ↔ 1988 FLIDA Myopia Focus Tuner
// =========================================================================
export async function openBomidoFocusScreen(engine) {
  const isEn = engine.opts.lang === "en";
  sound.play("focus");
  await runFullscreen(engine, {
    title: isEn ? "BOMIDO · RAINY WINDOW" : "BOMIDO · KIRAKAT",
    hintKey: "hint_fs_focus",
    init: () => ({
      focus: 0.42, // 0 = rain on glass, 0.45 = BOMIDO, 1.0 = 1988 FLIDA echo
      dragging: false,
      recorded: false,
      switchedMall: false,
      lockT: 0,
      locked: false,
    }),
    update: (dt, st, api, click) => {
      const dir = engine.input.dir();
      if (dir !== 0) {
        st.focus = Math.max(0, Math.min(1, st.focus + dir * 0.028));
      }
      if (click && click.y >= 184 && click.y <= 212 && click.x >= 52 && click.x <= 428) {
        st.focus = Math.max(0, Math.min(1, (click.x - 52) / 376));
      } else if (engine.input.pointerDown && engine.input.hoverY >= 182 && engine.input.hoverY <= 214) {
        st.focus = Math.max(0, Math.min(1, (engine.input.hoverX - 52) / 376));
      } else if (engine.input.consumeAction()) {
        st.focus = st.focus < 0.72 ? 0.92 : 0.42;
        sound.play("focus");
      }

      if (st.focus >= 0.74 && !st.switchedMall) {
        st.switchedMall = true;
        sound.setAmbient("mall");
        sound.play("focus");
      } else if (st.focus < 0.62 && st.switchedMall) {
        st.switchedMall = false;
        sound.setAmbient("rain");
      }
      if (st.focus >= 0.84) {
        if (!st.locked) {
          st.lockT = Math.min(0.6, st.lockT + dt);
          if (st.lockT >= 0.6) {
            st.locked = true;
            st.recorded = true;
            engine.motifs.add("glass_echo");
            sound.play("combo");
            engine.flash("#ffeec0", 0.22, 0.18);
            engine.shake(1.2, 0.08);
          }
        }
      } else {
        st.lockT = Math.max(0, st.lockT - dt * 1.4);
      }
      if (st.focus >= 0.78 && !st.recorded) {
        st.recorded = true;
        engine.motifs.add("glass_echo");
      }
      if (st.focus < 0.28) api.say("", "…", { isKey: false, draft: false, col: "#9cb6c8" });
      else if (st.focus < 0.68) api.say("", "BOMIDO · 2026", { isKey: false, draft: false, col: "#d2dce0" });
      else api.say("", "FLIDA · OBERPULLENDORF, 1988", { isKey: false, draft: false, col: "#f2d688" });
    },
    draw: (ctx, time, st) => {
      const gx = 20, gy = 22, gw = 440, gh = 160;
      ctx.save();
      ctx.beginPath();
      ctx.rect(gx, gy, gw, gh);
      ctx.clip();

      // Layer A: Modern BOMIDO window crop
      ctx.fillStyle = "#162028";
      ctx.fillRect(gx, gy, gw, gh);
      const bomAlpha = Math.max(0, Math.min(1, 1 - Math.max(0, st.focus - 0.45) / 0.45));
      if (bomAlpha > 0.02 && engine.assets.utca_plaza) {
        ctx.save();
        ctx.globalAlpha = bomAlpha;
        ctx.drawImage(engine.assets.utca_plaza, 148, 128, 184, 98, gx, gy, gw, gh);
        ctx.restore();
      }

      // Layer B: Warm 1988 FLIDA interior + scaled-up waving child Bluem & Mom!
      const fliAlpha = Math.max(0, Math.min(1, (st.focus - 0.48) / 0.40));
      if (fliAlpha > 0.02 && engine.assets.utca_flida_echo) {
        ctx.save();
        ctx.globalAlpha = fliAlpha;
        ctx.drawImage(engine.assets.utca_flida_echo, 0, 0, 138, 78, gx, gy, gw, gh);
        // Subtle warm golden tint
        ctx.fillStyle = "rgba(248,204,122,0.12)";
        ctx.fillRect(gx, gy, gw, gh);
        // Mom silhouette standing quietly beside 4yo Bluem
        if (engine.assets.anyu) {
          ctx.imageSmoothingEnabled = false;
          ctx.drawImage(engine.assets.anyu, 0, 0, 36, 64, 236, 56, 72, 128);
        }
        // Child Bluem in vivid red dress waving gently
        if (engine.assets.bluem_ovis) {
          const waveUp = Math.sin(time * 5.2) > 0;
          ctx.drawImage(engine.assets.bluem_ovis, 0, 0, 28, 44, 174, 94, 56, 88);
          if (waveUp) {
            ctx.fillStyle = "#e8c49c";
            ctx.fillRect(222, 124, 6, 8);
            ctx.fillRect(226, 118, 5, 8);
          }
        }
        ctx.restore();
      }

      // Layer C: Raindrops crisp at near focus (0..0.35), softened at deep focus
      const rainSharp = Math.max(0.18, 1 - st.focus * 0.8);
      ctx.save();
      ctx.globalAlpha = rainSharp * 0.72;
      for (let i = 0; i < 42; i++) {
        const rx = gx + ((i * 53 + Math.sin(time * 0.5 + i) * 6) % gw);
        const ry = gy + (((i * 37) + time * (26 + (i % 5) * 14)) % gh);
        ctx.fillStyle = i % 3 === 0 ? "#d8edf6" : "#8fb0c4";
        ctx.fillRect(Math.floor(rx), Math.floor(ry), i % 4 === 0 ? 2 : 1, 3 + (i % 4) * 2);
      }
      ctx.restore();

      // Bokeh glare circles strongest when out-of-focus
      const bokeh = Math.max(0, 0.42 - st.focus) * 1.4;
      if (bokeh > 0.04) {
        ctx.save();
        ctx.globalAlpha = Math.min(0.45, bokeh);
        ctx.fillStyle = "#f2c66a";
        ctx.fillRect(88, 64, 34, 34);
        ctx.fillStyle = "#62d4dc";
        ctx.fillRect(320, 78, 28, 28);
        ctx.fillStyle = "#e88a78";
        ctx.fillRect(216, 48, 26, 26);
        ctx.restore();
      }

      // Lens-lock sweet spot ring around child Bluem waving
      if (st.lockT > 0.02 || st.locked) {
        const lk = st.locked ? 1 : st.lockT / 0.6;
        const r = Math.round(36 - lk * 10);
        ctx.save();
        ctx.strokeStyle = st.locked ? "#ffe488" : "rgba(248,220,136,0.72)";
        ctx.lineWidth = st.locked ? 2 : 1;
        ctx.beginPath();
        ctx.arc(204, 128, r, -Math.PI / 2, -Math.PI / 2 + lk * Math.PI * 2);
        ctx.stroke();
        ctx.restore();
      }
      ctx.restore();

      // Window frame
      ctx.strokeStyle = st.locked ? "#f0cf72" : "#4c5c6a";
      ctx.strokeRect(gx + 0.5, gy + 0.5, gw - 1, gh - 1);

      // Tactile focus slider bar (y: 192..206)
      drawPixelText(ctx, "0m", 32, 195, "#8da2b0");
      drawPixelText(ctx, "1988", 434, 195, "#dfc076");
      ctx.fillStyle = "#1b242e";
      ctx.fillRect(52, 196, 376, 6);
      // Sweet spot highlight zone (0.84..1.0)
      ctx.fillStyle = "rgba(242,207,116,0.28)";
      ctx.fillRect(52 + Math.floor(0.84 * 376), 196, Math.ceil(0.16 * 376), 6);
      ctx.strokeStyle = "#4a5c6c";
      ctx.strokeRect(52.5, 196.5, 375, 5);
      const knobX = Math.floor(52 + st.focus * 370);
      ctx.fillStyle = st.focus >= 0.84 ? "#ffe07c" : (st.focus > 0.7 ? "#f2cf74" : "#98c2d8");
      ctx.fillRect(knobX - 4, 191, 10, 16);
      ctx.fillStyle = "#141c24";
      ctx.fillRect(knobX, 194, 2, 10);
    },
  });
  sound.setAmbient("rain");
}

// =========================================================================
// 5. Utca — Wet Dance Studio Flyer w/ Clickable Tear-off Strips
// =========================================================================
export async function openFlyerScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "POSTER · IN THE RAIN" : "PLAKÁT · ESŐBEN",
    hintKey: "hint_fs_click",
    init: () => ({ torn: [false, false, false, false, false, false] }),
    update: (_dt, st, api, click) => {
      if (click) {
        for (let i = 0; i < 6; i++) {
          const sx = 128 + i * 38;
          if (!st.torn[i] && api.inRect(click, sx, 152, 34, 52)) {
            st.torn[i] = true;
            sound.play("bag");
            api.say("Bluem", "u_flyer_tear", { speakerCol: "#b8d0dc" });
            return;
          }
        }
      } else if (engine.input.consumeAction()) {
        const idx = st.torn.findIndex((t) => !t);
        if (idx >= 0) {
          st.torn[idx] = true;
          sound.play("bag");
          api.say("Bluem", "u_flyer_tear", { speakerCol: "#b8d0dc" });
        }
      }
    },
    draw: (ctx, time, st) => {
      // Framed wet dark brick wall section behind flyer (live street shows around sides)
      const wx = 98, ww = 284;
      ctx.fillStyle = "rgba(22,26,36,0.88)";
      ctx.fillRect(wx, 18, ww, 198);
      for (let by = 22; by < 214; by += 14) {
        ctx.fillStyle = "rgba(14,16,24,0.82)";
        ctx.fillRect(wx, by, ww, 1);
      }
      // Cream flyer paper
      const px = 120, py = 26, pw = 240, ph = 128;
      ctx.fillStyle = "#e6dcc2";
      ctx.fillRect(px, py, pw, ph);
      // Damp corner stains
      ctx.fillStyle = "#cbbda0";
      ctx.fillRect(px, py, 24, 18);
      ctx.fillRect(px + pw - 28, py + ph - 22, 28, 22);
      // Masking tape
      ctx.fillStyle = "#d8caa2";
      ctx.fillRect(px + 98, py - 4, 44, 10);

      ctx.strokeStyle = "#8a3e44";
      ctx.strokeRect(px + 8.5, py + 8.5, pw - 17, ph - 17);
      const t1 = isEn ? "DANCE STUDIO" : "TÁNCSTÚDIÓ";
      drawPixelText(ctx, t1, px + Math.floor(pw / 2 - measureText(t1, 2) / 2), py + 28, "#2a1e24", 2);
      const t2 = isEn ? "19:00 · FRIDAY" : "19:00 · PÉNTEK";
      drawPixelText(ctx, t2, px + Math.floor(pw / 2 - measureText(t2) / 2), py + 62, "#8e3840");
      const t3 = isEn ? "BEGINNERS WELCOME" : "KEZDŐKNEK IS";
      drawPixelText(ctx, t3, px + Math.floor(pw / 2 - measureText(t3) / 2), py + 82, "#4a443e");

      // 6 tear-off strips
      for (let i = 0; i < 6; i++) {
        const sx = 128 + i * 38;
        if (st.torn[i]) {
          ctx.fillStyle = "#14181e";
          ctx.fillRect(sx + 2, 154, 30, 6);
          continue;
        }
        const sway = Math.round(Math.sin(time * 2.2 + i) * 1);
        ctx.fillStyle = "#dcd2b6";
        ctx.fillRect(sx + sway, 154, 34, 48);
        ctx.strokeStyle = "#a4987e";
        ctx.strokeRect(sx + sway + 0.5, 154.5, 33, 47);
        drawPixelText(ctx, "06-30", sx + sway + 4, 166, "#3a322e");
        drawPixelText(ctx, "555-0", sx + sway + 4, 178, "#3a322e");
      }
    },
  });
}

// =========================================================================
// 6. Iroda — Marci Split-Screen Browser + Live HTML/JS Source (`inc_tool.html`)
// =========================================================================
export async function openMarciScreen(engine) {
  const isEn = engine.opts.lang === "en";
  return await runFullscreen(engine, {
    title: isEn ? "inc_tool.html — MARCI'S DESK" : "inc_tool.html — MARCI GÉPE",
    hintKey: "hint_fs_click",
    init: () => ({
      date: "2026-10-12",
      status: "OPEN",
      stage: 0, // 0 normal, 1 deleting footer, 2 TAMPERED WITH LOCKED
      stageT: 0,
      okFlash: 0,
      clientFlash: 0,
      highlight: "none", // "client" | "date" | "footer"
      touchedDate: false,
      lockHold: 0,
    }),
    update: (dt, st, api, click) => {
      if (st.okFlash > 0) st.okFlash = Math.max(0, st.okFlash - dt);
      if (st.clientFlash > 0) st.clientFlash = Math.max(0, st.clientFlash - dt);
      if (st.stage === 2 && st.lockHold > 0) st.lockHold = Math.max(0, st.lockHold - dt);

      if (st.stage === 1) {
        st.stageT += dt;
        if (st.stageT > 0.42) {
          st.stage = 2;
          st.lockHold = 0.6;
          st._result = { locked: true, touchedDate: st.touchedDate };
          sound.play("beep");
          engine.motifs.add("footer");
        }
        return;
      }

      if (click) {
        if (st.stage === 2) {
          if (st.lockHold <= 0 && api.inRect(click, 20, 50, 206, 118)) {
            api.close({ locked: true, touchedDate: st.touchedDate });
          }
          return;
        }
        // Row 0: Client: ???
        if (api.inRect(click, 20, 62, 204, 24)) {
          st.clientFlash = 1.0;
          st.highlight = "client";
          sound.play("clink");
          api.say("Marci", "i_marci_who", { speakerCol: "#90c8e8" });
          return;
        }
        // Row 1: Date input
        if (api.inRect(click, 20, 92, 204, 26)) {
          st.date = st.date === "2026-10-12" ? "2026-10-19" : "2026-10-12";
          st.okFlash = 1.1;
          st.touchedDate = true;
          st.highlight = "date";
          sound.play("click");
          api.clearCaption();
          return;
        }
        // Row 2: Status toggle
        if (api.inRect(click, 20, 124, 204, 26)) {
          st.status = st.status === "OPEN" ? "IN PROGRESS" : "OPEN";
          sound.play("click");
          return;
        }
        // Row 3: © Marci 2026 footer
        if (api.inRect(click, 14, 178, 218, 28)) {
          st.stage = 1;
          st.stageT = 0;
          st.highlight = "footer";
          sound.play("click");
          api.clearCaption();
          return;
        }
      } else if (engine.input.consumeAction()) {
        if (st.stage === 2) {
          if (st.lockHold <= 0) api.close({ locked: true, touchedDate: st.touchedDate });
        } else if (!st.touchedDate) {
          st.date = "2026-10-19";
          st.touchedDate = true;
          st.okFlash = 1.1;
          st.highlight = "date";
          sound.play("click");
        } else {
          st.stage = 1;
          st.stageT = 0;
          st.highlight = "footer";
          sound.play("click");
        }
      }
    },
    draw: (ctx, time, st, api) => {
      // LEFT PANE: Live Corporate Browser
      const lx = 12, ly = 22, lw = 222, lh = 186;
      ctx.fillStyle = "#1b242c";
      ctx.fillRect(lx, ly, lw, lh);
      ctx.strokeStyle = st.stage === 2 ? "#c25c62" : "#5a6c7a";
      ctx.strokeRect(lx + 0.5, ly + 0.5, lw - 1, lh - 1);
      // Browser top bar
      ctx.fillStyle = "#2b3642";
      ctx.fillRect(lx + 1, ly + 1, lw - 2, 18);
      drawPixelText(ctx, "file:///marci/inc_tool.html", lx + 8, ly + 7, "#b8c6d0");

      if (st.stage === 2) {
        ctx.fillStyle = "#422026";
        ctx.fillRect(lx + 8, ly + 28, lw - 16, 118);
        ctx.strokeStyle = "#d86870";
        ctx.strokeRect(lx + 8.5, ly + 28.5, lw - 17, 117);
        const m1 = "TAMPERED WITH";
        drawPixelText(ctx, m1, lx + Math.floor(lw / 2 - measureText(m1, 2) / 2), ly + 62, "#f6c2c6", 2);
        const m2 = "APP LOCKED";
        drawPixelText(ctx, m2, lx + Math.floor(lw / 2 - measureText(m2) / 2), ly + 98, "#d89aa0");
      } else {
        drawPixelText(ctx, "INC-4082 · P1 · 23:14", lx + 12, ly + 26, "#e8c468");

        // Row 0: Client: —
        const h0 = api.isHover(20, 62, 204, 24);
        ctx.fillStyle = st.clientFlash > 0 ? "#483828" : (h0 ? "#283642" : "#202b34");
        ctx.fillRect(20, 62, 204, 24);
        ctx.strokeStyle = h0 || st.clientFlash > 0 ? "#dfb864" : "#3a4a56";
        ctx.strokeRect(20.5, 62.5, 203, 23);
        drawPixelText(ctx, "Client: —", 28, 70, st.clientFlash > 0 ? "#f8d888" : "#d0dce2");

        // Row 1: Date input
        const h1 = api.isHover(20, 92, 204, 26);
        ctx.fillStyle = h1 ? "#283642" : "#202b34";
        ctx.fillRect(20, 92, 204, 26);
        ctx.strokeStyle = st.okFlash > 0 ? "#76e692" : (h1 ? "#dfb864" : "#3a4a56");
        ctx.strokeRect(20.5, 92.5, 203, 25);
        drawPixelText(ctx, "Date: " + st.date, 28, 101, st.okFlash > 0 ? "#92f2aa" : "#d8e4ea");
        if (st.okFlash > 0) drawPixelText(ctx, "OK", 198, 101, "#8cf09a");

        // Row 2: Status
        const h2 = api.isHover(20, 124, 204, 26);
        ctx.fillStyle = h2 ? "#283642" : "#202b34";
        ctx.fillRect(20, 124, 204, 26);
        ctx.strokeStyle = h2 ? "#dfb864" : "#3a4a56";
        ctx.strokeRect(20.5, 124.5, 203, 25);
        drawPixelText(ctx, "Status: " + st.status, 28, 133, st.status === "OPEN" ? "#f0a480" : "#8cd8f0");
      }

      // Clickable Footer bar inside browser (subtle hover rim only, no [edit] spoon-feeding)
      const hf = api.isHover(14, 178, 218, 28) && st.stage === 0;
      ctx.fillStyle = st.stage >= 1 ? "#522830" : (hf ? "#3c362c" : "#28323a");
      ctx.fillRect(lx + 1, 178, lw - 2, 29);
      if (hf) {
        ctx.strokeStyle = "#b89650";
        ctx.strokeRect(lx + 1.5, 178.5, lw - 3, 28);
      }
      const footTxt = st.stage === 0 ? "© Marci 2026" : (st.stage === 1 ? "Mar..." : "__________");
      drawPixelText(ctx, footTxt, lx + 12, 189, st.stage === 2 ? "#e88c92" : "#e6be68");

      // RIGHT PANE: Real syntax-highlighted HTML/JS source!
      const rx = 242, ry = 22, rw = 226, rh = 186;
      ctx.fillStyle = "#10161d";
      ctx.fillRect(rx, ry, rw, rh);
      ctx.strokeStyle = "#465866";
      ctx.strokeRect(rx + 0.5, ry + 0.5, rw - 1, rh - 1);
      ctx.fillStyle = "#1d2630";
      ctx.fillRect(rx + 1, ry + 1, rw - 2, 18);
      drawPixelText(ctx, "View Source", rx + 8, ry + 7, "#90a4b2");

      const codeLines = [
        ["<!-- inc_tool.html -->", "#6e828e", false],
        ['<div id="cl">Client: —</div>', "#9cc8e8", st.highlight === "client"],
        [`<input value="${st.date}">`, "#92e0a8", st.highlight === "date"],
        ['<footer id="f">', "#e6be68", st.stage >= 1],
        ["  " + (st.stage === 0 ? "© Marci 2026" : "___"), "#e6be68", st.stage >= 1],
        ["</footer>", "#e6be68", st.stage >= 1],
        ["<" + "script>", "#c69ae8", false],
        [' if (f.text != "© Marci 2026")', "#f0a480", st.stage >= 1],
        ['   LOCK("TAMPERED WITH");', "#ee7c84", st.stage === 2],
        ["</" + "script>", "#c69ae8", false],
      ];
      let cy = ry + 26;
      for (const [txt, col, hl] of codeLines) {
        if (hl) {
          ctx.fillStyle = st.stage >= 1 ? "rgba(218,86,94,0.24)" : "rgba(124,224,154,0.16)";
          ctx.fillRect(rx + 3, cy - 2, rw - 6, 13);
        }
        drawPixelText(ctx, txt, rx + 7, cy, col);
        cy += 15;
      }
    },
  });
}

// =========================================================================
// 7. Iroda — Nóra's Fullscreen AI Day-Optimizer Smartphone + Untouched Sandwich
// =========================================================================
const FS_NORA_PLANS = [
  [
    ["11:58", "Légzés (AI)", "Breathing (AI)", "#5688a8", 22],
    ["12:02", "Inbox zero", "Inbox zero", "#548e76", 24],
    ["12:17", "Ebéd (12p)", "Lunch (12m)", "#d8a84c", 32],
    ["12:30", "AI Sync", "AI Sync", "#7c68a8", 24],
  ],
  [
    ["11:58", "Légzés (AI)", "Breathing (AI)", "#5688a8", 18],
    ["12:02", "Inbox zero", "Inbox zero", "#548e76", 20],
    ["12:16", "Hidratálás", "Hydration", "#4e98b2", 18],
    ["12:24", "Ebéd (6p)", "Lunch (6m)", "#e09446", 20],
    ["12:30", "AI Sync", "AI Sync", "#7c68a8", 24],
  ],
  [
    ["11:58", "Légzés (AI)", "Breathing (AI)", "#5688a8", 16],
    ["12:02", "Inbox zero", "Inbox zero", "#548e76", 16],
    ["12:16", "Hidratálás", "Hydration", "#4e98b2", 16],
    ["12:20", "Prompt audit", "Prompt audit", "#b46c6c", 18],
    ["12:26", "Ebéd (4p)", "Lunch (4m)", "#e2685a", 13],
    ["12:30", "AI Sync", "AI Sync", "#7c68a8", 22],
  ],
  [
    ["11:58", "Légzés (AI)", "Breathing (AI)", "#5688a8", 13],
    ["12:02", "Inbox zero", "Inbox zero", "#548e76", 13],
    ["12:10", "Hidratálás", "Hydration", "#4e98b2", 13],
    ["12:16", "Prompt audit", "Prompt audit", "#b46c6c", 13],
    ["12:22", "Status recap", "Status recap", "#8c72a4", 13],
    ["12:29", "Ebéd (1p)", "Lunch (1m)", "#ee5248", 11],
    ["12:30", "AI Sync", "AI Sync", "#7c68a8", 17],
  ],
];

export async function openNoraScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "DAY.AI · NÓRA'S PHONE" : "DAY.AI · NÓRA TELEFONJA",
    hintKey: "hint_fs_click",
    init: () => ({ step: 0 }),
    update: (_dt, st, api, click) => {
      const hitBtn = click && api.inRect(click, 260, 178, 128, 22);
      if (hitBtn || engine.input.consumeAction()) {
        st.step = (st.step + 1) % FS_NORA_PLANS.length;
        sound.play(st.step >= 2 ? "beep" : "click");
        if (st.step === FS_NORA_PLANS.length - 1) engine.shake(1.8, 0.12);
      }
    },
    draw: (ctx, _t, st, api) => {
      // Left desk: untouched foil-wrapped sandwich + mug + sticky note
      ctx.fillStyle = "#241e1a";
      ctx.fillRect(14, 28, 160, 178);
      ctx.strokeStyle = "#4c4036";
      ctx.strokeRect(14.5, 28.5, 159, 177);
      // Subtle coffee steam wisps
      const sy = Math.floor(42 + (Math.sin(_t * 2.5) * 2));
      ctx.fillStyle = "rgba(235,226,210,0.45)";
      ctx.fillRect(45, sy, 2, 7);
      ctx.fillRect(54, sy - 4, 2, 8);
      // Coffee mug
      ctx.fillStyle = "#c8b8a4";
      ctx.fillRect(36, 56, 30, 34);
      ctx.fillStyle = "#3c281c";
      ctx.fillRect(40, 60, 22, 10);
      ctx.fillStyle = "#c8b8a4";
      ctx.fillRect(66, 64, 7, 16);
      // Faint dried coffee ring stain on desk beside mug
      ctx.strokeStyle = "rgba(86,58,38,0.42)";
      ctx.beginPath();
      ctx.arc(118, 74, 14, 0, Math.PI * 2);
      ctx.stroke();

      // Paper napkin beneath sandwich
      ctx.fillStyle = "#dfd7c4";
      ctx.fillRect(28, 122, 130, 64);
      ctx.fillStyle = "#c8bfa8";
      ctx.fillRect(28, 180, 130, 6);

      // Recognizable bakery triangle sandwich slides gradually toward desk edge!
      const sx = st.step * 7;
      ctx.save();
      ctx.translate(sx, 0);
      // Top golden bread slice
      ctx.fillStyle = "#c48440";
      ctx.beginPath();
      ctx.moveTo(40, 166);
      ctx.lineTo(138, 166);
      ctx.lineTo(89, 120);
      ctx.closePath();
      ctx.fill();
      ctx.fillStyle = "#efd9ad";
      ctx.beginPath();
      ctx.moveTo(47, 162);
      ctx.lineTo(131, 162);
      ctx.lineTo(89, 126);
      ctx.closePath();
      ctx.fill();
      // Filling layers visible along front edge (cream cheese, green lettuce, coral tomato, lower bread)
      ctx.fillStyle = "#f8f4e8";
      ctx.fillRect(42, 161, 94, 3);
      ctx.fillStyle = "#54b258";
      ctx.fillRect(39, 164, 100, 4);
      ctx.fillStyle = "#76d668";
      ctx.fillRect(44, 164, 16, 3);
      ctx.fillRect(72, 165, 22, 3);
      ctx.fillRect(108, 164, 20, 3);
      ctx.fillStyle = "#d85650";
      ctx.fillRect(46, 168, 86, 3);
      ctx.fillStyle = "#d8b882";
      ctx.fillRect(42, 171, 94, 5);
      // Crinkled silver foil half-wrapping the right corner
      ctx.fillStyle = "#8a98a2";
      ctx.beginPath();
      ctx.moveTo(86, 136);
      ctx.lineTo(148, 144);
      ctx.lineTo(142, 179);
      ctx.lineTo(82, 179);
      ctx.closePath();
      ctx.fill();
      ctx.fillStyle = "#bcc8d0";
      ctx.fillRect(92, 144, 38, 6);
      ctx.fillRect(104, 156, 30, 8);
      ctx.fillStyle = "#dce6ea";
      ctx.fillRect(96, 145, 20, 2);
      ctx.fillRect(114, 160, 14, 2);
      ctx.restore();

      // Right: Vertical smartphone bezel
      ctx.fillStyle = "#181e24";
      ctx.fillRect(216, 22, 216, 186);
      ctx.strokeStyle = "#627684";
      ctx.strokeRect(216.5, 22.5, 215, 185);
      ctx.fillStyle = "#10161e";
      ctx.fillRect(224, 30, 200, 144);
      drawPixelText(ctx, isEn ? "DAY.AI · Monday" : "DAY.AI · Hétfő", 232, 35, "#dfc076");

      let by = 48;
      for (const [tm, hu, en, col, bh] of FS_NORA_PLANS[st.step]) {
        ctx.fillStyle = col;
        ctx.fillRect(232, by, 184, bh);
        drawPixelText(ctx, tm + " " + (isEn ? en : hu), 238, by + Math.floor(bh / 2 - 4), "#101418");
        by += bh + 3;
      }

      fs_drawButton(
        ctx, 260, 178, 128, 22,
        engine.t("i_nora_opt"),
        api.isHover(260, 178, 128, 22),
        false,
        "#f2c866"
      );
    },
  });
}

// =========================================================================
// 8. Iroda — Klára Real Rainy Monday vs. AI Glam Avatar Studio
// =========================================================================
const FS_KLARA_PRESETS = [
  { labelHu: "NAPLEMENTE", labelEn: "SUNSET", top: [242, 172, 92], bot: [164, 88, 72], rim: "#ffe4a8", shine: true },
  { labelHu: "PÁRIZS", labelEn: "PARIS", top: [72, 86, 148], bot: [44, 52, 96], rim: "#d4e6ff", shine: true },
  { labelHu: "CEO FÉNY", labelEn: "CEO GLOW", top: [52, 68, 86], bot: [22, 30, 42], rim: "#fff4ca", shine: true },
];

export async function openKlaraScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "KLÁRA · MONDAY vs. AI AVATAR" : "KLÁRA · HÉTFŐ vs. AI AVATÁR",
    hintKey: "hint_fs_click",
    init: () => ({ preset: 0, flash: 0 }),
    onEnter: () => { sound.play("shutter"); },
    update: (dt, st, api, click) => {
      if (st.flash > 0) st.flash = Math.max(0, st.flash - dt * 3.0);
      if (click) {
        for (let i = 0; i < 3; i++) {
          if (api.inRect(click, 248 + i * 74, 184, 70, 22)) {
            st.preset = i;
            st.flash = 1.0;
            sound.play("shutter");
            return;
          }
        }
      }
      if (engine.input.consumeLeft()) {
        st.preset = (st.preset + 2) % 3;
        st.flash = 1.0;
        sound.play("shutter");
      } else if (engine.input.consumeRight() || engine.input.consumeAction()) {
        st.preset = (st.preset + 1) % 3;
        st.flash = 1.0;
        sound.play("shutter");
      }
    },
    draw: (ctx, time, st, api) => {
      // Left: Cool dreary rainy Monday window reflection
      ctx.fillStyle = "#364450";
      ctx.fillRect(16, 24, 210, 154);
      ctx.fillStyle = "#26323c";
      ctx.fillRect(16, 118, 210, 60);
      // Rain streaks behind
      ctx.fillStyle = "rgba(182,208,224,0.34)";
      for (let i = 0; i < 16; i++) {
        ctx.fillRect(26 + i * 13, 30 + ((i * 29 + Math.floor(time * 40)) % 92), 1, 10);
      }
      fs_drawPortraitBase(ctx, 121, 104, {
        skin: "#ccb09e",
        skinDark: "#a68c7c",
        coat: "#262c34",
        shirt: "#4c5a64",
        lip: "#8e6c6c",
      });
      ctx.strokeStyle = "#4f6270";
      ctx.strokeRect(16.5, 24.5, 209, 153);

      // Right: AI Avatar Studio
      const p = FS_KLARA_PRESETS[st.preset];
      for (let y = 0; y < 154; y++) {
        const k = y / 154;
        const r = Math.round(p.top[0] + (p.bot[0] - p.top[0]) * k);
        const g = Math.round(p.top[1] + (p.bot[1] - p.top[1]) * k);
        const b = Math.round(p.top[2] + (p.bot[2] - p.top[2]) * k);
        ctx.fillStyle = `rgb(${r},${g},${b})`;
        ctx.fillRect(248, 24 + y, 218, 1);
      }
      // Preset-specific glamorous AI studio backdrop (circular halos, horizon, Eiffel Tower, bokeh!)
      ctx.save();
      if (st.preset === 0) {
        // Golden sunset disc + coral sea shimmer + soft diagonal sunbeam
        ctx.fillStyle = "rgba(255,236,164,0.48)";
        ctx.beginPath(); ctx.arc(357, 94, 48, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = "rgba(255,248,210,0.65)";
        ctx.beginPath(); ctx.arc(357, 94, 32, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = "#b85c58";
        ctx.fillRect(248, 134, 218, 44);
        ctx.fillStyle = "#e8a468";
        for (let i = 0; i < 8; i++) ctx.fillRect(262 + i * 22, 138 + (i % 3) * 8, 16, 2);
      } else if (st.preset === 1) {
        // Paris twilight bokeh circles + golden-lit pixel Eiffel Tower silhouette!
        const bokeh = [[276, 118, 10], [428, 112, 13], [442, 62, 8], [398, 48, 9], [312, 54, 7]];
        for (const [bx, by, br] of bokeh) {
          ctx.fillStyle = "rgba(246,214,136,0.22)";
          ctx.beginPath(); ctx.arc(bx, by, br, 0, Math.PI * 2); ctx.fill();
        }
        // Eiffel Tower silhouette left-rear
        const ex = 286;
        ctx.fillStyle = "#1c2038";
        ctx.fillRect(ex, 40, 2, 14);
        ctx.fillRect(ex - 2, 54, 6, 28);
        ctx.fillRect(ex - 6, 82, 14, 24);
        ctx.fillRect(ex - 12, 106, 26, 22);
        ctx.fillRect(ex - 16, 128, 10, 24);
        ctx.fillRect(ex + 8, 128, 10, 24);
        // Arch cutout & warm twinkling lights
        ctx.fillStyle = "#3a4474";
        ctx.fillRect(ex - 5, 134, 12, 18);
        ctx.fillStyle = "#f8de88";
        ctx.fillRect(ex, 42, 2, 2);
        ctx.fillRect(ex - 1, 64, 1, 1); ctx.fillRect(ex + 2, 76, 1, 1);
        ctx.fillRect(ex - 4, 92, 1, 1); ctx.fillRect(ex + 5, 98, 1, 1);
        ctx.fillRect(ex - 8, 118, 2, 1); ctx.fillRect(ex + 9, 122, 2, 1);
        ctx.fillStyle = "#1e2444";
        ctx.fillRect(248, 152, 218, 26);
      } else {
        // CEO studio dark glow + circular ring-light halo!
        ctx.fillStyle = "rgba(255,244,202,0.12)";
        ctx.beginPath(); ctx.arc(357, 94, 58, 0, Math.PI * 2); ctx.fill();
        ctx.strokeStyle = "rgba(255,248,218,0.68)";
        ctx.lineWidth = 4;
        ctx.beginPath(); ctx.arc(357, 94, 46, 0, Math.PI * 2); ctx.stroke();
        ctx.lineWidth = 1;
      }
      ctx.restore();
      fs_drawPortraitBase(ctx, 357, 104, {
        skin: "#f2c8a4",
        skinDark: "#cfa080",
        coat: "#261c22",
        shirt: "#643a44",
        lip: "#cf686c",
        rim: p.rim,
        eyeShine: true,
      });
      // Sparkle lens flares
      ctx.fillStyle = "#fff8dc";
      ctx.fillRect(272, 46, 4, 1); ctx.fillRect(273, 45, 2, 3);
      ctx.fillRect(432, 68, 5, 1); ctx.fillRect(434, 66, 1, 5);
      ctx.fillRect(410, 38, 3, 1); ctx.fillRect(411, 37, 1, 3);

      if (st.flash > 0.01) {
        ctx.save();
        ctx.globalAlpha = st.flash * 0.7;
        ctx.fillStyle = "#fffcf0";
        ctx.fillRect(248, 24, 218, 154);
        ctx.restore();
      }
      ctx.strokeStyle = "#dfc076";
      ctx.strokeRect(248.5, 24.5, 217, 153);

      for (let i = 0; i < 3; i++) {
        const bx = 248 + i * 74;
        fs_drawButton(
          ctx, bx, 184, 70, 22,
          isEn ? FS_KLARA_PRESETS[i].labelEn : FS_KLARA_PRESETS[i].labelHu,
          api.isHover(bx, 184, 70, 22),
          st.preset === i
        );
      }
    },
  });
}

// =========================================================================
// 9. Iroda — Zsófi's Fullscreen Wuggle AI Chat + Flippable Sweater 30° Care Tag
// =========================================================================
export async function openZsofiScreen(engine) {
  const isEn = engine.opts.lang === "en";
  engine.motifs.add("zsofi_ai");
  await runFullscreen(engine, {
    title: isEn ? "ZSÓFI · WUGGLE AI & SWEATER" : "ZSÓFI · WUGGLE AI & PULCSI",
    hintKey: "hint_fs_click",
    init: () => ({ step: 0, waitT: 0, tagFlipped: false }),
    update: (dt, st, api, click) => {
      if (st.step === 1) {
        st.waitT += dt;
        if (st.waitT > 0.65) {
          st.step = 2;
          sound.play("ding");
        }
      }

      if (click) {
        if (api.inRect(click, 24, 178, 198, 24)) {
          st.step = 1;
          st.waitT = 0;
          sound.play("chatPop");
          return;
        }
        // Flip care tag by clicking tag OR button OR right sweater area
        if (api.inRect(click, 256, 26, 208, 180)) {
          st.tagFlipped = !st.tagFlipped;
          sound.play("tagFlip");
          return;
        }
      }
      if (engine.input.consumeRight()) {
        st.tagFlipped = !st.tagFlipped;
        sound.play("tagFlip");
      } else if (engine.input.consumeAction()) {
        if (st.step === 0) {
          st.step = 1;
          st.waitT = 0;
          sound.play("chatPop");
        } else if (!st.tagFlipped) {
          st.tagFlipped = true;
          sound.play("tagFlip");
        }
      }
    },
    draw: (ctx, _t, st, api) => {
      // LEFT: Wuggle AI smartphone chat
      ctx.fillStyle = "#141e26";
      ctx.fillRect(14, 24, 224, 184);
      ctx.strokeStyle = "#48b6ae";
      ctx.strokeRect(14.5, 24.5, 223, 183);
      ctx.fillStyle = "#1e3038";
      ctx.fillRect(15, 25, 222, 18);
      drawPixelText(ctx, "Wuggle AI", 24, 31, "#96e6de");

      if (st.step >= 1) {
        ctx.fillStyle = "#22343e";
        ctx.fillRect(24, 54, 204, 38);
        const ql = wrapText(engine.t("i_zsofi_q"), 188, 1);
        ql.forEach((ln, i) => drawPixelText(ctx, ln, 32, 61 + i * 11, "#d8f0ee"));
      } else {
        drawPixelText(ctx, "…", 28, 56, "#629492");
      }

      if (st.step === 1) {
        drawPixelText(ctx, "Wuggle…", 28, 108, "#7ad2ca");
      } else if (st.step >= 2) {
        ctx.fillStyle = "rgba(72,182,174,0.20)";
        ctx.fillRect(24, 106, 204, 48);
        ctx.strokeStyle = "#52c6bc";
        ctx.strokeRect(24.5, 106.5, 203, 47);
        const al = wrapText(engine.t("i_zsofi_ai_long"), 188, 1);
        al.forEach((ln, i) => drawPixelText(ctx, ln, 32, 114 + i * 12, "#f0faf8"));
      }

      fs_drawButton(
        ctx, 24, 178, 198, 24,
        engine.t("i_zsofi_ask"),
        api.isHover(24, 178, 198, 24),
        false,
        "#56d6ca"
      );

      // RIGHT: Tactile knitted teal-petrol sweater + clickable satin 30° care tag!
      ctx.fillStyle = "#1c4a52";
      ctx.fillRect(256, 24, 210, 178);
      ctx.strokeStyle = "#366c74";
      ctx.strokeRect(256.5, 24.5, 209, 177);
      // Knit rib texture
      for (let x = 262; x < 462; x += 8) {
        ctx.fillStyle = "#163c42";
        ctx.fillRect(x, 26, 2, 174);
        ctx.fillStyle = "#265c64";
        ctx.fillRect(x + 2, 26, 1, 174);
      }
      // Hem seam
      ctx.fillStyle = "#102e34";
      ctx.fillRect(256, 148, 210, 4);

      if (!st.tagFlipped) {
        // Folded white tag peeking out from hem with subtle breathing warm highlight
        const glow = 0.45 + 0.4 * Math.sin(_t * 3.0);
        const hTag = api.isHover(336, 146, 52, 36);
        ctx.save();
        ctx.strokeStyle = hTag ? "#f8e4a4" : `rgba(242,216,150,${glow.toFixed(2)})`;
        ctx.strokeRect(341.5, 148.5, 41, 31);
        ctx.restore();
        ctx.fillStyle = "#eae6dc";
        ctx.fillRect(344, 151, 36, 26);
        ctx.fillStyle = "#c8c2b6";
        ctx.fillRect(344, 169, 36, 8);
        drawPixelText(ctx, "…", 358, 159, "#68625a");
      } else {
        // Giant flipped-up satin care tag showing unmistakable wash tub + bold 30°!
        ctx.fillStyle = "rgba(10,14,18,0.42)";
        ctx.fillRect(302, 50, 122, 98);
        ctx.fillStyle = "#f2efe6";
        ctx.fillRect(298, 46, 122, 98);
        ctx.strokeStyle = "#a8a296";
        ctx.strokeRect(298.5, 46.5, 121, 97);
        // Classic wash-tub pixel icon
        ctx.fillStyle = "#1e1c1c";
        ctx.fillRect(318, 70, 4, 42);
        ctx.fillRect(396, 70, 4, 42);
        ctx.fillRect(318, 112, 82, 4);
        // Water wavy top line
        ctx.fillStyle = "#2e4856";
        ctx.fillRect(322, 76, 74, 2);
        // Big crisp 30° inside the tub!
        const t30 = "30°";
        drawPixelText(ctx, t30, 359 - Math.floor(measureText(t30, 2) / 2), 86, "#18161a", 2);
        drawPixelText(ctx, "100% COTTON", 326, 124, "#5c564e");
      }
    },
  });
}

// =========================================================================
// 10. FLIDA 1988 — Fullscreen Illuminated Austrian Perfumery Counter
// =========================================================================
const FS_FLIDA_JARS = [
  { label: "Tagescreme", capKey: "f_cap_tages", kind: "box", col: "#cf565e", cap: "#f0e2c4", sealed: true },
  { label: "Nachtcreme", capKey: "f_cap_nacht", kind: "jar", col: "#e4dcd0", cap: "#f2ece0", sealed: false, askew: true },
  { label: "Handcreme", capKey: "f_cap_hand", kind: "bottle", col: "#42a47a", cap: "#d8b464", sealed: true },
  { label: "Balsam", capKey: "f_cap_balsam", kind: "jar", col: "#d69a38", cap: "#4c3c30", sealed: true },
];

export async function openFlidaCounterScreen(engine) {
  await runFullscreen(engine, {
    title: "FLIDA · OBERPULLENDORF, 1988",
    hintKey: "hint_flida_tray",
    init: () => ({
      sel: 1,
      wobble: -1,
      wobbleT: 0,
      sealedTries: 0,
      seq: 0, // 0 picking, 1 mom hand descending, 2 lid popped KATTAN, 3 guard shadow sweeping
      seqT: 0,
      lidPop: 0,
      handY: -50,
      shadowX: -180,
      lastCapIdx: -1,
      inspectT: 0,
    }),
    onEnter: (_st, api) => {
      api.say("", "f_cap_nacht", { draft: false, col: "#f0d8a0" });
    },
    update: (dt, st, api, click) => {
      if (st.seq === 0) st.inspectT += dt;
      if (st.wobbleT > 0) {
        st.wobbleT -= dt;
        if (st.wobbleT <= 0) st.wobble = -1;
      }

      if (st.seq > 0) {
        st.seqT += dt;
        if (st.seq === 1) {
          st.handY = Math.min(82, -50 + st.seqT * 260);
          if (st.seqT >= 0.56) {
            st.seq = 2;
            st.seqT = 0;
            st.lidPop = 18;
            sound.play("click");
            engine.motifs.add("flida_jar");
            api.say("", "KATTAN", { isKey: false, draft: false, col: "#fff0c8" });
          }
        } else if (st.seq === 2) {
          if (st.seqT >= 0.45) {
            st.seq = 3;
            st.seqT = 0;
          }
        } else if (st.seq === 3) {
          st.shadowX = Math.min(180, -180 + st.seqT * 420);
          if (st.seqT >= 1.05) {
            api.close({ opened: true });
          }
        }
        return;
      }

      const showCap = (idx) => {
        if (idx === st.lastCapIdx) return;
        st.lastCapIdx = idx;
        if (idx === 4) api.say("", "f_cap_tester", { draft: false, col: "#dfc076" });
        else api.say("", FS_FLIDA_JARS[idx].capKey, { draft: false, col: "#e6dcc6" });
      };

      let choose = false;
      if (engine.input.consumeLeft()) {
        st.sel = (st.sel + 4) % 5;
        sound.play("clink");
        showCap(st.sel);
      }
      if (engine.input.consumeRight()) {
        st.sel = (st.sel + 1) % 5;
        sound.play("clink");
        showCap(st.sel);
      }
      if (click) {
        for (let i = 0; i < 4; i++) {
          const jx = 64 + i * 94;
          if (api.inRect(click, jx - 36, 46, 72, 150)) {
            st.sel = i;
            showCap(i);
            choose = true;
            break;
          }
        }
        if (!choose && api.inRect(click, 396, 30, 80, 176)) {
          st.sel = 4;
          showCap(4);
          choose = true;
        }
      } else if (engine.input.consumeAction()) {
        choose = true;
      }

      if (!choose) return;
      if (st.sel === 4) {
        // Player spotted hidden "Tester →", but Mom already reaches for Nachtcreme!
        st.sel = 1;
        api.setAllowBack(false);
        api.say("Anyu", "f_oops");
        st.seq = 1;
        st.seqT = 0;
      } else if (FS_FLIDA_JARS[st.sel].sealed && st.sealedTries === 0) {
        st.sealedTries++;
        st.wobble = st.sel;
        st.wobbleT = 0.3;
        sound.play("clink");
        api.say("", "f_sealed", { draft: false, col: "#f0c880" });
      } else {
        api.setAllowBack(false);
        st.seq = 1;
        st.seqT = 0;
      }
    },
    draw: (ctx, time, st) => {
      // Subtle warm tint above counter so lit drugstore room stays visible behind
      ctx.fillStyle = "rgba(26,20,24,0.28)";
      ctx.fillRect(0, 18, VW, 130);

      // Upper drugstore wall mirror strip with approaching guard shadow silhouette
      ctx.fillStyle = "#24303a";
      ctx.fillRect(18, 22, 394, 30);
      ctx.strokeStyle = "#6c7e88";
      ctx.strokeRect(18.5, 22.5, 393, 29);
      ctx.save();
      ctx.beginPath();
      ctx.rect(19, 23, 392, 28);
      ctx.clip();
      ctx.fillStyle = "rgba(180,212,226,0.10)";
      for (let gx = 40; gx < 390; gx += 68) {
        ctx.fillRect(gx, 23, 10, 28);
      }
      const creep = Math.min(1, st.inspectT / 9.5);
      const gxPos = st.seq >= 3
        ? Math.floor(220 + st.seqT * 120)
        : Math.floor(24 + creep * 176 + Math.sin(time * 2.2) * 2);
      const gw = Math.floor(14 + creep * 14);
      ctx.fillStyle = st.seq >= 3 ? "rgba(8,12,22,0.78)" : `rgba(12,18,30,${(0.28 + creep * 0.44).toFixed(2)})`;
      ctx.fillRect(gxPos, 31 - Math.floor(creep * 4), gw, 24);
      ctx.fillRect(gxPos + Math.floor(gw * 0.25), 24 - Math.floor(creep * 2), Math.floor(gw * 0.5), 10);
      // Faint peaked guard cap rim in mirror
      ctx.fillRect(gxPos + Math.floor(gw * 0.15), 24 - Math.floor(creep * 2), Math.floor(gw * 0.72), 3);
      ctx.restore();

      // Warm pendant spotlight cone
      ctx.save();
      ctx.fillStyle = "rgba(255,228,158,0.16)";
      ctx.beginPath();
      ctx.moveTo(150, 18);
      ctx.lineTo(290, 18);
      ctx.lineTo(420, 166);
      ctx.lineTo(20, 166);
      ctx.closePath();
      ctx.fill();
      ctx.restore();

      // Glossy glass & cream-velvet counter
      ctx.fillStyle = "#463830";
      ctx.fillRect(0, 148, VW, 68);
      ctx.fillStyle = "#6a584c";
      ctx.fillRect(0, 148, VW, 4);
      ctx.fillStyle = "#2c221d";
      ctx.fillRect(0, 184, VW, 32);

      // 4 Large Products
      for (let i = 0; i < FS_FLIDA_JARS.length; i++) {
        const j = FS_FLIDA_JARS[i];
        const jx = 64 + i * 94;
        const jy = 148;
        const isSel = i === st.sel;
        const wob = st.wobble === i ? Math.round(Math.sin(time * 48) * 3) : 0;
        const cx = jx + wob;

        if (isSel) {
          ctx.fillStyle = "rgba(248,224,148,0.12)";
          ctx.fillRect(jx - 38, 44, 76, 136);
          ctx.strokeStyle = "#f2d896";
          ctx.strokeRect(jx - 38.5, 44.5, 75, 135);
        }
        // Soft counter shadow + subtle reflection
        ctx.fillStyle = "rgba(18,12,10,0.45)";
        ctx.fillRect(cx - 24, jy + 2, 48, 6);

        if (j.kind === "box") {
          ctx.fillStyle = j.col;
          ctx.fillRect(cx - 22, jy - 78, 44, 78);
          ctx.fillStyle = j.cap;
          ctx.fillRect(cx - 22, jy - 78, 44, 16);
          ctx.fillStyle = "#e8c86c";
          ctx.fillRect(cx - 24, jy - 40, 48, 5);
          // Crisp cellophane shine lines
          ctx.fillStyle = "rgba(255,255,255,0.28)";
          ctx.fillRect(cx - 16, jy - 72, 3, 66);
          ctx.fillRect(cx + 12, jy - 72, 2, 66);
        } else if (j.kind === "bottle") {
          ctx.fillStyle = j.col;
          ctx.fillRect(cx - 18, jy - 62, 36, 62);
          ctx.fillRect(cx - 10, jy - 82, 20, 20);
          ctx.fillStyle = j.cap;
          ctx.fillRect(cx - 12, jy - 94, 24, 14);
          // Foil seal band + "ÖS 89,-" sticker
          ctx.fillStyle = "#eae4d2";
          ctx.fillRect(cx - 11, jy - 80, 22, 4);
          ctx.fillStyle = "#f2dc74";
          ctx.fillRect(cx - 16, jy - 36, 32, 14);
          drawPixelText(ctx, "89,-", cx - 10, jy - 32, "#24201c");
        } else {
          // Cream Jar
          ctx.fillStyle = j.col;
          ctx.fillRect(cx - 24, jy - 44, 48, 44);
          ctx.fillStyle = "rgba(255,255,255,0.25)";
          ctx.fillRect(cx - 18, jy - 38, 5, 32);
          const capShift = j.askew ? 5 : 0;
          const popY = j.askew ? -st.lidPop : 0;
          if (j.askew && st.lidPop > 4) {
            // Visible cream swirl inside open jar!
            ctx.fillStyle = "#fff8ee";
            ctx.fillRect(cx - 20, jy - 52, 40, 10);
            ctx.fillStyle = "#e6d6be";
            ctx.fillRect(cx - 10, jy - 56, 18, 6);
          }
          ctx.fillStyle = j.cap;
          ctx.fillRect(cx - 26 + capShift, jy - 62 + popY, 52, 18);
          if (j.askew) {
            ctx.fillStyle = "#261c16";
            ctx.fillRect(cx - 24, jy - 45, 18, 3);
            ctx.fillStyle = "#fff8ee";
            ctx.fillRect(cx + 8, jy - 52 + popY, 8, 5);
          } else {
            ctx.fillStyle = "#d24c4e";
            ctx.fillRect(cx + 2, jy - 30, 18, 12);
            drawPixelText(ctx, "NEU", cx + 4, jy - 27, "#fff4e8");
          }
        }
        drawPixelText(ctx, j.label, jx - Math.floor(measureText(j.label) / 2), 160, isSel ? "#fff2d0" : "#d0c8bc");
      }

      // Far-right store pillar concealing Chrome "TESTER →" stand!
      ctx.fillStyle = "#d6c8b2";
      ctx.fillRect(422, 18, 58, 198);
      ctx.fillStyle = "#b0a28c";
      ctx.fillRect(422, 18, 8, 198);
      const tSel = st.sel === 4;
      ctx.fillStyle = tSel ? "#68563a" : "#3a342c";
      ctx.fillRect(392, 54, 48, 22);
      ctx.strokeStyle = tSel ? "#f2d896" : "#a09070";
      ctx.strokeRect(392.5, 54.5, 47, 21);
      drawPixelText(ctx, "TESTER", 396, 58, tSel ? "#fff2c8" : "#d0be96");
      drawPixelText(ctx, "→", 412, 66, tSel ? "#fff2c8" : "#d0be96");

      // Mom's sleeve & hand reaching onto Nachtcreme
      if (st.seq >= 1) {
        const hx = 158;
        ctx.fillStyle = "#485c74"; // muted blue-slate 1988 coat sleeve
        ctx.fillRect(hx - 14, st.handY - 76, 28, 76);
        ctx.fillStyle = "#e6bc98";
        ctx.fillRect(hx - 18, st.handY, 36, 16);
        ctx.fillRect(hx - 20, st.handY + 6, 8, 14);
        ctx.fillRect(hx + 12, st.handY + 6, 8, 14);
      }

      // Sudden tall dark guard shadow falling diagonally across the counter!
      if (st.seq >= 3) {
        ctx.save();
        ctx.fillStyle = "rgba(10,14,22,0.58)";
        ctx.beginPath();
        ctx.moveTo(st.shadowX, 216);
        ctx.lineTo(st.shadowX + 116, 18);
        ctx.lineTo(st.shadowX + 216, 18);
        ctx.lineTo(st.shadowX + 128, 216);
        ctx.closePath();
        ctx.fill();
        ctx.restore();
      }
    },
  });
}

// =========================================================================
// 11. Ovi Sailboat Cubby & Konyha October 1988 Wall Calendar
// =========================================================================
export async function openOviCubbyScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "KINDERGARTEN · LOCKER" : "ÓVODA · SZEKRÉNYJELEM",
    hintKey: "hint_fs_close",
    draw: (ctx) => {
      // Locker door floating over dimmed kindergarten room
      ctx.fillStyle = "#7a583c";
      ctx.fillRect(136, 22, 208, 190);
      ctx.strokeStyle = "#3c281a";
      ctx.strokeRect(136.5, 22.5, 207, 189);
      // Cream painted emblem tile
      ctx.fillStyle = "#e8dfc6";
      ctx.fillRect(172, 42, 136, 118);
      ctx.strokeStyle = "#5a4432";
      ctx.strokeRect(172.5, 42.5, 135, 117);
      // Blue sea waves
      ctx.fillStyle = "#3e8cb0";
      ctx.fillRect(178, 124, 124, 30);
      ctx.fillStyle = "#8cd4ec";
      ctx.fillRect(188, 130, 26, 2);
      ctx.fillRect(248, 138, 34, 2);
      // Sailboat hull + mast + blue sail (Sea Garden nod!)
      ctx.fillStyle = "#98503c";
      ctx.fillRect(202, 110, 76, 18);
      ctx.fillRect(212, 124, 56, 6);
      ctx.fillStyle = "#5c422c";
      ctx.fillRect(236, 56, 6, 54);
      ctx.fillStyle = "#4482c8";
      ctx.beginPath();
      ctx.moveTo(242, 58);
      ctx.lineTo(278, 102);
      ctx.lineTo(242, 102);
      ctx.closePath();
      ctx.fill();
      // Nameplate
      ctx.fillStyle = "#d8caa8";
      ctx.fillRect(198, 172, 84, 20);
      drawPixelText(ctx, "BLUEM", 224, 179, "#2a201c");
    },
  });
}

export async function openKonyhaCalScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "WALL CALENDAR · OCTOBER 1988" : "FALINAPTÁR · 1988 OKTÓBER",
    hintKey: "hint_fs_close",
    draw: (ctx) => {
      // Paper sheet floating over dimmed kitchen
      const cx = 104, cy = 22, cw = 272, ch = 190;
      ctx.fillStyle = "rgba(0,0,0,0.42)";
      ctx.fillRect(cx + 4, cy + 4, cw, ch);
      ctx.fillStyle = "#ece2ca";
      ctx.fillRect(cx, cy, cw, ch);
      // Crimson header + thumbtack
      ctx.fillStyle = "#8a3c42";
      ctx.fillRect(cx, cy, cw, 28);
      ctx.fillStyle = "#d8b256";
      ctx.fillRect(cx + 132, cy + 4, 8, 6);
      const hdr = isEn ? "1988 · OCTOBER" : "1988 · OKTÓBER";
      drawPixelText(ctx, hdr, cx + Math.floor(cw / 2 - measureText(hdr) / 2), cy + 12, "#f6eedc");

      // Day headers
      const days = isEn ? ["M", "T", "W", "T", "F", "S", "S"] : ["H", "K", "Sz", "Cs", "P", "Sz", "V"];
      for (let i = 0; i < 7; i++) {
        drawPixelText(ctx, days[i], cx + 22 + i * 34, cy + 36, i >= 5 ? "#9a343a" : "#4a423a");
      }
      // October 1988 started on Saturday (index 5)
      let d = 1;
      for (let row = 0; row < 6 && d <= 31; row++) {
        for (let col = 0; col < 7 && d <= 31; col++) {
          if (row === 0 && col < 5) continue;
          const dx = cx + 22 + col * 34;
          const dy = cy + 52 + row * 19;
          const isTrip = d === 22 || d === 23;
          drawPixelText(ctx, String(d), dx, dy, isTrip ? "#8e242a" : "#3a322c");
          if (isTrip) {
            ctx.strokeStyle = "#b8323a";
            ctx.strokeRect(dx - 4.5, dy - 3.5, 19, 13);
          }
          d++;
        }
      }
      // Pencil note at bottom margin + tiny jar doodle
      drawPixelText(ctx, "Oberpullendorf — FLIDA", cx + 22, cy + 168, "#4c4a48");
      ctx.strokeStyle = "#5c5a56";
      ctx.strokeRect(cx + 220.5, cy + 160.5, 22, 16);
      ctx.strokeRect(cx + 218.5, cy + 154.5, 26, 6);
    },
  });
}

// =========================================================================
// 12. Badacsony 1987 — Fullscreen Sunlit Pier Picnic Tabletop
// =========================================================================
export async function openBadacsonyTableScreen(engine) {
  const isEn = engine.opts.lang === "en";
  await runFullscreen(engine, {
    title: isEn ? "BADACSONY · SUMMER 1987" : "BADACSONY · 1987 NYÁR",
    hintKey: "hint_fs_click",
    init: () => ({
      fishBites: 0,
      pickleCrunch: 0,
      causticT: 0,
      foamDipped: false,
      sparks: [],
      dt: 0.016,
    }),
    update: (dt, st, api, click) => {
      st.dt = dt;
      if (st.causticT > 0) st.causticT = Math.max(0, st.causticT - dt * 0.85);
      if (!click) return;

      // 1. Fried bream (sült keszeg)
      if (api.inRect(click, 24, 86, 146, 108)) {
        st.fishBites++;
        sound.play("crunch");
        for (let i = 0; i < 10; i++) {
          st.sparks.push({ x: 96 + (Math.random() - 0.5) * 44, y: 136, vx: (Math.random() - 0.5) * 32, vy: -18 - Math.random() * 14, grav: 60, life: 0.55, maxLife: 0.55, col: "#f6d476", sz: 2 });
        }
        api.say(isEn ? "Grandma" : "Mama", "bada_mama", { speakerCol: "#e8c488" });
        return;
      }
      // 2. Green kovászos uborka (pure sensory crunch + golden-emerald caustics, ZERO text!)
      if (api.inRect(click, 182, 86, 122, 108)) {
        st.pickleCrunch++;
        st.causticT = 1.0;
        sound.play("crunch");
        api.clearCaption();
        for (let i = 0; i < 12; i++) {
          st.sparks.push({ x: 242 + (Math.random() - 0.5) * 36, y: 134, vx: (Math.random() - 0.5) * 36, vy: -22 - Math.random() * 16, grav: 40, life: 0.7, maxLife: 0.7, col: i % 2 === 0 ? "#8cf06c" : "#ffe68c", sz: 2 });
        }
        return;
      }
      // 3. Grandpa's frothy beer mug
      if (api.inRect(click, 322, 74, 130, 122)) {
        st.foamDipped = true;
        engine.motifs.add("bada_foam");
        sound.play("splash");
        api.say("Bluem", "bada_foam", { speakerCol: "#e09a9c", draft: false });
        for (let i = 0; i < 10; i++) {
          st.sparks.push({ x: 382 + (Math.random() - 0.5) * 34, y: 98, vx: (Math.random() - 0.5) * 28, vy: -22 - Math.random() * 12, grav: 65, life: 0.6, maxLife: 0.6, col: "#fffcf0", sz: 2 });
        }
      }
    },
    draw: (ctx, time, st) => {
      // Live Badacsony lake shows directly behind the sunlit wooden picnic tabletop
      ctx.fillStyle = "rgba(255,244,194,0.34)";
      for (let i = 0; i < 12; i++) {
        ctx.fillRect(Math.floor((i * 42 + Math.sin(time * 1.6 + i) * 18) % VW), 38 + (i % 4) * 7, 14 + (i % 4) * 5, 1);
      }

      // Sun-warmed wooden picnic tabletop planks
      ctx.fillStyle = "#7a5234";
      ctx.fillRect(0, 70, VW, 146);
      for (let py = 70; py < 216; py += 28) {
        ctx.fillStyle = "#5a3a22";
        ctx.fillRect(0, py, VW, 2);
        ctx.fillStyle = "#8e6240";
        ctx.fillRect(0, py + 2, VW, 2);
      }

      // Sensory pickle water-caustic ripple across sunlit wood
      if (st.causticT > 0.01) {
        ctx.save();
        ctx.globalAlpha = st.causticT * 0.42;
        ctx.fillStyle = "#9ef4d8";
        for (let i = 0; i < 24; i++) {
          const rx = Math.floor(242 + Math.sin(time * 2.8 + i * 1.2) * (120 * (1.2 - st.causticT * 0.4)));
          const ry = 92 + (i * 19) % 108;
          ctx.fillRect(rx, ry, 10 + (i % 4) * 4, 2);
        }
        ctx.restore();
      }

      // 1. Fried bream (sült keszeg) on checkered wax paper
      ctx.fillStyle = "#f2ead4";
      ctx.fillRect(28, 102, 134, 84);
      ctx.fillStyle = "#c85252";
      for (let px = 28; px < 162; px += 14) {
        ctx.fillRect(px, 102, 4, 84);
      }
      // Golden crispy fish silhouette
      ctx.fillStyle = "#b8742a";
      ctx.fillRect(46, 128, 86, 30);
      ctx.fillRect(36, 134, 16, 18);
      ctx.fillRect(128, 122, 18, 42);
      ctx.fillStyle = "#e0a242";
      ctx.fillRect(52, 132, 74, 22);
      // Tiny nibbled corner after click
      if (st.fishBites > 0) {
        ctx.fillStyle = "#f2ead4";
        ctx.fillRect(60, 128, 16, 12);
      }
      // Lemon wedge
      ctx.fillStyle = "#f6dc58";
      ctx.fillRect(134, 158, 22, 16);
      drawPixelText(ctx, isEn ? "Fried bream" : "Sült keszeg", 58, 194, "#f4e6c6");

      // 2. Vivid emerald ribbed kovászos uborka in pressed-glass dish
      ctx.fillStyle = "rgba(218,244,248,0.45)";
      ctx.fillRect(190, 106, 104, 72);
      ctx.strokeStyle = "#d8eef2";
      ctx.strokeRect(190.5, 106.5, 103, 71);
      // Two bright green pickle halves
      ctx.fillStyle = "#2c8e42";
      ctx.fillRect(202, 120, 76, 18);
      ctx.fillRect(210, 146, 72, 18);
      ctx.fillStyle = "#6ce076";
      ctx.fillRect(206, 124, 68, 8);
      ctx.fillRect(214, 150, 64, 8);
      ctx.fillStyle = "#b8f48c";
      ctx.fillRect(218, 126, 44, 3);
      ctx.fillRect(224, 152, 42, 3);
      drawPixelText(ctx, isEn ? "Pickle" : "Uborka", 224, 194, "#f4e6c6");

      // 3. Heavy glass beer mug with thick white foam
      ctx.fillStyle = "#3a2e22";
      ctx.fillRect(352, 178, 66, 8);
      // Handle
      ctx.fillStyle = "#d8e6ea";
      ctx.fillRect(418, 108, 20, 54);
      ctx.fillStyle = "#7a5234";
      ctx.fillRect(418, 118, 10, 34);
      // Amber glass body
      ctx.fillStyle = "#d89228";
      ctx.fillRect(354, 104, 64, 76);
      ctx.fillStyle = "#f2bc44";
      ctx.fillRect(362, 108, 18, 66);
      ctx.fillStyle = "#b46c18";
      ctx.fillRect(398, 108, 14, 66);
      // Thick white foam crown
      ctx.fillStyle = "#fffcf2";
      ctx.fillRect(348, 84, 76, 24);
      ctx.fillRect(356, 78, 56, 10);
      if (st.foamDipped) {
        // Little dipped fingertip mark in foam!
        ctx.fillStyle = "#e6dcc2";
        ctx.fillRect(378, 84, 12, 10);
        ctx.fillStyle = "#fffcf2";
        ctx.fillRect(348, 108, 6, 18);
      }
      drawPixelText(ctx, isEn ? "Beer foam" : "Sörhab", 368, 194, "#f4e6c6");

      if (st.sparks.length > 0) fs_drawSparks(ctx, st.sparks, st.dt);
    },
  });
}
