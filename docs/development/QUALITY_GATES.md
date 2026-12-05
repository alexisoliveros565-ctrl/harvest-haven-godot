# Quality gates

Every gameplay milestone must pass the applicable checks before it is marked complete.

## 1. Source review

- Clear ownership and boundaries between systems.
- No hidden mutations that bypass domain rules.
- Defensive handling of invalid data and missing dependencies.
- No broken resource paths or untracked binary assets.

## 2. Automated checks

- Run the project test runner in Godot 4 headless mode.
- Add regression tests for every discovered bug.
- Preserve the test output and exact engine version used.

## 3. Godot validation

- Import the project in the target Godot 4 editor.
- Run the main scene and inspect the debugger for errors and warnings.
- Exercise each acceptance path in the running game.

## 4. Android validation

- Launch on the target Android device.
- Check landscape orientation, safe areas, touch input, readability, memory, and frame pacing.
- Do not call an APK release-ready until install and gameplay are confirmed on-device.

**Boundary:** Static review is not runtime testing. A self-review is not an independent review. A successful commit is not proof that the project imports or runs.
