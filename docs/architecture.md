# Architecture

`town.tscn` is the whole game for now: light, sky, two streets, decorations and the boy. The clock (`TimeManager`) and the chosen festival (`Festivals`) tell the rest what to show. The keys move `Player`, relative to where `CameraRig` looks. `run.py` starts Godot and watches the memory from outside the game.

## Components
```mermaid
flowchart LR
  keys["Keys and mouse"] --> player["Player"]
  keys --> rig["CameraRig"]
  rig -- "yaw" --> player
  player -- "speed" --> boy["BoyModel"]
  player -- "position, bounce" --> rig
  time["TimeManager"] -- "changed" --> light
  fest["Festivals"] -- "changed" --> decor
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
  end
  guard["run.py"] -- "starts, measures, stops" --> lane
```

| Component | Does | Where | State |
|---|---|---|---|
| Player | walk, jog, sprint, jump | `scenes/player/player.gd` | Built |
| BoyModel | moves the skeleton of `boy.glb`: stand, walk, run, jump, land | `scenes/player/boy_model.gd` | Built |
| CameraRig | soft follow, mouse look; its SpringArm3D avoids walls | `scenes/player/camera_rig.gd` | Built |
| House | grey-box house from a few values, to try out a new street | `scenes/world/house.gd` | Built |
| TownHouse | a House with real detail; its values pick the porch, pillars, parapet, colours and what stands on the roof | `scenes/world/town_house.gd` | Built, used by all houses |
| CompoundWalls | draws every wall from its collision box, and the striped temple wall | `scenes/world/compound_walls.gd` | Built |
| MeshKit | makes rounded boxes, turned shapes and tubes, and joins them per material | `scenes/world/mesh_kit.gd` | Built |
| Materials | the shared materials, each made once | `scenes/world/materials.gd`, `assets/materials/` | Built |
| Road | uneven earth surface along the Route | `scenes/world/road.gd` | Built |
| OldNeem | neem tree with leaves that move, with a seat in the lane, without one in the yards | `scenes/world/props/old_neem.gd` | Built |
| StreetDetails | pots, bicycles, tulsi, hand pump, rope bed, grinding stones, sand, wires, washing, grass, stones, dust | `scenes/world/street_details.gd` | Built |
| Asset scripts | make the boy and our own textures | `tools/` | Built |
| Town | the main scene: both streets, light, boy | `scenes/world/town.tscn` | Built |
| Home Lane | the first street | `scenes/world/home_lane.tscn` | Built |
| FestivalStreet | the second street from tables: houses, walls, carts, loose things | `scenes/world/festival_street.gd` | Built |
| Mosque, Church, Pool | the buildings, and water that mirrors and carries things | `scenes/world/props/` | Built |
| LooseThing | eight kinds of things with their own weight, grip and bounce | `scenes/world/loose_thing.gd` | Built |
| FestivalDecor, Fireworks | lamps, garlands, lanterns, star, crib, tree, sparks; made when first chosen | `scenes/world/` | Built |
| Daylight, EveningLight | sun, moon, sky and haze per moment; lamps that go on at dusk | `scenes/world/` | Built |
| Greenery, Ground, Horizon | creepers and pots; the field; far houses and trees | `scenes/world/` | Built |
| Hud | time, festival and a short list of keys | `scenes/ui/hud.gd` | Built |
| TimeManager, Festivals | the clock, and the chosen festival | `autoloads/` | Built |
| Props | CoconutPalm, StreetLamp, Gopuram; the far water tank is still a grey box | `scenes/world/props/` | Built |
| Memory guard | asks Ollama to unload its model, starts Godot, stops it when memory runs out | `run.py` | Built |
| QuestManager, EventBus | evening tasks, shared signals | `autoloads/` | Planned |

## Classes
```mermaid
classDiagram
  class Player {
    +WALK_SPEED, JOG_SPEED, SPRINT_SPEED
    +JUMP_HEIGHT
  }
  class BoyModel {
    +float step_height
    +animate(speed, on_floor)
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
  Player --> BoyModel
  Player --> CameraRig
```

## Collision layers
1 `world`: ground, houses, walls, trunks and poles. 2 `player`. 3 `objects`: everything of StreetDetails that stands on the ground. 4 `loose`: things that can be kicked. The boy is stopped by 1 and 3 and pushes 4; the camera only avoids 1. He is not carried along by things on layer 4, or a rolling ball would throw him into the air.

Drawing layer 2 holds the ground and the paving. The mirror camera of the pool skips it.

## Outside the project
Godot 4.8, and the macOS tools `vm_stat` and `footprint` for the memory guard, which also asks Ollama on this Mac to unload. No internet, accounts or keys.
