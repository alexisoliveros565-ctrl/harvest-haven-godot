extends RefCounted

## Authoritative balance and world rules for Harvest Haven.
## Gameplay systems reference these values instead of maintaining local copies.

const TILE_SIZE: int = 16
const PLAYER_MOVE_SPEED: float = 92.0
const INTERACTION_RANGE_TILES: int = 1
const INTERACTION_COOLDOWN_SECONDS: float = 0.18

const STARTING_COINS: int = 100
const MAX_COINS: int = 999_999_999
const MAX_ENERGY: int = 100
const MAX_DAY: int = 2_147_483_647
const START_CLOCK_MINUTES: int = 6 * 60
const MINUTES_PER_REAL_SECOND: float = 3.0
const NIGHT_START_MINUTES: int = 20 * 60
const MORNING_MINUTES: int = 6 * 60

const INVENTORY_SLOTS: int = 24
const ITEM_STACK_LIMIT: int = 99
const MAX_TRANSACTION_QUANTITY: int = 99

const FARM_MIN_CELL: Vector2i = Vector2i(8, 23)
const FARM_MAX_CELL: Vector2i = Vector2i(14, 27)
const TURNIP_GROW_DAYS: int = 3
const WOOD_PER_TREE: int = 2
const BLUEBERRIES_PER_BUSH: int = 2
const HERBS_PER_PATCH: int = 1
const WOOD_REGROW_DAYS: int = 3
const BLUEBERRY_REGROW_DAYS: int = 3
const HERB_REGROW_DAYS: int = 2
const COST_TILL: int = 3
const COST_PLANT: int = 1
const COST_WATER: int = 2
const COST_HARVEST: int = 1
const COST_WOOD_TREE: int = 4
const COST_BLUEBERRY_BUSH: int = 1
const COST_WILD_HERB_PATCH: int = 1
const ENERGY_COSTS: Dictionary = {
    "till": COST_TILL,
    "plant": COST_PLANT,
    "water": COST_WATER,
    "harvest": COST_HARVEST,
    "wood_tree": COST_WOOD_TREE,
    "blueberry_bush": COST_BLUEBERRY_BUSH,
    "wild_herb_patch": COST_WILD_HERB_PATCH
}
const RESOURCE_PROFILES: Dictionary = {
    "wood_tree": {
        "item_id": "wood", "amount": WOOD_PER_TREE, "energy": COST_WOOD_TREE,
        "regrow_days": WOOD_REGROW_DAYS, "display": "wood"
    },
    "blueberry_bush": {
        "item_id": "blueberry", "amount": BLUEBERRIES_PER_BUSH, "energy": COST_BLUEBERRY_BUSH,
        "regrow_days": BLUEBERRY_REGROW_DAYS, "display": "blueberries"
    },
    "wild_herb_patch": {
        "item_id": "wild_herb", "amount": HERBS_PER_PATCH, "energy": COST_WILD_HERB_PATCH,
        "regrow_days": HERB_REGROW_DAYS, "display": "wild herb"
    }
}

const REGION_COUNT: int = 5
const JOURNEY_TURNIP_GOAL: int = 10
const JOURNEY_ORDER_GOAL: int = 3
const JOURNEY_REGION_GOAL: int = REGION_COUNT
const MAX_PROGRESS_COUNTER: int = 1_000_000
const JOURNEY_MILESTONE_TITLES: Dictionary = {
    "first_harvest": "First Harvest",
    "trusted_neighbor": "Trusted Neighbor",
    "valley_explorer": "Valley Explorer",
    "valley_steward": "Valley Steward"
}
const JOURNEY_MILESTONE_IDS: Array[String] = [
    "first_harvest", "trusted_neighbor", "valley_explorer", "valley_steward"
]
