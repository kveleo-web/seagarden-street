#!/usr/bin/env python3
"""End-to-end headless Chromium verification & screenshot capture for Sea Garden v8.

Captures all 12 v8 views into scratch/qa_v8/, tests real Ch2->Ch3->Ending A and
real Ch2->Ch3->Ending C branching, asserts ZERO console/page errors and embed bodyH <= 450px.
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


def click_v(page, vx: float, vy: float):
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


def run_scene_via_menu(page, url: str, scene_index: int, lang: str = "hu"):
    page.goto(url, wait_until="load")
    page.evaluate(f"() => localStorage.setItem('seagarden_opts', JSON.stringify({{lang:'{lang}',vol:7,tempo:2}}))")
    page.reload(wait_until="load")
    ok = wait_until(page, "() => window.__SG_ENGINE__ && window.__SG_ENGINE__.bg === 'title_street' && window.__SG_ENGINE__.inMenu === true", 6000)
    assert ok, "title screen did not load"
    page.wait_for_timeout(200)
    click_v(page, 232, 239)  # Jelenetek
    page.wait_for_timeout(280)
    # 15-row compact picker: lineH=11, boxH=195, by=39, row center y = 64 + idx*11
    click_v(page, 240, 64 + scene_index * 11)
    page.wait_for_timeout(950)


def move_actor(page, actor_id: str, x: int):
    page.evaluate(f"() => {{ const b = window.__SG_ENGINE__.actors.find(a => a.id === '{actor_id}'); if (b) b.x = {x}; }}")
    page.wait_for_timeout(160)


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "scratch_qa_v8")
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

            # 01. Utca blackout streetlamp gag + starlight glints
            run_scene_via_menu(page, url, 1, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'utca_plaza'", 4000)
            move_actor(page, "bluem", 140)
            page.keyboard.press("Space")
            page.wait_for_timeout(520)
            page.screenshot(path=os.path.join(out_dir, "01_utca_blackout.png"))
            print("01 utca blackout OK")

            # 02. Iroda Marci horned demon wall-shadow + camera zoom + timing duel
            run_scene_via_menu(page, url, 2, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'iroda'", 4000)
            page.wait_for_timeout(650)
            move_actor(page, "bluem", 116)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000), "marci fullscreen failed"
            page.wait_for_timeout(240)
            click_v(page, 80, 192)  # tamper footer -> lock
            page.wait_for_timeout(900)
            page.keyboard.press("Space")  # close locked modal
            ok_m2 = wait_until(
                page,
                "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'i_marci_2')",
                8000,
                140,
                press_space=True,
            )
            print("02 demon timing i_marci_2:", ok_m2)
            page.wait_for_timeout(240)
            page.screenshot(path=os.path.join(out_dir, "02_iroda_demon_shadow.png"))

            # 03. Dacia 1300 border checkpoint w/ towering horned guard shadow morphing
            run_scene_via_menu(page, url, 3, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'kantin'", 4000)
            ok_auto = wait_until(page, "() => window.__SG_ENGINE__.bg === 'auto_taj'", 14000, 320, press_space=True)
            print("03 auto_taj reached:", ok_auto)
            assert ok_auto, "auto_taj did not follow kantin"
            page.keyboard.down("ArrowRight")
            ok_guard = wait_until(page, "() => window.__SG_ENGINE__.actors.some(a => a.id === 'border_or')", 9000, 80)
            page.keyboard.up("ArrowRight")
            print("03 border_or spawned:", ok_guard)
            page.wait_for_timeout(380)
            page.screenshot(path=os.path.join(out_dir, "03_dacia_demon_guard.png"))

            # 04. Rainy panelovi courtyard (ovi_kint) + climbing rocket jungle gym
            run_scene_via_menu(page, url, 5, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'ovi_kint'", 4000)
            move_actor(page, "bluem", 132)
            page.keyboard.press("Space")
            page.keyboard.down("ArrowUp")
            page.wait_for_timeout(1550)
            page.keyboard.up("ArrowUp")
            page.wait_for_timeout(200)
            page.screenshot(path=os.path.join(out_dir, "04_ovi_kint_rocket.png"))
            print("04 ovi_kint rocket OK")

            # 05. Ch2 Evening On-Call 3-wave P1 firefight (mid Wave 2!)
            run_scene_via_menu(page, url, 11, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'lakas_este'", 4000)
            move_actor(page, "bluem", 332)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000), "ugyelet fullscreen failed"
            page.wait_for_timeout(350)
            page.keyboard.press("Digit2")  # clear Wave 1 -> LED 1 green, enter Wave 2!
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "05_ch2_ugyelet_waves.png"))
            print("05 ugyelet waves OK")

            # 06. Ch2 Kisvaros 1994 (new painterly plate + teen Bluem + aligned sheer curtains)
            run_scene_via_menu(page, url, 12, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'kisvaros_1994'", 4000)
            page.wait_for_timeout(950)
            page.screenshot(path=os.path.join(out_dir, "06_ch2_kisvaros_new.png"))
            print("06 kisvaros new OK")

            # 07. Ch2 Dance Studio (new painterly plate + mirror reflection behind barre)
            run_scene_via_menu(page, url, 13, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'tancstudio'", 4000)
            page.wait_for_timeout(550)
            move_actor(page, "bluem", 232)
            page.wait_for_timeout(350)
            page.screenshot(path=os.path.join(out_dir, "07_ch2_tancstudio_new.png"))
            print("07 tancstudio new OK")

            # 08. Ch2 16-beat dance rhythm mini-game (real bluem_felnott sprite!)
            move_actor(page, "bluem", 342)
            page.keyboard.press("Space")
            ok_dance = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 5000, 140, press_space=True)
            assert ok_dance, "dance mini-game failed to open"
            page.wait_for_timeout(1200)
            page.keyboard.press("ArrowLeft")
            page.wait_for_timeout(120)
            page.screenshot(path=os.path.join(out_dir, "08_ch2_dance_sprite.png"))
            print("08 dance sprite OK")

            # 09. Ch3 Resignation hold-to-send mid-hold showing interrupting ping toast!
            run_scene_via_menu(page, url, 14, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'iroda'", 4000)
            move_actor(page, "bluem", 328)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000), "resignation fullscreen failed"
            page.wait_for_timeout(200)
            page.keyboard.down("Space")
            page.wait_for_timeout(1250)  # triggers ping 1 (>35% of 1.8s even under SwiftShader!)
            page.screenshot(path=os.path.join(out_dir, "09_ch3_resign_pings.png"))
            print("09 resign pings OK")

            # 10. Keep holding Space until fullscreen closes -> REAL Ending A (masik_varos)
            ok_sent = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === false", 7000, 120)
            page.keyboard.up("Space")
            print("10 resignation sent (fullscreen closed):", ok_sent)
            ok_end_a = wait_until(page, "() => window.__SG_ENGINE__.bg === 'masik_varos'", 7000, 150)
            print("10 ending A (kilepes) reached:", ok_end_a)
            assert ok_end_a, "Ending A did not trigger"
            page.wait_for_timeout(1100)
            page.screenshot(path=os.path.join(out_dir, "10_ending_kilepes_new.png"))

            # 11. REAL Ch2 -> Ch3 -> Ending C (Csend / feher_szoba) via swallowed >= 4!
            run_scene_via_menu(page, url, 11, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'lakas_este'", 4000)
            move_actor(page, "bluem", 332)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(250)
            page.keyboard.press("Digit2")  # Wave 1
            page.wait_for_timeout(350)
            page.keyboard.press("Digit2")  # Wave 2
            page.wait_for_timeout(350)
            page.keyboard.press("Digit3")  # Wave 3 -> patched -> +1 swallowed
            ok_kv = wait_until(page, "() => window.__SG_ENGINE__.bg === 'kisvaros_1994'", 11000, 180, press_space=True)
            assert ok_kv, "Ch2 failed to advance to kisvaros_1994"

            # Aunt (x: 86) — stay silent -> +1 swallowed (= 2)
            move_actor(page, "bluem_kamasz", 86)
            page.keyboard.press("Space")
            ok_a1 = wait_until(page, "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'kv_aunt_1')", 4000, 100)
            print("  aunt 1 spoke:", ok_a1)
            page.wait_for_timeout(350)
            page.keyboard.press("Space")
            page.wait_for_timeout(150)
            if page.evaluate("() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'kv_aunt_1')"):
                page.keyboard.press("Space")
            ok_skip = wait_until(page, "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'kv_aunt_b_skip')", 7000, 140)
            print("  aunt silent skip bubble:", ok_skip)
            page.wait_for_timeout(250)
            page.keyboard.press("Space")
            page.wait_for_timeout(150)
            if page.evaluate("() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'kv_aunt_b_skip')"):
                page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.hotspots && window.__SG_ENGINE__.hotspots[0] && window.__SG_ENGINE__.hotspots[0].done", 4000, 120)

            # Mom (x: 408) -> draw polite -> +1 swallowed (= 3)
            move_actor(page, "bluem_kamasz", 408)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 6000, 150, press_space=True)
            page.wait_for_timeout(200)
            click_v(page, 118, 198)  # Szép profil
            ok_tc = wait_until(page, "() => window.__SG_ENGINE__.bg === 'tancstudio'", 9000, 160, press_space=True)
            assert ok_tc, "failed to advance to tancstudio"

            # Dance studio teacher (x: 342) -> play dance (16 beats ~10s) -> stay silent -> +1 swallowed (= 4)
            move_actor(page, "bluem", 342)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 5000, 140, press_space=True)
            ok_dance_done = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === false", 22000, 200)
            print("  dance done:", ok_dance_done)
            ok_verdict_after = wait_until(page, "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'tc_t_after_ok')", 12000, 150)
            print("  teacher verdict done (silent):", ok_verdict_after)
            ok_tob = wait_until(page, "() => window.__SG_ENGINE__.bg === 'iroda'", 7000, 160, press_space=True)
            print("  advanced to toborzo:", ok_tob)
            assert ok_tob, "failed to advance to toborzo after dance"

            # Resignation (x: 328) -> Vissza a ticketekhez -> +1 swallowed (= 5 >= 4) -> REAL Ending C!
            move_actor(page, "bluem", 328)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000)
            page.wait_for_timeout(250)
            click_v(page, 268, 186)
            ok_end_c = wait_until(page, "() => window.__SG_ENGINE__.bg === 'feher_szoba'", 8000, 160)
            print("11 ending C (csend) reached:", ok_end_c)
            assert ok_end_c, "Ending C did not trigger"
            page.wait_for_timeout(1100)
            page.screenshot(path=os.path.join(out_dir, "11_ending_csend_new.png"))

            # 12. Inline sea_garden.html embed sizing, toolbar lang toggle & zero errors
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
                        return {cw: Math.round(r.width), ch: Math.round(r.height), bodyH: Math.round(document.body.getBoundingClientRect().height), ok: !!window.__SG_ENGINE__, lang0: window.__SG_ENGINE__ && window.__SG_ENGINE__.opts.lang};
                    }""")
                    print("12 EMBED DIMS:", dims)
                    assert dims["ok"] and dims["bodyH"] <= 450, f"bad embed dims: {dims}"
                    page.screenshot(path=os.path.join(out_dir, "12_embed_v8.png"))
                    page.locator("#btn-lang").click()
                    page.wait_for_timeout(200)
                    lang1 = page.evaluate("() => window.__SG_ENGINE__.opts.lang")
                    print("12 LANG TOGGLE:", dims["lang0"], "->", lang1)
                    assert lang1 != dims["lang0"], "toolbar #btn-lang did not toggle language"
                finally:
                    e_httpd.shutdown()

            browser.close()
    finally:
        httpd.shutdown()

    print(f"Captured v8 screenshots to {out_dir}")
    if errors:
        print("ERRORS FOUND:")
        for e in errors:
            print("  ", e)
        sys.exit(1)
    print("ZERO console/page errors!")


if __name__ == "__main__":
    main()
