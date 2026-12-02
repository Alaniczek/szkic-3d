"""Kontrola czesci do druku: wymiary, stol drukarki, kolizje (przeciecia brył przez OpenSCAD).
Uzycie: python -I druk_sprawdz.py manifest.json 220x220x250 openscad.exe"""
import json, os, struct, subprocess, sys, tempfile

def bbox(path):
    with open(path, "rb") as f:
        data = f.read()
    pts = []
    if data[:5] == b"solid" and b"facet" in data[:400]:
        for line in data.decode("ascii", "ignore").splitlines():
            line = line.strip()
            if line.startswith("vertex"):
                pts.append(tuple(float(v) for v in line.split()[1:4]))
    else:
        n = struct.unpack("<I", data[80:84])[0]
        for i in range(n):
            o = 84 + i * 50 + 12
            for j in range(3):
                pts.append(struct.unpack("<3f", data[o + j * 12:o + j * 12 + 12]))
    if not pts:
        return None
    return [min(p[i] for p in pts) for i in range(3)], [max(p[i] for p in pts) for i in range(3)]

def objetosc(path):
    """Objetosc zamknietej siatki STL (mm3); styk powierzchni daje ~0."""
    with open(path, "rb") as f:
        data = f.read()
    v = []
    if data[:5] == b"solid" and b"facet" in data[:400]:
        for line in data.decode("ascii", "ignore").splitlines():
            line = line.strip()
            if line.startswith("vertex"):
                v.append(tuple(float(x) for x in line.split()[1:4]))
    else:
        n = struct.unpack("<I", data[80:84])[0]
        for i in range(n):
            o = 84 + i * 50 + 12
            for j in range(3):
                v.append(struct.unpack("<3f", data[o + j * 12:o + j * 12 + 12]))
    s = 0.0
    for i in range(0, len(v) - 2, 3):
        (a, b, c) = v[i], v[i + 1], v[i + 2]
        s += a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])
    return abs(s) / 6

def nachodza(a, b, eps=0.01):
    return all(a[0][i] < b[1][i] - eps and b[0][i] < a[1][i] - eps for i in range(3))

def main():
    manifest = json.load(open(sys.argv[1], encoding="utf-8-sig"))
    stol = sorted(float(v) for v in sys.argv[2].lower().split("x"))
    exe = sys.argv[3]
    for c in manifest:
        c["bb"] = bbox(c["plik"])

    print("\n=== CZESCI DO DRUKU ===")
    druk = [c for c in manifest if c["druk"] and c["bb"]]
    for c in druk:
        w = [c["bb"][1][i] - c["bb"][0][i] for i in range(3)]
        miesci = all(a <= b for a, b in zip(sorted(w), stol))
        print(f"  {c['id']:<28} {w[0]:6.1f} x {w[1]:6.1f} x {w[2]:6.1f} mm   {'OK stol' if miesci else 'NIE MIESCI SIE NA STOLE'}")

    print("\n=== KOLIZJE (czesc drukowana vs inne) ===")
    kolizje = 0
    tmpd = tempfile.mkdtemp()
    for i, a in enumerate(manifest):
        for b in manifest[i + 1:]:
            if not (a["druk"] or b["druk"]) or not a["bb"] or not b["bb"] or not nachodza(a["bb"], b["bb"]):
                continue
            scad = os.path.join(tmpd, "x.scad"); out = os.path.join(tmpd, "x.stl")
            if os.path.exists(out):
                os.remove(out)
            with open(scad, "w") as f:
                f.write('intersection(){import("%s");import("%s");}' % (a["plik"].replace("\\", "/"), b["plik"].replace("\\", "/")))
            subprocess.run([exe, "-o", out, scad], capture_output=True, timeout=300)
            if os.path.exists(out) and os.path.getsize(out) > 0:
                bb, vol = bbox(out), objetosc(out)
                if bb and vol > 0.5:   # styk powierzchni (np. czesc lezy na podlodze) ma objetosc ~0
                    kolizje += 1
                    w = [bb[1][k] - bb[0][k] for k in range(3)]
                    sr = [round((bb[0][k] + bb[1][k]) / 2, 1) for k in range(3)]
                    print(f"  KOLIZJA: {a['id']}  x  {b['id']}   {vol:.1f} mm3, obszar {w[0]:.1f} x {w[1]:.1f} x {w[2]:.1f} mm, srodek {sr}")
    print(f"  razem kolizji: {kolizje}" if kolizje else "  brak kolizji - czesci drukowane nie nachodza na elektronike ani na siebie")

main()
