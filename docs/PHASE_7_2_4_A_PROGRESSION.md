# Chapter I — Progression, treasure and compatibility design

**Phase 7.2.4-A proposal.** This companion defines the budget and persistence rules for [The Curse Awakens](PHASE_7_2_4_A_STORY.md). Gameplay tuning and implementation require separate approval.

## Ten side quests

Each payoff below is earned once per journey, under a stable `ch1.sNN` ledger key. Each optional evidence line has its own observation ID X01–X10 and adds context without making a required case solvable only on a side route. Side completions can be claimed after the finale. Relevant actions taken earlier count through existing flags or banked observations.

| ID · quest | Activation prerequisite and placement | Completion condition and payoff | Optional observation | XP |
| --- | --- | --- | --- | ---: |
| S01 · Lost Warden’s Treasure | Q06 / covered rack and Western Rise safe trail | Read paired marks; use P01 at H07 and recover the supply-route map. H08 reveals a shortcut already walkable. | X01 “Paired marks point to a route the bearers could walk with full packs.” | 60 |
| S02 · Forgotten History | Q03 / Tideseal outer face and woodland waymark | Compare original circuit engraving with H09’s rubbed copy. Recontextualizes Beacon without substituting for C06. | X02 “The Beacon once reported pressure. It never fed the ward.” | 65 |
| S03 · Missing Supplies | Q04 / camp shelf to Moonleaf approach | Follow two painted carrying marks to H10 and return the tally in the Journal. No mandatory NPC return trip. | X03 “The missing packs were signed out for the fevered.” | 55 |
| S04 · Western Watch | Accept existing Western Watch assignment / CampDemon0 and 1 | Clear the current western pair and report through the Journal. Report plus chapter completion unlocks the existing 15 Shards. H11 offers an alternate handoff for four of those Shards. | X04 “Reported before the coast cleared. Payment waits for the Keeper’s all-clear.” | 70 |
| S05 · Moonleaf Grove | Eligible through existing collection rules / (35, 29) east meadow | Collect the existing three visible flowers. Preserve one potion per flower and the 25-Shard payout. H12 offers an alternate handoff for three of those Shards. | X05 “Blue flowers grow where the ash has yet to enter the wet soil.” | 55 |
| S06 · Secrets Beneath the Falls | Q12 / supported riverbank shelf with a waterfall sightline | Read X06 on the exterior cutwater marker, solve P04 and open H13. H14 is a second ledge record accessible from dry land. No swimming or new collision. | X06 “When the water rose, the Wardens crossed along the dry shelf.” | 70 |
| S07 · Seal of the Ancients | Q16 / safe exterior shrine shoulder | Use P05 with the original order from E26 and record what the spare mechanism monitored at H15. | X07 “When pressure rises, leave the return line open.” | 65 |
| S08 · The Collector | Q06 / H16–H18 on three familiar side trails | Compare three stamped objects from places already visited. Finish in Journal. No new inventory currency, merchants or mandatory loop. | X08 “One craftsman stamped every relief, but only the newer pieces bear Soren's initials.” | 70 |
| S09 · Corrupted Land | Q16 / ordinary riverbank, Grove edge | Use two accessible ash edges and H19’s survey to map spread direction; show the clean branch and contaminated channel. | X09 “The channel carries the ash. The clean bank lies above its reach.” | 55 |
| S10 · Guardian’s Legacy | Q22 / sanctum-side safe alcove, reachable after finale | Compare E36 with the old guard list at H20. Update the voluntary memorial and preserve existing Bear rewards. | X10 “The guardian held the post until the last marked family left.” | 55 |
| **Side total** | | | | **620** |

Western Watch and Moonleaf use the current eligibility rules and reward flags. Existing reward flags satisfy their respective completion conditions. The new note objects remain readable on return. The fixed wolves keep their own identities and rewards. Western Watch counts two of those kills toward a distinct report objective, but grants its 70 XP only when the existing bounty actually pays. Early side observations, puzzle outcomes and unique items may be banked where reachable. The required chain can complete without any S01–S10 quest.

## Twenty physical caches

Stable IDs H01–H20 reserve the physical opening, guaranteed contents and any separate loot claim. Common caches offer practical supplies, Rare caches reward exploration, Ancient caches pair mechanics with valuable records or tools, and Guardian caches recognize discoveries or victories around existing encounters. This is a fixed loot design for later phases. The first slice needs H01 and one shared chest model. Validate remaining sites on Android before committing to their density.

