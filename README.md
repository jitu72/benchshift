# Benchshift

Benchshift is an offline 3D PC building and repair simulator built with Godot 4.8.

## Run

```bash
../Godot_v4.8-stable_linux.x86_64 --path game
```

## Test

```bash
../Godot_v4.8-stable_linux.x86_64 --headless --path game --import
../Godot_v4.8-stable_linux.x86_64 --headless --path game --script res://tests/run_all.gd
```

## Controls

- Left click: select, confirm or activate controls
- Right drag: orbit
- F: focus
- R: reset view
- Esc: cancel
- Ctrl+Z: undo
- F: focus camera
- R: reset camera
- Wheel: zoom

For a first repair, open the panel, connect the PCIe8 lead, close the panel, restore mains and run Arena.