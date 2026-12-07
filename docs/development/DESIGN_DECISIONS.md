# Harvest Haven — Design decision record

This file records player-facing decisions that should not be changed casually. The goal is to make the game feel intentional and to keep design, code and tests in agreement.

Statuses:
- **Implemented** — confirmed in the current gameplay source.
- **Deferred** — intentionally not part of the current playable slice.
- **Needs playtest** — implemented, but its feel or performance needs human/device feedback.

## Implemented decisions

| Area | Current decision | Why / player impact | Status |
|---|---|---|---|
| Engine | Godot 4.7 with GDScript, scenes, nodes, resources and signals | The project benefits from a real 2D engine: scene composition, physics, animation, audio and Android export stay integrated. No engine migration is planned. | Implemented |
| Renderer and pixel scale | GL Compatibility; 640×360 logical viewport; `canvas_items`; 16×16 tiles; nearest filtering and pixel snapping | Keeps the 2D pixel-art presentation crisp and uses a mobile-friendly renderer. Physical frame rate still needs device measurement. | Implemented; needs playtest |
| Tilemap ownership | Ground and farm plots use separate TileMapLayer nodes; Props uses Y-sorting; live TileSets are 16px atlas sources. | Keeps terrain, farm state and depth-sorted objects independently testable. Terrain auto-connection is not yet configured. | Implemented |
| Camera | Camera2D follows the player with position smoothing; player adds an 8px movement look-ahead. Zone/house transitions reset smoothing to the new position. | The player remains the focus while motion feels less abrupt; arrival snaps prevent the camera from drifting across zones. | Implemented; needs playtest |
| Starting spawn | New gameplay starts at tile (12, 22), centered on the 16px grid. Zone transitions use explicit arrival points. | The first view and route are authored rather than randomly generated. | Implemented |
| Farmhouse transition | Enter automatically within 36px of the farm door; interior and outdoor exits use fixed arrival positions. | Removes a fiddly interaction at the house and makes the farmhouse easy to find and re-enter. | Implemented; needs playtest |
| Movement and interaction | Four-direction movement at the shared rules speed; interact with the tile in front. The player buffers interaction briefly and uses a shared cooldown. | Keeps touch interaction predictable and avoids repeated accidental actions. | Implemented; needs playtest |
| NPC greeting | The nearest interactable NPC within 48px displays one short contextual greeting. Text appears immediately; the panel is dismissible. | Ambient greetings are quick hints, not long conversations that interrupt movement. | Implemented |
| NPC movement | NPCs use deterministic home-anchored idle, patrol and optional work cycles. This is not a full clock-based daily schedule. | Adds visible life while keeping movement bounded and testable. | Implemented; full schedules deferred |
| Day and sleep | Day starts at 6:00 AM; the clock advances 3 in-game minutes per real second; night begins at 8:00 PM. Sleep is allowed beside the farmhouse bed after 8:00 PM. | Gives the player a readable daily rhythm without an exhausting real-time clock. | Implemented |
| Failure and respawn | There is no combat death, permanent game-over or respawn loop in the current design. Failed actions preserve resources; the player can rest, make room or wait for regrowth. | The farming loop is intentionally low-pressure. Respawn rules should be designed only if a mechanic that can defeat the player is approved. | Implemented; respawn deferred |
| Crop pressure | Crops do not wither or disappear because a day was missed; rain waters growing crops. | The player can return after a break without losing their farm. | Implemented |
| Audio ownership | AudioManager owns music, SFX and ambience. Music and most ambience are generated in code; eight curated Kenney interface cues provide selected UI sounds. Audio settings persist. | One owner makes volume, mute and world-context changes consistent. Short sounds and restrained ambience preserve the cozy tone. | Implemented; needs playtest |
| Pause behavior | Top-right touch pause control plus Escape / Android Back. Pause freezes the SceneTree and GameState clock; the HUD stays active for Resume, Save, audio sliders and Return to Title. | Prevents time, crops and NPCs from advancing while the player is in a menu. Save uses the existing atomic save service. | Implemented; needs playtest |
| Visual direction | Warm natural greens, soil browns, blue-green water and restrained gold; readable 16px silhouettes; no neon-heavy decoration or blur. | Visual consistency matters more than adding unrelated visual effects. | Implemented |
| Asset rights | Prefer CC0/public-domain assets. Keep exact source, author, license and imported/pending status in the asset catalog and license file. | “Free to download” is not automatically permission to redistribute. | Implemented |
| Feedback/performance budget | Feedback and ambient particles use bounded pools; ambient redraw is throttled instead of allocating effects without limit. | Keeps visual feedback lively without unbounded runtime object creation. | Implemented; needs playtest |

## Deferred decisions — do not pretend these exist yet

| Area | Current state | Decision needed before implementation |
|---|---|---|
| Typewriter dialogue | Not implemented; current greeting text appears instantly. | Only add a typewriter effect if playtests show it improves pacing. It must be skippable and have a readable speed. |
| Full NPC schedules | NPCs have small deterministic movement/work loops, not schedules tied to morning, work, evening and sleep. | Define each character's schedule, indoor/outdoor transitions and fallback behavior before adding the system. |
| Friendship and branching dialogue | Not implemented. | Decide what player actions change relationships, how progress is saved and how dialogue reflects it. |
| Death/respawn | Not applicable in the current no-combat design. | If a hazard/defeat loop is ever introduced, define checkpoint, retained inventory and save behavior first. |
| Mining and fishing | Locations exist, but full activity loops are pending. | Define resources, tool gates, action costs, rewards and progression before adding nodes. |
| Music expansion | Current music is generated programmatically; curated external background loops are still pending import. | Select licensed tracks per region/time only after listening on device and checking loop points and mix levels. |

## Change protocol

For any change to a recorded decision:

1. State the player problem it solves.
2. Update this record and the relevant gameplay rule before changing code.
3. Add or adjust regression tests for the behavior.
4. Check interactions with touch controls, save data, audio and other regions.
5. Record device playtest results separately from automated test results.

Do not invent precision where no decision has been made. Mark it **Deferred** until the design and acceptance criteria are clear.
