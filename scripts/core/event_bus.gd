extends Node

## Global, typed event channel. Systems communicate through signals rather than
## depending directly on each other's scene nodes.

signal coins_changed(new_total: int, delta: int)
signal energy_changed(new_total: int, delta: int)
signal day_changed(new_day: int, previous_day: int)
signal weather_changed(weather_name: String)
signal time_changed(clock_minutes: int, clock_text: String, is_night: bool)
signal state_reset
signal save_succeeded(path: String)
signal save_failed(reason: String)
signal save_loaded(path: String)

# Farming domain events. These fire only after the corresponding state change commits.
signal soil_tilled(cell: Vector2i)
signal crop_planted(cell: Vector2i, crop_id: String)
signal crop_watered(cell: Vector2i, crop_id: String, source: String)
signal crop_harvested(cell: Vector2i, crop_id: String, quantity: int)
signal crop_growth_advanced(cell: Vector2i, crop_id: String, days_grown: int, is_ready: bool)

# Inventory events report the committed stack total after each direct mutation.
signal inventory_item_added(item_id: String, amount: int, new_total: int)
signal inventory_item_removed(item_id: String, amount: int, remaining: int)

# Shop events are emitted only after a transaction has fully succeeded or failed.
signal shop_transaction_completed(action: String, item_id: String, quantity: int, coin_amount: int, new_balance: int)
signal shop_transaction_failed(message: String)
