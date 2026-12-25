#!/usr/bin/env python3
"""Makes the sounds of the game from nothing but arithmetic, and saves them in assets/sounds/.

Usage: python3 tools/make_sounds.py [name ...]     without names: all of them

Every function below returns a list of samples between -1 and 1. Nothing is recorded or copied, so all of it is our own.
"""
import array
import math
import random
import sys
import wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "assets" / "sounds"
TAU = math.tau


# --- small building blocks

def silence(seconds):
    return [0.0] * int(seconds * RATE)


def add(target, sound, at=0.0, loud=1.0, around=False):
    """Mixes a sound in. With "around", what sticks out at the end continues at the beginning, for a loop without a click."""
    start = int(at * RATE)
    size = len(target)
    for i, value in enumerate(sound):
        k = start + i
        if k >= size:
            if not around:
                break
            k %= size
        target[k] += value * loud
    return target


def noise(seconds, rng):
    return [rng.uniform(-1, 1) for _ in range(int(seconds * RATE))]


def low(sound, cut):
    """Low-pass filter. "cut" is a number of hertz, or a function of the time in seconds."""
    out, y = [], 0.0
    for i, x in enumerate(sound):
        hz = cut(i / RATE) if callable(cut) else cut
        y += (1 - math.exp(-TAU * hz / RATE)) * (x - y)
        out.append(y)
    return out


def high(sound, cut):
    return [x - y for x, y in zip(sound, low(sound, cut))]


def ring(sound, hz, sharp):
    """Resonance: lets one tone in the noise sing. This is how a mouth makes vowels."""
    r = math.exp(-math.pi * hz / sharp / RATE)
    a, b, y1, y2, out = 2 * r * math.cos(TAU * hz / RATE), -r * r, 0.0, 0.0, []
    gain = (1 - r) * 2
    for x in sound:
        y = gain * x + a * y1 + b * y2
        y1, y2 = y, y1
        out.append(y)
    return out


def shape(sound, volume):
    return [x * volume(i / RATE) for i, x in enumerate(sound)]


def fade(attack, decay):
    return lambda t: min(1.0, t / attack) * math.exp(-t / decay)


def tone(seconds, pitch, volume, harmonics=((1, 1.0),)):
    """A tone. "pitch" is a function of the time in hertz; harmonics are (times the pitch, loudness, decay in seconds)."""
    out, phase = [], 0.0
    for i in range(int(seconds * RATE)):
        t = i / RATE
        phase += TAU * pitch(t) / RATE
        value = 0.0
        for part in harmonics:
            value += part[1] * math.sin(phase * part[0]) * (math.exp(-t / part[2]) if len(part) > 2 else 1.0)
        out.append(value * volume(t))
    return out


def bell(base, parts, seconds, strike, rng):
    out = silence(seconds)
    for times, loud, decay in parts:
        beat = base * times * 1.0015  # two almost equal tones make a bell shimmer
        a, b = TAU * base * times / RATE, TAU * beat / RATE
        for i in range(len(out)):
            fall = math.exp(-i / RATE / decay)
            if fall < 0.0008:
                break
            out[i] += loud * fall * (math.sin(a * i) + 0.6 * math.sin(b * i))
    hit = low(shape(noise(0.05, rng), fade(0.001, 0.012)), 3500)
    add(out, hit, 0, strike)
    return shape(out, lambda t: min(1.0, t / 0.002) * min(1.0, (seconds - t) / 0.4))


def hall(sound, wet=0.25, tail=0.8, around=False):
    """Echoes of a yard or a big room."""
    size = len(sound) if around else len(sound) + int(tail * RATE)
    dry = list(sound) + [0.0] * (size - len(sound))
    total = [0.0] * size
    for delay, keep in ((0.0297, 0.80), (0.0371, 0.78), (0.0411, 0.76), (0.0437, 0.74)):
        line = [0.0] * int(delay * RATE)
        k, soft = 0, 0.0
        for turn in range(2 if around else 1):  # a loop is heard twice, so that its beginning has the echo of its end
            for i in range(size):
                back = line[k]
                soft += 0.45 * (back - soft)
                line[k] = dry[i] + soft * keep
                k = (k + 1) % len(line)
                if turn or not around:
                    total[i] += back * 0.25
    return [d * (1 - wet * 0.4) + w * wet for d, w in zip(dry, total)]


