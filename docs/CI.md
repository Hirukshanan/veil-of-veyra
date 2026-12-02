# Chapter I CI and Android debug builds

Phase 7.2.4-P0 automates checks using the existing Godot standard 4.7.2 project and Android Debug preset. The baseline is 0.13.4, build 41. It leaves the project, export preset, runtime assets and save schema unchanged.

## Local validation

Use Windows PowerShell 7, the Godot **standard** console executable and Git LFS. Run the following from the project root after hydrating LFS and locally installing the licensed wolf source according to its [asset instructions](../assets/characters/literock/README.md).

```powershell
git lfs pull
pwsh -NoProfile -File tools/run_ci_checks.ps1 -Godot 'C:/path/to/Godot_v4.7.2-stable_win64_console.exe'
```

Use a clean disposable checkout for a cold import. In that checkout, a fallback run requires the standalone GLB to be absent and its tracked orphaned import remap to be removed locally. Godot can mistake that remap for an available scene. Keep the versioned remap in the real project.

```powershell
# Run only in the disposable fallback checkout.
if (Test-Path 'assets/characters/literock/Dire_Wolf_Lite.glb') { throw 'Use a checkout without the licensed model.' }
Remove-Item -LiteralPath 'assets/characters/literock/Dire_Wolf_Lite.glb.import'
pwsh -NoProfile -File tools/run_ci_checks.ps1 -Godot 'C:/path/to/Godot_v4.7.2-stable_win64_console.exe' -ArtMode Fallback
```

Each process receives a fresh APPDATA, VEYRA_TEST and a watchdog. Startup asserts Godot's effective user-data path is inside that profile, the campaign save is absent and the requested asset mode is active. The checks require the designated final PASS and a successful exit. Script, shader and fatal diagnostics fail the gate even if Godot exits zero. The runner prints warnings, records whether the required PASS marker was present on failure, and runs the remaining cases before reporting the failed check names. Verbose test logs stay in the printed temporary directory. Hosted full runs upload the validation transcript and per-check Godot logs for seven days even when a check fails. The artifact includes logs only. The runner checks LFS object integrity and hashes the hydrated checkout against the committed LFS object IDs.

The suite covers normal Chapter I startup, settings and FPS-mode migration, touch tutorial (30 FPS fixture), combat fairness, Bear combat, bridge recovery, guardian-to-finale progression, economy, Store, Armory, save and autosave. Other fixtures run at 60 fixed FPS.

To reproduce the disposable APK build locally, use a licensed checkout, configure VEYRA_GODOT, JAVA_HOME, ANDROID_HOME and VEYRA_ANDROID_TEMPLATES, then run:

```powershell
pwsh -NoProfile -File tools/build_ci_android.ps1 -OutputDirectory 'C:/temp/veyra-ci-apk'
```

Choose a new output directory. This command runs the intended-art gate before export. For builds that update your installed app, use the established local signing workflow instead.

## GitHub Actions

**Chapter I CI** runs for pushes and pull requests targeting main and on manual dispatch. Its single named check stays present on docs-only changes. When the base is available, the docs-only route skips the engine and LFS downloads. An unavailable base runs the full gate. The job uses Windows 2025 because the existing touch and save tests have verified Windows APPDATA isolation. Hosted runs use procedural wolf fallback. They verify gameplay regressions and startup with fallback art. They cannot approve the intended wolf model. The workflow uses read-only repository access and does not retain checkout credentials, add secrets or cache project files.

**Android debug APK** is manually triggered from **Actions → Android debug APK → Run workflow**, on the default branch of a private repository. The preflight requires the owner-enabled repository variable VEYRA_ANDROID_RUNNER_READY=true and a dedicated approved Windows x64 runner with the veyra-licensed label. Provision it only after owner approval. Configure the android-ci environment for default-branch builds and owner review where available. On repositories with runner-group workflow restrictions, restrict the runner to this workflow on the trusted branch.

- Restrict the runner to trusted repository workflows and use a disposable workspace without personal data or owner keys. Give the runner local access to the original licensed wolf GLB through VEYRA_WOLF_SOURCE. Keep the original file and license outside the checkout, LFS and artifact storage. The prepared build copies the GLB locally and removes that copy when done. Dispose of the runner workspace, including generated imports, before reuse.
- Provide Actions Runner 2.327.1 or newer, PowerShell 7, Git LFS, JDK 17 via JAVA_HOME, a dedicated ANDROID_HOME and an approved sdkmanager executable via VEYRA_SDKMANAGER. Install the SDK command-line tools and accept the SDK licenses in advance. The workflow installs platform-tools, platform 36 and build-tools 36.0.0, and checksum-verifies Godot and its matching export template archive. It runs the same full gate with intended art against the exact dispatch commit before exporting.
- A successful run adds the APK and verification summary under **Artifacts** for **7 days**. It checks archive readability, signature against the disposable key, package ID, app label, ARM64 architecture and both Android version values. The summary records size, SHA-256 and source revision. On a public repository or while the licensed runner is unavailable, preflight blocks the artifact path.
- The fresh key is disposable and differs from the owner's signing key. Use a spare device or test profile for that artifact. Preserve installed apps and saves. The existing [local Android export](../ANDROID_SETUP.md) remains the path for owner-compatible builds using the same signing identity as the installed app.

