#!/usr/bin/env python3
"""Playwright visual QA for Sea Garden v10 (18 screenshots at exact 3x = 960x540 + embed check)."""
from __future__ import annotations

import os
import sys
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIST_URL = "file://" + os.path.join(ROOT, "dist", "index.html")
EMBED_URL = "file:///home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/a23c66e5-d12e-439e-8b2f-77aec2670b23/sea_garden.html"
OUT = "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/a23c66e5-d12e-439e-8b2f-77aec2670b23/scratch/qa_v10"


def shot(page, name: str) -> None:
    path = os.path.join(OUT, f"{name}.png")
    page.screenshot(path=path)
    print("SHOT:", name)


def jump(browser, id_name: str, wait_ms: int = 1200, state_patch: dict | None = None, setup_js: str | None = None):
    page = browser.new_page(viewport={"width": 960, "height": 540})
    errors: list[str] = []
    page.on("console", lambda m: errors.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)
    page.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))
    page.goto(DIST_URL, wait_until="load")
    page.wait_for_function("() => window.__SG_ENGINE__ && window.__SG_ENGINE__.inMenu")
    if state_patch:
        page.evaluate("(p) => Object.assign(window.__SG_ENGINE__.state, p)", state_patch)
    page.evaluate("(id) => { window.__SG_JUMP__(id); }", id_name)
    page.wait_for_timeout(wait_ms)
    if setup_js:
        page.evaluate(setup_js)
        page.wait_for_timeout(250)
    return page, errors


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    all_errors: list[str] = []

    with sync_playwright() as pw:
        browser = pw.chromium.launch(headless=True)

        # 01 Title screen
        p = browser.new_page(viewport={"width": 960, "height": 540})
        p.on("console", lambda m: all_errors.append(f"01 console.{m.type}: {m.text}") if m.type == "error" else None)
        p.on("pageerror", lambda e: all_errors.append(f"01 pageerror: {e}"))
        p.goto(DIST_URL, wait_until="load")
        p.wait_for_function("() => window.__SG_ENGINE__ && window.__SG_ENGINE__.inMenu")
        p.wait_for_timeout(600)
        shot(p, "01_title")
        # Also verify keyboard open scene picker briefly (press Down + Space)
        p.close()

        # 02 Kantin (eat 2 cucumber slices on foreground tabletop so FranChia mood visible)
        p, e = jump(browser, "kantin", wait_ms=1100)
        p.mouse.click(490, 428)
        p.wait_for_timeout(250)
        p.mouse.click(510, 428)
        p.wait_for_timeout(300)
        shot(p, "02_kantin")
        all_errors.extend([f"02 {x}" for x in e]); p.close()

        # 03 Auto hatul (left side foggy window wiped + passing guard)
        p, e = jump(browser, "auto", wait_ms=900)
        p.keyboard.press("ArrowLeft")
        p.wait_for_timeout(450)
        # Wipe a streak diagonally across left foggy glass
        p.mouse.move(260, 180)
        p.mouse.down()
        for step in range(10):
            p.mouse.move(260 + step * 44, 180 + (step % 3) * 28)
            p.wait_for_timeout(30)
        p.mouse.up()
        p.wait_for_timeout(2600)
        shot(p, "03_auto_hatul_para")
        all_errors.extend([f"03 {x}" for x in e]); p.close()

        # 04 Flida (wide scroll + wet dog + Szócetli slip toast)
        p, e = jump(browser, "flida", wait_ms=1000)
        p.keyboard.down("ArrowLeft")
        p.wait_for_timeout(650)
        p.keyboard.up("ArrowLeft")
        p.keyboard.press("Space")
        p.wait_for_timeout(350)
        shot(p, "04_flida_szocetli")
        all_errors.extend([f"04 {x}" for x in e]); p.close()

        # 05 Ovi kint (rocket climb + window child waving)
        p, e = jump(browser, "ovi", wait_ms=900)
        p.keyboard.down("ArrowRight")
        p.wait_for_timeout(1100)
        p.keyboard.up("ArrowRight")
        p.keyboard.press("Space")
        p.wait_for_timeout(200)
        p.keyboard.down("ArrowUp")
        p.wait_for_timeout(550)
        p.keyboard.up("ArrowUp")
        p.wait_for_timeout(250)
        shot(p, "05_ovi_kint_rocket")
        all_errors.extend([f"05 {x}" for x in e]); p.close()

        # 06 Konyha (golden lamp + horned Anyu wall shadow — jump via scene shortcut after quick mock)
        p = browser.new_page(viewport={"width": 960, "height": 540})
        errs = []
        p.on("console", lambda m: errs.append(f"06 console.{m.type}: {m.text}") if m.type == "error" else None)
        p.on("pageerror", lambda e: errs.append(f"06 pageerror: {e}"))
        p.goto(DIST_URL, wait_until="load")
        p.wait_for_function("() => window.__SG_ENGINE__ && window.__SG_ENGINE__.inMenu")
        p.evaluate("""() => {
          window.__SG_CANCEL_TITLE__ = true;
          const eng = window.__SG_ENGINE__;
          eng.clearScene(); eng.inMenu = false; eng.bg = 'konyha'; eng.fade = 0;
          eng.lights = [{ x: 238, r: 96, col: '#ffd488' }];
          eng.addParticles('rain', { x: 22, y: 22, w: 66, h: 52 }, 22, ['#8fa6c2', '#6c82a0']);
          eng.addActor({ id: 'bluem', sheet: 'bluem_ovis', fw: 22, fh: 34, x: 222, y: 158, frames: [0, 1], fps: 1.5, z: 12 });
          const aK = eng.addActor({ id: 'anyu', sheet: 'anyu', fw: 28, fh: 48, x: 146, y: 154, frames: [0, 1], fps: 1.3, z: 11 });
          eng.addShadow({ actor: aK, wallX: 102, wallY: 156, scale: 1.24, demon: 0.9, alpha: 0.44 });
          eng.sayNow(aK, 'h_2', { instant: true });
        }""")
        p.wait_for_timeout(500)
        shot(p, "06_konyha_lamp")
        all_errors.extend(errs); p.close()

        # 07 Bomido (hand cream rubbing close-up + counter clerk behind lip!)
        p, e = jump(browser, "bomido", wait_ms=900)
        p.keyboard.down("ArrowRight")
        p.wait_for_timeout(1600)
        p.keyboard.up("ArrowRight")
        p.wait_for_timeout(300)
        shot(p, "07_bomido_cream")
        all_errors.extend([f"07 {x}" for x in e]); p.close()

        # 08 Halasbode (backlit golden sun + silhouettes + Bayer fish shadow)
        p, e = jump(browser, "bode", wait_ms=1000)
        # Skip lift quickly
        p.keyboard.press("Space")
        p.wait_for_timeout(1300)
        shot(p, "08_halasbode_backlight")
        all_errors.extend([f"08 {x}" for x in e]); p.close()

        # 09 Homokvar (falling sand built mound + wet blue + ladybird)
        p, e = jump(browser, "homokvar", wait_ms=900)
        # Pile some sand center
        for _ in range(5):
            p.mouse.click(480, 340)
            p.wait_for_timeout(80)
        p.mouse.click(270, 460)  # bucket slip at y=148
        p.mouse.click(480, 340)
        p.mouse.click(420, 460)  # spade slip at y=148
        p.mouse.click(510, 310)
        p.wait_for_timeout(400)
        shot(p, "09_homokvar_physics")
        all_errors.extend([f"09 {x}" for x in e]); p.close()

        # 10 Nyaralo (warm petals + Ingrid/Heidi/Ute + faded bold choice from swallowed=2!)
        p, e = jump(browser, "nyaralo", wait_ms=400, state_patch={"swallowed": 2})
        p.wait_for_function("() => window.__SG_ENGINE__.fade < 0.05")
        p.wait_for_timeout(200)
        for _ in range(25):
            if p.evaluate("() => window.__SG_ENGINE__.bubbles.length > 0"):
                p.keyboard.press("Space")
            p.wait_for_timeout(140)
        p.wait_for_timeout(350)
        shot(p, "10_nyaralo_petals")
        all_errors.extend([f"10 {x}" for x in e]); p.close()

        # 11 Puszta (pony jump over bale + black puli chasing)
        p, e = jump(browser, "puszta", wait_ms=950)
        p.keyboard.press("Space")
        p.wait_for_timeout(180)
        shot(p, "11_puszta_gallop")
        all_errors.extend([f"11 {x}" for x in e]); p.close()

        # 12 Level -> Bleibe Academy training skit (Sonka Ottó!)
        p, e = jump(browser, "level", wait_ms=2600, state_patch={"patko": True})
        p.keyboard.press("Space")  # dismiss reminder popup into Sonka Ottó
        p.wait_for_timeout(500)
        shot(p, "12_level_bleibe_skit")
        all_errors.extend([f"12 {x}" for x in e]); p.close()

        # 13 Tancora (Anyu in sunlit doorway + teacher + Bluem + 6 girls + mirror reflection)
        p, e = jump(browser, "tanc", wait_ms=950)
        p.keyboard.press("ArrowUp")
        p.wait_for_timeout(300)
        shot(p, "13_tancora_anyu")
        all_errors.extend([f"13 {x}" for x in e]); p.close()

        # 14 Fius haz 8-bit CRT platformer
        p, e = jump(browser, "fius", wait_ms=1100)
        p.wait_for_timeout(200)
        shot(p, "14_fius_haz_8bit_and_roofs")
        all_errors.extend([f"14 {x}" for x in e]); p.close()

        # 15 Tabor movie frame + 15b Solo aging shadow!
        p, e = jump(browser, "tabor", wait_ms=900)
        p.wait_for_function("() => window.__SG_ENGINE__.fade < 0.05")
        for _ in range(10):
            if p.evaluate("() => window.__SG_ENGINE__.bubbles.length > 0"):
                p.keyboard.press("Space")
            p.wait_for_timeout(140)
        p.mouse.click(400, 120)
        p.wait_for_timeout(150)
        p.mouse.click(860, 180)
        p.wait_for_timeout(500)
        shot(p, "15_tabor_movie")
        for _ in range(36):
            if p.evaluate("() => window.__SG_ENGINE__.bubbles.length > 0"):
                p.keyboard.press("Space")
            p.wait_for_timeout(140)
        p.wait_for_timeout(2400)
        shot(p, "15b_szolo_shadow")
        all_errors.extend([f"15 {x}" for x in e]); p.close()

        # 16 Holland gep real 32x24 paint canvas (swatches at y=136..152 -> 432!)
        p, e = jump(browser, "gep", wait_ms=950)
        p.keyboard.press("ArrowDown")
        p.wait_for_timeout(80)
        p.keyboard.press("ArrowDown")
        p.wait_for_timeout(80)
        p.keyboard.press("Space")
        p.wait_for_timeout(300)
        p.mouse.click(504, 432)  # green swatch
        p.wait_for_timeout(100)
        p.mouse.move(320, 260)
        p.mouse.down()
        for k in range(12):
            p.mouse.move(320 + k * 28, 260 - k * 10)
            p.wait_for_timeout(25)
        p.mouse.up()
        p.wait_for_timeout(200)
        shot(p, "16_holland_gep_paint")

        # 17 Finale (click Done at x=210->630, y=144->432 -> exact 32x24 artwork framed on wall + own shadow!)
        p.mouse.click(630, 432)
        p.wait_for_timeout(1800)
        shot(p, "17_finale_own_shadow")
        all_errors.extend([f"16-17 {x}" for x in e]); p.close()

        # 18 Embed check (bodyH <= 450, HU -> EN toggle)
        ep = browser.new_page(viewport={"width": 720, "height": 540})
        ep.on("console", lambda m: all_errors.append(f"18 console.{m.type}: {m.text}") if m.type == "error" else None)
        ep.on("pageerror", lambda e: all_errors.append(f"18 pageerror: {e}"))
        ep.goto(EMBED_URL, wait_until="load")
        ep.wait_for_function("() => window.__SG_ENGINE__ && window.__SG_ENGINE__.inMenu")
        ep.wait_for_timeout(500)
        body_h = ep.evaluate("() => document.body.getBoundingClientRect().height")
        lang_before = ep.evaluate("() => window.__SG_ENGINE__.opts.lang")
        ep.click("#btn-lang")
        ep.wait_for_timeout(250)
        lang_after = ep.evaluate("() => window.__SG_ENGINE__.opts.lang")
        shot(ep, "18_embed_v10")
        print(f"EMBED_CHECK bodyH={body_h:.1f} lang={lang_before}->{lang_after}")
        assert body_h <= 450, f"Embed too tall: {body_h}"
        assert lang_before == "hu" and lang_after == "en", f"Lang toggle failed: {lang_before}->{lang_after}"
        ep.close()

        browser.close()

    print("TOTAL_ERRORS:", len(all_errors))
    for err in all_errors:
        print("  ERR:", err)
    if all_errors:
        sys.exit(1)


if __name__ == "__main__":
    main()
