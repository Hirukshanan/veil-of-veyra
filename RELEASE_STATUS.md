# Veil of Veyra release status

**The Curse Awakens — Chapter I** is playable from `scenes/chapter_one.tscn`. The current project version is **0.12.7**, read from [project.godot](project.godot). The Android Debug preset maintains its own build metadata in [export_presets.cfg](export_presets.cfg).

## Current baseline

- The connected island, guardian fragments, Tidewarden Shrine, Ancient Grove, Cursed Bear, Lantern Awakening and the final bridge recovery are part of the playable chapter.
- The approved title menu, Store, Armory and About screen use the Veil of Veyra branding. The Store uses Tide Shards for consumables and standard equipment, while the Armory manages owned gear and upgrades.
- Tide Shards, Veil Gems, quest flags, equipment ownership and upgrades persist via the campaign save. See [Validation](VALIDATION.md) for checks and the limits of desktop verification.

- Crimson Warden is a full-body appearance sold for two Veil Gems and selectable in the Armory Outfit tab.

## Remaining work

- Physical Android acceptance still needs touch, save, audio, cinematic, FPS, memory and sustained thermal checks across devices.
- The Android Debug preset is intended for local builds. Release signing and distribution belong to a later release pass.

The [documentation index](docs/README.md) points to historical milestone reports and preserved visual evidence.

<details>
<summary>Historical notes from the original development snapshots</summary>

## Veil of Veyra — development status

## Latest Android package — 2026-11-14

Android debug **0.12.1-dev / code 28** packages the current files, including the rigged starter warrior, redesigned/customizable HUD and target-lock removal. Output: `builds/android/veyra-0.12.1-dev.apk` (also `veyra-debug.apk`). Signature, manifest and archive integrity passed; the signing identity matches 0.12.0-dev for an in-place update. Physical-phone testing and outstanding visual approval remain pending. This packaging step does not authorize Phase 3.


## Hero review follow-up — 2026-11-14

The rejected placeholder body/clothing is replaced by a CC0 rigged Ranger starter outfit, with the original face and eleven-clip animation system retained. Eight targeted checks and native multi-angle captures are complete. See [hero upgrade report](docs/CH1_HERO_UPGRADE_REPORT.md) for provenance, screenshots, diagnostics and measured performance tradeoffs. Owner visual approval and sustained phone profiling remain pending. No Phase 3 work or release approval is implied.

## Current gameplay

- Balanced HUD follow-up: joystick and attack are intentionally equal 144-pixel primary controls with mirrored lower-corner anchors. Sprint remains above movement; smaller dodge/block/jump controls sit near attack, and quick items remain bottom-center. Target lock remains removed under the owner's latest correction. See [the current layout review](docs/CH1_BALANCED_HUD_REPORT.md). Final screenshot approval remains pending.

- HUD cleanup: the target-lock feature and crosshair button are removed, including its Tab combat binding, target cycling, automatic facing/camera steering and marker. Editing/presets/save/reset remain inside Settings > Controls > Customize HUD; old target entries are retired without discarding other saved controls. See `docs/CH1_TARGET_LOCK_REMOVAL_REPORT.md`.

- Phase 2 HUD redesign: compact gold/dark gameplay HUD with actual portrait/HP/stamina, quests, minimap, circular controls, functional frontal melee guard/parry and potion slots. Separate **Settings > Controls > Customize HUD** provides drag/resize/opacity, three presets and Save/Cancel/Reset. Large editor panels never appear during gameplay. Nineteen checks and native editor/capture runs pass; see `docs/CH1_HUD_REDESIGN_REPORT.md`. Screenshot approval, physical-phone acceptance and new Android packaging remain pending. Phase 3 has not started.

- Chapter I route pass: three connecting woodland/grove trails, a small central trunk/pillar detour, four solid wayfinding stones, clearer map landmarks and a separate Ancient Grove clearing. Existing terrain heights, sea, quest coordinates, rewards and version-4 saves are retained. Dragon perch/camera markers reserve a later shot without creating a cutscene or changing the current boss. Desktop route/save/collision evidence is in `docs/CH1_PHASE1_REPORT.md`; phone performance/acceptance and a new Android build remain pending. No new branch or commit was created by the implementation agent.

- Grounded jump: icon-only round button above Sprint, with Space on keyboard and K retained for dodge. Movement continues in the air; takeoff/air/landing animations use the existing Quaternius library. Midair repeat and menu/death/committed-action guards are checked. Desktop input/layout/visual validation passed; phone acceptance remains pending.