| ID | Tier and anchor | Guaranteed record or access | Treasure or practical payoff |
| --- | --- | --- | --- |
| H01 | Ancient · covered rack behind Waterfall Mountain | E10 outpost index. Key is visible outside the cache on the rack. | The index opens three guardian threads and records their safe approaches. |
| H02 | Guardian · Warg approach cairn on safe shelf | E12 Tavin's field report before or after victory | Safe rock path and recovery tip. No additional victory payout. |
| H03 | Rare · eastern bank above the real tracks | E18 Fox outpost notebook | 6 Tide Shards from the existing Fox payout, claimable after the first victory. |
| H04 | Rare · dry shelf north of Central Shelf vent | E24 Boar shelf account | Useful shelter and approach information. Existing guardian payout remains direct. |
| H05 | Ancient · Tidewarden service recess outside sockets | E28 draft and E30 field slip | 4 Tide Shards from the existing Lantern payout after restoration. Both records are available before P02. |
| H06 | Ancient · stable shelf beside final Grove clue | E35 survey rubbing | Permanent optional Survey Lens that switches a Journal sketch between the old channels and Aru's observed route. No precision quest markers or gated hints. |
| H07 | Rare · Western Rise fork with paired marks | X01 supply-route map behind P01 | Optional trail sketch showing an already walkable shortcut. |
| H08 | Common · safe return bend near ordinary herb 2 | S01 trail grade sketch | One healing potion as an alternate claim for ordinary plant 2. The plant remains available until either is collected. |
| H09 | Common · Tideseal outer marker | X02 older rubbing | A permanent notebook comparison strip for the original seal. |
| H10 | Common · Moonleaf approach near ordinary herb 7 | X03 supply tally | One healing potion as an alternate claim for ordinary plant 7. Moonleaf quest flowers retain their own pickups. |
| H11 | Common · western lookout | Watch report copy. X04 follows reporting. | 4 Tide Shards from the existing Western Watch reward after both reporting and chapter completion. |
| H12 | Common · meadow edge | X05 forager's notes | 3 Tide Shards from the existing Moonleaf quest payout after all three flowers. |
| H13 | Rare · dry shelf facing waterfall | Dry-route confirmation sketch behind P04 | Permanent optional Tidewarden signet for the Journal collection display. |
| H14 | Common · lower dry outlook | S06 crossing record | Shows an alternative dry route back. |
| H15 | Ancient · exterior shrine shoulder | X07 pressure relief rubbing behind P05 | A reusable Journal comparison with the active shrine symbols. |
| H16 | Rare · camp return waymark | First stamped object for S08 | First piece of the optional stamped set displayed in the Journal. |
| H17 | Rare · outside Warg starting aggro | Second stamped object for S08 | Second piece of the optional stamped set. |
| H18 | Rare · terrace approach shelf | Third stamped object and X08 comparison | Completes the stamped set and unlocks its display, with no cash-out. |
| H19 | Common · high riverbank | X09 survey and clean-bank diagram | Safe crossing and clean-water branch sketches. |
| H20 | Guardian · safe sanctum approach past Bear | X10 guard list and memorial after victory | 10 Tide Shards from the existing Bear payout and a memorial crest in the Journal. |

The Lens, signet, stamped set and crest are one-time collection items. They offer comparison tools or display value without resale, equip slots, upgrade discounts or combat effects. Basic evidence and hints remain available without them. Ordinary herb IDs 2 and 7 are existing supply sources near `(-15, 9)` and `(34, 7)` respectively in the active island. Confirm both alternate handoffs are close to the original pickup routes and move only the proposed cache anchors if needed. Each shares its existing herb claim with the plant. Moonleaf IDs 8–10 and the 25-Shard reward remain distinct from these two supply substitutions. The approved potion carry limit remains in force.

| Existing reward event | Approved Shards | Direct on the original event | Same entitlement available through |
| --- | ---: | ---: | --- |
| Demon Fox | 24 | 18 | H03 or the original reward notification/Journal (6) |
| Northern Lantern | 12 | 8 | H05 or the original reward notification/Journal (4) |
| Cursed Bear | 38 | 28 | H20 or the original reward notification/Journal (10) |
| Western Watch | 15 | 11 | H11 or the original reward notification/Journal (4) |
| Moonleaf Grove | 25 | 22 | H12 or the original reward notification/Journal (3) |

