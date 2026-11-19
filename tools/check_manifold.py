import struct, sys
from collections import Counter
for p in sys.argv[1:]:
    d = open(p, 'rb').read()
    n = struct.unpack('<I', d[80:84])[0]
    edges = Counter(); 
    for i in range(n):
        o = 84 + i * 50 + 12
        v = [tuple(round(x, 5) for x in struct.unpack('<3f', d[o + 12*k:o + 12*k + 12])) for k in range(3)]
        for a, b in ((v[0], v[1]), (v[1], v[2]), (v[2], v[0])):
            edges[(min(a, b), max(a, b))] += 1
    bad = [e for e, c in edges.items() if c != 2]
    print(f"{p}: {n} triangles, {len(bad)} non-manifold edges")
    for e in bad[:5]: print("   ", e, edges[e])
