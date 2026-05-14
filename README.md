# Polyscope + Python + Nix Demo

Tiny example showing how to run a Python Polyscope demo from a Nix dev shell, without using a virtualenv.

## Requirements

- Either:
    - Nix with flakes enabled (easiest)
    - or use a python .venv with polyscope and numpy, and install all the cpp deps locally (e.g., libX11, etc)
- Linux with OpenGL support

## Enter the dev shell

```bash
nix develop
```

The flake provides:

- Python 3.13
- NumPy
- Polyscope
- the runtime libraries needed for Polyscope/OpenGL on NixOS

## Run the demo

```bash
python run.py
```

This should open the Polyscope UI with:

- a random point cloud
- a wavy surface mesh
- a scalar quantity on vertices
- a vector quantity on faces

## Files

```text
.
├── flake.nix   # Nix dev shell and packaged Polyscope wheel
├── run.py      # runnable Polyscope example
└── README.md
```

## Notes

Polyscope is packaged directly from its PyPI wheel inside `flake.nix`, so if you are using nix, no `.venv` or `pip install` step is needed.

If the PyPI wheel hash changes or you update the Polyscope version, run:

```bash
nix develop
```

Nix may fail with a hash mismatch and print the correct `sha256-...` value. Copy that value into the `hash = "...";` field in `flake.nix`.
