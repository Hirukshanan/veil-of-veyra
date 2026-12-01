# Phase 7.2.3 — Chapter I economy

Keep the approved rewards and prices. A fresh Chapter I offers **228 Tide Shards and 6 Veil Gems** with all optional income. The required progression pays 188 Shards. Store and Armory spending is optional. This pass clarifies the Store’s potion count and verifies the reward and transaction paths.

## Rewards and timing

New Game starts with 0 Shards, 0 Gems, 3 healing potions, the starter blade and Ranger Outfit equipped, and weapon and armor upgrades at level 0.

| First completion | Tide Shards before → after | Veil Gems before → after |
| --- | ---: | ---: |
| Four ordinary wolves, 4 each | 16 → 16 | 0 → 0 |
| Dire Warg Guardian | 20 → 20 | 1 → 1 |
| Demon Fox Guardian | 24 → 24 | 1 → 1 |
| Demon Boar Guardian | 28 → 28 | 1 → 1 |
| Northern Lantern restoration | 12 → 12 | 0 → 0 |
| Ancient Grove investigation, all clues | 8 → 8 | 0 → 0 |
| Cursed Bear | 38 → 38 | 2 → 2 |
| Chapter I completion | 42 → 42 | 1 → 1 |
| Moonleaf Grove, all three flowers | 25 → 25 | 0 → 0 |
| Western Watch, reported and Chapter I complete | 15 → 15 | 0 → 0 |
| **Fresh Chapter I total** | **228 → 228** | **6 → 6** |

The three guardians also grant their three seal fragments. The shrine and scarred-tree interactions advance the quest. Each of the 11 island herbs grants one potion. A player can earn up to 133 Shards before fighting the Bear, or 92 from the required route alone. Reporting Western Watch early reserves the payment for Chapter I completion. A compatible legacy save that beat the Bear before its payout was split still receives the combined 80 Shards at the finale.

## Store and Armory prices

| Item | Price before → after | Gameplay effect |
| --- | ---: | --- |
| Aru’s Curved Blade | Included → included | Shared blade upgrade track |
| Embersteel Sword | 20 → 20 Shards | Alternate blade on the same upgrade track |
| Thornward Shield | 15 → 15 Shards | Shield appearance and existing Guard behavior |
| Ranger Outfit | Included → included | Shared armor upgrade track |
| Reinforced Ranger Armor | 20 → 20 Shards | Alternate armor on the same upgrade track |
| Healing Potion | 8 → 8 Shards | Restores up to 50 HP. The Store sells individual potions while carrying fewer than five. |
| Crimson Warden | 2 → 2 Gems | Appearance only. Four Gems remain after full Chapter I completion and purchase. |

| Shared upgrade step | Cost per weapon or armor track before → after | Cumulative cost per track | Blade attack / maximum HP if equipped |
| --- | ---: | ---: | ---: |
| Level 0 | Included | 0 | 1 / 100 |
| Level 0 → 1 | 16 → 16 Shards | 16 | 2 / 125 |
| Level 1 → 2 | 36 → 36 Shards | 52 | 3 / 150 |
| Level 2 → 3 | 74 → 74 Shards | 126 | 4 / 175 |
| Level 3 → 4 | 120 → 120 Shards | 246 | 5 / 200 |

Both tracks cap at level 4. Buying a model does not increase the track level. Equipping an alternate model preserves its shared upgrades. Shield equipment does not change the existing 70% frontal Guard reduction or 100 maximum stamina. Crimson Warden uses the equipped combat stats and preserves owned models and upgrades.

## Spending simulations

These budgets are calculated against the verified 228-Shard total. The example plans assume the player keeps their gear equipped. The potion plan consumes stock between purchases as needed. All plans can buy Crimson Warden with Gems independently.

| Plan | Spending | Shards spent / left | Attack / maximum HP |
| --- | --- | ---: | ---: |
| Starter only | Starting equipment and free supplies | 0 / 228 | 1 / 100 |
| Balanced | Three equipment purchases, blade level 2, armor level 1 | 123 / 105 | 3 / 125 |
| Equipment first | All three alternate equipment pieces | 55 / 173 | 1 / 100 |
| Potion first | Five potions over time, blade level 1, armor level 1 | 72 / 156 | 2 / 125 |
| Upgrade first, maximum combined levels | Blade level 3 and armor level 2 | 178 / 50 | 4 / 150 |

