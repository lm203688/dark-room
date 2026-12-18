#!/usr/bin/env python3
"""Deterministic 7x7 nonogram generator for Hidden Ones: The Dark Room.

Each of the 24 silver-gelatine plates is a hand-composed 7x7 pixel vignette.
The generator verifies that every plate's row and column clues have exactly
one solution (line-domain constraint propagation + backtracking); if a seed
sketch is ambiguous it applies a small deterministic pixel repair, preferring
the fewest flips, until the plate is uniquely readable. It writes the clues,
the 49-bit solution and the filled count (PAR) to scripts/level_data.gd and
tools/levels.json. Running it twice reproduces both files byte for byte.
"""
import itertools
import json
import os
import random

N = 7
CELLS = 49
SEED = 20261223

# One 7x7 sketch per plate. '#' is exposed silver, '.' is clear glass.
SEEDS = [
    ("The Wharf Bell", ["...##..", "..####.", ".######", "..####.", "#.#..#.", "...#...", "..###.."]),
    ("The Red Lamp", ["...#...", "..###..", ".#...#.", "#..#..#", "#..#..#", ".#####.", "#######"]),
    ("The Brass Key", ["###.##.", "#..#..#", "#..#..#", ".###.#.", ".....#.", "..####.", "..##..."]),
    ("The Locked Door", ["#######", "#.....#", "#.###.#", "#.#.#.#", "#.###.#", "#.....#", "#######"]),
    ("The Ward Window", ["..###..", ".#...#.", "#..#..#", "###.###", "#..#..#", ".#...#.", "..###.."]),
    ("The Chained Seal", ["###.###", "#..#..#", "#..#..#", "#..#..#", "#.##.##", "#.....#", "#######"]),
    ("The Narrow Stair", ["#......", "##.....", "###....", ".###...", ".####..", "..#####", "...####"]),
    ("The Empty Crib", ["#.#.#.#", "#######", "#.#.#.#", ".......", "#######", "#.#.#.#", "......."]),
    ("The Tipped Lamp", ["..#....", ".###...", "#.#.#..", "#.#.#..", "..#....", ".#####.", "#######"]),
    ("The Smoke Coil", ["..##...", ".#..#..", "....#..", "..##...", ".#..#..", "....#..", "...#..."]),
    ("The Raised Hand", ["#.#.#.#", "#.#.#.#", "#######", "#######", "#.#####", ".#####.", "..###.."]),
    ("The Fire Bucket", ["..###..", ".#...#.", "#.....#", "#######", ".#####.", ".#.#.#.", ".#####."]),
    ("The Bank Draft", ["#######", "#..#..#", "#.#.#.#", "#..#..#", "#.###.#", "#..#..#", "#######"]),
    ("The Steamer Ticket", ["...#...", "...#...", "..###..", ".#####.", "#######", "#.#.#.#", "#.#.#.#"]),
    ("The False Register", ["#######", "#.#.#.#", "#.#.#.#", "#######", "#.#.#.#", "#.#.#.#", "#######"]),
    ("The Two Locks", [".##.##.", "#..#..#", "#..#..#", ".##.##.", "..###..", ".#...#.", ".#####."]),
    ("The Hidden Room", [".#####.", "#.....#", "#.##..#", "#.#.#.#", "#.##..#", "#.....#", ".##.##."]),
    ("The Locket", [".##.##.", "#######", "#######", ".#####.", "..###..", "...#...", "......."]),
    ("The Sister", ["..###..", ".#####.", ".#.#.#.", ".#####.", "..###..", ".#####.", "#..#..#"]),
    ("The Boatman", ["..#....", "..#....", "..###..", ".#####.", "#######", ".#...#.", "#.....#"]),
    ("The Bell at Dawn", ["#..#..#", ".#.#.#.", "...#...", "..###..", ".#####.", "..###..", "#######"]),
    ("The Open Gate", ["#.....#", "##....#", "#.#...#", "#..#..#", "#...#.#", "#....##", "#.....#"]),
    ("The Handcart", ["#.....#", "#.....#", "###.###", ".#...#.", ".#####.", ".#...#.", ".#...#."]),
    ("The Last Plate", ["...#...", ".#.#.#.", "..###..", ".#####.", "#######", ".......", "#######"]),
]


def clue_bits(pat):
    out, run = [], 0
    for c in range(N):
        if (pat >> c) & 1:
            run += 1
        elif run:
            out.append(run)
            run = 0
    if run:
        out.append(run)
    return tuple(out)


CLUE_PATS = {}
for _pat in range(128):
    CLUE_PATS.setdefault(clue_bits(_pat), []).append(_pat)


def make_domains(grid):
    rows, cols = [], []
    for r in range(N):
        pat = sum((1 if grid[r * N + c] else 0) << c for c in range(N))
        rows.append(set(CLUE_PATS[clue_bits(pat)]))
    for c in range(N):
        pat = sum((1 if grid[r * N + c] else 0) << r for r in range(N))
        cols.append(set(CLUE_PATS[clue_bits(pat)]))
    return rows, cols


