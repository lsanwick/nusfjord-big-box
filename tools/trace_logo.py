#!/usr/bin/env python3
"""Trace the white NUSFJORD lettering on the cover image into an SVG.

No third-party packages. macOS `sips` converts the JPEG to an
uncompressed BMP, then this script:
  1. crops the logo band,
  2. scores each pixel for "whiteness" (the lowest of R, G, B),
  3. blurs the score lightly,
  4. runs marching squares with linear interpolation (sub-pixel edges),
  5. drops tiny loops (noise), simplifies the outlines, and
  6. writes an SVG path with the even-odd fill rule (letter holes stay open).

Usage:
  python3 tools/trace_logo.py nusfjord_logo.jpg logo/nusfjord_logo.svg \
      [--crop x0 y0 x1 y1] [--level 0.62] [--min-area 400] [--debug out.pgm]
"""
import argparse
import os
import struct
import subprocess
import tempfile


def read_bmp(path):
    with open(path, "rb") as f:
        data = f.read()
    off = struct.unpack_from("<I", data, 10)[0]
    w, h = struct.unpack_from("<ii", data, 18)
    bpp = struct.unpack_from("<H", data, 28)[0]
    if bpp not in (24, 32):
        raise SystemExit(f"unsupported BMP depth {bpp}")
    bottom_up = h > 0
    h = abs(h)
    step = bpp // 8
    row = (w * step + 3) & ~3
    rows = []
    for y in range(h):
        src = (h - 1 - y) if bottom_up else y
        start = off + src * row
        rows.append(data[start:start + w * step])
    return w, h, step, rows


def whiteness(rows, step, x0, y0, x1, y1):
    out = []
    for y in range(y0, y1):
        r = rows[y]
        line = []
        for x in range(x0, x1):
            i = x * step
            b, g, rr = r[i], r[i + 1], r[i + 2]
            line.append(min(rr, g, b) / 255.0)
        out.append(line)
    return out


def blur(img, passes=2):
    h, w = len(img), len(img[0])
    for _ in range(passes):
        tmp = [[(row[max(x - 1, 0)] + row[x] + row[min(x + 1, w - 1)]) / 3
                for x in range(w)] for row in img]
        img = [[(tmp[max(y - 1, 0)][x] + tmp[y][x] + tmp[min(y + 1, h - 1)][x]) / 3
                for x in range(w)] for y in range(h)]
    return img


def pad(img):
    w = len(img[0])
    z = [0.0] * (w + 2)
    return [z] + [[0.0] + r + [0.0] for r in img] + [z]


def march(img, level):
    """Return closed loops of (x, y) points at the iso level."""
    h, w = len(img), len(img[0])
    pos = {}

    def pt(key):
        if key in pos:
            return key
        kind, x, y = key
        if kind == "h":
            a, b = img[y][x], img[y][x + 1]
            t = (level - a) / (b - a)
            pos[key] = (x + t, y)
        else:
            a, b = img[y][x], img[y + 1][x]
            t = (level - a) / (b - a)
            pos[key] = (x, y + t)
        return key

    adj = {}

    def link(a, b):
        adj.setdefault(a, []).append(b)
        adj.setdefault(b, []).append(a)

    for y in range(h - 1):
        r0, r1 = img[y], img[y + 1]
        for x in range(w - 1):
            tl, tr, br, bl = r0[x] > level, r0[x + 1] > level, r1[x + 1] > level, r1[x] > level
            c = tl * 8 + tr * 4 + br * 2 + bl
            if c == 0 or c == 15:
                continue
            top, right = ("h", x, y), ("v", x + 1, y)
            bottom, left = ("h", x, y + 1), ("v", x, y)
            e = []
            if tl != tr: e.append(top)
            if tr != br: e.append(right)
            if br != bl: e.append(bottom)
            if bl != tl: e.append(left)
            if len(e) == 2:
                link(pt(e[0]), pt(e[1]))
                continue
            center = (r0[x] + r0[x + 1] + r1[x] + r1[x + 1]) / 4 > level
            for k in (top, right, bottom, left):
                pt(k)
            if c == 10:      # tl and br inside
                pairs = [(top, right), (bottom, left)] if center else [(top, left), (right, bottom)]
            else:            # c == 5, tr and bl inside
                pairs = [(top, left), (right, bottom)] if center else [(top, right), (bottom, left)]
            for a, b in pairs:
                link(a, b)

    loops, seen = [], set()
    for start in adj:
        if start in seen:
            continue
        loop, prev, cur = [], None, start
        while True:
            seen.add(cur)
            loop.append(pos[cur])
            nxt = [n for n in adj[cur] if n != prev]
            if not nxt:
                break
            prev, cur = cur, nxt[0]
            if cur == start:
                break
        loops.append(loop)
    return loops


