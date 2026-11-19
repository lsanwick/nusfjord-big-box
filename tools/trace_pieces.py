#!/usr/bin/env python3
"""Trace the Nusfjord supply pieces from a photo into clean SVG icons.

Each piece has its own color, so a color rule inside a crop around the
piece separates it from the busy background. The outline is traced with
marching squares (from trace_logo.py), smoothed, simplified and written as
an SVG scaled so the longer side is 100 units.

Usage:
  python3 tools/trace_pieces.py photo.jpg icons/ [--debug dir]
  # one piece from its own close-up photo. The wood and guest icons were
  # made this way, from close-ups scaled to about 1050 x 1400 pixels:
  python3 tools/trace_pieces.py wood.jpg icons/ --single wood --rule wood_plain --crop 240 320 740 1080 --open 5
  python3 tools/trace_pieces.py guest.jpg icons/ --single guest --rule guest_plain --crop 360 460 660 1000 --open 3
"""
import argparse
import math
import os
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from trace_logo import read_bmp, blur, pad, march, area, smooth, simplify_loop  # noqa: E402


def clamp(v):
    return 0.0 if v < 0 else 1.0 if v > 1 else v


# color rules: return 0..1, where 1 means "part of the piece"
def wood(r, g, b):
    # saturated reddish brown, darker than the tan background
    return clamp((r - g - 28) / 20) * clamp((g - b + 10) / 20) * clamp((190 - r) / 20)


def wood_plain(r, g, b):
    # brown piece on a plain gray-beige background. The red-to-green ratio
    # stays the same where the light falls off, unlike the difference.
    return clamp(((r - g) / max(r, 1) - 0.22) / 0.08)


def fish(r, g, b):
    return clamp((b - r - 40) / 40)


def guest(r, g, b):
    # pink: red high, blue above green
    return clamp((b - g + 2) / 12) * clamp((r - 160) / 30)


def guest_plain(r, g, b):
    # pink piece on a tan background. Blue relative to green is above zero
    # for pink and well below it for tan, whatever the light.
    return clamp(((b - g) / max(g, 1) + 0.10) / 0.08)


def coin(r, g, b):
    # the coin face is gold and black print; take either, then the hull
    gold = clamp((r - b - 70) / 30) * clamp((g - 100) / 30)
    dark = clamp((95 - (r + g + b) / 3) / 25)
    return max(gold, dark)


# crops in the full-size group photo (x0, y0, x1, y1) and the rule for each
# piece. The wood and the guest are traced from their own close-up photos
# with --single, which gives much cleaner outlines, so they are not here.
PIECES = {
    "fish":   ((650, 940, 1060, 1180), fish),
    "coin_5": ((1610, 880, 2120, 1370), coin),
    "coin_1": ((2080, 950, 2520, 1395), coin),
}


def score_image(rows, step, crop, rule):
    x0, y0, x1, y1 = crop
    out = []
    for y in range(y0, y1):
        r_ = rows[y]
        line = []
        for x in range(x0, x1):
            i = x * step
            b, g, r = r_[i], r_[i + 1], r_[i + 2]
            line.append(rule(r, g, b))
        out.append(line)
    return out


def min_max_filter(img, k, use_min):
    """Separable square min or max filter of half-width k."""
    h, w = len(img), len(img[0])
    f = min if use_min else max
    tmp = [[f(row[max(0, x - k):x + k + 1]) for x in range(w)] for row in img]
    return [[f(tmp[yy][x] for yy in range(max(0, y - k), min(h, y + k + 1)))
             for x in range(w)] for y in range(h)]


def open_mask(img, k):
    """Morphological opening: removes specks thinner than about 2k pixels
    that touch the piece, without changing the piece's own outline."""
    return min_max_filter(min_max_filter(img, k, True), k, False)


def fill_holes_convex(loop):
    """Convex hull of a loop (for the coins, whose print leaves holes)."""
    pts = sorted(set(loop))
    if len(pts) < 3:
        return pts

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


def fit_circle(pts):
    """Circle through the hull: center = centroid, radius = mean distance."""
    cx = sum(p[0] for p in pts) / len(pts)
    cy = sum(p[1] for p in pts) / len(pts)
    r = sum(math.hypot(p[0] - cx, p[1] - cy) for p in pts) / len(pts)
    return cx, cy, r


# cleanup after tracing, in icon units (the longer side is 100):
#   simplify  straight-line simplification with this tolerance; larger gives
#             crisper, more geometric edges
#   symmetric average the left and right halves, then simplify
CLEAN = {
    "wood":  ("simplify", 1.2),
    "fish":  ("simplify", 0.3),
    "guest": ("symmetric", 0.3),
}


# Hand-cleaned outlines, for pieces where the trace picks up shading.
# Points are in any units (they are normalized on output). Empty for now:
# the wood is traced from its own close-up photo instead (see the usage).
MANUAL = {}


