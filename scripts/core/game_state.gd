extends Node

## Authoritative session state for values shared by gameplay systems.

const STARTING_COINS: int = 100
const MAX_COINS: int = 999_999_999
const MAX_ENERGY: int = 100
const MAX_DAY: int = 2_147_483_647
const START_CLOCK_MINUTES: int = 6 * 60
const MINUTES_PER_REAL_SECOND: float = 3.0
const NIGHT_START_MINUTES: int = 20 * 60
const MORNING_MINUTES: int = 6 * 60

var coins: int = STARTING_COINS
var day: int = 1
var energy: int = MAX_ENERGY
var clock_minutes: int = START_CLOCK_MINUTES
var clock_running: bool = false
var daily_order_completed_day: int = 0
var _clock_fraction: float = 0.0


func reset_new_game(starting_coins: int = STARTING_COINS) -> void:
	var previous_coins := coins
	var previous_energy := energy
	var previous_day := day
	var previous_clock := clock_minutes

	coins = clampi(starting_coins, 0, MAX_COINS)
	day = 1
	energy = MAX_ENERGY
	clock_minutes = START_CLOCK_MINUTES
	daily_order_completed_day = 0
	_clock_fraction = 0.0

	var events := get_node_or_null("/root/EventBus")
	if events == null:
		return
	if previous_coins != coins:
		events.emit_signal("coins_changed", coins, coins - previous_coins)
	if previous_energy != energy:
		events.emit_signal("energy_changed", energy, energy - previous_energy)
	if previous_day != day:
		events.emit_signal("day_changed", day, previous_day)
	if previous_clock != clock_minutes:
		_emit_time_changed()
	events.emit_signal("state_reset")


func can_add_coins(amount: int) -> bool:
	return amount > 0 and amount <= MAX_COINS - coins


func add_coins(amount: int) -> bool:
	if not can_add_coins(amount):
		return false

	coins += amount
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("coins_changed", coins, amount)
	return true


func spend_coins(amount: int) -> bool:
	if amount <= 0 or amount > coins:
		return false

	coins -= amount
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("coins_changed", coins, -amount)
	return true


func spend_energy(amount: int) -> bool:
	if amount <= 0 or amount > energy:
		return false

	energy -= amount
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("energy_changed", energy, -amount)
	return true


func restore_energy(amount: int) -> bool:
	if amount <= 0 or energy >= MAX_ENERGY:
		return false

	var restored := mini(amount, MAX_ENERGY - energy)
	if restored <= 0:
		return false

	energy += restored
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("energy_changed", energy, restored)
	return true


func advance_day() -> bool:
	if day >= MAX_DAY:
		return false

	var previous_day := day
	var previous_energy := energy
	day += 1
	energy = MAX_ENERGY
	clock_minutes = START_CLOCK_MINUTES
	_clock_fraction = 0.0

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("day_changed", day, previous_day)
		if energy != previous_energy:
			events.emit_signal("energy_changed", energy, energy - previous_energy)
	_emit_time_changed()
	return true



func _process(delta: float) -> void:
	if not clock_running or delta <= 0.0:
		return
	_clock_fraction += delta * MINUTES_PER_REAL_SECOND
	var minutes_to_advance := int(floor(_clock_fraction))
	if minutes_to_advance <= 0:
		return
	_clock_fraction -= float(minutes_to_advance)
	for index in range(minutes_to_advance):
		var previous_minute := clock_minutes
		clock_minutes = posmod(clock_minutes + 1, 1440)
		if previous_minute == MORNING_MINUTES - 1 and clock_minutes == MORNING_MINUTES:
			var remaining_fraction := _clock_fraction
			advance_day()
			_clock_fraction = remaining_fraction
		else:
			_emit_time_changed()


func set_clock_running(value: bool) -> void:
	clock_running = value


func set_clock_minutes(value: int) -> bool:
	if value < 0 or value >= 1440:
		return false
	clock_minutes = value
	_clock_fraction = 0.0
	_emit_time_changed()
	return true


func get_clock_text() -> String:
	var hour24 := int(clock_minutes / 60)
	var minute := clock_minutes % 60
	var hour12 := hour24 % 12
	if hour12 == 0:
		hour12 = 12
	var suffix := "AM" if hour24 < 12 else "PM"
	return "%d:%02d %s" % [hour12, minute, suffix]


