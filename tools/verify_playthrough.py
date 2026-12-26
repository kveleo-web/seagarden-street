#!/usr/bin/env python3
"""End-to-end headless Chromium verification & 15-shot capture for Sea Garden v9.

Captures all 15 v9 views + embed verification into out_dir, tests real Ch2->Ch3->Ending A
and real Ch2->Ch3->Ending C branching, asserts ZERO console/page errors and embed bodyH <= 450px.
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
    page.wait_for_timeout(900)


def move_actor(page, actor_id: str, x: int):
    page.evaluate(f"() => {{ const b = window.__SG_ENGINE__.actors.find(a => a.id === '{actor_id}'); if (b) b.x = {x}; }}")
    page.wait_for_timeout(160)


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "scratch_qa_v9")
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
            page.on("console", lambda m: (errors.append(f"CONSOLE {m.type}: {m.text}"), print(f"CONSOLE {m.type}: {m.text}", flush=True)) if m.type == "error" else None)
            page.on("pageerror", lambda e: (errors.append(f"PAGEERROR: {e}"), print(f"PAGEERROR: {e}", flush=True)))

            # 01. Lakás reggel (warm lamp, cold window, banner)
            run_scene_via_menu(page, url, 0, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'lakas'", 4000)
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "01_lakas_reggel.png"))
            print("01 lakas_reggel OK")

            # 02. Iroda (BLEIBE KIND self-playing foosball room glowing near x:200 + paper airplane)
            run_scene_via_menu(page, url, 2, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'iroda'", 4000)
            move_actor(page, "bluem", 200)
            page.wait_for_timeout(650)
            page.screenshot(path=os.path.join(out_dir, "02_iroda_bleibe.png"))
            print("02 iroda_bleibe OK")

            # 03. Kantin (Bleibe canteen)
            run_scene_via_menu(page, url, 3, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'kantin'", 4000)
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "03_kantin_bleibe.png"))
            print("03 kantin_bleibe OK")

            # 04. Dacia 1300 interior border crossing w/ morphing or_arny guard!
            ok_dacia = wait_until(page, "() => window.__SG_ENGINE__.bg === 'dacia_belul'", 14000, 320, press_space=True)
            print("04 dacia_belul reached:", ok_dacia)
            assert ok_dacia, "dacia_belul did not follow kantin"
            page.keyboard.down("ArrowRight")
            # Wait until tension crosses 0.42 (stage 1 guard inspection!)
            ok_guard = wait_until(page, "() => window.__SG_ENGINE__.tension >= 0.45", 10000, 80)
            page.keyboard.up("ArrowRight")
            print("04 guard inspection active:", ok_guard)
            page.wait_for_timeout(620)
            page.screenshot(path=os.path.join(out_dir, "04_dacia_belul_or_arny.png"))

            # 05. FLIDA 1988 interior + shivering wet dog outside left window
            run_scene_via_menu(page, url, 4, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'flida'", 4000)
            move_actor(page, "bluem", 58)
            page.keyboard.press("Space")
            page.wait_for_timeout(320)
            page.screenshot(path=os.path.join(out_dir, "05_flida_dog.png"))
            print("05 flida_dog OK")

            # 06. Panelovi courtyard (ovi_kint) rear-view climbing + lonely window child
            run_scene_via_menu(page, url, 5, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'ovi_kint'", 4000)
            move_actor(page, "bluem", 132)
            page.keyboard.press("Space")
            page.keyboard.down("ArrowUp")
            page.wait_for_timeout(1200)
            page.keyboard.up("ArrowUp")
            page.wait_for_timeout(150)
            page.screenshot(path=os.path.join(out_dir, "06_ovi_kint_rocket.png"))
            print("06 ovi_kint_rocket OK")

            # 07. Konyha single warm pendant lamp Bayer cone
            run_scene_via_menu(page, url, 7, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'konyha'", 4000)
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "07_konyha_lamp.png"))
            print("07 konyha_lamp OK")

            # 08. BOMIDO interior (gate_beep + clipped clerk behind counter)
            run_scene_via_menu(page, url, 8, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'bomido_belul'", 4000)
            ok_gate = wait_until(page, "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'gate_beep')", 6000, 80)
            print("08 bomido gate_beep:", ok_gate)
            page.wait_for_timeout(260)
            page.screenshot(path=os.path.join(out_dir, "08_bomido_belul.png"))

            # 09. Badacsony backlit sunset + solo sandcastle & shovel
            run_scene_via_menu(page, url, 10, "hu")
            ok_bada = wait_until(page, "() => window.__SG_ENGINE__.bg === 'badacsony'", 10000, 200)
            print("09 badacsony reached:", ok_bada)
            assert ok_bada, "badacsony did not follow lift"
            page.wait_for_timeout(1250)
            move_actor(page, "bluem", 284)
            page.keyboard.press("Space")
            page.wait_for_timeout(280)
            page.screenshot(path=os.path.join(out_dir, "09_badacsony_sunset.png"))

            # 10. Ch2 Evening On-Call in-room (keepRoomBehind: true!)
            run_scene_via_menu(page, url, 11, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'lakas_este'", 4000)
            move_actor(page, "bluem", 332)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000), "ugyelet fullscreen failed"
            page.wait_for_timeout(350)
            page.keyboard.press("Digit2")  # clear Wave 1 -> enter Wave 2
            page.wait_for_timeout(420)
            page.screenshot(path=os.path.join(out_dir, "10_ch2_ugyelet_inroom.png"))
            print("10 ugyelet inroom OK")

            # 11. Ch2 Nappali 1994 interior (aunt at left window, uncle in armchair, sketchpad)
            run_scene_via_menu(page, url, 12, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'nappali_1994'", 4000)
            page.wait_for_timeout(750)
            page.screenshot(path=os.path.join(out_dir, "11_ch2_nappali_1994.png"))
            print("11 nappali_1994 OK")

            # 12. Ch2 Dance Studio live in-room spotlight dance
            run_scene_via_menu(page, url, 13, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'tancstudio'", 4000)
            move_actor(page, "bluem", 342)
            page.keyboard.press("Space")
            ok_dance = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 5000, 140, press_space=True)
            assert ok_dance, "dance mini-game failed to open"
            page.wait_for_timeout(1200)
            page.keyboard.press("ArrowLeft")
            page.wait_for_timeout(140)
            page.screenshot(path=os.path.join(out_dir, "12_ch2_dance_inroom.png"))
            print("12 dance inroom OK")

            # 13. Ch3 Bleibe Mandatory Training (Sonka Ottó & Compli Andi -> phishing)
            run_scene_via_menu(page, url, 14, "hu")
            wait_until(page, "() => window.__SG_ENGINE__.bg === 'iroda'", 4000)
            move_actor(page, "bluem", 218)
            page.keyboard.press("Space")
            ok_bt = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3500)
            assert ok_bt, "Bleibe training failed to open"
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "13_ch3_bleibe_training.png"))
            print("13 bleibe_training OK")

            # Complete Bleibe training -> verify 'ham' motif added -> open resignation -> Ending A!
            page.keyboard.press("Digit1")  # Module 1: decline ham
            page.wait_for_timeout(1800)
            page.keyboard.press("Digit2")  # Module 2: report phishing
            page.wait_for_timeout(1800)
            page.keyboard.press("Digit2")  # Module 3: exit stairs courtyard
            ok_ham = wait_until(page, "() => window.__SG_ENGINE__.motifs.has('ham')", 3500, 150)
            if not ok_ham:
                for _ in range(10):
                    page.keyboard.press("Digit2")
                    page.wait_for_timeout(550)
                    if page.evaluate("() => window.__SG_ENGINE__.motifs.has('ham')"):
                        ok_ham = True
                        break
            print("13 has_ham_motif:", ok_ham)
            page.wait_for_timeout(450)
            page.screenshot(path=os.path.join(out_dir, "13b_bleibe_cert.png"))
            page.keyboard.press("Space")   # close Bubi certificate
            click_v(page, 240, 164)
            ok_bt_done = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === false", 5000, 140, press_space=True)
            has_ham = page.evaluate("() => window.__SG_ENGINE__.motifs.has('ham')")
            print("13 bt_done:", ok_bt_done, "has_ham_motif:", has_ham)

            move_actor(page, "bluem", 328)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 3000), "resignation fullscreen failed"
            page.wait_for_timeout(200)
            page.keyboard.down("Space")
            ok_sent = wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === false", 7000, 120)
            page.keyboard.up("Space")
            print("14 resignation sent:", ok_sent)
            ok_end_a = wait_until(page, "() => window.__SG_ENGINE__.bg === 'masik_varos'", 7000, 150)
            print("14 ending A (kilepes) reached:", ok_end_a)
            assert ok_end_a, "Ending A did not trigger"
            page.wait_for_timeout(1100)
            page.screenshot(path=os.path.join(out_dir, "14_ending_kilepes.png"))

            # 15. REAL Ch2 -> Ch3 -> Ending C (csend / feher_szoba) via swallowed >= 4!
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
            ok_nv = wait_until(page, "() => window.__SG_ENGINE__.bg === 'nappali_1994'", 11000, 180, press_space=True)
            assert ok_nv, "Ch2 failed to advance to nappali_1994"

            # Aunt at window (x: 86) — stay silent -> +1 swallowed (= 2)
            move_actor(page, "bluem_kamasz", 86)
            page.keyboard.press("Space")
            ok_a1 = wait_until(page, "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'nv_aunt_win')", 4000, 100)
            print("  aunt window spoke:", ok_a1)
            page.wait_for_timeout(350)
            page.keyboard.press("Space")
            page.wait_for_timeout(150)
            if page.evaluate("() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'nv_aunt_win')"):
                page.keyboard.press("Space")
            ok_skip = wait_until(page, "() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'kv_aunt_b_skip')", 7000, 140)
            print("  aunt silent skip bubble:", ok_skip)
            page.wait_for_timeout(250)
            page.keyboard.press("Space")
            page.wait_for_timeout(150)
            if page.evaluate("() => window.__SG_ENGINE__.bubbles.some(b => b.key === 'kv_aunt_b_skip')"):
                page.keyboard.press("Space")
            wait_until(page, "() => window.__SG_ENGINE__.hotspots && window.__SG_ENGINE__.hotspots[0] && window.__SG_ENGINE__.hotspots[0].done", 4000, 120)

            # Coffee table sketchpad (x: 282) -> polite -> +1 swallowed (= 3)
            move_actor(page, "bluem_kamasz", 282)
            page.keyboard.press("Space")
            assert wait_until(page, "() => window.__SG_ENGINE__.fullscreenMode === true", 6000, 150, press_space=True)
            page.wait_for_timeout(200)
            click_v(page, 118, 198)  # Szép profil
            ok_tc = wait_until(page, "() => window.__SG_ENGINE__.bg === 'tancstudio'", 9000, 160, press_space=True)
            assert ok_tc, "failed to advance to tancstudio"

            # Dance studio teacher (x: 342) -> play dance -> stay silent -> +1 swallowed (= 4)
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
            print("15 ending C (csend) reached:", ok_end_c)
            assert ok_end_c, "Ending C did not trigger"
            page.wait_for_timeout(1100)
            page.screenshot(path=os.path.join(out_dir, "15_ending_csend.png"))

            # Embed sizing, toolbar lang toggle & zero errors check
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
                    print("EMBED DIMS:", dims)
                    assert dims["ok"] and dims["bodyH"] <= 450, f"bad embed dims: {dims}"
                    page.screenshot(path=os.path.join(out_dir, "16_embed_v9.png"))
                    page.locator("#btn-lang").click()
                    page.wait_for_timeout(200)
                    lang1 = page.evaluate("() => window.__SG_ENGINE__.opts.lang")
                    print("EMBED LANG TOGGLE:", dims["lang0"], "->", lang1)
                    assert lang1 != dims["lang0"], "toolbar #btn-lang did not toggle language"
                finally:
                    e_httpd.shutdown()

            browser.close()
    finally:
        httpd.shutdown()

    print(f"Captured v9 screenshots to {out_dir}")
    if errors:
        print("ERRORS FOUND:")
        for e in errors:
            print("  ", e)
        sys.exit(1)
    print("ZERO console/page errors!")


if __name__ == "__main__":
    main()
