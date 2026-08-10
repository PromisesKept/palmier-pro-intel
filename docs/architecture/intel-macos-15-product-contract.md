# Intel macOS 15 Product Contract

Status: accepted for the Intel migration.

## Target

- Architecture: native `x86_64`; Rosetta is not part of the runtime contract.
- Operating system: macOS 15 Sequoia or later.
- Distribution: a separately signed and notarized Intel DMG with its own Sparkle feed.
- Build traits: `BundledSpeech` is prohibited; release builds may use `ProductionTelemetry`.
- Projects: the `.palmier` schema and media package remain identical across Intel and Apple silicon.

Unsupported features remain preserved in project data. Opening or saving a project on Intel must not remove ML settings, effects, transcripts, speaker metadata, or generated-media metadata that another build can use.

## Capability ownership

`PlatformCapabilities` is the single source of truth for architecture, operating-system, and build-trait eligibility. UI and Agent surfaces consume the same answers.

Service state remains outside this registry:

- account and credits belong to `AccountService`;
- backend configuration belongs to the backend adapters;
- model installation and hardware support are runtime probes owned by their features;
- platform eligibility never implies that a remote service is currently reachable.

Platform checks must not be duplicated with feature-specific architecture or OS branches.

## Intel macOS 15 feature baseline

| Feature | Contract |
| --- | --- |
| Editing, timeline, preview, undo, persistence | Supported |
| In-app Agent and MCP editing tools | Supported |
| Cloud generation and transcription | Platform-supported; service readiness is checked separately |
| Beat detection | Supported |
| Visual search, Metal rendering, HDR export | Eligible with runtime validation |
| Apple SpeechAnalyzer transcription | Unavailable until a macOS 15 backend replaces it |
| MLX Whisper | Unavailable |
| Bundled VAD, denoise, and speaker identification | Unavailable |

An unavailable Agent tool is omitted from discovery and refused if a stale client invokes it. A UI action that would enable an unavailable feature is disabled or replaced by an explicit unavailable state. Existing project state may still be disabled or inspected.

## Build entry point

`scripts/build-intel.sh` is the canonical Intel compile command. It always targets `x86_64-apple-macosx15.0` and never enables `BundledSpeech`.

The command first runs `scripts/check-intel-dependencies.sh`. The preflight validates the vendored Convex checksum, macOS x86_64 slice, and deployment target.

`Vendor/convex-swift` pins the Swift 0.8.1 API and a Rust binary rebuilt from the matching `convex-mobile` revision. `Vendor/clerk-convex-swift` pins the Clerk bridge to the same local Convex module. `scripts/build-convex-intel.sh` is the reproducible artifact build entry point.

The Intel debug and release application builds now compile with a macOS 15 deployment target. The compatibility decisions are recorded in the [Stage 2 result](intel-macos-15-stage-2.md), and the native application/runtime evidence is recorded in the [Stage 3 result](intel-macos-15-stage-3.md).

## Completed capability gate

Stage 0 admitted the Convex feasibility work after:

- the capability matrix has automated Intel and Apple-silicon coverage;
- unavailable Agent tools are filtered and guarded at execution;
- transcription provider selection cannot fall through to an unsupported local backend;
- background ML work does not start when its platform capability is unavailable;
- the Intel build command and its expected current blockers are documented.

## Completed Convex feasibility gate

Stage 1 completed after:

- the pinned Convex Swift API and matching Rust core build reproducibly for `x86_64-apple-darwin` with a macOS 15 deployment target;
- the vendored Clerk bridge and Palmier target compile against that single Convex module;
- the upstream x86_64 unit and live integration suites pass, including subscription, mutation, action, authentication bridging, cancellation, and WebSocket state;
- the x86_64 production probe loads Palmier's public model catalog through the vendored client.

Authenticated Palmier production operations require a runnable application, an interactive Clerk session, credits, and user-approved media. They are an application-integration gate only for a release that configures Palmier Cloud, not a dependency-feasibility gate or a requirement for an editor-only release. Before distributing a Cloud-enabled Intel build, an authenticated x86_64 query, subscription, mutation, action, upload, generation job, and cloud-transcription job must all succeed against that configured backend.

## Completed automated runtime gate

Stage 3 completed automated runtime acceptance after:

- debug and release `.app` bundles assembled as native `x86_64` applications with `minos 15.0`;
- bundled resources, Sparkle architecture, code signature, launch stability, and MCP discovery passed package-level validation;
- core editing infrastructure, persistence, export, Beat This, Metal kernels, and visual-search installation and inference passed on the target Intel Mac;
- unsupported bundled-speech tools remained absent, while HDR gained a feature-owned runtime probe and crash-safe refusal path;
- the full local suite passed with live paid-service diagnostics opt-in only.

Manual UI behavior remains an explicit pre-release acceptance gate. Authenticated production operations are additionally required only when Palmier Cloud is configured, as described in the [Stage 3 result](intel-macos-15-stage-3.md).

## Packaging implementation gate

Stage 4 owns the repository packaging and release implementation. Its acceptance criteria are:

- a release `x86_64` application was installed from an ad-hoc Intel DMG and passed bundle, launch, and MCP discovery acceptance;
- Intel artifacts, tags, and Sparkle metadata were separated from the Apple-silicon release channel;
- the Intel bundle stopped inheriting the original application's Sparkle public key and requires a matching fork-owned public/private key pair for distribution;
- sign, distribution, and publication preflights require only the inputs used by their respective operations;
- editor-only builds accept an entirely absent Palmier Cloud configuration, while partial Cloud configuration is rejected;
- publication verifies the exact public repository/feed mapping and can resume safely after a partial tag, release, or branch-push failure;
- the production validator requires Developer ID, hardened runtime, two stapled notarization tickets, Gatekeeper acceptance, exact architecture, macOS 15.0, and the configured Intel feed identity.

The repository cannot manufacture or assume control of a Developer ID certificate, Apple notary profile, or Sparkle private key. Consequently, the final signed/notarized artifact and public feed publication remain external release-operator operations. Palmier Cloud is a separate optional product capability, not a signing credential or packaging prerequisite. The exact readiness state and commands are recorded in the [Stage 4 result](intel-macos-15-stage-4.md).