- Expanded island: land-mesh radius 120 m (from 96 m; approximately 56% larger footprint), six separated rolling hills with walkable slopes, two tall woodland areas and a tree-free sandy coast. Hills, vegetation, minimap, shoreline foam and movement/save bounds agree. Existing quest locations/progress remain intact; old below-ground saves are raised safely. Desktop checks and native previews passed; Included in Android debug 0.12.0-dev/code 27; phone acceptance remains pending.

- Periodic autosaves run off the gameplay thread to prevent storage-induced walking stalls. Independent snapshots and serialized quest/menu/reset/exit writes retain save/backup safety. Slow-storage and rendered walking regression checks passed; confirmation on the reported phone is pending. Included in Android debug 0.12.0-dev/code 27; phone confirmation remains pending.

- Shallow-water movement boundary follows the irregular coast. Aru can wade briefly, slide along the shore and return to land; deep-water entry is blocked without ordinary health loss or respawn. Genuine falls retain emergency rescue. New wading positions save correctly, and old outside positions relocate safely without losing progress. Desktop physics/render checks passed; Included in Android debug 0.12.0-dev/code 27; Android device acceptance remains pending.

- Tideseal Ruins: a south-west coastal ruin with three saved seal fragments, a trail from Beach waystone and a cyan map marker. The lantern requires both all fragments and cleared camps. Existing lit/completed journeys migrate with their seal already recovered (save version 4). Included in Android debug 0.12.0-dev/code 27; phone acceptance remains pending.

- Icon-only gameplay controls: normal/heavy attacks share a sword button (tap vs 0.4-second hold), with no separate HEAVY or target-lock button. Keyboard H/Tab remain supported. Collection responds immediately on touch-down or E key events; hold/cancel and actual touch input have regression coverage.

- Latest local Android debug APK: 0.12.0-dev/code 27, exported on 2026-11-11. Signature, manifest, archive integrity and latest jump/forest/seal assets verified. The signing identity and package match the previous debug APK for an in-place update. Physical-device acceptance remains pending.

- Redesigned camp: approved dragon/lantern art, fantasy title, persistent shard/equipment values, upgrade actions and compact quest/guide/settings navigation. Legacy/project and adaptive Android icons are configured; included in Android debug 0.11.0-dev (code 25); device validation is pending.

- Moonleaf Grove: a wooded clearing in the south-east meadow, linked to the Beach waystone by a walkable trail. Five new cyan-flowered plants, map leaf marker and a collect-three quest paying 25 shards once, independent of dragon completion. Save version 3 preserves v1/v2 progress while tracking the new reward.

- One persistent island; sequential level/three-hunt advancement has been removed.
- Five persistent demons across three camps lead to the lantern and a single dragon encounter. Victory allows continued exploration.
- Moonleaf pickups, relics, bounty status, cleared demons, waystone discovery/binding, player location/health/potions, shards and upgrades persist.
- Version 2 save migration preserves legacy currency, upgrades and final victory. Backup recovery and explicit unreadable-save protection remain.
- Autosave on quest actions, menus, every five seconds of exploration, and normal exit. Surviving enemy/boss health restarts after reload; death returns to the bound waystone.
- Optional rewards can be completed before or after victory, each once. No chapter reload is required.
- Expanded island ground and grass are present. Outer-region content placement and dragon locomotion polish remain unfinished; physical-device testing of recent changes is pending.
- Historical entries below describe earlier prototype stages and may mention removed chapter behavior.

## Earlier implementation history

- 0.10.0-dev (Android code 22): optimized Charcoal dragon replaces the procedural boss. Original black scales/ivory horns, 21-bone rig, eight custom hover/combat clips, synchronized attack poses, hit feedback and detached death fade. Attribution is available in camp Art credits. Device performance for this update remains unverified.

- First expanded island layout: sloped sandy coastline, beach arrival, branching forest trail, ruins, three distributed wolf camps and current-hunt water-rescue waystones. Chapters share this layout; natural terrain polish and persistent checkpoints remain pending.

- First signed ARM64 Android debug APK exported and signature-verified. Owner reports smooth gameplay and persisted progress after reopening on Samsung A37; background/resume and measured performance remain pending.

