# Requirements

**Goal:** a third-person 3D mystery in a small open world, Thanjavur in 2002, seen through the eyes of Arjun, 16. It should feel like walking through a warm, stylised animated film in which something is wrong.
**Users:** players of 16 and older on macOS and Windows, later through Steam. For now: me, on my Mac mini.
**Out of scope for phase 1:** school, multiplayer, phones, realistic graphics, real shop names.

## Milestone 1: walk down Home Lane
| ID | Requirement | Priority | State |
|---|---|---|---|
| R1 | The boy walks, jogs and sprints with WASD, at three clearly different speeds, relative to the camera | Must | Built |
| R2 | He jumps with Space, only from the ground, and can get onto a porch (*thinnai*) | Must | Built |
| R3 | The camera follows smoothly, turns with the mouse, and never ends up inside a wall | Must | Built |
| R4 | Home Lane can be walked from end to end, and the boy cannot leave it or get stuck | Must | Built |
| R5 | The lane bends, the houses differ in height, width and colour, and a tall landmark shows above it | Must | Built |
| R6 | The light is a warm golden hour: soft shadows, bounce light, glow and haze | Should | Built |
| R7 | The game may run while 4 GB of the Mac's memory stay available, and is stopped below that | Must | Built |
| R15 | The whole lane looks lived in: aged plaster, clay tiles, carved doors, real trees, everyday things, no two equal neighbours | Must | Built; corner approved, rest waiting for my approval |
| R16 | The boy is a real character who walks, runs, jumps and stands naturally | Must | Built |
| R8 | It runs at 60 frames per second or more at 1920 x 1080 on the Mac mini (M6), with all people and effects | Must | Built |

## Milestone 2: the look, the time and the next street
| ID | Requirement | Priority | State |
|---|---|---|---|
| R9 | Time runs from 5:30 PM to 9:30 PM; sun, sky, fog and lamps change smoothly; a key speeds it up | Must | Built |
| R17 | The surfaces look painted and used, not like blocks: crooked hand-made walls, procedural noise, normal maps, uneven roughness, ambient occlusion, soft sun shadows, light through skin and leaves, rim light (Fresnel), volumetric fog, ACES colours | Must | Built |
| R18 | Water mirrors what stands around it (planar reflection) and throws moving lines of light on the bottom (caustics) | Must | Built, in the pool of the mosque |
| R19 | Plants soften the town: creepers, hedges, flowering trees, pots, banana trees | Should | Built |
| R25 | Trees have real branches that fork and get thinner, and blossom in the way of their own kind | Should | Built |
| R20 | The next street joins Home Lane, with a mosque with its courtyard and a church, each true to the region | Must | Built |
| R21 | The town can celebrate Deepavali, Ramadan and Christmas, each with its own lights and things | Must | Built |
| R22 | Loose things can be pushed, kicked, tipped over and thrown in the pool; each kind has its own weight, grip and bounce | Must | Built |

## Rest of phase 1: one evening with a story
| ID | Requirement | Priority | State |
|---|---|---|---|
| R10 | One reusable `[E] Interact` prompt for people, pickups and places | Must | Built |
| R11 | Amma gives a handwritten grocery list, and the items are collected at the corner *maligai kadai* | Must | Built |
| R12 | A friend offers a short Pambaram timing game that can be skipped | Should | Built |
| R13 | Dad arrives by motorbike with *parotta*, headlight on | Must | Built |
| R23 | People live here: neighbours, shopkeepers, visitors of the mosque and the church | Must | Built |
| R24 | Sound: footsteps, birds, temple bell, call to prayer, church bell, fireworks | Must | Built |
| R14 | The evening ends on the terrace *paai*, looking up at the Milky Way | Must | Built |

## Phase 2: the whole neighbourhood, with much more detail
The aim is the charm of Kena with far more detail in every street. GTA 6 is made by thousands of people: it is the direction, not a promise.

