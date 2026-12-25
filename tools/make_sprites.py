#!/usr/bin/env python3
"""Hand-crafted crisp pixel-art sprite sheets for Sea Garden (480x270).

Enforces an automated 8-connected-component check on EVERY frame of EVERY sheet
so no detached heads, limbs, or floating pixels can exist.

Outputs in art/sprites/:
  - bluem_felnott.png  (32x64 x 8: idle 0-1, walk 2-5, reach 6-7)
  - bluem_ul.png       (32x36 x 3: seated canteen eating: bowl, mid, mouth)
  - bluem_ovis.png     (24x40 x 6: idle 0-1, walk 2-5)
  - anyu.png           (32x64 x 4: idle 0-1, walk 2, reach 3)
  - or.png             (32x64 x 4: idle 0-1, walk 2-3)
  - ovono.png          (32x64 x 2: idle 0-1)
  - ovisok.png         (24x40 x 6: 3 kids x 2 idle frames)
  - kollegak.png       (32x64 x 8: Marci, Nora, Klara, Elado x 2 idle frames)
  - terrence.png       (32x64 x 2: idle 0-1 with mug)
"""
from __future__ import annotations

import os
from collections import deque
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "sprites")

# Shared muted outline tone (deep plum-slate, softer than pure black)
OUTLINE = (30, 26, 38, 255)
EYE = (22, 18, 30, 255)


def new_frame(w: int, h: int) -> Image.Image:
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def auto_outline(im: Image.Image, color=OUTLINE, skip_dark: bool = True) -> Image.Image:
    """Add 4-connected 1px outline around opaque silhouette pixels."""
    w, h = im.size
    px = im.load()
    res = im.copy()
    rpx = res.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][3] != 0:
                continue
            touch = False
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] > 0:
                    # Softer darker-tinted outline based on neighbor
                    nr, ng, nb, _ = px[nx, ny]
                    if skip_dark:
                        c = (
                            max(18, int(nr * 0.42)),
                            max(16, int(ng * 0.40)),
                            max(24, int(nb * 0.46)),
                            255,
                        )
                        rpx[x, y] = c
                    else:
                        rpx[x, y] = color
                    touch = True
                    break
    return res


def assert_single_component(im: Image.Image, label: str) -> None:
    w, h = im.size
    px = im.load()
    visited = [[False] * w for _ in range(h)]
    comps = 0
    sizes = []
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 0 and not visited[y][x]:
                comps += 1
                q = deque([(x, y)])
                visited[y][x] = True
                cnt = 0
                while q:
                    cx, cy = q.popleft()
                    cnt += 1
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            if dx == 0 and dy == 0:
                                continue
                            nx, ny = cx + dx, cy + dy
                            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx] and px[nx, ny][3] > 0:
                                visited[ny][nx] = True
                                q.append((nx, ny))
                sizes.append(cnt)
    if comps != 1:
        raise AssertionError(f"Sprite {label} has {comps} connected components (sizes={sizes})!")


