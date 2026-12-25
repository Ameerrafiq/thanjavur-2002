#!/usr/bin/env python3
"""Make the people of the town in assets/characters/: body, clothes, hair and skeleton, with teeth and a face that moves.

Usage: python3 tools/make_people.py <folder with the MakeHuman files> [name ...]
The files (all CC0) are listed in assets/CREDITS.md. Only the standard library is used.
Skin under the clothes is left out, so the files never hold an undressed body.
Colours of clothes, hair and skin are chosen in the game, in scenes/npcs/person_model.gd.
"""
import json
import math
import random
import struct
import sys
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets/characters"
# a small smile and open eyes
FACE = {"mouth-angles-up": 0.75, "mouth-scale-horiz-incr": 0.25, "l-eye-height2-incr": 0.75, "r-eye-height2-incr": 0.75}


def body(kind, asian, caucasian, african, ideal=0.6):
    """How much of each MakeHuman shape. kind is for example "female-young"."""
    return {f"asian-{kind}": asian, f"caucasian-{kind}": caucasian, f"african-{kind}": african,
            f"universal-{kind}-averagemuscle-averageweight": 1.0,
            f"{kind}-averagemuscle-averageweight-idealproportions": ideal, **FACE}


def between(a, b, t):
    return {k: a.get(k, 0) * (1 - t) + b.get(k, 0) * t for k in {**a, **b}}


CHILD = body("male-child", 0.34, 0.33, 0.33)
SHIRT_TOP = {"sleeve": 0.62, "collar": True, "low": -0.075}
# head and eyes: how much larger than real, as in an animated film
PEOPLE = {
    "boy": {"height": 1.64, "shape": between(CHILD, body("male-young", 0.34, 0.33, 0.33, 0.5), 0.62), "head": 1.12, "eyes": 1.40, "top": SHIRT_TOP, "bottom": "trousers", "hair": "parted"},
    "friend": {"height": 1.61, "shape": between(body("male-child", 0.12, 0.28, 0.60, 0.2), body("male-young", 0.12, 0.28, 0.60, 0.2), 0.62), "head": 1.12, "eyes": 1.37,
               "top": {"sleeve": 0.55, "collar": False, "low": -0.07}, "bottom": "trousers", "hair": "short"},
    "small_boy": {"height": 1.10, "shape": body("male-child", 0.45, 0.40, 0.15, 0.0), "head": 1.24, "eyes": 1.46,
                  "top": {"sleeve": 0.50, "collar": False, "low": -0.08}, "bottom": "shorts", "hair": "parted"},
    "girl": {"height": 1.44, "shape": body("female-child", 0.30, 0.45, 0.25), "head": 1.16, "eyes": 1.46,
             "top": {"sleeve": 0.60, "collar": False, "low": -0.02}, "bottom": "skirt", "hair": "braid", "neck": 0.88},
    "amma": {"height": 1.58, "shape": between(body("female-young", 0.25, 0.50, 0.25), body("female-old", 0.25, 0.50, 0.25), 0.10), "head": 1.10, "eyes": 1.42, "neck": 0.86,
             "top": {"sleeve": 0.55, "collar": False, "low": 0.17}, "bottom": "saree", "hair": "bun"},
    "paati": {"height": 1.50, "shape": between(body("female-young", 0.3, 0.4, 0.3), body("female-old", 0.3, 0.4, 0.3), 0.85), "head": 1.11, "eyes": 1.32, "neck": 0.88,
              "top": {"sleeve": 0.70, "collar": False, "low": 0.15}, "bottom": "saree", "hair": "bun"},
    "appa": {"height": 1.70, "shape": between(body("male-young", 0.25, 0.45, 0.30, 0.3), body("male-old", 0.25, 0.45, 0.30, 0.3), 0.15), "head": 1.09, "eyes": 1.32,
             "top": SHIRT_TOP, "bottom": "trousers", "hair": "parted", "moustache": 1.0},
    "annachi": {"height": 1.66, "shape": between(body("male-young", 0.2, 0.4, 0.4, 0.0), body("male-old", 0.2, 0.4, 0.4, 0.0), 0.45), "head": 1.11, "eyes": 1.30,
                "top": {"sleeve": 0.50, "collar": False, "low": -0.03}, "bottom": "veshti", "hair": "bald", "moustache": 1.5, "belly": 0.075},
    "thatha": {"height": 1.64, "shape": between(body("male-young", 0.3, 0.4, 0.3, 0.2), body("male-old", 0.3, 0.4, 0.3, 0.2), 0.9), "head": 1.10, "eyes": 1.28,
               "top": SHIRT_TOP, "bottom": "veshti", "hair": "bald", "moustache": 1.2},
    "bhai": {"height": 1.70, "shape": between(body("male-young", 0.2, 0.6, 0.2, 0.3), body("male-old", 0.2, 0.6, 0.2, 0.3), 0.4), "head": 1.09, "eyes": 1.30,
             "top": {"sleeve": 1.93, "collar": True, "low": -0.095}, "bottom": "veshti", "hair": "short", "beard": True, "cap": True},
}
# Colours are linear light, so they look darker here than on the screen.
SKIN = (0.360, 0.176, 0.094)
SHADE = (0.265, 0.122, 0.064)
WARM = (0.42, 0.150, 0.082)
LIPS = (0.27, 0.085, 0.062)
GOLD = (0.75, 0.42, 0.10)
TEETH = (0.72, 0.68, 0.58)
TONGUE = (0.42, 0.13, 0.11)
# How the face can move, from the face shapes of MakeHuman. scenes/npcs/person_model.gd has the same names in FACE.
BOTH = ("left", "right")
MOVES = {
    "jaw": {"mouth-open": 0.55},
    "pucker": {"mouth-pursing": 0.9},
    "funnel": {"mouth-protusion": 0.45, "mouth-eversion": 0.5},
    "wide": {"mouth-retraction": 0.9},
    "smile": {"mouth-corner-puller": 0.9},
    "frown": {"mouth-depression": 0.9},
    "press": {"mouth-compression": 0.7},
    "upper": {"mouth-upward-retraction": 0.5},
    "lower": {"mouth-depression-retraction": 0.7},
    "brow_up": {**{f"eyebrows-{s}-inner-up": 0.8 for s in BOTH}, **{f"eyebrows-{s}-extern-up": 0.7 for s in BOTH}},
    "brow_down": {f"eyebrows-{s}-down": 1.0 for s in BOTH},
    "squint": {f"eye-{s}-slit": 0.45 for s in BOTH},
}

# Our bone: (parent, joint it starts at, MakeHuman bones it replaces)
BONES = {
    "Hips": (None, "spine05____head", ["root", "pelvis.L", "pelvis.R", "spine05"]),
    "Spine": ("Hips", "spine04____head", ["spine04", "spine03"]),
    "Chest": ("Spine", "spine02____head", ["spine02", "spine01"]),
    "Neck": ("Chest", "neck01____head", ["neck01", "neck02"]),
    "Head": ("Neck", "head____head", ["neck03", "head"]),
}
for s, side in (("L", "Left"), ("R", "Right")):
    BONES.update({
        side + "Shoulder": ("Chest", f"clavicle.{s}____head", [f"clavicle.{s}", f"shoulder01.{s}"]),
        side + "UpperArm": (side + "Shoulder", f"upperarm01.{s}____head", [f"upperarm01.{s}", f"upperarm02.{s}"]),
        side + "LowerArm": (side + "UpperArm", f"lowerarm01.{s}____head", [f"lowerarm01.{s}", f"lowerarm02.{s}"]),
        side + "Hand": (side + "LowerArm", f"wrist.{s}____head", [f"wrist.{s}"]),
        side + "UpperLeg": ("Hips", f"upperleg01.{s}____head", [f"upperleg01.{s}", f"upperleg02.{s}"]),
        side + "LowerLeg": (side + "UpperLeg", f"lowerleg01.{s}____head", [f"lowerleg01.{s}", f"lowerleg02.{s}"]),
        side + "Foot": (side + "LowerLeg", f"foot.{s}____head", [f"foot.{s}"]),
        side + "Toes": (side + "Foot", f"toe3-1.{s}____head", [f"toe{i}-1.{s}" for i in range(1, 6)]),
    })
