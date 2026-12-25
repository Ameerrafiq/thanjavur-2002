# Risks and open issues

## Risks
| ID | What could go wrong | Likelihood | Impact | What we do about it |
|---|---|---|---|---|
| K1 | The game uses too much memory | Low | High | `run.py` stops it; the size is measured on every run |
| K2 | The disk fills up with asset packs | Medium | High | Packs stay outside the project; ask before a large download |
| K3 | SDFGI is too slow on ordinary Windows computers | Medium | Medium | Add a quality setting, and test on one before a release |
| K4 | The bounce light lags behind when time is speeded up | Medium | Low | Seen only in pictures so far; look at it while playing with T |
| K6 | More things push the game under 60 frames per second: the slowest 1% takes up to 16.7 of the 16.7 ms in the temple street at night, so the people that are still missing there will need room | Medium | Medium | Measure each addition with `run.py shot` |
| K5 | Phase 1 grows into the whole town | High | High | One milestone at a time |

## Open issues
| ID | Question or problem | Needed before | Next step |
|---|---|---|---|
| O1 | Do speed, jump and camera feel right? No test can tell | approval | Play it, then change the numbers at the top of `player.gd` and `camera_rig.gd` |
| O2 | Does the lane look like the Thanjavur you remember? | real models | Compare with your own memories and photos |
| O3 | Never run on Windows | first Windows build | Find a computer to test on |
| O5 | Is the detailed lane right, and what is missing from it? | approval | I walk through it and say what to change |
| O6 | People look like dolls next to Kena: fingers do not move, clothes do not swing, faces have few expressions | phase 2 | Improve `tools/make_people.py`, or have the boy and Amma made by a character artist |
| O9 | The sounds were measured, but nobody has heard them | approval | Listen, and change the loudness at the top of `soundscape.gd` |
| O10 | The three new streets have no people yet | the story | R29, after the story is decided |
| O4 | Thin shadows under the roof edges have a slightly toothed edge, and a few sunlit walls a light grain | the final look | Tune the sun's shadow settings |
| O7 | Far trees and palms look simple from close by | the final look | Hear what you think, then tune `daylight.gd` and `horizon.gd` |
| O8 | Is this look close enough to Kena? Its team made every model by hand; ours are made by scripts | phase 2 | Play it, and name the three things that still look most like blocks |
