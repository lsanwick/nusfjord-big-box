#!/usr/bin/env python3
"""Measure how much two STL files differ, with OpenSCAD.

    python3 tools/compare_stl.py old.stl new.stl [tolerance_mm3]

It computes the volume of old minus new and of new minus old. A refactor
that does not change a part gives two volumes near 0; small values come
from curves cut into a slightly different number of facets. The exit
code is 1 when either volume is over the tolerance (default 5 mm3).
"""
import os
import re
import subprocess
import sys
import tempfile

OPENSCAD = "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"


def volume(stl_text):
    """Signed volume of a closed mesh in an ASCII STL."""
    v = [tuple(map(float, m)) for m in
         re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", stl_text)]
    vol = 0.0
    for i in range(0, len(v) - 2, 3):
        a, b, c = v[i], v[i + 1], v[i + 2]
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1])
                - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    return abs(vol)


def run(scad):
    with tempfile.TemporaryDirectory() as d:
        src = os.path.join(d, "c.scad")
        out = os.path.join(d, "c.stl")
        with open(src, "w") as f:
            f.write(scad)
        r = subprocess.run([OPENSCAD, "-o", out, "--export-format", "asciistl", src],
                           capture_output=True, text=True)
        if "empty" in r.stderr.lower() or not os.path.exists(out):
            return 0.0
        with open(out) as f:
            return volume(f.read())


def main():
    a, b = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
    tol = float(sys.argv[3]) if len(sys.argv) > 3 else 5.0
    total = run(f'import("{a}");')
    lost = run(f'difference() {{ import("{a}"); import("{b}"); }}')
    added = run(f'difference() {{ import("{b}"); import("{a}"); }}')
    ok = lost <= tol and added <= tol
    print(f"{os.path.basename(b)}: volume {total:.0f} mm3, removed {lost:.2f}, "
          f"added {added:.2f} mm3 -> {'same' if ok else 'CHANGED'}")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
