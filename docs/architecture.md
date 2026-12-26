# Architecture

`town.tscn` is the whole game: light, sky, five streets in a ring, decorations, people, sound, the story and the boy. The clock (`TimeManager`) and the chosen festival (`Festivals`) tell the rest what to show. The keys move `Player`, relative to where `CameraRig` looks. `run.py` starts Godot and watches the memory from outside the game.

## Components
```mermaid
flowchart LR
  keys["Keys and mouse"] --> player["Player"]
  keys --> rig["CameraRig"]
  rig -- "yaw" --> player
  player -- "speed" --> boy["PersonModel"]
  player -- "position, bounce" --> rig
  time["TimeManager"] -- "changed" --> light
  fest["Festivals"] -- "changed" --> decor
  quest["QuestManager"] -- "step, bag" --> ui
  evening -- "next step" --> quest
  bus["EventBus"] -- "noise" --> sound
  bus -- "thought" --> ui
  player -- "steps" --> bus
  subgraph lane["town.tscn"]
    player
    rig
    boy
    street["FestivalStreet: mosque, pool, church, LooseThing"]
    decor["FestivalDecor and Fireworks"]
    houses["TownHouse"]
    details["Road, walls, trees, lamps, gopuram, StreetDetails"]
    kit["MeshKit and Materials"]
    houses --> kit
    details --> kit
    street --> kit
    decor --> kit
    street --> houses
    route["Route (middle of the lane)"]
    light["Daylight: sun, sky, haze"]
    evening["Evening: the story, with Terrace, MaligaiKadai, Motorbike"]
    people["Neighbours and Townsperson"]
    sound["Soundscape"]
    ui["Hud, Dialogue, GroceryList, TownMap, TopGame, Curtain"]
    ask["Interactor finds an Interactable"]
    player --> ask
    ask -- "E" --> evening
    ask -- "E" --> people
    people --> ui
    people --> boy
    evening --> ui
  end
  guard["run.py"] -- "starts, measures, stops" --> lane
```

