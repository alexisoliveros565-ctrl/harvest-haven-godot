# Harvest Haven — Harvest Journal UI Redesign

## Intent

Unify the title menu and in-game interface under one polished, readable pixel-art design system. The UI should feel like a handcrafted farm journal: warm wood framing, parchment surfaces, forest/moss greens, muted terracotta accents and restrained honey-gold highlights. It must feel detailed without making every element bright or decorative.

## Goals

- Use one shared runtime Theme for the title menu and game HUD.
- Define reusable Theme type variations for primary, secondary and destructive buttons, plus wood, parchment and dark panels.
- Apply consistent normal, hover, pressed, disabled and focus states.
- Rework the title menu hierarchy while retaining the existing illustrated valley background, world create/select/continue/settings/exit behavior and stable node names.
- Restyle the gameplay HUD, hotbar, utility buttons, inventory, map, shop, commissions, NPC dialogue and pause/settings panels using the same palette and visual rules.
- Improve panel hierarchy, spacing, typography and touch-target readability at the existing 640×360 logical landscape viewport.
- Keep pixel edges crisp with nearest filtering and avoid neon, glossy gradients, pill-shaped controls and excessive decoration.
- Preserve CC0 asset provenance: continue using the imported Pixemith wood/parchment textures and bitmap font as the visual foundation.

## Non-goals

- No gameplay mechanic, economy, inventory, save schema, input mapping or world-generation behavior changes.
- No switch to another UI framework, engine plugin or external runtime dependency.
- No wholesale rewrite of the world or HUD architecture.
- No paid or license-unclear asset imports in this pass.

## Design decisions and approaches

1. **Recommended — shared runtime Theme builder plus existing UI scripts.** Build a focused `HarvestUITheme` helper that duplicates the current CC0 wood Theme, adds centralized palette tokens and named Theme type variations, then attach the same Theme to menu and HUD roots. Existing controls opt into variants by type. This consolidates visual decisions without destabilizing established node paths and signal wiring.
2. **Replace the UI with newly-authored scenes and Theme resources.** This offers strong editor-driven composition, but would require a broad migration of dynamically-created controls and stable paths. It raises regression risk for the existing menu/world selector and HUD systems.
3. **Keep current local styles and tune colors separately.** This is lowest effort initially, but leaves two divergent sources of truth and makes future screens inconsistent.

The selected approach is option 1. It is the safest way to achieve a consistent redesign in the current codebase while preserving the tested interactions. The existing bitmap font and texture-backed buttons/panels remain part of the design rather than being discarded.

## Visual system

Palette tokens:
- Ink / text: `#382D24`
- Deep forest: `#304334`
- Moss / primary: `#536D43`
- Sage / secondary green: `#81916A`
- Dark wood: `#513A2C`
- Warm wood: `#8B6242`
- Parchment: `#F1E4C9`
- Soft cream: `#F8EED9`
- Honey highlight: `#D1A45F`
- Muted terracotta: `#A75C45`
- Muted text: `#8A795F`

Primary actions use moss with a honey edge; secondary actions use warm wood; destructive/exit actions use muted terracotta. State changes must be visible through surface, edge and text changes. Panels use squared/pixel-corner geometry, deliberate padding and clear title/content/footer hierarchy.

## Interaction and compatibility constraints

- Keep current node names used by tests and gameplay code.
- Preserve all signal connections and callback behavior for menu, world selection/creation, volume sliders, HUD action controls and modal navigation.
- Keep the Pause/Map/Bag toolbar hit targets at 48×48 with 4px gaps at the 640px reference width and no overlap.
- Avoid setting manual child positions inside active Containers.
- Keep text legible at native 640×360 resolution; do not shrink text to fit a decorative layout.
- Any new menu cards or overlay roots must remain within the 640×360 logical screen.
- No UI animation may shift a button's hitbox away from its visible location.

## Acceptance criteria

- The menu and HUD share the same Theme resource instance and palette.
- Named type variations are available and used for key button and panel variants.
- All major UI surfaces use consistent panel, label, border and action colors.
- Menu actions and world selection/creation continue to work.
- HUD actions, pause/resume, save, settings, close/back and modal input blocking continue to work.
- Existing automated tests plus new UI theme/menu/HUD regression tests pass.
- Godot 4.7 headless project checks and Android debug export pass.
- Physical HONOR X9a visual/touch QA remains a separate manual check and is not claimed by CI.
