# Test cases

Run with: `python3 -m unittest discover tests && python3 run.py test`. For T15 to T17: `python3 run.py shot`.

T1 to T13, T20, T21 and T23 press the game's input actions, without a window. Last run: 2026-12-25, on the Mac mini (M6).

| ID | Requirement | Steps | Expected | Result |
|---|---|---|---|---|
| T1 | R1 | Walk, jog, sprint | 1.6, 3.2 and 5.4 metres per second | Pass |
| T2 | R1 | Release all keys | He stands still | Pass |
| T3 | R1 | Turn the camera, press forward | He goes where the camera looks | Pass |
| T4 | R2 | Jump, and press jump again in the air | One jump, about 0.75 m | Pass |
| T5 | R2 | Jump at a thinnai, under a tiled and under a cement porch | He stands on it | Pass |
| T6 | R4 | Follow the lane from start to end | 71 m without getting stuck | Pass |
| T7 | R4 | Sprint and jump in 8 directions, from 10 places | He is still in the lane | Pass |
| T8 | R3 | Turn the camera round at 30 places, also close to walls | Never inside a wall | Pass |
| T9 | R3 | Same as T8 | No wall between camera and boy | Pass |
| T10 | R3 | Move the mouse very far up and down | The camera stops at its limits | Pass |
| T11 | R5 | Compare all houses, measure the bend | Different sizes and colours, no two neighbours alike, more than 10 degrees | Pass |
| T12 | R6 | Read the light settings | Bounce light, glow, haze and a warm sun are on | Pass |
| T13 | R1, R2 | Press the real keys | Each does what the README says | Pass |
| T14 | R7 | `tests/test_run.py`: Mac full, game too big, game hangs | Not started, or stopped | Pass |
| T15 | R7 | Measure while the game draws the lane | Far below the limit | Pass: game 1.3 GB, whole Mac 13.7 GB at most |
| T16 | R8 | Sprint down the lane, drawing as many pixels as 1920 x 1080 | 60 frames per second or more | Pass: 96 on average, slowest 1% of frames 15.4 ms |
| T17 | R5, R6 | Look at the four pictures | Gopuram in sight, soft warm light, nothing sticking through walls | Pass, one small flaw: O4 |
| T18 | R3 | In a window: click, move the mouse, Esc | Mouse taken, camera turns, mouse free | Pass, tried once with simulated input |
| T20 | R16 | Walk and sprint, and follow both feet | Feet step on the ground, never through it | Pass |
| T21 | R15 | Walk into each of the 15 objects in the street | He is stopped | Pass |
| T22 | R15, R16 | Look at the lane, and at the steps of the boy frame by frame | Nothing broken, natural steps | Pass |
| T23 | R4, R15 | Walk up to the door of all 20 houses | Nothing stands in the way | Pass |
| T24 | R7 | Start with the 26B loaded, with a busy model, and without Ollama | The model leaves first, or the game's memory check decides | Pass: 26.1 GB became 9.8 GB. Busy and no Ollama: automated |
| T19 | R1, R3 | Play it by hand | Walking and camera feel good | Not run: this is for you |

T3 to T9 were also run on copies with a fault put in: no walls, no camera collision, double jump, camera ignored. The matching tests failed, as they should.
