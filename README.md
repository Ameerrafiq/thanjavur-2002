# Thanjavur 2002

A cozy third-person 3D game about one evening in Thanjavur in 2002, seen through the eyes of a 10-year-old boy. Made with Godot 4.8 and GDScript, for macOS and later Windows.

**Now:** one whole evening can be played. Amma gives you a shopping list, you buy it at the *maligai kadai* at the corner, spin a *pambaram* with Karthi if you like, wait for Appa and his motorbike, and end on the terrace under the Milky Way. Two streets with a temple, a mosque and a church, neighbours to talk to, sound, and three festivals: Deepavali, Ramadan and Christmas.

## Play
Needs [Godot 4.8](https://godotengine.org/download/macos/) (the plain version, not .NET) in Applications or Downloads. Somewhere else? Use `GODOT=/path/to/Godot.app python3 run.py`.

```
python3 run.py
```

It opens full screen. The line at the top left says what to do next; Amma waits at the door in front of you.

| Key | Does |
|---|---|
| W A S D | jog |
| Shift + W A S D | sprint |
| Ctrl + W A S D | walk |
| Space | jump |
| E | talk, take, sit down, go on in a conversation; in the top game hold it and let go in the green |
| L | show or hide Amma's list |
| Q | leave the top game, or get up from the thinnai |
| F | next festival: Deepavali, Ramadan, Christmas, an ordinary evening |
| T | time goes faster, press again for normal speed; after 9:30 PM it starts the evening again |
| Walk into things | kick a ball, push a crate, tip over a pot |
| Click, then move the mouse | look around |
| M | sound off and on |
| Esc | let go of the mouse |
| Cmd + Q | quit |

The game uses no language model. `run.py` first asks Ollama to unload its model, so the game has room, and Ollama loads it again with the next question. It then watches the memory and closes the game if the whole Mac uses more than 22 GB, or the game alone more than 6 GB. Starting the game from the Godot editor works too, but without that guard.

## Change the town
In Godot choose Import, pick `project.godot`, and open `scenes/world/home_lane.tscn`. Click a house to change its width, depth, floors, colours, porch, pillars, parapet and roof in the Inspector. The things in the street are placed in `scenes/world/street_details.gd`. The houses of the second street are a table at the top of `scenes/world/festival_street.gd`, and the colours of the evening one in `scenes/world/daylight.gd`. What the neighbours say is in `scenes/npcs/neighbours.gd`, the story in `scenes/world/story/evening.gd`, and how loud each sound is in `scenes/world/soundscape.gd`.

## Phase 1: one street, one evening
Everything in [the requirements](docs/requirements.md) is built and tested, and waits for my approval. After that comes phase 2: Bazaar Street, the temple stretch and the main road.
