#!/usr/bin/env python3
"""Make assets/characters/boy.glb: a stylised 10-year-old boy in shirt and shorts, with a skeleton.

Usage: python3 tools/make_boy.py <folder with the MakeHuman files>
The files (all CC0) are listed in assets/CREDITS.md. Only the standard library is used.
Skin under the clothes is left out, so the file never holds an undressed body.
"""
import json
import math
import random
import struct
import sys
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets/characters/boy.glb"
HEIGHT = 1.36
TARGETS = {
    "asian-male-child": 0.34, "caucasian-male-child": 0.33, "african-male-child": 0.33,
    "universal-male-child-averagemuscle-averageweight": 1.0,
    "male-child-averagemuscle-averageweight-idealproportions": 0.6,
    "mouth-angles-up": 0.75, "mouth-scale-horiz-incr": 0.25,  # a small smile
}
# Colours are linear light, so they look darker here than on the screen.
SKIN = (0.300, 0.140, 0.072)
SHADE = (0.215, 0.096, 0.050)
WARM = (0.35, 0.120, 0.066)
LIPS = (0.23, 0.072, 0.052)
SHIRT = (0.55, 0.51, 0.42)
SHORTS = (0.030, 0.042, 0.090)
HAIR = (0.012, 0.009, 0.008)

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


def morph(points, folder):
    points = list(points)
    for name, weight in TARGETS.items():
        for i, offset in read_target(folder, name).items():
            points[i] = add(points[i], mul(offset, weight))
    return points


def average(points, indices): return mul(tuple(map(sum, zip(*(points[i] for i in indices)))), 1 / len(indices))


class Mesh:
    """One material's part: points, normals, colours, weights and triangles."""
    def __init__(self, name, roughness, color=(1, 1, 1)):
        self.name, self.roughness, self.color = name, roughness, color
        self.points, self.colors, self.weights, self.faces = [], [], [], []

    def add(self, point, color, weights):
        self.points.append(point); self.colors.append(color); self.weights.append(weights)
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


def cloth(name, color, faces, points, weights, push, rounds, hem, hang=None):
    """Garment from a set of faces: smoothed, pushed outwards, with a straight, folded hem."""
    shape = relax({i: points[i] for f in faces for i in f}, faces, rounds)
    edges = {}
    for a, b in edge_loops(faces):
        edges.setdefault(a, []).append(b); edges.setdefault(b, []).append(a)
    low = {i for i in edges if abs(shape[i][1] - hem) < 0.075 and abs(shape[i][0]) < 0.2}
    for _ in range(6):
        shape.update({i: mix(shape[i], mul(add(shape[n[0]], shape[n[1]]), 0.5), 0.5) for i, n in edges.items() if len(n) == 2 and i not in low})
    shape.update({i: (shape[i][0], hem, shape[i][2]) for i in low})
    if hang:
        shape = hang(shape)
    normals = {i: norm((n[0], n[1] * smooth(hem, hem + 0.12, shape[i][1]), n[2])) for i, n in surface_normals(shape, faces).items()}
    mesh, index = Mesh(name, 0.85, color), {}
    for i, p in shape.items():
        index[i] = mesh.add(add(p, mul(normals[i], push(p))), (1, 1, 1), weights[i])
    for face in faces:
        mesh.faces += [tuple(index[i] for i in t) for t in triangles(face)]
    inner = {}
    for a, b in edge_loops(faces):
        for i in (a, b):
            if i not in inner:
                inner[i] = mesh.add(add(shape[i], mul(normals[i], push(shape[i]) - 0.012)), (0.45, 0.45, 0.45), weights[i])
        mesh.faces += [(index[b], index[a], inner[a]), (index[b], inner[a], inner[b])]
    return mesh


def add_collar(mesh, joints):
    """A pointed shirt collar around the neck opening."""
    chest, neck = {NAMES.index("Chest"): 1.0}, joints["Neck"]
    steps, rows = 40, []
    for k in range(steps + 1):
        a = math.radians(100 + 340 * k / steps)  # starts and ends beside the front
        way = (math.cos(a), 0, math.sin(a))
        front = smooth(0.3, 0.98, way[2])
        inner = (neck[0] + way[0] * 0.050, neck[1] + 0.020 - 0.032 * smooth(-1, 1, way[2]), neck[2] + 0.004 + way[2] * 0.052)
        fold = add(inner, (way[0] * 0.010, 0.006, way[2] * 0.010))
        tip = add(fold, (way[0] * (0.022 + 0.004 * front), -0.022 - 0.022 * front - 0.022 * smooth(0.2, -0.9, way[2]), way[2] * (0.022 + 0.016 * front)))
        rows.append([mesh.add(p, (c,) * 3, chest) for p, c in ((add(inner, (0, -0.016, 0)), 0.6), (inner, 0.85), (fold, 1.08), (tip, 1.05))])
    for a, b in zip(rows, rows[1:]):
        for j in range(3):
            mesh.faces += [(a[j], b[j], b[j + 1]), (a[j], b[j + 1], a[j + 1])]


