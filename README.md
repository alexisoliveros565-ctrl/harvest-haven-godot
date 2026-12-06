# Harvest Haven

An original cozy fantasy top-down farming and exploration RPG built with Godot 4 and GDScript, designed for Android landscape play.

## Current playable slice

The current project includes a handcrafted farm-to-village route, player movement, touch joystick, tree regrowth, turnip farming, inventory, shop transactions, save services, and a first visual/audio feedback pass.

The visual/audio pass adds:
- Pixel-aligned rendering settings and a consistent forest/soil/water/gold palette.
- Slow ambient motes and pond highlights.
- Floating action/item feedback for farming and wood gathering.
- Original procedural sound effects for UI, footsteps, farming, gathering, coins, and sleeping.
- A compact status card, energy meter, message toast, and four-slot inventory hotbar.

This is still an early vertical slice, not a finished RPG. Fishing, mining, crafting, cooking, full NPC schedules, quests, interiors, additional regions, authored music, and Android export/QA remain future work.

## Open in Godot

1. Open the Godot Project Manager.
2. Import the repository folder by selecting its project.godot file.
3. Open the project and run the main scene.

## Gameplay rules

See docs/development/GAMEPLAY_RULES.md for world constraints, action costs, progression and defeat rules. The first chapter goal is Valley Steward: harvest 10 turnips, complete 3 daily deliveries, and discover all 5 regions. Completion unlocks free play rather than ending the game.

## Run core tests

With a Godot 4.7 executable available:

    godot --headless --editor --path . --quit
    godot --headless --path . --quit-after 2
    godot --headless --path . --script res://tests/run_tests.gd

The GitHub Actions workflow runs the full gameplay and visual-feedback smoke suite on pushes to main.

## Architecture principles

- Original identity; references are inspiration, not templates to copy.
- Native Godot project, mobile-first landscape controls and UI.
- Gameplay systems are separated by responsibility.
- Mutations are guarded and saves are versioned/recoverable.
- Visual feedback is separate from authoritative gameplay state.
- A milestone is not runtime-verified until it has actually been run in Godot.