def loudest(sound, top=0.85):
    most = max(1e-9, max(abs(x) for x in sound))
    return [x * top / most for x in sound]


# --- things in the street

def step(rng, stone=False):
    """A bare foot of a child: heel, then the sole, with a little sand under it."""
    out = silence(0.22)
    add(out, tone(0.12, lambda t: 92 - 260 * t, fade(0.003, 0.028)), 0, 0.75 if not stone else 0.45)
    grit = high(low(noise(0.16, rng), 1500 if not stone else 3200), 260)
    add(out, shape(grit, fade(0.006, 0.030 if not stone else 0.016)), 0.004, 1.5)
    add(out, shape(high(low(noise(0.12, rng), 2600), 900), fade(0.012, 0.022)), 0.045 + rng.random() * 0.02, 0.55 if not stone else 0.3)
    return loudest(out, 0.7)


def coins(rng):
    out = silence(0.95)
    for i in range(6):
        base = rng.choice([3150, 3420, 3880, 4300]) * rng.uniform(0.97, 1.03)
        ping = tone(0.4, lambda t, b=base: b, fade(0.001, 0.075), ((1, 0.6), (1.53, 0.5, 0.05), (2.11, 0.3, 0.03)))
        add(out, ping, 0.02 + i * 0.085 + rng.random() * 0.04, 0.9 - i * 0.1)
    return loudest(out, 0.6)


def paper(rng):
    out = silence(0.6)
    for i in range(26):
        t = rng.random() ** 1.4 * 0.42
        crack = high(noise(0.03, rng), 1800)
        add(out, shape(crack, fade(0.001, rng.uniform(0.003, 0.010))), t, rng.uniform(0.2, 1.0))
    add(out, shape(high(low(noise(0.45, rng), 5000), 1500), lambda t: math.sin(math.pi * min(1, t / 0.45)) * 0.30))
    return loudest(out, 0.45)


def wood(rng):
    out = silence(0.35)
    for hz, loud, decay in ((310, 1.0, 0.030), (742, 0.6, 0.020), (1290, 0.35, 0.012)):
        add(out, tone(0.3, lambda t, h=hz: h, fade(0.001, decay)), 0, loud)
        add(out, tone(0.2, lambda t, h=hz * 1.06: h, fade(0.001, decay)), 0.13, loud * 0.4)
    add(out, shape(low(noise(0.05, rng), 2500), fade(0.001, 0.008)), 0, 0.7)
    return loudest(out, 0.7)


def thud(rng):
    out = silence(0.3)
    add(out, tone(0.25, lambda t: 170 - 330 * t, fade(0.002, 0.045)), 0, 1.0)
    add(out, shape(low(noise(0.1, rng), 1300), fade(0.001, 0.016)), 0, 0.8)
    return loudest(out, 0.7)


def clank(rng):
    parts = ((1, 1.0, 0.10), (1.68, 0.8, 0.07), (2.74, 0.7, 0.06), (4.10, 0.5, 0.04), (5.63, 0.3, 0.03))
    return loudest(bell(520, parts, 0.55, 0.8, rng), 0.6)


def splash(rng):
    out = silence(1.0)
    add(out, shape(low(noise(0.9, rng), lambda t: 3800 * math.exp(-t * 4) + 500), lambda t: min(1, t / 0.012) * math.exp(-t / 0.17)), 0, 1.4)
    for i in range(16):  # drops
        base = rng.uniform(500, 1500)
        add(out, tone(0.07, lambda t, b=base: b * (1 + 7 * t), fade(0.004, 0.016)), 0.10 + rng.random() * 0.65, rng.uniform(0.1, 0.35))
    return loudest(out, 0.7)


