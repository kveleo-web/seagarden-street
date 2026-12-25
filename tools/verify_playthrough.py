#!/usr/bin/env python3
"""End-to-end headless Chromium verification & screenshot capture for Sea Garden dist/index.html.

Asserts ZERO console.error and ZERO pageerror across all scenes and options.
Exercises new playable mechanics: canteen bites -> water-ripple wipe -> rainy highway drive,
interactive Marci HTML footer, and playable 4-jar FLIDA tester counter.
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
    page.wait_for_timeout(500)
    page.keyboard.press("ArrowRight")
    page.wait_for_timeout(160)
    page.keyboard.press("Enter")
    page.wait_for_timeout(360)
    for _ in range(scene_index):
        page.keyboard.press("ArrowDown")
        page.wait_for_timeout(100)
    page.keyboard.press("Enter")
    page.wait_for_timeout(1050)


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

            # 1. Title screen (HU) + wet puddle splashes
            page.goto(url, wait_until="load")
            page.evaluate("() => localStorage.clear()")
            page.reload(wait_until="load")
            page.wait_for_timeout(750)
            page.screenshot(path=os.path.join(out_dir, "01_title.png"))

            # Verify Options menu + live EN toggle + clean Escape back to Title
            page.keyboard.press("ArrowRight")
            page.keyboard.press("ArrowRight")
            page.wait_for_timeout(120)
            page.keyboard.press("Enter")
            page.wait_for_timeout(250)
            page.keyboard.press("Enter")  # HU -> EN
            page.wait_for_timeout(200)
            page.screenshot(path=os.path.join(out_dir, "15_options_en.png"))
            page.keyboard.press("Escape")
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "16_title_en.png"))

            # 2. Lakas reggel (olive-charcoal Bluem + bearded dreadlocked Terrence + amber lamp motes)
            run_scene_via_menu(page, url, 0, "hu")
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(2400)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(180)
            page.keyboard.press("Space")
            page.wait_for_timeout(650)
            page.screenshot(path=os.path.join(out_dir, "02_lakas_reggel.png"))

            # 3. Utca reggel (twilight indigo + amber BOMIDO reflection + puddles)
            run_scene_via_menu(page, url, 1, "hu")
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(3700)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(200)
            page.screenshot(path=os.path.join(out_dir, "03_utca_reggel.png"))

            # 4. Iroda (Marci interactive inc_tool.html footer + Nora 12:xx bar + Klara)
            run_scene_via_menu(page, url, 2, "hu")
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(2000)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(150)
            page.keyboard.press("Space")
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "04_iroda_footer.png"))
            page.keyboard.press("Space")  # Trigger footer delete -> TAMPERED WITH / LOCKED!
            page.wait_for_timeout(1100)
            page.screenshot(path=os.path.join(out_dir, "04_iroda.png"))

            # 5. Kantin (playable bites -> aquamarine caustics) -> radial water ripple -> playable highway drive!
            run_scene_via_menu(page, url, 3, "hu")
            page.wait_for_timeout(450)
            page.keyboard.press("Space")
            page.wait_for_timeout(700)
            page.keyboard.press("Space")
            page.wait_for_timeout(700)
            page.screenshot(path=os.path.join(out_dir, "05_kantin.png"))
            page.keyboard.press("Space")
            page.wait_for_timeout(680)
            page.keyboard.press("Space")  # 4th bite triggers concentric water-ripple wipe!
            page.wait_for_timeout(2500)
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(900)
            page.screenshot(path=os.path.join(out_dir, "06_auto_drive.png"))
            page.keyboard.up("ArrowRight")

            # 6. FLIDA 1988 (walk right to Mom -> open playable 4-jar tester counter!)
            run_scene_via_menu(page, url, 4, "hu")
            page.wait_for_timeout(900)
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(2100)
            page.keyboard.up("ArrowRight")
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "07_flida.png"))
            page.evaluate("""() => {
                const e = window.__SG_ENGINE__;
                const b = e.actors.find(a => a.id === 'bluem');
                if (b) b.x = 368;
            }""")
            page.wait_for_timeout(1800)
            page.keyboard.press("Space")
            page.wait_for_timeout(1600)
            page.keyboard.press("Space")  # Complete f_a2 text reveal if needed
            page.wait_for_timeout(200)
            page.keyboard.press("Space")  # Dismiss f_a2 -> open playable 4-jar tray!
            page.wait_for_timeout(600)
            page.screenshot(path=os.path.join(out_dir, "07b_flida_counter.png"))

            # 7. Ovi 1988
            run_scene_via_menu(page, url, 5, "hu")
            page.wait_for_timeout(1100)
            page.screenshot(path=os.path.join(out_dir, "08_ovi.png"))

            # 8. Konyha 1988
            run_scene_via_menu(page, url, 6, "hu")
            page.keyboard.down("ArrowLeft")
            page.wait_for_timeout(1500)
            page.keyboard.up("ArrowLeft")
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "09_konyha.png"))

            # 9. BOMIDO evening (Path 3 outside) + Path 1 inside behind glass mullions w/ [8, 9] reach
            run_scene_via_menu(page, url, 7, "hu")
            page.wait_for_timeout(2600)
            page.screenshot(path=os.path.join(out_dir, "10_bomido_este.png"))
            page.evaluate("""() => {
                const e = window.__SG_ENGINE__;
                const b = e.actors.find(a => a.id === 'bluem');
                if (b) { b.x = 242; b.y = 222; b.z = 12; b.setAnim([8, 9], 2); }
            }""")
            page.wait_for_timeout(200)
            page.screenshot(path=os.path.join(out_dir, "14_bomido_inside_p1.png"))

            # 10. Lakas evening (cobalt rain + crisp lamp shade + Terrence)
            run_scene_via_menu(page, url, 8, "hu")
            page.wait_for_timeout(2300)
            page.screenshot(path=os.path.join(out_dir, "11_lakas_este.png"))

            # 11. Intermezzo: Lift -> golden sunlight wipe -> Badacsony 1987!
            run_scene_via_menu(page, url, 9, "hu")
            page.wait_for_timeout(1100)
            page.screenshot(path=os.path.join(out_dir, "12_lift.png"))
            page.wait_for_timeout(4800)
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
