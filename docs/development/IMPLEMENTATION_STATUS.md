# Implementation status

## Task 1 — Godot foundation

- [x] Private repository and Godot 4 project
- [x] Godot 4.7 headless editor import and main-scene boot passed in CI
- [ ] Android device import and launch

## Task 2 — Core services and tests

- [x] Event bus and guarded currency/day/energy state
- [x] Versioned JSON save/load with backup recovery
- [x] Core regression suite: 30 passed, 0 failed
- [ ] Android device review

## Task 3 — First farm world slice

- [x] CC0 nature/village atlases and selected character/world sprites imported
- [x] Asset checks: 20 passed, 0 failed
- [x] Farm scene integration checks: 14 passed, 0 failed
- [x] Four-direction player, camera, keyboard/touch movement source, HUD, buildings, pond, trees and collision
- [ ] Android touch and visual QA

## Task 4 — Inventory and farming systems

- [x] Bounded 24-slot inventory and 99-item stacks
- [x] All-or-nothing item add/remove operations
- [x] Turnip till/plant/water/grow/harvest rules
- [x] Energy costs and day-based growth
- [x] Preserve mature crops if inventory is full or energy is insufficient
- [x] Farm plot state renderer and touch Action/Sleep controls
- [x] Save schema v2 includes inventory and farm plots
- [x] Automated farming/inventory lifecycle tests authored
- [ ] Run Godot 4.7 CI for this commit
- [ ] Android touch, crop visual, and persistence review

**Status:** Task 4 source is committed; test execution pending.

## Remaining gameplay

- [ ] Shop purchase/selling economy UI
- [ ] Gathering and mining
- [ ] Fishing
- [ ] NPC dialogue, Mabel shop and Rowan wood quest
- [ ] Zone transitions and enterable interiors
- [ ] Audio, ambient effects and final UI polish
- [ ] Android export, install and play-test

## Constraints

- Full rewrite; legacy project remains reference-only.
- Pixemith assets are CC0 1.0; courtesy credit is documented in assets/LICENSES.md.
- No APK has been built or Android device tested.
- Headless CI is not Android device QA.
- Self-review only; no independent reviewer is available.
