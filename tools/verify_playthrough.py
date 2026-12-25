#!/usr/bin/env python3
"""End-to-end headless Chromium verification & screenshot capture for Sea Garden v5 (fullscreen close-ups).

Asserts ZERO console.error and ZERO pageerror across all 12 fullscreen screens, word-tiles, and inline embed.
"""
from __future__ import annotations

import functools
import http.server
import os
import socketserver
import sys
import threading
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIST = os.path.join(ROOT, "dist")


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        pass


def start_server(directory: str):
    handler = functools.partial(QuietHandler, directory=directory)
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    t = threading.Thread(target=httpd.serve_forever, daemon=True)
    t.start()
    return httpd, port


def run_scene_via_menu(page, url: str, scene_index: int, lang: str = "hu"):
    page.goto(url, wait_until="load")
    page.evaluate(f"() => localStorage.setItem('seagarden_opts', JSON.stringify({{lang:'{lang}',vol:7,tempo:2}}))")
    page.reload(wait_until="load")
    page.wait_for_timeout(460)
    page.keyboard.press("ArrowRight")
    page.wait_for_timeout(160)
    page.keyboard.press("Enter")
    page.wait_for_timeout(500)
    for _ in range(scene_index):
        page.keyboard.press("ArrowDown")
        page.wait_for_timeout(100)
    page.keyboard.press("Enter")
    page.wait_for_timeout(1200)


def move_bluem(page, x: int):
    page.evaluate(f"() => {{ const b = window.__SG_ENGINE__.actors.find(a => a.id === 'bluem'); if (b) b.x = {x}; }}")
    page.wait_for_timeout(180)


def click_v(page, vx: int, vy: int):
    """Click at virtual 480x270 canvas coordinates."""
    box = page.locator("#game").bounding_box()
    page.mouse.click(box["x"] + (vx / 480.0) * box["width"], box["y"] + (vy / 270.0) * box["height"])