def top_spin(rng):
    """The hum of a wooden top: air around the nail, wobbling faster as it slows down."""
    seconds = 4.6
    hum = tone(seconds, lambda t: 205 - 14 * t, lambda t: min(1, t / 0.08) * (1 - t / seconds) * (1 + 0.35 * math.sin(TAU * (6 + t) * t)), ((1, 0.6), (2, 0.35), (3, 0.16), (5, 0.06)))
    air = shape(ring(noise(seconds, rng), 900, 3), lambda t: min(1, t / 0.05) * (1 - t / seconds) * 1.1)
    return loudest([a + b for a, b in zip(hum, air)], 0.55)


# --- the motorbike

def engine(rng):
    """One second of a big single cylinder at idle: "dug, dug, dug". The game plays it faster when Appa rides."""
    beats, out = 14, silence(1.0)
    for i in range(beats):
        push = 1.0 if i % 2 == 0 else 0.72
        puff = tone(0.13, lambda t: 74 + 60 * math.exp(-t * 60), fade(0.002, 0.030), ((1, 1.0), (2, 0.5), (3, 0.25)))
        add(out, puff, i / beats, push, around=True)
        add(out, shape(low(noise(0.08, rng), 900), fade(0.002, 0.020)), i / beats + 0.004, push * 0.9, around=True)
        add(out, shape(high(noise(0.02, rng), 2400), fade(0.001, 0.004)), i / beats + 0.030, 0.10, around=True)  # valves
    return loudest(out, 0.8)


def horn(rng):
    out = silence(0.75)
    beep = [math.tanh(2.4 * x) for x in tone(0.24, lambda t: 415, lambda t: min(1, t / 0.008) * min(1, (0.24 - t) / 0.02), ((1, 0.7), (1.26, 0.6), (2, 0.4), (3, 0.3)))]
    add(out, beep, 0)
    add(out, beep, 0.34)
    return loudest(high(low(out, 3400), 300), 0.5)


# --- birds and insects

def crow(rng, base):
    """Kaa: a rough voice, that is loud in the middle and falls at the end."""
    out = silence(0.1)
    for call in range(rng.choice([2, 3])):
        seconds = rng.uniform(0.26, 0.36)
        b = base * rng.uniform(0.96, 1.04)
        voice = tone(seconds, lambda t: b * (1.06 - 0.16 * (t / seconds) ** 2) * (1 + 0.03 * math.sin(TAU * 73 * t)), lambda t: 1 + 0.7 * math.sin(TAU * 73 * t), tuple((k, 1.0 / k ** 0.6) for k in range(1, 11)))
        rough = [v + 1.5 * n for v, n in zip(voice, noise(seconds, rng))]
        call_sound = [x + y * 0.9 + z * 0.4 for x, y, z in zip(ring(rough, 1250, 4), ring(rough, 1750, 5), ring(rough, 2900, 5))]
        out += shape(call_sound, lambda t: min(1, t / 0.03) * min(1, (seconds - t) / 0.09)) + silence(rng.uniform(0.10, 0.2))
    return loudest(hall(out, 0.35, 0.5), 0.55)


def koel(rng):
    """The koel, the bird of South Indian evenings: ku-OOO, ku-OOO, each call higher than the one before."""
    out = silence(0.05)
    for i in range(5):
        base = 620 * 1.075 ** i
        seconds = 0.52
        call = tone(seconds, lambda t: base * (1 + 0.42 * (1 / (1 + math.exp(-(t - 0.20) * 34)))), lambda t: min(1, t / 0.03) * min(1, (seconds - t) / 0.12) * (0.45 + 0.55 * min(1, t / 0.24)), ((1, 1.0), (2, 0.20), (3, 0.06)))
        out += [x * (0.6 + 0.1 * i) for x in call] + silence(0.32 - 0.03 * i)
    return loudest(hall(out, 0.35, 0.7), 0.45)


