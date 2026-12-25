#!/usr/bin/env python3
"""Draw our own textures: a neem sprig, a kolam and a tiling noise. Standard library only.

Usage: python3 tools/make_textures.py
"""
import math
import random
import struct
import zlib
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets/textures"


def save(name, size, pixels, channels):
    kind = {1: 0, 4: 6}[channels]
    rows = b"".join(b"\0" + bytes(pixels[y * size * channels:(y + 1) * size * channels]) for y in range(size))
    def chunk(tag, data): return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))
    (OUT / name).write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, kind, 0, 0, 0))
                             + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))


def neem(size=512):
    """Five sprigs that fan out from the bottom, each with pairs of narrow leaflets."""
    rng = random.Random(7)
    image = bytearray(size * size * 4)
    for i in range(size * size):  # transparent, but green, so that edges do not turn dark
        image[i * 4:i * 4 + 3] = bytes((70, 104, 40))

    def leaflet(x, y, angle, length, width, color):
        c, s = math.cos(angle), math.sin(angle)
        reach = int(length + 2)
        for py in range(max(0, int(y) - reach), min(size, int(y) + reach)):
            for px in range(max(0, int(x) - reach), min(size, int(x) + reach)):
                u, v = (px - x) * c + (py - y) * s, -(px - x) * s + (py - y) * c
                if 0 <= u <= length:
                    t = u / length
                    half = width * math.sin(math.pi * t ** 0.75) * (1 + 0.10 * math.sin(t * 40))
                    bend = v - length * 0.10 * t * t
                    if abs(bend) < half:
                        light = 1.18 if abs(bend) < 0.9 else 0.88 + 0.2 * (bend > 0) + 0.1 * t
                        i = (py * size + px) * 4
                        image[i:i + 4] = bytes(min(255, int(k * light)) for k in color) + b"\xff"
    for sprig in range(6):
        aim = -math.pi / 2 + (sprig - 2.5) * 0.44 + rng.uniform(-0.08, 0.08)
        x, y, reach = size / 2, size * 0.97, size * rng.uniform(0.78, 0.92)
        for k in range(15):
            t = (k + 2) / 16
            at = aim + (sprig - 2.5) * 0.12 * t
            px, py = x + math.cos(at) * reach * t * 0.92, y + math.sin(at) * reach * t
            for side in (-1, 1):
                tone = rng.uniform(0.8, 1.2)
                color = (74 * tone, 112 * tone, 40 * tone) if rng.random() > 0.05 else (150, 140, 50)
                leaflet(px, py, at + side * (1.0 - 0.45 * t), size * rng.uniform(0.12, 0.16) * (1.1 - 0.4 * t), size * 0.0165, color)
    save("neem_leaves.png", size, image, 4)


def kolam(size=512, dots=3):
    """White rice-flour lines that loop around a diamond of dots."""
    rng = random.Random(3)
    step = size / (dots + 1.6)
    alpha = [0.0] * (size * size)

    def dab(x, y, radius, strength):
        for py in range(max(0, int(y - radius - 1)), min(size, int(y + radius + 2))):
            for px in range(max(0, int(x - radius - 1)), min(size, int(x + radius + 2))):
                a = strength * min(1, max(0, radius + 0.5 - math.hypot(px - x, py - y)))
                alpha[py * size + px] = max(alpha[py * size + px], a)

    def line(points):
        for (x, y), (x2, y2) in zip(points, points[1:]):
            n = max(1, int(math.hypot(x2 - x, y2 - y) / 1.5))
            for k in range(n):
                dab(x + (x2 - x) * k / n, y + (y2 - y) * k / n, 4.6 + rng.uniform(-1.0, 0.6), rng.uniform(0.6, 1.0))
    half = dots // 2
    for i in range(-half, half + 1):
        for j in range(-half, half + 1):
            if abs(i) + abs(j) <= half:
                x, y = size / 2 + i * step, size / 2 + j * step
                dab(x, y, 9, 1)
                loop = [a / 48 * math.tau for a in range(49)]
                line([(x + math.cos(a) * step * (0.60 + 0.13 * math.cos(4 * a)), y + math.sin(a) * step * (0.60 + 0.13 * math.cos(4 * a))) for a in loop])
    for k in range(4):  # a petal on every corner
        a = k * math.pi / 2
        c = (size / 2 + math.cos(a) * step * 1.95, size / 2 + math.sin(a) * step * 1.95)
        line([(c[0] + math.cos(t / 30 * math.tau) * step * 0.24, c[1] + math.sin(t / 30 * math.tau) * step * 0.24) for t in range(31)])
    pixels = bytearray()
    for a in alpha:
        pixels += bytes((244, 240, 230, int(255 * a)))
    save("kolam.png", size, pixels, 4)


def noise(size=256):
    """Soft cloud noise that repeats without a seam."""
    rng = random.Random(11)
    total = [0.0] * (size * size)
    for cells, weight in ((4, 0.5), (8, 0.27), (16, 0.14), (32, 0.09)):
        grid = [[rng.random() for _ in range(cells)] for _ in range(cells)]
        for y in range(size):
            gy = y / size * cells
            j, fy = int(gy), gy % 1
            fy = fy * fy * (3 - 2 * fy)
            for x in range(size):
                gx = x / size * cells
                i, fx = int(gx), gx % 1
                fx = fx * fx * (3 - 2 * fx)
                a = grid[j][i] * (1 - fx) + grid[j][(i + 1) % cells] * fx
                b = grid[(j + 1) % cells][i] * (1 - fx) + grid[(j + 1) % cells][(i + 1) % cells] * fx
                total[y * size + x] += weight * (a * (1 - fy) + b * fy)
    low, high = min(total), max(total)
    save("noise.png", size, bytes(int(255 * (v - low) / (high - low)) for v in total), 1)


if __name__ == "__main__":
    neem()
    kolam()
    noise()
    print("wrote neem_leaves.png, kolam.png and noise.png")
