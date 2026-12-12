# The Curse Awakens — Chapter I investigation design

**Phase 7.2.4-A proposal for owner review.** The existing opening, combat, world, economy, Store, Armory, saves and cinematics form the playable baseline. Quest IDs, texts, checks, props and placements below are proposed content. World positions are placement anchors for later terrain and reachability checks.

## The truth in order

1. The Tidewardens built a containment circuit. Root anchors it in the forest, Tide gives the pressure somewhere to circulate, and Beacon reports its state. The Northern Lantern is the isolating key. The old bell warns people first. With the service circuit connected, its final held note also completes an armed setting.
2. A wasting illness reached the camps. Soren, the Lantern keeper, changed **contain** to **draw**, intending to pull a minute dose through an infirmary channel. He copied a forked mark from an old rubbing into the margin of his draft. The draft specifies a shutoff at one measure. The reversed circuit has no such limit once the final note holds.
3. Tavin observed black pressure at three outposts before any guardian attacked. Root, Tide and Beacon had one keeper stone each. Animals caught the expelled fragments when the incomplete reversal split the socket ring. The stones continue to conduct through the afflicted animals. A clean fracture, visibly embedded stone and an outpost diagram establish this without requiring a flashback.
4. Neris tested the drain, saw the pressure climbing, ordered evacuation along marked routes and cut the bell rope before the final note. That prevented full draw. The partial pulse had already driven contamination into roots, low water channels and the animals. Residents carried the sick away. The records account for the evacuation from the island sites Aru surveys. Other evacuees' whereabouts are open.
5. Aru isolates the draw line, seats the three existing fragments and proves the repaired circuit returns pressure under the eastern mountain. The existing Northern Lantern beacon completes restoration. Bear spoor and the three Grove observations then lead to the cave, where Neris's record identifies the Bear as the guardian holding the inner pressure below the outer ward.
6. The corrupted Bear holds the route to the altar and attacks on encounter. Aru defeats it using existing combat, takes the keeper's existing route into the sanctum and places the restored Lantern in its altar. The altar equalizes the inspection passage. The approved pedestal descent, gate retraction, roar, continuous passage camera, darkness and crimson eye follow. The local answer is Soren's reversal and Neris's interrupted alarm. One Charcoal Black Dragon, known as Tidewraith in older material, remains a distant mystery. The source of the forked mark and the Dragon's relationship to the ward remain open.

Soren and Neris are shown through their work and handwriting. Tavin's route is reconstructed through field records. Aru never needs a new voiced NPC, a flashback or an explanation from the Dragon. Repeat investigations replace long dialogue with short physical descriptions and journal comparisons.

## Baseline route and placement anchors

| Zone | Existing anchor or behavior | Proposed placement |
| --- | --- | --- |
| Beach and approach | Start near (0, 27), ash stone near (-3.65, 25.5), opening bell near (-16, 16) | Torn warning and rope on the inland approach. Safe read positions use existing trail edges. The opening sound and touch tutorial stay playable. |
| Tideseal / shrine | Broken seal at (-44, 54), forest shrine at (-49.1, 51.6) | Put the original order panel on the intact face across from the central breach and the service instruction near the beacon. Three existing sockets retain fragment identity and any insertion order. |
| Camp and junction | Abandoned camp (-53, 29), Woodland Trail (-37, 27), Western Rise (-43, 7) | Camp rack, departure board and clue-backed cache. Keep beginner bypass and optional tutorial wolf routes open. |
| Guardian branches | Warg (37, -47), Fox (46, -20), Boar (-20, -34) | Evidence on safe approach or exit shelves outside initial aggro, sampled on the ground in implementation. Preserve northern foothills, eastern terrace and central shelf distinctions. |
| River and Grove | River claw tree (19.2, -26), Grove (9, -45), seal inlay (8.8, -43.15), inland tracks (13, -39) | Reuse intermittent Bear prints, the claw tree and all three Grove sites. No manufactured root-cable trail. |
| Eastern cave and temple | Mouth (76, -17), hidden threshold near (67.8, 20), chamber uses internal coordinates at y≈34–40 | Existing tunnel, stairs and combat hall. Add a readable lintel/rune arrangement on an approach alcove. Keep carvings, cache and inspection locations clear of the charge lane and camera. |
| Sanctum and cavern | Existing sealed rear wall, Lantern altar and continuous passage. Bridge safe checkpoints around (2.7, 34.08, 49) and (2.7, 34.08, 79) | Finale is paid when the passage opens. Optional record on a supported far landing, clear of bridge edges and recovery points. |

