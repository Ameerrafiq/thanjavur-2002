# Thanjavur 2002

A cozy third-person 3D game about one evening in Thanjavur in 2002, seen through the eyes of a 10-year-old boy. Made with Godot 4.8 and GDScript, for macOS and later Windows.

**Now:** you can walk through Home Lane at golden hour. The corner near the start is detailed; the rest of the lane is still grey boxes. There is no story, shop, sound or passing time yet.

## Play
Needs [Godot 4.8](https://godotengine.org/download/macos/) (the plain version, not .NET) in Applications or Downloads. Somewhere else? Use `GODOT=/path/to/Godot.app python3 run.py`.

```
python3 run.py
```

| Key | Does |
|---|---|
| W A S D | jog |
| Shift + W A S D | sprint |
| Ctrl + W A S D | walk |
| Space | jump |
| Click, then move the mouse | look around |
| Esc | let go of the mouse |
| Cmd + Q | quit |

`run.py` watches the memory and closes the game if the whole Mac uses more than 22 GB, or the game alone more than 6 GB. Starting the game from the Godot editor works too, but without that guard.

## Change the lane
In Godot choose Import, pick `project.godot`, and open `scenes/world/home_lane.tscn`. Click a house to change its width, depth, floors, colour and porch in the Inspector. To turn a grey-box house into a detailed one, replace its script `house.gd` by `town_house.gd`.

## Milestones of phase 1
1. **Done:** walk down Home Lane. Now: a detailed look, first in one corner
2. Passing time, from 5:30 PM to 9:30 PM
3. `[E] Interact`, Amma and the grocery list
4. The corner *maligai kadai*
5. Dad's motorbike, then the terrace and the Milky Way
6. Optional: the Pambaram game