- Third-person movement, curved blade attacks, dodge, touch controls.
- Target lock, its Tab combat shortcut and its on-screen button are removed at the owner's request; combat uses movement-facing attacks and manual camera look.
- Collision-aware camera with terrain/tree-trunk obstruction handling and saved 4–9 metre camera distance.
- Three-hit sword combo, double-damage finisher, hit flashes, dodge cooldown display, and a 0.18-second input buffer near the end of attack recovery.
- Spirit Burst: successful sword swings build charge; L/on-screen BURST spends 100 charge on a 3-metre area attack for triple blade damage, with a pulse effect and camp guide.
- Licensed textured, skeletal Dire Wolf Lite model integrated as Ember Wolf, Ash Stalker and Dire Warg size/tint variants. Local-only source model installation is required; earlier procedural animals remain a missing-asset fallback.
- Enemy attack warnings with range escape and interruptible windups, plus quadruped gait, serpent sway, anticipation, bite/lunge and hit-recoil poses. Dragon wings and body react to windup, breath, charge and recovery.
- Textured wolf damage flash and pause-aware visual fall/fade on defeat, with immediate gameplay removal and a maximum of eight temporary remains.
- Floating damage numbers for enemy and boss hits, including finishing hits, with pause-aware expiry and a 24-label limit.
- Ember Wolf/Ash Stalker/Dire Warg enemy types with distinct stats, silhouettes, colors, health labels, and a camp enemy guide; stalkers appear in chapter one and wargs join later chapters.
- Camp/pause settings with saved camera sensitivity, camera distance, master volume, mute, sound preview, a Shadows on/off toggle, and a saved 30/60 FPS cap.
- Original synthesized placeholder sword, dodge, and player-damage audio cues.
- Three sequential hunts with increasing enemy counts and durability.
- Procedural chapter skies, colored sunlight, directional shadows, extended sea horizon, and outlined HUD text.
- First chapter environment pass: sandy shore with palms, green grove with trees/fungi, and dark stone ruins; distinct ground/sea palettes with perimeter camera blockers.
- Chapter lantern objectives: clear enemies, approach and light the lantern with E or the on-screen button, then defeat the dragon.
- Optional Keeper relic hunt: three chapter-specific pickup locations, distance/progress HUD, camp instructions, and 20 bonus shards for collecting all three before victory.
- Dragon boss with warning, charge, breath, and health display.
- Dragon Enraged phase at half health: explicit HUD/action labels, faster pursuit/charge, and shorter future windups/recovery while preserving attacks already in progress.
- Camp, chapter introductions, pause, healing, defeat/retry, and ending.
- Quest Journal (Q or Pause menu) shows chapter instructions, demon/lantern/dragon stages and optional relic progress, with paused combat while reading.
- Escape pause/resume, automatic pause on application focus loss/backgrounding, and joystick reset on menus.
- Mobile safe-area insets for HUD/actions and menu contents, with scaled display-coordinate mapping; actual cutout-device acceptance remains pending.
- Anchored landscape controls and scrollable camp/settings menus with keyboard focus following.
- Shard rewards, blade/armor upgrades, and local campaign persistence.
- Campaign saves use a validated temporary file and previous-save backup; invalid primary files recover from backup, with explicit protection when both snapshots are unreadable and retry options on failed victory/reset saves.
- Headless campaign flow regression check using isolated save storage.

## Required before public release

- Replace primitive characters with rigged original models and animations.
- Create distinct explorable chapter maps, NPC dialogue, and environmental quests. Planned later: larger land areas ending in natural beaches and surrounding sea, inland water where suitable, and more world characters.
- Add original or licensed music, combat sound, and accessibility settings.
- Visually review touch layouts across phone aspect ratios and safe areas.
- Playtest combat balance, camera collision, enemy navigation, and performance.
- Validate real device storage/power interruption and Android background/resume behavior (simulated save failures have regression coverage).
- Replace the debug app icon, finalize the production package identifier, and configure Gradle/AAB export and release signing.
- Produce and test a signed Android App Bundle on physical devices.
- Complete privacy/Data Safety, age rating, store assets, and required closed testing.
- Select and validate monetization only after the game experience is ready.

This is an evolving playable prototype, not a finished commercial release.

## Version control

The assistant edits and verifies changes, then suggests a commit message. The project owner creates commits and controls branches, pushes, and merges.
Code, game text, documentation, and commit messages are written in English.

## Island exploration update (0.3.1-dev)
- Expanded island with three hunting camps, rescue waystones, camera-relative objective guidance, pause map, and stamina-based sprint.
- Wolves patrol locally and approach faster after detection while retaining attack warnings.
- CC0 scanned foliage and ground textures, lightweight reduced vegetation meshes, and animated coastal water.
- Irregular coastline with matching beach collision and curved trails shared with the pause map. Combat ground remains level.
- Device acceptance for these additions is pending. Earlier Samsung A37 feedback covers the initial build, not this version.

## Blended terrain update (0.4.0-dev)
- Unified opaque sand/grass/soil terrain replaces separate interior and path meshes.
- Feathered path edges, varied beach/grass transition, wet shoreline sand, and animated coastal foam.
- Existing flat combat plateau, collision, rescue threshold, and map navigation remain intact.
- Native desktop captures checked; performance and visuals on Android remain pending.

