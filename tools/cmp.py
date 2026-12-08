# usage: cmp.py a.txt b.txt   -> exit 0 if equal
# Tokens are compared line by line. Spaces are ignored. A token that contains
# '.' is compared as a number with absolute/relative error 1e-9; anything else
# (integers, strings) must match exactly.
import sys

EPS = 1e-9

def lines(p):
    ls = [l.split() for l in open(p, errors='replace').read().split('\n')]
    while ls and not ls[-1]:
        ls.pop()
    return ls

def same(x, y):
    if x == y:
        return True
    if '.' not in x and '.' not in y:
        return False
    try:
        a, b = float(x), float(y)
    except ValueError:
        return False
    return abs(a - b) <= EPS * max(1.0, abs(a), abs(b))

a, b = lines(sys.argv[1]), lines(sys.argv[2])
ok = len(a) == len(b) and all(
    len(p) == len(q) and all(same(x, y) for x, y in zip(p, q)) for p, q in zip(a, b))
sys.exit(0 if ok else 1)