def save_sheet(name: str, frames: list[Image.Image], fw: int, fh: int) -> None:
    sheet = Image.new("RGBA", (fw * len(frames), fh), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        assert f.size == (fw, fh), f"{name}[{i}] size {f.size} != {(fw, fh)}"
        assert_single_component(f, f"{name}[{i}]")
        sheet.paste(f, (i * fw, 0))
    path = os.path.join(OUT, f"{name}.png")
    sheet.save(path, optimize=True)
    print(f"  {name + '.png':22s} {sheet.size[0]:3d}x{sheet.size[1]:2d} ({len(frames)} frames) OK  {os.path.getsize(path)/1024:4.1f} KB")


def draw_adult_base(
    skin,
    skin_sh,
    hair,
    hair_hi,
    hair_sh,
    coat,
    coat_hi,
    coat_sh,
    top,
    pants,
    pants_sh,
    shoe,
    shoe_hi,
    bob=0,
    stride=0,      # -2..2
    arm_swing=0,   # -2..2
    reach=0,       # 0=none, 1=mid, 2=full reach right
    hair_style="long_red",
    hat=None,
    prop=None,
    skirt=False,
    height_adj=0,  # positive makes slightly shorter
    facing="right",
) -> Image.Image:
    """Draw a cohesive 32x64 adult figure facing right with clean open chin & connected joints."""
    im = new_frame(32, 64)
    d = ImageDraw.Draw(im)

    fy = 62  # feet bottom row inside 64px canvas (1px margin for bottom outline)
    by = bob + height_adj

    # Legs (attached well into torso/coat)
    lx_f = 15 + stride
    lx_b = 14 - stride
    leg_top = 38 + by

    if not skirt:
        # Back leg
        d.rectangle([lx_b - 2, leg_top, lx_b + 2, fy - 4], fill=pants_sh)
        d.rectangle([lx_b - 2, fy - 4, lx_b + 3, fy - 1], fill=shoe)
        d.line([(lx_b - 1, fy - 4), (lx_b + 2, fy - 4)], fill=shoe_hi)
        # Subtle inner seam between thighs so walk frames stay sharp
        if stride != 0:
            d.line([(15, leg_top + 2), (15, fy - 5)], fill=OUTLINE)
        # Front leg
        d.rectangle([lx_f - 2, leg_top, lx_f + 2, fy - 4], fill=pants)
        d.line([(lx_f + 1, leg_top + 2), (lx_f + 1, fy - 6)], fill=pants_sh)
        d.rectangle([lx_f - 2, fy - 4, lx_f + 4, fy - 1], fill=shoe)
        d.line([(lx_f, fy - 3), (lx_f + 3, fy - 3)], fill=shoe_hi)
    else:
        # Tights / legs under skirt
        d.rectangle([lx_b - 1, 44 + by, lx_b + 1, fy - 4], fill=pants_sh)
        d.rectangle([lx_b - 1, fy - 4, lx_b + 3, fy - 1], fill=shoe)
        d.rectangle([lx_f - 1, 44 + by, lx_f + 1, fy - 4], fill=pants)
        d.rectangle([lx_f - 1, fy - 4, lx_f + 4, fy - 1], fill=shoe)
        # Skirt hem
        d.polygon([(10, 36 + by), (21, 36 + by), (22, 47 + by), (9, 47 + by)], fill=coat_sh)
        d.polygon([(11, 36 + by), (19, 36 + by), (20, 46 + by), (10, 46 + by)], fill=coat)

    # Back arm if walking
    if arm_swing != 0 and reach == 0:
        bax = 15 - arm_swing
        d.line([(16, 23 + by), (bax + 1, 33 + by)], fill=coat_sh, width=3)
        d.rectangle([bax, 33 + by, bax + 2, 35 + by], fill=skin_sh)

    # Torso / Coat / Shirt
    torso_top = 20 + by
    torso_bot = 39 + by if not skirt else 38 + by
    d.polygon(
        [
            (10, torso_top + 2),
            (12, torso_top),
            (19, torso_top),
            (21, torso_top + 3),
            (21, torso_bot),
            (10, torso_bot),
        ],
        fill=coat,
    )
    # Coat shading & highlight rim
    d.rectangle([10, torso_top + 2, 12, torso_bot], fill=coat_sh)
    d.line([(19, torso_top + 1), (20, torso_bot - 1)], fill=coat_hi)
    # Front inner top panel (navy shirt under purple coat for Bluem, etc.)
    d.rectangle([15, torso_top, 19, torso_bot - 3], fill=top)
    if hair_style == "long_red":
        # Open purple coat lapels + slight belt/hem
        d.rectangle([11, torso_top + 1, 14, torso_bot], fill=coat)
        d.rectangle([19, torso_top + 1, 21, torso_bot], fill=coat)
        d.line([(12, torso_top + 1), (12, torso_bot - 1)], fill=coat_hi)
        d.rectangle([11, torso_bot - 2, 20, torso_bot], fill=coat_sh)
        # Subtle denim hip overlap right below open coat hem (matching Virag's reference!)
        d.rectangle([12, torso_bot - 1, 19, torso_bot + 2], fill=pants)

    # Neck (clearly connects head & torso)
    d.rectangle([14, 17 + by, 17, 21 + by], fill=skin)
    d.line([(14, 18 + by), (14, 20 + by)], fill=skin_sh)

    # Head (3/4 right view, clean open chin — NO dark chin shadow!)
    hx0, hy0 = 12, 8 + by
    d.rounded_rectangle([hx0, hy0, hx0 + 8, hy0 + 10], radius=3, fill=skin)
    # Nose bump on right profile
    d.rectangle([hx0 + 8, hy0 + 4, hx0 + 9, hy0 + 6], fill=skin)
    # Subtle side cheek shadow (far left edge only, chin stays bright!)
    d.line([(hx0, hy0 + 3), (hx0, hy0 + 8)], fill=skin_sh)
    # Clean single quiet eye + faint mouth
    d.rectangle([hx0 + 6, hy0 + 4, hx0 + 7, hy0 + 5], fill=EYE)
    d.point((hx0 + 7, hy0 + 8), fill=(150, 88, 80, 255))

    # Hair
    if hair_style == "long_red":
        # Back flowing auburn hair down to mid-back / coat shoulder
        d.polygon([(10, 8 + by), (19, 6 + by), (20, 10 + by), (16, 11 + by), (14, 27 + by), (9, 25 + by)], fill=hair)
        # Front side lock peeking over coat (signature Bluem detail!)
        d.rectangle([18, 10 + by, 19, 24 + by], fill=hair_sh)
        # Soft crown rim highlight & shadow strands
        d.line([(12, 7 + by), (18, 7 + by)], fill=hair_hi)
        d.line([(10, 12 + by), (10, 23 + by)], fill=hair_sh)
        d.line([(12, 11 + by), (13, 21 + by)], fill=hair_hi)
    elif hair_style == "wavy_mom":
        d.polygon([(10, 8 + by), (19, 6 + by), (20, 10 + by), (16, 11 + by), (14, 21 + by), (9, 19 + by)], fill=hair)
        d.line([(12, 7 + by), (18, 7 + by)], fill=hair_hi)
        d.line([(10, 12 + by), (10, 18 + by)], fill=hair_sh)
    elif hair_style == "bun":
        d.polygon([(10, 8 + by), (19, 6 + by), (20, 10 + by), (15, 11 + by), (12, 16 + by), (10, 15 + by)], fill=hair)
        d.ellipse([7, 9 + by, 11, 13 + by], fill=hair_sh)
        d.line([(12, 7 + by), (18, 7 + by)], fill=hair_hi)
    elif hair_style == "short_neat":
        d.polygon([(11, 8 + by), (19, 6 + by), (20, 10 + by), (15, 11 + by), (12, 14 + by), (11, 12 + by)], fill=hair)
        d.line([(13, 7 + by), (18, 7 + by)], fill=hair_hi)
    elif hair_style == "bob":
        d.polygon([(10, 8 + by), (19, 6 + by), (20, 10 + by), (15, 11 + by), (15, 18 + by), (10, 18 + by)], fill=hair)
        d.line([(12, 7 + by), (18, 7 + by)], fill=hair_hi)
    elif hair_style == "long_dark":
        d.polygon([(10, 8 + by), (19, 6 + by), (20, 10 + by), (16, 11 + by), (14, 26 + by), (9, 25 + by)], fill=hair)
        d.line([(12, 7 + by), (18, 7 + by)], fill=hair_hi)

    if hat == "guard_cap":
        d.rectangle([10, 6 + by, 20, 9 + by], fill=(38, 46, 62, 255))
        d.rectangle([13, 8 + by, 22, 9 + by], fill=(22, 26, 36, 255))
        d.point((19, 7 + by), fill=(198, 178, 124, 255))  # tiny muted brass badge

    # Front arm (always attached at shoulder (14..16, 22+by))
    if reach == 1:
        d.polygon([(14, 22 + by), (17, 22 + by), (24, 26 + by), (22, 28 + by), (14, 25 + by)], fill=coat)
        d.rectangle([23, 25 + by, 26, 28 + by], fill=skin)
    elif reach == 2:
        d.polygon([(14, 21 + by), (17, 21 + by), (27, 20 + by), (27, 23 + by), (14, 25 + by)], fill=coat)
        d.rectangle([27, 19 + by, 29, 22 + by], fill=skin)
    else:
        ax = 15 + arm_swing
        d.polygon([(13, 22 + by), (17, 22 + by), (ax + 2, 34 + by), (ax - 1, 34 + by)], fill=coat)
        d.line([(16, 22 + by), (ax + 2, 33 + by)], fill=coat_hi)
        d.rectangle([ax - 1, 34 + by, ax + 2, 36 + by], fill=skin)

    # Optional handheld prop (connected to arm)
    if prop == "laptop":
        d.rectangle([17, 28 + by, 23, 35 + by], fill=(122, 134, 146, 255))
        d.line([(18, 29 + by), (22, 29 + by)], fill=(182, 196, 206, 255))
    elif prop == "phone":
        d.rectangle([19, 29 + by, 22, 33 + by], fill=(42, 46, 58, 255))
        d.rectangle([20, 30 + by, 21, 32 + by], fill=(154, 186, 194, 255))
    elif prop == "mug":
        d.rectangle([19, 29 + by, 23, 33 + by], fill=(214, 204, 186, 255))
        d.line([(20, 30 + by), (22, 30 + by)], fill=(238, 232, 218, 255))
        d.rectangle([23, 30 + by, 24, 32 + by], fill=(176, 166, 148, 255))
    elif prop == "bag":
        d.rectangle([18, 35 + by, 24, 44 + by], fill=(208, 198, 178, 255))
        d.line([(19, 36 + by), (23, 36 + by)], fill=(122, 110, 96, 255))
        d.line([(20, 33 + by), (22, 35 + by)], fill=(122, 110, 96, 255))

    return auto_outline(im)


def make_bluem_felnott() -> list[Image.Image]:
    # Faithful to Virag's 2026-12-24-bluem-felnott.png
    kw = dict(
        skin=(206, 152, 122, 255),
        skin_sh=(176, 118, 92, 255),
        hair=(148, 52, 30, 255),
        hair_hi=(184, 78, 44, 255),
        hair_sh=(104, 36, 24, 255),
        coat=(104, 88, 154, 255),
        coat_hi=(134, 116, 182, 255),
        coat_sh=(66, 54, 108, 255),
        top=(50, 60, 88, 255),
        pants=(82, 96, 124, 255),
        pants_sh=(58, 68, 94, 255),
        shoe=(30, 26, 40, 255),
        shoe_hi=(62, 56, 78, 255),
        hair_style="long_red",
    )
    return [
        draw_adult_base(**kw, bob=0, stride=0, arm_swing=0),        # 0 idle
        draw_adult_base(**kw, bob=1, stride=0, arm_swing=0),        # 1 idle breathe
        draw_adult_base(**kw, bob=0, stride=3, arm_swing=-2),       # 2 walk
        draw_adult_base(**kw, bob=-1, stride=0, arm_swing=0),       # 3 walk pass
        draw_adult_base(**kw, bob=0, stride=-3, arm_swing=2),       # 4 walk
        draw_adult_base(**kw, bob=-1, stride=0, arm_swing=0),       # 5 walk pass
        draw_adult_base(**kw, bob=0, stride=0, reach=1),            # 6 reach mid
        draw_adult_base(**kw, bob=0, stride=0, reach=2),            # 7 reach tester
    ]


def make_bluem_ul() -> list[Image.Image]:
    """32x36 seated Bluem at canteen table (cropped cleanly right behind table top row)."""
    frames = []
    # Fork arm poses: 0 = down at bowl, 1 = halfway up, 2 = near mouth
    poses = [
        (1, [(17, 22), (24, 30)], (25, 31)),
        (0, [(17, 22), (25, 22)], (26, 20)),
        (0, [(17, 22), (22, 17)], (21, 14)),
    ]
    skin = (206, 152, 122, 255)
    skin_sh = (176, 118, 92, 255)
    hair = (148, 52, 30, 255)
    hair_hi = (188, 86, 52, 255)
    hair_sh = (102, 34, 22, 255)
    coat = (98, 84, 144, 255)
    coat_hi = (138, 124, 172, 255)
    coat_sh = (62, 52, 98, 255)
    top = (48, 56, 82, 255)
    fork_col = (196, 204, 206, 255)

    for bob, arm_pts, tip in poses:
        im = new_frame(32, 36)
        d = ImageDraw.Draw(im)
        # Torso resting cleanly down to bottom row 34 (behind foreground table!)
        d.polygon([(8, 21 + bob), (11, 19 + bob), (19, 19 + bob), (22, 22 + bob), (23, 34), (7, 34)], fill=coat)
        d.rectangle([8, 22 + bob, 11, 34], fill=coat_sh)
        d.line([(20, 21 + bob), (22, 34)], fill=coat_hi)
        d.rectangle([14, 19 + bob, 19, 34], fill=top)
        # Neck
        d.rectangle([13, 16 + bob, 17, 20 + bob], fill=skin)
        # Head (clean bright chin, side shadow only)
        d.rounded_rectangle([11, 7 + bob, 20, 17 + bob], radius=3, fill=skin)
        d.rectangle([20, 11 + bob, 21, 13 + bob], fill=skin)
        d.line([(11, 10 + bob), (11, 15 + bob)], fill=skin_sh)
        d.rectangle([18, 11 + bob, 19, 12 + bob], fill=EYE)
        # Hair with cool backlit rim from canteen window
        d.polygon([(9, 7 + bob), (19, 5 + bob), (20, 9 + bob), (15, 10 + bob), (13, 27 + bob), (8, 25 + bob)], fill=hair)
        d.rectangle([17, 9 + bob, 18, 22 + bob], fill=hair_sh)
        d.line([(10, 6 + bob), (18, 6 + bob)], fill=hair_hi)
        d.line([(9, 11 + bob), (9, 23 + bob)], fill=hair_sh)
        # Connected arm + hand + fork with green cucumber speck!
        p0, p1 = arm_pts
        d.line([p0, p1], fill=coat, width=4)
        d.line([(p0[0], p0[1] - 1), (p1[0], p1[1] - 1)], fill=coat_hi, width=1)
        d.rectangle([p1[0] - 1, p1[1] - 1, p1[0] + 2, p1[1] + 2], fill=skin)
        d.line([(p1[0] + 1, p1[1]), tip], fill=fork_col, width=1)
        # Tiny bright cucumber slice on fork tines
        d.rectangle([tip[0] - 1, tip[1] - 1, tip[0] + 1, tip[1] + 1], fill=(148, 206, 104, 255))
        frames.append(auto_outline(im))
    return frames


def make_child_base(
    skin,
    skin_sh,
    hair,
    hair_sh,
    dress,
    dress_sh,
    hem,
    shoe,
    bob=0,
    stride=0,
    pigtails=False,
    ribbons=False,
    shorts=False,
    pants_col=None,
) -> Image.Image:
    """Draw a cute cohesive 24x40 4-year-old figure facing right."""
    im = new_frame(24, 40)
    d = ImageDraw.Draw(im)
    fy = 38
    by = bob

    lx_f = 12 + stride
    lx_b = 11 - stride
    leg_col = pants_col if pants_col is not None else skin
    leg_sh = (int(leg_col[0] * 0.85), int(leg_col[1] * 0.82), int(leg_col[2] * 0.82), 255)

    # Legs + Mary-Janes / sneakers
    d.rectangle([lx_b - 1, 27 + by, lx_b + 1, fy - 3], fill=leg_sh)
    d.rectangle([lx_b - 1, fy - 3, lx_b + 3, fy - 1], fill=shoe)
    d.rectangle([lx_f - 1, 27 + by, lx_f + 1, fy - 3], fill=leg_col)
    d.rectangle([lx_f - 1, fy - 3, lx_f + 3, fy - 1], fill=shoe)

    # Torso: dress or sweater + shorts
    if not shorts:
        d.polygon([(7, 16 + by), (16, 16 + by), (18, 29 + by), (5, 29 + by)], fill=dress)
        d.rectangle([5, 22 + by, 7, 29 + by], fill=dress_sh)
        # Signature navy scalloped hem from Virag's 2026-12-24-bluem-ovis.png!
        for x in range(6, 18, 2):
            d.point((x, 29 + by), fill=hem)
    else:
        d.rectangle([7, 16 + by, 16, 25 + by], fill=dress)
        d.rectangle([7, 16 + by, 9, 25 + by], fill=dress_sh)
        d.rectangle([7, 24 + by, 16, 29 + by], fill=hem)

    # Short arms attached cleanly
    d.rectangle([14, 17 + by, 17, 23 + by], fill=dress)
    d.rectangle([14, 23 + by, 16, 25 + by], fill=skin)

    # Neck
    d.rectangle([10, 14 + by, 13, 17 + by], fill=skin)

    # Head
    d.rounded_rectangle([8, 6 + by, 16, 15 + by], radius=3, fill=skin)
    d.rectangle([16, 10 + by, 17, 11 + by], fill=skin)
    d.point((14, 10 + by), fill=EYE)
    d.point((15, 13 + by), fill=(176, 86, 80, 255))

    # Hair
    if pigtails:
        # Blonde hair matching Virag's ovis reference!
        d.polygon([(7, 7 + by), (15, 5 + by), (16, 8 + by), (9, 9 + by), (7, 11 + by)], fill=hair)
        # Pigtails sticking out left & slightly back
        d.polygon([(4, 11 + by), (8, 8 + by), (8, 12 + by), (5, 14 + by)], fill=hair)
        d.line([(5, 13 + by), (7, 12 + by)], fill=hair_sh)
        if ribbons:
            d.rectangle([7, 7 + by, 8, 9 + by], fill=(208, 42, 62, 255))
            d.rectangle([13, 6 + by, 14, 7 + by], fill=(208, 42, 62, 255))
    else:
        d.polygon([(7, 7 + by), (15, 5 + by), (16, 8 + by), (9, 9 + by), (7, 12 + by)], fill=hair)
        d.line([(8, 6 + by), (14, 6 + by)], fill=hair_sh)

    return auto_outline(im)


def make_bluem_ovis() -> list[Image.Image]:
    # Faithful to Virag's 2026-12-24-bluem-ovis.png (blonde pigtails, red bows, red dress, navy hem & Mary-Janes)
    kw = dict(
        skin=(224, 166, 122, 255),
        skin_sh=(194, 136, 98, 255),
        hair=(230, 206, 162, 255),
        hair_sh=(178, 138, 102, 255),
        dress=(204, 48, 72, 255),
        dress_sh=(152, 34, 54, 255),
        hem=(54, 62, 92, 255),
        shoe=(48, 56, 86, 255),
        pigtails=True,
        ribbons=True,
    )
    return [
        make_child_base(**kw, bob=0, stride=0),
        make_child_base(**kw, bob=1, stride=0),
        make_child_base(**kw, bob=0, stride=2),
        make_child_base(**kw, bob=-1, stride=0),
        make_child_base(**kw, bob=0, stride=-2),
        make_child_base(**kw, bob=-1, stride=0),
    ]


def make_ovisok() -> list[Image.Image]:
    kids = [
        dict(
            skin=(216, 160, 120, 255), skin_sh=(184, 130, 96, 255),
            hair=(102, 72, 52, 255), hair_sh=(72, 50, 36, 255),
            dress=(88, 118, 126, 255), dress_sh=(62, 86, 92, 255),
            hem=(68, 74, 88, 255), shoe=(52, 46, 44, 255),
            shorts=True, pants_col=(72, 80, 96, 255),
        ),
        dict(
            skin=(222, 166, 128, 255), skin_sh=(188, 134, 100, 255),
            hair=(176, 132, 84, 255), hair_sh=(132, 96, 58, 255),
            dress=(162, 136, 94, 255), dress_sh=(122, 100, 68, 255),
            hem=(82, 70, 58, 255), shoe=(62, 50, 42, 255),
            pigtails=True, ribbons=False,
        ),
        dict(
            skin=(206, 148, 112, 255), skin_sh=(176, 122, 90, 255),
            hair=(62, 46, 38, 255), hair_sh=(42, 32, 26, 255),
            dress=(124, 96, 116, 255), dress_sh=(92, 68, 86, 255),
            hem=(58, 60, 74, 255), shoe=(44, 42, 50, 255),
            shorts=True, pants_col=(76, 72, 68, 255),
        ),
    ]
    out = []
    for k in kids:
        out.append(make_child_base(**k, bob=0))
        out.append(make_child_base(**k, bob=1))
    return out


def make_anyu() -> list[Image.Image]:
    kw = dict(
        skin=(214, 162, 128, 255), skin_sh=(182, 128, 98, 255),
        hair=(92, 56, 40, 255), hair_hi=(126, 80, 56, 255), hair_sh=(62, 38, 28, 255),
        coat=(138, 122, 98, 255), coat_hi=(168, 152, 124, 255), coat_sh=(98, 86, 68, 255),
        top=(118, 62, 68, 255),
        pants=(68, 72, 82, 255), pants_sh=(48, 52, 62, 255),
        shoe=(46, 36, 34, 255), shoe_hi=(76, 62, 56, 255),
        hair_style="wavy_mom",
    )
    return [
        draw_adult_base(**kw, bob=0),
        draw_adult_base(**kw, bob=1),
        draw_adult_base(**kw, bob=0, stride=2, arm_swing=-1),
        draw_adult_base(**kw, bob=0, reach=2),
    ]


def make_or() -> list[Image.Image]:
    kw = dict(
        skin=(206, 154, 124, 255), skin_sh=(172, 122, 96, 255),
        hair=(72, 60, 54, 255), hair_hi=(96, 82, 74, 255), hair_sh=(48, 40, 36, 255),
        coat=(48, 58, 76, 255), coat_hi=(68, 82, 106, 255), coat_sh=(32, 38, 54, 255),
        top=(148, 158, 168, 255),
        pants=(38, 46, 62, 255), pants_sh=(28, 34, 46, 255),
        shoe=(24, 24, 30, 255), shoe_hi=(52, 52, 62, 255),
        hair_style="short_neat",
        hat="guard_cap",
        height_adj=-1,
    )
    return [
        draw_adult_base(**kw, bob=0),
        draw_adult_base(**kw, bob=1),
        draw_adult_base(**kw, bob=0, stride=3, arm_swing=-2),
        draw_adult_base(**kw, bob=0, stride=-3, arm_swing=2),
    ]


def make_ovono() -> list[Image.Image]:
    kw = dict(
        skin=(218, 166, 132, 255), skin_sh=(184, 134, 104, 255),
        hair=(142, 102, 72, 255), hair_hi=(172, 128, 92, 255), hair_sh=(102, 72, 50, 255),
        coat=(86, 118, 112, 255), coat_hi=(116, 148, 140, 255), coat_sh=(58, 84, 80, 255),
        top=(212, 200, 176, 255),
        pants=(186, 156, 128, 255), pants_sh=(152, 122, 98, 255),
        shoe=(62, 48, 42, 255), shoe_hi=(92, 74, 64, 255),
        hair_style="bun",
        skirt=True,
    )
    return [draw_adult_base(**kw, bob=0), draw_adult_base(**kw, bob=1)]


def make_kollegak() -> list[Image.Image]:
    specs = [
        # 0-1: Marci (Bence role: neat slate shirt + laptop)
        dict(
            skin=(212, 160, 126, 255), skin_sh=(178, 126, 98, 255),
            hair=(78, 62, 48, 255), hair_hi=(108, 88, 70, 255), hair_sh=(52, 42, 32, 255),
            coat=(92, 116, 134, 255), coat_hi=(122, 146, 164, 255), coat_sh=(64, 84, 98, 255),
            top=(162, 176, 186, 255),
            pants=(54, 58, 68, 255), pants_sh=(38, 42, 50, 255),
            shoe=(32, 30, 36, 255), shoe_hi=(60, 56, 66, 255),
            hair_style="short_neat", prop="laptop", height_adj=-1,
        ),
        # 2-3: Nora (Asztrid role: beige blazer + phone/planner)
        dict(
            skin=(222, 172, 138, 255), skin_sh=(188, 138, 108, 255),
            hair=(164, 134, 96, 255), hair_hi=(196, 166, 124, 255), hair_sh=(122, 96, 66, 255),
            coat=(162, 148, 128, 255), coat_hi=(192, 178, 156, 255), coat_sh=(118, 106, 90, 255),
            top=(64, 70, 78, 255),
            pants=(48, 52, 60, 255), pants_sh=(34, 38, 44, 255),
            shoe=(40, 36, 38, 255), shoe_hi=(68, 62, 66, 255),
            hair_style="bob", prop="phone", height_adj=1,
        ),
        # 4-5: Klara (Edit/Dora role: muted rose-plum knit + phone)
        dict(
            skin=(214, 162, 130, 255), skin_sh=(180, 128, 100, 255),
            hair=(66, 44, 38, 255), hair_hi=(96, 66, 56, 255), hair_sh=(44, 30, 26, 255),
            coat=(138, 92, 104, 255), coat_hi=(168, 120, 132, 255), coat_sh=(96, 62, 72, 255),
            top=(202, 194, 184, 255),
            pants=(56, 64, 80, 255), pants_sh=(40, 46, 58, 255),
            shoe=(38, 34, 38, 255), shoe_hi=(66, 60, 66, 255),
            hair_style="long_dark", prop="phone", height_adj=0,
        ),
        # 6-7: Elado / BOMIDO clerk (charcoal blazer + pale shirt)
        dict(
            skin=(218, 166, 134, 255), skin_sh=(184, 132, 104, 255),
            hair=(48, 40, 44, 255), hair_hi=(76, 64, 70, 255), hair_sh=(30, 24, 28, 255),
            coat=(46, 48, 56, 255), coat_hi=(70, 74, 84, 255), coat_sh=(30, 32, 38, 255),
            top=(218, 212, 198, 255),
            pants=(40, 42, 48, 255), pants_sh=(28, 30, 34, 255),
            shoe=(24, 24, 28, 255), shoe_hi=(54, 54, 62, 255),
            hair_style="bun", height_adj=1,
        ),
    ]
    out = []
    for sp in specs:
        out.append(draw_adult_base(**sp, bob=0))
        out.append(draw_adult_base(**sp, bob=1))
    return out


def make_terrence() -> list[Image.Image]:
    kw = dict(
        skin=(208, 156, 124, 255), skin_sh=(174, 124, 96, 255),
        hair=(64, 52, 46, 255), hair_hi=(92, 76, 68, 255), hair_sh=(42, 34, 30, 255),
        coat=(64, 76, 72, 255), coat_hi=(90, 106, 100, 255), coat_sh=(42, 52, 48, 255),
        top=(178, 170, 156, 255),
        pants=(58, 60, 68, 255), pants_sh=(42, 44, 50, 255),
        shoe=(36, 32, 32, 255), shoe_hi=(64, 58, 58, 255),
        hair_style="short_neat", prop="mug", height_adj=-1,
    )
    return [draw_adult_base(**kw, bob=0), draw_adult_base(**kw, bob=1)]


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    save_sheet("bluem_felnott", make_bluem_felnott(), 32, 64)
    save_sheet("bluem_ul", make_bluem_ul(), 32, 36)
    save_sheet("bluem_ovis", make_bluem_ovis(), 24, 40)
    save_sheet("anyu", make_anyu(), 32, 64)
    save_sheet("or", make_or(), 32, 64)
    save_sheet("ovono", make_ovono(), 32, 64)
    save_sheet("ovisok", make_ovisok(), 24, 40)
    save_sheet("kollegak", make_kollegak(), 32, 64)
    save_sheet("terrence", make_terrence(), 32, 64)
    print("All sprites passed 8-connected single-component check!")


if __name__ == "__main__":
    main()
