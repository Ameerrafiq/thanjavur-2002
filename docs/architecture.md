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
    houses["26 x House"]
    route["Route (middle of the lane)"]
    light["Sun and WorldEnvironment"]
  end
  guard["run.py"] -- "starts, measures, stops" --> lane
```

| Component | Does | Where | State |
|---|---|---|---|
| Player | walk, jog, sprint, jump | `scenes/player/player.gd` | Built |
| BoyModel | swings arms and legs, step bounce | `scenes/player/boy_model.gd` | Built |
| CameraRig | soft follow, mouse look; its SpringArm3D avoids walls | `scenes/player/camera_rig.gd` | Built |
| House | builds a house from a few values, also in the editor | `scenes/world/house.gd` | Built |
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
    +animate(speed, delta)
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
  Player --> BoyModel
  Player --> CameraRig
```

## Collision layers
1 `world`: ground, houses, walls, trunks and poles. 2 `player`. The camera only avoids layer 1.

## Outside the project
Godot 4.8, and the macOS tools `vm_stat` and `footprint` for the memory guard. No network, accounts or keys.
