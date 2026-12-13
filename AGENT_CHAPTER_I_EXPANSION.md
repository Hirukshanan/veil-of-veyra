# Veil of Veyra — Chapter I Expansion: Agent Roadmap

**Status:** Phases 7.2.4-A and 7.2.4-B approved. Phase 7.2.4-C implemented for owner review.

**Baseline:** Phase B review uses Android v0.13.5 build 42. The corrected Phase C review uses v0.13.7 build 44.

**Purpose:** A durable handoff for Codex and future development agents. Read this alongside the root AGENTS.md; existing preservation and cleanup rules remain in force.

## 1. Product direction and non-negotiable constraints

Veil of Veyra is an original, single-player, Android-only dark fantasy detective action RPG. Combine the satisfaction of a fair-play detective mystery with real-time melee RPG combat, exploration, treasure hunting, and visible character progression. The developer's commercial objective is sustainable Google Play revenue, not cash payouts to players.

- Main story must remain playable offline after installation. Internet is for optional online content, downloads, purchases and ads in later approved phases.
- All player-facing instructions describe mobile touch controls exclusively. Retain keyboard/mouse bindings only for development and regression testing. No PC release.
- Preserve approved Aru, Crimson Warden, guardian models, island geography, HUD customization, combat behavior, music, Store, Armory, and cinematic presentation unless a specific change is approved.
- Retain manual camera and free-facing combat. Do not reintroduce target lock, full map or fast travel.
- Moderate and High performance modes stay; no numerical FPS settings exposed. Respect physical-device performance and battery limits.
- Chapter I ends with Cursed Bear as the final combat boss, the existing Lantern Awakening/Dragon reveal and bridge recovery. The Charcoal Black Dark Dragon retains its identity, ivory horns and crimson eye; no mandatory dragon combat until the eventual final chapter.
- No paid story gates, forced ads, paid randomized loot boxes, pay-to-win, cash-out rewards, mandatory accounts or multiplayer. No copying external stories, characters or game assets. Keep the mystery original.
- Use English in code, repository docs, game text and commit messages; Tanglish in owner communications.

## 2. Baseline and outstanding work

Read project.godot, export_presets.cfg, README.md, RELEASE_STATUS.md, VALIDATION.md, docs/chapter1_story_plan.md, docs/PHASE_7_2_3_ECONOMY.md, the normal Chapter I scene and the current runtime quest/save/player/HUD implementations. Historical documents may describe superseded gameplay. Resolve conflicts against actual playable code and owner decisions; do not restore retired features.

- 7.1: Moderate/High modes and menu rendering optimization implemented; sustained Android frame pacing, heating and battery verification pending.
- 7.2.1: contextual tutorial and Field Guide implemented; mobile-only text correction applied.
- 7.2.2: single-hit resolution, obstruction checks, input recovery and Dire Warg refinement implemented. Manual combat balance pending.
- 7.2.3: economy audit completed. Fresh Chapter I verified budget: 172 mandatory Tide Shards, 188 when counting all four ordinary wolves, and 228 with all optional rewards. Six Veil Gems are available. The earlier 188 route figure includes the optional wolf payouts. Crimson Warden costs 2 Gems. Existing equipment, potion prices and shared upgrades remain approved.
- The approved XP ledger remains the source of Aru’s level. Phase C adds Q01 and Q02 to its existing award list. Schema 8 stores investigation evidence and outcomes with the ledger. Combat and equipment keep their existing calculations.
- Current Android debug preset has internet permission disabled and Gradle disabled. This is not a production online configuration.
- Known review items: Store potion count wording and Buy state when carried count >= 5 (verify actual button behavior; distinguish store purchase cap from inventory capacity), legacy Boar charge-only fixture expectation and production resource lifecycle review. The settings, startup and Bear test audio teardown follow-up is recorded in Section 6A. Keep cleanup separate; investigate sooner if actual runtime defects block a phase.
- Existing local saves and local uncommitted changes may differ from GitHub. Inspect before editing. Recent desktop tests are not independent physical-device acceptance.

