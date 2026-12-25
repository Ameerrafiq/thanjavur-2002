# Risks and open issues

## Risks
| ID | What could go wrong | Likelihood | Impact | What we do about it |
|---|---|---|---|---|
| K1 | The game uses too much memory | Low | High | `run.py` stops it; the size is measured on every run |
| K2 | The disk fills up with asset packs | Medium | High | Packs stay outside the project; ask before a large download |
| K3 | SDFGI is too slow on ordinary Windows computers | Medium | Medium | Add a quality setting, and test on one before a release |
| K4 | The light flickers or lags when the sun moves (milestone 2) | Medium | Medium | Test SDFGI with a fast-moving sun first |
| K5 | Phase 1 grows into the whole town | High | High | One milestone at a time |

## Open issues
| ID | Question or problem | Needed before | Next step |
|---|---|---|---|
| O1 | Do speed, jump and camera feel right? No test can tell | milestone 2 | Play it, then change the numbers at the top of `player.gd` and `camera_rig.gd` |
| O2 | Does the lane look like the Thanjavur you remember? | real models | Compare with your own memories and photos |
| O3 | Never run on Windows | first Windows build | Find a computer to test on |
| O4 | Thin shadows under the roof edges have a slightly toothed edge, and a few sunlit walls a light grain | the final look | Tune the sun's shadow settings in milestone 2, when the sun starts to move |
