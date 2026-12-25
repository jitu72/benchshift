# Project Context

## Toolchain
- Engine: Godot 4.8 stable (6b1d9928d)
- Project: `game/project.godot`
- Renderer: Compatibility
- Repository: `jitu72/benchshift`

## Current milestone
M1–M7 implementation in progress; core code and desktop exports exist, with visual/hardware profiling pending.

## Working features
- Main menu, career/free-build routing
- Primitive 3D workshop with bench, case, board, GPU and side panel
- Authoritative session revision and build revision
- PCIe8 connection command and state
- Deterministic 203 W / 66 Arena reference simulation
- Local JSON save
- Six-job career rule table with unlock and payout definitions
- Catalog coverage for all 15 MVP and release parts
- Pure assembly and wiring compatibility rules
- 20-tick deterministic traces and fast-forward parity
- Six-job goal and payout rules
- Dual-generation save recovery and sandbox cloning helpers
- Career inbox with six selectable briefs
- Unified Session → AssemblyRules/WiringRules command validation
- Live report panel for draw, score, temperature and status
- Persistent settings screen with mute, UI scale and reduced-motion values
- Receipt history, settled run IDs, baseline reports and ordered startup fault priority
- Receipt overlay and keyboard undo/camera controls
- Ray picking proxies and right-drag/middle-drag camera navigation
- Automatic settlement save and profile/build restoration on workshop startup
- Headless regression runner

## Test commands
```bash
./Godot_v4.8-stable_linux.x86_64 --headless --path game --import
./Godot_v4.8-stable_linux.x86_64 --headless --path game --script res://tests/run_all.gd
```

## Actual outcomes
- Godot 4.8 project import: pass
- Headless regression suite: pass, 0 failures (including six-job replay fixtures)
- Interactive headless smoke launch: pass
- Linux export: pass at `dist/linux/Benchshift.x86_64`
- Windows export: pass at `dist/windows/Benchshift.exe`
- Linux export launch: pass with `--headless --quit`
- Windows executable launch and real visual review remain pending on this Linux host
- Remaining limitations: modeled assembly is represented as a valid command/state loop with primitive meshes; final Blender-authored GLBs and hardware profiling remain pending.
- Visual capture script exists, but Xvfb/Blender visual tooling is unavailable on this host.

## Next executable task
Pending: final visual review with a virtual display or graphical host, Blender-authored asset replacement, real Windows/Linux hardware smoke tests, and low/standard profiling.

## Latest delivery
- Source commit: df65b4f

## Visual overhaul
- Branch: feature/visual-overhaul
- Reference authority: BENCHSHIFT_GAMEPLAY.png
- Current pass: procedural case, board, GPU, cooler, RAM preview, workstation props and reference HUD in implementation
- Rendered visual baseline: pending (headless rendering has no usable viewport texture; Xvfb unavailable without elevated privileges)
- Verified feature commit: 7a7d11e33b9290dbeeca5442d9e2de245e4f4634
