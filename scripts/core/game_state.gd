extends Node

## Authoritative session state for values shared by gameplay systems.

const STARTING_COINS: int = 100
const MAX_COINS: int = 999_999_999
const MAX_ENERGY: int = 100
const MAX_DAY: int = 2_147_483_647

var coins: int = STARTING_COINS
var day: int = 1
var energy: int = MAX_ENERGY


func reset_new_game(starting_coins: int = STARTING_COINS) -> void:
	var previous_coins := coins
	var previous_energy := energy
	var previous_day := day

	coins = clampi(starting_coins, 0, MAX_COINS)
	day = 1
	energy = MAX_ENERGY

	var events := get_node_or_null("/root/EventBus")
	if events == null:
		return
	if previous_coins != coins:
		events.emit_signal("coins_changed", coins, coins - previous_coins)
	if previous_energy != energy:
		events.emit_signal("energy_changed", energy, energy - previous_energy)
	if previous_day != day:
		events.emit_signal("day_changed", day, previous_day)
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

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("day_changed", day, previous_day)
		if energy != previous_energy:
			events.emit_signal("energy_changed", energy, energy - previous_energy)
	return true


func export_save_data() -> Dictionary:
	return {"coins": coins, "day": day, "energy": energy}


func validate_save_data(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var coins_value: Variant = _as_integer(data.get("coins"))
	var day_value: Variant = _as_integer(data.get("day"))
	var energy_value: Variant = _as_integer(data.get("energy"))
	if coins_value == null or day_value == null or energy_value == null:
		return false
	var new_coins := int(coins_value)
	var new_day := int(day_value)
	var new_energy := int(energy_value)
	return (
		new_coins >= 0 and new_coins <= MAX_COINS
		and new_day >= 1 and new_day <= MAX_DAY
		and new_energy >= 0 and new_energy <= MAX_ENERGY
	)


func apply_save_data(data: Variant) -> bool:
	if not validate_save_data(data):
		return false

	var new_coins := int(_as_integer(data["coins"]))
	var new_day := int(_as_integer(data["day"]))
	var new_energy := int(_as_integer(data["energy"]))
	var old_coins := coins
	var old_day := day
	var old_energy := energy

	coins = new_coins
	day = new_day
	energy = new_energy

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		if coins != old_coins:
			events.emit_signal("coins_changed", coins, coins - old_coins)
		if day != old_day:
			events.emit_signal("day_changed", day, old_day)
		if energy != old_energy:
			events.emit_signal("energy_changed", energy, energy - old_energy)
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