## Shore Keeper and Western Watch (0.5.0-dev)
- In-world Shore Keeper beside the beach waystone, using the existing CC0 humanoid rig with an original blue spirit material and marker ring. This is reused art, not a new bespoke character model.
- E / TALK within three metres opens paused dialogue with accept, report, relic information and return choices.
- Optional Western Watch bounty: accept, clear the western camp, return to report, then defeat the dragon for 15 additional shards.
- Bounty tracking uses enemy home camps, including wolves pursuing elsewhere. It can be accepted after clearing the camp.
- Journal, HUD guidance and a blue Keeper marker on the island map support the quest.
- Accepted/reported state resets with each hunt. Bounty currency saves only with chapter victory, using existing save/retry handling. Existing relic bonus remains separate.

## Heavy sword attack (0.6.0-dev)
- H / HEAVY spends 40 stamina for a 0.6-second windup and four-times-blade-damage strike in a 2.6 m, 120-degree forward arc.
- Uses the existing sword clip at a slower speed, an orange ground arc, blade glow, and a mobile cooldown display.
- Total commitment is 1.1 seconds; movement is reduced to 35% and stamina regeneration stops during it.
- Ordinary wolves stagger for 0.65 seconds. Boss attacks retain their existing resistance to interruption.
- Dodge, incoming damage, death, and menus cancel pending contact without refunding stamina. Misses still cost stamina; one connected swing grants 25 spirit.
- Camp guide and journal describe the controls and tradeoffs. Device combat balance and performance remain pending.

## Mountain rim and imposing demons (0.7.0-dev)
- Seven irregular multi-peak formations and six connecting rocky ridges frame the north/east/west shore. Southern beach and existing routes remain open.
- Mountain meshes have physical and camera collision; grey triangles mark the main peaks on the island map.
- Wolf model scales increased from 0.78/0.66/1.05 to 1.25/1.05/1.7, with larger collision capsules and raised labels.
- Detection triggers a brief sampled snarl and a distance-attenuated original synthesized growl; bite anticipation, forward lunge and hit recoil are stronger.
- Existing pursuit speeds, warning durations, damage and attack ranges are retained. Larger bodies still need physical-device playtesting.
- Mountains use procedural rock geometry; this is not a new traversable mountain quest or a finished photorealistic landscape.

## Island navigation
- The circular HUD minimap shows Aru's heading and quest markers.
- Older saves still load and retain their saved positions and progress.

## Quest scroll and circular controls (0.9.0-dev)
- Dedicated HUD scroll icon opens full objectives, rewards, progress and Western Watch acceptance/completion from anywhere. NPC dialogue is no longer required; the Keeper remains scenery.
- Circular HUD buttons with circular hit areas; transparent corners allow touches through. Sprint joins attack/dodge on the right. Menus use rounded pill buttons for longer text.
- Campaign wolf base health increased from 3/5/7 to 5/8/11; scout (-1) and brute (+3) modifiers remain. Damage and attack timing are unchanged.
- This stage retains three sequential hunts and the existing island size/water rescue behavior.

## Earlier requested stages (current status above)
- Replace sequential hunts with a continuous, quest-driven island progression model.
- Expand the island substantially, with visible ground grass and additional exploration quests.
- Add collectible medicinal plants and a healing-resource system.
- Allow limited shallow-water movement and enforce a movement boundary instead of the current sea damage/respawn rule.
These are planned changes, not features of the current build.

## NPC removal and health adjustment (0.9.1-dev)
- Removed the Shore Keeper character, ring, overhead marker and island-map marker. Western Watch is now a non-spatial quest state accessed entirely through the quest scroll.
- Campaign demon base health is 12/18/24 (previously 5/8/11). Scout health is base minus one; brute health is base plus three. Standalone enemy default health is also 12.
- Damage, sword upgrades and reward values remain unchanged.

## Chapter I Phase 2 desktop implementation (2026-11-14)

- Touch lock/switch with visible-target selection, initial boss priority and solid-obstruction release; deliberate camera swipe/menu/range/death release retained.
- Owned camera pointer, mirrored open-camera zone, two-thumb layout, moved sprint/heal, saved scale/invert-Y/handedness and held-button cancellation through menus.
- Provisional starter tunic/trousers/boots on the retained CC0 rig; no replacement model or earned-equipment migration.
- Desktop checks and native captures are recorded in docs/CH1_PHASE2_REPORT.md. Physical phone touch/performance, final outfit acceptance and Android packaging remain open. No Phase 3 implementation, branch, commit or push by the agent.

</details>