This redistributes 27 existing Shards. At the events above, the full original value remains available immediately, including from the originating reward notification and Journal. Chest collection and the direct redemption path share a stable claim derived from the same original reward ID. The expanded required route remains 172 Shards and 6 Gems. All four ordinary wolves raise the route to 188 Shards, and both paid optional quests bring the full budget to 228 Shards and 6 Gems. Their respective immediate credits are 152, 168 and 201 before claiming the available portions. Existing Veil Gem payouts, Store prices, gear upgrades and all other Shard awards remain as approved. Already-paid legacy sources and the grandfathered combined 80-Shard Bear/finale entitlement are never retroactively split or reissued.

A cache can record its evidence at opening before the related reward event. Once a reward qualifies, the item or currency can be claimed later using the same claim key. Mandatory records and the fixed H01 key never depend on a wallet, pouch capacity or an optional puzzle. A full pouch leaves a potion unclaimed and preserves later pickup from the plant or cache. Store or loot events never consume one another's claims. Opening/reloading an empty cache cannot pay a quest, encounter, Veil Gem or XP a second time.

## Five environmental puzzles

| ID | Evidence and implementation proposal | Failure and access rules |
| --- | --- | --- |
| P01 · Covered rack and paired cuts | Q06 uses E08 and E09 to find the fixed key at the covered rack and open H01. S01 reuses the paired marks to find the separate H07 niche. | The wrong rack keeps the Journal visible and highlights the direction in E09. No guess consumes the key. |
| P02 · Return the flow | Q14 completion opens Q15. Supported C06 enables the service control. Choose **Hold → Return → Signal** and isolate the infirmary branch. Keep the three sockets order-independent. | A wrong arrangement stays inert and remains retryable. Commit the solve and Q15 together. The Lantern remains unlit until the separate Q16 beacon interaction. Existing lit or completed saves bypass the new gate. |
| P03 · Read the inspection marks | E33 and E35 identify which channel the three stone signs mean. Echo **Hold → Return → Signal** in a short journal/landmark interpretation, then note which ledge reaches the hidden stair. | Guide player to the already accessible eastern route. This interpretation guides Q19/Q20 but cannot override the existing Grove unlock flag, trap a legacy save or require a route backtrack to the shrine. |
| P04 · Cutwater shelf | Compare cut height and waterline from X06; tap the grounded notch in the near marker and open H13. | Wrong choice says which notch is submerged. Dry approach remains available. Optional and reversible. |
| P05 · Spare pressure plate | At H15, compare E26 with the older spare plate. Select **Return** during low-pressure reading to expose the rubbing. | Wrong options explain the symbol. This test plate has no coupling to the active shrine or saved Lantern. |

All puzzles avoid color-only logic, drag precision, frame timing, combat input during Journal focus and mandatory animation replay. A solve stores its final state, and closing or retrying an unsolved panel preserves discovered evidence. Essential interactions always have a second hint route through the Journal. Interior backtracking never depends on chest state.

## Aru’s XP and character level

Use versioned cumulative XP thresholds. Level derives from total XP. Classify exactly one independently earned event per ledger ID. No award for a repeated attempt, reading the same evidence, free retry, refill, reload, repeated death or replaying Skip. Guardian and Bear kill events use their existing defeat outcomes as the canonical triggers for Q08/Q10/Q12/Q22 XP. Early defeat credits the event immediately, then the associated dossier closes when the observation is available. The same kill never pays XP again. Cue completion and individual clues have no XP separate from their quest event. Q23 pays only once on the current completion transition. Q24 is a separate optional observation beyond the paid ending.

| Level | Cumulative XP | Role in Chapter I |
| --- | ---: | --- |
| 1 | 0 | New journey, all core controls available |
| 2 | 100 | Opening |
| 3 | 250 | Camp and route |
| 4 | 450 | First branch |
| 5 | 700 | Multiple guardian threads |
| 6 | 1,000 | Shrine work |
| 7 | 1,350 | Grove and cave |
| 8 | 1,750 | Bear or finale |
| 9 | 2,200 | Significant optional coverage |
| 10 | 2,700 | Full proposed Chapter I completion |

Earned XP carries into later chapters without truncation. The threshold table ends at level 10 for Chapter I. Valid totals carry forward for future versioned thresholds. Phase B proposes the level in the existing HUD, a brief level notice and a Journal progress line with XP and the next threshold. It leaves combat statistics, equipment bonuses, all existing rewards and player abilities as they are.

### Phase B budget from currently implemented events

These are calculated attainable XP totals for a fresh Phase B journey using the current playable event set and the proposed weights. Aru does not receive this XP in the current build. This table is the award allowlist for Phase B. Every other Q or S source is reserved until its own approved gameplay event exists. The overlap in IDs lets the expansion reuse the same claims and avoid paying again for completed events.

