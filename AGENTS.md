# thanjavur-2002: project rules

A cozy, nostalgic third-person 3D game set in Thanjavur, Tamil Nadu, in 2002, seen by a 10-year-old boy. For macOS and Windows (Steam).

## Test
Everything, without a window: `python3 -m unittest discover tests && python3 run.py test`

Pictures and frame rate, in a window that closes by itself: `python3 run.py shot` (saved in `build/`).

## Limits of this Mac
- Always start Godot through `run.py`. It stops the game before the whole Mac uses 25 GB of memory. Never raise its limits without asking.
- Disk space is short. Ask before downloading anything over 100 MB. Asset packs and zips stay outside the project.

## Code
- Godot 4.8, strongly typed GDScript, Forward+ renderer.
- Small, separate systems that talk through signals. Autoloads go in `autoloads/`: `TimeManager` and `Festivals` now, `QuestManager` and `EventBus` when they are first needed.
- `PascalCase` for scenes, classes and nodes. `snake_case` for variables, functions and files.
- One system at a time. Summarise a change to several files and wait for my yes before writing it.

## Folders
- `scenes/player/`: the boy and the camera. `scenes/world/`: lane, houses, props. `assets/`: model, textures, materials.
- `tools/`: scripts that make assets. Change the script and run it again; do not edit its result.
- Every new asset gets a row in `assets/CREDITS.md`. Only CC0 or our own work.
- `scenes/ui/`: text on the screen. Later, with its first file: `scenes/npcs/`.
- Commit the `.uid` files that Godot makes next to scripts.

## Look
- Soft and stylised, like an animated film ("Kena: Bridge of Spirits"). Warm colours, no hard black shadows, no realism.
- SDFGI bounce light, soft glow, volumetric haze, ACES tonemap. Roughness of walls, wood and clothes 0.65 to 0.85.
- Every new surface uses `Materials` (one shader with noise, bumps, roughness and rim light), never a plain colour.
- Measure with `run.py shot` after every addition: the slowest 1% of frames stays under 16.7 ms.
- Grey boxes first, then detail as in Home Lane: `TownHouse`, `OldNeem`, `StreetDetails`. CC0 models where they fit, and our own Tamil and English signboards.

## World
- No straight grid: gentle bends, one or two floors with flat terraces, pastel walls, no two equal neighbours.
- Every street has a tall landmark in sight: *gopuram*, banyan, water tank or bakery sign.
- Built: Home Lane, and the festival street with mosque and church. Later: Bazaar Street, Temple Stretch, Main Road Edge.
- Shop names are invented: *Mumbai Sweets*, *Dhivya Cakes*, *Metre Shop*.

## Documents
- `docs/requirements.md`: what the game must do, per milestone
- `docs/architecture.md`: scenes, scripts and how they work together
- `docs/decisions.md`: choices and why
- `docs/test-cases.md`: how each requirement is checked
- `docs/risks.md`: risks and open questions