## 3. Narrative canon and proposed expansion

Keep the title **The Curse Awakens**. Aru investigates why the island fell silent, who interfered with its ward network and why its guardians became violent. The mystery must be solvable by evidence rather than arbitrary guessing. Every main quest should reveal information, unlock a meaningful action, or change the player's understanding of earlier events.

### Mystery writer's truth (proposed; freeze after owner review)

The Order of the Tidewardens maintained Root, Tide and Beacon seals linked to the Northern Lantern, containing dangerous energy under the eastern mountain. Soren (Lantern keeper) tried to reverse the mechanism to cure an island illness. Neris (chief warden) discovered the danger, organized evacuation and cut the warning bell rope before its final resonant note could fully activate the modified mechanism. Tavin (scout) left evidence of the spreading corruption. The guardians are victims of the reversed ward, not the original cause. Soren's intentions were protective, but his actions were harmful. A strange symbol in his modified records predates him, leaving open who or what influenced him. Do not prematurely confirm whether the Dragon caused the curse, was imprisoned by the ward, or awakened because it failed.

Define how the bell interacts with the ward, why the three fragments are carried by guardians, why restoration is safe enough to attempt, why the Bear must be confronted, and why the existing cinematic opens a passage. Give each causal connection observable evidence. Preserve ambiguity only for intentional future mysteries. Confirm names, lore, clue placement and any new character presentation before content production.

### Seven acts and proposed quest beats

The following are content candidates, not a mandate to implement all at once. Give each quest stable IDs and explicit prerequisites. Guardian cases may be solved in any order; recognize early exploration, kills and evidence rather than forcing repeats.

| Act | Quest beats / working titles | Investigation, RPG and payoff |
| --- | --- | --- |
| I — The Island That Fell Silent | The Silent Shore; The Severed Bell; Ash on the Stone | Existing opening and tutorial; examine rope, footprints and torn warning; distinguish deliberate interference from accident or beast attack; trace ash to broken seal. |
| II — The Missing Wardens | Echoes of the Lost; A Camp Without a Fight; The Warden's Locked Cache | Examine abandoned supplies and evacuation evidence; compare Soren, Neris and Tavin's records; find cache key using a real clue; uncover guardian routes. |
| III — Three Guardians, Three Mysteries | The Scout's Last Trail; The Beast That Guards the Dead; The Vanishing Footprints; Phantom Veil; The Ravaged Sanctuary; Wrath of the Wild | Investigate Tavin's belongings and injuries, Fox illusions versus physical traces, Boar charge/destruction patterns; confront existing Warg, Fox and Boar; retrieve fragments and related records. Investigation provides tactical knowledge, not mandatory damage buffs. |
| IV — The Lantern's Lie | The Forgotten Shrine; A Word Rewritten; The Broken Resonance; Light Against Darkness | Restore existing sockets, compare contain/draw inscriptions, reconstruct bell sabotage and reversed ward. Reveal Neris was trying to protect the island. Restore Lantern using evidence-backed configuration without contradicting approved geography or visuals. |
| V — Beneath the Roots | The Lantern's Shadow; Claws in the Grove; The Buried Map; Three Signs of the Ward; The Forgotten Passage | Expand existing three-clue Grove investigation; connect roots, excavation tools and warnings; solve an evidence-based rune mechanism; locate and traverse the existing eastern cave and temple. Optional hidden chamber only if mobile budget permits. |
| VI — The Ancient Guardian | The Last Warden's Warning; The Cursed Bear; The Guardian's Legacy | Find Neris's final record showing the Bear contains a threat rather than originating it. Preserve approved fight and Rage phase. Victory secures existing rewards and a meaningful evidence cache without duplicating payouts. |
| VII — The Crimson Eye | The Lantern Awakens; The Mark That Predates Us; Beyond the Veil | Preserve cinematic and bridge recovery. Discover the ancient symbol matching Soren's record, resolve Chapter I's local mystery and set up the unanswered larger mystery. Chapter II working title: The Whispers Beyond (owner review required). |

