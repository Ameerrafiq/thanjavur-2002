# Thanjavur 2002

A cozy third-person 3D game about one evening in Thanjavur in 2002, seen through the eyes of a 10-year-old boy. Made with Godot 4.8 and GDScript, for macOS and later Windows.

**Now:** you can walk through two streets, Home Lane with the temple and a festival street with a mosque and a church, while the evening passes from 5:30 to 9:30 PM. The town can celebrate Deepavali, Ramadan and Christmas. There are no people, sounds or story yet.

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
| F | next festival: Deepavali, Ramadan, Christmas, an ordinary evening |
| T | time goes faster, press again for normal speed; after 9:30 PM it starts the evening again |
| Walk into things | kick a ball, push a crate, tip over a pot |
| Click, then move the mouse | look around |
| Esc | let go of the mouse |
| Cmd + Q | quit |

The game uses no language model. `run.py` first asks Ollama to unload its model, so the game has room, and Ollama loads it again with the next question. It then watches the memory and closes the game if the whole Mac uses more than 22 GB, or the game alone more than 6 GB. Starting the game from the Godot editor works too, but without that guard.

## Change the town
In Godot choose Import, pick `project.godot`, and open `scenes/world/home_lane.tscn`. Click a house to change its width, depth, floors, colours, porch, pillars, parapet and roof in the Inspector. The things in the street are placed in `scenes/world/street_details.gd`. The houses of the second street are a table at the top of `scenes/world/festival_street.gd`, and the colours of the evening one in `scenes/world/daylight.gd`.

## Milestones of phase 1
1. **Done:** walk down Home Lane, with a detailed look
2. **Built, waiting for approval:** the new look, passing time, the street with the mosque and the church, three festivals, things you can kick
3. People and sound
4. `[E] Interact`, Amma and the grocery list
5. The corner *maligai kadai*
6. Dad's motorbike, then the terrace and the Milky Way
7. Optional: the Pambaram game
