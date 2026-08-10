# Contributing

## How to contribute

The best way to contribute is to open a Github issue. Bug reports, feature requests, ideas are welcome.

With AI coding, human reviews are the bottleneck. We don't have the bandwidth to review large unsolicited PRs.

## Getting Started

### Prerequisites
- macOS 26+ for the current Apple-silicon application
- macOS 15.7+ for Intel migration work
- Xcode with the Swift 6.2 toolchain
- Python 3.10+ for Intel release metadata
- GitHub CLI for publishing releases

### Develop
```bash
git clone https://github.com/palmier-io/palmier-pro
cd palmier-pro

swift build
swift run
```

### Intel migration

The Intel port targets macOS 15 without bundled speech models. Its current compile entry point is:

```bash
./scripts/build-intel.sh debug
```

The macOS 15 API and automated runtime stages are complete. The command builds a native `x86_64` executable and rejects any result whose deployment target is newer than macOS 15.0.

Run the Intel test suite with the same deployment target:

```bash
swift test --triple x86_64-apple-macosx15.0
```

Assemble and smoke-test a native Intel application bundle:

```bash
./scripts/bundle.sh debug --intel
./scripts/verify-intel-app.sh
./scripts/smoke-intel-app.sh
```

Build an ad-hoc DMG and test an installed copy in an isolated directory:

```bash
./scripts/bundle.sh release --intel --qa-dmg
./scripts/smoke-intel-dmg.sh
```

The QA image is not a distributable artifact. An editor-only application does not need `.env.prod`, Clerk, or Convex. For a Developer ID release, copy the applicable signing, notarization, repository, and Sparkle values from `scripts/intel-release.env.example` into the ignored `.env.prod`, then run:

```bash
./scripts/check-intel-release.sh --profile publish --online
./scripts/release-intel.sh 0.7.0
```

The release command uses the separate `appcast-intel.xml`, `intel-vX.Y.Z` tags, and `PalmierPro-Intel.dmg`. It requires manual Intel editor UI acceptance. Palmier Cloud values are optional; when supplied, all three values and the separate authenticated cloud acceptance confirmation are required.

Download the pinned Core ML archives, verify their checksums, and run isolated visual-search installation and inference tests:

```bash
./scripts/test-intel-visual-search.sh
```

The native Convex artifact is checked in. Rebuilding it additionally requires Rustup and CMake:

```bash
brew install cmake
./scripts/build-convex-intel.sh
```

See the [Intel product contract](docs/architecture/intel-macos-15-product-contract.md), [Stage 1 result](docs/architecture/intel-macos-15-stage-1.md), [Stage 2 result](docs/architecture/intel-macos-15-stage-2.md), [Stage 3 result](docs/architecture/intel-macos-15-stage-3.md), and [Stage 4 result](docs/architecture/intel-macos-15-stage-4.md).

For a bundled debug build that launches the `.app` and streams OSLog:

```bash
./scripts/dev.sh
```

## Test

```bash
swift test
```

Live GLM diagnostics are excluded from normal tests. Run them only with an isolated test credential and explicit opt-in:

```bash
PALMIER_RUN_LIVE_GLM_TESTS=1 GLM_TEST_API_KEY=... swift test --filter GLMNetworkDiagnosticTests
```

## Troubleshooting

### In-app agent returns "The network connection was lost."

**Symptom:** The in-app GLM chat fails immediately with `-1005 NSURLErrorNetworkConnectionLost`. `swift test` and `curl` work fine; only `swift run` (the full app process) fails.

**Cause:** A macOS network content filter — most commonly **Little Snitch** — is blocking outgoing connections from the `PalmierPro` process before the TLS handshake completes. The filter intercepts the socket at the kernel level, so `bytesSent=0` and no HTTP response is ever received.

**Fix:** Open your network filter's rule editor and allow `PalmierPro` to connect to `api.z.ai` on port 443. In Little Snitch: *New Rule → Process: PalmierPro → Allow connections to: api.z.ai → Port: 443 → TCP*.

If you see a permission dialog when the app first tries to connect, click **Allow**. If no dialog appears and connections keep failing, look for a silent **Deny** rule for `PalmierPro` in the rule list and delete or update it.

By contributing, you agree your contributions are licensed under [GPLv3](LICENSE).
