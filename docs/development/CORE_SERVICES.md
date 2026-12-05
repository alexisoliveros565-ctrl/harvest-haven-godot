# Core services

The initial service layer is intentionally small and has explicit ownership.

## Autoloads

- `EventBus`: typed cross-system signals. Gameplay systems should subscribe to events rather than hold references to unrelated scene nodes.
- `GameState`: authoritative values for coins, day, and energy. Mutations pass through guarded methods; callers should not edit values directly during normal gameplay.
- `SaveService`: versioned JSON persistence. A new save is written to a temporary file, and the previous primary save is retained as a rolling backup.

## Current rules

- Starting balance: 100 coins.
- Starting energy and maximum energy: 100.
- Day numbering starts at 1.
- Currency is bounded to 0–999,999,999.
- Energy cannot fall below 0 or exceed 100.
- Zero and negative transaction amounts are rejected.
- Save schema version 1 contains the shared GameState values only. Inventory and world persistence will be added by their own milestones.
- JSON parsing accepts whole finite numbers and rejects fractional or invalid values before mutating the live state.

## Test runner

Run from the project directory using a Godot 4 executable:

```sh
godot --headless --path . --script res://tests/run_tests.gd
```

The runner uses no third-party test framework. It checks currency transactions, energy bounds, day progression, save/load, backup recovery after primary-save corruption, and rejection of invalid state data.

## Validation record

Godot 4.7 headless CI successfully imported this project and executed the core regression runner. The latest verified result is **30 passed, 0 failed**. This is an engine-run test result, not Android device QA or a release build.
