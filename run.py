#!/usr/bin/env python3
"""Run the game with a memory guard, so it can never crowd the Mac.

Usage: python3 run.py          play
       python3 run.py test     run the tests, without a window
       python3 run.py shot     walk the lane by itself, save pictures in build/, then close
"""
import json
import os
import re
import subprocess
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent
GODOT_PLACES = [Path(p) for p in (os.environ.get("GODOT"), "/Applications/Godot.app", Path.home() / "Downloads/Godot.app") if p]
GB = 1024 ** 3
OLLAMA = "http://127.0.0.1:11434"
KEEP_FREE = 4 * GB    # so much memory of the Mac always stays available for everything else
GAME_LIMIT = 6 * GB   # memory in use by the game alone
MODES = {
    "play": ["--fullscreen"],
    "test": ["--headless", "--fixed-fps", "60", "res://tests/run_tests.tscn"],
    "shot": ["--resolution", "1920x1080", "--disable-vsync", "res://tests/capture.tscn"],
}


def parse_vm_stat(text):
    """'Memory Used' as Activity Monitor counts it: apps + wired + compressed."""
    page = int(re.search(r"page size of (\d+)", text).group(1))
    pages = {k: int(v) for k, v in re.findall(r"^(.+?):\s+(\d+)\.$", text, re.M)}
    return page * (pages["Anonymous pages"] - pages["Pages purgeable"]
                   + pages["Pages wired down"] + pages["Pages occupied by compressor"])


def mac_memory():
    return parse_vm_stat(subprocess.check_output(["vm_stat"], text=True))


def mac_total():
    return int(subprocess.check_output(["sysctl", "-n", "hw.memsize"], text=True))


def game_memory(pid):
    out = subprocess.run(["footprint", "-p", str(pid)], capture_output=True, text=True).stdout
    found = re.search(r"Footprint: ([\d.]+) (KB|MB|GB)", out)
    return float(found.group(1)) * {"KB": 1024, "MB": 1024 ** 2, "GB": GB}[found.group(2)] if found else 0


def too_much(mac, game):
    free = mac_total() - mac
    if free < KEEP_FREE:
        return f"only {free / GB:.1f} GB of memory is available, and {KEEP_FREE / GB:.0f} GB must stay free"
    if game > GAME_LIMIT:
        return f"the game uses {game / GB:.1f} GB, the limit is {GAME_LIMIT / GB:.0f} GB"
    return None


def ollama(path, body=None):
    request = urllib.request.Request(OLLAMA + path, json.dumps(body).encode() if body else None)
    with urllib.request.urlopen(request, timeout=5) as reply:
        return json.load(reply)


def free_models(seconds=10):
    """Ask Ollama to unload its models, so the game has room. It finishes a running answer first. The game itself uses no model."""
    try:
        names = [m["name"] for m in ollama("/api/ps")["models"]]
        for name in names:
            print(f"Unloading {name} from memory. It loads again with your next question.", flush=True)
            ollama("/api/generate", {"model": name, "keep_alive": 0})
        end = time.monotonic() + seconds
        while names and ollama("/api/ps")["models"] and time.monotonic() < end:
            time.sleep(0.5)
    except (OSError, ValueError, KeyError):
        pass  # Ollama is not running, or does not answer: guarded() still checks the memory


def guarded(command, seconds=None):
    """Run one program, look at the memory every second, and stop only that program if it is too much.

    With seconds, it is also stopped when it takes longer, so a broken test cannot hang."""
    problem = too_much(mac_memory(), 0)
    if problem:
        sys.exit(f"Not started: {problem}. Close something first, such as a model in Ollama.")
    game = subprocess.Popen(command, cwd=ROOT)
    start = time.monotonic()
    top_mac = top_game = 0
    try:
        while game.poll() is None:
            mac, own = mac_memory(), game_memory(game.pid)
            top_mac, top_game = max(top_mac, mac), max(top_game, own)
            problem = too_much(mac, own)
            if problem:
                print(f"STOPPED THE GAME: {problem}.", flush=True)
                return 1
            if seconds and time.monotonic() - start > seconds:
                print(f"STOPPED THE GAME: not finished after {seconds} seconds.", flush=True)
                return 1
            try:
                game.wait(1)
            except subprocess.TimeoutExpired:
                pass
    except KeyboardInterrupt:
        pass
    finally:
        if game.poll() is None:
            game.terminate()
            try:
                game.wait(5)
            except subprocess.TimeoutExpired:
                game.kill()
                game.wait()
    print(f"Most memory seen: game {top_game / GB:.2f} GB, whole Mac {top_mac / GB:.1f} GB")
    return game.returncode


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "play"
    if mode not in MODES or len(sys.argv) > 2:
        sys.exit(__doc__)
    app = next((p for p in GODOT_PLACES if p.exists()), None)
    if not app:
        sys.exit("Godot.app not found in Applications or Downloads. Elsewhere? GODOT=/path/to/Godot.app python3 run.py")
    free_models()
    godot = str(app / "Contents/MacOS/Godot")
    if not (ROOT / ".godot").exists() or mode != "play":
        if guarded([godot, "--headless", "--path", str(ROOT), "--import"]) != 0:
            sys.exit("Importing the project failed.")
    if mode == "shot":
        os.makedirs(ROOT / "build", exist_ok=True)
    start = [godot, "--path", str(ROOT), *MODES[mode]]
    if mode == "test":  # eight parts, four at the same time: each needs more than 1 GB
        with ThreadPoolExecutor(4) as together:
            sys.exit(max(abs(code) for code in together.map(lambda part: guarded([*start, "--", part], 180), "72631045")))
    sys.exit(guarded(start, None if mode == "play" else 180))


if __name__ == "__main__":
    main()
