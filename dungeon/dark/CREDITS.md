# Credits of the dark look
The pixel textures in `tex/` are painted by `tools/skins.py`. Grain and stains of some of them come from these photographs, all from Poly Haven under CC0 1.0 (licence read on https://polyhaven.com/license, 26.12.2026: any use, no attribution needed; named here all the same). Only the small derived textures are shipped, never the photographs. All colours are our own ramps.

| photo | by | used for |
|---|---|---|
| [Rock Pitted Mossy](https://polyhaven.com/a/rock_pitted_mossy) | Dimitrios Savva, Rico Cilliers | stone, wet stone |
| [Worn Mossy Plasterwall](https://polyhaven.com/a/worn_mossy_plasterwall) | Amal Kumar | stone |
| [Metal Plate 02](https://polyhaven.com/a/metal_plate_02) | Rob Tuytel | iron |
| [Rusty Metal 04](https://polyhaven.com/a/rusty_metal_04) | Amal Kumar | rust |
| [Rusty Metal 02](https://polyhaven.com/a/rusty_metal_02) | Rob Tuytel | rust |
| [Bark Willow](https://polyhaven.com/a/bark_willow) | Dario Barresi, Dimitrios Savva | wood |
| [Medieval Wood](https://polyhaven.com/a/medieval_wood) | Rob Tuytel | wood |
| [Mossy Rock](https://polyhaven.com/a/mossy_rock) | Rob Tuytel | moss |

To paint them again: put `<name>_diff.img` (1k colour) of each and `rock_pitted_mossy_disp.img` (1k displacement) into one folder, then `python3 -I dark/tools/skins.py <folder> dark/tex`. Everything else (gold, leather, cloth, bone, flesh, wax, hair, ember, eye light, all sculpture, all architecture, the sky, the fire) is made by code.
