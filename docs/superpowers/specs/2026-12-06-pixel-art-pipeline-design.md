# Pixel Art Pipeline — Harvest Haven Design

## Intent

Adopt the user's six-part pixel-art technique checklist as a practical visual production standard for Harvest Haven, then add one low-cost shader polish effect that fits the existing water renderer and Android constraints.

## Goals

- Document pixel-level cleanup, outlines, color ramps, shading, animation, environment construction, characters, UI and rendering rules.
- Distinguish techniques that are universal art craft from features that require a specific future gameplay system.
- Preserve the cozy farming/exploration identity and current CC0 asset collection.
- Keep 16px source scale, 640×360 logical canvas, nearest filtering and GL Compatibility.
- Add a subtle material shader only to the existing hand-drawn water ripple layer.
- Add regression coverage proving the water node receives the expected shader and restrained intensity.
- Record official Godot 4.7 sources and performance trade-offs.

## Decisions

### Selected: production standards + localized water shader

Create a complete project-specific art handbook and add a CanvasItem shader to the existing ZoneWaterAnimation drawing layer. The shader gently modulates the existing water highlights in quantized 4px local-space blocks. It preserves alpha and geometry, has a default maximum intensity of 0.035, and does not run as a full-screen post-process.

### Rejected alternatives

1. Full-screen CRT/scanline/chromatic aberration: reduces the palette fidelity and UI readability of the cozy style, with no current fictional device requiring it.
2. Real-time normal-mapped lighting and shadow casting across all props: unnecessary for the current assets and creates avoidable mobile rendering cost.
3. Strict global 16-color remapping: current licensed assets come from distinct source palettes; forcing a single indexed palette is an expensive destructive conversion. Use shared core colors and compatible biome ramps instead.
4. Paper-doll rigs and LUT recoloring now: no wearable equipment/customization system is implemented yet.
5. Replacing custom water drawing with a texture-heavy simulation: the existing ripple layer is already lightweight, deterministic in its update cadence and covered by tests.

## Constraints

- Preserve the existing 20Hz redraw cadence and ripple counts.
- Do not move water pixels or change alpha.
- Preserve world region generation, camera, HUD and gameplay behavior.
- Keep the current four-light cap and shadow-disabled state.
- Never claim physical HONOR X9a validation from CI.
- Keep all changes on feature/village-liveliness; do not touch main.

## Acceptance

- Pixel art standard documents all six topic areas and marks implementation status honestly.
- ZoneWaterAnimation owns a ShaderMaterial using pixel_water_shimmer.gdshader.
- Shader intensity is fixed by project setup to 0.035, with 0.55 animation speed and 4px local blocks.
- Zone smoke test fails before the production change and passes after it.
- Main-scene boot, zone travel and complete Godot core workflow pass after implementation.
- Android export is checked separately; on-device visual/performance QA remains pending.