| Stable claim | Existing event | Count × XP | Route |
| --- | --- | ---: | --- |
| `ch1.wolf.0`, `ch1.wolf.1`, `ch1.wolf.3`, `ch1.wolf.4` | First defeat of each fixed ordinary-wolf spawn from `world_data.cleared` | 4 × 20 = 80 | Optional |
| `ch1.q08` | Actual Dire Warg defeat at active spawn `CampDemon2` | 1 × 130 = 130 | Main |
| `ch1.q10` | First Demon Fox defeat, `guardian_quest.fox_defeated` | 1 × 130 = 130 | Main |
| `ch1.q12` | First Demon Boar defeat, `boar_defeated` | 1 × 130 = 130 | Main |
| `ch1.q16` | First successful Northern Lantern restoration, `world_data.lantern` | 1 × 55 = 55 | Main |
| `ch1.q19` | Existing three-site Grove clear, `ancient_grove_investigated` | 1 × 65 = 65 | Main |
| `ch1.q22` | First Cursed Bear victory, `cursed_bear_defeated` | 1 × 300 = 300 | Main |
| `ch1.q23` | Existing Chapter I Awakening completion transaction, normal playback or Skip, `lantern_awakening` | 1 × 175 = 175 | Main |
| `ch1.s04` | Existing Western Watch reward actually awarded, `bounty_reward` | 1 × 70 = 70 | Optional |
| `ch1.s05` | Existing Moonleaf quest reward actually awarded, `grove_reward` | 1 × 55 = 55 | Optional |

| Phase B route from a fresh save | XP | Level |
| --- | ---: | ---: |
| Three guardian first defeats | 390 | 3 |
| Plus Northern Lantern and Ancient Grove | 510 | 4 |
| Plus Cursed Bear | 810 | 5 |
| Plus Chapter I finale | 985 | 5 |
| Plus four wolves and both existing side rewards | 1,190 | 6 |

Existing tutorial, tree/spoor, partial Grove, socket and individual pickup flags can preserve gameplay progress. They carry no separate Phase B XP. No awards for proposed deductions, puzzles, cache openings, reserved quests or the bridge coda. The expanded main route adds 970 XP in approved future content. Full completion adds another 45 for the coda and 495 for the eight future sides, bringing 1,190 to 2,700. No compensating XP or lowered thresholds to meet the expansion targets early.

### Expanded route targets

| Route / checkpoint | XP earned | Level | Shards / Gems before spending |
| --- | ---: | ---: | --- |
| Leave Camp dossier after Q06 | 350 | 3 | 0 / 0 without early optional kills or guardians |
| Three guardian cases and kills complete | 935 | 5 | 72 / 3 |
| Northern Lantern restored | 1,200 | 6 | 84 / 3 |
| Cave approach after Q20 | 1,405 | 7 | 92 / 3 |
| Bear defeated with mandatory evidence | 1,780 | 8 | 130 / 5 |
| Chapter complete at Q23 | 1,955 | 8 | 172 / 6 |
| Main and optional bridge coda | 2,000 | 8 | 172 / 6 |
| Normal search add three side quests and two wolves | 2,175 | 8 | 180 / 6 for the selected side quests |
| Completionist with Q24, ten sides and four ordinary wolves | 2,700 | 10 | 228 / 6 |

The normal-search example starts from Q23 and selects S01 (60), S03 (55) and S07 (65), plus two ordinary wolves (40). Four ordinary wolves use the existing unique spawn IDs 0, 1, 3 and 4, with 20 XP per first defeat. A route with another 25 XP or more crosses level 9. Skipping Q24 alone leaves a full remaining route at 2,655 XP, level 9. These are budget simulations with every selected source earned once, separate from measured playtime or combat balance.

### Future level benefits for separate approval

| Level | Candidate unlock | Limits and playtest question |
| --- | --- | --- |
| 3 | Evidence pinning. Keep one comparison from a closed case available in the existing Journal. | Basic comparisons, guidance and accessibility stay available from level 1. |
| 5 | Guard follow-up skill. A deliberate next sword tap after a timed guard can give a single opening against an interruptible ordinary enemy. | Use the existing touch buttons. Keep a cooldown, normal damage and stamina cost. Test the timing against dodge and guard use. Boss stagger and invulnerability remain protected. |
| 7 | Trail recovery passive. Improve stamina recovery during low-pressure traversal after a clear out-of-combat delay. | No effect during combat, active dodge/sprint or boss pursuit. Prevent stacking and test escape/re-entry exploits. |
| 10 | Mastery choice. Let a player choose either traversal recovery or a guard-focused mastery with reduced stamina spent on one precisely timed block. | Mutually exclusive, no raw damage, heal refill, purchasable XP or mandatory gates. Prototype against existing equipment and all four encounters before any tuning approval. |

