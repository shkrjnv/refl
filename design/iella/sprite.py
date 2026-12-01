"""Iella 32x28 pixel sprite: builds frames from shapes, outlines them, renders previews."""
import json, math, sys
from PIL import Image

W, H = 32, 28
PAL = {  # light-theme preview colours (tokens --iella-*)
    'K': (31, 46, 52), 'N': (43, 74, 69), 'n': (66, 106, 98), 'M': (30, 55, 51),
    'C': (245, 230, 200), 'c': (226, 204, 164), 'O': (215, 118, 58), 'Y': (233, 170, 70),
    'E': (23, 32, 30), 'W': (255, 255, 255), 'B': (150, 98, 55), 'b': (110, 70, 38), 'S': (196, 64, 52),
}

def blank():
    return [['.'] * W for _ in range(H)]

def ell(g, cx, cy, rx, ry, ch, rot=0.0, only=None):
    for y in range(H):
        for x in range(W):
            dx, dy = x + .5 - cx, y + .5 - cy
            if rot:
                c, s = math.cos(rot), math.sin(rot)
                dx, dy = dx * c + dy * s, -dx * s + dy * c
            if (dx / rx) ** 2 + (dy / ry) ** 2 <= 1 and (only is None or g[y][x] in only):
                g[y][x] = ch

def put(g, pts, ch):
    for x, y in pts:
        if 0 <= x < W and 0 <= y < H:
            g[y][x] = ch

def line(g, x0, y0, x1, y1, ch):
    n = max(abs(x1 - x0), abs(y1 - y0))
    for i in range(n + 1):
        put(g, [(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n))], ch)

def poly(g, pts, ch):
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    for y in range(int(min(ys)), int(max(ys)) + 1):
        for x in range(int(min(xs)), int(max(xs)) + 1):
            px, py, inside = x + .5, y + .5, False
            j = len(pts) - 1
            for i in range(len(pts)):
                xi, yi = pts[i]; xj, yj = pts[j]
                if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi) + xi:
                    inside = not inside
                j = i
            if inside:
                put(g, [(x, y)], ch)

def outline(g, skip=('W', 'E', 'S')):
    out = [r[:] for r in g]
    for y in range(H):
        for x in range(W):
            if g[y][x] != '.':
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < W and 0 <= yy < H and g[yy][xx] not in '.':
                    out[y][x] = 'K'
                    break
    return out

def bird(wing, blink=False, feet=True):
    g = blank()
    # tail: forked, behind the body
    poly(g, [(11, 15), (2, 19), (5, 20), (11, 18)], 'M')
    poly(g, [(11, 17), (3, 24), (6, 24), (12, 19)], 'M')
    # body and head
    ell(g, 16.5, 17.5, 8.5, 6.8, 'N')
    ell(g, 21, 9.5, 6.3, 5.8, 'N')
    ell(g, 19.5, 7.5, 3.5, 2.0, 'n', only='N')           # sheen on the crown
    # cream face and breast
    ell(g, 23.3, 11.8, 3.4, 2.6, 'C', only='N')
    ell(g, 20, 19, 5.6, 4.8, 'C', only='N')
    ell(g, 19, 21.5, 4.6, 2.2, 'c', only='C')            # shade under the breast
    # orange throat patch
    ell(g, 24.2, 13.6, 2.3, 1.3, 'O', only='NC')
    # beak
    poly(g, [(26.5, 9), (30.5, 10.3), (26.5, 11.6)], 'Y')
    put(g, [(27, 11), (28, 11)], 'O')
    # eye with highlight (or a closed lid)
    if blink:
        put(g, [(22, 9), (23, 9), (24, 9)], 'E')
    else:
        put(g, [(22, 8), (23, 8), (22, 9), (23, 9)], 'E'); put(g, [(23, 8)], 'W')
    # mail bag on the strap
    line(g, 23, 14, 15, 21, 'b')
    poly(g, [(9.5, 19.5), (16.5, 19.5), (16.5, 25.5), (9.5, 25.5)], 'B')
    poly(g, [(9.5, 19.5), (16.5, 19.5), (13, 22.5)], 'b')
    put(g, [(12, 22), (13, 22)], 'S')
    # wing
    if wing == 'fold':
        ell(g, 14, 15, 6.2, 3.2, 'M', rot=-0.35, only='NCcM')
        put(g, [(10, 15), (12, 16), (14, 16), (16, 16)], 'n')
    elif wing == 'up':
        poly(g, [(11, 14), (3, 2), (7, 0.5), (12, 3), (16, 7), (19, 12)], 'M')
        line(g, 6, 3, 12, 10, 'n'); line(g, 9, 3, 15, 9, 'n')
    elif wing == 'down':
        poly(g, [(11, 14), (4, 25), (8, 26), (18, 16)], 'M')
        line(g, 7, 23, 13, 16, 'n')
    if feet:
        put(g, [(16, 24), (20, 24)], 'O')
        put(g, [(16, 25), (17, 25), (20, 25), (21, 25)], 'O')
    return outline(g)

FRAMES = {
    'perch': bird('fold'), 'blink': bird('fold', blink=True),
    'up': bird('up', feet=False), 'down': bird('down', feet=False), 'glide': bird('fold', feet=False),
}

def render(name, scale=12):
    g = FRAMES[name]
    im = Image.new('RGBA', (W, H), (229, 240, 238, 255))
    for y in range(H):
        for x in range(W):
            if g[y][x] != '.':
                im.putpixel((x, y), PAL[g[y][x]] + (255,))
    return im.resize((W * scale, H * scale), Image.NEAREST)

if __name__ == '__main__':
    sheet = Image.new('RGBA', (W * 12 * 5 + 40, H * 12), (255, 255, 255, 255))
    for i, n in enumerate(FRAMES):
        sheet.paste(render(n), (i * (W * 12 + 10), 0))
    sheet.save('sheet.png')
    small = Image.new('RGBA', (W * 3 * 5 + 40, H * 3), (229, 240, 238, 255))
    for i, n in enumerate(FRAMES):
        small.paste(render(n, 3), (i * (W * 3 + 10), 0))
    small.save('small.png')
    # runs per colour, for SVG rects
    data = {}
    for n, g in FRAMES.items():
        runs = []
        for y in range(H):
            x = 0
            while x < W:
                ch = g[y][x]
                if ch == '.':
                    x += 1; continue
                s = x
                while x < W and g[y][x] == ch:
                    x += 1
                runs.append([s, y, x - s, ch])
        data[n] = runs
    json.dump(data, open('frames.json', 'w'))
    print({n: len(r) for n, r in data.items()})
