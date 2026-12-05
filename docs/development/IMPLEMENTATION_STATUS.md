# Implementation status

## Task 1 — Godot foundation

- [x] Private repository and Godot 4 project
- [x] Godot 4.7 headless editor import passed
- [x] Main scene headless boot passed
- [ ] Android device import, launch and touch review

**Status:** Engine headless checks passed. Android device validation remains pending.

## Task 2 — Core services and persistence

- [x] Event bus and guarded currency/day/energy state
- [x] Versioned JSON save/load with temporary-write and backup-recovery path
- [x] Save schema v2 stores GameState, Inventory and farm plot data
- [x] Corrupted-primary recovery restores the previous valid save
- [x] Core regression suite: **37 passed, 0 failed**

**Status:** Godot 4.7 headless CI passed, including state, inventory and farm recovery checks.

## Task 3 — First farm world slice

- [x] CC0 nature/village tile atlases and selected character/world sprites imported
- [x] Asset checks: **20 passed, 0 failed**
- [x] Scene integration checks: **14 passed, 0 failed**
- [x] Four-direction farmer, camera, keyboard/touch movement source, HUD, paths, crop field, pond, trees, buildings and collision bodies
- [ ] Android touch, visual readability, frame pacing and device QA

**Status:** Scene and resources instantiate successfully in Godot 4.7 headless. Visual and touch QA remain pending.

## Task 4 — Inventory and farming

- [x] Bounded 24-slot inventory and 99-item stacks
- [x] All-or-nothing item additions and removals
- [x] Turnip till, plant, water, grow and harvest lifecycle
- [x] Energy costs and day-based growth
- [x] Mature crops are preserved when energy or inventory capacity is insufficient
- [x] Farm plot visuals and Action/Sleep touch UI
- [x] Farming/inventory lifecycle suite: **27 passed, 0 failed**
- [x] Save/load covers inventory and all plot lifecycle records

**Status:** Engine-verified in Godot 4.7 headless CI. Android interaction and visual QA remain pending.

## Latest verified CI run

Godot 4.7 stable, commit `b874c04bb5d720110691f3523b481f4cd90cec6a`:
- Editor project import: passed
- Main scene boot: passed
- Asset checks: 20/20
- Gameplay integration checks: 14/14
- Farming/inventory lifecycle checks: 27/27
- Core/save regression checks: 37/37

## Next tasks

- [ ] Village shop and economy transactions
- [ ] Mabel NPC and shop dialogue
- [ ] Gathering and mining
- [ ] Rowan NPC and wood quest
- [ ] Fishing
- [ ] Zone transitions and enterable interiors
- [ ] Expanded time/energy loop and crop balancing
- [ ] Audio, ambient effects and UI polish
- [ ] Android export, install and play-test

## Constraints

- Full rewrite; legacy project remains reference-only.
- Pixemith assets are CC0 1.0; courtesy credit is documented in `assets/LICENSES.md`.
- No APK has been built or Android device-tested.
- Headless CI does not replace on-device QA.
- Self-review only; no independent reviewer is available.
