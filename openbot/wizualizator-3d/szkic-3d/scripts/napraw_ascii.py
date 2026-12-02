import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
zle = [(i + 1, l) for i, l in enumerate(s.splitlines()) if any(ord(c) > 127 for c in l)]
for n, l in zle:
    print(n, l.strip()[:90].encode("ascii", "backslashreplace").decode())
s = "".join(c if ord(c) < 128 else "\\u%04X" % ord(c) for c in s)
open(p, "w", encoding="utf-8", newline="").write(s)
print("zamienione linie:", len(zle))
