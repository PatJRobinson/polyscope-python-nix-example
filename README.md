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

## Troubleshooting (Ubuntu / non-NixOS)

If you are running this on Ubuntu or another non-NixOS Linux distro, you may encounter OpenGL/GLX issues even if the Nix shell starts correctly.

Example error:

```bash
[polyscope] GLFW emitted error: GLX: No GLXFBConfigs returned
[polyscope] GLFW emitted error: GLX: Failed to find a suitable GLXFBConfig
Segmentation fault (core dumped)
```

### Cause

This flake includes the required runtime libraries for **NixOS**, but on Ubuntu/non-NixOS systems, Nix applications may not automatically access the host machine’s GPU/OpenGL drivers.

Even if OpenGL works normally on the host system (e.g. `glxgears` runs), Polyscope inside the Nix shell may fail because GLFW cannot find a valid GLX framebuffer configuration.

### Fix

#### 1. Ensure you are using X11 instead of Wayland

Check:

```bash
echo $XDG_SESSION_TYPE
```

If it shows:

```bash
wayland
```

Log out and select:

**Ubuntu on Xorg**

Then confirm:

```bash
echo $XDG_SESSION_TYPE
```

returns:

```bash
x11
```

#### 2. Verify OpenGL works on the host system

Install test tools:

```bash
sudo apt install mesa-utils
```

Run:

```bash
glxgears
```

If the gears window appears, your GPU/OpenGL setup is working correctly.

#### 3. Use nixGL

Launch the dev shell via nixGL:

```bash
nix run --impure github:nix-community/nixGL -- nix develop --impure
```

Then run:

```bash
python run.py
```

This allows the Nix environment to access the host system’s graphics drivers correctly.

## Notes

Polyscope is packaged directly from its PyPI wheel inside `flake.nix`, so if you are using nix, no `.venv` or `pip install` step is needed.

If the PyPI wheel hash changes or you update the Polyscope version, run:

```bash
nix develop
```

Nix may fail with a hash mismatch and print the correct `sha256-...` value. Copy that value into the `hash = "...";` field in `flake.nix`.