# Implementation status

## Approved direction

Full rewrite of Harvest Haven as a native Godot 4 GDScript Android game.

## Execution method

Native implementation in the private repository with explicitly labeled self-review. A genuinely independent reviewer is not currently available.

## Task 1 — Foundation

- [x] Create clean private repository
- [x] Add Godot project configuration
- [x] Add minimal boot scene and script
- [x] Add ignore rules and project README
- [ ] Validate import and run in Godot 4 editor/runtime
- [ ] Review on Android device

**Status:** Source scaffold committed. Runtime and device validation remain pending.

## Task 2 — Core services and test foundation

- [x] Add global event bus
- [x] Add guarded currency, day, and energy state
- [x] Add versioned JSON save/load with temporary write and backup recovery path
- [x] Add dependency-free core test runner and service documentation
- [ ] Execute the test runner in Godot 4
- [ ] Review parsing, warnings, and runtime behavior in the editor

**Status:** Source implementation committed; tests are authored but not yet executed. This task is not runtime-verified.

## Constraints and quality notes

- Legacy project is reference-only and remains untouched.
- CC0 art packs are not yet integrated.
- Inventory, world, farming, NPC, and audio state are not yet part of the save schema.
- No APK has been built or tested.
- Static source review is not a substitute for Godot runtime or Android validation.
