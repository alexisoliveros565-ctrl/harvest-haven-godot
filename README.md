# Harvest Haven

An original cozy fantasy top-down farming and exploration RPG built with Godot 4 and GDScript for Android landscape play.

## Current playable build

Harvest Haven is a playable vertical slice with real gameplay systems, not a mockup. It is still an early game in development, not a finished commercial release.

The current project includes:

- A main menu and world/save selection flow.
- A connected five-region world: Harvest Farm, Bluebell Village, Whispering Woods, Bluebell Lake and Stonefall Mine.
- Four-direction movement, a following Camera2D, virtual joystick controls and contextual touch actions.
- A working turnip loop: till, plant, water, wait through watered day changes, and harvest.
- Resource gathering with depletion and regrowth, including wood, blueberries and wild herbs.
- A 24-slot inventory, validated buy/sell transactions, a shop and a daily village request board.
- A farmhouse interior, proximity-based entrance/exit, a bed and day advancement through sleep.
- Village NPCs with proximity greetings and lightweight idle, patrol and work animations; five wandering hens in the farm paddock.
- A shared day/night clock, clear/cloudy/rain weather, rain-assisted crop watering, and region-aware ambience.
- A centralized AudioManager with generated day/night music, regional/weather ambience, original gameplay sound effects and a curated CC0 UI sound subset.
- A touch-accessible pause screen with Resume, Save World, persistent audio settings and Return to Title.
- Pooled pixel feedback and ambient effects, a location-aware map, inventory/shop overlays, and persistent settings.
- Versioned save data with recovery handling.

The first chapter goal is **Valley Steward**: harvest 10 turnips, complete 3 daily deliveries, and discover all 5 regions. Completing it unlocks free play rather than ending the game.

## What is still in development

The current world has more locations and characters than it has finished activities. In particular, these systems are not yet complete:

- Fishing and a complete mining/resource-progression loop.
- Crafting, cooking, farm-building upgrades and deeper long-term progression.
- Full NPC day schedules, branching conversations, friendship and character quests.
- A fully authored soundtrack and a final curated soundscape.
- Full manual QA on the target HONOR X9a, including real-device performance, touch feel, safe-area layout and save/restore.
- A release-signed production APK. The current Android package is a debug build.

A CI pass or a successful APK export does not prove that the game has been installed or played on a physical phone.

## Open in Godot

1. Open Godot Project Manager.
2. Import the repository folder by selecting `project.godot`.
3. Open the project and run the main scene.

The project is tested with Godot 4.7 and uses the GL Compatibility renderer.

## Run core checks

With a Godot 4.7 executable available:

```sh
godot --headless --editor --path . --quit
godot --headless --path . --quit-after 2
godot --headless --path . --script res://tests/run_tests.gd
```

GitHub Actions runs the import, boot and gameplay regression checks. The latest recorded core-check run for the current gameplay code passed all 17 workflow steps: [run 47624102431](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47624102431).

The previous ARM64 Android debug APK was exported from gameplay commit `f4a8a1b5ce2f6d06eca2a430e18a1ad87e0b2bbf`: [Android build run 47624199515](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47624199515). That APK predates the new pause menu; export the updated feature branch before testing the pause controls. Device installation and play-testing remain separate manual checks.

## Development documentation

- [Gameplay rules](docs/development/GAMEPLAY_RULES.md) — authoritative gameplay constants and constraints.
- [Design decisions](docs/development/DESIGN_DECISIONS.md) — why camera, input, dialogue, audio, world and progression behave as they do.
- [Development playbook](docs/development/DEVELOPMENT_PLAYBOOK.md) — documentation-first learning, small milestones, asset strategy and progress tracking.
- [Playtest checklist](docs/development/PLAYTEST_CHECKLIST.md) — repeatable Android and gameplay QA.
- [Implementation status](docs/development/IMPLEMENTATION_STATUS.md) — implemented, partial and pending work.
- [Quality gates](docs/development/QUALITY_GATES.md) — checks required before a milestone is called complete.
- [Pixel-art direction](docs/development/PIXEL_ART_DIRECTION.md), [composition and advanced UI workflow](docs/development/GAME_COMPOSITION_AND_ADVANCED_UI.md), [tilemap and sprite workflow](docs/development/TILEMAP_AND_SPRITE_PIPELINE.md), and [asset pipeline](docs/development/EXTERNAL_ASSET_PIPELINE.md) — world composition, UI architecture, visual constraints and licensed asset intake.

## Architecture principles

- Original identity: references are inspiration, not templates to copy.
- Use Godot scenes, nodes, resources and signals to keep responsibilities clear.
- Keep authoritative gameplay state out of presentation scripts.
- Validate state changes and preserve versioned, recoverable saves.
- Keep mobile controls readable and responsive without compromising pixel clarity.
- Prefer licensed assets with an exact recorded license; the canonical records are `assets/ASSET_CATALOG.json` and `assets/LICENSES.md`.
- A feature is not complete until its behavior, failure cases and regression checks are understood.
- Headless CI is not physical-device QA.
