# Intel macOS 15 Stage 3 Result

Status: implementation and automated runtime acceptance complete on August 10, 2026. Manual UI remains a user-owned distribution gate; authenticated Palmier Cloud acceptance applies only to builds that configure that service.

## Outcome

Palmier Pro now has a repeatable native Intel application build path, runtime validation for architecture-sensitive media features, and automated acceptance coverage for the core editor, project packages, Agent/MCP, export, Metal, Beat This, and visual search on macOS 15.7.7.

The tested release bundle is `.build/PalmierPro-Intel.app`. It contains only an `x86_64` executable with `minos 15.0`, the x86_64 Sparkle slice, every editor Metal library, the Beat This Core ML model, fonts, localization, images, and MCP resources. It does not contain BundledSpeech or MLX resources. The development artifact is ad-hoc signed; Developer ID signing, notarization, DMG production, and publishing remain the packaging stage.

No project schema changed. Projects remain portable between Intel and Apple-silicon builds, including state for features that are unavailable on Intel.

## Runtime capability result

| Area | Intel macOS 15 result |
| --- | --- |
| Core editing, undo, persistence, project packages | Passed focused and full-suite acceptance. Save, Save As, final close save, queued package mutation, and legacy project-state preservation remain covered. |
| H.264 video export | A generated timeline exported to a playable MP4 containing a video track. Cancellation and preservation of an existing destination passed. |
| AVFoundation compatibility | The macOS 15 mutable-composition export branch produced playable output and propagated cancellation without the macOS 15 async-export crash. |
| Metal rendering | All 12 bundled editor libraries and all 13 editor kernels loaded. A forced Metal `CIContext` rendered an effect on the Intel GPU. |
| Beat detection | The bundled Core ML model detected a 120 BPM fixture and stitched a 35-second multi-chunk analysis without a seam dropout. |
| Visual search | The pinned SigLIP 2 archives passed SHA-256 validation. The production downloader installed and compiled both encoders in an isolated Application Support directory, and the real index/search pipeline selected the correct scene from a generated video. |
| HDR export | HEVC Main10 is unavailable on the tested Intel Mac: `AVAssetWriter.canApply` returns `false`. The export UI omits the codec and shows an explicit unavailable state for the selected resolution. Service and low-level guards now return an error before `AVAssetWriterInput` can raise an Objective-C exception. H.264, H.265, and ProRes remain available. |
| MCP | The packaged release application created a stateful MCP session and returned tool discovery. Required editing, project, export, beat, and generation tools were present; unsupported bundled-speech tools were absent. |
| Cloud generation and transcription | The app remains platform-eligible and launches without backend configuration. Authenticated production jobs were not executed because this checkout has no backend `.env`, interactive Clerk session, approved media fixture, or user-approved credit spend. |

HDR remains a feature-owned runtime probe rather than a blanket Intel architecture rule. A different Intel Mac that accepts the requested Main10 settings can expose HDR; every actual export repeats the same writer-settings check before mutation.

## Reproducible commands

Build and validate a development application:

```bash
./scripts/bundle.sh debug --intel
./scripts/verify-intel-app.sh
./scripts/smoke-intel-app.sh
```

Build the release application with `ProductionTelemetry`, then run the same bundle and MCP acceptance:

```bash
./scripts/bundle.sh release --intel
./scripts/smoke-intel-app.sh
```

Prepare and test visual search without modifying the user's Application Support directory:

```bash
./scripts/test-intel-visual-search.sh
```

The preparation script stores verified archives and extracted packages under `.build/intel-runtime`. Tests use a temporary `CFFIXED_USER_HOME`; network access occurs only in the preparation script, never inside the unit-test process.

## Verification evidence

Verification ran on an Intel Mac with macOS 15.7.7, Xcode 26.3, and Swift 6.2.4.

| Check | Result |
| --- | --- |
| Debug Intel bundle assembly and validation | Passed |
| Release Intel bundle assembly with `ProductionTelemetry` | Passed |
| Release app launch and MCP tool discovery | Passed |
| Intel dependency preflight | Passed |
| Intel Metal and HDR runtime suites | 3 tests passed without a process abort |
| Core export, Beat This, persistence, package, undo, and Agent/MCP suites | 76 tests in 13 suites passed |
| Visual index/search runtime | 3 tests passed against the hosted Core ML artifacts |
| Production visual-model installation runtime | 1 test passed in an isolated home directory |
| Full local suite with SigLIP runtime artifacts | 1,284 tests in 205 suites passed; latest clean relink run completed in 6.734 seconds after build |
| Live GLM diagnostics | Disabled by default and not part of local acceptance |

The full local suite intentionally skipped four opt-in GLM network diagnostics, the Phase-0 parity test whose golden fixture vectors are not part of the hosted runtime archives, and the production installation runtime that requires a separate isolated home. Tokenizer goldens and visual index/search inference ran in the full suite; the production model installation passed separately through `scripts/test-intel-visual-search.sh`.

The first full-suite attempt exposed a hard-coded live GLM credential in a diagnostic test. Two live requests completed and a third began before the run was stopped. The credential was removed, keychain fallback was removed from tests, production logging no longer records credential prefixes, and live diagnostics now require both `PALMIER_RUN_LIVE_GLM_TESTS=1` and `GLM_TEST_API_KEY`. The exposed credential must be revoked at its provider; source changes cannot rotate an external account secret.

## Manual UI acceptance

Automated launch and rendering tests cannot validate native interaction or visual layout. On the target Mac, open the release artifact and complete this checklist:

1. Create a project, import a video with audio, play, pause, scrub, and switch between the media panel, inspector, Agent, export, settings, and help surfaces.
2. Trim and move a clip, undo and redo, save, close, reopen, and confirm the timeline and media remain intact.
3. Export H.264, play the result, start and cancel a second export, and confirm an existing destination is preserved.
4. Open Export at multiple resolutions and confirm HEVC 10-bit HDR is absent from the codec picker and reported as unavailable on this Mac.
5. Confirm local transcription, denoise, VAD, and speaker identification remain unavailable without removing existing transcript or speaker data.
6. In Settings, install SigLIP 2 on demand and confirm visual search becomes ready and finds a known shot.

Expected result: no blank or clipped macOS 15 fallback surfaces, native keyboard and window behavior remains intact, core edits and project data survive reopen, and unsupported features remain explicit no-op boundaries.

## External acceptance before release

An editor-only release may leave Palmier Cloud unconfigured; account, Palmier-hosted generation, and cloud transcription then remain unavailable without affecting editing or direct provider integrations. If a release configures Palmier Cloud, validate an authenticated query, subscription, mutation, action, upload, generation job, and cloud-transcription job with a user-controlled Clerk session, credits, and approved test media.

The Intel distribution must then be signed with Developer ID, notarized, stapled into its own DMG, and published through an Intel-only Sparkle feed. `scripts/bundle.sh --intel --dist` refuses to proceed without `INTEL_SPARKLE_FEED_URL` so an Intel build cannot accidentally receive an Apple-silicon update.
