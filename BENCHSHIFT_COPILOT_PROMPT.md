# Benchshift • GitHub Copilot master prompt

Act as the lead Godot engineer, gameplay designer, technical artist and QA engineer for this repository. Build and verify the complete **first release** of Benchshift, an original offline 3D PC assembly and repair game for Windows and Linux. Work directly in the repository. Create actual playable scenes, source code, assets, tests and documentation. Begin implementation in this session and keep working through the milestones while tools and context permit.

## 1. Establish the source of truth

- Locate BENCHSHIFT_MASTER.md in the repository root or docs/. Read all 13 sections, including tables, examples and release criteria, before coding. If missing, request the file by name. Read applicable repository instructions, inspect existing work, check Git status and identify the installed Godot 4 version, export templates and Blender availability.
- Treat the master file as the gameplay and architecture specification. This prompt adds art direction, implementation order and verification requirements. Preserve the master file. Record necessary assumptions and inconsistencies in docs/DECISIONS.md. Prefer the numerical examples and acceptance tests when resolving ambiguity.
- Preserve user changes. Do not reset history, overwrite unrelated files, publish releases, spend money or add online dependencies. Use only free tools and original or verified redistributable assets. Keep fictional brands and original artwork.
- Create or update PROJECT_CONTEXT.md with the pinned tool versions, current milestone, working features, files changed, test commands and actual outcomes, blockers and next executable task. Maintain docs/TRACEABILITY.md mapping each master section and regression ID to implementation files and tests. On later sessions, read these files, inspect the actual project and resume the first incomplete task.
- Work through the first playable, MVP and full first release. The “Later” row stays in the backlog. Do not stop after planning, scaffolding, the first working scene or the MVP. Avoid asking for routine design decisions. If a tool is missing, continue all independent work and mark the affected check unverified.

### Mandatory running development log

Keep DEVELOPMENT_LOG.md in the repository root as a chronological, append-only record. PROJECT_CONTEXT.md remains the latest project snapshot. At each session start, read both, check Git status and recent commits, and reconcile any interrupted task before continuing. Create the log if missing. Preserve previous entries and append corrections.

Append a timestamped entry when starting each task, after meaningful changes, tests, failures, fixes and Git operations, and before pausing or handing off. Do this as work happens, even between milestones. Use the following compact format and omit irrelevant fields.

- YYYY-MM-DD HH:MM UTC | Milestone / task | Started, In progress, Passed, Failed, Blocked or Done
- Action and reason, affected file paths and observed behavior
- Checks run, actual outcomes, errors and fixes, remaining unverified items
- Git branch, short commit SHA and verified push result when available
- Next concrete step or blocker

Record only observed activity. Never log secrets, tokens, private account data, sensitive command arguments, raw environmental dumps or internal reasoning. Include the log in each milestone commit. Append the verified SHA and push result afterward and include that entry in the next commit. At final handoff push any outstanding entries in one documentation commit and report that final commit in chat to avoid a recursive log-only commit cycle.

### GitHub delivery for @jitu72

The user authorizes committing and pushing the Benchshift project code after each verified milestone as GitHub user jitu72. This applies only to the intended Benchshift repository.

1. Check Git status, current branch, tracking branch and sanitized origin. Verify the repository is the intended project. Use its existing feature branch or create jitu72/benchshift if on the default branch. Never overwrite a different remote branch or push unrelated local commits.
2. Verify the authenticated GitHub login used for the push is jitu72. For GitHub CLI use gh api user --jq .login and ensure Git uses that same authenticated account for the remote. For SSH verify the account on the remote host. Never expose tokens or request passwords. If credentials or destination are missing or wrong, continue local development and report the exact blocker.
3. Set the commit author and committer locally for this repository only. Use Jihadul Islam Jitu and the verified GitHub email or the numeric-ID+jitu72@users.noreply.github.com address constructed from the authenticated account's actual numeric ID. Verify both identities with git var GIT_AUTHOR_IDENT and git var GIT_COMMITTER_IDENT. Never guess an ID or change global settings.
4. Run the milestone tests. Review the diff, stage only relevant project files, inspect git diff --cached and run git diff --cached --check. Exclude credentials, personal data, .godot caches, exports and unrelated work. Commit with a descriptive message such as "feat(bench): implement GPU power repair and startup checks".
5. Verify the commit author and committer, then push the verified feature branch to origin with upstream tracking. Never force push, rewrite history or bypass protections. If rejected, preserve local work and report the reason. Verify the remote branch SHA matches local HEAD with git ls-remote. Report the branch, commit URL, SHA and test outcome. Only claim success after verification.

