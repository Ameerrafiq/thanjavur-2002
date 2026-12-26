# thanjavur-2002: project rules

A nostalgic third-person 3D mystery set in Thanjavur, Tamil Nadu, in 2002, seen by Arjun, 16. For players of 16 and older; murders happen, but blood is never shown. For macOS and Windows (Steam).

## Test
Everything, without a window, in about a minute: `python3 -m unittest discover tests && python3 run.py test`

Pictures and frame rate, in a window that closes by itself: `python3 run.py shot` (saved in `build/`).

## Limits of this Mac
- Always start Godot through `run.py`. It stops the game when less than 4 GB of the Mac's memory is still available. Never raise its limits without asking.
- Disk space is short. Ask before downloading anything over 100 MB. Asset packs and zips stay outside the project.

## Code
- Godot 4.8, strongly typed GDScript, Forward+ renderer.
- Small, separate systems that talk through signals. Autoloads go in `autoloads/`: `TimeManager`, `Festivals`, `QuestManager`, `Settings`, `Pocket` and `EventBus`. A sound is asked for with `EventBus.play(name, place)`.
- `PascalCase` for scenes, classes and nodes. `snake_case` for variables, functions and files.
- One system at a time. Summarise a change to several files and wait for my yes before writing it.

## Folders
- `scenes/player/`: the boy, the camera and [E]. `scenes/npcs/`: people and what they say. `scenes/ui/`: everything drawn on the screen.
- `scenes/world/`: streets, houses, props, light and sound. `scenes/world/story/`: the evening, the shop, the terrace, the motorbike. `assets/`: people, textures, materials, sounds.
- `tools/`: scripts that make assets. Change the script and run it again; do not edit its result.
- Every new asset gets a row in `assets/CREDITS.md`. Only CC0 or our own work.
- Commit the `.uid` files that Godot makes next to scripts.

## Look
- Soft and stylised, like an animated film ("Kena: Bridge of Spirits"). Warm colours, no hard black shadows, no realism.
- SDFGI bounce light, soft glow, volumetric haze, ACES tonemap. Roughness of walls, wood and clothes 0.65 to 0.85.
- At night no shadow is quite black (`night_glow` in `look.gdshaderinc`).
- Every new surface uses `Materials` (one shader with noise, bumps, roughness and rim light), never a plain colour.
- Measure with `run.py shot` after every addition: the slowest 1% of frames stays under 16.7 ms.
- Grey boxes first, then detail as in Home Lane: `TownHouse`, `StreetTree`, `StreetDetails`. CC0 models where they fit, and our own Tamil and English signboards.

## World
- No straight grid: gentle bends, one or two floors with flat terraces, no two equal neighbours. Walls are painted: pastel, or sky blue, pink, violet and ochre.
- Every street has a tall landmark in sight: *gopuram*, banyan, water tank or bakery sign.
- Built, in a ring: Home Lane, temple street with tank, Bazaar Street, main road, alley, and the festival street with mosque and church. A new street extends `Street`, and gets its lines in `_in_town` of the tests.
- Shop names are invented: *Mumbai Sweets*, *Dhivya Cakes*, *Metre Shop*.

## Documents
- `docs/requirements.md`: what the game must do, per milestone
- `docs/story.md`: the story, approved
- `docs/architecture.md`: scenes, scripts and how they work together
- `docs/decisions.md`: choices and why
- `docs/test-cases.md`: how each requirement is checked
- `docs/risks.md`: risks and open questions
