# Harvest Haven

An original cozy fantasy top-down farming and exploration RPG built with Godot 4 and GDScript, designed for Android landscape play.

## Project status

This repository is the clean rewrite foundation. It currently contains the project boot scene and the first shared core services. It is not yet a playable game.

The old prototype and the three CC0 Pixemith art packs remain separate reference materials until their assets are integrated deliberately and validated.

## Open in Godot

1. Open the Godot Project Manager.
2. Import this repository folder by selecting its `project.godot` file.
3. Open the project and run the main scene.

## Run core tests

With a Godot 4 executable available:

```sh
godot --headless --path . --script res://tests/run_tests.gd
```

## Architecture principles

- Original identity; references are inspiration, not templates to copy.
- Native Godot project, mobile-first landscape controls and UI.
- Gameplay systems are separated by responsibility.
- Mutations are guarded and saves are versioned/recoverable.
- A milestone is not runtime-verified until it has actually been run in Godot.