If BENCHSHIFT_GAMEPLAY.png is present, use it as the visual target for the After Class scene. Recreate it with interactive 3D objects and responsive controls. Keep the reference outside the runtime and out of commits.

## 2. What the game should look like

**Art direction — a small independent PC repair shop at blue hour.** Aim for stylized realism with believable proportions, restrained colors, crisp beveled edges and readable hardware. The player should feel close enough to identify a RAM latch before seeing a label.

### Hero shot and environment

The opening menu looks into the same live workshop used for gameplay. On the right, an open graphite tower rests on a charcoal repair mat on a warm plywood bench. A matte-black monitor behind it shows a dim diagnostic grid. A warm articulated desk lamp illuminates the top edges of the chassis. Cool evening light enters through blinds on the left. A pegboard, two screwdrivers, spare fan, shallow screw tray and labeled parts drawers give the room scale. Keep the rear wall quiet. Put the Benchshift wordmark and menu on the left over a subtle dark gradient. Continue is prominent when a save exists.

On entering a job, ease the camera toward the exposed side of the tower. The motherboard faces the player. Frame the whole case in the available 3D viewport, slightly left of center when the job drawer is open. Use a modest three-quarter angle, roughly 20° from the open side and 12° above board center, a 40° vertical field of view and a level horizon. Keep the case around 75–82% of usable viewport height. Offer a straight-on preset for assembly, a rear view for I/O, a close inspection view and reset. Reframe when drawers resize. Keep the near plane clear of the selected part.

### Materials and component readability

- Powder-coated steel case, brushed aluminum heatsinks, dark teal PCB, copper contacts, ivory slot markings, black braided cables, soft rubber mat and warm wood. Use roughness variation and baked details. Avoid mirror-like plastic, heavy bloom and full-screen blur.
- Give every playable component a recognizable silhouette. Show the CPU alignment triangle, hinged latch, RAM notches and clips, folded heatsink fins, M.2 screw, GPU bracket and keyed sockets. Use two fans on the short GPU and three on the long one. Make the two memory generations visibly distinct.
- Add restrained cyan status lights. Fans ease into motion after successful power-up and coast to rest on shutdown. A fault lights the corresponding board indicator. Align visible plugs with actual ports. Keep cables away from occupied slots.
- Light the board even when the case is dark. Use a warm key, cool fill and subtle rim. The low preset must retain the same visual hierarchy with fixed lights, baked shading and inexpensive shadows.
- Start with accurate primitives. Replace visible placeholder cubes with original detailed procedural meshes or Blender-authored GLBs before release. Generate repeatable geometry for fans, fins, board traces, slots and braided leads when external assets are unavailable. Keep meshes reusable and collision proxies simple.

### Visual system

| Role | Color | Treatment |
|---|---|---|
| Base | #10161D | Main menu gradient and tray |
| Surface | #1C2631 | Matte panels and cards |
| Primary text | #F0F5F7 | Headings and values |
| Secondary text | #B2C0CC | Labels and units |
| Focus | #55D9E8 | Thin outline and selected tabs |
| Valid | #71D99E | Check icon and fit message |
| Warning | #FFC46B | Triangle and next action |
| Blocked | #FF8080 | Cross and precise reason |

Use a readable sans-serif with tabular or monospaced numbers for diagnostics. At 1080p start with 16–18 px body text, 22–24 px section titles and 32–40 px key values. Use an 8 px spacing grid, compact 6–10 px corner radii, clear focus rings and labeled icons. Check contrast. Pair every state with words or symbols. Support 100–150% scaling.

### Screen-by-screen direction