def wait_until(page, js_expr: str, timeout_ms: int = 12000, step_ms: int = 120, press_space: bool = False):
    elapsed = 0
    while elapsed < timeout_ms:
        if page.evaluate(js_expr):
            return True
        if press_space:
            page.keyboard.press("Space")
        page.wait_for_timeout(step_ms)
        elapsed += step_ms
    return False


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "scratch_qa_v5")
    os.makedirs(out_dir, exist_ok=True)
    httpd, port = start_server(DIST)
    url = f"http://127.0.0.1:{port}/index.html"
    errors = []

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(
                executable_path="/usr/bin/google-chrome",
                headless=True,
                args=["--no-sandbox", "--disable-dev-shm-usage", "--use-gl=angle", "--use-angle=swiftshader"],
            )
            ctx = browser.new_context(viewport={"width": 960, "height": 540})
            page = ctx.new_page()
            page.on("console", lambda m: errors.append(f"CONSOLE {m.type}: {m.text}") if m.type == "error" else None)
            page.on("pageerror", lambda e: errors.append(f"PAGEERROR: {e}"))

            # 1. Lakás: POGGEL fullscreen shirt + live stream chat
            run_scene_via_menu(page, url, 0, "hu")
            move_bluem(page, 248)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(900)
            click_v(page, 102, 197)  # forest green swatch (should NOT switch Terrence -> Bluem!)
            page.wait_for_timeout(350)
            page.screenshot(path=os.path.join(out_dir, "fs_poggel.png"))

            # 2. Lakás: Playable 1-octave dusty piano (press 3 keys to wake it!)
            page.keyboard.press("Escape")
            page.wait_for_timeout(240)
            move_bluem(page, 74)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(260)
            page.keyboard.press("Digit1")
            page.wait_for_timeout(120)
            page.keyboard.press("Digit3")
            page.wait_for_timeout(120)
            page.keyboard.press("Digit5")
            page.wait_for_timeout(900)
            page.screenshot(path=os.path.join(out_dir, "fs_piano.png"))

            # 3. Lakás: Expired 2009 driver's license
            page.keyboard.press("Escape")
            page.wait_for_timeout(240)
            move_bluem(page, 344)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(900)
            page.screenshot(path=os.path.join(out_dir, "fs_jogsi.png"))

            # 4. Utca: BOMIDO <-> 1988 FLIDA myopia focus tuner (tuned deep to 1988!)
            run_scene_via_menu(page, url, 1, "hu")
            move_bluem(page, 240)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(300)
            click_v(page, 392, 199)  # tune slider to ~0.90 (should stay at 1988!)
            page.wait_for_timeout(900)
            page.screenshot(path=os.path.join(out_dir, "fs_bomido_focus.png"))

            # 5. Iroda: Marci split-screen HTML/JS + footer lock
            run_scene_via_menu(page, url, 2, "hu")
            move_bluem(page, 148)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(300)
            click_v(page, 120, 104)  # edit Date -> 2026-10-19 OK (should NOT lock footer!)
            page.wait_for_timeout(320)
            page.screenshot(path=os.path.join(out_dir, "fs_marci_html.png"))
            click_v(page, 80, 192)  # tamper © Marci 2026 footer
            page.wait_for_timeout(800)
            page.screenshot(path=os.path.join(out_dir, "fs_marci_locked.png"))

            # 6. Iroda: Nóra AI day-optimizer smartphone + upgraded sandwich
            run_scene_via_menu(page, url, 2, "hu")
            move_bluem(page, 256)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(280)
            click_v(page, 320, 188)  # optimize step 1
            page.wait_for_timeout(160)
            click_v(page, 320, 188)  # optimize step 2 (4-min lunch!)
            page.wait_for_timeout(300)
            page.screenshot(path=os.path.join(out_dir, "fs_nora_cal.png"))

            # 7. Iroda: Klára real Monday vs AI Avatar Studio (PÁRIZS w/ Eiffel Tower!)
            run_scene_via_menu(page, url, 2, "hu")
            move_bluem(page, 326)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(450)
            click_v(page, 355, 194)  # PÁRIZS preset
            page.wait_for_timeout(550)
            page.screenshot(path=os.path.join(out_dir, "fs_klara_ai.png"))

            # 8. Iroda: Zsófi Wuggle AI chat + flipped 30° sweater care tag!
            run_scene_via_menu(page, url, 2, "hu")
            move_bluem(page, 394)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(300)
            click_v(page, 120, 188)  # send prompt
            page.wait_for_timeout(850)
            click_v(page, 355, 188)  # flip sweater care tag -> 30°!
            page.wait_for_timeout(350)
            page.screenshot(path=os.path.join(out_dir, "fs_zsofi_tag.png"))

            # 9. FLIDA 1988: Fullscreen illuminated perfumery counter + Mom's hand!
            run_scene_via_menu(page, url, 4, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'flida'", 4000)
            # Teleport both Mom & Bluem to counter right away
            page.evaluate("""() => {
                const a = window.__SG_ENGINE__.actors.find(x => x.id === 'anyu');
                const b = window.__SG_ENGINE__.actors.find(x => x.id === 'bluem');
                if (a) a.x = 392;
                if (b) b.x = 382;
            }""")
            page.wait_for_timeout(350)
            page.keyboard.press("Space")
            ok_flida = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 6500, 160, press_space=True)
            print("FLIDA fullscreen:", ok_flida)
            page.wait_for_timeout(500)
            page.screenshot(path=os.path.join(out_dir, "fs_flida_counter.png"))
            page.keyboard.press("Space")  # trigger Mom's hand on Nachtcreme!
            page.wait_for_timeout(480)
            page.screenshot(path=os.path.join(out_dir, "fs_flida_mom_hand.png"))

            # 10. Ovi 1988: Circle dialogue word-tiles (szócetlik)!
            run_scene_via_menu(page, url, 5, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'ovi'", 4000)
            move_bluem(page, 146)
            page.keyboard.press("Space")
            ok_ovi = wait_until(page, "() => window.__SG_ENGINE__.hintKey === 'hint_talk'", 9000, 200, press_space=True)
            print("OVI timing beat:", ok_ovi)
            page.wait_for_timeout(500)
            page.screenshot(path=os.path.join(out_dir, "fs_ovi_tiles.png"))

            # 11. Konyha 1988: Fullscreen October 1988 wall calendar
            run_scene_via_menu(page, url, 6, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'konyha'", 4000)
            move_bluem(page, 318)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(350)
            page.screenshot(path=os.path.join(out_dir, "fs_konyha_cal.png"))

            # 12. Badacsony 1987: Pier alignment + fullscreen picnic tabletop!
            run_scene_via_menu(page, url, 9, "hu")
            ok_bada = wait_until(page, "() => window.__SG_ENGINE__.bg === 'badacsony'", 8000, 150)
            print("BADACSONY bg reached:", ok_bada, "actual bg:", page.evaluate("() => window.__SG_ENGINE__.bg"))
            page.wait_for_timeout(1200)
            page.screenshot(path=os.path.join(out_dir, "badacsony_pier.png"))
            move_bluem(page, 184)
            page.keyboard.press("Space")
            ok_tbl = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            print("BADACSONY table fullscreen:", ok_tbl)
            page.wait_for_timeout(350)
            click_v(page, 96, 140)   # fried bream -> Grandma whisper
            page.wait_for_timeout(450)
            click_v(page, 386, 130)  # beer foam -> Brrr!
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "fs_badacsony_table.png"))

            # 13. Check inline sea_garden.html embed sizing & zero errors
            art_dir = os.path.dirname(os.path.dirname(out_dir))
            embed_path = os.path.join(art_dir, "sea_garden.html")
            if os.path.exists(embed_path):
                e_httpd, e_port = start_server(art_dir)
                try:
                    page.set_viewport_size({"width": 740, "height": 460})
                    page.goto(f"http://127.0.0.1:{e_port}/sea_garden.html", wait_until="load")
                    page.wait_for_timeout(800)
                    dims = page.evaluate("""() => {
                        const c = document.getElementById("game");
                        const r = c.getBoundingClientRect();
                        return {cw: Math.round(r.width), ch: Math.round(r.height), bodyH: Math.round(document.body.getBoundingClientRect().height), ok: !!window.__SG_ENGINE__};
                    }""")
                    print("EMBED DIMS:", dims)
                    assert dims["ok"] and dims["bodyH"] <= 450, f"bad embed dims: {dims}"
                    page.screenshot(path=os.path.join(out_dir, "embed_v5.png"))
                finally:
                    e_httpd.shutdown()

            browser.close()
    finally:
        httpd.shutdown()

    print(f"Captured v5 screenshots to {out_dir}")
    if errors:
        print("ERRORS FOUND:")
        for e in errors:
            print("  ", e)
        sys.exit(1)
    print("ZERO console/page errors!")


if __name__ == "__main__":
    main()