NAMES = list(BONES)


def add(a, b): return (a[0] + b[0], a[1] + b[1], a[2] + b[2])
def sub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def mul(a, k): return (a[0] * k, a[1] * k, a[2] * k)
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def norm(a): return mul(a, 1 / (math.sqrt(dot(a, a)) or 1))
def mix(a, b, t): return tuple(x + (y - x) * t for x, y in zip(a, b))
def smooth(lo, hi, x):
    t = min(1, max(0, (x - lo) / (hi - lo)))
    return t * t * (3 - 2 * t)


def read_obj(path):
    points, groups, group = [], {}, None
    for line in path.read_text().splitlines():
        if line.startswith("v "):
            points.append(tuple(map(float, line.split()[1:4])))
        elif line.startswith("g "):
            group = line[2:].strip()
        elif line.startswith("f "):
            groups.setdefault(group, []).append([int(p.split("/")[0]) - 1 for p in line.split()[1:]])
    return points, groups


def read_target(folder, name):
    rows = (line.split() for line in (folder / f"{name}.target").read_text().splitlines() if line and line[0] != "#")
    return {int(i): (float(x), float(y), float(z)) for i, x, y, z in rows}


def morph(points, folder, shape):
    points = list(points)
    for name, weight in shape.items():
        for i, offset in read_target(folder, name).items():
            points[i] = add(points[i], mul(offset, weight))
    return points


def average(points, indices): return mul(tuple(map(sum, zip(*(points[i] for i in indices)))), 1 / len(indices))


class Mesh:
    """One material's part: points, normals, colours, weights and triangles."""
    def __init__(self, name, roughness):
        self.name, self.roughness = name, roughness
        self.points, self.colors, self.weights, self.faces, self.uvs = [], [], [], [], []
        self.moves = {}  # name -> how far each point moves
        self.half = False  # clothes and hair: colour is brightness, 0.5 is normal

    def add(self, point, color, weights, uv=None):
        self.uvs.append(uv or (point[0], point[1])); self.points.append(point); self.colors.append(color); self.weights.append(weights)
        return len(self.points) - 1

    def normals(self):
        total = [(0.0, 0.0, 0.0)] * len(self.points)
        for a, b, c in self.faces:
            n = cross(sub(self.points[b], self.points[a]), sub(self.points[c], self.points[a]))
            for i in (a, b, c):
                total[i] = add(total[i], n)
        return [norm(n) for n in total]


def triangles(face): return [(face[0], face[i], face[i + 1]) for i in range(1, len(face) - 1)]


def surface_normals(points, faces):
    total = {}
    for face in faces:
        for a, b, c in triangles(face):
            n = cross(sub(points[b], points[a]), sub(points[c], points[a]))
            for i in (a, b, c):
                total[i] = add(total.get(i, (0, 0, 0)), n)
    return {i: norm(n) for i, n in total.items()}


def relax(points, faces, rounds, keep=()):
    """Smooth a piece of cloth, so that muscles and creases of the body do not show."""
    near = {}
    for face in faces:
        for a, b in zip(face, face[1:] + face[:1]):
            near.setdefault(a, set()).add(b); near.setdefault(b, set()).add(a)
    for _ in range(rounds):
        points.update({i: mix(points[i], mul(tuple(map(sum, zip(*(points[j] for j in n)))), 1 / len(n)), 0.5)
                       for i, n in near.items() if i not in keep})
    return points


def edge_loops(faces):
    seen = {}
    for face in faces:
        for a, b in zip(face, face[1:] + face[:1]):
            seen[(a, b)] = True
    return [(a, b) for a, b in seen if (b, a) not in seen]


def cloth(name, faces, points, weights, push, rounds, hem, wide, hang=None, tint=None):
    """Garment from a set of faces: smoothed, pushed outwards, with a straight, folded hem. "wide" is half the hips."""
    shape = relax({i: points[i] for f in faces for i in f}, faces, rounds)
    edges = {}
    for a, b in edge_loops(faces):
        edges.setdefault(a, []).append(b); edges.setdefault(b, []).append(a)
    low = {i for i in edges if abs(shape[i][1] - hem) < 0.075 and abs(shape[i][0]) < wide}
    for _ in range(6):
        shape.update({i: mix(shape[i], mul(add(shape[n[0]], shape[n[1]]), 0.5), 0.5) for i, n in edges.items() if len(n) == 2 and i not in low})
    shape.update({i: (shape[i][0], hem, shape[i][2]) for i in low})
    if hang:
        shape = hang(shape)
    normals = {i: norm((n[0], n[1] * smooth(hem, hem + 0.12, shape[i][1]), n[2])) for i, n in surface_normals(shape, faces).items()}
    mesh, index = Mesh(name, 0.85), {}
    tint = tint or (lambda p: (1, 1, 1, 1))
    for i, p in shape.items():
        index[i] = mesh.add(add(p, mul(normals[i], push(p))), tint(p), weights[i])
    for face in faces:
        mesh.faces += [tuple(index[i] for i in t) for t in triangles(face)]
    inner = {}
    for a, b in edge_loops(faces):
        for i in (a, b):
            if i not in inner:
                inner[i] = mesh.add(add(shape[i], mul(normals[i], push(shape[i]) - 0.012)), (0.45, 0.45, 0.45, tint(shape[i])[3]), weights[i])
        mesh.faces += [(index[b], index[a], inner[a]), (index[b], inner[a], inner[b])]
    return mesh


def add_collar(mesh, joints, size):
    """A pointed shirt collar around the neck opening. size 1 fits the boy."""
    chest, neck = {NAMES.index("Chest"): 1.0}, joints["Neck"]
    steps, rows = 40, []
    for k in range(steps + 1):
        a = math.radians(100 + 340 * k / steps)  # starts and ends beside the front
        way = (math.cos(a), 0, math.sin(a))
        front = smooth(0.3, 0.98, way[2])
        inner = (neck[0] + way[0] * 0.050 * size, neck[1] + 0.020 - 0.032 * smooth(-1, 1, way[2]), neck[2] + 0.004 + way[2] * 0.052 * size)
        fold = add(inner, (way[0] * 0.010, 0.006, way[2] * 0.010))
        tip = add(fold, (way[0] * (0.022 + 0.004 * front), -0.022 - 0.022 * front - 0.022 * smooth(0.2, -0.9, way[2]), way[2] * (0.022 + 0.016 * front)))
        rows.append([mesh.add(p, (c,) * 3, chest) for p, c in ((add(inner, (0, -0.016, 0)), 0.6), (inner, 0.85), (fold, 1.08), (tip, 1.05))])
    for a, b in zip(rows, rows[1:]):
        for j in range(3):
            mesh.faces += [(a[j], b[j], b[j + 1]), (a[j], b[j + 1], a[j + 1])]


def loose(top, bottom, limit):
    """Below the waist a shirt hangs in an oval around the body instead of following it."""
    def hang(shape):
        zone = [p for p in shape.values() if p[1] < top and abs(p[0]) < limit]
        wide = max(abs(p[0]) for p in zone)
        back, front = min(p[2] for p in zone), max(p[2] for p in zone)
        middle, deep = (back + front) / 2, (front - back) / 2
        def oval(p):
            if p[1] > top or abs(p[0]) > limit:
                return p
            x, z = p[0] / wide, (p[2] - middle) / deep
            size = math.hypot(x, z) or 1
            return mix(p, (x / size * wide, p[1], middle + z / size * deep), 0.9 * smooth(top, bottom + 0.05, p[1]))
        return {i: oval(p) for i, p in shape.items()}
    return hang