Exterior tuples are Godot x/z anchors with terrain height supplied by the existing ground query. Cave placement uses the correct active cell transform. Geography, collision, recovery positions and encounter placements remain the baseline.

## Main quest sheets

Prerequisites control the **journal objective and deduction**, while physically reachable observations, fragments and kills are banked immediately. Existing access and completion flags take precedence for previously reached milestones. **AND** applies to comma-separated requirements. Evidence tags (E) refer to the exact text below. Unlocks and XP are proposals. Every quest ID in this table also reserves one stable source `ch1.qNN` in the XP ledger.

| ID | Act · quest | Activation prerequisites | Completion conditions | Physical action and payoff | XP |
| --- | --- | --- | --- | --- | ---: |
| Q01 | I · The Silent Shore | New journey | E01 observed | Track the ash from shore. Keep the existing movement and camera tutorial. | 30 |
| Q02 | I · The Severed Bell | Q01 | E02–E04 and C01 | Compare the cut rope, warning and tracks at the post, then follow the evacuation route. | 90 |
| Q03 | I · Ash on the Stone | Q02 | E05 and existing broken-seal inspection | Read the ash direction at the breach and follow the warm-root lead. | 55 |
| Q04 | II · Echoes of the Lost | Q03 | E06–E07 | Check the camp tally against the empty water racks and inspect the cold fire. | 60 |
| Q05 | II · A Camp Without a Fight | Q04 | E08–E09 and C02 | Reconstruct the evacuation and pin the junction. The tutorial Wolf remains bypassable. | 70 |
| Q06 | II · The Warden's Locked Cache | Q05 | E09, fixed rack key acquired, H01 opened and E10 read | Follow the paired cuts to the covered rack. The key and cache interaction are available independently of E10. | 45 |
| Q07 | III · The Scout's Last Trail | Q06 | E11–E14 and C03 | Compare cairn and boundary marks from the safe shelf, then identify the rock approach and recovery window. | 65 |
| Q08 | III · The Beast at the Cairn | Q07 | Existing Warg defeat and E15 observed | Compare the recovered Root fragment with the cairn fracture. | 130 |
| Q09 | III · The Vanishing Footprints | Q06 | E16–E19 and C04 | Follow the track that depresses silt and breaks reeds to the real turning stone. | 65 |
| Q10 | III · Phantom Veil | Q09 | Existing Fox defeat and E20 observed | Match the Tide fragment’s chip to its outpost seat. | 130 |
| Q11 | III · The Ravaged Sanctuary | Q06 | E21–E24 and C05 | Read the vent and gouges from the sheltered shoulder. Pick a safe approach outside the charge lane. | 65 |
| Q12 | III · Wrath of the Wild | Q11 | Existing Boar defeat and E25 observed | Match the Beacon fragment to the pressure cap’s notch. | 130 |
| Q13 | IV · The Forgotten Shrine | Q08, Q10 and Q12 | All three existing shrine sockets record their fragments seated | Use the original socket interactions in any order. Bank any previously seated fragments. | 50 |
| Q14 | IV · A Word Rewritten | Q13 | E26–E28 compared | Align the original rubbing and Soren’s altered circuit marks. Compare the signed draft and seal impression. | 80 |
| Q15 | IV · The Broken Resonance | Q14 | C06 supported by E03, E08, E29 and E30, and P02 solve committed | Identify Neris and explain the cut. Set Hold, Return, Signal on the service control with the draw branch isolated. | 80 |
| Q16 | IV · Light Against Darkness | Q15 complete and all three fragments seated on a fresh route | Successful use of the existing beacon records the Northern Lantern as lit | Restore the Lantern in a separate Interact. Reveal the river route and preserve the original payout. | 55 |
| Q17 | V · The Lantern's Shadow | Q16 or recorded lit-Lantern eligibility | E31 and existing claw-tree investigation recorded | Read the four cuts. Follow the existing physical spoor toward the Grove. | 45 |
| Q18 | V · Claws in the Grove | Q17 or recorded Grove route eligibility | E32–E33 observed in existing Grove order | Inspect the ember roots and the bedrock inlay. | 50 |
| Q19 | V · Three Signs of the Ward | Q18 or recorded Grove route eligibility | E34–E35 and C07 on the expanded route. Existing Grove clear remains authoritative for cave access | Read the third clue. Compare the inlay and survey through the inspection marks. P03 helps find the route. | 65 |
| Q20 | V · The Forgotten Passage | Q19 or existing cave access | Reach the eastern mouth and approach latch | Follow the existing stairs and inspect the latch from the safe side. | 45 |
| Q21 | VI · The Last Warden's Warning | Q20 | E36–E38 and C08 supported | Compare the keeper record, tracks and relief before entering the Bear arena. | 75 |
| Q22 | VI · The Cursed Bear | Q21 for the dossier. Arena activation retains existing eligibility | Existing Bear victory recorded | Fight the existing boss. Bank an earlier victory and retain the original sanctum unlock. | 300 |
| Q23 | VII · The Lantern Awakening | Q22 or grandfathered victory eligibility, lit Lantern, and existing altar prerequisites | E39 recorded and existing Awakening finish or Skip committed | Record E39 at the altar and preserve the one-time completion, payout and permanent passage opening. | 175 |
| Q24 | VII · Beyond the Veil | Q23 or eligible completed save | E40 observed | Optional bridge coda. Compare the old mark from the safe landing and return freely. | 45 |

