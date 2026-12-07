# Implementation status

**Last reviewed:** 2026-12-06  
**Gameplay source baseline:** `f4a8a1b5ce2f6d06eca2a430e18a1ad87e0b2bbf`  
**Active development branch:** `feature/village-liveliness`

Harvest Haven is a playable Godot project and an early vertical slice. The project is not a mockup, but it is not yet a complete or release-ready RPG.

## Implemented

### Engine and project foundation
- [x] Godot 4 project using GDScript; validated with Godot 4.7.
- [x] GL Compatibility renderer.
- [x] 640×360 logical viewport, `viewport` stretch, `expand` aspect, integer scale, nearest-neighbor pixel rendering and 16×16 world tile scale.
- [x] Separate core services, gameplay systems, world composition, UI and audio responsibilities.
- [x] Typed EventBus contracts and data-driven crop/animal definitions.
- [x] Versioned save data (schema v3) with validation and recovery handling.
- [x] Persistent user audio settings.

### Playable gameplay
- [x] Main menu and world/save selection.
- [x] Four-direction movement, collision, facing animations and virtual joystick.
- [x] Following Camera2D with smoothing and a small movement look-ahead.
- [x] Front-tile interaction with input buffering and a shared cooldown.
- [x] Turnip till/plant/water/grow/harvest cycle.
- [x] Rain-assisted crop watering and no crop-withering penalty.
- [x] 24-slot inventory with 99-item stack cap.
- [x] Tree and forage gathering with capacity checks, depletion and regrowth.
- [x] Validated shop transactions and daily village delivery requests.
- [x] Energy, coins, clock, sleep and first-chapter progression rules.

### World and presentation
- [x] Five connected regions: Harvest Farm, Bluebell Village, Whispering Woods, Bluebell Lake and Stonefall Mine.
- [x] Farmhouse interior with proximity-based entry/exit and sleep interaction.
- [x] Village NPCs with proximity greetings and deterministic idle/patrol/work motion.
- [x] Five wandering hens and a fenced farm paddock.
- [x] Farm, village and region scenery, readable pixel palette and depth sorting.
- [x] Day/night presentation, clear/cloudy/rain weather, water and environmental motion.
- [x] Pixel-grid shimmer shader layered over the existing water ripple renderer; real-device visual/performance QA remains pending.
- [x] Centralized generated music, regional/weather ambience, gameplay SFX and curated CC0 UI sounds.
- [x] Bounded feedback and ambient particle pools.
- [x] HUD, touch action buttons, inventory, shop, request board and discovered-region map.
- [x] Touch-accessible pause menu with Resume, atomic Save World, persistent audio sliders and Return to Title.

## Automated verification

The previous Godot 4.7 baseline run is [run 47624102431](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47624102431). All 17 workflow steps passed, including project import, main-scene boot and the asset, menu, gameplay, interior, NPC/time/audio, zone, farming, gathering, economy, shop and visual-feedback checks.

The previous Android export run is [run 47624199515](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47624199515). It successfully exported an ARM64 **debug** APK from the gameplay baseline.

## Pixel-art pipeline verification — 2026-12-06

- [x] Godot 4.7 core workflow passed after the water shader integration: [run 47639796863](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47639796863).
- [x] ARM64 Android debug APK exported, archive/package verification passed, and artifact uploaded: [run 47639880003](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47639880003). Artifact: Harvest-Haven-Android-Debug-APK (27.2 MiB; expires 2026-12-20).
- [ ] Physical HONOR X9a visual, touch, frame-pacing and thermal QA remains pending. Successful CI/export is not an install or device-performance test.

## Partial or not yet implemented