func is_night() -> bool:
	return clock_minutes >= NIGHT_START_MINUTES or clock_minutes < MORNING_MINUTES


func get_daylight_strength() -> float:
	var hour := float(clock_minutes) / 60.0
	if hour < 5.0:
		return 0.0
	if hour < 8.0:
		return smoothstep(5.0, 8.0, hour)
	if hour < 17.0:
		return 1.0
	if hour < 20.0:
		return 1.0 - smoothstep(17.0, 20.0, hour)
	return 0.0


func get_daylight_tint() -> Color:
	var night := Color(0.62, 0.68, 0.82, 1.0)
	var dawn := Color(1.0, 0.90, 0.77, 1.0)
	var dusk := Color(0.91, 0.70, 0.58, 1.0)
	var hour := float(clock_minutes) / 60.0
	if hour < 5.0:
		return night
	if hour < 8.0:
		return night.lerp(dawn, smoothstep(5.0, 8.0, hour))
	if hour < 17.0:
		return Color.WHITE
	if hour < 20.0:
		return Color.WHITE.lerp(dusk, smoothstep(17.0, 20.0, hour))
	return dusk.lerp(night, smoothstep(20.0, 24.0, hour))


func has_completed_daily_order() -> bool:
	return daily_order_completed_day == day


func mark_daily_order_completed() -> bool:
	if day < 1 or has_completed_daily_order():
		return false
	daily_order_completed_day = day
	return true


func sleep_until_morning() -> bool:
	if not is_night():
		return false
	return advance_day()


func _emit_time_changed() -> void:
	var events := get_node_or_null("/root/EventBus")
	if events != null and events.has_signal("time_changed"):
		events.emit_signal("time_changed", clock_minutes, get_clock_text(), is_night())


func export_save_data() -> Dictionary:
	return {"coins": coins, "day": day, "energy": energy, "clock_minutes": clock_minutes, "daily_order_completed_day": daily_order_completed_day}


func validate_save_data(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var coins_value: Variant = _as_integer(data.get("coins"))
	var day_value: Variant = _as_integer(data.get("day"))
	var energy_value: Variant = _as_integer(data.get("energy"))
	var clock_value: Variant = _as_integer(data.get("clock_minutes", START_CLOCK_MINUTES))
	var completed_order_value: Variant = _as_integer(data.get("daily_order_completed_day", 0))
	if coins_value == null or day_value == null or energy_value == null or clock_value == null or completed_order_value == null:
		return false
	var new_coins := int(coins_value)
	var new_day := int(day_value)
	var new_energy := int(energy_value)
	var new_clock := int(clock_value)
	var completed_order_day := int(completed_order_value)
	return (
		new_coins >= 0 and new_coins <= MAX_COINS
		and new_day >= 1 and new_day <= MAX_DAY
		and new_energy >= 0 and new_energy <= MAX_ENERGY
		and new_clock >= 0 and new_clock < 1440
		and completed_order_day >= 0 and completed_order_day <= new_day
	)


func apply_save_data(data: Variant) -> bool:
	if not validate_save_data(data):
		return false

	var new_coins := int(_as_integer(data["coins"]))
	var new_day := int(_as_integer(data["day"]))
	var new_energy := int(_as_integer(data["energy"]))
	var new_clock := int(_as_integer(data.get("clock_minutes", START_CLOCK_MINUTES)))
	var new_completed_order_day := int(_as_integer(data.get("daily_order_completed_day", 0)))
	var old_coins := coins
	var old_day := day
	var old_energy := energy
	var old_clock := clock_minutes

	coins = new_coins
	day = new_day
	energy = new_energy
	clock_minutes = new_clock
	daily_order_completed_day = new_completed_order_day
	_clock_fraction = 0.0

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		if coins != old_coins:
			events.emit_signal("coins_changed", coins, coins - old_coins)
		if day != old_day:
			events.emit_signal("day_changed", day, old_day)
		if energy != old_energy:
			events.emit_signal("energy_changed", energy, energy - old_energy)
	if clock_minutes != old_clock:
		_emit_time_changed()
	return true


func _as_integer(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) != TYPE_FLOAT:
		return null
	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return null
	return int(number)
