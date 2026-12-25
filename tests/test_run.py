"""Tests of the memory guard in run.py. They start only small, harmless programs."""
import contextlib
import io
import sys
import time
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import run

SLEEP = [sys.executable, "-c", "import time; time.sleep(30)"]


def guarded(*args):
    """Run it quietly. Returns (exit code or message, text printed, seconds)."""
    start, out = time.monotonic(), io.StringIO()
    with contextlib.redirect_stdout(out):
        code = run.guarded(*args)
    return code, out.getvalue(), time.monotonic() - start


class GuardTest(unittest.TestCase):
    def test_counts_memory_like_activity_monitor(self):
        text = ("Mach Virtual Memory Statistics: (page size of 16384 bytes)\n"
                "Pages wired down:      20.\nPages purgeable:       10.\n"
                "Anonymous pages:      100.\nPages occupied by compressor:   5.\n")
        self.assertEqual(run.parse_vm_stat(text), 16384 * 115)

    def test_runs_while_4_gb_stay_available(self):
        with mock.patch.object(run, "mac_total", return_value=32 * run.GB):
            self.assertIsNone(run.too_much(27.9 * run.GB, 3 * run.GB))
            self.assertIn("3.9 GB", run.too_much(28.1 * run.GB, 3 * run.GB))

    def test_does_not_start_when_the_mac_is_full(self):
        with mock.patch.object(run, "mac_memory", return_value=29 * run.GB), \
                mock.patch.object(run, "mac_total", return_value=32 * run.GB), \
                mock.patch.object(run.subprocess, "Popen") as start:
            with self.assertRaises(SystemExit):
                run.guarded(SLEEP)
            start.assert_not_called()

    def test_stops_when_the_mac_fills_up(self):
        with mock.patch.object(run, "mac_memory", side_effect=[1, 1, run.mac_total() - 3 * run.GB]):
            code, text, seconds = guarded(SLEEP)
        self.assertEqual(code, 1)
        self.assertIn("STOPPED", text)
        self.assertLess(seconds, 10)

    def test_stops_a_game_that_is_too_big(self):
        with mock.patch.object(run, "GAME_LIMIT", 1):  # real measurement, tiny limit
            code, text, _ = guarded(SLEEP)
        self.assertEqual(code, 1)
        self.assertIn("the game uses", text)

    def test_stops_a_program_that_hangs(self):
        code, text, _ = guarded(SLEEP, 1)
        self.assertEqual(code, 1)
        self.assertIn("not finished", text)

    def test_unloads_the_models_first(self):
        replies = [{"models": [{"name": "big"}]}, {}, {"models": []}]
        with mock.patch.object(run, "ollama", side_effect=replies) as asked, contextlib.redirect_stdout(io.StringIO()):
            run.free_models()
        self.assertEqual(asked.call_args_list[1], mock.call("/api/generate", {"model": "big", "keep_alive": 0}))

    def test_a_busy_model_or_no_ollama_does_not_block_the_game(self):
        with mock.patch.object(run, "ollama", return_value={"models": [{"name": "busy"}]}), contextlib.redirect_stdout(io.StringIO()):
            run.free_models(seconds=0)
        with mock.patch.object(run, "ollama", side_effect=OSError):
            run.free_models()

    def test_passes_on_the_exit_code(self):
        self.assertEqual(guarded([sys.executable, "-c", "raise SystemExit(3)"])[0], 3)


if __name__ == "__main__":
    unittest.main()
