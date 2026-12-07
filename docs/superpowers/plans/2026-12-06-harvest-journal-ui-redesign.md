# Harvest Journal UI Redesign Implementation Plan

> **For agentic workers:** Execute this plan natively in this session, task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give Harvest Haven one cohesive, detailed pixel-art interface across its title menu and gameplay HUD without changing gameplay behavior.

**Architecture:** Add a focused `HarvestUITheme` script that constructs and caches one shared Theme from the existing CC0 Pixemith wood Theme, defines palette tokens and reusable Theme type variations, and provides small shared style helpers. The menu and HUD keep their current scene/script architecture, node names and signal behavior, but use the shared Theme and a common visual hierarchy.

**Tech Stack:** Godot 4.7, GDScript 2.0, Theme, Theme type variations, StyleBoxFlat/StyleBoxTexture, existing Pixemith CC0 bitmap font and textures, GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-06-harvest-journal-ui-design.md`

## Global Constraints

- Godot 4.7; GDScript 2.0 only.
- 640×360 logical landscape viewport, 16×16 pixel art, nearest filtering, GL Compatibility.
- Preserve existing menu/gameplay signals, callback behavior, save schema and tested node paths.
- Pause/Map/Bag remain 48×48 with 4px gaps at the 640px reference width.
- Keep the existing Pixemith UI pack as the CC0 base; do not import unverified or paid assets.
- Use Container-driven layout for panel contents; screen-level roots may use anchors/offsets.
- Do not edit or merge `main`; work only on `feature/village-liveliness`.

## Review Focus

- A menu control and HUD control accidentally instantiate different Theme objects — test both roots reference the shared Theme.
- A button variant has a missing or identical state style — test normal/hover/pressed/disabled styles exist and visually differ.
- Menu buttons lose callbacks, or world creation/selection stops working — run the existing menu smoke test.
- HUD modal layering or gameplay input blocking changes — run visual feedback and shop UI smoke tests.
- Touch utility targets overlap or shrink — retain the existing rectangle assertions and verify the exact 48px toolbar target.

---

### Task 1: Add a UI theme regression test

**Files:**
- Create: `tests/ui_theme_smoke.gd`
- Test integration: `.github/workflows/godot-core-checks.yml`

**Interfaces:**
- Consumes: Existing `scenes/menu.tscn` and `scripts/ui/game_hud.gd`.
- Produces: A headless test proving shared Theme identity, named variations, button states and menu/HUD theme adoption.

- [ ] **Step 1: Write the failing test.** Instantiate the real menu and HUD, add them to a SceneTree, and assert that their UI roots share one Theme, named button/panel variations exist, and each button state has a StyleBox.
- [ ] **Step 2: Run the test against the current code.** Run `godot --headless --path . --script res://tests/ui_theme_smoke.gd`. Expected: fail on missing shared theme variations/identity, not on a parse or setup error.
- [ ] **Step 3: Register the test in CI.** Add a dedicated workflow step adjacent to the title-menu test.
- [ ] **Step 4: Re-run the test to confirm it still fails for the missing feature.**

### Task 2: Build the shared Harvest Journal Theme

**Files:**
- Create: `scripts/ui/harvest_ui_theme.gd`
- Test: `tests/ui_theme_smoke.gd`

**Interfaces:**
- Consumes: `res://pixemith_ui/pixemith_wood_theme.tres` and `res://pixemith_ui/pixemith_parchment_theme.tres`.
- Produces:
  - `static func get_shared_theme() -> Theme`
  - Palette constants for Ink, DeepForest, Moss, Sage, DarkWood, WarmWood, Parchment, Cream, Honey, Terracotta and MutedText.
  - Theme variations: `PrimaryButton`, `SecondaryButton`, `DangerButton`, `UtilityButton`, `WoodPanel`, `ParchmentPanel`, `DarkPanel`, `TitleLabel`, `SectionLabel`, `BodyLabel`, `MutedLabel`, `ValueLabel`.
  - Shared helpers for pixel panel/button StyleBoxes where a size-specific circular utility control is required.