Activation exposes a quest and its guidance. Completion evaluates the recorded objectives separately. Observe and bank accessible evidence, socket states and existing encounter outcomes even before a dossier activates. On activation, reconcile that state in dependency order. Guardian reward/XP keys attach to the underlying first defeat, independent of dossier close. E15, E20 and E25 remain readable at their outposts or through the recovered-fragment record even after a body disappears.

**Q06 and E10.** Q05 activates Q06. E09 points to the rack, and the fixed key is on that rack outside H01. Neither the key nor the cache requires E10. Using the key opens H01 and produces E10, completing Q06 when the quest is active. If the key or E10 is acquired early, the recorded state counts at activation. H07 is optional and never provides the H01 key.

**P02, Q15 and Q16.** Q14 unlocks Q15. C06 makes the service control ready for a solution. A correct P02 configuration records the solve and completes Q15 together. P02 has no separate XP and never waits for Q15 completion. On a fresh route Q15 and all three seated fragments expose the existing Q16 beacon action. The configuration itself leaves the Lantern unlit. The player must then use the beacon, and its first successful restoration completes Q16 and grants the existing reward. A legacy lit Lantern bypasses the retrofit gate, retains paid state and can offer the missed dossier as an optional revisit.

**Guardian and finale continuity.** All three branches open together after Q06. Test Warg–Fox–Boar, Warg–Boar–Fox, Fox–Warg–Boar, Fox–Boar–Warg, Boar–Warg–Fox and Boar–Fox–Warg. Each works with kills before activation or before evidence is read. The existing Bear arena still activates on real entry when eligible. The existing victory, altar and Awakening eligibility survive migration, and an already defeated boss never respawns to satisfy a new dossier.

```mermaid
flowchart TD
    Shore["Q01–Q03 • Shore, bell and breach"] --> Camp["Q04–Q06 • Camp and cache"]
    Camp --> W["Q07–Q08 • Warg / Root"]
    Camp --> F["Q09–Q10 • Fox / Tide"]
    Camp --> B["Q11–Q12 • Boar / Beacon"]
    W --> Shrine["Q13–Q16 • Sockets, reversal, restore"]
    F --> Shrine
    B --> Shrine
    Shrine --> Grove["Q17–Q20 • Claw tree, three Grove clues, cave"]
    Grove --> Bear["Q21–Q22 • Keeper record and Bear"]
    Bear --> Altar["Q23 • Existing altar / playback or Skip"]
    Altar -. optional .-> Bridge["Q24 • Bridge landing evidence"]
```

## Case sheets and required evidence