def area(loop):
    s = 0.0
    for i in range(len(loop)):
        x0, y0 = loop[i - 1]
        x1, y1 = loop[i]
        s += x0 * y1 - x1 * y0
    return s / 2


def smooth(loop, passes=2):
    n = len(loop)
    for _ in range(passes):
        loop = [((loop[i - 1][0] + 2 * loop[i][0] + loop[(i + 1) % n][0]) / 4,
                 (loop[i - 1][1] + 2 * loop[i][1] + loop[(i + 1) % n][1]) / 4)
                for i in range(n)]
    return loop


def rdp(pts, eps):
    if len(pts) < 3:
        return pts
    (x0, y0), (x1, y1) = pts[0], pts[-1]
    dx, dy = x1 - x0, y1 - y0
    norm = (dx * dx + dy * dy) ** 0.5 or 1e-9
    best, idx = 0.0, 0
    for i in range(1, len(pts) - 1):
        d = abs(dy * pts[i][0] - dx * pts[i][1] + x1 * y0 - y1 * x0) / norm
        if d > best:
            best, idx = d, i
    if best <= eps:
        return [pts[0], pts[-1]]
    return rdp(pts[:idx + 1], eps)[:-1] + rdp(pts[idx:], eps)


def simplify_loop(loop, eps):
    # split the closed loop at its farthest point pair so RDP works on two halves
    far = max(range(len(loop)),
              key=lambda i: (loop[i][0] - loop[0][0]) ** 2 + (loop[i][1] - loop[0][1]) ** 2)
    a = rdp(loop[:far + 1], eps)
    b = rdp(loop[far:] + [loop[0]], eps)
    return a[:-1] + b[:-1]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("image")
    ap.add_argument("svg")
    ap.add_argument("--crop", type=int, nargs=4, default=[100, 200, 1680, 560])
    ap.add_argument("--level", type=float, default=0.62)
    ap.add_argument("--min-area", type=float, default=400)
    ap.add_argument("--eps", type=float, default=0.35)
    ap.add_argument("--debug", help="write the thresholded mask as a PGM file")
    a = ap.parse_args()

    with tempfile.TemporaryDirectory() as tmp:
        bmp = os.path.join(tmp, "cover.bmp")
        subprocess.run(["sips", "-s", "format", "bmp", a.image, "--out", bmp],
                       check=True, capture_output=True)
        w, h, step, rows = read_bmp(bmp)

    x0, y0, x1, y1 = a.crop
    x1, y1 = min(x1, w), min(y1, h)
    img = blur(whiteness(rows, step, x0, y0, x1, y1))

    if a.debug:
        with open(a.debug, "wb") as f:
            f.write(f"P5 {x1 - x0} {y1 - y0} 255\n".encode())
            f.write(bytes(255 if v > a.level else 0 for r in img for v in r))

    loops = march(pad(img), a.level)
    keep = [l for l in loops if abs(area(l)) >= a.min_area]
    keep = [simplify_loop(smooth(l), a.eps) for l in keep]

    xs = [p[0] for l in keep for p in l]
    ys = [p[1] for l in keep for p in l]
    bx0, by0, bx1, by1 = min(xs), min(ys), max(xs), max(ys)
    d = []
    for l in keep:
        d.append("M " + " L ".join(f"{x - bx0:.2f},{y - by0:.2f}" for x, y in l) + " Z")
    os.makedirs(os.path.dirname(a.svg) or ".", exist_ok=True)
    with open(a.svg, "w") as f:
        f.write(f'<svg xmlns="http://www.w3.org/2000/svg" '
                f'viewBox="0 0 {bx1 - bx0:.2f} {by1 - by0:.2f}" '
                f'width="{bx1 - bx0:.2f}" height="{by1 - by0:.2f}">\n'
                f'<path fill="black" fill-rule="evenodd" d="{" ".join(d)}"/>\n</svg>\n')
    print(f"loops kept {len(keep)} of {len(loops)}, "
          f"points {sum(len(l) for l in keep)}, size {bx1 - bx0:.0f} x {by1 - by0:.0f} px")


if __name__ == "__main__":
    main()
