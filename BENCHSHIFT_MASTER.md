# Benchshift
## 3D PC building and repair • Master design and engineering specification

**Revision 1.0 · 25 December 2026 · Proposed design · Windows and Linux desktop**

> A customer brings in a PC that goes black during a game. Can you reproduce the fault, fix it within budget and show exactly what changed?

The player runs a small repair bench. Every job ends with a **before-and-after test receipt**. The cheapest successful repair can be more satisfying than a high-end build. A free-build mode uses the same parts, camera and diagnostics without money or job constraints.

**Start here.** Build the missing-power-cable repair in §12 first. It exercises the 3D interaction, electrical rules, customer workflow and save system with only one editable connection. Expand to full assembly once that loop survives a restart.

| Navigate | Implementation question |
|---|---|
| [01 · Inspiration](#01-inspiration) | Which ideas are worth adapting? |
| [02 · Scope](#02-scope) | What ships and what can wait? |
| [03 · Player journey](#03-player-journey) | How does a job work? |
| [04 · Architecture](#04-architecture) | Who owns state and how do systems communicate? |
| [05 · Data contracts](#05-data-contracts) | How do models, parts, jobs and saves relate? |
| [06 · Assembly](#06-assembly) | What can the player install, remove or connect? |
| [07 · Diagnostics](#07-diagnostics) | How does the computer respond? |
| [08 · Career](#08-career) | How are purchases, goals and rewards resolved? |
| [09 · Interface](#09-interface) | How does a player inspect a crowded case? |
| [10 · Assets](#10-assets) | Which tools and assets are free, and what must be made? |
| [11 · Persistence](#11-persistence) | What happens after a crash or update? |
| [12 · Delivery](#12-delivery) | What gets built and tested first? |
| [13 · Verification](#13-verification) | What proves the game is ready? |

## 01 Inspiration

These are design observations from public game descriptions. All hardware names, jobs, screens, art and scoring below are original proposals.

| Game and source | Useful idea | Benchshift adaptation |
|---|---|---|
| [PC Building Simulator · Steam](https://store.steampowered.com/app/621060/PC_Building_Simulator/) | Choosing components and assembling a customized machine | Show fit on the actual case before committing a purchase. A failed fit explains the limiting dimension. |
| [PC Building Simulator 2 · Epic](https://store.epicgames.com/news/pc-building-simulator-2-is-out-now-on-the-epic-games-store) and [developer overview](https://www.pcbuildingsim.com/news/free-demo-for-pc-building-simulator-2) | Career and unrestricted building, workshop progression and linking ordered parts to jobs | Keep a job tray beside the machine. Let players copy a career build into a separate sandbox to try alternatives. |
| [PC Creator · Steam](https://store.steampowered.com/app/1831530/PC_Creator_PC_Building_Simulator/) | Short orders spanning construction, software and repair | Use compact briefs with measurable acceptance tests. The simulated OS is a small diagnostic desktop. |

**Signature interaction.** Run a baseline, pin one symptom, try a change and compare the same workload. A customer who asks for a faster GPU may only need a better cooler. A receipt highlights the affected component and explains the measured effect. Reward an accurate diagnosis and a working machine, regardless of the repair path.

## 02 Scope

| Stage | Playable content | Completion condition |
|---|---|---|
| First playable | One bench, one prebuilt tower, one missing cable, one repair | Load → diagnose → reconnect → boot → deliver → reload with one payment |
| MVP | Guided repair, free build, three authored jobs, 15 part definitions, one case interior, two workloads | Assemble a complete tower from an empty shell, repair and upgrade existing towers, save in either mode |
| First release | Six jobs, repeatable validated variants, two case sizes, quiet and compact builds, receipt history | Every generated request has a proven affordable solution. All release checks pass. |
| Later | Custom paint, decorative cable kits, additional socket families, fan curves, optional localized text | Add only after testing the core loop with new players |

**Boundaries.** One active career job, one sandbox, one local profile. No accounts, backend, paid APIs, real price feeds, real firmware, multiplayer or always-online dependency. Use fictional components and integer credits. Prices, watts and temperatures are game balance values. Do not present the game as hardware certification or a real repair guide.

**Visual direction.** A compact evening workshop with a warm plywood desk, graphite chassis, pale component labels and cyan inspection highlights. Use silhouettes to distinguish the two GPUs and cooler heights. Keep ambient movement away from sockets. Aim for 5–15 minutes per order after the tutorial. Validate that target in playtests.

## 03 Player journey

```mermaid
flowchart TD
    A[Main menu] --> B[Career inbox]
    A --> C[Free build]
    B --> D[Accept one brief]
    D --> E[Record baseline]
    E --> F[Plan parts and cost]
    F --> G[Edit powered-off PC]
    C --> G
    G --> H[Power on and test]
    H --> I{Result}
    I -->|Fault or shortfall| J[Inspect evidence]
    J --> F
    I -->|Sandbox| K[Save blueprint]
    K --> G
    I -->|Goals met| L[Compare receipt]
    L --> M[Deliver and settle]
    M --> B
```

1. **Read the brief.** Show symptoms, mandatory targets, optional bonus, spending cap and payout. Preview the machine without revealing the hidden fault.
2. **Capture evidence.** A failed startup counts as a baseline. For an empty case, record “new build”. Never require a benchmark on a machine that cannot boot.
3. **Plan.** Filter by stock, price and fit. Clicking a candidate previews the part and displays dependencies. A compatible item may still require moving a cable or opening a panel.
4. **Work.** Shut down, disconnect external power, open the side and select the relevant part. The tray lists removed customer items separately from purchases.
5. **Verify.** Reconnect power, run startup checks and launch the requested workload. If it fails, show the first actionable symptom and keep the trace.
6. **Deliver.** Close the case, rerun the final test in the required configuration, compare results and confirm the receipt. Return uninstalled customer items automatically. Save settlement before showing the reward.

**Recovery.** Cancel a drag without moving the original. Undo the last physical change while disconnected. Restart a job from intake after confirmation. Abandoning returns the machine and clears the temporary order balance. Sandbox experiments never alter career stock, money or unlocks.

## 04 Architecture

Use **Godot 4 stable, typed GDScript and the Compatibility renderer** as a starting point for integrated graphics. Pin an exact editor build and matching export templates after the first graphics test. Keep the project runnable offline. Use Git locally and a second copy of source art for backup.

```mermaid
flowchart TD
    UI[HUD and menus] --> CMD[Session command handler]
    PICK[3D picking and camera] --> CMD
    CMD --> R[Assembly and connection rules]
    CMD --> T[Startup and workload simulator]
    CMD --> J[Orders and settlement]
    CAT[Read-only catalog] --> R
    CAT --> T
    CAT --> J
    R --> S[Candidate session state]
    T --> S
    J --> S
    S --> V[Validate and commit]
    V --> DB[Local save slots]
    V --> EV[Committed events]
    EV --> VIEW[Bench and HUD projections]
    EV --> FX[Audio and animation]
```

### Ownership and dependencies

| Module | Owns or computes | Contract |
|---|---|---|
| AppRoot | Boot, settings, routing, active session lifetime | Load catalog → check saves → show menu. Only settings and routing need global access. |
| Catalog | Immutable part definitions, job templates, asset lookup | Validate unique IDs and required anchors. Provide read-only definitions by ID. |
| Session | Single authoritative state and revision number | Serialize commands. Reject stale input. Publish one commit per accepted action. |
| AssemblyRules | Mount occupancy, dependencies, fit and removal | Pure preview and commit checks share the same evaluator. |
| WiringRules | Cable families, port capacity, reach and connectivity | Return a typed connection or a specific fault with endpoint IDs. |
| MachineSim | Power state, startup sequence, traces and results | Read a fixed build snapshot. Produce repeatable results without scene access. |
| CareerRules | Brief, job tray, spending, acceptance and rewards | Evaluate goals from the final build and latest valid test. |
| SaveStore | Version migration, disk writes, fallback and restore | Accept plain records. Return success or a recoverable error. |
| BenchView | Instanced meshes, markers, hit proxies, ghost and cable paths | Reconstruct entirely from the session. Never decide if an installation is legal. |
| HUD and audio | Focus, hints, panels, sounds, accessibility | Consume committed events. Send commands through Session. |

**Project layout.** Keep the Godot project in `game/`. Keep Blender originals, license evidence and development notes outside the exported project.

| Path | Contents |
|---|---|
| `game/app/` | Main scene, Session, command dispatcher, screen router |
| `game/domain/` | BuildState, PartInstance, PortRef, compatibility, simulation, economy |
| `game/content/{parts,jobs,workloads}/` | Authored definitions as custom Godot Resources, saved as .tres |
| `game/bench/` | Workbench, camera rig, interaction, outline, cable renderer |
| `game/assets/{parts,props,ui,sfx}/` | Imported GLBs, textures, UI sprites and short samples |
| `game/ui/` | Inbox, catalog, tray, inspection, diagnostics, receipt, options |
| `game/storage/` | JSON codec, schema migrations and save recovery |
| `game/tests/` | Headless runner, fixtures, golden results and regression scenarios |
| `art_src/`, `licenses/`, `docs/` | Source meshes, asset register, notices, test matrix and this master file |

**Godot scene composition.** Main contains a replaceable ScreenRoot and a CanvasLayer for dialogs. Workshop contains BenchRoot, CameraRig, Lighting, PickController and HUD. BenchRoot contains CaseRoot, InstalledParts, Cables and Ghost. Each component scene has a visual mesh, a simple StaticBody3D hit proxy, Marker3D anchors and optional moving children. Instantiate only the active machine. Use thumbnails for shop rows.

### One installation from input to disk

```mermaid
sequenceDiagram
    participant P as Player
    participant B as Bench
    participant S as Session
    participant R as Rules
    participant D as SaveStore
    P->>B: Select RAM and hover slot
    B->>R: Preview current snapshot
    R-->>B: Fit and placement pose
    P->>B: Confirm
    B->>S: Install command with revision
    S->>R: Revalidate against live state
    alt Rejected
        S-->>B: Reason and suggested action
    else Accepted
        S->>S: Apply to copy and check invariants
        S->>D: Write new generation
        D-->>S: Success or error
        S-->>B: Publish commit only on success
    end
```

**Command envelope** contains command ID, expected session revision, mode, action and payload. Core actions are AcceptJob, ReservePart, ReturnPart, SetPower, TogglePanel, Install, Secure, ApplyPaste, Connect, Disconnect, Remove, RunTest, AbortTest, Undo, SubmitJob and ResetJob. The response includes success, reason code, related IDs, new revision and changed entities.

Use two counters. Session revision increments on every committed action. Build revision increments only when a change affects the machine, including panel position and internal wiring. Power cycling alone preserves the build revision. Tie tests to build revision, workload and simulation version. Cancel previews on screen changes. Reject duplicate submissions by job-run ID even after restart.

**Failure policy.** A rejected command consumes nothing. A write failure keeps the previous committed state, clears any preview and offers retry. Save on discrete actions and completed tests only. Live simulation ticks update a temporary trace. Queue input while committing and discard queued commands whose revision is stale.

## 05 Data contracts

| Record | Required fields | Rule |
|---|---|---|
| PartDef | id, category, label, price, scene, mount type, dimensions, stats, sockets, ports | Immutable and versioned. Dimensions in mm. Power in game watts. |
| PartInstance | uid, def_id, owner, location, condition, faults, secured, paste | Exactly one location among tray, stock or installed. Distinguish identical sticks by UID. |
| Mount | host_uid, anchor_id, allowed tags, occupancy, blockers | A child has one parent. The case is the root. The graph has no cycles. |
| Port | owner_uid, port_id, family, direction, capacity, required_when | Use stable IDs independent of translated names. |
| Connection | uid, cable_def, source, destination, route_id | Both endpoints exist, are installed and have spare capacity. |
| BuildState | case_uid, instances, mounts, connections, panel, mains, power, build_revision | Derive totals, compatibility and poses on demand. |
| JobRun | run_id, template_id, seed, intake, baseline, tray, goals, cap, fee, status | Intake is immutable. A run can settle once. |
| TestReport | build_revision, workload_id, sim_version, status, metrics, fault_codes, trace | A failed report can be evidence but cannot satisfy a passing goal. |
| Profile | schema, catalog_version, generation, wallet, reputation, completed_runs, active_job, sandbox | Mode-specific instance IDs. Never share mutable inventory across modes. |

### Example content and command

The following JSON shows the data exchanged between authoring, validation and runtime. Resource files may store named vectors instead of arrays. The example assumes the board already exists and A2 is empty.

```json
{
  "definition": {
    "id": "ram.r4.8",
    "category": "ram",
    "label": "Reed 8",
    "price": 25,
    "scene": "res://assets/parts/reed8.tscn",
    "mount_type": "dimm_r4",
    "dimensions_mm": [133, 32, 7],
    "stats": {"capacity_gb": 8, "load_w": 3},
    "sockets": [],
    "ports": []
  },
  "instance": {
    "uid": "mem17", "def_id": "ram.r4.8", "owner": "job",
    "location": "tray", "condition": "good", "faults": [],
    "secured": false, "paste": false
  },
  "command": {
    "id": "cmd49", "expected_revision": 48, "mode": "career",
    "action": "Install",
    "payload": {"uid": "mem17", "host_uid": "mb1", "anchor_id": "A2"}
  }
}
```

After success, revision is 49, mem17 occupies mb1/A2, the clip is secured automatically and the tray loses one item. A replay cannot create a second stick. Save logical IDs, never live Node references or world transforms.

### Starter catalog • 15 definitions

| Category | Fictional variants and cost | Fields used by the rules |
|---|---|---|
| Case ×1 | Dock 32 · 50 | mATX, GPU ≤300 mm, cooler ≤155 mm, ATX PSU, two expansion spaces, fixed exhaust |
| Board ×2 | Bay R4 · 70 / Bay R5 · 90 | mATX, socket S1, two matching R4 or R5 DIMMs, 32 GB cap, one x16, one M.2, one SATA, cooler mount, 25 W including exhaust |
| CPU ×2 | Kite 4 · 90 / Kite 8 · 155 | S1, 65/105 W, score 60/95, integrated display on Kite 4 only |
| RAM ×2 | Reed 8 · 25 / Reed 16 · 45 | R4 8 GB / R5 16 GB, 3 W per stick |
| GPU ×2 | Arclet S · 120 / Arclet L · 220 | 210/310 mm, two spaces, 100/200 W, score 70/115, one/two PCIe8 leads |
| Storage ×2 | Pebble M · 40 / Pebble S · 55 | M.2 512 GB / SATA 1 TB, 5 W each, boot image included |
| PSU ×2 | Volt 300 · 45 / Volt 550 · 75 | ATX, 300/550 W, one/two PCIe8 outputs, one each ATX24, EPS8 and SATA power |
| Cooler ×2 | Breeze · 20 / Tower · 45 | S1, height 90/150 mm, cooling 75/140, fan 2 W |

The long GPU deliberately fails in Dock 32. Keep it in fit previews and block career purchase until a larger case is available. For release add **Dock 36**, cost 75, 340 mm GPU clearance and 165 mm cooler clearance, otherwise identical. All boards expose display, ATX24, EPS8, CPU fan, front switch and SATA data ports. Case leads and cables are bundled. No separate cable purchases.

## 06 Assembly

### Guided build order

1. Place the open case on the bench with mains disconnected. Install the board on the case anchors and secure its grouped screws.
2. Open the CPU latch, align the corner marker, seat the CPU and close the latch. Apply one paste action. Place a compatible cooler and secure it. Connect CPU_FAN.
3. Snap memory into A2, then B2. Show the second slot as optional. Clip an M.2 drive to the board and secure it, or mount a SATA drive in the case bay.
4. Seat and secure the PSU. Connect motherboard power, CPU power and the case switch. If using SATA, connect both data and power.
5. If required, install the GPU in x16, secure its bracket, connect every required GPU power lead and select the correct display output.
6. Close the panel, connect mains and test. A failed test returns to inspection. Disconnect before editing again.

This order is a tutorial. The rules permit independent steps in other orders. A player can mount a PSU before installing the motherboard.

| Action | Preconditions and consequences | Example rejection |
|---|---|---|
| Install | Off, unplugged, open, selected part in tray, host present and secured, mount free, tags and dimensions match | FIT_LENGTH · “Arclet L is 10 mm too long for Dock 32.” |
| Secure | Installed part with fastener group. One hold or accessible tap completes the group. RAM clips auto-secure. | LOCK_OPEN · “Close the CPU latch first.” |
| Apply paste | Secured CPU, no attached cooler. Reapplication replaces the layer. | COOLER_BLOCKS · “Lift the cooler to reach the CPU.” |
| Connect | Installed endpoints, matching directed pair, available port, legal route. Drawing the path consumes both endpoints. | WRONG_LEAD · “Choose EPS8 for CPU power.” |
| Remove | Disconnect attached leads, remove dependent children, release fasteners. Removing the cooler clears paste. | HAS_CHILD · “Remove the cooler before lifting the CPU.” |
| Close panel | All physical parts fit and are secured. Missing cables may remain for diagnosis. | LOOSE_PART · Highlight the unsecured bracket. |
| Undo | Off and unplugged. Restore prior physical snapshot, increment revision and invalidate final test. | HISTORY_EMPTY · Hide Undo after restart, purchase or delivery. |

**Compatibility order.** Check session and ownership → safe editing state → host and occupancy → socket, memory generation and capacity → dimensions and blocked spaces → fasteners and cable routing. Return all planning conflicts, highest priority first. Missing power is a startup fault. A component can be mounted before its leads are attached.

**Wiring map.** Each arrow is one allowed route. EPS8 and PCIe8 have distinct families. Every endpoint here has capacity one. Number repeated outputs individually.

| From | To | Required for |
|---|---|---|
| PSU ATX24 / EPS8 | Board ATX24 / EPS8 respectively | Main power / CPU initialization |
| Case POWER_SW | Board F_PANEL | Power button |
| Cooler FAN | Board CPU_FAN | Cooling check |
| PSU PCIe8_n | GPU PWR_n | Each occupied GPU power socket |
| Board SATA_DATA / PSU SATA_PWR | SATA drive DATA / PWR | Detecting that drive |
| Active GPU OUT or integrated board OUT | Bench monitor IN | Visible diagnostic desktop |

Use built-in contacts for CPU, RAM, x16 and M.2. Mains is a separate boolean available when the PSU is fitted. Display sources and monitor are logical external ports. No internal lead changes while connected to mains.

### 3D interaction implementation

- Project a camera ray through the pointer. Query separate layers for parts, anchors and cable endpoints. Exclude the ghost and hidden panels. Use nearest unblocked hit and let Tab cycle valid targets when they overlap.
- During placement, filter compatible anchors, then rank by screen distance within a proposed 32 px radius at 1080p. Stabilize hover until a new target is at least 6 px closer. Scale with UI size.
- Store a mount marker on the host and a mating marker on the part. Compute the part pose as **host world transform × anchor local transform × inverse of mating marker local transform**. Confirm the pose with a CPU corner test and a two-slot GPU.
- Render a translucent preview and show a text reason for invalid fits. On commit, animate from a short offset along the insertion axis to the exact pose in 0.18 s. Skip animation with reduced motion. Never use rigid-body settling for placement.
- Route cables through authored case waypoints. Evaluate the sum of segment lengths against the lead length and forbid blocked paths. Draw a low-sided tube along a Curve3D. Store only the route ID and endpoints. Rebuild on load. MVP ships one verified route per supported pair with bundled leads long enough for each legal configuration.
- For a cramped socket, focus the camera on its marker and fade obstructing panels in inspection mode. Fading never bypasses physical access rules. A keyboard list calls the same commands.

## 07 Diagnostics

### Machine states and fault priority

```mermaid
stateDiagram-v2
    [*] --> Off
    Off --> POST: Start with supply
    POST --> Fault: Check fails
    POST --> Desktop: Boot drive and display ready
    Desktop --> Testing: Select workload
    Testing --> Desktop: Complete or cancel
    Testing --> Fault: Load failure
    Fault --> Off: Shut down
    Desktop --> Off: Shut down
    Testing --> Off: Shut down
```

POST means power-on self-test. With no mains, PSU, ATX24 or switch connection, remain Off and record a failed start. After power reaches the board, evaluate rows in order. Expose the symptom first. “Show hint” reveals the next inspection point. Rerun after each fix so a second fault can surface.

| Phase | Trigger | Evidence and possible fix |
|---|---|---|
| Supply | No input path or failed PSU | No lights. Trace mains, PSU, ATX24 and case switch. |
| CPU | EPS8 absent, CPU missing, unsecured or failed | CPU lamp. Check latch and CPU power. |
| Memory | No good secured DIMM or any failed installed stick | DRAM lamp. Isolate sticks individually. |
| Cooling | Missing cooler, loose mount or disconnected fan | Fan warning. Inspect mount and lead. Missing paste instead affects load temperature. |
| Video | Installed GPU failed, unsecured or underwired, or no integrated display without GPU | VGA lamp. Inspect PCIe power or fit a GPU. |
| Monitor | Monitor attached to inactive output | Fans run but screen stays dark. Use the GPU output whenever a GPU is installed. |
| Storage | No secured, functioning boot drive with required connections | Boot menu empty. Check SATA leads or M.2 screw. |
| Workload | Draw exceeds supply or temperature reaches shutdown threshold | Cut power to simulated load and preserve the last readings. |

A failed component is an authored fault flag. A disconnected wire is represented by the missing edge alone. Never create a second hidden flag for the same missing wire. Order traces by simulation tick and component ID.

### Deterministic game model

Run 20 ticks of 0.5 simulated seconds per workload. Base timing on tick count. Fast-forward runs the identical ticks. Values below are tunable abstractions for comparing fictional parts.

| Quantity | Calculation |
|---|---|
| Full load W | Board + CPU + GPU if installed + 3 per stick + 5 per powered drive + 2 for cooler |
| Recommended PSU | Round 1.20 × full load up to the next whole watt. Warn below this value. Fail only when actual workload draw exceeds rated watts. |
| Workloads | **Render** uses 100% CPU and 30% GPU. **Arena** uses 100% of both. Round aggregate draw up once. |
| Target CPU °C | 25 + 45 × CPU watts / cooler rating + 20 if paste missing + 8 if exhaust blocked − 3 if panel open |
| Tick temperature | Start at 30°C. Add one quarter of the remaining difference to target each tick. Round to 0.01°C after each update. |
| Protection | Power overload fails before tick 1. At ≥95°C shut down. At ≥85°C flag throttling and multiply CPU score by 0.70 for that run. |
| Memory factor | min(1, installed healthy GB / 16). Integrated graphics score is 20. |
| Final score | Arena = floor((0.4 × adjusted CPU + 0.6 × GPU) × memory factor). Render = floor(adjusted CPU × memory factor). Use integer weights in code to avoid rounding errors. |

Workload reports show peak temperature, draw, score, throttle, status and part deltas. A canceled run earns no result. Dust is a case flag cleared with a CleanExhaust command while open and unplugged. If dust is omitted from MVP, set the flag false. The cooling equation intentionally depends on CPU load only. Compare temperatures using the stored peak before display rounding.

**Worked example.** Dock 32, Bay R4, Kite 4, two Reed 8 sticks, Arclet S, Pebble M, Volt 300 and Breeze draw 25 + 65 + 6 + 100 + 5 + 2 = **203 W** in Arena. Recommended supply is **244 W**. Closed, pasted and clean, the target is **64°C**. Arena scores **66**. With one stick the same PC scores **33**. A 25-credit stick solves the performance complaint.

## 08 Career

### Three launch briefs for the MVP

Use the worked machine above unless a row specifies changes. Every intake starts with a closed panel. Require a fresh successful start and closed panel at submission.

| Run | Intake and evidence | Mandatory goals | Cap / fee | Proven solution |
|---|---|---|---|---|
| 01 · Silent screen | PCIe8 lead absent, VGA lamp | Reach desktop and pass Arena ≥60 | 0 / 35 | Connect PSU PCIe8_1 to GPU PWR_1. Score 66. |
| 02 · After class | One Reed 8, Arena 33 | 16 GB and Arena ≥60 | 30 / 55 | Add Reed 8 for 25. Arena 66. |
| 03 · Overnight render | Kite 8 with Breeze, pasted, Render 66, peak near 88°C | Render ≥90 and peak <75°C | 50 / 85 | Replace Breeze with Tower for 45 and reapply paste. Render 95, peak near 59°C. |

First-release additions are a SATA drive missing data, a compact new build and a high-load shutdown in Dock 36. For the latter use Kite 8, Tower, two sticks, one M.2 and Arclet L with a **faulty Volt 550 derated to 280 W**. Both GPU leads remain present. Arena draws 343 W. A healthy Volt 550 at 75 credits fixes it. Give the job a cap of at least 75 and make derating visible in the PSU test.

### Accounting and progression

- Start with 0 earned credits. The customer advances a temporary parts allowance equal to the cap. ReservePart moves one purchased item to the job tray and reduces available allowance. ReturnPart refunds its recorded price only if uninstalled and job-purchased. Refund unused purchases automatically at delivery.
- Customer-owned parts cannot be sold. Return all removed originals with the PC. Unless a brief explicitly authorizes removal, preserve the original storage and do not reduce memory capacity. Keep the customer’s GPU installed or replace it with an equal or faster model.
- Define net spend as the total price of job purchases remaining installed. The customer covers that amount. Wallet gain equals the stated labor fee plus 5 credits for spending strictly below a positive cap. The second job pays 60. A zero-cap job earns its fee only.
- Add one reputation point per unique completed run. Unlock job 02 after 01 and job 03 after 02. Spend earned credits on optional bench colors and lamp finishes at release. Keep core diagnostic tools available from the start.
- SubmitJob checks baseline, required parts, closed panel, current passing report, stated thresholds, ownership and cap. In one save generation, write the receipt, mark the run complete, credit the wallet, return assets and clear the active job. Replaying the same run ID returns the stored receipt.
- For repeatable contracts, start from a known passing fixture, inject one fault, replay its corrective commands and check affordability. Reject variants whose intake already passes or whose solution fails. After five failed attempts offer a fixed authored job.

**Receipt example**

| After class | Intake | Delivery |
|---|---:|---:|
| Memory | 8 GB | 16 GB |
| Arena | 33 | 66 |
| Load | 200 W | 203 W |
| Customer parts spend | 0 | 25 of 30 |
| Technician earnings | — | 55 + 5 |

Player-facing explanation — “The second stick removed the memory penalty. Your original GPU met the target.”

## 09 Interface

| Screen | Primary action | Important feedback |
|---|---|---|
| Main menu | Continue, Career, Free Build, Settings | Last job, save status and recovery option |
| Inbox | Accept job | Symptoms, budget, goals, fee, optional tutorial |
| Bench | Select, inspect, place or connect | Current tool, power state, part name and contextual next action |
| Shop drawer | Preview, compare, reserve | Cost remaining, fit reason, installed comparison and job tray |
| Diagnostic desktop | Start workload | Startup trace, live readings, pinned baseline, cancel and fast-forward |
| Receipt | Confirm handover | Failed goals link to relevant evidence. Show wallet change before commit. |

**Bench layout.** At 1920 × 1080 reserve a 56 px top strip for power and job status, a collapsible 320 px right drawer and a bottom tray up to 128 px tall. Center the camera on the remaining work area. At 1280 × 720 collapse the tray to one row and open only one drawer at a time. Do not cover a highlighted socket with a tooltip.

**Default controls.** Left click selects or confirms. Right drag orbits. Middle drag pans. Wheel zooms. F focuses, R resets view, Tab cycles targets, Enter confirms, Esc cancels or backs out and Ctrl+Z undoes a safe action. Keyboard arrows orbit, Shift+arrows pan and +/- zoom. Expose bindings through Input Map and allow remapping.

**Accessibility.** Pair every color with a symbol and text, provide 100–150% UI scale, a click-to-place alternative to dragging, hold/toggle options, captions for beeps and reduced motion. Keep strings in translation keys. Use Godot’s default font for the English prototype. Check glyph coverage before adding Bangla. Separate master, effects and ambience buses. Mute persists across launches.

## 10 Assets

### Free production stack

| Need | Selection and evidence | Use |
|---|---|---|
| Engine and scripting | [Godot Engine · MIT](https://godotengine.org/license/) and [renderer overview](https://docs.godotengine.org/en/stable/about/list_of_features.html) | GDScript, Control nodes, 3D scenes, audio, local saves and desktop exports. Start with Compatibility. |
| Modeling and baking | [Blender · free and open source](https://www.blender.org/about/) | Build fictional components, UV maps, ambient occlusion, normal maps and thumbnails. Export GLB using the [Godot import guide](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html). |
| Art and audio | [Krita](https://krita.org/) and [Audacity](https://www.audacityteam.org/) | Paint original decals, record and trim original tool sounds. Use no music for the MVP. |
| Version control | [Git](https://git-scm.com/) | Local repository with tagged builds. Keep imported caches and exports out of source control. |
| Testing and distribution | Godot headless scripts and local ZIP archives | Run without paid CI, cloud hosting, a store account or proprietary plugins. |

**Budget assumption.** Required software and asset license purchases total **0**. Existing hardware, labor, electricity, optional signing and storefront fees are outside the estimate. A zero-cost route is an unsigned desktop build distributed directly for testing.

### Asset register with specific starting points

These links point to source pages. Downloads and production files are separate from this specification. The linked assets were listed as CC0 when researched.

| Asset | Purpose | Processing and fallback |
|---|---|---|
| [Computer Screen · Kenney](https://poly.pizza/m/V5Qo141OcB) | Bench monitor | Add a separate screen plane for diagnostics. A beveled box and stand also work. |
| [Computer Keyboard · Kenney](https://poly.pizza/m/vsqTUPFSw6) | Desk prop | Merge static surfaces, remove collisions. Replace with a simple slab if needed. |
| [Wood Table 001 · Poly Haven](https://polyhaven.com/a/wood_table_001) | Desktop material | Start at 1K, reduce shine, tile on a modeled tabletop. Fallback is a solid warm material. |
| [Studio Small 01 · Poly Haven](https://polyhaven.com/a/studio_small_01) | Reflection and lighting reference | Bake a low-resolution environment. Use fixed lights on low quality. |
| [UI Pack · Kenney](https://kenney-assets.itch.io/ui-pack) | Buttons and panel pieces | Use only a consistent subset. Rebuild simple panels with StyleBoxFlat if scale looks wrong. |
| Original component kit | All playable internals, ports and case | Model reusable housings in Blender and use Godot primitives for the first playable. |
| Original recordings | Click, latch, screw, power button, fan hum | Record household objects and a fan, remove voices, normalize and trim. Use captions when muted. |

**What the team must create.** The free props do not supply a functioning PC interior. Build one board base with replaceable DIMM rails, one CPU package, two RAM shells, a variable-length GPU with duplicated fans, a case with movable side panel, two storage shells, a PSU with modular endpoint markers and two cooler heights. Use shared meshes with different labels and stat resources wherever geometry is identical. Build cable ends once per family.

### Asset workflow

1. **Specify.** Assign a catalog ID, bounding dimensions, anchor list, insertion axis, removable pieces and license record. Freeze names before authoring.
2. **Block out.** Use 1 Godot unit = 1 meter. Convert catalog mm to meters once. Check a 300 mm gauge against the case. Author the same mating orientation on host and child. Use an empty for each marker.
3. **Model.** Apply transforms in Blender. Use beveled edges, a shared atlas and baked details for small electronics. Separate the fan, latch, screws and panel if animated. Keep branding fictional.
4. **Export.** Store source in art_src. Export GLB to the project. Wrap the imported scene in a native .tscn containing stable markers and proxies so reimport does not erase game logic. Match imported empties to Marker3D nodes by stable name.
5. **Validate.** Load every scene in a test bench. Check missing or duplicate markers, size tolerance ±1 mm, axis direction, port reach, clipping and pickability. Reject the asset if a valid socket cannot be targeted.
6. **Ship.** Generate thumbnails with the same camera. Save creator, source URL, asset ID, license, retrieval date, modifications, local path and evidence file in a register. Preserve downloaded license files. Exclude raw source art from exports.

**License gate.** Use original work or assets with verified permission. For the proposed CC0 set, preserve provenance and credit creators voluntarily. Follow [Godot’s distribution guidance](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html), include its MIT notice and applicable bundled third-party notices, and expose them in Credits. Do not assume that a free download covers recognizable brand marks, or reuse another game’s art, sounds, screens or part database.

## 11 Persistence

Use Godot FileAccess with JSON in user://. See [Saving games](https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html). Maintain two complete generations, profile_a.json and profile_b.json, plus separate settings. Keep career and sandbox as isolated records within one generation so settlement and inventory stay consistent.

1. On load, decode both slots. Check schema, required fields, numeric ranges, references, unique IDs, ownership, nonnegative allowance and impossible connections. A physically incomplete machine is a valid save.
2. Choose the latest valid generation. On equal generations prefer A if identical. If different, preserve both and offer a dated recovery choice. Never silently overwrite a newer unsupported schema.
3. To commit, serialize the candidate to a temporary file beside the older slot. Flush, close, reopen and validate. Replace only the older slot. Check the operation result, reopen the destination and verify the generation. Keep the previous valid slot intact.
4. After restart, restore the machine powered off. Discard pending drags, undo history and incomplete workloads. Keep completed evidence and restore the active job. Require a successful new boot before delivery. Show which slot was recovered after a crash.
5. Migrate old schemas one version at a time on a copy. Maintain aliases for renamed IDs. If an ID cannot be resolved, keep the original file untouched and offer a compatible backup or a new profile in a separate directory.
6. Sandbox cloning copies parts and wires with a fresh ID map and clears run IDs, balances, evidence and ownership. Disallow importing a sandbox inventory into career.

**Data hygiene.** Save only allowlisted logical fields. Resolve assets from the trusted catalog. Never load arbitrary resource paths supplied by save files. Limit local receipt history to 50 detailed records and retain settled run IDs separately. No telemetry is required.

## 12 Delivery

### First playable checklist

| Step | Build | Proof |
|---|---|---|
| 1 | Create a Godot 4 desktop project, Main scene, bench camera and primitive case. | Orbit and focus work at 720p. |
| 2 | Load the §07 worked fixture with only the GPU lead missing. Render two large clickable port targets. | Startup shows the VGA lamp and records the fault. |
| 3 | Implement shutdown, unplug, panel and Connect commands. Let the player pick either end first. | The correct pair draws a cable and occupies both ports. A wrong pair changes nothing. |
| 4 | Implement closed-panel startup, Arena and the receipt. | Score 66, load 203 W, fee 35, no bonus. |
| 5 | Add alternating saves, a forced restart and settlement replay test. | Restart before and after delivery. The wallet remains 35 after repeated submission. |
| 6 | Replace primitives only after this loop passes. | The same commands, fixture and tests work with imported models. |

### Production sequence

Estimated effort for one developer familiar with Godot and basic modeling. Treat these as planning ranges. Re-estimate after the first playable.

| Milestone | Depends on | Focus | Developer days |
|---|---|---|---:|
| A · First playable | None | Checklist above, primitives and smoke test | 4–7 |
| B · Complete assembly | A | Catalog, graph, snap, removal, all leads, undo and free build | 7–12 |
| C · Diagnosis | B | Fault matrix, two workloads, traces and receipts | 4–7 |
| D · Career | C | Three briefs, allowance, purchasing, restart, progression | 4–7 |
| E · Art and accessibility | B, final checks after D | Original kit, CC0 props, UI, sound, input and low preset | 8–15 |
| F · MVP verification | D and E | Migration, profiling, playtests and two desktop exports | 4–7 |

**MVP estimate** is 31–55 developer days. Extra release content and hardware testing beyond MVP are separate. If time runs short, reduce decorative variations and animation before cutting the fault explanations or save tests.

### Daily implementation workflow

Select one acceptance test → reproduce with a fixture → implement a pure rule → attach one command → connect UI and sound → run the headless suite → play the scenario on the bench → update catalog, license register and this file if a contract changes → commit. Keep a known-good fixture for every shipped job. Record the engine version, catalog revision and test result in release notes.

## 13 Verification

### Regression suite

| ID | Scenario | Expected result |
|---|---|---|
| A01 | Try Reed 16 in Bay R4 | Reject generation mismatch. Inventory and revision unchanged. |
| A02 | Try Arclet L in Dock 32, then Dock 36 | Fail by 10 mm, then fit with 30 mm spare. |
| A03 | Remove the board with a cooler and RAM attached | Return blocker IDs. No orphaned parts or leads. |
| A04 | Connect EPS8 to a GPU, then reuse an occupied port | Reject both. Valid existing wiring remains intact. |
| A05 | Drag a part, cancel, then send a stale install | Count and placement unchanged. |
| A06 | Remove cooler, reinstall without paste | Paste is absent. Load target rises by 20°C. |
| D01 | Run the reference tower at normal and fast speed | Identical 20-tick traces, 203 W and 66 points. |
| D02 | Try a Kite 8 without GPU, then Kite 4 with board display | First shows VGA failure. Second reaches desktop when other requirements pass. |
| D03 | Unplug only SATA data on the sole drive | Boot menu empty. Reconnect to restore the drive. |
| D04 | Use derated PSU in the high-load release job | POST succeeds. Arena trips before the first thermal tick. |
| C01 | Complete the three MVP briefs in order | Wallet 35 → 95 → 185. Reputation 1 → 2 → 3. |
| C02 | Pass a test, change hardware, submit old report | Submission blocked until the current configuration passes. |
| C03 | Return a reserved part twice or sell a customer item | Second refund and customer sale blocked. |
| S01 | Interrupt a write and corrupt the newer slot | Load the previous valid generation and show recovery notice. |
| S02 | Clone to sandbox, remove the GPU, reload career | Original GPU and wallet unchanged. |
| S03 | Repeat SubmitJob after restart | One receipt and one payout for the run. |
| U01 | Complete job 01 with keyboard, muted sound and 150% UI | All targets reachable, warnings readable, no audio dependence. |

### Performance and shipping

Target an integrated-graphics laptop such as a Ryzen 5 PRO 5650U EliteBook with 16 GB RAM. These are **unmeasured targets**. Profile release exports on both Fedora and Windows before claiming support.

- **Low** aims for 30 fps at 1280 × 720 with 95th-percentile frame time ≤33.3 ms. Start with 1K textures, baked detail, fixed lighting and no real-time reflections.
- **Standard** aims for 60 fps at 1920 × 1080 with 95th-percentile frame time ≤16.7 ms. Add shadows only if profiling permits. Allow lower render resolution while keeping text native.
- Begin with a visible budget of 250k triangles and 250 draw calls. Reuse materials and instance screws. Cache paths and only rebuild affected cables. Measure before removing detail.
- Warm up for 30 seconds. Capture 60 seconds each of orbit, dense cable inspection, shop scrolling and live workload. Repeat three times. Record frame times, RAM, GPU driver, resolution and preset. Investigate persistent memory growth across 20 job resets.
- Have three first-time players attempt job 01 without verbal guidance. Record where they stall, time to first successful connection and whether they can explain the fault. Revise unclear prompts and repeat.

### Build recipe

Planned commands from the repository root, once the project, test runner and matching export presets exist. The runner should extend SceneTree and exit nonzero on any failed check. See [Godot export documentation](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html).

```bash
mkdir -p dist/linux dist/windows
godot --headless --path game --import
godot --headless --path game --script res://tests/run_all.gd
godot --headless --path game --export-release "Linux" ../dist/linux/Benchshift.x86_64
godot --headless --path game --export-release "Windows Desktop" ../dist/windows/Benchshift.exe
```

Run each step only after the previous one succeeds. Package each executable with its data pack, required runtime files, controls, version and notices. Preserve the Linux executable bit. Test from a clean extracted directory with networking disabled and no editor installed.

**Release decision.** Ship the MVP when all three jobs can be completed, all regression cases applicable to the MVP pass, saves recover, controls remain readable, all asset rights are recorded and both desktop builds meet the agreed low preset. Hold release for duplicate rewards, lost saves, impossible jobs or inaccessible required controls.

---

**Document status.** This is the implementation specification. It contains design choices, source links, proposed interfaces, balance examples and tests. It does not include an engine project, downloaded assets or measured performance results.
