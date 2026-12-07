# Development playbook

This is the working method for building Harvest Haven. It applies the game's development lessons to the actual Godot project rather than treating a tutorial as a complete solution.

## 1. Keep the engine; learn it deeply

**Decision:** Continue with Godot 4.7 and GDScript.

Godot already owns the project's scenes, 2D physics, animation, rendering, audio, resources and Android export. Switching engines or rewriting the project in a plain IDE would add migration risk without solving a current player problem.

Use the official [Godot 4.7 documentation](https://docs.godotengine.org/en/4.7/) as the technical reference. Use the project itself as the example of how systems fit together.

## 2. Avoid tutorial autopilot

Tutorials are references, not proof of understanding. For every new technique:

1. State the feature and the player-visible result before writing code.
2. Find the relevant Godot documentation and inspect the closest existing project pattern.
3. Explain what each new node, resource, variable, signal and function owns.
4. Build the smallest useful version in the actual project.
5. Recreate or adapt the feature without blindly copying the tutorial.
6. Add a test for the expected behavior and at least one failure/edge case.
7. Run the project and inspect errors before calling the feature complete.

Before accepting a code change, be able to answer:
- Which node owns this behavior?
- Which system owns the authoritative state?
- What calls this function, and through which signal or input?
- What happens when a dependency or target is missing?
- What happens when the player taps twice, leaves the zone or closes the app?
- Which test proves the intended behavior?

If those questions cannot be answered, the feature needs more investigation.

## 3. Build the gameplay loop before expanding the art workload

The current visual identity is established: top-down 16px pixel art, warm natural colors, readable silhouettes and restrained effects.

Use the existing assets first. The approved asset sources, exact licenses, imported files and pending downloads are tracked in `assets/ASSET_CATALOG.json` and `assets/LICENSES.md`.

- Prefer CC0 1.0 or a clearly documented public-domain grant.
- Verify the exact files are present in the free download; never assume a free sampler includes its paid pack.
- Inspect palette, tile size, transparency, animation frames and collision fit before scene integration.
- Keep the previous asset as a fallback until the replacement passes import, scene and regression checks.
- Do not spend a milestone creating a large custom sprite set when the gameplay mechanic itself is not working.

The same principle applies to audio. The current AudioManager already provides generated music/ambience and gameplay feedback sounds. Add external music only after checking the license, loop points, volume and zone fit on an actual phone.

## 4. Design choices must be recorded

Use [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) for choices that affect player feel: camera behavior, starting/arrival points, movement, interaction timing, dialogue presentation, audio, failure rules and visual direction.

A design decision should include:
- the current behavior;
- the reason a player benefits from it;
- the code and test that own it;
- whether it is implemented, deferred or still needs playtesting.

Keep implementation constants in the authoritative gameplay rules and tests. Do not let documentation drift away from code.

## 5. Keep systems understandable

Follow the existing separation:
- `scripts/core/` — state, persistence, event contracts and world ownership.
- `scripts/systems/` — farming, gathering, economy and daily commissions.
- `scripts/player/` — movement and player interaction intent.
- `scripts/world/` — scenery, zone presentation, NPC motion and effects.
- `scripts/ui/` — HUD and player-facing controls.
- `scripts/audio/` — centralized sound ownership.
- `data/` and `assets/` — definitions and licensed content.
- `tests/` — regression and smoke tests.

Avoid putting authoritative currency, inventory, crop or save mutations in UI scripts. Prefer existing typed signals and system APIs over adding another global singleton.

## 6. Make progress visible

For each milestone:
1. Write the goal and acceptance criteria.
2. Implement one coherent feature.
3. Add/update tests and run the full applicable suite.
4. Record what changed, what passed and what remains unverified in `IMPLEMENTATION_STATUS.md`.
5. Commit to the active feature branch with a descriptive message.
6. Keep `main` untouched until an explicit merge decision.

A task is not complete just because code was written. Record both visible player improvements and behind-the-scenes work such as data migration, tests and asset validation.

## 7. Use a real feedback loop

Automated checks catch regressions, but they cannot judge whether a control feels comfortable, a scene reads clearly or a sound is irritating after repeated play.

Use [PLAYTEST_CHECKLIST.md](PLAYTEST_CHECKLIST.md) for physical Android checks. Capture the build commit, exact steps, expected result, actual result and screenshot for each issue. Turn confirmed issues into regression tests.

When the basic loop is stable, invite a small number of players to try a focused build and ask for specific feedback. Keep feedback about a concrete task or moment; do not expand the project just because a suggestion sounds exciting. Public publishing, marketing and monetization come after the core experience and release QA are ready.

## 8. Definition of done

A gameplay feature is done only when:
- its player-facing behavior is clear;
- code ownership and failure paths are understood;
- project import and scene boot pass;
- relevant automated tests pass;
- the feature has been exercised in a running game;
- Android behavior is checked when touch, rendering, sound or persistence is affected;
- documentation and implementation status match the shipped code.