def propagate(rp, cp):
    rp = [set(d) for d in rp]
    cp = [set(d) for d in cp]
    changed = True
    while changed:
        changed = False
        for c in range(N):
            for r in range(N):
                rowvals = {(p >> c) & 1 for p in rp[r]}
                colvals = {(p >> r) & 1 for p in cp[c]}
                both = rowvals & colvals
                if not both:
                    return None
                if len(rowvals) > len(both):
                    rp[r] = {p for p in rp[r] if ((p >> c) & 1) in both}
                    changed = True
                if len(colvals) > len(both):
                    cp[c] = {p for p in cp[c] if ((p >> r) & 1) in both}
                    changed = True
                if not rp[r] or not cp[c]:
                    return None
    return [tuple(sorted(d)) for d in rp], [tuple(sorted(d)) for d in cp]


def count_solutions(grid, limit=2):
    rp, cp = make_domains(grid)
    count = 0

    def dfs(rows, cols):
        nonlocal count
        res = propagate(rows, cols)
        if res is None or count >= limit:
            return
        rows, cols = res
        best = None
        for i, d in enumerate(rows):
            if len(d) > 1 and (best is None or len(d) < best[0]):
                best = (len(d), "r", i)
        for i, d in enumerate(cols):
            if len(d) > 1 and (best is None or len(d) < best[0]):
                best = (len(d), "c", i)
        if best is None:
            count += 1
            return
        _, kind, idx = best
        for val in (rows if kind == "r" else cols)[idx]:
            r2, c2 = list(rows), list(cols)
            if kind == "r":
                r2[idx] = (val,)
            else:
                c2[idx] = (val,)
            dfs(r2, c2)
            if count >= limit:
                return

    dfs(rp, cp)
    return count


def parse(rows):
    return [1 if rows[r][c] == "#" else 0 for r in range(N) for c in range(N)]


def repair(rows, seed, max_flips=4):
    g = parse(rows)
    if count_solutions(g) == 1:
        return g, 0
    rng = random.Random(seed)
    for flips in range(1, max_flips + 1):
        for _ in range(1500):
            idxs = rng.sample(range(CELLS), flips)
            g2 = g[:]
            for i in idxs:
                g2[i] = 1 - g2[i]
            if not (14 <= sum(g2) <= 36):
                continue
            if count_solutions(g2) == 1:
                return g2, flips
    return None, 99


def dots(clue):
    return "." if not clue else ".".join(str(v) for v in clue)


def gd_array(values):
    return "[" + ", ".join(str(v) for v in values) + "]"


def build_all():
    levels = []
    for g, (name, rows) in enumerate(SEEDS):
        grid, flips = repair(rows, SEED + g * 1013)
        assert grid is not None, "could not make %s unique" % name
        assert count_solutions(grid) == 1, "ambiguous plate %d" % (g + 1)
        rows_out, cols_out, row_clues, col_clues = [], [], [], []
        for r in range(N):
            bits = grid[r * N:(r + 1) * N]
            rows_out.append("".join("#" if b else "." for b in bits))
            row_clues.append(clue_bits(sum(b << c for c, b in enumerate(bits))))
        for c in range(N):
            bits = [grid[r * N + c] for r in range(N)]
            cols_out.append("".join("#" if b else "." for b in bits))
            col_clues.append(clue_bits(sum(b << r for r, b in enumerate(bits))))
        filled = sum(grid)
        levels.append({
            "number": g + 1,
            "name": name,
            "rows": rows_out,
            "cols": cols_out,
            "row_clues": [list(x) for x in row_clues],
            "col_clues": [list(x) for x in col_clues],
            "solution": "".join(str(b) for b in grid),
            "par": filled,
            "repair_flips": flips,
            "seed": SEED + g * 1013,
        })
    return levels


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    levels = build_all()
    with open(os.path.join(root, "tools", "levels.json"), "w", encoding="utf-8") as f:
        json.dump({"seed": SEED, "levels": levels}, f, indent=1)
        f.write("\n")
    lines = [
        "extends RefCounted",
        "## Deterministic 7x7 silver-gelatine nonogram plates generated by tools/gen_levels.py.",
        "## Every plate has exactly one solution for its row and column clues.",
        "",
        "const LEVELS := [",
    ]
    for lv in levels:
        lines.append(
            '\t{"number": %d, "name": "%s", "row_clues": [%s], "col_clues": [%s], "solution": "%s", "par": %d, "filled": %d},'
            % (
                lv["number"],
                lv["name"],
                ", ".join(gd_array(x) for x in lv["row_clues"]),
                ", ".join(gd_array(x) for x in lv["col_clues"]),
                lv["solution"],
                lv["par"],
                lv["par"],
            )
        )
    lines.append("]")
    with open(os.path.join(root, "scripts", "level_data.gd"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote", len(levels), "unique plates; filled:", [lv["par"] for lv in levels])
    print("repair flips:", [lv["repair_flips"] for lv in levels])


if __name__ == "__main__":
    main()