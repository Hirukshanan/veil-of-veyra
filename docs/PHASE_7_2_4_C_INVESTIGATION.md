# Phase 7.2.4-C — Chapter I opening investigation

## Playable scope

The actual Chapter I opening now lets Aru examine the existing shore ash stone and inspect the rope, warning and footing at the old bell anchor. Physical targets use the existing Interact button and quest HUD. The minimap guides fresh journeys to the shore, then to a search area around the bell. Players who advance beyond the opening can return and investigate voluntarily. The existing opening bell, ash route, tutorial, terrain, encounters and campaign access remain in place.

The parchment Journal keeps Main, Side, Completed and Cases. Cases use one scroll area, separate Observations and Deduction stages, structured clue cards, independent discovered and linked counts, and an explicit Confirm Deduction action. Undiscovered slots reveal no clue text. The supported result shows the recorded XP and the next objective. The accident and beast theories return contextual feedback. The deliberate cut is supported by the severed rope, warning and footing together. Progressive hints point at the inlet and the post before giving a comparison in the final hint. Case text confirms the cut and the inland trail. The person and motive remain unresolved. The Journal header now gives the XP remaining to the next level.

## Corrective polish

The bell's plinth, uprights, bindings, beam and bell bands have fitted static shapes. The ash-stained shore ruin uses two boxes matched to its visible stones. Rope, paper, footprints and ink are small non-solid details. Neither site uses an oversized barrier. The bell reuses its original anchor, sound and observations and adds weathered grain, metal bindings, a shaped bronze profile and frayed rope. On short landscape layouts, Cases reclaim space inside the parchment and refit after wrapped text changes size.

Gameplay guidance retains the contextual tutorial and animates pointers against live HUD control rectangles. A shared feature guide selects one next step for clue interactions, Journal Cases, the Store or the Armory. It follows actual game and menu actions or an explicit acknowledgment for informational steps. Store and Armory guidance can finish without spending, equipping or upgrading anything. Feature progress is additive in the current save schema. Settings can replay one feature or hide the guide. Resolved investigations can be practiced in a temporary copy without changing the supported result or XP.

## State and reward architecture

The catalog in `scripts/chapter_investigation.gd` separates quest prerequisites, objective evidence, case support and reward IDs. `scripts/opening_investigation.gd` owns real-world targets and sends claims through the existing campaign writer. Its physical evidence can be recorded before the quest prerequisite. The Journal case panel holds temporary comparison selections and hint state. The save holds stable observations, supported conclusions and objective completion.

| Quest | Activation | Completion | XP claim |
| --- | --- | --- | --- |
| Q01 · The Silent Shore | Available when the journey starts | Observe E01 at the shore stone | `ch1.q01` · 30 XP |
| Q02 · The Severed Bell | Q01 complete | Observe E02–E04 and support C01 with the three observations | `ch1.q02` · 90 XP |

Only these two quest rewards join the Phase B ledger. The main route now reaches 1,105 XP and the route with all implemented optional rewards reaches 1,310 XP. Both are Level 6. Existing combat and currency rewards remain unchanged.

Schema 8 validates evidence IDs and completion against the catalog and requires each completed quest to have the matching XP claim. The same immutable snapshot carries the evidence, conclusion and ledger through the existing serialized save writer. A failed write leaves committed XP intact and shows a retry in Cases, with the finding retained for the current session. A successful retry writes both once. Completing or re-reading a clue after a reload cannot pay again.

Schema 7 preserves its exact existing XP ledger. Migrations from schemas 1–6 retain Phase B’s historical rules. All earlier schemas start with an empty investigation record. Existing and completed saves retain campaign access and receive XP only after personally completing the new events.

## Verification

The investigation fixture uses the actual playable scene and touch events. It checks the existing bell playback, early evidence, multiple inspections, case prerequisites, progressive hints, a wrong theory, the supported theory, blocked saves and retry, death, reload and a completed schema 7 fixture. The existing XP and economy regressions exercise the new totals and normal Chapter I progression. A separate controller test walked Aru from the beach spawn to all four clue interactions. Godot screenshots were captured at 1600×738 and 1280×720. The focused fixture also passed simulated touch drag, 48-unit touch targets, a reduced safe-area viewport, malformed evidence and conclusions, and rejection of a completed quest without its XP claim.