def sparrows(rng):
    out = silence(1.6)
    for i in range(9):
        base = rng.uniform(3300, 4700)
        seconds = rng.uniform(0.035, 0.09)
        bend = rng.choice([-1, 1]) * rng.uniform(4, 9)
        chirp = tone(seconds, lambda t: base * (1 + bend * t * (1 - t / seconds)), lambda t: math.sin(math.pi * t / seconds), ((1, 1.0), (2, 0.15)))
        add(out, chirp, rng.random() * 1.45, rng.uniform(0.3, 1.0))
    return loudest(out, 0.35)


def crickets(rng):
    """A night field, eight seconds that repeat: several insects, each with its own tone and rhythm."""
    seconds = 8.0
    out = silence(seconds)
    for hz, every, pulses, loud in ((4350, 0.5, 3, 1.0), (4720, 0.8, 4, 0.6), (3980, 1.0, 2, 0.5), (5300, 0.32, 1, 0.25)):
        for i in range(int(seconds / every)):
            start = i * every + rng.uniform(0, 0.02)
            for p in range(pulses):
                chirp = tone(0.022, lambda t, h=hz: h, lambda t: math.sin(math.pi * t / 0.022))
                add(out, chirp, start + p * 0.036, loud * rng.uniform(0.7, 1.0), around=True)
    steady = tone(seconds, lambda t: 6100, lambda t: 0.05 * (1 + math.sin(TAU * 32 * t)) * (0.7 + 0.3 * math.sin(TAU * t / 4)))
    return loudest([a + b for a, b in zip(out, steady)], 0.30)


def wind(rng):
    """Air in the neem trees, ten seconds that repeat."""
    seconds = 10.0
    raw = noise(seconds, rng)
    soft = low(low(raw + raw, 900), 1400)[len(raw):]
    leaves = high(low(raw + raw, 5200), 2200)[len(raw):]
    gust = [0.55 + 0.30 * math.sin(TAU * i / RATE / 10) + 0.15 * math.sin(TAU * i / RATE / 5 + 1.3) for i in range(len(raw))]
    return loudest([(a + 0.16 * b * g) * g for a, b, g in zip(soft, leaves, gust)], 0.30)


# --- bells and fire

def temple_bell(rng):
    parts = ((1, 1.0, 2.6), (2.02, 0.7, 1.6), (2.74, 0.55, 1.2), (3.76, 0.40, 0.8), (5.18, 0.30, 0.5), (6.80, 0.16, 0.3))
    return loudest(hall(bell(523, parts, 4.5, 0.8, rng), 0.3, 0.8), 0.6)


def church_bell(rng):
    # the five tones of a European bell: hum, prime, minor third, fifth and octave
    parts = ((0.5, 0.75, 4.2), (1, 0.7, 3.2), (1.19, 0.6, 2.4), (1.5, 0.35, 1.8), (2, 0.8, 2.0), (2.66, 0.3, 0.9), (4.1, 0.16, 0.5))
    return loudest(hall(bell(392, parts, 6.5, 1.0, rng), 0.35, 1.0), 0.7)


def burst(rng):
    """A rocket high above the roofs: a soft boom, and then the crackle of the stars."""
    out = silence(2.4)
    add(out, tone(0.7, lambda t: 72 - 40 * t, fade(0.004, 0.13), ((1, 1.0), (1.5, 0.4))), 0, 1.2)
    add(out, shape(low(noise(0.9, rng), lambda t: 1500 * math.exp(-t * 7) + 170), fade(0.003, 0.16)), 0, 2.4)
    for i in range(70):
        t = 0.25 + rng.random() ** 1.5 * 1.8
        add(out, shape(high(noise(0.02, rng), 1500), fade(0.0006, 0.004)), t, rng.uniform(0.05, 0.28) * (1 - t / 2.6))
    return loudest(hall(out, 0.4, 0.9), 0.75)