These are proposals for a separate phase with its own combat and mobile review. Phase B exposes only XP and level feedback.

### Combat and economy controls

- Preserve one landed action producing one damage event, current heavy and combo multipliers, stamina, guard, dodge timing, boss health, Rage and pressure, potion power, relic removal and equipment sharing. Levelling adds no attack, HP, stamina, armor, heal, action timing or guard changes in the proposed baseline. Crimson Warden remains cosmetic, costs two Gems and has no XP bonus.
- The seven required payout events total 172 Shards and 6 Gems. Four ordinary wolves add 16 Shards. Moonleaf (25) and Western Watch (15) bring full income to 228 Shards and 6 Gems. Cache alternate claims preserve the existing total and the existing reward-time availability. At the Bear entrance the required route can invest 52 in blade level 2 and 16 in armor level 1, leaving 24 Shards when the available portions are redeemed. Blade level 3 before the Bear still requires sufficient optional income. Full budget allows 178 Shards for blade level 3 plus armor level 2, leaving 50. A cumulative level 4 track costs 246 and is outside a fresh budget. The grandfathered combined 80-Shard Bear/finale entitlement is preserved.
- Validate three equip configurations against all four existing bosses once implementation is authorized. At attack 1, level-2 attack 3, and level-3 attack 4, the Bear’s 90 HP implies 90/30/23 ordinary hits or 23/8/6 all-heavy hits under ideal connection. These are ideal connected-hit counts under the stated damage model. Actual fight length remains a playtest question. Also replay Warg, Fox and Boar on each configuration using existing moves, with documented recovery opportunities and physical attempts. Record elapsed time, damage taken, potions, failed attempts and achievement of safe exit. No clue prompt is a mandatory buff.

## Save compatibility and atomic rewards

Current campaign schema is 6 and older saves already migrate through the campaign store. Future implementation proposal is a new version with explicit migration from 1–6. Keep existing campaign and settings paths, primary/backup fallback, temp write validation, autosave serialization, progress-unreadable handling and rollback. Keep unrelated fields and all earned items. Never infer XP from balance, upgrades, potions or time played.

| Starting save state | Reconstruction and XP policy |
| --- | --- |
| Fresh | New rules, zero XP, no claim IDs. Existing New Game starting gear and three potions. |
| Beach/camp and partial old saves | Bank proven observed opening flags separately. Credit four ordinary wolf IDs only for saved defeated spawns. Exclude retired spawn 5 and Warg index 2 from ordinary-wolf XP. A saved tutorial interaction is only evidence for that beat. |
| Guardian flags before expansion | Credit explicit Fox and Boar defeat proof. A legacy Warg claim requires independently persisted evidence of an actual Warg defeat. The current tuple of cleared index 2, Root fragment and guardian data can result from migration and cannot establish identity by itself. When it is the only evidence, preserve the fragment and existing eligibility without Q08 XP. New live Warg victories use the active guardian-defeat hook. |
| Shrine seats, lit Lantern, or partial Grove | Retain socket mask, Lantern state, claw-tree flag and ordered Grove stage. A stored original-version lit Lantern earns Q16 when the field records restoration. The synthesized v1 Lantern flag grants access only. Earn Q19 once from explicit Grove clear. Keep prior milestones open and reserve new puzzles and deductions for real play. |
| Cave or post-Bear | Preserve position, descent eligibility, safe exits and Bear flag. Credit Q22 once for a saved defeat. Allow entry to already accessed rooms or altar, even with new dossier pages unresolved. Never spawn Bear just to reveal a note. |
| Completed and passage open | Preserve completion and permanent passage. Credit Q23 from explicit Awakening flag. Enable optional Q24 and historical dossier recap without requiring replay. A legacy chapter-completion flag lacking Awakening proof is grandfathered for completion and all old rewards. Keep the approved one-time legacy altar path eligible where the original rules allow it. |
| Western Watch / Moonleaf already paid | Credit S04/S05 XP from the existing reward flags exactly once, preserve paid state and expose optional notes as read-only progress evidence. |

