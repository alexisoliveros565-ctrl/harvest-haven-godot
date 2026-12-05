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
