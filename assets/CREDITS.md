# Where the assets come from

Everything here may be used in a game that is sold. CC0 means that no permission or credit is needed.

| File | Source | Licence |
|---|---|---|
| `characters/boy.glb` | Made by `tools/make_boy.py` from the body, skeleton and shape files of [MakeHuman](https://github.com/makehumancommunity/makehuman) | CC0 |
| `textures/plaster_painted_color.jpg`, `plaster_normal.jpg` | [Painted Plaster Wall](https://polyhaven.com/a/painted_plaster_wall), Poly Haven | CC0 |
| `textures/earth_*.jpg` | [Dirt Floor](https://polyhaven.com/a/dirt_floor), Poly Haven | CC0 |
| `textures/gravel_color.jpg` | [Sandy Gravel 02](https://polyhaven.com/a/sandy_gravel_02), Poly Haven | CC0 |
| `textures/wood_*.jpg` | [Old Planks 02](https://polyhaven.com/a/old_planks_02), Poly Haven | CC0 |
| `textures/bark_*.jpg` | [Chinese Hackberry Bark](https://polyhaven.com/a/chinese_hackberry_bark), Poly Haven | CC0 |
| `textures/neem_leaves.png`, `kolam.png`, `noise.png` | Drawn by `tools/make_textures.py` | Ours |
| `materials/` | Written for this game | Ours |

## Make the boy again
Put these files from `makehuman/data` of the MakeHuman repository in one folder and run `python3 tools/make_boy.py <folder>`:
`3dobjs/base.obj`, `rigs/default.mhskel`, `rigs/default_weights.mhw`, the targets named in `TARGETS` at the top of the script, and
`targets/mouth/mouth-upperlip-volume-incr.target` and `mouth-lowerlip-volume-incr.target`.
