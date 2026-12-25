# Architecture

`home_lane.tscn` is the whole game for now: light, lane, houses, props and the boy. The keys move `Player`, relative to where `CameraRig` looks. `run.py` starts Godot and watches the memory from outside the game.

## Components
```mermaid
flowchart LR
  keys["Keys and mouse"] --> player["Player"]
  keys --> rig["CameraRig"]
  rig -- "yaw" --> player
  player -- "speed" --> boy["BoyModel"]
  player -- "position, bounce" --> rig
  subgraph lane["home_lane.tscn"]
    player
    rig
    boy
    houses["24 x House, 2 x TownHouse"]
    details["Road, OldNeem, StreetDetails"]
    kit["MeshKit and Materials"]
    houses --> kit
    details --> kit
    route["Route (middle of the lane)"]
    light["Sun and WorldEnvironment"]
  end
  guard["run.py"] -- "starts, measures, stops" --> lane
```

| Component | Does | Where | State |
|---|---|---|---|
| Player | walk, jog, sprint, jump | `scenes/player/player.gd` | Built |
| BoyModel | moves the skeleton of `boy.glb`: stand, walk, run, jump, land | `scenes/player/boy_model.gd` | Built |
| CameraRig | soft follow, mouse look; its SpringArm3D avoids walls | `scenes/player/camera_rig.gd` | Built |
| House | builds a house from a few values, also in the editor | `scenes/world/house.gd` | Built |
| TownHouse | a House with real detail: plaster, tiles, pillars, door, windows | `scenes/world/town_house.gd` | Built, used by House2 and House12 |
| MeshKit | makes rounded boxes, turned shapes and tubes, and joins them per material | `scenes/world/mesh_kit.gd` | Built |
| Materials | the shared materials, each made once | `scenes/world/materials.gd`, `assets/materials/` | Built |
| Road | uneven earth surface along the Route | `scenes/world/road.gd` | Built |
| OldNeem | neem tree with leaves that move, and a seat around it | `scenes/world/props/old_neem.gd` | Built |
| StreetDetails | pots, bicycle, tulsi, wires, washing, grass, stones, dust | `scenes/world/street_details.gd` | Built |
| Asset scripts | make the boy and our own textures | `tools/` | Built |
| Home Lane | the level, and the main scene | `scenes/world/home_lane.tscn` | Built |
| Props | trees, lamps, water tank, gopuram | `scenes/world/props/` | Built |
| Memory guard | starts Godot, stops it when memory runs out | `run.py` | Built |
| TimeManager, QuestManager, EventBus | time, evening tasks, shared signals | `autoloads/` | Planned |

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
    +Color shutters
  }
  House <|-- TownHouse
  Player --> BoyModel
  Player --> CameraRig
```

## Collision layers
1 `world`: ground, houses, walls, trunks and poles. 2 `player`. 3 `objects`: bicycle, pots, tulsi. The boy is stopped by 1 and 3; the camera only avoids 1.

## Outside the project
Godot 4.8, and the macOS tools `vm_stat` and `footprint` for the memory guard. No network, accounts or keys.
