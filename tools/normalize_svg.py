#!/usr/bin/env python3
"""Rewrite an SVG's outline in the same format as the traced icons.

OpenSCAD exports SVG in millimeters, centered on the origin with a margin.
The traced icons are unitless, start at the corner and fill a box whose
longer side is 100. OpenSCAD's import(center = true) centers these two
formats differently, so every icon goes through this script.

Reads the M / L / Z outline data of every path, scales the shape so its
longer side is 100, and writes one even-odd path (holes stay open).

Usage:
  python3 tools/normalize_svg.py icons/coin_5.svg [more.svg ...]   # in place
"""
import re
import sys


def read_loops(text):
    loops = []
    for d in re.findall(r'\sd="([^"]*)"', text):
        for sub in re.split(r'[Zz]', d):
            pts = [(float(x), float(y))
                   for x, y in re.findall(r'(-?[\d.]+(?:e-?\d+)?)[ ,](-?[\d.]+(?:e-?\d+)?)', sub)]
            if len(pts) >= 3:
                loops.append(pts)
    return loops


def write(path, loops):
    xs = [p[0] for l in loops for p in l]
    ys = [p[1] for l in loops for p in l]
    x0, y0 = min(xs), min(ys)
    s = 100 / max(max(xs) - x0, max(ys) - y0)
    w, h = (max(xs) - x0) * s, (max(ys) - y0) * s
    d = " ".join("M " + " L ".join(f"{(x - x0) * s:.2f},{(y - y0) * s:.2f}" for x, y in l) + " Z"
                 for l in loops)
    with open(path, "w") as f:
        f.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.2f} {h:.2f}" '
                f'width="{w:.2f}" height="{h:.2f}">\n'
                f'<path fill="black" fill-rule="evenodd" d="{d}"/>\n</svg>\n')
    return len(loops), w, h


for p in sys.argv[1:]:
    with open(p) as f:
        loops = read_loops(f.read())
    n, w, h = write(p, loops)
    print(f"{p}: {n} outlines, {w:.1f} x {h:.1f}")
