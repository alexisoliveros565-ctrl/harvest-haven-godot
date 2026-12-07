# Harvest Haven - Gameplay Rules

This document is the authoritative design and implementation contract for the current playable slice. The shared constants live in scripts/core/game_rules.gd; system scripts enforce the same values. A future rule change must update both the rule spec and its automated tests.

## 1. Core world and system rules

### Movement and world physics
- The world is a top-down 2D tile world with a 16 x 16 pixel tile scale.
- The player moves in four directions at 92 world pixels per second.
- Keyboard and virtual joystick input share the same movement vector. Diagonal vectors are normalized, so diagonal movement is not faster than straight movement.
- Godot CharacterBody2D collision is authoritative. Walls, rivers and solid props block movement; zone gates and the farmhouse entrance are deliberate transitions.
- The player has no jump, dash, combat dodge or sprint in the current slice.
- One interaction targets the tile directly in front of the player. Repeated interaction requests are throttled by a 0.18-second input cooldown.

### Time and daily boundaries
- A new world starts at Day 1, 6:00 AM.
- The shared clock advances 3 in-game minutes per real second while gameplay is active.
- Night begins at 8:00 PM. A day rolls over at 6:00 AM.
- Sleeping is available only inside the farmhouse, within 28 pixels of the bed, at or after 8:00 PM. Sleeping advances to the next day and restores energy.
- The clock pauses while the app is paused or being closed. Menus and dialogue do not create extra days.
- The day counter has a technical upper bound of 2,147,483,647; it is not a practical gameplay timer.

### Resource and economy constraints
- Energy is capped at 100 and cannot become negative. A failed action spends nothing.
- Coins are bounded from 0 to 999,999,999. Transactions cannot overdraw or overflow this balance.
- Inventory has 24 item slots. Each item stack is capped at 99.
- Inventory and shop transactions are all-or-nothing: insufficient space, stock, funds or capacity rejects the transaction without partial loss.
- Crops do not wither, spoil or disappear if a day is missed. Untended crops simply do not grow until watered.
- Gatherable resources remain depleted until their own regrowth timer completes.

### Forbidden state changes
Gameplay systems must reject negative balances, energy underflow, currency overflow, unknown item IDs, invalid crop states, duplicate same-day watering, duplicate daily-order claims, out-of-range interactions and impossible save values. UI code must not edit coins, inventory, crop data or progression counters directly.

## 2. Mechanic rules

### Action costs and requirements

| Action | Requirements | Energy | Result |
|---|---|---:|---|
| Till soil | One of the 35 farm plot tiles; front-tile interaction | 3 | Creates a tilled plot |
| Plant turnip | Tilled plot and 1 turnip seed | 1 | Starts a turnip crop |
| Water crop | Planted, not already watered today | 2 | Marks it watered |
| Harvest turnip | Mature crop and 1 free inventory capacity | 1 | Adds 1 turnip |
| Chop tree | Available tree and enough inventory capacity | 4 | Adds 2 wood |
| Pick blueberries | Available bush and enough inventory capacity | 1 | Adds 2 blueberries |
| Gather wild herb | Available herb patch and enough inventory capacity | 1 | Adds 1 wild herb |

The farm field occupies tile coordinates (8, 23) through (14, 27), inclusive. Turnips mature after three day rollovers on which the crop is watered. Rain automatically waters growing crops and does not consume player energy. Watering the same crop twice on one day is forbidden.

### Regrowth and delivery
- Trees and blueberry bushes regrow after 3 days.
- Wild herb patches regrow after 2 days.
- Village delivery requests rotate daily: 4 wood for 40 coins; 4 blueberries for 52 coins; 3 wild herbs for 38 coins; or 3 turnips for 62 coins.
- Only one delivery can be claimed per day. A request that is not completed simply rotates on the next day; there is no penalty.
- Shop trades allow quantities from 1 to 99 and must pass both inventory and currency preflight checks.

## 3. Win and progression conditions

Harvest Haven is an open-ended life-sim RPG, not a level-based game with a single credits-triggering win. Its first chapter milestone is Valley Steward.

To complete the chapter, the player must:
1. Harvest at least 10 turnips in total.
2. Complete at least 3 village delivery requests across any number of days.
3. Discover all 5 regions: Harvest Farm, Bluebell Village, Whispering Woods, Bluebell Lake and Stonefall Mine.

The chapter is complete only when all three conditions are true. The game then continues in free play; crops, gathering, exploration, deliveries and trading remain available. Earlier milestones are First Harvest (1 turnip), Trusted Neighbor (3 deliveries) and Valley Explorer (all 5 regions).

## 4. Defeat and failure conditions

There is no death, combat defeat or permanent game-over state in the current design. The game is intended to remain welcoming and recoverable.

A single action can fail when:
- Energy is below that action's cost.
- The target is outside the farm plot or interaction range.
- The crop is not in the required state, or has already been watered that day.
- The player lacks the required seed, item, inventory slot or coins.
- A resource is currently depleted.
- A daily order is incomplete, already claimed, or its reward would exceed the coin cap.

Action failures do not remove items, coins or energy. The player can recover by resting, waiting for regrowth, making inventory room, gathering the requested goods or trying again the next day. Corrupt saves are handled by the existing backup recovery system.

## 5. Design references and adaptation

- Stardew Valley: use a readable day/energy loop, meaningful sleep and daily rhythms. Harvest Haven currently advances 3 in-game minutes per real second.
- Animal Crossing: New Horizons: use low-pressure daily discovery and collection. Harvest Haven does not punish players for missing a day or leaving crops unattended.
- Roots of Pacha: make shared village progress a reason to explore and contribute. Harvest Haven expresses this through region discovery and delivery milestones.
- Sun Haven: its optional stamina and invincibility settings demonstrate that comfort settings can belong in a fantasy farming game. Harvest Haven currently retains its energy economy and avoids death rather than copying a separate difficulty mode.

These are design references, not copied assets, characters, dialogue, maps or quest text.