- [ ] Fishing gameplay and collection progression.
- [ ] A complete mining loop with mineable nodes, ore resources and upgrades; Stonefall Mine currently exists as a region.
- [ ] Crafting and cooking.
- [ ] Farm facilities, house expansions and meaningful tool upgrades.
- [ ] Full NPC schedules tied to the in-game clock.
- [ ] Branching conversations, friendship progression and individual character quests. Current NPC dialogue is a short proximity greeting with limited shop access.
- [ ] A full authored soundtrack and final audio mix. Current music and much of the ambience are generated in code.
- [ ] Broader progression objectives after the Valley Steward chapter.
- [ ] Localization and a final accessibility/readability pass.

## Composition and UI system direction
- [x] Project-specific pixel-art production standard covering pixel craft, shading, animation, world tiles, UI, shaders and Android rendering guardrails.

- [x] Region-by-region composition brief and advanced Godot UI/architecture workflow documented.
- [x] Top-right Pause/Map/Bag toolbar collision fix and automated rectangle regression checks added to the active feature branch.
- [ ] Kenney Pixel UI Pack CC0 archive download, visual inspection and in-engine trial; existing Pixemith wood/parchment Theme remains the active UI foundation.
- [ ] Apply the composition brief in a region-by-region camera and path playtest; documentation is not evidence that the maps have all been rebuilt.

## Physical Android QA — pending

The debug APK has been exported, but a successful export is not an install test. The following still require a real device session on the target HONOR X9a:

- [ ] Install and first launch.
- [ ] Landscape layout, safe areas and readable UI.
- [ ] Joystick and every touch target.
- [ ] Movement, collisions, transitions and automatic farmhouse entry.
- [ ] Farming, gathering, shop and request-board interactions.
- [ ] Save, close, relaunch and restore.
- [ ] Day/night, weather, sound settings and audio balance.
- [ ] Pause/resume, audio slider feel and pause-screen safe-area layout.
- [ ] Frame pacing, memory use and sustained thermal behavior.

Use [PLAYTEST_CHECKLIST.md](PLAYTEST_CHECKLIST.md) for the repeatable procedure. Do not mark a device item complete based on headless CI.

## Release readiness — pending

- [ ] Complete physical-device QA and fix all release-blocking issues.
- [ ] Confirm the asset catalog and shipped license notices.
- [ ] Produce a production-signed release APK/AAB with a managed release key.
- [ ] Test installation and save migration using the release package.
- [ ] Complete final performance and regression checks.

## Production quality overhaul — 2026-12-06

- [x] Production design/spec and nine-stage implementation plan committed under `docs/superpowers/`.
- [x] Pixel-art viewport corrected for the 20:9 landscape target: viewport stretch, expand aspect and integer scaling. HUD/modal layout is adapted for expanded visible width.
- [x] Ground-contact sorting applied to farm/village buildings, furniture, trees, grass, NPCs and hens while collision geometry remains separate.
- [x] Pixelify Sans variable font imported from Google Fonts with SIL OFL 1.1 license text, catalogue entry and shared Theme integration.
- [x] HUD typography cleanup: duplicate small-font overrides corrected; hotbar counts and inventory names have a tested minimum.
- [x] Core workflow passed after viewport/anchor changes: https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47642935033
- [x] Core workflow passed after Pixelify Sans integration: https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47643416896
- [ ] Latest HUD typography run for commit f33af8e7faf067fecb7561caa4f88b824e61c40a is running.
- [ ] Full region composition rebuild, more animated character packs, selected CC0 music/SFX integration, fishing/mining loops and physical HONOR X9a QA remain planned/not complete.
- [ ] No 100 MiB+ APK claim: earlier debug APK was about 27 MiB. Size must grow through useful shipped content, not padding.

See `PRODUCTION_PLAYBOOK.md` and the design/implementation documents in `docs/superpowers/`.

## Project constraints

- Keep feature work on `feature/village-liveliness` until the owner explicitly approves a merge.
- Do not treat source references, unimported packs or planned mechanics as shipped content.
- Keep `assets/ASSET_CATALOG.json` and `assets/LICENSES.md` authoritative for third-party rights.
- Preserve a working asset fallback until each replacement is integrated and tested.
- Static review, successful commits and headless tests are not substitutes for physical-device play-testing.