| ID | Requirement | Priority | State |
|---|---|---|---|
| R26 | Everybody speaks Tamil with a real voice, with English subtitles; everything else on the screen is English | Must | Built |
| R27 | Settings (Esc): language Tamil or English, sound, music, mouse, full screen; they are remembered. The English is simple, with a light accent, and imitates nobody | Must | Built |
| R28 | Lips and faces follow the words: open, wide, round and closed mouths, smiles, raised brows, blinking, made with NVIDIA Audio2Face | Must | Built |
| R29 | The people have a day of their own: they work, shop, pray, sit, talk to each other and go home, and can be talked to at every moment | Must | Built |
| R30 | Shape grammar: rules split a plain box into storeys, bays, pillars, niches and roofs, for the temple, shops and houses. Church and mosque are drawn by their own scripts | Must | Built: temple, tank hall, shops, and the sides and backs of the houses |
| R31 | Bazaar Street: shops with roller shutters, painted Tamil and English signs, awnings and tube lights | Must | Built |
| R32 | Temple stretch: striped walls, flower stalls, the *gopuram* from nearby, and the temple tank | Must | Built |
| R33 | Main road edge: bus shelter, bicycles, scooters, bakery and sweet shop, orange street lamps | Must | Built |
| R34 | Roof tiles, wood, stone and road have real texture maps (colour, bumps, roughness, shade in the joints), and repeated parts are drawn as copies (instancing) | Must | Built |
| R35 | Light shines through paper lanterns, cloth and leaves | Must | Built |
| R36 | Soft shadows that get wider with distance, and dark corners (ambient occlusion), so nothing looks flat | Must | Built |
| R37 | You look into the water of the temple tank: it bends the picture (refraction), mirrors at a flat angle, and gets darker with depth | Must | Built |
| R38 | Wavy light moves over its floor (caustics), and koi swim in it and flee from splashes | Must | Built |
| R39 | Sunbeams, evening mist and falling petals | Should | Built |
| R40 | A cinematic finish: road with cracks, patches, puddles and tyre marks, towering clouds, film colours, focus and grain | Should | Built, looked at in pictures |
| R41 | 60 frames per second or more everywhere at 1920 x 1080, with all of the above | Must | Built, measured in all five streets |
| R42 | The game starts with a menu: New game, Continue, Settings, Quit game. The evening saves itself | Must | Built |
| R43 | The settings show every key, and each can be changed | Must | Built |

## Phase 3: the 4:30 Star
[The story](story.md). No blood is shown.

| ID | Requirement | Priority | State |
|---|---|---|---|
| R44 | Arjun is 16: body, voice, words and camera | Must | Built |
| R45 | Days and mornings: the clock runs from 4 in the morning to 9:30 at night, on real dates from 3 November 2002, with festivals on their day | Must | Built |
| R46 | Part 1 can be played: bus, list, dare, haunted house from inside, plate, professor, terrace | Must | Built |
| R47 | Part 2 can be played: the comet, the first memory, the milkman, the crater | Must | Built |
| R48 | The power: while Arjun chews, the past plays around him as gold figures; each food has its own length, clearness and noise | Must | Built |
| R49 | Parts 3 to 5 can be played: three murders, clues in a notebook, a false trail, the trap, the police, the end | Must | Built |
| R50 | Side stories: people hide a memory of their own, found by chewing next to them | Should | Built |
| R51 | The five streets have people: shopkeepers, a bus conductor, visitors | Must | Built |
| R52 | A map drawn by Arjun shows the streets, the important places, where he is and where the story goes on. Where he has to search, it shows only the street | Must | Built |
| R53 | The view is that of the real Thanjavur: the great stone tower over the roofs, golden at night; green rice in water; wires over every street; coconut palms behind the houses | Should | Built |
| R54 | The houses are those of the real Thanjavur: strong colours beside pastel ones, terrace walls with lines and diamonds, thick shades over the windows, black rain marks, and painted garden walls with iron gates | Should | Built |

The voices and Audio2Face are only needed to make new lines (0.5 GB, outside the project). The game itself holds the finished lines, 8 MB.

## Use cases
```mermaid
flowchart LR
  player(["Player"])
  subgraph game["Thanjavur 2002"]
    move(["Walk, jog, sprint, jump"])
    look(["Look around"])
    lane(["Explore five streets"])
    talk(["Talk to family and neighbours"])
    shop(["Buy what is on Amma's list"])
    top(["Play pambaram"])
    wait(["Wait for Appa"])
    sky(["Look at the stars from the terrace"])
    fest(["Choose a festival"])
  end
  player --> move
  player --> look
  move --> lane
  look --> lane
  player --> fest
  lane --> talk
  talk --> shop --> wait --> sky
  talk -. can be skipped .-> top
```