def add_buttons(mesh, top, bottom):
    chest, spine = {NAMES.index("Chest"): 1.0}, {NAMES.index("Spine"): 1.0}
    front = [p for p in mesh.points if abs(p[0]) < 0.03 and p[2] > 0.03]
    def on_shirt(y):
        close = sorted(front, key=lambda p: abs(p[1] - y) + abs(p[0]))[:3]
        return sum(p[2] for p in close) / 3
    before = None
    for k in range(17):  # the strip
        y = top + (bottom - top) * k / 16
        z = on_shirt(y) + 0.0035
        w = chest if y > (top + bottom) / 2 else spine
        row = [mesh.add((x, y, z - d), (c,) * 3, w) for x, d, c in ((-0.013, 0.004, 0.6), (-0.012, 0, 1.06), (0.012, 0, 1.06), (0.013, 0.004, 0.6))]
        if before:
            for j in range(3):
                mesh.faces += [(before[j], row[j], row[j + 1]), (before[j], row[j + 1], before[j + 1])]
        before = row
        if k % 4 == 2:  # a button
            middle = mesh.add((0, y, z + 0.0035), (0.5, 0.42, 0.35), w)
            ring = [mesh.add((0.0055 * math.cos(a * math.tau / 10), y + 0.0055 * math.sin(a * math.tau / 10), z + 0.0015), (0.45, 0.38, 0.3), w) for a in range(10)]
            mesh.faces += [(middle, ring[a], ring[(a + 1) % 10]) for a in range(10)]


def lock(mesh, root, out, comb, length, width, lift, shade, weights, center):
    """One tapered lock of hair that lies along the head."""
    comb = norm(sub(comb, mul(out, dot(comb, out))))
    across, radius, rows, steps = norm(cross(out, comb)), math.sqrt(dot(sub(root, center), sub(root, center))), [], 4
    for k in range(steps + 1):
        t = k / steps
        away = norm(sub(add(root, mul(comb, length * t)), center))
        middle = add(center, mul(away, radius + lift * math.sin(math.pi * (0.2 + 0.7 * t))))
        w, c = width * (1 - t ** 2.2) + 0.0005, (shade * (0.75 + 0.5 * t),) * 3
        rows.append([mesh.add(add(middle, offset), c, weights)
                     for offset in (mul(across, -w), mul(away, w * 0.7), mul(across, w))])
    for a, b in zip(rows, rows[1:]):
        for j in range(2):
            mesh.faces += [(a[j], b[j], b[j + 1]), (a[j], b[j + 1], a[j + 1])]


def hair(points, faces, center, eyes, body_faces, style, forehead):
    """A cap close to the scalp, covered with thick combed locks."""
    rng = random.Random(1992)
    normals = surface_normals(points, faces)
    back = style in ("bun", "braid")
    mesh, index, whole = Mesh("Hair", 0.55), {}, {NAMES.index("Head"): 1.0}
    for i in normals:
        index[i] = mesh.add(add(points[i], mul(normals[i], 0.013 if back else 0.009)), (1, 1, 1), whole)
    for face in faces:
        mesh.faces += [tuple(index[i] for i in t) for t in triangles(face)]
    low, high = min(points[i][1] for i in normals), max(points[i][1] for i in normals)
    for face in faces * (7 if style == "short" else 5):
        spread = [rng.random() + 0.05 for _ in face]
        root = mul(tuple(map(sum, zip(*(mul(points[i], w) for i, w in zip(face, spread))))), 1 / sum(spread))
        out = norm(sub(root, center))
        up = (root[1] - low) / (high - low)
        wild = tuple(rng.uniform(-0.22, 0.22) for _ in range(3))
        if back:  # from a middle parting, along the head to the knot
            side = 1.0 if root[0] > 0 else -1.0
            comb = (side * 0.75 * smooth(0.55, 1.0, up) * smooth(-0.05, 0.05, root[2] - center[2]), -0.35 + 0.5 * smooth(0.5, 0.0, up), -1.0)
            lock(mesh, root, out, add(comb, mul(wild, 0.3)), rng.uniform(0.030, 0.045), rng.uniform(0.004, 0.007), rng.uniform(0.002, 0.005), rng.uniform(0.6, 1.5), whole, center)
        elif style == "short":
            comb = add((0.2 * out[0], -0.5 * (1 - up), 0.5 if out[2] > 0 else -0.5), mul(wild, 2.4))
            lock(mesh, root, out, comb, rng.uniform(0.012, 0.022), rng.uniform(0.003, 0.005), rng.uniform(0.005, 0.011), rng.uniform(0.6, 1.6), whole, center)
        else:  # from a side parting: down the sides and back, forward over the forehead
            side = 1.0 if root[0] > 0.028 else -1.0
            comb = add((side * (1.0 if up > 0.6 else 0.12), -0.3 - 1.0 * (1 - up), 0.55 if out[2] > 0.2 else -0.35), wild)
            thick = 0.0 if style == "bald" else 1.0
            length = rng.uniform(0.020, 0.030) + 0.030 * thick * smooth(0.35, 0.9, up)
            lock(mesh, root, out, comb, length, rng.uniform(0.0030, 0.0055), rng.uniform(0.003, 0.007) + 0.010 * thick * smooth(0.4, 1.0, up), rng.uniform(0.6, 1.6), whole, center)
    if back:  # a smooth hairline: locks that start just before the cap and lie back over it
        skin = {i for f in body_faces for i in f if points[i][1] > center[1] - 0.09}
        ways = [(i, norm(sub(points[i], center))) for i in skin]
        for n in range(110):
            z = rng.uniform(-0.25, 0.30)
            line = forehead if z > 0.45 else forehead - (forehead + 0.42) * smooth(0.45, -0.35, z)
            line -= rng.uniform(0.02, 0.09)
            flat = math.sqrt(max(0.0, 1 - line * line))
            z = min(z, flat)
            way = (rng.choice((-1, 1)) * math.sqrt(max(0.0, flat * flat - z * z)), line, z)
            close = sorted(ways, key=lambda w: -dot(w[1], way))[:4]
            far = sum(math.sqrt(dot(sub(points[i], center), sub(points[i], center))) for i, _ in close) / 4
            side = math.copysign(1.0, way[0])
            lock(mesh, add(center, mul(way, far + 0.002)), way, (side * 0.55 * smooth(0.2, 0.9, z), 0.9 * smooth(0.0, 0.8, z) - 0.1, -1.0), rng.uniform(0.050, 0.070), rng.uniform(0.005, 0.008), 0.013, rng.uniform(0.7, 1.4), whole, center)
    if back:
        skin = {i for f in body_faces for i in f if points[i][1] > center[1] - 0.09}
        combed(mesh, [(i, points[i]) for i in skin], center, whole, rng)
    if style == "bun":
        knot(mesh, add(center, (0, -0.022, -0.112)), (0.046, 0.042, 0.036), whole, rng)
    if style == "braid":
        chest = NAMES.index("Chest")
        for n in range(13):
            t = n / 12
            at = add(center, (0.007 * (-1) ** n, -0.050 - 0.036 * n, -0.098 - 0.028 * math.sin(min(t * 2.2, 1) * math.pi / 2) + 0.030 * t))
            size = 0.024 - 0.012 * t ** 2
            stay = smooth(0.35, 0.0, t)
            knot(mesh, at, (size, 0.026, size * 0.85), {NAMES.index("Head"): stay, chest: 1 - stay} if stay > 0 else {chest: 1.0}, rng, 34)
    outwards(mesh, center)
    return mesh


