# Design decisions

## D1: Home Lane first, before time and story
- Date: 2026-12-25
- Why: if walking does not feel good, nothing built on top of it will.
- Other options: all of phase 1 at once.
- Cost: the first version has little to do.

## D2: A guard outside the game watches the memory
- Date: 2026-12-25
- Why: the Mac matters more than the game. It stops when less than 4 GB is still available: at 28 GB in use on this Mac of 32 GB. Until 25 December 2026 it stopped at 22 GB; the user widened it. A guard outside still works when the game hangs.
- Other options: a check inside the game, which stops working exactly when it is needed.
- Added the same day: `run.py` first asks Ollama to unload its model. The largest one stays 30 minutes and takes the Mac to 26 GB, so the game would not start. Ollama finishes a running answer first.
- Cost: no guard when the game is started from the Godot editor. macOS only. Asking a large model something while playing closes the game.

## D3: SDFGI at full resolution
- Date: 2026-12-25
- Why: measured on the M6 it stays far above 60 frames per second, and half resolution gave jagged edges in the shade.
- Other options: half resolution, or baked light. Baked light cannot follow a moving sun.
- Cost: slower computers will need a lower setting before a release.

## D4: Houses are built from a few values by a script
- Date: 2026-12-25
- Why: 26 different houses from one small file, each still adjustable in the Inspector.
- Other options: a separate scene per house.
- Cost: real models will replace this script later.

## D5: No autoloads yet
- Date: 2026-12-25
- Why: nothing in milestone 1 needs one, and an empty one is only noise. `TimeManager` comes with milestone 2.
- Other options: empty files for all three now.
- Cost: none.

## D6: The visible walls keep the boy in, without invisible ones
- Date: 2026-12-25
- Why: he can reach 1.2 m from a porch and the walls are 1.5 m high. A test sprints and jumps against them in every direction.
- Other options: an invisible barrier, which was built and then removed because it changed nothing.
- Cost: a higher jump or a new thing to climb on needs that test again.

## D7: The mouse is only taken after a click
- Date: 2026-12-25
- Why: starting the game or a test never grabs the mouse by surprise.
- Other options: take it at the start, as most games do.
- Cost: one extra click.

## D8: Kena-like style with real Thanjavur detail, not photorealism
- Date: 2026-12-25
- Why: grey boxes did not feel like a game or like the town. A warm, stylised look with true details fits the memory and the Mac.
- Other options: photorealism as in Google Earth. Far more work, heavier, and its images may not be used in a game that is sold.
- Cost: every kind of detail must be made once.

## D9: Houses, tree and objects are built by scripts, without Blender
- Date: 2026-12-25
- Why: nothing to install, a few kilobytes per house, and each house stays adjustable in the Inspector.
- Other options: ready-made models. I found none of a Tamil street house that is free to sell.
- Cost: carved or very organic shapes are hard this way. Blender stays possible later.

## D10: The boy is made from MakeHuman data by a script
- Date: 2026-12-25
- Why: a real child body with a skeleton, CC0, with our own clothes, hair and movements. Skin under the clothes is not in the file.
- Other options: free character packs (adults or knights), or buying a model.
- Cost: the face is simple, and the fingers do not move.

## D11: Detail one corner first
- Date: 2026-12-25
- Why: cheap to change while I decide whether I like it.
- Other options: the whole lane at once.
- Cost: for a while the corner and the grey boxes did not match.
- After that: I approved the corner, and the whole lane has the same detail.

## D12: One house script with choices, instead of a script per kind of house
- Date: 2026-12-25
- Why: three kinds of pillars, three parapets, two porches, and colours give every house its own look with one file to keep right.
- Other options: a separate model per house.
- Cost: all houses share the same doors and windows.

## D13: What is far away or out of sight is not drawn
- Date: 2026-12-25
- Why: grass, stones and small objects disappear beyond 40 to 60 m, and yard trees throw no shadow. With the shadows, the whole lane ran at 89 frames per second; without them at 96.
- Other options: simpler shadows everywhere, which look grainy.
- Cost: a yard tree that comes into full view later needs its shadow back.