- [ ] **Step 1: Add palette/variation assertions to the test.**
- [ ] **Step 2: Run the test and confirm those assertions fail against the current UI.**
- [ ] **Step 3: Implement the Theme builder.** Duplicate the existing wood Theme once, add type variations, add reusable primary/secondary/danger state styles, set label colors/sizes, reuse parchment and wood panel textures, and cache the Theme in a static variable.
- [ ] **Step 4: Re-run `ui_theme_smoke.gd` and verify the new theme-specific assertions pass.**

### Task 3: Rework the title menu

**Files:**
- Modify: `scripts/ui/main_menu.gd`
- Test: `tests/menu_smoke.gd`, `tests/ui_theme_smoke.gd`

**Interfaces:**
- Consumes: `HarvestUITheme.get_shared_theme()` and its named variants.
- Preserves: `GameTitle`, `MainMenuCard/MainButtons`, `NewWorldButton`, `ContinueButton`, `SelectWorldButton`, `SettingsButton`, `ExitButton`, all world panels and callbacks.

- [ ] **Step 1: Add behavior-oriented assertions** for menu theme identity, button variant assignment, readable minimum button heights, and root-level panel bounds.
- [ ] **Step 2: Run menu and UI tests** to verify the new expectations fail before the menu is updated.
- [ ] **Step 3: Apply the shared Theme.** Remove per-button Theme resources, assign Primary/Secondary/Danger variations, assign Wood/Parchment panel variations, and replace duplicated palette literals with centralized palette tokens.
- [ ] **Step 4: Improve the title/menu hierarchy.** Retain the animated pixel valley; add a framed title treatment, clearer subtitle/section rhythm, improved content padding and spacing, and distinct action importance. Keep all interactive cards within 640×360.
- [ ] **Step 5: Run `menu_smoke.gd` and `ui_theme_smoke.gd`.** Verify continue/new/select/settings/exit wiring and world registry behavior are unchanged.

### Task 4: Rework the in-game HUD and overlays

**Files:**
- Modify: `scripts/ui/game_hud.gd`
- Test: `tests/visual_feedback_smoke.gd`, `tests/shop_ui_smoke.gd`, `tests/ui_theme_smoke.gd`

**Interfaces:**
- Consumes: The same cached Theme object and palette/style helpers used by the menu.
- Preserves: Status/energy/clock refreshes, Action/Rest/Shop/Bag/Map/Pause callbacks, inventory and shop logic, daily commissions, NPC dialogue, save/settings, modal scrim and cancel/back behavior.

- [ ] **Step 1: Add assertions** that the HUD root shares the menu Theme and major panels/buttons resolve to named variations; keep all existing toolbar geometry assertions.
- [ ] **Step 2: Run the affected HUD tests** and confirm the missing shared Theme/variant assertions fail before the HUD change.
- [ ] **Step 3: Apply the shared Theme** at the HUD root; replace local Theme overrides that break inheritance; use Dark/Wood/Parchment panel variations and Primary/Secondary/Danger/Utility button styles.
- [ ] **Step 4: Normalize visual hierarchy** across status card, location tag, hotbar slots, inventory, map, shop, request board, NPC dialogue, pause and settings. Keep close/back affordances and minimum touch sizes clear; centralize one-off circle StyleBoxes through the shared helper.
- [ ] **Step 5: Run `visual_feedback_smoke.gd`, `shop_ui_smoke.gd`, and `ui_theme_smoke.gd`.** Verify modal blocking, pause/resume, shop, commission delivery and toolbar non-overlap remain correct.

### Task 5: Final integration, review and Android verification

**Files:**
- Modify: `docs/development/GAME_COMPOSITION_AND_ADVANCED_UI.md`
- Modify: `docs/development/IMPLEMENTATION_STATUS.md` (only after implementation is verified)
- Verify: Godot core checks and Android debug export.

- [ ] **Step 1: Run the complete Godot 4.7 core CI workflow** and inspect every test result.
- [ ] **Step 2: Export the Android ARM64 debug APK** using the repository workflow and verify the archive/package.
- [ ] **Step 3: Review the complete feature-branch diff** against the design spec. Check all preserved callbacks, node paths, theme inheritance and palette usage.
- [ ] **Step 4: Update documentation** to distinguish automated verification from physical HONOR X9a QA.
- [ ] **Step 5: Commit all implementation changes** to `feature/village-liveliness`; keep `main` untouched.