def eyebrows(mesh, points, center, eyes, body_faces):
    rng, whole = random.Random(1993), {NAMES.index("Head"): 1.0}
    front = surface_normals(points, [f for f in body_faces if points[f[0]][2] > eyes[0][2] - 0.03 and points[f[0]][1] > eyes[0][1] - 0.02])
    for eye in eyes:
        side = 1 if eye[0] > 0 else -1
        for k in range(26):
            t = k / 25
            x, y = eye[0] + side * (-0.021 + 0.044 * t), eye[1] + 0.0225 + 0.0055 * math.sin(math.pi * (0.1 + 0.75 * t)) + rng.uniform(-0.0014, 0.0014)
            close = sorted(front, key=lambda i: (points[i][0] - x) ** 2 + (points[i][1] - y) ** 2)[:4]
            z = max(points[i][2] for i in close[:4 if t < 0.55 else 2]) + 0.0006
            out = norm(average(front, close))
            lock(mesh, (x, y, z), out, (side, 0.5 - 0.9 * t, 0), 0.009, 0.0012, 0.0009, 1.0, whole, sub((x, y, z), mul(out, 0.08)))
    outwards(mesh, center)


def outwards(mesh, center, first=0):
    """Make sure that the locks face away from the middle of the head."""
    mesh.faces[first:] = [f if dot(cross(sub(mesh.points[f[1]], mesh.points[f[0]]), sub(mesh.points[f[2]], mesh.points[f[0]])),
                                   sub(mesh.points[f[0]], center)) >= 0 else (f[0], f[2], f[1]) for f in mesh.faces[first:]]


def combed(mesh, skin, center, weights, rng):
    """Broad strands from a middle parting, down over the temples and the top of the ears, back to the knot."""
    ways = [(i, norm(sub(p, center)), math.sqrt(dot(sub(p, center), sub(p, center)))) for i, p in skin]
    strands, steps = 34, 11
    for side in (-1.0, 1.0):
        for n in range(strands):
            t = n / (strands - 1)  # 0 is the lock at the forehead, 1 the one over the crown
            start = norm((side * 0.03, 0.47 + 0.68 * t, 0.88 - 1.07 * t))
            middle = norm((side * 1.0, -0.42 + 1.25 * t ** 0.9, 0.62 - 0.88 * t))
            end = norm((side * 0.10, -0.22 + 0.10 * t, -1.0))
            shade, high, rows = rng.uniform(0.7, 1.35), 0.012 + 0.004 * rng.random(), []
            for k in range(steps + 1):
                u = k / steps
                way = norm(add(add(mul(start, (1 - u) ** 2), mul(middle, 2.3 * u * (1 - u))), mul(end, u * u)))
                close = sorted(ways, key=lambda w: -dot(w[1], way))[:5]
                away = sum(w[2] for w in close) / 5 + high * (0.55 + 0.45 * math.sin(math.pi * min(u * 1.6, 1.0)))
                rows.append((way, away))
            ribbon = []
            for k, (way, away) in enumerate(rows):
                ahead = sub(rows[min(k + 1, steps)][0], rows[max(k - 1, 0)][0])
                across, wide = norm(cross(way, ahead)), 0.0095 * (0.75 + 0.45 * math.sin(math.pi * k / steps))
                c = (shade * (1.12 - 0.35 * abs(k / steps - 0.45)),) * 3
                at = add(center, mul(way, away))
                ribbon.append([mesh.add(add(at, add(mul(across, x * wide), mul(way, -0.0042 * x * x))), c, weights) for x in (-1.0, -0.4, 0.4, 1.0)])
            for a, b in zip(ribbon, ribbon[1:]):
                for j in range(3):
                    mesh.faces += [(a[j], b[j], b[j + 1]), (a[j], b[j + 1], a[j + 1])]


def knot(mesh, at, size, weights, rng, locks=110):
    """A ball of wound hair."""
    ellipsoid(mesh, at, mul(size, 0.94), (0.7, 0.7, 0.7), weights)
    for n in range(locks):
        y, a = rng.uniform(-0.95, 0.95), rng.uniform(0, math.tau)
        out = (math.cos(a) * math.sqrt(1 - y * y), y, math.sin(a) * math.sqrt(1 - y * y))
        root = add(at, tuple(o * r for o, r in zip(out, size)))
        lock(mesh, root, out, cross(out, (0.3, 0.2, 1)), max(size) * 0.8, max(size) * 0.13, 0.002, rng.uniform(0.6, 1.5), weights, at)


def ellipsoid(mesh, at, size, color, weights, rings=7, sides=12):
    rows = []
    for r in range(rings + 1):
        up = math.pi * r / rings
        rows.append([mesh.add(add(at, (size[0] * math.sin(up) * math.cos(k * math.tau / sides), -size[1] * math.cos(up), size[2] * math.sin(up) * math.sin(k * math.tau / sides))), color, weights) for k in range(sides)])
    for a, b in zip(rows, rows[1:]):
        for k in range(sides):
            n = (k + 1) % sides
            mesh.faces += [(a[k], b[k], b[n]), (a[k], b[n], a[n])]


def ring(mesh, at, radius, thick, color, weights, axis=(0, 1, 0), squash=1.0):
    side = norm(cross(axis, (0, 0, 1)))
    up = cross(side, axis)
    rows = []
    for k in range(20):
        a = k * math.tau / 20
        out = add(mul(side, math.cos(a)), mul(up, math.sin(a) * squash))
        rows.append([mesh.add(add(add(at, mul(out, radius + thick * math.cos(b))), mul(axis, thick * math.sin(b))), color, weights) for b in (0, math.tau / 4, math.tau / 2, 3 * math.tau / 4)])
    for k in range(20):
        a, b = rows[k], rows[(k + 1) % 20]
        for j in range(4):
            n = (j + 1) % 4
            mesh.faces += [(a[j], a[n], b[n]), (a[j], b[n], b[j])]


def facial_hair(mesh, points, faces, mouth, eyes, moustache, beard):
    rng, whole = random.Random(7), {NAMES.index("Head"): 1.0}
    near = [f for f in faces if points[f[0]][2] > mouth[2] - 0.12 and mouth[1] - 0.09 < points[f[0]][1] < eyes[0][1]]
    normals = surface_normals(points, near)
    first = len(mesh.faces)
    middle = (0, mouth[1] + 0.02, mouth[2] - 0.09)
    def grow(x, y, comb, length, width, lift):
        close = sorted((i for i in normals if points[i][2] > mouth[2] - 0.12), key=lambda i: (points[i][0] - x) ** 2 + (points[i][1] - y) ** 2 - 0.05 * points[i][2] ** 2)[:3]
        at, out = average(points, close), norm(average(normals, close))
        lock(mesh, (at[0] * 0.5 + x * 0.5, at[1] * 0.5 + y * 0.5, at[2] + 0.001), out, comb, length, width, lift, rng.uniform(0.6, 1.3), whole, sub(at, mul(out, 0.08)))
    if moustache:
        for n in range(150):
            x = rng.uniform(-0.029, 0.029)
            t = abs(x) / 0.029
            grow(x, mouth[1] + 0.0135 - 0.006 * t * t + rng.uniform(-0.0035, 0.0035), (math.copysign(1.0, x), -0.55, 0), 0.010 + 0.004 * moustache, 0.0016 * moustache, 0.0025 * moustache)
    if beard:
        jaw = [f for f in near if normals.get(f[0]) and points[f[0]][1] < mouth[1] + 0.022 - 0.6 * max(0, 0.030 - abs(points[f[0]][0]))
               and not (abs(points[f[0]][0]) < 0.028 and abs(points[f[0]][1] - mouth[1]) < 0.010) and points[f[0]][2] > mouth[2] - 0.085 and points[f[0]][1] > mouth[1] - 0.062]
        for face in jaw * 3:
            spread = [rng.random() + 0.05 for _ in face]
            root = mul(tuple(map(sum, zip(*(mul(points[i], w) for i, w in zip(face, spread))))), 1 / sum(spread))
            lock(mesh, root, norm(average(normals, face)), (0, -1, 0.25), rng.uniform(0.012, 0.022), 0.0026, 0.004, rng.uniform(0.6, 1.3), whole, middle)
    outwards(mesh, middle, first)