## D14: One surface shader with noise, instead of plain colours
- Date: 2026-12-25
- Why: flat colours and clean edges made everything look like blocks. One shader gives wood, clay, metal and stone uneven colour and roughness, small bumps, worn edges and rim light. The noise is calculated, so it needs no pictures and no disk space.
- Other options: painted textures per object (hours of work each), or bought models.
- Cost: a little more work for the graphics chip per pixel.

## D15: The mirror in the water is a second camera
- Date: 2026-12-25
- Why: Godot has no planar reflection of its own, and its screen-space one loses everything outside the picture. The second camera draws at half size, without bounce light and fog, and only when the pool is near and in sight.
- Other options: a reflection probe, which is wrong for a flat pool.
- Cost: the mirror shows the town without bounce light, so it is a bit plainer.

## D16: One lamp is both sun and moon
- Date: 2026-12-25
- Why: a second light with shadows would cost as much as the first. At dusk it fades out, turns, and comes back as the moon.
- Other options: two lights.
- Cost: for about a minute of the evening nothing throws a shadow.

## D17: Festivals are a choice (F), not a calendar
- Date: 2026-12-25
- Why: in 2002 Deepavali was on 4 November, Ramadan began about two days later and Christmas followed, so they belong to one season. A key shows each at once. The story can choose later.
- Other options: a date that runs. That comes with the story.
- Cost: none.

## D18: The mosque faces east and the church faces west
- Date: 2026-12-25
- Why: in Thanjavur people pray towards the west, so the hall opens to the east. Old churches have the altar in the east. The sun sets behind Home Lane, so the church front gets the last light and the mosque stands against the sunset.
- Other options: both towards the street.
- Cost: from the street you see the side of the mosque first.

## D19: Smooth edges with SMAA, bounce light at half size
- Date: 2026-12-25
- Why: the new look brought the slowest 1% of frames to 18 to 19 ms. Every effect was measured by switching it off. This change saves most and shows least: 15 to 16.4 ms, with all effects on.
- Other options: a shorter shadow range or fewer shadow steps (measured: no gain), or leaving out an effect.
- Cost: thin lines far away shimmer a little more than with MSAA.

## D20: The upscaler is switched on by the town, not in the project settings
- Date: 2026-12-25
- Why: the setting in `project.godot` was never used, so edges stayed jagged. `town.gd` asks for MetalFX on a Mac and FSR 2 elsewhere. The game draws at 72% and the upscaler fills in the rest from earlier frames.
- Other options: drawing at full size, which is too slow with all effects on.
- Cost: something thin that moves fast can leave a faint trail.

## D21: All ten people come from one script and one skeleton
- Date: 2026-12-25
- Why: one walk, one way to sit and one set of clothes shaders fit everybody, and a new neighbour is one line.
- Other options: bought characters, which do not wear a saree or a veshti.
- Cost: they look like a family of dolls, and their fingers do not move. This is the largest difference with Kena.

## D22: The story is one script that reads from top to bottom
- Date: 2026-12-25
- Why: the evening is a fixed row of steps. `evening.gd` tells them in order, and `QuestManager` only knows the step and the bag.
- Other options: a quest system with data files. Useful when there are more stories.
- Cost: a second story needs its own script.

## D23: Crooked walls and big roofs are part of the mesh
- Date: 2026-12-25
- Why: straight edges were the main reason why the street looked like blocks. Every house bends a little, in its own way.
- Other options: more texture detail, which does not change the outline.
- Cost: the boy's own house stays straight, because the terrace stands on it.

## D24: Cheap shadows for trees
- Date: 2026-12-25
- Why: thousands of leaves in the shadow cost 2 to 3 ms per frame. A few simple shapes throw the shadow of a tree, and grass and stones throw none.
- Other options: fewer leaves.
- Cost: the shadow of a tree does not follow each twig.