The first 16-Shard upgrade fits within four wolf rewards. A wolf plus Dire Warg pays 24, enough for a level-one upgrade and one potion. The balanced plan fits before the Bear with optional exploration. The required route alone can cover blade and armor level 2 by the end, with 84 Shards left. A fresh Chapter I cannot fund level 4 on one track or level 3 on both. The largest pre-Bear weapon investment is level 3 for 126 Shards, leaving 7 before the fight.

Phase 7.2.2 applies one damage event per landed weapon action. An ordinary sword hit deals the blade’s damage, the combo finisher doubles it, a heavy strike uses 4× and Spirit Burst uses 3×. Against a 90-HP Bear, pure ordinary-hit arithmetic falls from 90 hits at level 0 to 30 at level 2 and 23 at level 3. Heavy-only arithmetic falls from 23 to 8 and 6. These are scripted calculations with every counted hit assumed to connect. The Bear’s spacing, attack openings, counters and Rage still affect a real fight. Starter-only combat length and the strongest weapon’s pre-Bear time to kill need human playtesting. There is no evidence here to justify retuning prices, damage or rewards.

## Findings and integrity

- The old Store label could read “14 / 5” after foraging. The Store now presents the carried count and purchase cap separately. Purchases, carry behavior, price and feedback are unchanged. Both menus retain their layouts.
- Store and Armory validate the latest balance, then save synchronously. A failed transaction restores the balance, inventory, ownership, levels and affected player stats. Existing UI tap guards remain in place. Owned items and maximum-level upgrades are guarded separately.
- Both balances cap at 999,999. Saved negative or over-cap values are rejected without replacing verified progress. New games start with three potions, the Store sells up to five, and the current save format accepts up to 16 carried potions.
- Encounter and quest flags prevent replay payouts. The campaign keeps primary and backup files and serializes purchases behind pending autosaves. Older saves preserve Shards, gear and quest state. Saves predating Veil Gems receive credit for recorded eligible milestones. Version 5 retains existing Gems. The current save schema stays at version 6.
- The autosave fixture now uses the normal spawn. Its old setup called the retired waystone feature before testing the writer.

## Validation and Android review

- The active Chapter I scene passed a scripted route from New Game through all rewards, shrine and Grove, cave traversal, Bear, cinematic playback and Skip, reload, death recovery, duplicate payouts, and legacy migration. Enemy defeats used scripted damage for the payout checks.
- The Store regression verified insufficient funds, owned-item rejection, rapid taps, the purchase cap, actual layouts at 1280×720 and 1600×738, Crimson Warden ownership and application, unchanged stats, v5 migration and reload. A blocked save path verified rollback for potion, shield, outfit and both upgrade tracks. Both balance caps and rejection of invalid saved balances passed.
- Armory checks passed exact-cost and insufficient upgrades for both tracks, tap debouncing, max level, persistence, and landscape layouts with simulated safe areas. Combat, save, autosave and tutorial regressions passed. The tutorial fixture was run at 30 FPS to preserve the hold durations expressed in frames.
- Godot exported the signed Android ARM64 debug build, version 0.13.4, build 41. The APK signature and manifest were verified locally. The screenshots are actual Godot renders from scripted interactions. This pass used automated desktop runs and a spending simulation. Manual balancing and physical Android acceptance are pending.
- On a device with an authorized debug connection, install with adb install -r using the same debug signing key. If the installed app has a different signature or package, keep it and its saves. Test touch purchases, equip and upgrade feedback, background and resume, then reload and verify funds and ownership. Play one starter or potion-first run and one early-upgrade run. Compare Bear fight duration, retry frequency and remaining supplies, and check sustained performance in Moderate and High modes.

## Future chapter proposal

Carry both currencies forward. Keep existing gear and shared upgrades useful, add new equipment with distinct roles after those roles have gameplay approval, and compare every new price to income at that point in the chapter. Use one-time exploration, boss and story payout flags. Reserve Veil Gems for optional appearances with clear finite prices and let unspent Gems carry forward. Evaluate the mandatory path, completionist route and returning players with saved reserves before raising reward ranges. Keep paid progression, conversions and grinding out of the critical path.
