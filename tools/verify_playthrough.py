#!/usr/bin/env python3
"""End-to-end headless Chromium verification & screenshot capture for Sea Garden dist/index.html.

Asserts ZERO console.error and ZERO pageerror across all scenes and options.
Captures crisp 960x540 (2x integer scale) PNGs for visual inspection.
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
    page.wait_for_timeout(420)
    # Move title menu selection right once -> Scenes, press Enter
    page.keyboard.press("ArrowRight")
    page.wait_for_timeout(120)
    page.keyboard.press("Enter")
    page.wait_for_timeout(200)
    for _ in range(scene_index):
        page.keyboard.press("ArrowDown")
        page.wait_for_timeout(70)
    page.keyboard.press("Enter")
    page.wait_for_timeout(950)


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "scratch_qa")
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

            # 1. Title screen (HU)
            page.goto(url, wait_until="load")
            page.evaluate("() => localStorage.clear()")
            page.reload(wait_until="load")
            page.wait_for_timeout(700)
            page.screenshot(path=os.path.join(out_dir, "01_title.png"))

            # Verify Options menu + live EN toggle + clean Escape back to Title (NO Pause overlay!)
            page.keyboard.press("ArrowRight")
            page.keyboard.press("ArrowRight")
            page.wait_for_timeout(100)
            page.keyboard.press("Enter")
            page.wait_for_timeout(200)
            page.keyboard.press("Enter")  # HU -> EN
            page.wait_for_timeout(200)
            page.screenshot(path=os.path.join(out_dir, "15_options_en.png"))
            page.keyboard.press("Escape")
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "16_title_en.png"))

            # 2. Lakas reggel (HU accented glyphs!)
            run_scene_via_menu(page, url, 0, "hu")
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(2300)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(200)
            page.keyboard.press("Space")
            page.wait_for_timeout(700)
            page.screenshot(path=os.path.join(out_dir, "02_lakas_reggel.png"))

            # 3. Utca reggel (walk right past BOMIDO window to trigger 1988 FLIDA reflection)
            run_scene_via_menu(page, url, 1, "hu")
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(3700)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(120)
            page.screenshot(path=os.path.join(out_dir, "03_utca_reggel.png"))

            # 4. Iroda (walk to Marci & interact in HU)
            run_scene_via_menu(page, url, 2, "hu")
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(1950)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(150)
            page.keyboard.press("Space")
            page.wait_for_timeout(1000)
            page.screenshot(path=os.path.join(out_dir, "04_iroda.png"))

            # 5. Kantin (wait for water caustics to bloom!)
            run_scene_via_menu(page, url, 3, "hu")
            page.wait_for_timeout(3300)
            page.screenshot(path=os.path.join(out_dir, "05_kantin.png"))
            # Wait into mid fog dissolve (uborka -> tavacska)
            page.wait_for_timeout(3300)
            page.screenshot(path=os.path.join(out_dir, "06_atcsuszas_dissolve.png"))
            # Wait cleanly through auto_taj section (tavacska -> szelvedo -> auto_taj ~5s more)
            page.wait_for_timeout(5300)
            page.screenshot(path=os.path.join(out_dir, "06b_auto_taj.png"))

            # 6. FLIDA 1988 (walk right so Mom and child Bluem stand clearly in the shop)
            run_scene_via_menu(page, url, 4, "hu")
            page.wait_for_timeout(900)
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(2000)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "07_flida.png"))

            # 7. Ovi 1988 (circle dialogue in HU with accented letters!)
            run_scene_via_menu(page, url, 5, "hu")
            page.wait_for_timeout(1000)
            page.screenshot(path=os.path.join(out_dir, "08_ovi.png"))

            # 8. Konyha 1988 (Mom cleanly beside sink + cucumber salad bowl on table)
            run_scene_via_menu(page, url, 6, "hu")
            page.keyboard.down("ArrowLeft")
            page.wait_for_timeout(1600)
            page.keyboard.up("ArrowLeft")
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "09_konyha.png"))

            # 9. BOMIDO evening (Path 3 outside hesitation)
            run_scene_via_menu(page, url, 7, "hu")
            page.wait_for_timeout(2600)
            page.screenshot(path=os.path.join(out_dir, "10_bomido_este.png"))

            # 10. BOMIDO Path 1 inside behind glass mullions
            page.evaluate("""() => {
                const e = window.__SG_ENGINE__;
                const b = e.actors.find(a => a.id === 'bluem');
                if (b) { b.x = 242; b.y = 222; b.z = 12; b.setAnim([6, 7], 2); }
            }""")
            page.wait_for_timeout(200)
            page.screenshot(path=os.path.join(out_dir, "14_bomido_inside_p1.png"))

            # 11. Lakas evening (Path 3 quiet warm lamp-lit scene with Terrence!)
            run_scene_via_menu(page, url, 8, "hu")
            page.wait_for_timeout(2300)
            page.screenshot(path=os.path.join(out_dir, "11_lakas_este.png"))

            # 12. Intermezzo: Elevator -> 1987 Badacsony!
            run_scene_via_menu(page, url, 9, "hu")
            page.wait_for_timeout(1200)
            page.screenshot(path=os.path.join(out_dir, "12_lift.png"))
            page.wait_for_timeout(6000)
            page.screenshot(path=os.path.join(out_dir, "13_badacsony.png"))

            browser.close()
    finally:
        httpd.shutdown()

    print(f"Captured screenshots to {out_dir}")
    if errors:
        print("ERRORS FOUND:")
        for e in errors:
            print("  ", e)
        sys.exit(1)
    print("ZERO console/page errors!")


if __name__ == "__main__":
    main()
