# Implementation status

## Tasks 1–2 — Foundation and core persistence

- [x] Godot 4.7 headless import and main-scene boot
- [x] Core/save regression suite: 37 passed, 0 failed
- [ ] Android runtime and persistence QA

## Task 3 — Farm world slice

- [x] CC0 nature/village atlases and selected sprites
- [x] Asset checks: 20 passed, 0 failed
- [x] Gameplay integration: 14 passed, 0 failed
- [x] Farmer, camera, touch-control source, HUD, map, pond, house, shop, trees and collisions
- [ ] Android touch/visual/performance QA

## Task 4 — Farming and inventory

- [x] 24-slot inventory with 99-item stack cap
- [x] Turnip till/plant/water/three-day-grow/harvest cycle
- [x] Failed harvest preserves mature crop
- [x] Farming suite: 27 passed, 0 failed
- [x] Inventory and crop data included in save schema
- [ ] Android farming and persistence QA

## Task 5 — Village shop

- [x] Transaction service with validated buy/sell operations
- [x] Mabel NPC and nearby-only shop panel
- [x] Economy suite: 29 passed, 0 failed
- [x] Shop UI suite: 9 passed, 0 failed
- [ ] Android shop/touch/layout QA

## Task 6 — Wood gathering

- [x] Harvestable oak tree nodes with 2 wood per harvest
- [x] 4-energy cost and preflight inventory capacity check
- [x] Tree visual and trunk collision disable while depleted
- [x] Three-day regrowth
- [x] Gathering state included in save schema v3
- [x] Gathering/regrowth suite authored
- [ ] Run Godot 4.7 CI for gathering and schema v3
- [ ] Android interaction and visual QA

## Latest verified CI run

Godot 4.7 stable, commit 209486bfdf10a6933a0538dcb65c17f02d0056b3:
- Import and boot: passed
- Assets: 20/20
- Gameplay integration: 14/14
- Farming: 27/27
- Economy: 29/29
- Shop UI: 9/9
- Core/save: 37/37

## Remaining

- [ ] Rowan NPC, dialogue and one-time wood quest
- [ ] Stone gathering/mining
- [ ] Fishing
- [ ] Zone transitions and interiors
- [ ] Audio, ambience and polish
- [ ] Android export, install and device play-test

## Constraints

- Full rewrite; legacy project remains reference-only.
- Pixemith assets are CC0 1.0; credit is in assets/LICENSES.md.
- No APK has been built or Android device-tested.
- Headless CI is not on-device QA.
- Self-review only; no independent reviewer.
