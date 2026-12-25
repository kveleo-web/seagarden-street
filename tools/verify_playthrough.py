#!/usr/bin/env python3
"""End-to-end headless Chromium verification & screenshot capture for Sea Garden v3 (rich world).

Asserts ZERO console.error and ZERO pageerror across all scenes and new playful objects.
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
    page.wait_for_timeout(480)
    page.keyboard.press("ArrowRight")
    page.wait_for_timeout(140)
    page.keyboard.press("Enter")
    page.wait_for_timeout(340)
    for _ in range(scene_index):
        page.keyboard.press("ArrowDown")
        page.wait_for_timeout(90)
    page.keyboard.press("Enter")
    page.wait_for_timeout(1050)


def move_bluem(page, x: int):
    page.evaluate(f"() => {{ const b = window.__SG_ENGINE__.actors.find(a => a.id === 'bluem'); if (b) b.x = {x}; }}")
    page.wait_for_timeout(160)


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "scratch_qa_v4")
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

            # 1. Lakas reggel: POGGEL medieval cat postcard!
            run_scene_via_menu(page, url, 0, "hu")
            move_bluem(page, 248)
            page.keyboard.press("Space")
            page.wait_for_timeout(350)
            page.screenshot(path=os.path.join(out_dir, "02_lakas_cat.png"))

            # 2. Iroda: Marci 2-row inc_tool.html + Zsófi 30°C chat!
            run_scene_via_menu(page, url, 2, "hu")
            move_bluem(page, 148)
            page.keyboard.press("Space")
            page.wait_for_timeout(280)
            page.screenshot(path=os.path.join(out_dir, "04_iroda_marci2.png"))

            run_scene_via_menu(page, url, 2, "hu")
            move_bluem(page, 394)
            page.keyboard.press("Space")
            page.wait_for_timeout(1050)
            page.screenshot(path=os.path.join(out_dir, "04_iroda_zsofi.png"))

            # 3. Kantin -> water-ripple wipe -> auto drive w/ Ö3 radio + horn!
            run_scene_via_menu(page, url, 3, "hu")
            for _ in range(4):
                page.wait_for_timeout(420)
                page.keyboard.press("Space")
            page.wait_for_timeout(2400)
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(750)
            page.keyboard.press("ArrowUp")
            page.wait_for_timeout(140)
            page.screenshot(path=os.path.join(out_dir, "06_auto_drive.png"))
            page.keyboard.up("ArrowRight")

            # 4. FLIDA 1988 (blotter cup aligned on counter!)
            run_scene_via_menu(page, url, 4, "hu")
            move_bluem(page, 358)
            page.wait_for_timeout(250)
            page.screenshot(path=os.path.join(out_dir, "07_flida_blotter.png"))

            # 5. Ovi 1988 (pre-circle exploration + sailboat cubby emblem!)
            run_scene_via_menu(page, url, 5, "hu")
            move_bluem(page, 210)
            page.keyboard.press("Space")
            page.wait_for_timeout(320)
            page.screenshot(path=os.path.join(out_dir, "08_ovi_play.png"))

            # 6. Konyha 1988 (1988 October 23 AUSZTRIA calendar card!)
            run_scene_via_menu(page, url, 6, "hu")
            move_bluem(page, 318)
            page.keyboard.press("Space")
            page.wait_for_timeout(320)
            page.screenshot(path=os.path.join(out_dir, "09_konyha_cal.png"))

            # 7. Intermezzo -> playable 1987 Badacsony sunset pier w/ 3yo Bluem tasting beer foam!
            run_scene_via_menu(page, url, 9, "hu")
            page.wait_for_timeout(4400)
            move_bluem(page, 164)
            page.keyboard.press("Space")
            page.wait_for_timeout(420)
            page.screenshot(path=os.path.join(out_dir, "13_badacsony_play.png"))

            # 8. Check inline sea_garden.html embed sizing & zero errors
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
                    page.screenshot(path=os.path.join(art_dir, "scratch", "embed_v4.png"))
                finally:
                    e_httpd.shutdown()

            browser.close()
    finally:
        httpd.shutdown()

    print(f"Captured v4 screenshots to {out_dir}")
    if errors:
        print("ERRORS FOUND:")
        for e in errors:
            print("  ", e)
        sys.exit(1)
    print("ZERO console/page errors!")


if __name__ == "__main__":
    main()
