#!/usr/bin/env python3
"""Generate a side-by-side reference/current comparison and simple diagnostics."""

import json
import sys
from pathlib import Path

try:
    import numpy as np
    from PIL import Image, ImageChops, ImageEnhance
except Exception as exc:
    print(f"Pillow/NumPy unavailable: {exc}")
    raise SystemExit(2)


def resize_for_compare(image: Image.Image, size=(960, 540)) -> Image.Image:
    return image.convert("RGB").resize(size, Image.Resampling.LANCZOS)


def main() -> int:
    if len(sys.argv) < 3:
        print("Usage: compare_visuals.py REFERENCE CURRENT [OUTPUT]")
        return 2
    reference_path = Path(sys.argv[1])
    current_path = Path(sys.argv[2])
    output_path = Path(sys.argv[3]) if len(sys.argv) > 3 else Path(
        "docs/visual_review/comparisons/gameplay_before.png"
    )
    heatmap_path = output_path.with_name(output_path.stem + "_heatmap.png")
    report_path = output_path.with_suffix(".json")

    reference = Image.open(reference_path)
    current = Image.open(current_path)
    ref = resize_for_compare(reference)
    cur = resize_for_compare(current)
    side = Image.new("RGB", (1920, 540))
    side.paste(ref, (0, 0))
    side.paste(cur, (960, 0))
    output_path.parent.mkdir(parents=True, exist_ok=True)
    side.save(output_path)

    a = np.asarray(ref).astype(np.float32)
    b = np.asarray(cur).astype(np.float32)
    delta = np.abs(a - b)
    mean_delta = float(delta.mean())
    heat = np.clip(delta * 2.5, 0, 255).astype(np.uint8)
    Image.fromarray(heat, "RGB").save(heatmap_path)

    report = {
        "reference": str(reference_path),
        "current": str(current_path),
        "reference_size": list(reference.size),
        "current_size": list(current.size),
        "comparison_size": [1920, 540],
        "mean_rgb_difference": round(mean_delta, 3),
        "pixel_similarity_is_diagnostic_only": True,
    }
    report_path.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