### Fair-play investigation mechanics

For each case write a case sheet: dramatic question, true answer, plausible alternative explanations, exact evidence text, physical placement, prerequisite graph, contradiction, correct evidence links, optional hints, action unlocked, fallback when an enemy/quest was completed early, persistence and reward ID. Provide a full playable-route continuity audit with no missing clues, circular prerequisites, arbitrary deductions or mandatory pixel hunting. Example: cut rope + human tracks + warning note support deliberate interruption; they do not prove Neris's identity or motive until later evidence. Let players connect specific evidence to theories. Incorrect deductions offer helpful feedback/retry, never currency penalties or permanent softlocks. Do not label guesses as established facts. Reinterpret prior clues in the final reveal. Use concise readable mobile text; no excessive mandatory exposition.

### Side content candidates

Lost Warden's Treasure (clue-based cache); Forgotten History (inscriptions); Missing Supplies (evacuation supplies); Western Watch and Moonleaf Grove (retain existing); Secrets Beneath the Falls (hidden cache); Seal of the Ancients (optional rune puzzle); The Collector (artifacts with lore); Corrupted Land (trace the spread); Guardian's Legacy (post-boss discovery). Avoid duplicating the main case or padding travel. Make side quests available and completable at sensible times, including post-finale where appropriate. No compulsory NPC or costly new village until separately approved.

### Provisional content budget

Aim for roughly 20–25 meaningful main quests, 10–15 side quests, 6–8 investigation cases, 35–50 evidence items, 20–30 total physical treasure chests and 5–8 puzzles only if the island supports that density. These are ceilings/targets to revise during planning, not acceptance counts. Aspirational main story 1.5–2.5 hours, completionist 3–5 hours; establish real playtime via manual playthroughs. Prioritize quality over counts; avoid fetch-quest inflation, forced backtracking, respawn grinding and long empty routes.

## 4. Persistent investigation, quests and treasure

Introduce a compact data-driven quest/evidence catalog with stable IDs and validated dependencies. Prefer narrowly scoped components over growing campaign.gd or adding another unnecessary inheritance chain. Keep runtime integration through the normal scene. Centralize unlock/reward state and reuse existing interaction, journal, tracking, minimap and save facilities. Do not build a parallel campaign.

- Journal: main, side, completed and investigation/case views; evidence details, discovered contradictions, relevant clue links, optional hints and tracking. Undiscovered secrets should not be automatically revealed.
- Track activation prerequisites separately from completion conditions. Bank accessible evidence, fixed keys, sockets and early defeats. All six guardian orders work. Q05 activates Q06, and the visible rack key opens H01 to produce E10. Q14 activates Q15, C06 enables P02, and its committed solution completes Q15. Q16 restores the Lantern through a separate use of the existing beacon after Q15 and all three seated fragments. Existing lit and completed saves retain access.
- The design reserves 20 fixed Common, Rare, Ancient and Guardian caches with supplies, reallocated Shards, selected permanent collection items and story records. Mandatory keys and evidence are guaranteed independently of optional claims or pouch capacity. No paid random rewards.
- Persist chest openings separately from optional loot claims. Claim a transferred reward through the chest or the existing reward notification and Journal with a shared stable ID. Preserve the trigger and full entitlement. A failed save rolls back state and reward together. Full pouch capacity defers the optional potion while leaving evidence readable.
- Environmental puzzle mechanisms should use prior evidence, support retry and clear touch feedback; no permanent lockouts or timed dexterity gates for essential clues.
- Shift 27 Shards across five existing reward events to alternate cache handoffs and let two Common caches share their plant pickup claims. Preserve 172 Shards and 6 Gems on the required route, 188 Shards with the four ordinary wolves, and 228 Shards and 6 Gems across all existing awards. Keep all prices, upgrades, gem rewards, paid legacy claims and the legacy combined Bear/finale entitlement. Any future net addition requires approval.

## 5. Aru XP and character levels (new owner requirement)