Quoted strings are the exact proposed observation copy for review. Contextual Interact records evidence within a readable approach. Journal labels distinguish **Observed**, **Supported**, and **Unresolved**. A deduction compares two or three relevant cards and selects a conclusion. Wrong links acknowledge any fact they support, name the missing contradiction and retain all progress. Progressive hints name the region, then a landmark, then the precise comparison. Hints are available at every level. The case ID reserves a completion flag, and the corresponding quest row reserves the only XP for that discovery.

### C01 · The severed bell (Q02)

**Question.** Accident, beast strike or deliberate interruption? **Answer.** Someone cut the rope before the final note. E02 and E03 show a fresh blade cut and timing, while E04 shows the post stayed upright and the tracks left in an orderly direction. E05 later explains the pressure path. No early clue identifies Neris. If visited early, retain observations in the dossier. **Unlock.** Follow the ash and the cleared evacuation route.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E01 | Shore ash stone | “Black grit lies above the high-water line. The smear continues inland.” |
| E02 | Low rope end at the bell | “The rope has one clean diagonal cut. The loose fibers above it are dry.” |
| E03 | Torn warning on the bell post | “Warning first. Never hold the final note while the service line is open.” |
| E04 | Bell footing, readable from path | “The post is sound. Bootprints turn inland together. No claw marks touch the rope.” |
| E05 | Existing broken seal center | “Ash crosses the fresh gap from below. The intact carved edge stays clear.” |

### C02 · The missing Wardens (Q05)

**Question.** Did the camp fall in a fight, or did its Wardens choose to leave? **Answer.** Neris moved the sick first, then the rest left in groups. E06 shows counted loads, E07 an explicitly evacuated fire, E08 the chief's instructions and E09 the cache marker. A desertion theory cannot account for the water allotment or planned cache. **Unlock.** Open the existing route toward the three outposts after retrieving the H01 index. Key and index stand in the world independently of the deduction.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E06 | Camp water rack | “The water tally lists three groups. Each group took a counted share.” |
| E07 | Existing abandoned fire | “The fire is cold. The roots are warm. The camp gear was stacked before people left.” |
| E08 | Camp departure board | “Neris's order. Carry the fevered first. Leave Tavin's route and the keeper key at the covered rack.” |
| E09 | Woodland junction dispatch plate | “Covered rack, under the paired cuts on the landward beam.” |
| E10 | H01 fixed index | “Root watched the northern cairn, Tide watched the eastern bank, Beacon watched the low shelf.” |

### C03 · The scout's last trail (Q07–Q08)

**Question.** Did the Warg hunt Tavin, or defend the contaminated boundary? **Answer.** The observations prove a defensive loop around the embedded Root fragment and point to contamination as the preceding harm. Tavin's ultimate fate is uncertain. E11 + E13 locate the loop, E12 and E14 establish ash exposure before the first animal attack. E15 corroborates after defeat. **Unlock.** Root recovery remains the existing encounter payout. Permanent cairn and broken boundary supply early-kill evidence.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E11 | Northern approach broken cairn | “Heavy tracks repeatedly circle the cairn. A single boot trail leaves it toward rock.” |
| E12 | H02 scout report | “Tavin, first watch. Ash rose here before anything lunged. I wrapped my hand and took the rock path.” |
| E13 | Safe edge beside the cairn | “The outer strides stop at the ash line. The inward strides are deep and repeated.” |
| E14 | Boundary paint on surviving stone | “Root stone missing. Breach reported before the guard animal turned.” |
| E15 | Cairn after victory / persistent fragment entry | “The recovered Root stone matches the clean fracture in the cairn. Ash lies inside its broken face.” |

### C04 · The vanishing footprints (Q09–Q10)

**Question.** Which trail is physical, and how did the Fox reach the eastern terrace? **Answer.** The veil copies apparent movement. Weight impressions and reeds give the real route. E16 + E17 contradict water-crossing copies, and E18/E19 corroborate the route before combat. The shimmer remains an optional live tell. **Unlock.** Confirm the Tide fragment without requiring a veil demonstration or kill after inspection.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E16 | Soft east-bank silt | “One line sinks through the silt and bends north. The other shapes leave the surface smooth.” |
| E17 | Reeds at the terrace approach | “Only the northward line broke wet reeds. The false tracks cross reeds that are still standing.” |
| E18 | H03 outpost notebook | “Track the weight in the mud. The copy follows where you look.” |
| E19 | Grounded marker outside aggro | “A tide glyph is scratched into the real track's turning stone.” |
| E20 | Tide outpost post-defeat record | “The Tide fragment carries the same edge chip as the outpost's empty seat.” |