| Component | Does | Where | State |
|---|---|---|---|
| Player | walk, jog, sprint, jump | `scenes/player/player.gd` | Built |
| PersonModel | one body for everybody: colours of the clothes; walk, run, jump, sit, lie, ride, talk, blink, look at you | `scenes/npcs/person_model.gd` | Built |
| Townsperson, Neighbours | somebody who stands, sits or strolls and has something to say per festival; and who lives where | `scenes/npcs/` | Built |
| Interactor, Interactable | the thing in front of the boy that [E] works on, and any such thing | `scenes/player/interactor.gd`, `scenes/world/interactable.gd` | Built |
| Evening | the story step by step; Terrace, MaligaiKadai, Goods and Motorbike are its places and things | `scenes/world/story/` | Built |
| Soundscape | plays every sound, music, birds, crickets, and the bells at their time | `scenes/world/soundscape.gd` | Built |
| Dialogue, GroceryList, TopGame, Curtain, Paper | the camera and words of a talk, Amma's list, the pambaram game, fading and film words, paper look | `scenes/ui/` | Built |
| CameraRig | soft follow, mouse look; its SpringArm3D avoids walls | `scenes/player/camera_rig.gd` | Built |
| House | grey-box house from a few values, to try out a new street | `scenes/world/house.gd` | Built |
| TownHouse | a House with real detail; its values pick the porch, pillars, parapet, colours and what stands on the roof | `scenes/world/town_house.gd` | Built, used by all houses |
| CompoundWalls | draws every wall from its collision box: garden walls in the colours of the house beside them, with iron gates, and the striped temple wall | `scenes/world/compound_walls.gd` | Built |
| MeshKit | makes rounded boxes, turned shapes and tubes, and joins them per material | `scenes/world/mesh_kit.gd` | Built |
| Materials | the shared materials, each made once | `scenes/world/materials.gd`, `assets/materials/` | Built |
| Road | uneven earth surface along the Route | `scenes/world/road.gd` | Built |
| TreeGrowth | grows the branches of a tree by space colonization | `scenes/world/props/tree_growth.gd` | Built |
| StreetTree | neem, gulmohar, copperpod or pink trumpet tree: wood, leaves, blossom, falling petals; grows around the houses | `scenes/world/props/street_tree.gd` | Built |
| StreetDetails | pots, bicycles, tulsi, hand pump, rope bed, grinding stones, sand, wires, washing, grass, stones, dust | `scenes/world/street_details.gd` | Built |
| Asset scripts | make the ten people, our own textures and our own sounds | `tools/` | Built |
| Town | the main scene; it also switches on the upscaler | `scenes/world/town.tscn`, `town.gd` | Built |
| Home Lane | the first street | `scenes/world/home_lane.tscn` | Built |
| FestivalStreet | the second street from tables: houses, walls, carts, loose things | `scenes/world/festival_street.gd` | Built |
| Mosque, Church, Pool | the buildings, and water that mirrors and carries things | `scenes/world/props/` | Built |
| LooseThing | eight kinds of things with their own weight, grip and bounce | `scenes/world/loose_thing.gd` | Built |
| FestivalDecor, Fireworks | lamps, garlands, lanterns, star, crib, tree, sparks; made when first chosen | `scenes/world/` | Built |
| Daylight, EveningLight | sun, moon, sky and haze per moment; lamps that go on at dusk | `scenes/world/` | Built |
| Mist, `film.gdshader` | mist on the tank, the pool and the rice field; fine grain and darker corners over the picture | `scenes/world/`, `assets/materials/` | Built |
| Street | what every new street needs: road, places along it, walls, lamps, power lines, paving | `scenes/world/street.gd` | Built |
| TempleStreet, BazaarStreet, MainRoad | the three new streets; the alley back to Home Lane is part of MainRoad | `scenes/world/` | Built |
| ShapeGrammar, TempleParts | grows buildings from rules; the small temple parts | `scenes/world/shape_grammar.gd`, `props/temple_parts.gd` | Built |
| Shop, Stall, Vehicles, Vimana | shops of 17 kinds, the barber, the bank and the police station too, market stalls, bicycle, scooter, auto and bus, the great stone tower | `scenes/world/props/` | Built |
| Water, TempleTank, Koi | clear water with a mirror, the tank with its steps, the fish | `scenes/world/props/` | Built |
| StartMenu, SettingsMenu | the first screen; settings and keys | `scenes/ui/` | Built |
| Settings, SavedGame | what the player chose, and the saved evening | `autoloads/` | Built |
| Greenery, Ground, Horizon | creepers and pots; the field with a hole for the tank; far houses and trees | `scenes/world/` | Built |
| Dare, Star | part 1 (bus, dare, professor) and part 2 (bath, sweet, comet, crater) of the story | `scenes/world/story/` | Built |
| Trail | parts 3 and 4: who says what at which step, the days, the three evenings at nine, the portrait in the window. `_set_up(step)` alone puts everything in place | `scenes/world/story/trail.gd` | Built |
| Trap | part 5: hide, sneak, cover, run; the police and the end | `scenes/world/story/trap.gd` | Built |
| Clues, PortraitWindow, Deduction | the things he finds; the portrait, a photograph of the person himself; the questions in the notebook | `scenes/world/story/clues.gd`, `props/portrait_window.gd`, `scenes/ui/deduction.gd` | Built |
| HauntedHouse, Mirror | the front in the temple street and the hall 60 m below the town, with a real mirror drawn by a second camera | `scenes/world/story/haunted_house.gd`, `props/mirror.gd` | Built |
| Pocket | money, food, the notebook, and the power: chewing | `autoloads/pocket.gd` | Built |
| Memory, SideStories | something that happened, played by figures of gold dust while he chews; the four side stories and the food shops | `scenes/world/story/` | Built |
| PocketView, Page | food, chewing bar, hints and the golden look; the copper plate to read | `scenes/ui/` | Built |
| Crater, Cow | what the star left, and Lakshmi | `scenes/world/props/` | Built |
| Hud | time, festival and a short list of keys | `scenes/ui/hud.gd` | Built |
| TownMap | the map on Tab: reads streets and houses from the town, and the next place from the step of the story | `scenes/ui/town_map.gd` | Built |
| TimeManager, Festivals | the clock and the date (days since 1 November 2002), and the festival of that day | `autoloads/` | Built |
| Props | CoconutPalm, StreetLamp, Gopuram; the far water tank is still a grey box | `scenes/world/props/` | Built |
| Memory guard | asks Ollama to unload its model, starts Godot, stops it when memory runs out | `run.py` | Built |
| QuestManager, EventBus | the step of the story and the bag; signals for sounds and thoughts | `autoloads/` | Built |

## Classes
```mermaid
classDiagram
  class Player {
    +WALK_SPEED, JOG_SPEED, SPRINT_SPEED
    +JUMP_HEIGHT
  }
  class PersonModel {
    +String person
    +Pose pose
    +bool talking, carries
    +Node3D looks_at
    +stepped signal
    +animate(speed, on_floor)
  }
  class Townsperson {
    +String who
    +Dictionary lines
  }
  class Interactable {
    +bool enabled
    +used signal
    +use(player)
  }
  class Evening {
    +begin()
  }
  class CameraRig {
    +float yaw
    +float pitch
    +turn(pixels)
    +bounce(step_height)
  }
  class House {
    +float width
    +float depth
    +int floors
    +Color tint
    +bool tiled_porch
    +height()
  }
  class TownHouse {
    +Color shutters, door, seat
    +Parapet parapet
    +Pillars pillars
    +OnRoof on_roof
  }
  House <|-- TownHouse
  Player --> PersonModel
  Player --> Interactor
  Interactor --> Interactable
  Townsperson --> PersonModel
  Townsperson --> Interactable
  Evening --> Interactable
  Evening --> Townsperson
  Player --> CameraRig
```

## Collision layers
1 `world`: ground, houses, walls, trunks and poles. 2 `player`. 3 `objects`: everything of StreetDetails that stands on the ground. 4 `loose`: things that can be kicked. 5 `interact`: what [E] works on; nothing bumps into it. The boy is stopped by 1 and 3 and pushes 4; the camera only avoids 1. He is not carried along by things on layer 4, or a rolling ball would throw him into the air.

Drawing layer 2 holds the ground and the paving; the mirror camera of the pool skips it. Layer 8 is the hall of the haunted house, which the sun does not reach. Layer 16 is what only the great mirror shows: the man behind him.

## Outside the project
Godot 4.8, and the macOS tools `vm_stat` and `footprint` for the memory guard, which also asks Ollama on this Mac to unload. No internet, accounts or keys.
