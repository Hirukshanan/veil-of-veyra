# Phase 7.2.4-B — Aru XP foundation

## Implementation

The playable Chapter I scene uses a character XP ledger in campaign schema 7. The ledger stores an integer XP total and stable claimed source IDs. Aru's level and progress through the current level come from the approved cumulative thresholds. The HUD shows the level, a gold XP bar and brief committed XP and level-up feedback. The existing Quest Journal shows current XP and the next threshold.

| Existing award event | Stable claim | XP |
| --- | --- | ---: |
| First defeat of each of the four ordinary wolves | `ch1.wolf.0`, `ch1.wolf.1`, `ch1.wolf.3`, `ch1.wolf.4` | 20 each |
| Dire Warg | `ch1.q08` | 130 |
| Demon Fox | `ch1.q10` | 130 |
| Demon Boar | `ch1.q12` | 130 |
| Northern Lantern restored | `ch1.q16` | 55 |
| Ancient Grove evidence completed | `ch1.q19` | 65 |
| Cursed Bear defeated | `ch1.q22` | 300 |
| Lantern Awakening finished or skipped | `ch1.q23` | 175 |
| Western Watch payout | `ch1.s04` | 70 |
| Moonleaf Grove payout | `ch1.s05` | 55 |

The main route yields 985 XP at Level 5. All current events yield 1,190 XP at Level 6. Other quest IDs stay reserved. Combat stats, equipment tracks, abilities, prices and existing currency payouts keep their pre-XP rules.

A reward enters the same save snapshot as its existing milestone, items and currencies. The campaign writer validates the ledger against those milestones and serializes writes behind any active autosave. A failed write leaves the last valid save and the committed XP display intact. The existing session progress stays available for retry, so a defeated enemy does not need to respawn during that session. The next successful manual or periodic save commits the entire pending snapshot once. If the app closes before a successful write, loading resumes at the last valid snapshot. Backup recovery keeps its existing semantics.

## Legacy migration

| Saved fixture | Result |
| --- | --- |
| v1 completion-only | 0 XP · level 1, with access and original rewards preserved |
| Previously normalized and resaved v1 completion | 0 XP · level 1, with the shrine and Lantern state preserved |
| Normalized completion followed by recorded Awakening | 175 XP · level 2 |
| v6 partial hunt with two wolves and Fox | 170 XP · level 2 |
| v6 lit Lantern with two wolves, Fox, Boar and two Grove clues | 355 XP · level 3 |
| v6 after Bear with Fox, Boar, Lantern and Grove | 680 XP · level 4 |
| v6 fully completed with paid sides and ambiguous Warg record | 1,060 XP · level 6 |

The tests also exercise schema versions 2–5 and backup recovery. Historical saves provide no independent proof that cleared index 2 was an actual Dire Warg defeat. That record preserves its original fragment and access without Warg XP. A legacy completed save with all six old clear IDs, a lit Lantern and no recorded Ancient Grove completion can be a resaved v1 synthesis. The migration credits independently recorded outcomes such as Awakening, while conservatively excluding synthesized-looking wolf and Lantern credit. A completed Grove identifies the modern route because Grove investigation was available while the chapter was still in progress.

## Verification

The new CI check exercises thresholds, malformed and reserved claims, all migration fixtures, the actual Chapter I event hooks, duplicate defeat and Skip, blocked writes, manual and periodic retry, death, and reload. The full economy route checks normal cinematic completion, 1,190 XP, and the existing 228 Shards and 6 Gems. The dedicated XP route checks the 985 XP path and its 172 Shards and 6 Gems.

The complete local Chapter I CI runner passed Godot 4.7.2 import and all 13 checks in 650.9 seconds with the intended licensed wolf art. It verified SHA-256 for 341 hydrated LFS files. Coverage included startup, settings, touch tutorial, combat, Bear combat, bridge, full Chapter I economy, Store, Armory layout and upgrades, save recovery, autosave, and the new XP regression. The additional legacy route check completed 711 waypoints and passed save/reopen. Actual Godot captures show Aru reaching Level 2 and the Journal reading 130 / 250 XP at 1280×720 and 1600×738. The screenshots are local review evidence outside the game export.

## Android review

Review version 0.13.5, build 42 is an ARM64 update for the previously shared package `com.hirukshanan.veilofvera`. The tracked Android Debug preset keeps `com.hirukshanan.veilofveyra.dev` for development and CI. The review package ID is set in an isolated export copy. On an authorized Android phone, install over the existing matching-signature review app with `adb install -r "Veil of Veyra.apk"`. Do not uninstall an existing installation or reset a personal journey for this check. Use a separate Android profile or spare device for a fresh route. Confirm Continue preserves progress and that a new award changes the HUD and Journal together. Verify Skip, death and reload retain a single claim. On Samsung A37, check touch, safe areas and legibility in landscape, then record frame pacing, memory and battery/thermal readings separately.

The APK signature matches the previously shared v0.13.3 APK. Package name, app label, v0.13.5 build 42, ARM64, ZIP alignment and presence of the XP module were verified. The archive is 185,767,440 bytes. SHA-256 `53B94523F925A8EBAAC61A5CB998FBA60977371BD8CF6192628F38608CAEF910`. The standalone licensed asset and signing material are absent from the APK.

Physical Android testing and hosted CI for this revision remain pending. The hosted baseline and separate APK workflow, license and production cleanup limitations remain recorded in the [roadmap](../AGENT_CHAPTER_I_EXPANSION.md).

## Changed files

- XP model and saves use `scripts/character_progression.gd`, its Godot UID, `scripts/campaign.gd` and `scripts/campaign_store.gd`.
- Gameplay award hooks are in `scripts/chapter_one_economy.gd`, `scripts/grove_investigation.gd` and `scripts/lantern_awakening.gd`.
- Character and UI changes are in `scripts/player.gd`, `scripts/premium_hud.gd` and `scripts/candidate_journal.gd`.
- Regression updates are in `tests/character_progression_check.gd`, its Godot UID, `tests/chapter_one_economy_check.gd`, `tests/chapter_route_check.gd` and `tools/run_ci_checks.ps1`.
- Build and documentation changes are in `project.godot`, `export_presets.cfg`, `AGENT_CHAPTER_I_EXPANSION.md` and this report.

Suggested commit message

`Add persistent Aru XP and character levels to Chapter I`