### C05 · The ravaged sanctuary (Q11–Q12)

**Question.** Did the Boar raid the supply shelter, or charge a pressure release? **Answer.** The vent broke outward first. The charge crossed it on a straight heading and ended at stone. E21 + E22 show the force order, E23 rules out a supply raid, and E24 corroborates the shelter timing. **Unlock.** Telegraph cue in the guide. Existing charge, sweep and stomp continue. E25 resolves the fragment without waiting for any particular attack.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E21 | Central Shelf vent face | “The cap split outward. The first break lies beneath the hoof gouges.” |
| E22 | Shelf shoulder outside charge lane | “A straight pair of gouges ends at the stone. Short recovery prints turn back from it.” |
| E23 | Shelter rack near approach | “The food latch is closed. A dark fan of grit points away from the vent.” |
| E24 | H04 shelf account | “Pressure first, tusks after. We carried the supplies uphill before the vent broke.” |
| E25 | Beam base after victory | “The Beacon fragment fits the pressure cap's fractured notch.” |

#### Broken Warden Quarry — planned Demon Boar encounter

Give the Beacon guardian a dedicated quarry on the low shelf in the eastern foothills. The coordinates above describe the current island encounter. Select the future quarry site during terrain testing.

- **Discover the gate.** Aru can reach the closed freight gate early. Two deep tusk marks score the stone beside it. Loose stones rattle and heavy breathing carries from inside. Inspecting the marks banks the observation for a later visit.
- **Find the winch.** The H01 Outpost Index behind Waterfall Mountain names Beacon’s “low shelf.” After reading E10, follow that landmark around the quarry wall and turn the old freight winch to open the gate. Remember the opened gate on reload. An early E10 discovery counts.
- **Enter the Boar’s territory.** High rock faces frame a straight haul road with room to dodge on either side. From the gate, Aru sees the Boar rooting behind a fallen column. Crossing into its territory makes it turn, scrape the ground and telegraph its first charge. Leave room to watch from the entrance and retreat along the same road.
- **Keep the guardian order open.** Only the Boar uses this local gate. Warg and Fox keep their existing access. The Boar can still be the first guardian defeated once Aru opens the quarry. Carry existing Boar victories, fragments and reward claims forward. Opening the gate grants no second encounter or payout.

### C06 · The broken resonance (Q14–Q15)

**Question.** Who changed the circuit, and why did someone silence the alarm? **Answer.** Soren's signed draft reverses an isolator to dose the infirmary. Neris's field order interrupted the held note after the first unsafe pulse. E26–E28 distinguish an original wall instruction, a later scratched command and the signed draft. E03, E08, E29 and E30 establish timing, warning purpose and attribution. Summarize split culpability. **Unlock.** Service control puzzle P02 and the existing Beacon interaction. Keep seats and clues banked if done first.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E26 | Original ring engraving | “Hold pressure under the eastern stone. Return any spill to the Tide line.” |
| E27 | Fresh service scratch, with a seal impression matching E28 | “Turn hold to draw. Feed the infirmary channel one measure.” |
| E28 | H05 signed draft with keeper’s stamped seal | “Soren, Lantern keeper. I copied the forked mark from the old rubbing. Shut the channel at one measure.” |
| E29 | Shrine instrument plate | “Warning stroke reports pressure. The held note latches an armed service circuit.” |
| E30 | H05 keeper's field slip beneath draft | “Neris. Draw armed. First pulse black. Evacuation sent. I cut the rope before the hold.” |

### C07 · Beneath the roots (Q17–Q20)

