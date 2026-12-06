extends Node

const GameRules = preload("res://scripts/core/game_rules.gd")

## Authoritative session state for values shared by gameplay systems.

const STARTING_COINS: int = GameRules.STARTING_COINS
const MAX_COINS: int = GameRules.MAX_COINS
const MAX_ENERGY: int = GameRules.MAX_ENERGY
const MAX_DAY: int = GameRules.MAX_DAY
const START_CLOCK_MINUTES: int = GameRules.START_CLOCK_MINUTES
const MINUTES_PER_REAL_SECOND: float = GameRules.MINUTES_PER_REAL_SECOND
const NIGHT_START_MINUTES: int = GameRules.NIGHT_START_MINUTES
const MORNING_MINUTES: int = GameRules.MORNING_MINUTES

var coins: int = STARTING_COINS
var day: int = 1
var energy: int = MAX_ENERGY
var clock_minutes: int = START_CLOCK_MINUTES
var clock_running: bool = false
var daily_order_completed_day: int = 0
var total_turnips_harvested: int = 0
var total_daily_orders_completed: int = 0
var discovered_zone_count: int = 0
var _journey_milestones: Array[String] = []
var _clock_fraction: float = 0.0

signal journey_progress_changed(progress: Dictionary)
signal milestone_unlocked(milestone_id: String, title: String)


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
	total_turnips_harvested = 0
	total_daily_orders_completed = 0
	discovered_zone_count = 0
	_journey_milestones.clear()
	_clock_fraction = 0.0
	_refresh_journey_progress(false)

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


func record_turnip_harvested(amount: int = 1) -> bool:
	if amount <= 0 or amount > GameRules.MAX_PROGRESS_COUNTER - total_turnips_harvested:
		return false
	total_turnips_harvested += amount
	_refresh_journey_progress(true)
	return true


func record_daily_order_completed(amount: int = 1) -> bool:
	if amount <= 0 or amount > GameRules.MAX_PROGRESS_COUNTER - total_daily_orders_completed:
		return false
	total_daily_orders_completed += amount
	_refresh_journey_progress(true)
	return true


func set_discovered_zone_count(count: int) -> void:
	var next_count := clampi(count, 0, GameRules.REGION_COUNT)
	if discovered_zone_count == next_count:
		return
	discovered_zone_count = next_count
	_refresh_journey_progress(true)


func get_journey_progress() -> Dictionary:
	return {
		"turnips": total_turnips_harvested,
		"turnip_goal": GameRules.JOURNEY_TURNIP_GOAL,
		"orders": total_daily_orders_completed,
		"order_goal": GameRules.JOURNEY_ORDER_GOAL,
		"regions": discovered_zone_count,
		"region_goal": GameRules.JOURNEY_REGION_GOAL,
		"milestones": _journey_milestones.duplicate(),
		"chapter_complete": is_journey_complete()
	}


func is_journey_complete() -> bool:
	return (
		total_turnips_harvested >= GameRules.JOURNEY_TURNIP_GOAL
		and total_daily_orders_completed >= GameRules.JOURNEY_ORDER_GOAL
		and discovered_zone_count >= GameRules.JOURNEY_REGION_GOAL
	)


func _refresh_journey_progress(emit_new_milestones: bool) -> void:
	var candidates: Array[Dictionary] = [
		{"id": "first_harvest", "unlocked": total_turnips_harvested >= 1},
		{"id": "trusted_neighbor", "unlocked": total_daily_orders_completed >= GameRules.JOURNEY_ORDER_GOAL},
		{"id": "valley_explorer", "unlocked": discovered_zone_count >= GameRules.REGION_COUNT},
		{"id": "valley_steward", "unlocked": is_journey_complete()}
	]
	for candidate in candidates:
		var milestone_id: String = str(candidate["id"])
		if not bool(candidate["unlocked"]) or _journey_milestones.has(milestone_id):
			continue
		_journey_milestones.append(milestone_id)
		if emit_new_milestones:
			milestone_unlocked.emit(milestone_id, str(GameRules.JOURNEY_MILESTONE_TITLES[milestone_id]))
	journey_progress_changed.emit(get_journey_progress())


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
	return {
		"coins": coins,
		"day": day,
		"energy": energy,
		"clock_minutes": clock_minutes,
		"daily_order_completed_day": daily_order_completed_day,
		"total_turnips_harvested": total_turnips_harvested,
		"total_daily_orders_completed": total_daily_orders_completed,
		"discovered_zone_count": discovered_zone_count,
		"journey_milestones": _journey_milestones.duplicate()
	}


func validate_save_data(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var coins_value: Variant = _as_integer(data.get("coins"))
	var day_value: Variant = _as_integer(data.get("day"))
	var energy_value: Variant = _as_integer(data.get("energy"))
	var clock_value: Variant = _as_integer(data.get("clock_minutes", START_CLOCK_MINUTES))
	var completed_order_value: Variant = _as_integer(data.get("daily_order_completed_day", 0))
	var turnips_value: Variant = _as_integer(data.get("total_turnips_harvested", 0))
	var orders_value: Variant = _as_integer(data.get("total_daily_orders_completed", 0))
	var regions_value: Variant = _as_integer(data.get("discovered_zone_count", 0))
	var milestones_value: Variant = data.get("journey_milestones", [])
	if coins_value == null or day_value == null or energy_value == null or clock_value == null or completed_order_value == null:
		return false
	if turnips_value == null or orders_value == null or regions_value == null:
		return false
	if int(turnips_value) < 0 or int(turnips_value) > GameRules.MAX_PROGRESS_COUNTER:
		return false
	if int(orders_value) < 0 or int(orders_value) > GameRules.MAX_PROGRESS_COUNTER:
		return false
	if int(regions_value) < 0 or int(regions_value) > GameRules.REGION_COUNT:
		return false
	if typeof(milestones_value) != TYPE_ARRAY or milestones_value.size() > GameRules.JOURNEY_MILESTONE_IDS.size():
		return false
	var seen_milestones: Dictionary = {}
	for milestone_id in milestones_value:
		if typeof(milestone_id) != TYPE_STRING:
			return false
		var milestone_key := str(milestone_id)
		if not GameRules.JOURNEY_MILESTONE_IDS.has(milestone_key):
			return false
		if seen_milestones.has(milestone_key):
			return false
		seen_milestones[milestone_key] = true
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
	var new_turnips := int(_as_integer(data.get("total_turnips_harvested", 0)))
	var new_orders := int(_as_integer(data.get("total_daily_orders_completed", 0)))
	var new_regions := int(_as_integer(data.get("discovered_zone_count", 0)))
	var new_milestones: Array[String] = []
	for milestone_id in data.get("journey_milestones", []):
		new_milestones.append(str(milestone_id))
	var old_coins := coins
	var old_day := day
	var old_energy := energy
	var old_clock := clock_minutes

	coins = new_coins
	day = new_day
	energy = new_energy
	clock_minutes = new_clock
	daily_order_completed_day = new_completed_order_day
	total_turnips_harvested = new_turnips
	total_daily_orders_completed = new_orders
	discovered_zone_count = new_regions
	_journey_milestones = new_milestones
	_clock_fraction = 0.0
	_refresh_journey_progress(false)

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
