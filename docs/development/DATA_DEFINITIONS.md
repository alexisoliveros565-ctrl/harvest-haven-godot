# Data-driven crop and animal definitions

## Crops

Crop properties live in `data/crops/*.tres` using `CropDefinition`. Register each
resource in `scripts/data/crop_catalog.gd` by its stable `crop_id`. The farming
system reads the seed item, display name, growth days, harvest item and harvest
quantity from the resource. Farm plot saves still store the existing fields
(`state`, `crop_id`, `days_grown`, `watered`); no save-version migration is needed.
Unknown crop IDs are rejected during save validation rather than being treated as
turnips. Valley Steward's current harvest counter remains tied to turnips, since
that progression goal is specifically a turnip goal.

## Animals

Species tuning lives in `data/animals/*.tres` using `AnimalDefinition`. The
controller consumes movement speed, idle ranges, peck intervals/duration and
atlas cell. Spawn positions and pasture rectangles remain per-instance data in
`farm_world.gd`, so two hens of the same species can occupy separate pens without
duplicating their shared tuning. Farm animals are still decorative: they do not
introduce feeding, drops, collision, ownership or save state.

## Validation

`tests/farming_smoke.gd` checks crop catalog lookup and the complete existing
turnip lifecycle, including legacy item IDs and three-day growth. The asset smoke
test loads the hen definition, verifies its atlas cell, and exercises a controller
that consumes the resource. These tests run under the existing Godot 4.7 CI suite.
