# Ambient Audio and Reusable Effect Pools

## Runtime budgets

- World feedback uses 12 reusable burst slots. Each burst owns seven pixel particles, for a hard cap of 84 transient particles. When all slots are active, a new burst reuses the oldest slot.
- Farm ambience has 87 fixed slots: 22 motes, seven leaves, six fireflies, and 52 rain drops. Weather changes activate or deactivate the 52 rain records; they do not rebuild the array.
- Farm motes, leaves and fireflies, zone ambience motes/leaves/fireflies, and fire embers already use fixed-size records that recycle their positions instead of spawning new nodes each frame.
- The three ambient audio players are created once by `AudioManager`: wind, region detail, and rain. They fade between cached streams rather than creating players for each transition.

## Audio context API

`AudioManager.set_world_context(zone_id, night, weather_name, fade_seconds)` selects the outdoor region, day/night variation, and optional rain layer. Accepted region IDs are `harvest_farm`, `bluebell_village`, `whispering_woods`, `bluebell_lake`, and `stonefall_mine`; weather is `clear`, `cloudy`, or `rain`.

`AudioManager.set_weather_context(weather_name, fade_seconds)` changes only the weather layer. `set_ambience_enabled(value, fade_seconds)` fades all outdoor ambience while leaving music and one-shot UI/gameplay sounds independently controlled. `get_ambience_state()` returns a small diagnostic snapshot for smoke tests.

The ambience beds are deterministic, locally generated mono WAV loops cached by layer, region, and day/night state. The layers are intentionally quiet under the original day/night score: a soft wind bed, a region-specific texture (farm birds, village bustle, woods insects, lake water, or mine rumble), and rain when active. This implementation does not add external audio packs or replace existing music/SFX.

## Integration and verification

The gameplay root reads the farm's initial weather, sends the current region/time/weather context at startup, updates the audio context after region travel, and forwards `EventBus.weather_changed` to the rain layer. The title/menu keeps outdoor ambience inactive until gameplay supplies a world context.

The smoke tests verify pool capacities, expiry/reuse, layer selection, loopable WAV streams, weather-layer isolation, and region transitions. Run the `Godot core checks` workflow with Godot 4.7 before merging. Audio quality and performance still need listening and profiling on a physical Android device; CI only verifies code paths and state contracts.
