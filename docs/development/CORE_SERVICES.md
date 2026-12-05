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

## Test runner

Run from the project directory using a Godot 4 executable:

```sh
godot --headless --path . --script res://tests/run_tests.gd
```

The runner uses no third-party test framework. It checks currency transactions, energy bounds, day progression, save/load, and rejection of invalid state data.

## Validation boundary

The source and test cases have been authored, but they have not yet been executed in the Godot runtime in this workspace. A successful GitHub commit is not proof of a successful Godot import or Android launch. Do not mark runtime or device gates complete until those checks have actually run.
