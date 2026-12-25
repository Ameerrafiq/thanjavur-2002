# Design decisions

## D1: Home Lane first, before time and story
- Date: 2026-12-25
- Why: if walking does not feel good, nothing built on top of it will.
- Other options: all of phase 1 at once.
- Cost: the first version has little to do.

## D2: A guard outside the game watches the memory
- Date: 2026-12-25
- Why: the Mac matters more than the game. The promise is 25 GB for the whole Mac, so it stops at 22 GB to leave room to react. A guard outside still works when the game hangs.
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