def loose(top, bottom):
    """Below the waist a shirt hangs in an oval around the body instead of following it."""
    def hang(shape):
        zone = [p for p in shape.values() if p[1] < top and abs(p[0]) < 0.2]
        wide = max(abs(p[0]) for p in zone)
        back, front = min(p[2] for p in zone), max(p[2] for p in zone)
        middle, deep = (back + front) / 2, (front - back) / 2
        def oval(p):
            if p[1] > top or abs(p[0]) > 0.2:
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


def hair(points, faces, center, eyes, body_faces):
    """A cap close to the scalp, covered with thick combed locks."""
    rng = random.Random(1992)
    normals = surface_normals(points, faces)
    mesh, index, whole = Mesh("Hair", 0.55, HAIR), {}, {NAMES.index("Head"): 1.0}
    for i in normals:
        index[i] = mesh.add(add(points[i], mul(normals[i], 0.008)), (1, 1, 1), whole)
    for face in faces:
        mesh.faces += [tuple(index[i] for i in t) for t in triangles(face)]
    low, high = min(points[i][1] for i in normals), max(points[i][1] for i in normals)
    for face in faces * 5:
        spread = [rng.random() + 0.05 for _ in face]
        root = mul(tuple(map(sum, zip(*(mul(points[i], w) for i, w in zip(face, spread))))), 1 / sum(spread))
        out = norm(sub(root, center))
        up = (root[1] - low) / (high - low)
        # combed from a side parting: down the sides and back, forward over the forehead
        side = 1.0 if root[0] > 0.028 else -1.0
        comb = (side * (1.0 if up > 0.6 else 0.12), -0.3 - 1.0 * (1 - up), 0.55 if out[2] > 0.2 else -0.35)
        comb = add(comb, tuple(rng.uniform(-0.22, 0.22) for _ in range(3)))
        length = rng.uniform(0.020, 0.030) + 0.030 * smooth(0.35, 0.9, up)
        lock(mesh, root, norm(sub(root, center)), comb, length, rng.uniform(0.0030, 0.0055),
             rng.uniform(0.003, 0.007) + 0.010 * smooth(0.4, 1.0, up), rng.uniform(0.6, 1.6), whole, center)
    front = surface_normals(points, [f for f in body_faces if points[f[0]][2] > eyes[0][2] - 0.03 and points[f[0]][1] > eyes[0][1] - 0.02])
    for eye in eyes:  # eyebrows
        side = 1 if eye[0] > 0 else -1
        for k in range(26):
            t = k / 25
            x, y = eye[0] + side * (-0.021 + 0.044 * t), eye[1] + 0.0205 + 0.0055 * math.sin(math.pi * (0.1 + 0.75 * t)) + rng.uniform(-0.0014, 0.0014)
            close = sorted((i for i in front if front[i][2] > 0.3), key=lambda i: (points[i][0] - x) ** 2 + (points[i][1] - y) ** 2)[:4]
            z = max(points[i][2] for i in close[:4 if t < 0.55 else 2]) + 0.0006
            out = norm(average(front, close))
            lock(mesh, (x, y, z), out, (side, 0.5 - 0.9 * t, 0), 0.009, 0.0011, 0.0009, 1.6, whole, sub((x, y, z), mul(out, 0.08)))
    # make sure that the locks face outwards
    mesh.faces = [f if dot(cross(sub(mesh.points[f[1]], mesh.points[f[0]]), sub(mesh.points[f[2]], mesh.points[f[0]])),
                           sub(mesh.points[f[0]], center)) >= 0 else (f[0], f[2], f[1]) for f in mesh.faces]
    return mesh


def eyeball(mesh, center, radius):
    """Rings around the way he looks, so the iris needs no texture."""
    rings = [(0, (0.005,) * 3), (12, (0.005,) * 3), (13, (0.09, 0.04, 0.018)), (31, (0.11, 0.048, 0.022)),
             (35, (0.02, 0.01, 0.008)), (38, (0.62, 0.58, 0.54)), (55, (0.66, 0.62, 0.58)), (90, (0.5, 0.42, 0.38)), (130, (0.4, 0.3, 0.28))]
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


