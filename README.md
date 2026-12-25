# Thanjavur 2002

A third-person 3D mystery in Thanjavur in 2002, seen through the eyes of Arjun, 16. For players of 16 and older. Made with Godot 4.8 and GDScript, for macOS and later Windows.

**Now:** the whole story can be played, in five parts, from the last bus on 3 November 2002 to Christmas. A comet falls on Deepavali morning, and from then on Arjun sees the past, but only while he chews. Somebody else sees it too, and uses it to steal and to kill. Find his habit, and set a trap. Five streets in a ring, with a temple and its tank, a mosque, a church, a bazaar and the main road, neighbours to talk to, sound, and three festivals: Deepavali, Ramadan and Christmas.

## Play
Needs [Godot 4.8](https://godotengine.org/download/macos/) (the plain version, not .NET) in Applications or Downloads. Somewhere else? Use `GODOT=/path/to/Godot.app python3 run.py`.

```
python3 run.py
```

It opens full screen with a menu: New game, Continue, Settings, Quit game. The evening saves itself. All keys below can be changed under Settings, Controls. The line at the top left says what to do next, and the map (Tab) shows where; Amma waits at the door in front of you.

| Key | Does |
|---|---|
| W A S D | jog |
| Shift + W A S D | sprint |
| Ctrl + W A S D | walk |
| Space | jump |
| E | talk, take, sit down, go on in a conversation; in the top game hold it and let go in the green |
| C | chew: from the night of the star on, he then sees the past |
| X | take another food out of the pocket |
| L | show or hide the notebook, or Amma's list |
| Tab | show or hide the map. It also opens by itself after Karthi's first talk and after Continue: a red circle marks where the story goes on, the green arrow is you |
| Q | leave the top game |
| F | next festival: Deepavali, Ramadan, Christmas, an ordinary evening |
| T | time goes faster, press again for normal speed; after 9:30 PM the next morning comes |
| Walk into things | kick a ball, push a crate, tip over a pot |
| Click, then move the mouse | look around |
| M | sound off and on |
| Esc | settings, keys, and back to the start menu |
| Cmd + Q | quit |

The game uses no language model. `run.py` first asks Ollama to unload its model, so the game has room, and Ollama loads it again with the next question. It then watches the memory and closes the game if less than 4 GB of the Mac's memory is still available, or the game alone uses more than 6 GB. Starting the game from the Godot editor works too, but without that guard.

## Change the town
In Godot choose Import, pick `project.godot`, and open `scenes/world/home_lane.tscn`. Click a house to change its width, depth, floors, colours, porch, pillars, parapet and roof in the Inspector. The things in the street are placed in `scenes/world/street_details.gd`. The houses of the second street are a table at the top of `scenes/world/festival_street.gd`, and the colours of the evening one in `scenes/world/daylight.gd`. What the neighbours say is in `scenes/npcs/neighbours.gd`, the story in `scenes/world/story/evening.gd`, and how loud each sound is in `scenes/world/soundscape.gd`.

## What is next
Paused on 25 December 2026. Every requirement is built, and everything is in `main`. To go on, in this order:

1. Play it from New game to the end, and write down what feels wrong. Nobody has done that yet: the tests press the keys, but cannot tell whether it is fun, too hard or unclear.
2. Listen: voices, steps, music. They were measured, not heard. Let somebody who speaks Tamil at home check the words.
3. Fix what 1 and 2 bring up, on a new branch.
4. Later: moving fingers and richer faces (O6), and a build for Windows (O3). See [open issues](docs/risks.md).

[The requirements](docs/requirements.md) say what is built. [The story](docs/story.md) tells everything, the ending too: read it after playing.
