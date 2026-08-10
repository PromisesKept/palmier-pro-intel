# Intel macOS 15 Stage 2 Result

Status: complete on August 10, 2026.

## Outcome

Palmier Pro now compiles, links, tests, and launches as a native `x86_64` application with a macOS 15.0 deployment target. Both debug and release builds preserve the product contract: bundled speech and MLX features remain excluded, while core editing, Agent/MCP editing, cloud features, media processing, rendering, and export remain compiled into the Intel application.

The package baseline is macOS 15. macOS 26 APIs are either isolated behind availability checks or replaced by shared compatibility operations. No project schema or serialized feature state changed.

## Compatibility decisions

| Area | Intel macOS 15 behavior |
| --- | --- |
| Liquid Glass | `AppVisualEffects` keeps the macOS 26 appearance and maps macOS 15 to materials, bordered buttons, and no-op scroll-edge/transition identity behavior. |
| Window safe area | The titlebar uses `safeAreaLayoutGuide`; macOS 26 retains corner-adaptation layout. |
| AV video composition | Mutable AVFoundation instructions and compositions replace macOS 26 configuration value types. Preview, trim, and preprocessing retain their existing transforms, timing, compositor, render size, and frame duration. |
| AV asset export | All export-session callers use one compatibility operation. Intel uses the callback export API with terminal error and cancellation propagation because `export(to:as:)` reproducibly crashed inside AVFoundation on macOS 15.7.7 when exporting mutable compositions. |
| SpeechAnalyzer | macOS 26 Speech APIs live in an availability-isolated backend. Intel rejects local transcription through `PlatformCapabilities` before audio extraction or model work starts. |
| Empty transcript reads | `get_transcript` returns an honest empty receipt before provider selection when a timeline has no transcribable audio; it does not claim a provider that was never used. |

The Intel export compatibility implementation intentionally calls AVFoundation APIs deprecated in macOS 15. They are retained only in the `x86_64` branch because the replacement API crashes on the target OS; macOS 26 builds continue to use the replacement async API.

## Verification evidence

Verification ran on an Intel Mac with macOS 15.7.7, Xcode 26.3, and Swift 6.2.4.

| Check | Result |
| --- | --- |
| `./scripts/build-intel.sh debug -j 4` | Passed |
| `./scripts/build-intel.sh release -j 4` | Passed with `ProductionTelemetry` |
| Intel dependency preflight | Passed |
| Focused capability, transcription, composition, preprocessing, export, and cancellation tests | Passed |
| Export compatibility tests with Thread Sanitizer | 2 tests passed with no data-race diagnostics |
| Full `swift test --triple x86_64-apple-macosx15.0 -j 4` | 1,280 tests in 202 suites passed |
| Debug application launch | Reached normal application startup and MCP service initialization on macOS 15.7.7 |
| Debug application Mach-O | `x86_64`, `minos 15.0` |
| Release application Mach-O | `x86_64`, `minos 15.0` |
| Test bundle Mach-O | `x86_64`, `minos 15.0` |
| Production frameworks | Sentry and Sparkle contain `x86_64` slices |
| SwiftPM resources | Fonts, localization, images, model metadata, MCP bundle, and all Metal libraries are present |

The full suite still emits pre-existing compiler warnings in HDR export, MCP coordination, test macros, and ComfyUI code. The Intel AVFoundation compatibility branch additionally emits expected deprecation warnings described above. No warning is treated as successful runtime verification.

## Manual runtime handoff

The automated launch smoke cannot validate visual layout or native interaction. Before Stage 3 runtime integration is accepted, launch the Intel debug application and verify:

1. Create and reopen a project, import video with audio, scrub and play it, then close and reopen the project.
2. Open the Agent, generation, export, settings, help, mention, and project-card surfaces; verify the macOS 15 material fallbacks render without blank or clipped controls.
3. Trim a clip, undo and redo it, export H.264, cancel a second export, and confirm the original project and any existing destination remain intact.
4. Confirm local transcription is explicitly unavailable, an empty timeline returns an empty transcript without naming a provider, and cloud transcription remains selectable only when account state permits it.

Expected result: core editing, playback, undo, persistence, Agent/MCP editing, and export remain usable; unavailable local ML features stay disabled without deleting their project state. UI interaction remains pending until a user confirms this checklist on the target Mac.

## Deliberately deferred

- `BundledSpeech` was not built because the Intel product contract prohibits that trait.
- Signed `.app` assembly, notarization, the separate Intel DMG, and its Sparkle feed belong to the packaging stage.
- Interactive Clerk authentication, paid production generation/transcription, and uploads require a user-approved account and media fixture.
- UI interaction and visual comparison remain pending under the manual runtime handoff above; the launch smoke test does not claim those interactions passed.

Stage 3 can start from a runnable native Intel application rather than a compile-only artifact.