def write_glb(meshes, joints):
    data, views, accessors = bytearray(), [], []

    def put(rows, kind, code, size, target=None):
        flat = [v for row in rows for v in row]
        while len(data) % 4:
            data.append(0)
        start = len(data)
        data.extend(struct.pack(f"<{len(flat)}{code}", *flat))
        views.append({"buffer": 0, "byteOffset": start, "byteLength": len(data) - start, **({"target": target} if target else {})})
        accessors.append({"bufferView": len(views) - 1, "componentType": {"f": 5126, "H": 5123, "I": 5125}[code],
                          "count": len(rows), "type": kind})
        if size:
            accessors[-1].update(min=[min(r[i] for r in rows) for i in range(3)], max=[max(r[i] for r in rows) for i in range(3)])
        return len(accessors) - 1

    primitives, materials = [], []
    for m in meshes:
        bones, amounts = [], []
        for w in m.weights:
            top = sorted(w.items(), key=lambda x: -x[1])[:4]
            top += [(0, 0.0)] * (4 - len(top))
            total = sum(x[1] for x in top)
            bones.append([x[0] for x in top]); amounts.append([x[1] / total for x in top])
        primitives.append({"attributes": {
            "POSITION": put(m.points, "VEC3", "f", True, 34962), "NORMAL": put(m.normals(), "VEC3", "f", False, 34962),
            "COLOR_0": put([(*c, 1.0) for c in m.colors], "VEC4", "f", False, 34962),
            # the shirt keeps its place on the body as UV, for the checks in checked_cloth.gdshader
            **({"TEXCOORD_0": put([(p[0], p[1]) for p in m.points], "VEC2", "f", False, 34962)} if m.name == "Shirt" else {}),
            "JOINTS_0": put(bones, "VEC4", "H", False, 34962), "WEIGHTS_0": put(amounts, "VEC4", "f", False, 34962)},
            "indices": put([(i,) for f in m.faces for i in f], "SCALAR", "I", False, 34963), "material": len(materials)})
        materials.append({"name": m.name, "doubleSided": m.name != "Eyes", "pbrMetallicRoughness": {
            "baseColorFactor": [*m.color, 1.0], "metallicFactor": 0.0, "roughnessFactor": m.roughness}})
    nodes = []
    for name, (parent, _, _) in BONES.items():
        at = sub(joints[name], joints[parent]) if parent else joints[name]
        children = [NAMES.index(n) for n, b in BONES.items() if b[0] == name]
        nodes.append({"name": name, "translation": list(at), **({"children": children} if children else {})})
    inverse = put([(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, *mul(joints[n], -1), 1) for n in NAMES], "MAT4", "f", False)
    nodes.append({"name": "Body", "mesh": 0, "skin": 0})
    gltf = {"asset": {"version": "2.0", "generator": "tools/make_boy.py"}, "scene": 0,
            "scenes": [{"nodes": [0, len(nodes) - 1]}], "nodes": nodes, "materials": materials,
            "meshes": [{"name": "Boy", "primitives": primitives}],
            "skins": [{"joints": list(range(len(NAMES))), "inverseBindMatrices": inverse, "skeleton": 0}],
            "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(data)}]}
    text = json.dumps(gltf, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    data.extend(b"\0" * (-len(data) % 4))
    OUT.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(data)) + struct.pack("<I4s", len(text), b"JSON") + text
                    + struct.pack("<I4s", len(data), b"BIN\0") + data)