Aru must actually gain experience and level up. Character level is distinct from blade/armor upgrade levels, Tide Shards, Veil Gems and Spirit meter. Audit hero.level, all damage/stat formulas, save defaults, migration, HUD rendering, rewards and equipment interactions before adding the system.

### Approved progression curve and implemented foundation

Use cumulative nonnegative integer XP as the source of truth. Derive level from the versioned thresholds below. Fresh journeys start at level 1 and 0 XP. Expanded Chapter I targets are level 8 on the main route (1,955 XP) and level 10 for full completion (2,700 XP). Keep earned XP for future chapters.

| Character level | Cumulative XP |
| --- | ---: |
| 1 | 0 |
| 2 | 100 |
| 3 | 250 |
| 4 | 450 |
| 5 | 700 |
| 6 | 1000 |
| 7 | 1350 |
| 8 | 1750 |
| 9 | 2200 |
| 10 | 2700 |

Phase B uses only the existing-event allowlist in the progression design. Three guardian wins award 130 XP each, Northern Lantern 55, Grove clear 65, Bear 300 and Awakening completion 175. Four fixed ordinary wolves award 20 each, paid Western Watch 70 and paid Moonleaf 55. A fresh route can earn 985 XP at level 5, or 1,190 XP at level 6 with all current options. Reserve other quest IDs until their actual content is implemented.

- Reward investigation, puzzles and quest completion as meaningfully as combat. No XP for repeated failed deductions, opening menus, button spam or reloading defeated enemies. Ordinary fixed spawns and one-time quest/discovery rewards use stable source IDs.
- Show the actual level in existing HUD plus a restrained XP progress indicator/level-up notification; show current XP and next threshold in a suitable existing menu. No new clutter, keyboard hints or mandatory modal dialogs in combat. Respect custom HUD, safe area and left-handed settings.
- Phase B changes level and XP presentation alone. Preserve base combat stats, all current abilities and equipment rules. Evidence pinning, a guard follow-up, out-of-combat stamina recovery and a mastery choice are candidates for a separate approval and balance pass.
- Plan versioned migration from schemas 1–6. Use explicitly stored milestones and reward proof before normalization can synthesize fields. Preserve balance, ownership, historical access and completion. An ambiguous legacy index 2 never grants Warg XP on its own. The progression design includes deterministic partial and completed fixtures, including v1 completion-only saves.
- Persist awarded XP source IDs and XP with the related quest/kill/chest state in one transaction. Preserve backup recovery, async autosave serialization, failed-save behavior and old currencies/gear. Reject invalid types, negative/overflowing XP, duplicate awards and contradictory state. Test thresholds, multi-level gains, reload, death, old saves, completed saves, rollback and HUD synchronization.
- Before tuning, compare starter, balanced and upgrade-first routes against Warg, Fox, Boar and Bear using real combat and scripted metrics. Keep investigation-only XP meaningful. Approval of this roadmap does not approve exact stats or XP values.

## 6. Optional online services and commercial plan (future phases)

The offline game is the product; use the optional **Warden Archives** as a narrative reason for internet access. A player connects to retrieve new recovered records, weekly investigations and optional events. Main campaign, saves and previously downloaded cases continue offline. An unavailable server, denied consent, ad failure or failed purchase must never block story progression.