def fountain(rng):
    """The hiss of a flower pot, with its crackle."""
    seconds = 4.0
    hiss = shape(high(low(noise(seconds, rng), 7000), 1900), lambda t: min(1, t / 0.5) * min(1, (seconds - t) / 1.4) * 0.5)
    for i in range(160):
        t = rng.random() * 3.3
        add(hiss, shape(high(noise(0.012, rng), 2500), fade(0.0005, 0.0025)), t, rng.uniform(0.2, 0.9))
    return loudest(hiss, 0.4)


# --- music: our own tune in raga Mohanam (sa ri ga pa dha), with a tanpura, a veena and a flute

SA = 138.6
MOHANAM = (1.0, 9 / 8, 5 / 4, 3 / 2, 5 / 3)


def note(number):
    octave, place = divmod(number, 5)
    return SA * 2 ** octave * MOHANAM[place]


def pluck(hz, seconds, bright, bend=0.0):
    """A string. "bend" slides in from another note, as a veena player pulls the string."""
    parts = tuple((k, bright ** (k - 1) / k ** 0.35, 1.9 / k ** 0.8) for k in range(1, 9))
    return tone(seconds, lambda t: hz * (1 + bend * math.exp(-t * 14)) * (1 + (0.004 * math.sin(TAU * 5.2 * t) if t > 0.35 else 0)), lambda t: min(1, t / 0.004) * min(1, (seconds - t) / 0.12), parts)


def flute(hz, seconds, before, rng):
    air = ring(noise(seconds, rng), hz * 2, 9)
    line = tone(seconds, lambda t: hz * (1 + (before / hz - 1) * math.exp(-t * 16)) * (1 + 0.007 * min(1, t / 0.6) * math.sin(TAU * 4.9 * t)), lambda t: min(1, t / 0.09) * min(1, (seconds - t) / 0.16), ((1, 1.0), (2, 0.28), (3, 0.10)))
    return [a + b * 0.25 * min(1, i / RATE / 0.08) * min(1, (seconds - i / RATE) / 0.16) for i, (a, b) in enumerate(zip(line, air))]


def drone(out, seconds, loud):
    at, k = 0.0, 0
    while at < seconds - 0.01:
        hz = (SA * 0.75, SA, SA, SA * 0.5)[k % 4]
        parts = tuple((n, (0.75 + 0.5 * (n % 3 == 0)) / n ** 0.55, 3.4 / n ** 0.35) for n in range(1, 13))
        add(out, tone(3.6, lambda t, h=hz: h, lambda t: min(1, t / 0.02) * min(1, (3.6 - t) / 0.5), parts), at, loud, around=True)
        at += 1.0
        k += 1


def evening_music(rng):
    """64 seconds: the veena asks, the flute answers."""
    beat, seconds = 0.5, 64.0
    out = silence(seconds)
    drone(out, seconds, 0.055)
    # (note, beats); notes count along the raga, 5 is the upper sa. None is a rest.
    veena = [(5, 2), (4, 1), (3, 1), (2, 2), (3, 1), (4, 1), (5, 3), (None, 1), (7, 1), (6, 1), (5, 2), (4, 1), (3, 1), (2, 4), (None, 8),
             (2, 1), (3, 1), (4, 1), (5, 1), (6, 2), (5, 2), (4, 1), (5, 1), (3, 2), (2, 1), (1, 1), (0, 4), (None, 14),
             (5, 1), (6, 1), (7, 2), (6, 1), (5, 1), (4, 2), (3, 1), (4, 1), (5, 1), (3, 1), (2, 3), (None, 9),
             (0, 1), (2, 1), (3, 1), (5, 1), (4, 2), (3, 1), (2, 1), (1, 1), (2, 1), (0, 5)]
    at = 0.0
    before = None
    for number, beats in veena:
        if number is not None:
            bend = 0.0 if before is None or before == number else (note(before) / note(number) - 1) * 0.35
            add(out, pluck(note(number), 2.6, 0.62, bend), at, 0.30, around=True)
        before = number
        at += beats * beat
    for start, line in ((12.0, [(7, 2), (8, 1), (7, 1), (6, 2), (5, 2)]), (26.5, [(5, 1), (6, 1), (7, 1), (8, 1), (10, 3), (9, 1), (8, 1), (7, 3)]), (43.5, [(7, 1), (6, 1), (5, 1), (6, 1), (5, 4)]), (56.0, [(5, 2), (4, 1), (5, 1), (7, 4), (5, 5)])):
        last = note(line[0][0])
        for number, beats in line:
            long = beats * beat
            add(out, flute(note(number), long + 0.08, last, rng), start, 0.15, around=True)
            last = note(number)
            start += long
    return loudest(hall(out, 0.42, around=True), 0.6)