class Outline:
    """How wide and deep the body is at each height, without the arms."""
    def __init__(self, points, body, joints, limit):
        self.rows = {}
        for i in body:
            x, y, z = points[i]
            if abs(x) < limit:
                self.rows.setdefault(round(y / 0.02), []).append((x, z))

    def at(self, y):
        rows = [p for k in range(-2, 3) for p in self.rows.get(round(y / 0.02) + k, [])]
        return max(abs(x) for x, _ in rows), min(z for _, z in rows), max(z for _, z in rows)


def skirt(name, outline, joints, top, hem, flare, folds, pleats, border, space):
    """Saree, veshti or long skirt: a tube around hips and legs, with folds that deepen downwards. alpha 0 is the border."""
    mesh, rows, steps, sides = Mesh(name, 0.85), [], 30, 72
    hip, knee = joints["LeftUpperLeg"][1], joints["LeftLowerLeg"][1]
    side_bone = lambda side, low: NAMES.index(side + ("LowerLeg" if low else "UpperLeg"))
    wide = back = front = 0
    for r in range(steps + 1):
        t = r / steps
        y = top + (hem - top) * t
        w, b, f = outline.at(max(y, joints["LeftFoot"][1] + 0.05))
        if y > hip - 0.10:
            wide, back, front = max(wide, w), min(back, b), max(front, f)
        ease = smooth(0, 0.25, t)
        rx = max(mix((w,), (wide,), ease)[0] * (1 + flare * t), w + 0.004) + space
        zb, zf = mix((b,), (back,), ease)[0], mix((f,), (front,), ease)[0]
        rz, middle = (zf - zb) / 2 * (1 + flare * t) + 0.014, (zf + zb) / 2
        row = []
        for k in range(sides + 1):
            a = k * math.tau / sides
            c, d = math.cos(a), math.sin(a)
            wave = math.sin(a * folds + 1.7 * math.sin(a * 2)) * 0.5 + 0.5 * math.sin(a * (folds // 2) + 2)
            deep = 0.020 * smooth(0.10, 1.0, t) * wave
            shade = 1.0 + 0.16 * wave * smooth(0.05, 0.6, t)
            if pleats and d > 0.80:  # the pleats of saree and veshti hang in front
                fold = math.sin(c * 62)
                deep += (0.010 + 0.022 * t) * (0.6 + 0.5 * fold) * smooth(0.80, 0.92, d)
                shade += 0.28 * fold * smooth(0.80, 0.92, d)
            p = (c * (rx + deep), y - (0.012 * wave if r == steps else 0), middle + d * (rz + deep))
            legs, low = smooth(hip + 0.02, hip - 0.16, y), smooth(knee + 0.10, knee - 0.10, y)
            left = smooth(-0.09, 0.09, p[0])
            weights = {NAMES.index("Hips"): 1 - legs}
            for name_side, share in (("Left", left), ("Right", 1 - left)):
                weights[side_bone(name_side, False)] = legs * share * (1 - low)
                weights[side_bone(name_side, True)] = legs * share * low
            row.append(mesh.add(p, (shade, shade, shade, 0.0 if y < hem + border else 1.0), weights, (a * 0.18, y)))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for k in range(sides):
            mesh.faces += [(a[k], a[k + 1], b[k + 1]), (a[k], b[k + 1], b[k])]
    return mesh


def pallu_tail(mesh, outline, joints, wide):
    """The loose end of the saree, from the left shoulder down the back."""
    top, low, rows = joints["LeftUpperArm"][1] + 0.035, joints["LeftUpperLeg"][1] - 0.22, []
    before = 0
    for r in range(22):
        t = r / 21
        y = top + (low - top) * t
        w, b, f = outline.at(min(y, joints["Neck"][1] - 0.02))
        before = min(before, b)
        middle, half = mix((0.105,), (0.075,), t)[0], mix((0.045,), (0.085,), smooth(0, 0.5, t))[0]
        name = "Chest" if y > joints["Chest"][1] + 0.03 else "Spine" if y > joints["Hips"][1] + 0.05 else "Hips"
        row = []
        for k in range(13):
            u = k / 12
            x = middle + (u - 0.5) * 2 * half
            over = smooth(0.10, 0.0, t)
            fold = math.sin(u * 20 + t * 2) * 0.007
            z = before * math.sqrt(max(0.0, 1 - (x / (w * 1.35)) ** 2)) - 0.030 + 0.075 * over + fold
            edge = u < 0.09 or u > 0.91 or t > 0.93
            row.append(mesh.add((x, y, z), ((1.0 + fold * 25,) * 3) + (0.0 if edge else 1.0,), {NAMES.index(name): 1.0}))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for k in range(12):
            mesh.faces += [(a[k], b[k], b[k + 1]), (a[k], b[k + 1], a[k + 1])]


def eyeball(mesh, center, radius):
    """Rings around the way he looks, so the iris needs no texture."""
    rings = [(0, (0.004,) * 3), (14, (0.004,) * 3), (15, (0.050, 0.022, 0.010)), (26, (0.085, 0.036, 0.015)),
             (30, (0.03, 0.014, 0.008)), (33, (0.012, 0.007, 0.005)), (36, (0.60, 0.57, 0.54)), (52, (0.66, 0.63, 0.60)), (90, (0.5, 0.42, 0.38)), (130, (0.4, 0.3, 0.28))]
    before = None
    for angle, color in rings:
        a = math.radians(angle)
        row = [mesh.add(add(center, mul((math.sin(a) * math.cos(j * math.tau / 24), math.sin(a) * math.sin(j * math.tau / 24), math.cos(a)), radius)),
                        color, {NAMES.index("Head"): 1.0}) for j in range(24)]
        for j in range(24):
            if before:
                k = (j + 1) % 24
                mesh.faces += [(before[j], row[j], row[k]), (before[j], row[k], before[k])]
        before = row
    # a small light in the eye, so that it looks alive
    for across, up, size in ((0.21, 0.27, 0.085), (-0.16, -0.17, 0.045)):
        way = norm((across, up, 1))
        at = add(center, mul(way, radius * 1.012))
        side, high = norm(cross((0, 1, 0), way)), None
        high = cross(way, side)
        middle = mesh.add(at, (1, 1, 1), {NAMES.index("Head"): 1.0})
        rim = [mesh.add(add(at, add(mul(side, math.cos(k * math.tau / 10) * size * radius), mul(high, math.sin(k * math.tau / 10) * size * radius))), (1, 1, 1), {NAMES.index("Head"): 1.0}) for k in range(10)]
        mesh.faces += [(middle, rim[k], rim[(k + 1) % 10]) for k in range(10)]


def write_glb(file, parts, joints):
    data, views, accessors = bytearray(), [], []

    def put(rows, kind, code, size, target=None, small=False):
        flat = [v for row in rows for v in row]
        while len(data) % 4:
            data.append(0)
        start = len(data)
        data.extend(struct.pack(f"<{len(flat)}{code}", *flat))
        views.append({"buffer": 0, "byteOffset": start, "byteLength": len(data) - start, **({"target": target} if target else {})})
        accessors.append({"bufferView": len(views) - 1, "componentType": {"f": 5126, "B": 5121, "I": 5125}[code],
                          "count": len(rows), "type": kind, **({"normalized": True} if small else {})})
        if size:
            accessors[-1].update(min=[min(r[i] for r in rows) for i in range(3)], max=[max(r[i] for r in rows) for i in range(3)])
        return len(accessors) - 1

    def sparse(rows):
        """Only the points that move: most of the body stays where it is."""
        moved = [i for i, r in enumerate(rows) if max(map(abs, r)) > 1e-5] or [0]
        where, how_far = put([(i,) for i in moved], "SCALAR", "I", False), put([rows[i] for i in moved], "VEC3", "f", False)
        accessors.append({"componentType": 5126, "count": len(rows), "type": "VEC3",
                          "min": [min(0.0, *(rows[i][k] for i in moved)) for k in range(3)], "max": [max(0.0, *(rows[i][k] for i in moved)) for k in range(3)],
                          "sparse": {"count": len(moved), "indices": {"bufferView": accessors[where]["bufferView"], "componentType": 5125},
                                     "values": {"bufferView": accessors[how_far]["bufferView"]}}})
        return len(accessors) - 1

    def byte(v): return min(255, max(0, round(v * 255)))
    meshes, materials = [], []
    for title, part in parts.items():
        primitives = []
        for m in part:
            bones, amounts = [], []
            for w in m.weights:
                top = sorted(w.items(), key=lambda x: -x[1])[:4]
                top += [(0, 0.0)] * (4 - len(top))
                total = sum(x[1] for x in top)
                share = [byte(x[1] / total) for x in top]
                share[0] += 255 - sum(share)
                bones.append([x[0] for x in top]); amounts.append(share)
            primitives.append({"attributes": {
                "POSITION": put(m.points, "VEC3", "f", True, 34962), "NORMAL": put(m.normals(), "VEC3", "f", False, 34962),
                # brightness is halved, so that folds can be lighter than the cloth itself
                "COLOR_0": put([(*(byte(v / 2) if m.half else byte(v) for v in c[:3]), byte(c[3] if len(c) > 3 else 1)) for c in m.colors], "VEC4", "B", False, 34962, True),
                # clothes keep their place on the body as UV, for checks and patterns
                "TEXCOORD_0": put(m.uvs, "VEC2", "f", False, 34962),
                "JOINTS_0": put(bones, "VEC4", "B", False, 34962), "WEIGHTS_0": put(amounts, "VEC4", "B", False, 34962, True)},
                "indices": put([(i,) for f in m.faces for i in f], "SCALAR", "I", False, 34963), "material": len(materials),
                **({"targets": [{"POSITION": sparse(move)} for move in m.moves.values()]} if m.moves else {})})
            materials.append({"name": m.name, "doubleSided": m.name != "Eyes", "pbrMetallicRoughness": {
                "baseColorFactor": [1.0] * 4, "metallicFactor": 0.0, "roughnessFactor": m.roughness}})
        moves = [list(m.moves) for m in part if m.moves]
        meshes.append({"name": title, "primitives": primitives, **({"weights": [0.0] * len(moves[0]), "extras": {"targetNames": moves[0]}} if moves else {})})
    nodes = []
    for name, (parent, _, _) in BONES.items():
        at = sub(joints[name], joints[parent]) if parent else joints[name]
        children = [NAMES.index(n) for n, b in BONES.items() if b[0] == name]
        nodes.append({"name": name, "translation": list(at), **({"children": children} if children else {})})
    inverse = put([(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, *mul(joints[n], -1), 1) for n in NAMES], "MAT4", "f", False)
    first = len(nodes)
    nodes += [{"name": m["name"], "mesh": i, "skin": 0} for i, m in enumerate(meshes)]
    gltf = {"asset": {"version": "2.0", "generator": "tools/make_people.py"}, "scene": 0,
            "scenes": [{"nodes": [0, *range(first, len(nodes))]}], "nodes": nodes, "materials": materials,
            "meshes": meshes,
            "skins": [{"joints": list(range(len(NAMES))), "inverseBindMatrices": inverse, "skeleton": 0}],
            "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(data)}]}
    text = json.dumps(gltf, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    data.extend(b"\0" * (-len(data) % 4))
    out = OUT / f"{file}.glb"
    out.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(data)) + struct.pack("<I4s", len(text), b"JSON") + text
                    + struct.pack("<I4s", len(data), b"BIN\0") + data)
    return out


def make(name, person, folder, source, groups, skeleton, detail):
    points = morph(source, folder, person["shape"])
    body = {i for f in groups["body"] for i in f}
    low, high = min(points[i][1] for i in body), max(points[i][1] for i in body)
    scale = person["height"] / (high - low)
    points = [((x) * scale, (y - low) * scale, z * scale) for x, y, z in points]
    b = person["height"] / 1.36  # the clothes were first cut for a boy of 1.36 m

    def joint(name): return average(points, skeleton["joints"][name])

    # Animated-film proportions: a slightly larger head and eyes, on the same body.
    neck = joint("neck02____head")
    eyes = [joint(f"eye.{s}____head") for s in "LR"]
    def stylise(p):
        for e in eyes:
            d = sub(p, e)
            grow = 1 + (person["eyes"] - 1) * math.exp(-dot(d, d) / 0.022 ** 2)
            p = add(e, mul(d, grow))
        k = smooth(neck[1] - 0.01, neck[1] + 0.09, p[1])
        return add(neck, mul(sub(p, neck), 1 + (person["head"] - 1) * k)) if k else p
    points = [stylise(p) if p[1] > neck[1] - 0.02 and abs(p[0]) < 0.14 else p for p in points]
    thin, jaw = person.get("neck", 1.0), joint("head____head")
    def slim(p):
        k = smooth(neck[1] - 0.075, neck[1] - 0.02, p[1]) * smooth(jaw[1] + 0.045, jaw[1] - 0.02, p[1]) * (abs(p[0]) < 0.085)
        size = 1 - (1 - thin) * k
        return (p[0] * size, p[1], neck[2] + (p[2] - neck[2]) * size) if p[2] < neck[2] + 0.075 else p
    points = [slim(p) for p in points] if thin < 1 else points
    hips = joint(BONES["Hips"][1])
    if person.get("belly"):
        at = (0, hips[1] + 0.10 * b, 0)
        points = [(p[0] * (1 + 1.2 * person["belly"] * math.exp(-((p[1] - at[1]) / 0.13) ** 2) * (abs(p[0]) < 0.22)), p[1],
                   p[2] + person["belly"] * math.exp(-((p[1] - at[1]) / 0.12) ** 2 - (p[0] / 0.16) ** 2) * smooth(-0.02, 0.09, p[2])) for p in points]
    eyes = [joint(f"eye.{s}____head") for s in "LR"]

    joints = {n: joint(j) for n, (_, j, _) in BONES.items()}
    ours = {}
    for i, n in enumerate(NAMES):
        for old in BONES[n][2]:
            ours[old] = i
    def owner(bone):
        while bone not in ours:
            bone = skeleton["bones"][bone]["parent"]
        return ours[bone]
    weights = [{} for _ in points]
    for bone, pairs in detail.items():
        for i, w in pairs:
            weights[i][owner(bone)] = weights[i].get(owner(bone), 0) + w
    weights = [w or {0: 1.0} for w in weights]

    top, bottom = person["top"], person["bottom"]
    shoulder = joints["LeftUpperArm"][0]
    limit = shoulder * 1.36  # everything of the trunk is closer to the middle than this
    waist = joints["Hips"][1] + 0.035 * b
    shirt_low = joints["Hips"][1] + top["low"] * b
    collar = joints["Neck"][1] - 0.012
    ankle = joints["LeftFoot"][1]
    hem = ankle + 0.02 if bottom == "trousers" else joints["LeftLowerLeg"][1] + 0.045
    neck_size = max(abs(points[i][0]) for i in body if abs(points[i][1] - joints["Neck"][1] - 0.02) < 0.015 and abs(points[i][0]) < 0.1) / 0.0445
    legs_top = joints["Hips"][1] - 0.03 * b
    arm = [joints["LeftUpperArm"], joints["LeftLowerArm"], joints["LeftHand"]]
    def on_arm(p):  # 0 at the shoulder, 1 at the elbow, 2 at the hand, 0 for everything that is not an arm
        if abs(p[0]) < shoulder * 0.985 or p[1] < joints["Hips"][1] + 0.04 * b and abs(p[0]) < arm[1][0]:
            return 0.0
        q = (abs(p[0]), p[1], p[2])
        upper, lower = sub(arm[1], arm[0]), sub(arm[2], arm[1])
        first = dot(sub(q, arm[0]), upper) / dot(upper, upper)
        return first if first < 1 else 1 + max(0.0, dot(sub(q, arm[1]), lower) / dot(lower, lower))
    open_neck = 0.045 * neck_size + (0.0 if top["collar"] else 0.016)
    def in_top(p):
        # without a collar the neck of the garment is cut lower, most in front
        cut = 0.0 if top["collar"] else 0.022 * smooth(-0.02, 0.06, p[2])
        return shirt_low < p[1] < collar - cut + 0.9 * max(0, abs(p[0]) - open_neck) and on_arm(p) < top["sleeve"] or on_arm(p) > 0 and on_arm(p) < top["sleeve"]
    def in_legs(p): return hem < p[1] < legs_top and abs(p[0]) < limit * 1.25
    def pick(faces, test): return [f for f in faces if test(average(points, f))]
    tights = groups["helper-tights"]
    outline = Outline(points, body, joints, limit)
    over = 0.018 if bottom in ("saree",) else 0.0
    if bottom == "saree":
        push_top = lambda p: 0.005 + 0.003 * smooth(0.1, 0.6, on_arm(p))
    else:
        push_top = lambda p: (0.012 + 0.006 * smooth(collar - 0.05, shirt_low, p[1])) * (0.7 if top["sleeve"] > 1 else 1) + 0.004 * smooth(0.1, 0.6, on_arm(p)) + (0.024 * smooth(waist + 0.26 * b, waist + 0.02, p[1]) if bottom == "veshti" and on_arm(p) == 0 else 0)
    hang = None if bottom in ("saree", "skirt") else loose(waist + 0.13 * b, shirt_low, limit)
    clothes = [cloth("Top", pick(tights, in_top), points, weights, push_top, 6, shirt_low, limit, hang)]
    if top["collar"]:
        add_buttons(clothes[0], collar - 0.03, shirt_low + 0.004)
        add_collar(clothes[0], joints, neck_size)
    if bottom == "shorts":
        clothes.append(cloth("Bottom", pick(tights, in_legs), points, weights, lambda p: 0.002 + 0.029 * smooth(legs_top, hem, p[1]), 5, hem, limit * 1.25))
    elif bottom == "trousers":
        clothes.append(cloth("Bottom", pick(tights, in_legs), points, weights, lambda p: 0.006 + 0.024 * smooth(legs_top, hem, p[1]), 6, hem, limit * 1.5))
    else:
        flare = {"saree": 0.10, "veshti": 0.16, "skirt": 0.42}[bottom]
        hem = ankle - 0.030 if bottom != "skirt" else ankle + 0.05
        clothes.append(skirt("Bottom", outline, joints, waist + (0.055 * b if bottom != "veshti" else 0.03 * b), hem, flare, 15 if bottom == "skirt" else 9, bottom != "skirt", 0.055 if bottom != "veshti" else 0.045, 0.012 if bottom != "veshti" else 0.005))
    if bottom == "saree":
        # across the front from the right hip to the left shoulder, then loose down the back
        y0, y1 = waist + 0.02 * b, joints["LeftUpperArm"][1] + 0.05
        def edge(p):  # how far inside the slanting edge, in metres
            return (p[0] + shoulder * 0.95 - (shoulder * 1.45) * smooth(0.42, 1.0, (p[1] - y0) / (y1 - y0))) if p[2] > -0.02 else (p[0] - 0.045 if p[1] > y1 - 0.09 else -1)
        def in_pallu(p):
            return y0 - 0.02 < p[1] < collar + 0.9 * max(0, abs(p[0]) - open_neck) and abs(p[0]) < limit and on_arm(p) < 0.16 and edge(p) > 0
        pallu = cloth("Pallu", pick(tights, in_pallu), points, weights, lambda p: 0.017 + 0.004 * math.sin(p[0] * 45 + p[1] * 38), 9, -9, limit, None,
                      lambda p: ((1.0 + 0.13 * math.sin(p[0] * 45 + p[1] * 38),) * 3) + (0.0 if edge(p) < 0.040 else 1.0,))
        pallu_tail(pallu, outline, joints, limit)
        clothes.append(pallu)

    lips = {}
    for part in ("mouth-upperlip-volume-incr", "mouth-lowerlip-volume-incr"):
        offsets = read_target(folder, part)
        most = max(math.sqrt(dot(o, o)) for o in offsets.values())
        for i, o in offsets.items():
            lips[i] = max(lips.get(i, 0), smooth(0.15, 0.6, math.sqrt(dot(o, o)) / most))
    mouth = average(points, [i for i, v in lips.items() if v > 0.9])

    skin, index = Mesh("Skin", 0.62), {}
    def skin_color(p):
        c = mix(SKIN, SHADE, 0.6 * smooth(0.5, 0.0, p[1]))
        for s in (-1, 1):  # warm cheeks
            c = mix(c, WARM, 0.5 * math.exp(-dot(*[sub(p, (s * 0.04, eyes[0][1] - 0.035, eyes[0][2] + 0.02))] * 2) / 0.022 ** 2))
        return c
    leg_cover = hem + (0.03 if bottom in ("shorts", "trousers") else 0.10)
    def shown(p):
        trunk = shirt_low + 0.02 < p[1] < collar - (0.012 if top["collar"] else 0.045) + 0.9 * max(0, abs(p[0]) - open_neck) and on_arm(p) < top["sleeve"] - 0.10
        sleeve = 0 < on_arm(p) < top["sleeve"] - 0.10
        return not (trunk or sleeve or (leg_cover < p[1] < waist + 0.03 and abs(p[0]) < limit * 1.25))
    for face in groups["body"]:
        if shown(average(points, face)):
            for i in face:
                if i not in index:
                    index[i] = skin.add(points[i], mix(skin_color(points[i]), LIPS, 0.8 * lips.get(i, 0)), weights[i])
            skin.faces += [tuple(index[i] for i in t) for t in triangles(face)]

    ball, middles = Mesh("Eyes", 0.10), []
    for s in "lr":
        verts = {i for f in groups[f"helper-{s}-eye"] for i in f}
        middle = mul(tuple(min(points[i][a] for i in verts) + max(points[i][a] for i in verts) for a in range(3)), 0.5)
        radius = (max(points[i][1] for i in verts) - min(points[i][1] for i in verts)) / 2
        eyeball(ball, middle, radius)
        middles.append((middle, radius))
    # teeth and tongue, and a face that can move: every movement is a mix of face shapes of MakeHuman
    inside = Mesh("Mouth", 0.35)
    place = {}
    for part, color in (("upper-teeth", TEETH), ("lower-teeth", TEETH), ("tongue", TONGUE)):
        for face in groups["helper-" + part]:
            for i in face:
                if i not in place:
                    # darker towards the throat, where no light comes
                    place[i] = inside.add(points[i], mul(color, 0.25 + 0.75 * smooth(mouth[2] - 0.045, mouth[2] - 0.012, points[i][2])), weights[i])
            inside.faces += [tuple(place[i] for i in t) for t in triangles(face)]
    throat, lowered = add(mouth, (0, -0.003, -0.044)), len(inside.points)
    ellipsoid(inside, throat, (0.021, 0.015, 0.024), (0.035, 0.010, 0.008), {NAMES.index("Head"): 1.0})
    size = scale * person["head"]
    skin.moves = {"blink": [close_eye(p, middles) for p in skin.points]}
    inside.moves = {"blink": [(0.0, 0.0, 0.0)] * len(inside.points)}
    for move, mixed in MOVES.items():
        far = {}
        for target, amount in mixed.items():
            for i, o in read_target(folder, target).items():
                far[i] = add(far.get(i, (0.0, 0.0, 0.0)), mul(o, amount * size))
        for mesh, places in ((skin, index), (inside, place)):
            rows = [(0.0, 0.0, 0.0)] * len(mesh.points)
            for i, at in places.items():
                rows[at] = far.get(i, rows[at])
            mesh.moves[move] = rows
        if move == "jaw":  # the dark behind the teeth opens with the mouth
            inside.moves[move][lowered:] = [(0.0, 1.1 * (p[1] - throat[1]) - 0.008, 0.0) for p in inside.points[lowered:]]

    skull = add(mul(add(eyes[0], eyes[1]), 0.5), (0, 0.03, -0.06))
    style = person["hair"]
    forehead = 0.47 if style in ("bun", "braid") else 0.55
    def on_scalp(p):
        out = norm(sub(p, skull))
        if abs(p[0]) > 0.074 and p[1] < eyes[0][1] + 0.022:  # the ears
            return False
        line = forehead if out[2] > 0.45 else forehead - (forehead + 0.42) * smooth(0.45, -0.35, out[2])  # forehead to nape
        return out[1] > line and (style != "bald" or out[1] < 0.42 + 0.5 * smooth(-0.55, -0.95, out[2]) and out[2] < 0.42)
    locks = hair(points, pick(groups["body"], on_scalp), skull, eyes, groups["body"], style, forehead)
    beard = Mesh("Beard", 0.62)
    eyebrows(beard, points, skull, eyes, groups["body"])
    if person.get("moustache") or person.get("beard"):
        facial_hair(beard, points, groups["body"], mouth, eyes, person.get("moustache"), person.get("beard"))
    near = [min((k for k in range(len(skin.points)) if abs(skin.points[k][1] - p[1]) < 0.02), key=lambda k: dot(sub(skin.points[k], p), sub(skin.points[k], p))) for p in beard.points]
    beard.moves = {name: [rows[k] for k in near] for name, rows in skin.moves.items()}  # hair moves with the skin under it
    beard.half = True

    extra, head = Mesh("Extra", 0.5), {NAMES.index("Head"): 1.0}
    if style in ("bun", "braid"):
        rng = random.Random(3)
        ears = [max((points[i] for i in body if eyes[0][1] - 0.055 < points[i][1] < eyes[0][1] - 0.02 and points[i][1] > joints["Head"][1] - 0.02), key=lambda p: s * p[0]) for s in (-1, 1)]
        for ear in ears:
            ellipsoid(extra, add(ear, (0, -0.006, 0.004)), (0.0045, 0.006, 0.0045), GOLD, head, 5, 8)
        front = max((points[i] for i in body if abs(points[i][0]) < 0.006 and abs(points[i][1] - eyes[0][1] - 0.026) < 0.008), key=lambda p: p[2])
        ellipsoid(extra, front, (0.0042, 0.0042, 0.0020), (0.45, 0.012, 0.02), head, 5, 10)
        for side in ("Left", "Right"):
            a, h = joints[side + "LowerArm"], joints[side + "Hand"]
            way = norm(sub(h, a))
            for n, color in enumerate((GOLD, (0.40, 0.03, 0.04), GOLD) if style == "bun" else ((0.05, 0.25, 0.10), (0.05, 0.25, 0.10))):
                ring(extra, add(a, mul(sub(h, a), 0.84 + 0.028 * n)), 0.0275 * b ** 0.5, 0.0024, color, {NAMES.index(side + "LowerArm"): 1.0}, way)
        # jasmine in the hair
        middle = add(skull, (0, -0.022, -0.112)) if style == "bun" else add(skull, (0, -0.045, -0.100))
        size = (0.050, 0.046) if style == "bun" else (0.034, 0.030)
        for n in range(90 if style == "bun" else 46):
            a = n * 2.39996
            at = add(middle, (math.cos(a) * size[0] * rng.uniform(0.9, 1.12), math.sin(a) * size[1] * rng.uniform(0.9, 1.12), rng.uniform(-0.012, 0.012) + 0.010))
            ellipsoid(extra, at, (0.0058, 0.0062, 0.0058), mul((0.80, 0.78, 0.66), rng.uniform(0.85, 1.1)), head, 3, 5)
    if person.get("cap"):
        rows, sides = [], 28
        crown = max(points[i][1] for i in body)
        wide = max(abs(points[i][0]) for i in body if abs(points[i][1] - crown + 0.075) < 0.01) + 0.011
        zs = [points[i][2] for i in body if abs(points[i][1] - crown + 0.075) < 0.01]
        deep, middle_z = (max(zs) - min(zs)) / 2 + 0.013, (max(zs) + min(zs)) / 2
        for r, (size, y) in enumerate(((1.0, -0.070), (1.01, -0.045), (0.99, -0.015), (0.92, 0.010), (0.6, 0.022), (0.0, 0.026))):
            rows.append([extra.add((math.cos(k * math.tau / sides) * wide * size, crown + y + 0.006, middle_z + math.sin(k * math.tau / sides) * deep * size),
                                   mul((0.80, 0.79, 0.74), 0.82 if r < 2 and k % 2 else 1.0), head) for k in range(sides)])
        for a, c in zip(rows, rows[1:]):
            extra.faces += [t for k in range(sides) for t in ((a[k], c[k], c[(k + 1) % sides]), (a[k], c[(k + 1) % sides], a[(k + 1) % sides]))]
    for mesh in clothes:
        mesh.half = True
    locks.half = True
    out = write_glb(name, {"Skin": [skin, inside, beard], "Clothes": clothes + [locks, ball] + ([extra] if extra.faces else [])}, joints)
    print(f"{name}: {out.stat().st_size / 1e6:.1f} MB, {sum(len(m.faces) for m in clothes + [skin, locks, ball, extra])} triangles, neck {neck_size:.2f}")


def close_eye(p, eyes):
    """Turns the upper eyelid down over the eyeball."""
    for middle, radius in eyes:
        d = sub(p, middle)
        far = math.sqrt(dot(d, d)) / radius
        if far < 2.0 and d[2] > 0 and d[1] > -0.25 * radius and abs(d[0]) < radius * 1.5:
            size, angle = math.hypot(d[1], d[2]), math.atan2(d[1], d[2])
            down = 0.98 * smooth(2.0, 1.1, far) * smooth(1.45, 0.75, abs(d[0]) / radius) * smooth(-0.25, 0.25, d[1] / radius)
            new = max(angle - down, -0.30)
            size = max(size, radius * 1.04)
            return sub((p[0], middle[1] + math.sin(new) * size, middle[2] + math.cos(new) * size), p) if down > 0.001 else (0.0, 0.0, 0.0)
    return (0.0, 0.0, 0.0)


def main(folder, names):
    source, groups = read_obj(folder / "base.obj")
    skeleton = json.loads((folder / "default.mhskel").read_text())
    detail = json.loads((folder / "default_weights.mhw").read_text())["weights"]
    for name in names or PEOPLE:
        make(name, PEOPLE[name], folder, source, groups, skeleton, detail)


if __name__ == "__main__":
    if len(sys.argv) < 2 or any(n not in PEOPLE for n in sys.argv[2:]):
        sys.exit(__doc__)
    main(Path(sys.argv[1]), sys.argv[2:])
