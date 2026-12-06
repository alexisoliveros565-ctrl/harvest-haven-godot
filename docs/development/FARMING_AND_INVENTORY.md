# Farming and inventory rules

## Inventory

- 24 distinct item slots maximum.
- 99 items maximum per stack.
- Current item IDs: turnip seed, turnip, wood, stone, blueberry, wild herb, lake fish.
- Adds and removals are all-or-nothing. Failed operations do not change item counts.
- A harvest is rejected before the crop state changes when the inventory cannot accept it.

## Crop definitions and turnip lifecycle

Crop data is authored in `data/crops/*.tres` and registered by stable ID in
`scripts/data/crop_catalog.gd`. Each definition owns its seed item, harvest item,
display name, growth days and harvest quantity. The first registered crop is the
turnip, and its balance and behavior remain unchanged.

The first prepared field occupies tile coordinates x=8–14 and y=23–27 (35 plots).

1. Interact with an empty plot: till it; costs 3 energy.
2. Interact with tilled soil: plant one turnip seed; costs 1 energy.
3. Interact with a planted crop: water it; costs 2 energy.
4. The crop grows one day when the day changes and it was watered that day.
5. Water it again on each subsequent day. After three watered day transitions, it becomes ready.
6. Interact with a ready crop: harvest one turnip; costs 1 energy.
7. If inventory is full or energy is insufficient, the mature crop is preserved.

Unwatered crops do not grow or die. Harvested plots return to empty soil and can be tilled again.

## Persistence

Save schema v2 stores GameState, Inventory, and all farm plot lifecycle fields. Load validates all three sections before applying any changes. A rolling backup is preserved and can recover a damaged primary save.

## Automated validation

- `tests/farming_smoke.gd` runs the full crop lifecycle, energy costs, daily watering, inventory capacity handling, failed harvest preservation, and non-duplicating harvest behavior.
- `tests/run_tests.gd` tests save creation, backup restoration, and invalid-state rejection.
