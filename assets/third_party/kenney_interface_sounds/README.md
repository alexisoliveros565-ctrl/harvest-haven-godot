# Kenney Interface Sounds (1.0) — curated source import

**Original author:** Kenney (kenney.nl)  
**Official source:** https://kenney.nl/assets/interface-sounds  
**License:** Creative Commons Zero 1.0 (CC0); original license text is preserved in `LICENSE.txt`.  
**Godot-ready mirror:** https://github.com/Calinou/kenney-interface-sounds

The official pack contains 100 interface sounds. Harvest Haven imports a focused subset of eight cues rather than the mirror's editor plugin or unrelated code. The mirror converted the original OGG files to WAV for Godot compatibility and describes the conversion as lossless.

All imported sounds retain their original names. They are PCM WAV at 44.1 kHz, 16-bit, mono or stereo. See `manifest.json` for source blob identifiers and measured metadata.

## Imported files

- `back_001.wav`
- `click_001.wav`
- `close_001.wav`
- `confirmation_001.wav`
- `error_001.wav`
- `open_001.wav`
- `select_007.wav`
- `toggle_001.wav`

## Integration

The AudioManager keeps its generated gameplay sounds and procedural music. Existing `ui`, `ui_open`, `ui_cancel`, and `ui_hover` keys now use imported audio, with separate `ui_close`, `ui_confirm`, `ui_error`, and `ui_toggle` cues also available. Existing volume controls and the audio player pool are unchanged.
