# Sculpting a body from a painting, for nothing
The open TripoSG weights (MIT, from Hugging Face `VAST-AI/TripoSG`), run on the processor alone; the model code comes from
`VAST-AI/MIDI-3D` on Hugging Face (its transformer with the second cross-attention set to False, so the TripoSG weights load).
Weights go in `w/`, code in `code/`, a venv with torch (cpu), diffusers, transformers, scikit-image, trimesh, embreex in `venv/`;
none of it is in the repo. A figure of 50 steps takes 6 to 10 minutes (bfloat16 with AMX), its mesh about 3.

1. `prep2.py` cuts the figure onto white, and a closer cut of its bust (`crops.json` keeps where).
2. `run.py <picture> <name> 50 <seed>` -> `<name>.pt`; `mesh.py <name> 9 [smooth] [out]` -> `.ply`. Never two at once.
3. `../fuse.py <body> <bust> crops.json fused.ply`: the bust set into the body as one field of distance.
4. `fit.py <ply> <living picture> <out>`: where each point lies on the picture; then `../finish_body.py`, `../glb.py`, `../finish_arm.py`,
   `../build_stage.py`. `look.py` shows a mesh from a few sides.