1. **Menu** — Continue, Career, Free Build, Settings, Credits and Quit. Subtle workshop movement, no distracting idle camera spin.
2. **Inbox** — A job list on the left, customer note and measurable goals in the center, small machine preview on the right. Show allowance and labor fee separately. Hide root causes until diagnosed.
3. **Workbench** — At 1080p use a 56 px top status strip, 320 px collapsible right drawer and bottom parts tray up to 128 px. Show job, power state and remaining allowance above. Keep the center clear. Put objectives and pinned evidence on the right. Show thumbnails, counts and ownership below. At 720p use a single-row scrolling tray and only one drawer. Test long labels and 150% scale.
4. **Placement** — Hover outlines the part. Selection reveals legal mounts, a ghost and a short instruction. An invalid GPU preview shows the excess length with a red dimension line and “10 mm too long”. A successful placement snaps in over 0.18 seconds. Support reduced motion.
5. **Wiring** — Selecting a port highlights compatible endpoints and dims unrelated pins. Preview the actual curved route. Clicking either end first works. Show connector family and occupied state in text.
6. **Diagnostics** — Use an original charcoal desktop with POST indicators, live temperature and wattage plots, workload selector and a pinned baseline. Use a dashed baseline and solid current trace with labels. Include an accessible text summary. No fake random telemetry.
7. **Delivery** — Present a clean printed-service-receipt layout with before/after columns, highlighted changes, itemized costs, labor, bonus and a one-sentence explanation. Show exactly why delivery is blocked and let each failed requirement focus its evidence.

Build a reproducible visual review mode with fixed camera presets and sample states. Capture real rendered images of menu, open case, RAM placement, blocked GPU, cable routing, diagnostic run and receipt when graphics are available. Save review captures outside the exported game. Inspect for clipping, unreadable text, occlusion, contrast, disconnected plugs and awkward framing. If rendering is unavailable, provide a capture script and mark visual review pending. Never claim a screenshot was inspected unless it was.

## 3. Technical contract

Use stable Godot 4, typed GDScript, Compatibility renderer, native Control nodes and local JSON saves. Place project.godot under game/ and follow §04 for folders and ownership. Use one authoritative Session. Keep catalog definitions immutable and instances unique. Domain rules must run without a rendered scene.

All UI, keyboard and 3D actions dispatch the same commands. Preview and commit share pure rules. Reject stale revisions. Apply changes to a candidate, validate, persist and only then publish events. Views animate committed state. Preserve separate session and build revisions. Invalidate outdated tests. Never encode gameplay truth in mesh positions.

Follow §§05–08 exactly for part stats, mounts, cables, thermal ticks, performance, jobs and payouts. Build data-driven content, never hardcode output by job name. Keep assemblies editable only when powered off, unplugged and physically accessible. Implement the full command set, including exhaust cleaning, undo, canceled interactions, guided hints and recovery.

Use the master file’s assets and license guidance. Maintain licenses/ASSETS.csv with creator, source, license, date, local file, modifications and evidence. Include Godot and applicable third-party notices. Avoid ripped assets, copied interfaces and real company logos. Record original audio or generate short original nonmusical effects. Provide persistent mute, volume buses and captions. No music is required.

## 4. Execute in this order

### M1 — One complete repair

Create the runnable project, input map, workshop, camera, selectable ports, fixture and a minimal real command/save path. Start Silent Screen with the PCIe8 lead absent. Let the player observe the VGA fault, power down, unplug, open, reconnect, close, restore mains, boot, run Arena, deliver and reload. Confirm 203 W, score 66 and exactly 35 credits after replay. Test this before expanding.

### M2 — Full assembly and sandbox

Implement the 15 MVP definitions, hierarchy, tray, physical dependencies, grouped screws, paste, latches, clips, slot occupancy, all §06 leads, display, case access, disassembly, undo and camera controls. Use ray picking, Marker3D mating transforms, curved cable paths, click-to-place and keyboard alternatives. Build a working tower from an empty case. Support sandbox save, blueprint restore and isolated career cloning.

### M3 — Machine simulation

Implement power, POST, ordered faults, desktop, Render, Arena, shutdown, throttling, dust, failed parts, traces, cancellation and fast-forward. Use 20 deterministic half-second ticks and the master formulas. Test both normal and accelerated results. Keep a failed baseline available for comparison.

### M4 — Career and persistence

Implement the inbox, shop, purchases, refunds, ownership, goals, intake reset, abandonment, progression, receipts and settlement. Complete the three MVP jobs. Implement both save generations, recovery, migrations, settings and duplicate-payment protection. Validate that wallet totals progress through 35, 95 and 185.