## D25: Our own sounds, and one recording
- Date: 2026-12-25
- Why: `tools/make_sounds.py` calculates every sound and the music, so nothing has to be downloaded or credited. The call to prayer is a real recording in the public domain: that should not be imitated. While it sounds, bells are silent and the music goes soft.
- Other options: free sound packs, each with its own licence.
- Cost: birds and engine sound a bit artificial. The recording is from Tunisia, not from Thanjavur.

## D26: At night no surface is quite black
- Date: 2026-12-25
- Why: the rule is soft shadows, and people in the shade had no face. Every surface gives a trace of blue light at night, skin a little more, and in a talk a soft lamp stands beside the camera.
- Other options: more lamps, each of which costs time.
- Cost: none measured.

## D27: Trees grow by space colonization
- Date: 2026-12-25
- Why: the old trees were balls of leaves on five bare stumps. Now points of light fill the crown and branches grow towards the nearest ones, so they fork where there is room. A branch is as thick as all its twigs together (Leonardo's rule). Points inside a house are left out, so a tree grows around it and the terrace stays free.
- Other options: a rule that splits every branch in the same way, which was the old one, or bought models.
- Cost: each tree has 1,000 to 1,400 bits of branch, made at the start. The frame rate did not drop, because there are fewer leaves.
- Not true to the calendar: gulmohar and copperpod flower from April to June, and the festivals are in autumn. Chosen for the colour.

## D28: Voices and faces are made once, not while playing
- Date: 2026-12-25
- Why: Piper speaks each line and Audio2Face calculates how the face moves with it. Both run on this Mac when a line changes. The game only plays the result, so it needs no model, no internet and no extra memory.
- Faces: Audio2Face gives 52 face shapes. `make_voices.py` mixes them into the 12 movements that our people have, which come from MakeHuman.
- Voices: children are grown-up speakers played higher and slower. Nobody imitates a known person.
- Exception to "only CC0": the voices need a credit. Look at the Tamil licence (CC BY-SA) again before selling the game.
- Other options: NVIDIA's own voices, which have no Tamil, or voices from a paid service.

## D29: Buildings grow from rules (shape grammar)
- Date: 2026-12-25
- Why: a rule splits a box into smaller boxes with names, such as storey, bay and window, until a part stands there. The tower of the temple, the great stone tower and 23 shops come from a few rules and a table, and no two are equal. Parts that come often, such as figures, bottles and books, are drawn as copies.
- Other options: placing each building by hand, or bought models.

## D30: The ground has a hole, and water is real depth
- Date: 2026-12-25
- Why: you can only look into water when there is something below it. The ground is four pieces around the temple tank. The water shader bends what lies below, takes away light with every metre, and mirrors at a flat angle.
- Cost: the mirror draws the scene a second time, with 0.42 of the pixels, only when somebody is near.

## D31: Inner resolution 66%, three layers of bounce light
- Date: 2026-12-25
- Why: the temple street at night took 19 ms at worst. MetalFX makes the picture full size again. The sun's shadows reach 60 m, and small copies throw none.
- Measured: 19.0 to 16.7 ms at double speed.

## D32: The evening saves itself
- Date: 2026-12-25
- Why: one file outside the project, written after every step of the story and when you leave. "Continue" sets the step up as if you had just reached it, so the file stays small: step, bag, time, festival and place.
- Going to the start menu loads the town again (a few seconds), so nothing half finished stays behind.

## D33: The hall of the haunted house lies 60 m below the town
- Date: 2026-12-25
- Why: inside it must be dark at any hour, and larger than the front allows. A door that fades to black hides the step. The sun leaves out the drawing layer of the hall.

## D34: The past is played, not filmed
- Date: 2026-12-25
- Why: a memory is a list of places, times and words, played by the same people as the town but in gold dust. So a new memory is a few lines of data, and he can walk around in it.
- It stops with the last bite and goes on with the next. That makes food worth finding.

## D35: Real dates
- Date: 2026-12-25
- Why: the story needs days, mornings and "the day before". Day 3 is Sunday 3 November 2002. The festivals follow their dates of that year; F still changes them by hand.

## D36: The test windows leave the keyboard alone
- Date: 2026-12-25
- Why: keys typed in another program ended up in the picture run. The window now takes no input. The walk presses its keys from inside.

## D37: Nobody sees a murder
- Date: 2026-12-25
- Why: the game is for 16 and older, but without blood. Arjun comes too late every time. He finds two glasses of cold tea, a burning torch, a radio that still plays, and the memory stops before anything happens.

## D38: The player finds the habit, not the game
- Date: 2026-12-25
- Why: the four questions in the notebook can only be answered by somebody who listened. The clues are fair: each victim says that his portrait hangs in the window, and the portrait really hangs there on that day.

## D39: One place decides how a step looks
- Date: 2026-12-25
- Why: `Trail._set_up(step)` shows and hides every person and thing. The same call serves the running story and a saved game, so both cannot differ.

## D40: The power cut is one switch
- Date: 2026-12-25
- Why: every lamp, window and tube reads `TimeManager.lamps()` or the shader value `lamps`. Only the moon, and the torch of Arjun, do not.

## D41: The water has its own sun
- Date: 2026-12-25
- Why: the mirror in the tank drew all shadows of the sun or moon a second time. In ripples nobody sees them. A copy of the sun without shadows, on a drawing layer that only the water mirror shows, saves about 2 ms.
- Every other camera skips that layer (`town.gd`).

## D42: The film look does not read the picture
- Date: 2026-12-25
- Why: grain and darker corners are drawn over the finished picture as one thin layer. An effect that reads the picture first would copy it every frame. The first try (grain 0.045, corners 0.30) looked too strong in the pictures; now 0.018 and 0.20.

## D43: Rules for the sides and backs of houses, not for the church and mosque
- Date: 2026-12-25
- Why: from the alley the houses were bare boxes. Rules now give each side storeys, bays, windows, vents and a back door, and skip a wall that another house hides. The church and the mosque already have windows and arches on every side; drawing them again with rules would change nothing that a player sees.
- A finished building forgets its rules (`ShapeGrammar.forget`). Before that, they kept 1 GB of raw data in memory.

## D44: A map on paper, not a small map in the corner
- Date: 2026-12-25
- Why: the player did not know where to go. The line at the top left names places, but a new player does not know them yet. A page drawn by Arjun fits 2002, and it stays closed until it is needed.
- The map is drawn from the real streets, houses and people, so it stays right when the town changes. A new step of the story needs a line in `TownMap.goal_place`.
- When the story asks "Where is he?", only the street is circled. Otherwise the map would solve the search.

## D45: Shapes and colours from photographs of the real town
- Date: 2026-12-26
- Why: the maker of the game took photographs of Thanjavur. They showed what was wrong: the great tower was grey and hidden, the rice was ripe, and there were too few wires and palms.
- The photographs are from 2022 to 2026, so new things in them are left out. They are not part of the project, and no name or number from them is used.
- The great tower stands further to the side than in the real town. So it can be seen from Home Lane, beside the painted gate, and at the end of the bazaar.
- It has its own shader (`great_tower.gdshader`) with thinner haze. In the haze of the streets it nearly disappeared when the sun stood behind it.
- Its lamps read `lamps`, so it goes dark too when the power fails (D40).

## D46: A garden wall takes its colours from the house beside it
- Date: 2026-12-26
- Why: in the photographs a house and its wall belong together. So no table of walls is needed: a house that gets another colour repaints its wall. A stretch without a house takes one of four paints, and the yards of the mosque and the church are white.
- The gates do not open. The collision box of the wall stays whole, so the tests for leaving the town still count.
- The boy's own house keeps its old colour, because the player has to find it again.
- Rain marks are in the plaster shader. Each house has its own amount, as if it was painted in another year.