- Plan a small HTTPS backend for versioned data-only case catalogs, schedules, asset/version manifests and claim validation. Cache valid content, use timeouts, bounded retries and integrity checks; avoid executing downloaded scripts. Keep admin credentials/server secrets outside the APK and repository. Start with a minimal prototype; no accounts or analytics until purpose, privacy and owner approval are established.
- Future rewards: optional rewarded ads for clearly disclosed small consumables, outside combat and cinematics. Explicit user choice, no forced interstitials, no repeat-claim exploits; respect inventory capacity. Use official supported integration/test ads, consent and age-appropriate treatment. No real-cash/ad reward withdrawal.
- Fixed-price cosmetic outfits and a supporter pack via supported Google Play Billing; preserve appearance-only distinction and free main story. Verify purchase tokens server-side where appropriate, idempotent entitlements, restoration, cancellation/refund handling and offline grace. No paid loot rolls or paid XP.
- Future chapter downloads: investigate Godot-compatible Google Play Asset Delivery or supported distribution, download progress, storage checks, integrity, cancel/resume and offline use. Chapter completion unlock is separate from download readiness. Never show a fake download as working.
- Before implementing network permission or SDKs, research current official Google Play, privacy/Data Safety, AdMob, consent, target SDK and Android/Godot integration requirements, including actual supported versions and commercial eligibility. Document choices and obtain approval. No production ad IDs, API keys, signing passwords, accounts, telemetry or network traffic in the offline expansion phase.
- Revenue is not guaranteed. Estimate costs and revenue only from explicit assumptions and real retention, active player and conversion data when available. Optimize player experience and retention rather than ad pressure.

## 6A. CI/CD pipeline foundation — Phase 7.2.4-P0

Set up the quality gate before expanding the story or introducing XP, quests, loot or save migrations. The repository is an Android-only Godot project. Use GitHub Actions as the initial automation platform; Jenkins, Docker and Terraform are not prerequisites. Terraform may be evaluated when the optional online backend needs infrastructure. Do not add a paid cloud service or change runner billing without owner approval.

### Verified outcome and outstanding limits