The original Phase C candidate passed Godot 4.7.2 import and all **14 regression checks** in 392 seconds with intended wolf art. It verified all 341 hydrated LFS files. The gate exercised startup, settings, tutorial, combat, Bear combat, bridge, Chapter I economy, Store, Armory layout and upgrades, save recovery, autosave, Phase B XP and the new opening investigation.

The corrective candidate passed the complete local Godot 4.7.2 gate with 341 hydrated LFS files, import and **15 of 15 regressions** in 499 seconds using intended wolf art. The new `opening_polish_check` exercises the actual hero's walking, sprinting and dodge collision from three directions, clue reachability, customized left-handed HUD pointer, Cases, and Store and Armory guidance without spending. It verifies saved guidance, replay, and deduction practice without extra XP. The existing investigation fixture also passes default and short landscape safe-area checks, including a full touch drag, wrong deduction, failed-write retry, death, reload and legacy continuation. The final runner log has no error or warning markers.

The review media includes six 1600×738 Godot screenshots and three short captures covering bell collision, investigation guidance, and Store and Armory onboarding.

### Rendering measurement

The desktop Compatibility renderer sampled the same bell view with the investigation off and on, in alternating order, with 90 rendered frames per condition.

| Landscape resolution | p50 frame interval | p95 frame interval | Median whole-frame draw calls |
| --- | ---: | ---: | ---: |
| 1280×720 | 16.67 → 16.71 ms | 17.50 → 17.54 ms | 254 → 277 |
| 1600×738 | 17.15 → 18.75 ms | 28.92 → 29.42 ms | 273 → 296 |

The table above records the original Phase C snapshot. For the corrective pass, sequential desktop runs compared build 43 and build 44 in the same 1600×738 bell view after 45 warm-up frames, with 120 sampled frames per build. Build 44 included a visible clue pointer.

| Metric | Build 43 | Build 44 |
| --- | ---: | ---: |
| Median frame interval | 33.58 ms | 33.05 ms |
| 95th-percentile frame interval | 36.70 ms | 36.44 ms |
| Median reported physics processing | 1.68 ms | 2.39 ms |
| Median whole-frame draw calls | 310 | 311 |

This matched view measures bell collision, geometry and guidance together. It does not isolate the physics cost of individual shapes or establish sustained performance. Galaxy A37 frame pacing, thermal behavior and battery use need on-device validation.

## Android review

The corrective review is v0.13.7 build 44 for ARM64 and package `com.hirukshanan.veilofvera`. The archive, payload alignment, package metadata and certificate match were verified locally. The APK is 185,809,257 bytes. Its SHA-256 is `9897D20FD901DAB64C592C2D30AD007EA5A4C8073493D8D27B71F3F339B3B815`. The tracked Android development preset keeps its existing package ID. Use the signed APK as an update to the matching Phase C build 43 install. Check Continue on a retained save, then try the opening on a fresh save in a separate Android profile. On Galaxy A37, check the four touch prompts, drag scrolling, deduction feedback, safe areas, clean reload and 15–20 minutes of unplugged frame pacing and temperature. Physical Android and hosted verification remain pending.

## Changed files

- Catalog, physical evidence and Journal panel use `scripts/chapter_investigation.gd`, `scripts/opening_investigation.gd` and `scripts/chapter_case_panel.gd`, with their Godot UIDs.
- Campaign and UI integration update `scenes/chapter_one.tscn`, `scripts/island_candidate.gd`, `scripts/previews/chapter_one_bear_spoor_review.gd`, `scripts/candidate_journal.gd`, `scripts/character_progression.gd`, `scripts/campaign_store.gd` and `scripts/campaign.gd`.
- Corrective guidance updates `scripts/feature_onboarding.gd`, `scripts/guide_pointer.gd`, `scripts/chapter_tutorial.gd`, `scripts/mobile_settings.gd`, `scripts/chapter_store_screen.gd` and `scripts/modular_armory_screen.gd`. The two new guidance scripts have Godot UIDs.
- Tests add `tests/opening_polish_check.gd` and its Godot UID, and update `tests/investigation_check.gd` and its Godot UID, `tests/character_progression_check.gd`, `tests/chapter_one_economy_check.gd`, `tests/chapter_route_check.gd` and `tools/run_ci_checks.ps1`.
- Build and review metadata update `project.godot`, `export_presets.cfg`, `AGENT_CHAPTER_I_EXPANSION.md` and this report.

Suggested commit message

`Add Chapter I investigations and interactive onboarding`

