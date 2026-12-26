# Thanjavur 2002

**தஞ்சாவூர், 2002.** A Tamil mystery game: walk through Thanjavur as it was in 2002, and find out who else saw the star. You play Arjun, 16. For players of 16 and older. Made with Godot 4.8, for macOS and later Windows.

![Deepavali night in Home Lane: oil lamps on the porches, a fountain of sparks, fireworks around the golden temple tower](docs/pictures/deepavali.jpg)

| | |
|---|---|
| ![A lane with blue, ochre and violet houses, red tiled roofs and the great temple tower behind them](docs/pictures/home-lane.jpg) **Home Lane in the morning** | ![Arjun at a fence, looking over green rice fields with palms](docs/pictures/rice-fields.jpg) **The rice fields at the edge of town** |
| ![The mosque in the evening, with lanterns and flags over the street](docs/pictures/ramadan.jpg) **Ramadan** | ![The church at night, with a big star, strings of lights and coloured windows](docs/pictures/christmas.jpg) **Christmas** |
| ![The painted gate tower in the evening sun, with the great stone tower behind it](docs/pictures/temple.jpg) **The temple at sunset** | ![A flame tree full of red blossoms next to the temple tank](docs/pictures/flame-tree.jpg) **A flame tree at the temple tank** |
| ![Shops with Tamil signboards and flags, and the golden temple tower at the end of the street](docs/pictures/bazaar.jpg) **Bazaar Street at night** | ![An old house with boarded windows and a clock that stands at half past four](docs/pictures/dark-house.jpg) **The house nobody enters** |

All pictures are from the game.

**Now:** the whole story can be played, in five parts, from the last bus on 3 November 2002 to Christmas. A comet falls on Deepavali morning, and from then on Arjun sees the past, but only while he chews. Somebody else sees it too, and uses it to steal and to kill. Find his habit, and set a trap. Five streets in a ring, with a temple and its tank, a mosque, a church, a bazaar and the main road, neighbours to talk to, sound, and three festivals: Deepavali, Ramadan and Christmas.

## Play
There is no ready-made download yet: you open the project in Godot, a free program, and start it there. No programming is needed.

**You need** about 500 MB of disk space, a mouse and a keyboard. The game uses 3 to 4 GB of memory; `run.py` keeps another 4 GB free, so with it have about 8 GB available. The game has only been measured on a Mac mini M6, where it runs at about 100 frames per second. It draws a lot, so on Windows expect to need a real graphics card.

1. Download [Godot 4.8](https://godotengine.org/download/), the plain version, not .NET. On a Mac, put it in Applications.
2. Get this project: the green **Code** button on GitHub, then **Download ZIP**, and unpack it. Or use `git clone`.

### On a Mac
Open Terminal in the folder of the project and run:

```
python3 run.py
```

The first start takes about half a minute longer. If the Mac says that `python3` is missing, start it through Godot, as described for Windows below.

### On Windows
**Nobody has tried this on Windows yet.** It should work; please tell us if it does not.

1. Start Godot, choose **Import**, and pick `project.godot` in the folder of the project.
2. Wait until Godot has read all files.
3. Press the play button ▶ at the top right.

### In the game
Choose **New game**. Karthi waits for you at the bus stop: walk to him and press **E**. The line at the top left says what to do next, and **Tab** shows where on the map. People speak Tamil with English subtitles; under **Settings** you can switch to English voices. The game saves itself after every step.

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
| Cmd + Q, on Windows Alt + F4 | quit |

All keys can be changed under Settings, Controls.

## What it does on your computer
- The game sends nothing to the internet. It keeps only your saved game and your settings, in Godot's own folder for this game.
- `run.py` is a small guard for the Mac. It closes the game if less than 4 GB of memory is still available, or if the game alone uses more than 6 GB. If you use [Ollama](https://ollama.com), it first asks it to unload its models, so that the game has room; they load again with your next question. The game itself uses no language model.

## Change the town
In Godot choose Import, pick `project.godot`, and open `scenes/world/home_lane.tscn`. Click a house to change its width, depth, floors, colours, porch, pillars, parapet and roof in the Inspector. The things in the street are placed in `scenes/world/street_details.gd`. The houses of the second street are a table at the top of `scenes/world/festival_street.gd`, and the colours of the evening one in `scenes/world/daylight.gd`. What the neighbours say is in `scenes/npcs/neighbours.gd`, the story in `scenes/world/story/evening.gd`, and how loud each sound is in `scenes/world/soundscape.gd`.

## Tests
Without a window, in about a minute, on a Mac:

```
python3 -m unittest discover tests && python3 run.py test
```

## What is next
Paused on 26 December 2026. Every requirement is built, and everything is in `main`. To go on, in this order:

1. Play it from New game to the end, and write down what feels wrong. Nobody has done that yet: the tests press the keys, but cannot tell whether it is fun, too hard or unclear.
2. Listen: voices, steps, music. They were measured, not heard. Let somebody who speaks Tamil at home check the words.
3. Fix what 1 and 2 bring up, on a new branch.
4. The last step towards the look of the real town: a white mosque with one square tower, and a round concrete water tower beside it. The great tower, the rice fields and the houses are done.
5. Later: moving fingers and richer faces (O6), and a build for Windows (O3). See [open issues](docs/risks.md).

[The requirements](docs/requirements.md) say what is built. [The story](docs/story.md) tells everything, the ending too: read it after playing.

## Credits
Voices: made with Piper from recordings by Google ([openslr.org/65](https://openslr.org/65/), CC BY-SA 4.0) and from the VCTK recordings of the University of Edinburgh (CC BY 4.0). Everything else is our own or free to use: see [the full list](assets/CREDITS.md).

## Licence
Copyright (c) 2026 Ameerkhan Rafiq. All rights reserved. You may download the game and play it for free. You may not sell it, publish it somewhere else, or use its story, code or art in another work: see [LICENSE](LICENSE).