def row_span(loop, y):
    """Leftmost and rightmost crossing of a horizontal line at y."""
    xs = []
    n = len(loop)
    for i in range(n):
        (x0, y0), (x1, y1) = loop[i - 1], loop[i]
        if (y0 <= y < y1) or (y1 <= y < y0):
            xs.append(x0 + (y - y0) * (x1 - x0) / (y1 - y0))
    return (min(xs), max(xs)) if xs else None


def symmetric(loop, step=0.5):
    """Mirror-average a loop about its vertical center line."""
    ys = [p[1] for p in loop]
    y0, y1 = min(ys), max(ys)
    rows = []
    y = y0 + step / 2
    while y < y1:
        sp = row_span(loop, y)
        if sp:
            rows.append((y, sp))
        y += step
    centers = sorted((l + r) / 2 for _, (l, r) in rows)
    cx = centers[len(centers) // 2]
    halves = [(y, (r - l) / 2) for y, (l, r) in rows]
    # light smoothing of the half widths along the height
    k = 1
    sm = []
    for i in range(len(halves)):
        win = halves[max(0, i - k):i + k + 1]
        sm.append((halves[i][0], sum(h for _, h in win) / len(win)))
    right = [(cx + h, y) for y, h in sm]
    left = [(cx - h, y) for y, h in reversed(sm)]
    return right + left


def write_svg(path, loops, w, h):
    d = " ".join("M " + " L ".join(f"{x:.2f},{y:.2f}" for x, y in l) + " Z" for l in loops)
    with open(path, "w") as f:
        f.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.2f} {h:.2f}" '
                f'width="{w:.2f}" height="{h:.2f}">\n'
                f'<path fill="black" fill-rule="evenodd" d="{d}"/>\n</svg>\n')


def normalize(loops):
    xs = [p[0] for l in loops for p in l]
    ys = [p[1] for l in loops for p in l]
    x0, y0 = min(xs), min(ys)
    s = 100 / max(max(xs) - x0, max(ys) - y0)
    out = [[((x - x0) * s, (y - y0) * s) for x, y in l] for l in loops]
    return out, (max(xs) - x0) * s, (max(ys) - y0) * s


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("photo")
    ap.add_argument("outdir")
    ap.add_argument("--debug")
    ap.add_argument("--level", type=float, default=0.5)
    ap.add_argument("--smooth", type=int, default=6)
    ap.add_argument("--single", help="trace only this piece, from its own photo")
    ap.add_argument("--rule", help="color rule for --single (a function name)")
    ap.add_argument("--crop", type=int, nargs=4, help="crop for --single")
    ap.add_argument("--open", type=int, default=0,
                    help="opening radius in pixels, to remove background specks")
    a = ap.parse_args()
    pieces = PIECES
    if a.single:
        rule = globals()[a.rule] if a.rule else PIECES[a.single][1]
        pieces = {a.single: (tuple(a.crop), rule)}

    with tempfile.TemporaryDirectory() as tmp:
        bmp = os.path.join(tmp, "photo.bmp")
        subprocess.run(["sips", "-s", "format", "bmp", a.photo, "--out", bmp],
                       check=True, capture_output=True)
        w, h, step, rows = read_bmp(bmp)
    os.makedirs(a.outdir, exist_ok=True)
    if a.debug:
        os.makedirs(a.debug, exist_ok=True)

    for name, (crop, rule) in pieces.items():
        img = score_image(rows, step, crop, rule)
        if a.open:
            img = open_mask(img, a.open)
        img = blur(img, passes=3)
        if a.debug:
            cw, ch = crop[2] - crop[0], crop[3] - crop[1]
            with open(os.path.join(a.debug, name + ".pgm"), "wb") as f:
                f.write(f"P5 {cw} {ch} 255\n".encode())
                f.write(bytes(int(255 * v) for r_ in img for v in r_))
        loops = march(pad(img), a.level)
        loop = max(loops, key=lambda l: abs(area(l)))
        if name.startswith("coin"):
            # coin icons are drawn in icons/coin_icons.scad; report the size only
            cx, cy, r = fit_circle(fill_holes_convex(loop))
            print(f"{name}: circle, {2 * r:.0f} px across (icon drawn in coin_icons.scad)")
            continue
        if name in MANUAL and not a.single:
            loops_n, wn, hn = normalize([MANUAL[name]])
            write_svg(os.path.join(a.outdir, name + ".svg"), loops_n, wn, hn)
            print(f"{name}: hand-cleaned outline, {len(MANUAL[name])} points")
            continue
        loop = smooth(loop, a.smooth)
        loops_n, _, _ = normalize([loop])
        loop = loops_n[0]
        how, eps = CLEAN[name]
        if how == "symmetric":
            loop = symmetric(loop)
        loop = simplify_loop(loop, eps)
        print(f"{name}: {len(loop)} points after cleanup ({how})")
        loops_n, wn, hn = normalize([loop])
        write_svg(os.path.join(a.outdir, name + ".svg"), loops_n, wn, hn)


if __name__ == "__main__":
    main()
