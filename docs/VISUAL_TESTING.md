# Visual Testing

## Deterministic capture

The visual workflow loads the Mission 02 state, opens the case, restores a powered-off/unplugged state,
selects Reed 8, and activates a B2 preview.

```bash
mkdir -p docs/visual_review/before docs/visual_review/after docs/visual_review/comparisons
./Godot_v4.8-stable_linux.x86_64 --headless --path game --script res://tests/visual_capture.gd
python3 tools/compare_visuals.py \
  BENCHSHIFT_GAMEPLAY.png \
  docs/visual_review/before/gameplay_1080p.png \
  docs/visual_review/comparisons/gameplay_before.png
```

Graphical capture on Fedora:

```bash
./Godot_v4.8-stable_linux.x86_64 --path game --script res://tests/visual_capture.gd
```

## Verification rule

The capture workflow is not treated as visual proof until the generated image is opened and evaluated.
Pixel similarity metrics are supporting diagnostics only.

## Current host limitation

This host has Blender but no Xvfb and no elevated package installation rights, so the dedicated capture script
cannot produce a real headless viewport texture here. It is ready for graphical Fedora execution; no screenshot
was claimed to have been visually inspected.