Sources for pinned tooling and runner setup. [Godot 4.7.2 release assets and checksums](https://github.com/godotengine/godot-builds/releases/expanded_assets/4.7.2-stable) · [Android prerequisites](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) · [GitHub private runner guidance](https://docs.github.com/en/actions/how-tos/manage-runners/self-hosted-runners/add-runners) · [Pinned checkout](https://github.com/actions/checkout/commit/de0fac2e4500dabe0009e67214ff5f5447ce83dd) · [Pinned artifact upload](https://github.com/actions/upload-artifact/commit/b7c566a772e6b6bfb58ed0dc250532a479d7789f)

## Local P0 evidence

- The downloaded standard Windows engine archive passed the official checksum and version checks. Clean intended-art import and 12 of 12 regressions passed in 952.6 seconds. The local replay used the installed Android 36 SDK and OpenJDK 21. The licensed GitHub runner setup specifies JDK 17 and still needs a hosted run.
- The exact local build helper produced a signed 185,754,975-byte Android ARM64 APK in 47.1 seconds after the validation gate. Archive, disposable signature and package metadata passed for Veil of Veyra 0.13.4 build 41. The original standalone wolf GLB was absent from the APK. The local artifact stayed outside the repository. Hosted artifact retention is seven days after a successful dispatch.

## Teardown follow-up

- After hosted run 46660177061, a local settings fast-exit control reproduced six leaked WAV objects and playback instances and retained the sword WAV after both PASS markers. The same control passed cleanly with the teardown fix. The entire fallback suite passed 12 of 12 checks in 297 seconds, including import, with no resource-in-use or ObjectDB shutdown diagnostics. The revised hosted workflow and artifact upload await a new run.

## Known diagnostics and usage

- The legacy Boar repeated-cycle fixture fails its five-charge expectation on unchanged baseline 398bb5d at 30 FPS. The trace shows the current Boar selecting its elite tusk sweep and recovering normally. The charge-only fixture stays outside the required gate. Chapter I reward, completion and enemy regression coverage remains in the gate.
- Godot's audio mixer can retain stopped WAV playbacks after their scene is freed. A fixed-FPS timer advances on the simulation clock and can expire before the mixer releases them. The affected fixtures now free the scene and let the mixer drain on the wall clock. Resource-in-use errors fail every check, including Bear combat.
- The verified checkout has 341 LFS paths totaling 920,762,200 bytes. A cold runner may transfer up to that amount of LFS payload, with identical objects transferred once. Ten full runs could transfer roughly 9.2 GB of LFS payload. The Windows Godot archive adds roughly 82 MB. The template download for each APK build adds roughly 1.19 GB of public downloads, plus SDK components not already installed. The local P0 debug APK is about 186 MB. Docs-only jobs skip LFS and Godot, and APKs build only on dispatch. Hosted minutes, artifact storage and LFS bandwidth depend on the owner's plan and budget. No billing configuration was changed. [Git LFS billing](https://docs.github.com/en/billing/concepts/product-billing/git-lfs)
- Workflow structure passed actionlint 1.7.12 and the embedded PowerShell parsed locally. Local checks confirmed docs-only light mode, the default-branch and private-runner gates, failure on an assertion after a PASS line, and failure on a missing final PASS with Godot exiting zero. Both negative fixtures were temporary. The fallback suite passed all 12 checks in 743.4 seconds on the local Windows machine, including a warm import and concurrent local validation. Hosted jobs, hosted artifact download, licensing approval for any additional asset redistribution and phone installation still require separate verification. Existing committed associated wolf textures and attribution were left in place. The creator permits use in games and restricts re-uploading the asset itself. Review the separately committed extracted textures with the owner before additional source redistribution. [Creator licence](https://literock-studios.itch.io/direwolf-lite)
- For rollback before commit, remove the new P0 files in .github, tools, tests and this document, and revert the CI link in VALIDATION.md. Baseline 398bb5d remains available. If approved and committed later, revert the P0 commit to remove automation. No branch protection, runner registration or repository permission changed here.