def main(folder):
    points, groups = read_obj(folder / "base.obj")
    points = morph(points, folder)
    skeleton = json.loads((folder / "default.mhskel").read_text())
    detail = json.loads((folder / "default_weights.mhw").read_text())["weights"]
    body = {i for f in groups["body"] for i in f}
    low, high = min(points[i][1] for i in body), max(points[i][1] for i in body)
    scale = HEIGHT / (high - low)
    points = [((x) * scale, (y - low) * scale, z * scale) for x, y, z in points]

    def joint(name): return average(points, skeleton["joints"][name])

    # Animated-film proportions: a slightly larger head and eyes, on the same body.
    neck = joint("neck02____head")
    eyes = [joint(f"eye.{s}____head") for s in "LR"]
    def stylise(p):
        for e in eyes:
            d = sub(p, e)
            grow = 1 + 0.16 * math.exp(-dot(d, d) / 0.022 ** 2)
            p = add(e, mul(d, grow))
        k = smooth(neck[1] - 0.01, neck[1] + 0.09, p[1])
        return add(neck, mul(sub(p, neck), 1 + 0.12 * k)) if k else p
    head_like = [p[1] > neck[1] - 0.02 and abs(p[0]) < 0.14 for p in points]
    points = [stylise(p) if h else p for p, h in zip(points, head_like)]

    joints = {name: joint(j) for name, (_, j, _) in BONES.items()}
    ours = {}
    for i, name in enumerate(NAMES):
        for old in BONES[name][2]:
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

    waist = joints["Hips"][1] + 0.035
    hem = joints["LeftLowerLeg"][1] + 0.045
    shirt_low = joints["Hips"][1] - 0.075
    collar = joints["Neck"][1] - 0.012
    arm_from, arm_to = joints["LeftUpperArm"], joints["LeftLowerArm"]
    def on_arm(p):  # 0 at the shoulder, 1 at the elbow, 0 for everything that is not an arm
        if abs(p[0]) < 0.145 or p[1] < 0.75:
            return 0.0
        way = sub(arm_to, arm_from)
        return dot(sub((abs(p[0]), p[1], p[2]), arm_from), way) / dot(way, way)
    def in_shirt(p): return p[1] > shirt_low and p[1] < collar + 0.9 * max(0, abs(p[0]) - 0.045) and on_arm(p) < 0.62
    def in_shorts(p): return hem < p[1] < shirt_low + 0.045 and abs(p[0]) < 0.25
    def pick(faces, test): return [f for f in faces if test(average(points, f))]
    tights = groups["helper-tights"]
    shirt = cloth("Shirt", SHIRT, pick(tights, in_shirt), points, weights,
                  lambda p: 0.012 + 0.006 * smooth(collar - 0.05, shirt_low, p[1]) + 0.004 * smooth(0.1, 0.6, on_arm(p)), 6, shirt_low, loose(waist + 0.13, shirt_low))
    shorts = cloth("Shorts", SHORTS, pick(tights, in_shorts), points, weights,
                   lambda p: 0.002 + 0.029 * smooth(shirt_low + 0.03, hem, p[1]), 5, hem)
    add_buttons(shirt, collar - 0.03, shirt_low + 0.004)
    add_collar(shirt, joints)

    lips = {}
    for name in ("mouth-upperlip-volume-incr", "mouth-lowerlip-volume-incr"):
        offsets = read_target(folder, name)
        most = max(math.sqrt(dot(o, o)) for o in offsets.values())
        for i, o in offsets.items():
            lips[i] = max(lips.get(i, 0), smooth(0.15, 0.6, math.sqrt(dot(o, o)) / most))

    skin, index = Mesh("Skin", 0.62), {}
    def skin_color(p):
        c = mix(SKIN, SHADE, 0.6 * smooth(0.5, 0.0, p[1]))
        for s in (-1, 1):  # warm cheeks
            c = mix(c, WARM, 0.5 * math.exp(-dot(*[sub(p, (s * 0.04, eyes[0][1] - 0.035, eyes[0][2] + 0.02))] * 2) / 0.022 ** 2))
        return c
    def shown(p):
        return not ((shirt_low + 0.02 < p[1] < collar - 0.012 + 0.9 * max(0, abs(p[0]) - 0.045) and on_arm(p) < 0.52)
                    or (hem + 0.03 < p[1] < waist + 0.03 and abs(p[0]) < 0.25))
    for face in groups["body"]:
        if shown(average(points, face)):
            for i in face:
                if i not in index:
                    index[i] = skin.add(points[i], mix(skin_color(points[i]), LIPS, 0.8 * lips.get(i, 0)), weights[i])
            skin.faces += [tuple(index[i] for i in t) for t in triangles(face)]

    skull = add(mul(add(eyes[0], eyes[1]), 0.5), (0, 0.03, -0.06))
    def on_scalp(p):
        out = norm(sub(p, skull))
        if abs(p[0]) > 0.074 and p[1] < eyes[0][1] + 0.022:  # the ears
            return False
        line = 0.60 if out[2] > 0.45 else 0.60 - 1.02 * smooth(0.45, -0.35, out[2])  # forehead to nape
        return out[1] > line
    scalp = pick(groups["body"], on_scalp)
    locks = hair(points, scalp, skull, eyes, groups["body"])

    ball = Mesh("Eyes", 0.12)
    for s, e in zip("lr", eyes):
        verts = {i for f in groups[f"helper-{s}-eye"] for i in f}
        middle = mul(tuple(min(points[i][a] for i in verts) + max(points[i][a] for i in verts) for a in range(3)), 0.5)
        eyeball(ball, middle, (max(points[i][1] for i in verts) - min(points[i][1] for i in verts)) / 2)
    meshes = [skin, shirt, shorts, locks, ball]
    write_glb(meshes, joints)
    print(f"{OUT.name}: {OUT.stat().st_size / 1e6:.1f} MB, {sum(len(m.faces) for m in meshes)} triangles, "
          + ", ".join(f"{m.name} {len(m.faces)}" for m in meshes))
    print({k: tuple(round(x, 3) for x in v) for k, v in joints.items()})


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(Path(sys.argv[1]))
