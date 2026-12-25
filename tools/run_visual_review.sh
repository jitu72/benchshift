#!/usr/bin/env bash
set -euo pipefail

mkdir -p docs/visual_review/before docs/visual_review/after docs/visual_review/comparisons
GODOT="${GODOT:-../Godot_v4.8-stable_linux.x86_64}"
"$GODOT" --headless --path game --script res://tests/visual_capture.gd
python3 tools/compare_visuals.py \
  BENCHSHIFT_GAMEPLAY.png \
  docs/visual_review/before/gameplay_1080p.png \
  docs/visual_review/comparisons/gameplay_before.png