def night_music(rng):
    """48 seconds, slower and lower: a flute alone over the drone, for the terrace."""
    seconds = 48.0
    out = silence(seconds)
    drone(out, seconds, 0.045)
    line = [(5, 2.0), (7, 1.0), (6, 1.0), (5, 3.0), (None, 2.0), (3, 1.0), (4, 1.0), (5, 1.5), (4, 0.5), (3, 1.0), (2, 4.0), (None, 3.0),
            (2, 1.0), (3, 1.0), (5, 2.0), (6, 1.0), (7, 3.0), (8, 0.5), (7, 0.5), (6, 1.0), (5, 3.5), (None, 2.5), (4, 1.0), (3, 1.0), (2, 1.0), (1, 1.0), (0, 5.0)]
    at, last = 1.0, note(5)
    for number, long in line:
        if number is not None:
            add(out, flute(note(number), long + 0.1, last, rng), at, 0.20, around=True)
            last = note(number)
        at += long
    for i, number in enumerate((0, 3, 5, 2, 0, 4, 5, 3)):
        add(out, pluck(note(number), 3.5, 0.5), i * 6.0 + 0.2, 0.16, around=True)
    return loudest(hall(out, 0.5, around=True), 0.55)


def chew(rng):
    """Something soft and sticky between the teeth."""
    out = silence(0.34)
    for at in (0.0, 0.16):
        add(out, shape(ring(low(noise(0.12, rng), 1100), 420 + 80 * rng.random(), 3), fade(0.018, 0.035)), at, 1.6)
        add(out, shape(high(low(noise(0.05, rng), 3000), 900), fade(0.004, 0.010)), at + 0.07, 0.25)
    return loudest(out, 0.6)


def crunch(rng):
    """Murukku: so loud that people turn around."""
    out = silence(0.42)
    for i in range(26):
        t = rng.random() ** 1.6 * 0.30
        add(out, shape(ring(noise(0.02, rng), rng.uniform(1300, 4200), 5), fade(0.0004, 0.0035)), t, rng.uniform(0.5, 1.6))
    add(out, shape(low(noise(0.2, rng), 700), fade(0.003, 0.05)), 0, 0.7)
    return loudest(out, 0.8)


def comet(rng):
    """Something very large comes down through the air: a growing roar with a singing edge."""
    seconds = 6.0
    grows = lambda t: (t / seconds) ** 2.2 * min(1.0, (seconds - t) / 0.12)
    out = shape(low(noise(seconds, rng), lambda t: 160 + 900 * (t / seconds) ** 2), grows)
    add(out, shape(ring(noise(seconds, rng), 640, 26), grows), 0, 0.8)
    add(out, tone(seconds, lambda t: 210 - 80 * t / seconds, grows, ((1, 0.18), (2.01, 0.10), (3.02, 0.05))))
    return loudest(out, 0.8)


def boom(rng):
    """It hits the field: a deep blow, earth that rains down, and a long echo."""
    out = silence(3.4)
    add(out, tone(1.6, lambda t: 58 - 18 * t, fade(0.004, 0.45), ((1, 1.0), (1.5, 0.5))), 0, 1.6)
    add(out, shape(low(noise(2.4, rng), lambda t: 900 * math.exp(-t * 2.4) + 90), fade(0.004, 0.55)), 0, 3.0)
    for i in range(90):
        add(out, shape(low(noise(0.05, rng), 1800), fade(0.001, 0.010)), 0.5 + rng.random() ** 1.4 * 2.2, rng.uniform(0.05, 0.30))
    return loudest(hall(out, 0.5, 1.4), 0.9)


