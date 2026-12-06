# Pixel Art Pipeline — Implementation Plan

**Branch:** feature/village-liveliness  
**Base:** de9bff8005e2aba83a63defed86e9e0641791e1d  
**TDD red commit:** 73e6bb30cd6ae304f55c9d33cc7aa2a28c8c4a62

## Task 1 — Add a failing water-shader regression assertion

- [x] Extend the connected-zone smoke test to require a ShaderMaterial on ZoneWaterAnimation.
- [x] Assert the material uses pixel_water_shimmer.gdshader and the 0.035 intensity target.
- [x] Run Godot 4.7 core checks on the feature branch before production code.
- [x] Confirm the expected failure is specifically “zone water uses the dedicated pixel shimmer shader”; project import, main-scene boot and prior smoke tests completed before the zone test failed.

## Task 2 — Implement the localized shader

- [x] Add a CanvasItem shader using local VERTEX coordinates quantized to 4px blocks.
- [x] Modulate brightness by at most 3.5%; preserve alpha and geometry.
- [x] Assign the ShaderMaterial in ZoneWaterAnimation._ready() without changing the existing ripple draw code or 20Hz update cadence.
- [x] Run the green core workflow and inspect all steps.

## Task 3 — Document the production art pipeline

- [x] Create the pixel art production standard covering all six requested technique areas.
- [x] Distinguish Adopt, Use selectively, Defer and Avoid by default.
- [x] Document biome palette direction, animation limits, terrain rules, shader policy and Android performance guardrails.
- [x] Link the standard from the existing composition and UI development guide.
- [x] Record the implementation decision and this plan in the project docs.

## Task 4 — Review and verify

- [x] Review the full feature-branch commit and re-read changed files.
- [x] Run the complete Godot 4.7 core workflow after the shader implementation: [run 47639796863](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47639796863).
- [x] Check Android debug export for resource/shader import compatibility: [run 47639880003](https://github.com/alexisoliveros565-ctrl/harvest-haven-godot/actions/runs/47639880003); artifact ID 15983149040 uploaded and verified.
- [x] Leave real-device camera, color, touch and performance checks explicitly pending; no device validation is claimed.
