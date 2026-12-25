#!/usr/bin/env python3
"""End-to-end headless Chromium verification & screenshot capture for Sea Garden v6.

Captures all key v6 views into scratch/qa_v6/ and asserts ZERO console/page errors and embed height <= 450px.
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
        page.wait_for_timeout(90)
    page.keyboard.press("Enter")
    page.wait_for_timeout(1100)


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
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "scratch_qa_v6")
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

            # 01. Lakás sprites (Bluem + Terrence + blinking work phone LED)
            run_scene_via_menu(page, url, 0, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'lakas'", 4000)
            page.wait_for_timeout(700)
            page.screenshot(path=os.path.join(out_dir, "01_lakas_sprites.png"))

            # 02. Lakás work phone fullscreen (expanded resignation draft!)
            move_bluem(page, 288)
            page.keyboard.press("Space")
            ok_phone = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            print("PHONE fullscreen:", ok_phone)
            page.wait_for_timeout(300)
            click_v(page, 240, 114)  # expand Drafts · Resignation
            page.wait_for_timeout(280)
            page.screenshot(path=os.path.join(out_dir, "02_lakas_phone.png"))

            # 03. Lakás POGGEL revamped chat ("család" donors + 0 Ft / 0 üzenet + typing hesitant draft!)
            page.keyboard.press("Escape")
            page.wait_for_timeout(260)
            move_bluem(page, 248)
            page.keyboard.press("Space")
            ok_pog = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            print("POGGEL fullscreen:", ok_pog)
            page.wait_for_timeout(260)
            click_v(page, 310, 186)  # click chat input -> hesitant typing
            page.wait_for_timeout(1500)
            page.keyboard.press("Space")  # advance boyfriend/girlfriend line to Bluem's reply
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "03_lakas_poggel.png"))

            # 04. Iroda seated desks (Marci/Nóra/Klára/Zsófi behind iroda_fg + standing Bluem)
            run_scene_via_menu(page, url, 2, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'iroda'", 4000)
            page.wait_for_timeout(1400)
            page.screenshot(path=os.path.join(out_dir, "04_iroda_desks.png"))

            # 05. Iroda Marci lock -> praise toast + guarded posture + non-overlapping bubbles
            move_bluem(page, 116)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(260)
            click_v(page, 80, 192)  # tamper footer -> lock
            page.wait_for_timeout(850)
            page.keyboard.press("Space")  # close locked modal
            ok_toast = wait_until(
                page,
                "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'i_marci_praise')",
                11000,
                160,
                press_space=True,
            )
            print("IRODA praise toast:", ok_toast)
            page.wait_for_timeout(320)
            page.screenshot(path=os.path.join(out_dir, "05_iroda_dialogue.png"))

            # 06. Kantin fancy-oppressive marble + progressive tension vignette & caustics
            run_scene_via_menu(page, url, 3, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'kantin'", 4000)
            page.wait_for_timeout(600)
            for _ in range(3):
                page.keyboard.press("Space")
                page.wait_for_timeout(720)
            page.screenshot(path=os.path.join(out_dir, "06_kantin_fancy.png"))

            # 07. Dacia 1300 border checkpoint inspection (guard flashlight + Reisepass!)
            # Advance past kantin into atcsuszas
            for _ in range(3):
                page.keyboard.press("Space")
                page.wait_for_timeout(500)
            ok_car = wait_until(page, "() => window.__SG_ENGINE__.bg === 'auto_taj'", 8000, 150)
            print("ATCSUSZAS reached:", ok_car)
            page.wait_for_timeout(600)
            # Hold ArrowRight to creep to checkpoint
            page.keyboard.down("ArrowRight")
            ok_guard = wait_until(page, "() => window.__SG_ENGINE__.actors.some(a => a.id === 'border_or')", 7000, 150)
            page.keyboard.up("ArrowRight")
            print("BORDER guard spawned:", ok_guard)
            ok_gline = wait_until(page, "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'car_g1' || b.key === 'car_g2')", 6000, 120)
            print("BORDER guard spoke:", ok_gline)
            page.wait_for_timeout(200)
            page.screenshot(path=os.path.join(out_dir, "07_dacia_border_check.png"))

            # 08. Dacia 1300 crossing under green signal & lifted barrier!
            wait_until(page, "() => window.__SG_ENGINE__.hintKey === 'hint_drive' && window.__SG_ENGINE__.actors.every(a => a.id !== 'border_or' || !a.visible)", 9000, 140, press_space=True)
            page.keyboard.down("ArrowRight")
            page.wait_for_timeout(950)
            page.keyboard.up("ArrowRight")
            page.screenshot(path=os.path.join(out_dir, "08_dacia_crossing.png"))

            # 09. FLIDA 1988 sprites (Mom + 4yo Bluem)
            run_scene_via_menu(page, url, 4, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'flida'", 4000)
            page.wait_for_timeout(1200)
            page.screenshot(path=os.path.join(out_dir, "09_flida_sprites.png"))

            # 10. Ovi 1988 sprites (teacher + kids + 4yo Bluem)
            run_scene_via_menu(page, url, 5, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'ovi'", 4000)
            page.wait_for_timeout(900)
            page.screenshot(path=os.path.join(out_dir, "10_ovi_sprites.png"))

            # Extra sanity check: Zsofi screen without text button (glowing care tag) & flipped 30°
            run_scene_via_menu(page, url, 2, "hu")
            move_bluem(page, 386)
            page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(300)
            click_v(page, 120, 188)
            page.wait_for_timeout(750)
            page.screenshot(path=os.path.join(out_dir, "extra_zsofi_glow.png"))

            # 11. Inline sea_garden.html embed sizing & zero errors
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
                    page.screenshot(path=os.path.join(out_dir, "11_embed_v6.png"))
                finally:
                    e_httpd.shutdown()

            browser.close()
    finally:
        httpd.shutdown()

    print(f"Captured v6 screenshots to {out_dir}")
    if errors:
        print("ERRORS FOUND:")
        for e in errors:
            print("  ", e)
        sys.exit(1)
    print("ZERO console/page errors!")


if __name__ == "__main__":
    main()