def moo(rng):
    """Lakshmi has an opinion."""
    pitch = lambda t: 118 + 46 * math.sin(min(1.0, t / 1.5) * math.pi) + 2 * math.sin(t * 34)
    raw = tone(1.7, pitch, lambda t: min(1.0, t / 0.16) * min(1.0, (1.7 - t) / 0.35), [(k, 0.8 / k ** 0.8) for k in range(1, 16)])
    out = [a + 0.8 * b + 0.3 * c for a, b, c in zip(ring(raw, 330, 5), ring(raw, 720, 6), ring(raw, 2100, 7))]
    return loudest(hall(out, 0.2, 0.5), 0.7)


def creak(rng):
    """An old door that nobody has opened for forty years."""
    out, phase = [], 0.0
    for i in range(int(1.5 * RATE)):
        t = i / RATE
        phase += (38 + 34 * math.sin(t * 2.1) + 9 * math.sin(t * 13)) / RATE
        out.append(1.0 if phase % 1.0 < 0.04 else 0.0)
    out = [a + 0.7 * b for a, b in zip(ring(out, 780, 14), ring(out, 1730, 18))]
    out = shape(out, lambda t: min(1.0, t / 0.1) * min(1.0, (1.5 - t) / 0.3) * (0.55 + 0.45 * math.sin(t * 9)))
    return loudest(hall(out, 0.4, 0.8), 0.6)


def shimmer(rng):
    """The past wakes up: small glass bells, one over the other."""
    out = silence(2.6)
    for i, step_up in enumerate((0, 4, 7, 11, 14, 19, 23)):
        hz = 660 * 2 ** (step_up / 12)
        add(out, tone(1.8, lambda t, hz=hz: hz, fade(0.02, 0.55), ((1, 0.5), (2.76, 0.12, 0.2))), i * 0.09, 0.5)
    return loudest(hall(out, 0.5, 1.0), 0.45)


SOUNDS = {
    "chew_1": chew, "chew_2": chew, "crunch_1": crunch, "crunch_2": crunch, "comet": comet, "boom": boom, "moo": moo, "creak": creak, "shimmer": shimmer,
    **{f"step_{i}": lambda r: step(r) for i in range(1, 5)},
    **{f"step_stone_{i}": lambda r: step(r, True) for i in range(1, 5)},
    "crow_1": lambda r: crow(r, 520), "crow_2": lambda r: crow(r, 575), "crow_3": lambda r: crow(r, 485),
    "koel": koel, "sparrows_1": sparrows, "sparrows_2": sparrows, "crickets": crickets, "wind": wind,
    "coins": coins, "paper": paper, "wood": wood, "thud": thud, "clank": clank, "splash": splash, "top_spin": top_spin,
    "engine": engine, "horn": horn, "temple_bell": temple_bell, "church_bell": church_bell, "burst": burst, "fountain": fountain,
    "music_evening": evening_music, "music_night": night_music,
}


def make(name):
    samples = SOUNDS[name](random.Random(name))
    data = array.array("h", (int(max(-1.0, min(1.0, x)) * 32767) for x in samples))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(data.tobytes())
    return f"{name}: {len(samples) / RATE:.1f} s, loudest {max(abs(x) for x in samples):.2f}"


if __name__ == "__main__":
    names = sys.argv[1:] or list(SOUNDS)
    unknown = [name for name in names if name not in SOUNDS]
    if unknown:
        sys.exit(f"Unknown: {', '.join(unknown)}. There are: {', '.join(SOUNDS)}")
    OUT.mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor() as pool:
        for line in pool.map(make, names):
            print(line)
