# Requirements

**Goal:** a cozy third-person 3D game about one evening in Thanjavur in 2002, seen through the eyes of a 10-year-old boy. It should feel like walking through a warm, stylised animated film.
**Users:** players on macOS and Windows, later through Steam. For now: me, on my Mac mini.
**Out of scope for phase 1:** the other three streets, festivals, school, multiplayer, phones, realistic graphics, real shop names.

## Milestone 1: walk down Home Lane
| ID | Requirement | Priority | State |
|---|---|---|---|
| R1 | The boy walks, jogs and sprints with WASD, at three clearly different speeds, relative to the camera | Must | Built |
| R2 | He jumps with Space, only from the ground, and can get onto a porch (*thinnai*) | Must | Built |
| R3 | The camera follows smoothly, turns with the mouse, and never ends up inside a wall | Must | Built |
| R4 | Home Lane can be walked from end to end, and the boy cannot leave it or get stuck | Must | Built |
| R5 | The lane bends, the houses differ in height, width and colour, and a tall landmark shows above it | Must | Built |
| R6 | The light is a warm golden hour: soft shadows, bounce light, glow and haze | Should | Built |
| R7 | The game is stopped before the Mac uses 25 GB of memory in total | Must | Built |
| R15 | The whole lane looks lived in: aged plaster, clay tiles, carved doors, real trees, everyday things, no two equal neighbours | Must | Built; corner approved, rest waiting for my approval |
| R16 | The boy is a real character who walks, runs, jumps and stands naturally | Must | Built |
| R8 | It runs at 60 frames per second or more at 1920 x 1080 on the Mac mini (M6) | Should | Built |

## Rest of phase 1: one street, one evening
| ID | Requirement | Priority | State |
|---|---|---|---|
| R9 | Time runs from 5:30 PM to 9:30 PM; sun, sky, fog and lamps change smoothly; a debug key speeds it up | Must | Planned |
| R10 | One reusable `[E] Interact` prompt for people, pickups and places | Must | Planned |
| R11 | Amma gives a handwritten grocery list, and the items are collected at the corner *maligai kadai* | Must | Planned |
| R12 | A friend offers a short Pambaram timing game that can be skipped | Should | Planned |
| R13 | Dad arrives by motorbike with *parotta*, headlight on | Must | Planned |
| R14 | The evening ends on the terrace *paai*, looking up at the Milky Way | Must | Planned |

## Use cases of milestone 1
```mermaid
flowchart LR
  player(["Player"])
  subgraph game["Thanjavur 2002"]
    move(["Walk, jog, sprint, jump"])
    look(["Look around"])
    lane(["Explore Home Lane"])
  end
  player --> move
  player --> look
  move --> lane
  look --> lane
```
