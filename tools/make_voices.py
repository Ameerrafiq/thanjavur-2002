#!/usr/bin/env python3
"""Speak every line of assets/voices/lines.json in Tamil and English, and let Audio2Face make the face for it.

Usage: <voices>/env/bin/python3 tools/make_voices.py <voices> [--all]     (then run tools/pack_voices.gd, see README)

<voices> is a folder outside the project with the models: piper/ (voices), a2f/ (NVIDIA Audio2Face-3D-v2.3-Mark) and
env/ (Python with piper-tts, onnxruntime and numpy). Only new lines are made; --all makes all of them again.
The game needs none of this: it only gets the finished lines.
"""
import hashlib
import json
import sys
import warnings
import wave
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
import onnxruntime

warnings.simplefilter("ignore")
from piper import PiperVoice, SynthesisConfig  # noqa: E402

LINES = Path(__file__).resolve().parent.parent / "assets/voices/lines.json"
MODELS = {"ta": "ta_IN-google-medium", "en": "en_GB-vctk-medium"}
FPS = 30

# Who speaks with which voice: Tamil speaker, English speaker, how much higher than the recording, how slowly.
# The English speakers p248, p251 and p376 are from India and have a light accent. Nobody here imitates a known person.
W, M, D = "p248", "p251", "p376"
CAST = {
    "me": (22, M, 1.05, 0.98), "karthi": (24, M, 1.13, 0.94), "ismail": (0, W, 1.24, 1.0), "babu": (0, W, 1.30, 1.05),
    "priya": (20, W, 1.10, 1.0), "jenifer": (21, W, 1.14, 1.0), "meena": (19, W, 1.17, 0.95), "nithya": (9, W, 1.04, 1.0),
    "amma": (1, W, 1.0, 1.0), "selvi": (5, W, 1.03, 0.95), "latha": (13, W, 0.98, 1.0), "mary": (7, W, 0.96, 1.05),
    "valli": (17, W, 0.95, 1.0), "rani": (2, W, 1.02, 0.95), "dhivya": (8, W, 1.06, 1.0),
    "kamala": (3, W, 0.90, 1.15), "poo": (14, W, 0.92, 1.1),
    "appa": (37, D, 1.0, 1.0), "annachi": (28, D, 0.96, 1.0), "thatha": (39, D, 0.92, 1.18), "ravi": (27, M, 1.0, 0.95),
    "mani": (30, M, 1.04, 1.0), "ibrahim": (34, D, 1.04, 1.05), "yusuf": (32, M, 1.06, 1.0), "master": (35, M, 0.94, 1.1),
    "gurukkal": (36, D, 0.98, 1.15), "kuppan": (38, M, 0.90, 1.12), "tea": (33, D, 1.08, 0.95), "metre": (25, M, 0.98, 1.0),
    "tailor": (31, D, 1.02, 1.05), "radio": (26, M, 0.92, 1.05), "sethu": (24, D, 1.05, 0.95), "bala": (29, M, 1.02, 0.92),
    "raja": (23, M, 1.05, 1.0), "velu": (39, D, 0.98, 1.1),
    "sundar": (29, D, 0.96, 0.98), "gowri": (6, W, 0.94, 1.08), "somu": (27, M, 0.96, 1.05), "fathima": (4, W, 1.0, 0.96), "anbu": (25, M, 1.12, 0.92),
    "raghavan": (28, D, 0.90, 1.16), "paatti": (12, W, 0.84, 1.18), "littlepaatti": (12, W, 1.18, 1.0), "father": (24, D, 0.92, 1.08),
    "govindan": (30, M, 1.12, 0.94), "stranger": (29, D, 0.86, 1.15),
    "durai": (37, D, 0.92, 1.12), "murugesan": (30, M, 0.96, 1.0), "kathiravan": (31, D, 0.94, 0.98),
}
# The face shapes of Audio2Face that make up each movement of our people, in the order of FACE in person_model.gd.
MOVES = [
    ("blink", {}), ("jaw", {"jawOpen": 1.5, "mouthClose": -1.2}), ("pucker", {"mouthPucker": 1.0}), ("funnel", {"mouthFunnel": 1.3}),
    ("wide", {"mouthStretchLeft": 0.6, "mouthStretchRight": 0.6, "mouthDimpleLeft": 0.3, "mouthDimpleRight": 0.3}),
    ("smile", {"mouthSmileLeft": 0.6, "mouthSmileRight": 0.6}), ("frown", {"mouthFrownLeft": 0.4, "mouthFrownRight": 0.4}),
    ("press", {"mouthPressLeft": 0.5, "mouthPressRight": 0.5, "mouthRollLower": 0.5, "mouthRollUpper": 0.5, "mouthClose": 0.8}),
    ("upper", {"mouthUpperUpLeft": 0.6, "mouthUpperUpRight": 0.6}), ("lower", {"mouthLowerDownLeft": 0.6, "mouthLowerDownRight": 0.6}),
    ("brow_up", {"browInnerUp": 1.0, "browOuterUpLeft": 0.4, "browOuterUpRight": 0.4}), ("brow_down", {"browDownLeft": 0.5, "browDownRight": 0.5}),
    ("squint", {"cheekSquintLeft": 0.4, "cheekSquintRight": 0.4, "eyeSquintLeft": 0.3, "eyeSquintRight": 0.3}),
]


def wanted():
    """Every line once: name of its file, language, who, and the words."""
    found = {}
    for key, rows in json.loads(LINES.read_text()).items():
        for who, english, tamil in rows:
            who = who or key.split("/")[0]
            name = f"{who}_{hashlib.md5(tamil.encode()).hexdigest()[:8]}"
            found[name, "ta"] = (who, tamil)
            found[name, "en"] = (who, english)
    return found


