# Harvest Haven Event Bus Contract

The project has one global `EventBus` autoload. It distributes cross-system facts after an authoritative system has committed a state change. It is not a replacement for local signals used by a renderer or a nearby UI view.

## Ownership

- `FarmingSystem` owns plot state. It continues to emit `plot_changed`, `plot_removed`, `plots_reset` and `action_result` for the farm renderer and interaction UI. It also publishes `soil_tilled`, `crop_planted`, `crop_watered`, `crop_harvested` and `crop_growth_advanced` to the global bus.
- `Inventory` owns item stacks. Direct additions/removals publish `inventory_item_added` and `inventory_item_removed` after the new stack total is stored.
- `EconomySystem` owns shop transactions. It publishes `shop_transaction_completed` only after coin and item changes both succeed; rejected transactions publish `shop_transaction_failed`.

## Commit rule

Listeners must treat global events as notifications of committed state, not requests. Validation failures never publish success events. Shop transactions suppress intermediate inventory events while their item mutation is staged, then publish the inventory change and shop completion after the money/item pair commits. A defensive rollback publishes no successful shop or inventory mutation event.

## Payloads

- `soil_tilled(cell)`
- `crop_planted(cell, crop_id)`
- `crop_watered(cell, crop_id, source)` where source is `player` or `rain`
- `crop_harvested(cell, crop_id, quantity)`
- `crop_growth_advanced(cell, crop_id, days_grown, is_ready)`
- `inventory_item_added(item_id, amount, new_total)`
- `inventory_item_removed(item_id, amount, remaining)`
- `shop_transaction_completed(action, item_id, quantity, coin_amount, new_balance)` where action is `buy` or `sell`
- `shop_transaction_failed(message)`

## Extension rules

1. Add an event only when another independent system needs to react to it.
2. Emit after authoritative state has changed successfully.
3. Keep local rendering signals local; do not make the EventBus a substitute for every node signal.
4. Use explicit typed payloads. Avoid generic stringly-typed event dictionaries.
5. Add regression coverage for both the success event and the absence of success events on failure/rollback.
6. Keep event handlers short; heavy work should be queued or delegated to an owning system.
