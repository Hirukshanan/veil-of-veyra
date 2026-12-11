# Phase 7.2.4-D — H01 Warden Cache

## Playable review

One covered cache sits on the northwest shelf behind Waterfall Mountain (x −27, z −85). Walk around the west flank to reach the key shelf and chest. Inspect the lock, take the brass key from the side shelf, unlock the chest, then read the fixed E10 outpost index. The index appears under Cases → Observations. The key can be taken early and the index can be read later. H01 remains accessible to existing saves and does not gate the guardian route.

The first visual pass used a timber rack. The revised shelter uses beveled, staggered stone courses, a weathered slab canopy, a separate key shelf and an oak chest with iron straps and brass seal details. The oak grain texture was authored locally. Stone uses the existing rocky terrain texture. The hinged lid and fitted solid bodies sit on terrain sampled at the rear shelf. The chest uses batched meshes, a short lid animation and no new lights or particles.

## Progress and rewards

H01 stores an optional record in schema 8. The stable H01 entry records key taken, chest opened and index read. E10 is implicit in the final state. The existing serialized campaign writer commits transitions and the world snapshot together. A failed write restores the previous state and visible props, so the player can retry. Rapid touch handoff is guarded while the Interact action changes. A legacy save without the record begins with an untouched cache. The current slice awards the approved index only. Currency, potions, XP, Q06, the paired cuts puzzle and other cache IDs are outside this slice.

## Verification

After relocation, the focused Godot test walked Aru from the western foothill around the mountain to the lock using the player movement controller. Key pickup, opening, reading E10, blocked writes, retries and reloading each stage passed at the new site.

Before relocation, Godot 4.7.2 imported the project, verified 341 LFS files and passed all 16 local intended-art regressions. The H01 check passed against the final shelter, including real touch events, the locked prompt, blocked writes at every stage, retry, visual lid and key state after reload, repeat reads, Journal entry, malformed state rejection and unchanged inventory, currency and XP. The earlier Woodland 1600×738 review includes in-game screenshots and isolated close-ups using the same scene.

A 90-frame matched desktop camera sample measured 16.69 ms median with the prop hidden and 16.74 ms visible. Median whole-frame draw calls were 201 and 235. This measures the render cost of the prop at close range. Galaxy A37 performance, touch acceptance and temperature are pending as requested.

The earlier Woodland-location signed ARM64 review APK is v0.13.8 build 45 with the same package and signing certificate as Phase C build 44. APK metadata and archive alignment passed. Its SHA-256 is `386022B6293B26C15F8FA98944310D4449C39823A192B0B11A509A703BC7F933`. The development preset retains its package ID. Hosted CI remains pending.

The work is on `feature/phase-7.2.4-d-treasure` from merged Phase C commit `cdd7ddf`. The working tree holds the uncommitted review changes for owner approval.
