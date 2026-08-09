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

The command first runs `scripts/check-intel-dependencies.sh`. The preflight must reject any resolved Convex XCFramework that lacks a macOS x86_64 slice.

The command is expected to remain blocked until the next migration stages provide an x86_64 Convex binary and remove macOS 26 API usage. Those are migration blockers, not exceptions to this contract.

## Next-stage gate

The Convex feasibility stage may begin when:

- the capability matrix has automated Intel and Apple-silicon coverage;
- unavailable Agent tools are filtered and guarded at execution;
- transcription provider selection cannot fall through to an unsupported local backend;
- background ML work does not start when its platform capability is unavailable;
- the Intel build command and its expected current blockers are documented.

The Convex stage completes only after an authenticated x86_64 query, subscription, mutation, action, upload, model-catalog load, generation job, and cloud-transcription job succeed against the pinned backend revision.