**Question.** Do the cuts point toward a marauder outside, or an older route to an underground pressure gate? **Answer.** The roots follow the return channel and the large tracks turn back toward the service route. E31–E33 map movement and function. E34–E35 pair three symbols with the safe route order. The thesis that breaking the tree would stop the curse contradicts the branch direction in E32. **Unlock.** Existing Grove complete flag and stairs. Evidence visible ahead can be noted independently; the existing three site reactions advance in order, with clear directions between them.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E31 | Existing riverside claw tree | “Four deep cuts expose fresh wood. The great pawprints turn north toward Ancient Grove.” |
| E32 | Existing ember roots | “The warm ash follows the channel beneath the roots. Branches away from it stay cool.” |
| E33 | Existing Grove bedrock inlay | “Root holds the channel. Tide returns the spill. Beacon points to the eastern inspection stair.” |
| E34 | Existing third Grove track site | “The heavy tracks turn east. The deep toe marks face back toward the mountain.” |
| E35 | H06 survey rubbing beside the third track site | “Set Hold, Return, Signal in that order at the old inspection markers. Follow the eastern bench to the hidden stairs.” |

### C08 · The guardian’s mandate (Q21, optional Q24 follow-up)

**Question.** Is the Bear feeding the curse, and what does restoring the Lantern open? **Answer.** The Bear is the affixed guardian of the altar route. E36 identifies its keeper's station, E37 identifies a separate pressure gate, and E38 explains why Aru needs a stabilized Lantern and a clear sanctum. E39 confirms the motion at the actual altar. E28 + E38 support that the forked mark predates Soren; E40 confirms it beyond the opened passage without explaining the Dragon. Revenge and a presumed Dragon fight are unsupported. **Unlock.** Keeper record prepares the encounter, victory opens sanctum, cinematic opens passage. The optional bridge record adds journal corroboration only.

| Evidence | Placement | Exact observation |
| --- | --- | --- |
| E36 | Eastern approach alcove before aggro | “Neris's final order. Leave the chamber guardian at the return gate. It has held since the first pulse.” |
| E37 | Lintel beside outer recess | “Tracks cross out and back to the same duty pad. The pressure scratches run deeper than the claw marks.” |
| E38 | Old relief beside the keeper record | “Inspection seal. Stabilize the circuit, seat the Lantern and equalize the passage. The worn forked mark lies under older repair mortar.” |
| E39 | Existing altar approach | “The Lantern seat connects to the outer seal. The inscription calls this an inspection passage.” |
| E40 | Optional far bridge landing, at solid stone | “The forked mark under this masonry has the same split as Soren's rubbing. The old cuts pass under the later Warden mortar.” |

## Touch play and continuity

- The first 15 minutes retain movement and camera, readable ash trail, broken seal and contextual wolf encounter. Offer a short bell comparison after the shore clue, and the camp investigation as the first safe optional bypass. Preserve Skip and first-run tutorial decisions. Give the player one tracked lead at a time with a minimap search circle or a grounded waypoint. Discovery creates a journal card and never changes camera ownership.
- Vary the investigation action. Inspect and compare the physical bell damage, retrieve the rack key, follow Fox impressions through the reeds, choose the Boar approach from intact stone, align the shrine control, and read the Grove signs in place. Short Journal comparisons are reserved for reasoning that the physical action alone cannot express. Each guardian case offers a specific approach or recovery tip using existing combat behavior. The player can still engage early and receives no mandatory stat bonus for reading a case.
- Use contextual touch Interact labels such as “Read the rope end” and “Read the camp tally”. Journal comparisons use taps, readable wrapping, Back and Undo. Keep landscape safe areas, gesture protection and custom HUD positions.
- A revisited corpse is never the only clue holder. Encounter evidence remains in the outpost, persistent journal entry or fragment record. A completed seal offers a read action. Visiting the Grove or cave too early records accessible evidence but does not change existing access. Return paths keep beginner bypasses and no mandatory enemy is added.
- At the finale, E39 is read or added as an altar observation during existing activation. Completing or skipping writes the same outcome and first-clear reward. The optional far-side record can be reached after save/reload or bridge recovery. A failed evidence or chest save rolls back the presentation and makes the action retryable. Timing of cinematic, boss health and reward values remain the baseline.
- Main timing hypothesis for an unspoiled new player is 90–150 minutes, with 10–15 minutes for opening and about 30–45 for the three encounter branches. Optional completionist target is 3–5 hours including exploration and retries. The map was audited from the active scene and scripts. Walking times, pickup visibility and physical touch reach require playtesting before these targets are adopted.

[XP, reward, side-quest, treasure and save review](PHASE_7_2_4_A_PROGRESSION.md)