def speak(voice, speakers, language, who, words):
    tamil, english, higher, slower = CAST[who]
    speaker = tamil if language == "ta" else speakers[english]
    pieces = voice.synthesize(words, SynthesisConfig(speaker_id=speaker, length_scale=higher * slower * (1.0 if language == "ta" else 1.04)))
    sound = np.concatenate([p.audio_float_array for p in pieces])
    # playing it faster makes the voice higher and the throat smaller, which turns a woman into a child
    at = np.arange(0, len(sound) - 1, higher)
    sound = np.interp(at, np.arange(len(sound)), sound)
    loud = np.sqrt(np.mean(sound[np.abs(sound) > 0.02] ** 2))
    sound = np.tanh(sound * 0.13 / loud * 1.05)
    edge = np.linspace(0, 1, 220)
    sound[:220] *= edge
    sound[-220:] *= edge[::-1]
    return sound


class Face:
    def __init__(self, folder):
        shapes, data = np.load(folder / "bs_skin.npz"), np.load(folder / "model_data.npz")
        front = shapes["frontalMask"]
        self.names = [n.decode() for n in shapes["poseNames"]][1:]
        self.names = [n for n in self.names if not n.startswith("eyeLook") and n != "tongueOut"]
        basis = np.stack([shapes[n][front].ravel() for n in self.names], 1)
        self.square = basis.T @ basis
        self.square += np.eye(len(self.names)) * np.trace(self.square) / len(self.names) * 0.02
        matrix = data["shapes_matrix_skin"][:, front].reshape(272, -1).T
        self.project = (basis.T @ matrix).astype(np.float64)
        self.step = 1.0 / np.linalg.eigvalsh(self.square)[-1]
        moods = np.load(folder / "implicit_emo_db.npz")
        shot = [n.decode() for n in moods["emo_spec_names"]].index("g2a_neutral")
        self.mood = np.zeros((1, 1, 26), np.float32)
        self.mood[0, 0, :16] = moods["emo_db"][moods["emo_spec_start"][shot] + 33]
        settings = onnxruntime.SessionOptions()
        settings.intra_op_num_threads = 6
        self.network = onnxruntime.InferenceSession(str(folder / "network.onnx"), settings, providers=["CPUExecutionProvider"])

    def move(self, sound, rate):
        """12 + 1 movements for every 1/30 second, as bytes."""
        at = np.arange(0, len(sound) - 1, rate / 16000)
        sound = np.interp(at, np.arange(len(sound)), sound).astype(np.float32) * 1.3
        frames = int(np.ceil(len(sound) / 16000 * FPS)) + 3
        padded = np.concatenate([np.zeros(4160, np.float32), sound, np.zeros(4160 + 4 * 16000 // FPS, np.float32)])
        windows = np.stack([padded[k * 16000 // FPS:][:8320] for k in range(frames)])[:, None]
        out = np.concatenate([self.network.run(None, {"input": w, "emotion": np.repeat(self.mood, len(w), 0)})[0][:, 0, :272]
                              for w in np.array_split(windows, max(1, frames // 32))])
        aim = out @ self.project.T
        amounts = np.zeros_like(aim)
        previous, speed = amounts.copy(), 1.0
        for _ in range(250):  # the nearest mix of face shapes, each between 0 and 1
            faster = (1 + np.sqrt(1 + 4 * speed ** 2)) / 2
            ahead = amounts + (speed - 1) / faster * (amounts - previous)
            previous, speed = amounts, faster
            amounts = np.clip(ahead - self.step * (ahead @ self.square - aim), 0, 1)
        amounts[1:-1] = 0.25 * amounts[:-2] + 0.5 * amounts[1:-1] + 0.25 * amounts[2:]
        moves = np.stack([sum((amounts[:, self.names.index(n)] * w for n, w in mixed.items()), np.zeros(frames)) for _, mixed in MOVES], 1)
        moves[-3:] *= np.array([0.6, 0.3, 0.0])[:, None]
        return (np.clip(moves, 0, 1.2) / 1.2 * 255).round().astype(np.uint8)


def main(folder, everything):
    work = folder / "made"
    jobs = [(name, language, who, words) for (name, language), (who, words) in wanted().items()
            if everything or not (work / language / f"{name}.face").exists()]
    for language in MODELS:
        (work / language).mkdir(parents=True, exist_ok=True)
    face = Face(folder / "a2f")
    voices = {l: PiperVoice.load(folder / f"piper/{m}.onnx") for l, m in MODELS.items()}
    speakers = json.loads((folder / f"piper/{MODELS['en']}.onnx.json").read_text())["speaker_id_map"]
    seconds = 0.0
    with ThreadPoolExecutor(1) as other:  # the next line is spoken while the face of this one is made
        made = other.map(lambda j: speak(voices[j[1]], speakers, *j[1:]), jobs)
        for (name, language, who, _), sound in zip(jobs, made):
            with wave.open(str(work / language / f"{name}.wav"), "wb") as out:
                out.setnchannels(1), out.setsampwidth(2), out.setframerate(22050)
                out.writeframes((sound * 32000).astype("<i2").tobytes())
            (work / language / f"{name}.face").write_bytes(face.move(sound, 22050).tobytes())
            seconds += len(sound) / 22050
    print(f"{len(jobs)} lines, {seconds:.0f} seconds of speech, in {work}")


if __name__ == "__main__":
    if len(sys.argv) < 2 or not (Path(sys.argv[1]) / "a2f").is_dir():
        sys.exit(__doc__)
    main(Path(sys.argv[1]), "--all" in sys.argv)