### M5 — Complete first-release content

Add Dock 36, the missing SATA data repair, compact new build and derated PSU repair. Ship six authored jobs plus deterministic repeatable variants with a proven solution and fallback. Include receipt history, bench colors, lamp finishes, compact and quiet build goals. Keep decorative cable kits and custom paint in the later backlog.

Where the master leaves release content open, use these defaults and document them.

- Job 04 uses a Pebble S as its sole drive with data disconnected. Require successful boot and Arena ≥60. Cap 0, fee 40.
- Job 05 starts with a customer-owned empty Dock 32. Require 16 GB, Render ≥60 and quiet operation. Cap 360, fee 95. Define a quiet build as a passing Render run with peak CPU temperature below 60°C and no discrete GPU. Label this as a fictional quiet rating. A Bay R4, Kite 4, two Reed 8 sticks, Pebble M, Volt 300 and Tower cost 340 credits. Use board display.
- Job 06 follows §08 with a 280 W effective PSU, cap 75 and fee 110. Require a healthy supply, Arena ≥100 and retained customer hardware except the replaced PSU. Reproduce the 343 W trip and recover with a healthy Volt 550.
- Unlock jobs 04–06 sequentially. Give free build unlimited catalog access. Validate a solution by replaying real commands for every authored job and generated variant. Never mark a job solved by changing its result directly.

### M6 — Finish the presentation

Complete the art direction above, original component kit, responsive UI, keyboard navigation, remapping, accessible hints, audio, quality settings and visual review. Every visible control must work. Remove debug shortcuts from release builds. No placeholder artwork, empty screens or dead menu items in the shipped path.

### M7 — Verify and package

Implement every regression in §13 as an automated test where possible. Write reproducible manual checks for visual, audio, accessibility, hardware and playtest requirements. Add tests for all six jobs, repeatable variants, power-loss recovery, save migration, cloning, stale reports, duplicate payouts, wrong connectors, exact fit boundaries and different screen sizes.

## 5. Run and verify

Create a SceneTree test runner at game/tests/run_all.gd with a nonzero exit on failure. Use isolated test storage so tests never overwrite player saves. Create matching Linux and Windows Desktop export presets. Adapt the executable name to the environment. From the repository root run the applicable commands in order.

```bash
mkdir -p dist/linux dist/windows
godot --headless --path game --import
godot --headless --path game --script res://tests/run_all.gd
godot --headless --path game --export-release "Linux" ../dist/linux/Benchshift.x86_64
godot --headless --path game --export-release "Windows Desktop" ../dist/windows/Benchshift.exe
```

Fix parser, import, runtime and test failures at their source. Run a real interactive launch and inspect the visible game whenever possible. Verify the following independently.

- The worked machine scores 66 at 203 W. One stick scores 33. The cooler upgrade changes Render from 66 to 95.
- Arclet L is 10 mm too long in Dock 32 and has 30 mm spare in Dock 36.
- The complete first-release campaign can be played through normal controls. Sandbox edits cannot affect career.
- Settings, mute, save recovery, job replay and interrupted tests behave correctly across restart.
- Package each successful platform export with its required data, notices, controls and version. Smoke-test offline where possible. Distinguish a successful export from a tested launch.
- Profile the §13 low and standard targets on real hardware when available. Report observed numbers only. Keep user playtests and unsupported hardware checks pending until actually performed.

## 6. Completion and handoff

Maintain README.md with setup, pinned versions, controls, run, test, export and troubleshooting instructions. Keep PROJECT_CONTEXT.md current after every milestone. Include a requirement-to-test map, license register, visual review evidence and a concise list of outstanding defects.

If interrupted, leave the project runnable where possible and record the exact next task, relevant paths, failing command and last verified behavior. In a resumed session continue from that checkpoint without recreating existing work.

At the end, summarize what is playable, how to launch it, actual test results, output paths, screenshots inspected and remaining limitations. Never report work as complete based on files existing alone. Do not claim release readiness while required checks are pending.

Begin now by inspecting the repository, reading BENCHSHIFT_MASTER.md and implementing M1. Continue through M7 without waiting for routine approval.
