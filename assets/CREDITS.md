# Where the assets come from

"Ours" means that it belongs to the author of the game: see [LICENSE](../LICENSE). The parts of others may be used in a game that is sold. CC0 means that no permission or credit is needed. The voices are the exception: they need the credit below, also inside the game when it is published.

| File | Source | Licence |
|---|---|---|
| `characters/*.glb` | The ten people, made by `tools/make_people.py` from the body, skeleton and shape files of [MakeHuman](https://github.com/makehumancommunity/makehuman) | CC0 |
| `textures/plaster_painted_color.jpg`, `plaster_normal.jpg` | [Painted Plaster Wall](https://polyhaven.com/a/painted_plaster_wall), Poly Haven | CC0 |
| `textures/earth_*.jpg` | [Dirt Floor](https://polyhaven.com/a/dirt_floor), Poly Haven | CC0 |
| `textures/gravel_color.jpg` | [Sandy Gravel 02](https://polyhaven.com/a/sandy_gravel_02), Poly Haven | CC0 |
| `textures/wood_*.jpg` | [Old Planks 02](https://polyhaven.com/a/old_planks_02), Poly Haven | CC0 |
| `textures/bark_*.jpg` | [Chinese Hackberry Bark](https://polyhaven.com/a/chinese_hackberry_bark), Poly Haven | CC0 |
| `textures/stone_*.jpg` | [Large Sandstone Blocks 01](https://polyhaven.com/a/large_sandstone_blocks_01), Poly Haven | CC0 |
| `textures/tile_*.jpg` | [Sandstone Cracks](https://polyhaven.com/a/sandstone_cracks), Poly Haven | CC0 |
| `textures/asphalt_*.jpg` | [Asphalt 02](https://polyhaven.com/a/asphalt_02), Poly Haven | CC0 |
| `textures/neem_leaves.png`, `kolam.png`, `noise.png` | Drawn by `tools/make_textures.py` | Ours |
| `materials/` | Written for this game | Ours |
| `sounds/*.wav` | Calculated by `tools/make_sounds.py`, the music too | Ours |
| `sounds/call_to_prayer.ogg` | [Oración Al-Azzan](https://commons.wikimedia.org/wiki/File:Oraci%C3%B3n_Al-Azzan.ogg), recorded in 2018 by its uploader, who gives up all rights | Public domain |
| `voices/lines.json` | The words, written for this game | Ours |
| `voices/ta/*.res` | Spoken by the computer with [Piper](https://huggingface.co/rhasspy/piper-voices) voice `ta_IN-google-medium`, made from [recordings of 40 Tamil speakers](https://openslr.org/65/) by Google | Recordings CC BY-SA 4.0: credit, and share changed recordings in the same way |
| `voices/en/*.res` | Spoken by the computer with Piper voice `en_GB-vctk-medium`, speakers p248, p251 and p376, made from the [VCTK recordings](https://datashare.ed.ac.uk/handle/10283/3443) of the University of Edinburgh | Recordings CC BY 4.0: credit |
| The faces in `voices/` | Calculated by [Audio2Face-3D-v2.3-Mark](https://huggingface.co/nvidia/Audio2Face-3D-v2.3-Mark) of NVIDIA. The model itself is not in the game | NVIDIA Open Model License: results are ours |

Fonts are not in the game: it uses those of the computer (`scenes/ui/paper.gd`).

## Make the people again
Put these files from `makehuman/data` of the MakeHuman repository in one folder and run `python3 tools/make_people.py <folder> [name ...]`:
`3dobjs/base.obj`, `rigs/default.mhskel`, `rigs/default_weights.mhw`, and every `.target` file that the script names in its shapes (under `targets/`).

## Make the voices again
After a change in `assets/voices/lines.json`. `<voices>` is a folder outside the project with three parts:
- `piper/`: both voices above, `.onnx` and `.onnx.json` each
- `a2f/`: all files of the Audio2Face model above
- `env/`: `python3 -m venv env && env/bin/pip install piper-tts==1.9.2 onnxruntime==1.19.2`

1. `<voices>/env/bin/python3 tools/make_voices.py <voices>` speaks the new lines and calculates their faces.
2. `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/pack_voices.gd -- <voices>` puts them in `assets/voices/`.
