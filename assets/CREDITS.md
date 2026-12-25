# Where the assets come from

Everything here may be used in a game that is sold. CC0 means that no permission or credit is needed.

| File | Source | Licence |
|---|---|---|
| `characters/*.glb` | The ten people, made by `tools/make_people.py` from the body, skeleton and shape files of [MakeHuman](https://github.com/makehumancommunity/makehuman) | CC0 |
| `textures/plaster_painted_color.jpg`, `plaster_normal.jpg` | [Painted Plaster Wall](https://polyhaven.com/a/painted_plaster_wall), Poly Haven | CC0 |
| `textures/earth_*.jpg` | [Dirt Floor](https://polyhaven.com/a/dirt_floor), Poly Haven | CC0 |
| `textures/gravel_color.jpg` | [Sandy Gravel 02](https://polyhaven.com/a/sandy_gravel_02), Poly Haven | CC0 |
| `textures/wood_*.jpg` | [Old Planks 02](https://polyhaven.com/a/old_planks_02), Poly Haven | CC0 |
| `textures/bark_*.jpg` | [Chinese Hackberry Bark](https://polyhaven.com/a/chinese_hackberry_bark), Poly Haven | CC0 |
| `textures/neem_leaves.png`, `kolam.png`, `noise.png` | Drawn by `tools/make_textures.py` | Ours |
| `materials/` | Written for this game | Ours |
| `sounds/*.wav` | Calculated by `tools/make_sounds.py`, the music too | Ours |
| `sounds/call_to_prayer.ogg` | [Oración Al-Azzan](https://commons.wikimedia.org/wiki/File:Oraci%C3%B3n_Al-Azzan.ogg), recorded in 2018 by its uploader, who gives up all rights | Public domain |

Fonts are not in the game: it uses those of the computer (`scenes/ui/paper.gd`).

## Make the people again
Put these files from `makehuman/data` of the MakeHuman repository in one folder and run `python3 tools/make_people.py <folder> [name ...]`:
`3dobjs/base.obj`, `rigs/default.mhskel`, `rigs/default_weights.mhw`, and every `.target` file that the script names in its shapes (under `targets/`).
