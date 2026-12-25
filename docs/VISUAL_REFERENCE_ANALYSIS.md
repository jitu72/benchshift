# Visual Reference Analysis

## Primary authority

`BENCHSHIFT_GAMEPLAY.png` is the visual authority for the Mission 02 / After Class scene.

## Scene composition

- The 1920x1080 concept render uses a warm evening workshop interior.
- The open graphite tower is the center of the shot and occupies roughly 55-60% of frame width and 68-72% of frame height.
- The open side faces the camera from a mild three-quarter angle. The front/right ventilation panel remains visible.
- The camera is slightly above motherboard center and produces modest perspective; the horizon remains level.
- The 320 px right objective drawer occupies the far right edge.
- The 128 px bottom inventory tray spans the lower left and is visually separate from the main 3D viewport.
- The reference uses no wide-angle distortion or a close-up crop.

## Hardware silhouette

- The tower has a thick steel frame, dark powder-coated side rails, visible screws, a PSU shroud, and a perforated front.
- The motherboard is a detailed horizontal board with a green-teal PCB, CPU socket area, two RAM slots, heatsinks, capacitors and visible traces.
- The CPU cooler is a large tower fin stack with a pale/metallic top, one front fan and dark mounting hardware.
- The GPU is a dual-fan, dark graphite card with an exposed bracket, a long shroud and an `Arclet S` label.
- The RAM ghost is a narrow cyan/green highlighted module above B2, with a short cyan connector line and dark tooltip.
- Cables are thick, bundled and braided. They route from the PSU region toward the GPU and motherboard without crossing sockets.

## Workshop environment

- Warm plywood bench in the foreground with a charcoal repair mat and square-grid surface.
- An orange/black screwdriver lies on the mat in the lower-left foreground.
- A shallow screw tray sits near the lower-left edge.
- A warm articulated desk lamp enters from upper-left and creates a strong top-left key.
- A plant is visible on the left of the bench.
- The rear wall contains dim storage drawers and shelving; cool blue window light enters through blinds.
- The rear display is mostly dark, with a subtle diagnostic grid.

## Lighting and materials

- Main warm key: approximately 3000-4000K at upper-left.
- Cool fill/environment: approximately 6500-9000K through the workshop window.
- Case surfaces: matte graphite/powder-coated steel with restrained metal highlights.
- PCB: dark teal/green with copper and ivory details.
- Metal: brushed aluminum, copper contacts and steel fasteners.
- Wood: warm medium-brown with visible grain and modest roughness.
- Textures are present but restrained; no mirror-like plastic or heavy bloom.

## Interface

- Top bar is 56 px at 1080p, dark, with cyan Benchshift logo, mission name, power state and remaining credits.
- Right panel is approximately 320 px, dark charcoal, rounded, and contains mission objectives, baseline rows and a hint card.
- Bottom tray is approximately 128 px and contains the Parts tray label, selected Reed 8 card, empty slots and keyboard hints.
- Primary text is nearly white, secondary text is pale blue-gray, cyan is used for selection and the action bar has green/amber states.
- Typography is compact, legible and tabular in diagnostic values.

## Mandatory implementation targets

1. Replace the flat case and board boxes with dimensional procedural models.
2. Add a three-quarter reference camera preset with full PC composition and 40 degree vertical FOV.
3. Build a warm/cool lit workshop with bench mat, lamp, plant, shelves, blinds and tools.
4. Rebuild the Mission 02 HUD as responsive native controls.
5. Reconstruct the RAM B2 ghost, valid outline, tooltip and cyan cable-like connector line.
6. Add detailed reusable fan, heatsink, GPU, RAM and PSU geometry.
7. Preserve every Session, Catalog and domain command unchanged where possible.
8. Add a deterministic visual capture scene and export-safe screenshot workflow.