Read explicit historical evidence before running any legacy normalization that can synthesize fields. Display a Previously Resolved summary for prior access, keep genuinely new entries available for optional replay, and award later quest XP only for a genuine new event without a claimed predecessor. A current reward and its legacy equivalent share one stable ID. Primary and backup reads use the same deterministic mapping. Validate types, bounds, reserved IDs, duplicate or contradictory entries and ledger/XP consistency. Keep a tested upper bound above Chapter I without letting repeated events inflate totals.

| Legacy fixture as originally stored | Expected migrated XP and level | Preserved state |
| --- | --- | --- |
| v6 partial hunt with ordinary wolves 0 and 1 cleared and Fox defeat recorded | 20 + 20 + 130 = **170 XP, level 2** | Two clears, Fox completion, Tide fragment, balances and owned equipment. |
| v6 lit Lantern with wolves 0 and 1 cleared, Fox and Boar flags, only the ambiguous Warg tuple, and two of three Grove observations | 40 + 260 + 55 = **355 XP, level 3** | Three fragments, lit Lantern and exact Grove stage. No forced P02 replay. Last Grove observation can earn Q19 once. |
| v6 post-Bear with Fox, Boar, lit Lantern, completed Grove, defeated Bear, ambiguous Warg and no optional clears or Awakening | 260 + 55 + 65 + 300 = **680 XP, level 4** | Bear victory and altar eligibility. Finishing or skipping the existing Awakening can add 175 XP once. |
| v6 completed with four wolves, Fox and Boar, lit Lantern, Grove, Bear, explicit Awakening, both paid sides and ambiguous Warg | 80 + 260 + 55 + 65 + 300 + 175 + 70 + 55 = **1,060 XP, level 6** | Existing passage, chapter, quests and full earned inventory. No new chest redistribution on already-paid events. |
| v1 completion-only save with synthesized clears and lit Lantern, no explicit Awakening or defeat proof | **0 XP, level 1** | Completion, earned economy and original legacy altar eligibility. No forced story replay or duplicate legacy payout. |

For a future commit transaction, stage evidence/quest state, reward claim and XP/currency/item changes together. Persist a schema migration with the initialized ledger and schema version in the same atomic save before any XP feedback. On failure restore the prior fields, preserve the last valid checkpoint and let the player retry. Route simultaneous reward actions and autosaves through the existing serialized writer so stale snapshots cannot overwrite a claim. Upon recovery compute eligibility from the valid recovered snapshot. Migration may reconstruct the same claims and XP total but never adds the reconstructed amount to a previously initialized ledger. Stable IDs remain independent of localization, position or node lifetime. Bridge recovery stays independent of XP and chest state.

## Mobile budget and review checks

- Use the existing Compatibility renderer, Moderate and High settings, navigation, minimap and touch-safe landscape HUD. Evidence is static mesh, small decal or text near existing surfaces. Do not spawn a second full island, a new light per clue or volumetric puzzle effects. Draw only the active local search area; activate proximity/Interact using existing near-player sampling and stop transient VFX outside it. Reuse one chest model and material family, with bounded one-shot animation/audio, no long-lived particles.
- Keep up to two simultaneously eligible Interact targets in typical clue clusters and expose only the closest valid action at a time. Use comfortably separated touch areas, wrap on phone landscape, support custom HUD safe areas and left-handed layouts. Investigation never consumes a held combat touch when Journal opens. Keep Back, Skip and recovery behavior.
- On comparable builds measure frame time p50/p95, memory peak, thermal/battery readings and sustained FPS at coast, forest, three fights and cave. Record the same traversal and quality mode for 15–20 minutes unplugged per condition on Galaxy A37 plus another Android landscape aspect ratio. Acceptance targets are no sustained regression against the current observed native settings and no new dropped-input or camera obstruction during the densest case. Hosted headless runs establish functional coverage, and physical-device measurements establish phone acceptance.
- Dependency review covers all six guardian orders, early fragment and clue collection, tutorial skip and bypass, failed deduction/retry, fixed key pickup, any socket order, ordered Grove interactions, early cave entry and retreat, Bear death/retry, cinematic playback and Skip, bridge fall and reload, no repeated currency/XP, inventory-cap behavior and older partial/completed saves. Confirm confidence labels prevent identifying Neris or a Dragon motive before the evidence exists.
- Owner review gates are the chronology and culpability, exact evidence copy, quest count and storage rules, optional route density, XP thresholds and the combat-neutral starting budget. Proposed placements and timings require later traversal and physical touch validation.