- The owner confirmed **Chapter I CI passed on GitHub at commit cbb842d** on 2026-12-02. This is the hosted procedural-wolf fallback regression lane. A separate local clean-checkout verification of the teardown correction confirmed 341 LFS SHA-256 matches, Godot 4.7.2 import, and 12 of 12 regressions in 297 seconds with no ObjectDB or resource-in-use shutdown diagnostics. Hosted job metadata for the green run was unavailable through the accessible endpoint during the Phase A review. See the [CI runbook](docs/CI.md) for scope and reproduction.
- Hosted [run 46807616878](https://github.com/Hirukshanan/veil-of-veyra/actions/runs/46807616878) at `9f36ea9` passed the XP fixture. The economy fixture returned exit code 0 and emitted its PASS marker, but Godot reported four leaked ObjectDB instances and one resource still in use. The same revision passed the full economy fixture twice in a clean local procedural-wolf checkout. A focused probe using the Lantern Awakening soundtrack reproduced retained WAV playback and its source on all four trials with frame-only teardown, and had clean shutdown on all four trials with the shared teardown. Godot 4.7.2 releases stopped playback during mixer processing. See the [engine source](https://github.com/godotengine/godot/blob/4.7.2-stable/servers/audio/audio_server.cpp) and [upstream shutdown issue](https://github.com/godotengine/godot/issues/76745).
- The economy, bridge, tutorial, Store and mobile Armory fixtures now use the shared scene teardown. The first local fallback run identified the bridge warning as retained MP3 playback. The hosted log also showed shutdown warnings in tutorial, Store and mobile Armory. Production audio and CI failure rules are unchanged. On the Phase C feature branch, the full local runner verified all 341 LFS files, imported the project in Godot 4.7.2 and passed all 15 regressions in both procedural fallback (425.5 seconds) and intended art (442.1 seconds), using isolated profiles. Neither lane reported ObjectDB or resource-in-use shutdown diagnostics. The fallback lane emitted the expected missing licensed-model notices. A hosted PR run remains pending.
- Local P0 Android export produced a 185,754,975-byte ARM64 debug APK for v0.13.4 build 41 using the actual preset. Archive, manifest and disposable signing were verified. Hosted manual APK dispatch, hosted artifact delivery, owner-compatible signing in that workflow and physical Android acceptance are outstanding. The disposable CI certificate cannot update the owner's existing install. The approved local signing route remains available.
- Intended Dire Wolf Lite art uses the owner's licensed local asset. Hosted CI exercises the procedural fallback. The authorized private Windows build runner and local license-compliant asset provisioning are pending. The standalone GLB stays out of Git, LFS, logs and CI artifacts. Existing extracted textures remain a separate licensing review before additional source redistribution.
- The teardown correction drains stopped audio in affected test fixtures and removes the old Bear resource error exception. Production lifecycle and orphan checks, including historical buried-temple reports, remain within the separately scoped cleanup review. The legacy Boar charge-only fixture mismatch remains outside the curated gate. The green headless run does not establish phone frame pacing, temperature, battery endurance or licensed-art acceptance.

### Baseline to inspect

- Current repository configuration at roadmap update: project v0.13.4, Android build 41, Godot 4.7.2 standard edition, GL Compatibility, ARM64 debug preset, Git LFS. Verify actual local values and available trusted toolchain distributions before pinning versions. This was the pre-P0 toolchain baseline. The two GitHub Actions workflows are now in main.
- Normal entry point: scenes/chapter_one.tscn. Read VALIDATION.md, ANDROID_SETUP.md, export_presets.cfg, .gitattributes, .gitignore, the current test scripts and existing build helpers. Audit current test prerequisites, expected PASS markers, timing/fixed-FPS requirements and known fixture warnings.
- Dire Wolf Lite standalone GLB is intentionally excluded from Git for licensing reasons. Never commit, mirror publicly, or include this standalone asset in CI logs/caches/artifacts. Establish a license-compliant provisioning method (e.g. authorized private runner/local installation); obtain approval if external storage or credentials are needed. If CI cannot provision it, explicitly label a fallback-only smoke test and block full intended-art acceptance/export rather than claiming full coverage. Check LFS objects, not merely pointer files.

### Required implementation

1. Create a GitHub Actions CI workflow (e.g. .github/workflows/ci.yml) on relevant pushes and pull requests, plus manual dispatch. Keep docs-only changes lightweight; ensure relevant changes to assets, configuration, tests, tools, LFS metadata and workflow files trigger checks. Avoid a permanently pending required check caused by path filtering if branch protection is enabled later.
2. Pin a verified Godot standard version matching the project; pin compatible dependencies and third-party actions to trusted immutable revisions where practicable. Use the least-privilege workflow token (read-only contents by default), job timeouts and concurrency cancellation for superseded CI runs. Do not use privileged pull_request_target execution or expose secrets to untrusted PR code.
3. Checkout Git LFS assets correctly; verify dependencies and LFS integrity. Cache only safe, reproducible inputs if justified; no signing material, private assets without authorization, personal saves or stale import data. Document runner platform choice and any legitimate limitations.
4. Run headless import, normal Chapter I startup smoke test and a curated regression suite. Include current settings/performance-mode migration, tutorial, combat fairness, guardian/Bear/bridge/finale progression, Store/Armory/economy and save/autosave checks. Extend coverage as XP, investigation, chests and puzzles are implemented. Use separate temporary Godot user-data directories for each test and the appropriate VEYRA_TEST flag. Confirm actual platform-specific save path isolation.
5. Reuse a documented local validation command/script (e.g. tools/run_ci_checks.ps1 or a portable equivalent) where practical. Set appropriate per-test frame rate, timeout and prerequisites. Require successful exit and the expected final PASS marker; fail on script/shader errors or unexpected fatal diagnostics. Do not blindly run historical fixtures or silently suppress known warnings. Report the known Boar charge-only mismatch and accelerated Bear/settings teardown warnings separately, with baseline evidence and an explicit rationale for any non-blocking treatment.
6. Add a separate manually triggered Android debug build workflow (e.g. .github/workflows/android-build.yml). Require a successful equivalent validation gate for the exact source revision being built; do not rely on a previous unrelated green run. Install matching export templates, Java and Android SDK/build tools; verify prerequisites, export the real Android ARM64 debug preset, check APK integrity, signature, package ID, version name and build code, then publish a short-retention downloadable artifact and concise test summary.
7. Keep debug signing safe. A fresh ephemeral CI debug keystore may produce an installable APK that cannot update the owner's existing app. Clearly distinguish it from an owner-compatible APK. Do not request or print passwords, commit key files, upload keystores, overwrite personal saves, or advise uninstalling the existing app. Owner-compatible signing requires separately approved secret handling or an authorized local/self-hosted runner. If compatible signing cannot be configured safely, document the limitation and retain the owner's existing local signing workflow.
8. No automatic production release, public APK publication, AAB upload, Play Console deployment, online backend, ads, billing or internet permission changes in this phase. Future release workflow is gated by owner approval, production signing, current Play requirements and physical-device acceptance. Do not change gameplay or bump game version for CI-only changes.
9. Report CI runtime, artifact size/retention, likely LFS and runner usage, and any quota/cost constraints. Prefer manual APK builds instead of rebuilding a large APK on every push. Provide README or dedicated CI documentation for local runs, triggering builds, reading failures and downloading artifacts. Do not alter branch protection or repository permissions without explicit approval.

### Acceptance gate

- Local validation script runs successfully against the actual playable Chapter I or reports exact environment blockers.
- Workflow syntax and commands are checked; provide positive and negative test evidence (a deliberately failing temporary test must cause a failure, without leaving it committed).
- Demonstrate an actual GitHub Actions run and APK artifact when owner-authorized commits/pushes and required dependencies are available. If not, mark hosted CI/build verification pending rather than claiming it passed. Do not push code without owner authorization.
- Verify no game code, personal saves, runtime configuration, approved assets or economy changed except narrowly necessary test-infrastructure corrections documented for review.
- Deliver changed files, workflow instructions, actual test results, unresolved licensing/signing/runner limitations, rollback plan and suggested commit message. Stop for owner approval before Phase 7.2.4-A.

## 7. Ordered phase gates

Run exactly one authorized phase at a time; stop at its review gate. Do not automatically begin the next phase.

| Phase | Deliverable and acceptance gate | State |
| --- | --- | --- |
| 7.2.4-P0 | CI/CD foundation: GitHub Actions validation on relevant changes, isolated regression checks, manual Android APK build and artifact verification. | Hosted regression green and owner authorized Phase A. Hosted APK validation pending. |
| 7.2.4-A | Final story and investigation design, 24 main beats, ten side quests, treasure redistribution, XP and deterministic save migration. Documentation only. | Owner approved. |
| 7.2.4-B | Implement the approved XP curve, existing-event allowlist, isolated migration tests and mobile HUD feedback. Preserve stats, gameplay, economy and reserved future IDs. | Owner approved. Hosted CI and physical Android acceptance pending. |
| 7.2.4-C | Persistent quest, evidence and deduction foundation. Q01 Silent Shore and Q02 Severed Bell in the real opening, with E01–E04 and C01 in the existing Journal. Corrective review adds fitted bell collision, staged case notes and replayable action-based guidance. | Corrective pass for owner review. |
| 7.2.4-D | Treasure chest system with one chest asset and one integrated cache; safe rewards, visual approval, save/reload and performance checks. | H01 and E10 merged in PR #2. [Phase D review](docs/PHASE_7_2_4_D_TREASURE.md). |
| 7.2.4-E | Evidence-based environmental puzzle and secret discovery vertical slice; mobile interaction and fallback; preserve routes and collisions. | Western Rise dispatch and optional supply-route sketch merged in PR #3. |
| 7.2.4-F1 | Acts I–II integrated, tutorial preserved, mystery and first cache playable. | Q03–Q06 connect the breach, camp evacuation and H01 index. Their four claims add 230 XP (1,335 main route, 1,540 including optional rewards). Owner gameplay review and physical Android acceptance pending. |
| 7.2.4-F2 | Act III guardian investigations and independent ordering, existing fights retained. | Planned |
| 7.2.4-F3 | Acts IV–V shrine deduction, Lantern and Grove/temple investigations. | Planned |
| 7.2.4-F4 | Acts VI–VII Bear, original finale and final evidence; optional side content integration. | Planned |
| 7.2.4-G | Full route continuity, XP and reward budget reconciliation, manual playtime, old/completed saves, performance and Android acceptance. | Planned |
| 7.2.5 | Chapter II story unlock/readiness state; no fake download. | Planned |
| 7.3 | Separately approved production cleanup, dependency audit, resource warnings, reproducible regression automation and export. | Planned |
| 7.4 | Online architecture feasibility/design; owner approves backend and privacy boundary before enabling networking. | Planned |
| 7.5 | Optional Warden Archives data-only vertical slice and offline failure tests. | Planned |
| 7.6 | Separate test-mode rewarded ads and fixed-price cosmetic billing integrations; policy/compliance and entitlement checks before production. | Planned |
| 7.7 | Release candidate: licensing, signed AAB, physical device matrix, store listing, privacy, rating, closed testing and release approval. | Planned |

Do not conflate design approval, implementation, automated tests, physical acceptance and release approval. Update this roadmap's phase state after owner review, not merely when code compiles. Keep an open-items record for deferred Android verification.

## 8. Agent workflow and review contract

1. Inspect the local working tree, actual entry scene, current code and related historical reports. Preserve unrelated changes and personal saves. Use a dedicated feature or fix branch for each development phase.
2. Default to GPT-6.2 High single-agent development. Use a second Medium agent only for independent work that clearly benefits; reserve Extra High for difficult architecture/debugging. Owner chooses actual available model configuration.
3. Before edits, state scope, dependencies, expected files, risks, acceptance criteria and rollback. Major art, story, combat/economy or architecture changes require review. Do not implement phases merely because they appear above.
4. Implement small vertical slices in the playable game, not disconnected demos. Keep mobile performance, save compatibility and approved visual identity as constraints.
5. Run targeted existing and new regression tests with isolated save profiles; check errors and final PASS, not exit status alone. Compare before/after performance under equivalent conditions. Verify real touch layouts and safe areas. For content, include full dependency and reward coverage and early/late/legacy completion routes. Capture genuine Godot screenshots or short recordings only as needed.
6. Where runtime changes require a review APK, increment version/build from actual local values, preserve debug package ID and signing compatibility, verify manifest/signature, and record artifact location. Documentation-only work does not require an APK or version bump.
7. Report what changed, evidence, tests, remaining warnings, unverified claims, file list, physical test instructions, proposed commit message and next gate. Keep temporary media/logs out of production exports and do not remove retained source/license evidence.
8. Run local regressions before committing and obtain owner approval before committing or pushing. Keep signing credentials safe.
9. Commit and push implementation to the development branch only, then open a pull request targeting `main`. Require successful GitHub Actions CI and owner review before merging. Never force-push, rewrite history or bypass required checks. The owner controls merge authorization.

## 9. Immediate handoff

The approved Phase 7.2.4-A design remains the reference for later content.

- [Chapter I story, quests and investigation cases](docs/PHASE_7_2_4_A_STORY.md)
- [XP, rewards, side content, puzzles, performance and save design](docs/PHASE_7_2_4_A_PROGRESSION.md)

Phase A and the [Phase B XP foundation](docs/PHASE_7_2_4_B_XP.md) are approved. Phase B's hosted XP check passed in run 46807616878. The overall hosted run failed on the economy fixture. Physical Android acceptance remains outstanding. The [Phase C review](docs/PHASE_7_2_4_C_INVESTIGATION.md) covers the real opening and raises attainable totals to 1,105 XP on the main route and 1,310 XP with existing optional rewards. Corrective review v0.13.7 build 44 passed the full local Godot 4.7.2 gate with intended wolf art and all 15 regressions. The signed ARM64 APK matches the v43 review package and certificate. The full local procedural fallback lane also passed after the fixture fixes in Section 6A. Hosted fallback CI for the corrective candidate and physical Galaxy A37 acceptance are pending. The Phase D cache and the Phase E Western Rise puzzle have merged. Phase F1 connects the shore and camp investigations to the existing cache. The optional H07 sketch remains independent of the H01 key. Further guardian investigations require separate approval. Section 6A retains the hosted CI baseline and outstanding Android dispatch, licensing, hosted signing and production cleanup items.
