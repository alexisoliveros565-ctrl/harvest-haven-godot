# Android and gameplay playtest checklist

Use this checklist for a real exported build. Automated CI is necessary, but does not replace installation and play on the HONOR X9a.

## Build identity

Record before testing:
- APK workflow run and artifact name.
- Gameplay source commit and branch.
- APK SHA-256 when available.
- Device: HONOR X9a.
- Android version and free storage.
- Whether this is a clean install or an update over an older debug build.

**Save warning:** Debug builds signed with different temporary keys may not install as an update over one another. Back up saves before replacing a previous build. Do not uninstall an existing build until its save data is safely backed up.

## 1. Install and first launch

- [ ] APK installs without an Android package/signature error.
- [ ] App launches to the title menu.
- [ ] Landscape orientation is retained.
- [ ] No controls or text are clipped by display cutouts or safe areas.
- [ ] New-world and continue flows behave as expected.
- [ ] No startup error or repeated warning appears.

## 2. Controls, camera and navigation

- [ ] Virtual joystick responds in all four directions.
- [ ] Diagonal movement is not faster than cardinal movement.
- [ ] ACT, REST, SHOP, BAG and MAP targets are easy to tap.
- [ ] Player collisions block fences, water and solid scenery.
- [ ] Camera follows smoothly without pixel shimmer.
- [ ] Camera recenters cleanly after entering/exiting the farmhouse or changing regions.
- [ ] Farmhouse entry triggers when approaching the door; exit returns outside.
- [ ] All five regions can be reached through their intended routes.

## 3. Gameplay systems

- [ ] Till, plant, water and harvest a turnip.
- [ ] A failed farming action does not consume the wrong item or energy.
- [ ] Rain waters eligible growing crops.
- [ ] Gather wood, blueberries and wild herbs.
- [ ] Inventory capacity and stack limits reject invalid additions safely.
- [ ] Shop buy/sell operations update the correct items and coins.
- [ ] Daily request board shows the current request and prevents a duplicate claim.
- [ ] Nearby NPC greetings appear and disappear at the correct distance.
- [ ] Hens/NPCs move without becoming trapped in scenery.

## 4. Time, audio, save and recovery

- [ ] Clock and day display update consistently.
- [ ] Day/night visual and audio changes are understandable, not too abrupt or loud.
- [ ] Clear, cloudy and rainy weather presentation is correct.
- [ ] Music, SFX and ambience settings persist after relaunch.
- [ ] Save, pause/close, relaunch and restore the same world successfully.
- [ ] Zone transitions and sleep do not duplicate rewards or advance the day twice.
- [ ] A missing/corrupt save follows the documented recovery path without silently overwriting a good backup.

## 5. Performance and comfort

- [ ] Movement and UI remain responsive during a normal session.
- [ ] Observe frame pacing during movement, rain, ambience and busy scenery.
- [ ] Watch for sustained stutter, audio crackle, overheating or unexpected battery drain.
- [ ] Check small text and touch targets in the actual landscape layout.
- [ ] No repeated effect allocation or runaway particle count is visible.

Do not report a specific FPS target as achieved unless it was measured on the device. Record the test conditions and any observed slowdown.

## Issue report template

For each issue, record:

- **Build/commit:**
- **Location or screen:**
- **Steps to reproduce:**
- **Expected result:**
- **Actual result:**
- **Frequency:** always / sometimes / once
- **Evidence:** screenshot or short screen recording
- **Severity:** blocker / major / minor / visual

Turn confirmed bugs into automated regression checks where practical. Fix one coherent issue group at a time, then rerun the checklist sections affected by the change.
