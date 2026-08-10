# Intel macOS 15 Stage 4 Result

Status: repository-owned packaging and publication code corrected and locally verified on August 10, 2026. A Developer ID signed/notarized public artifact has not been produced on this machine because the release operator's Apple and Sparkle signing material is not installed.

## Outcome

Palmier Pro has an isolated Intel distribution path:

- application: `PalmierPro-Intel.app`;
- disk image: `PalmierPro-Intel.dmg`;
- update feed: `appcast-intel.xml`;
- tag: `intel-vX.Y.Z`;
- architecture: native `x86_64`;
- deployment target: macOS 15.0;
- bundled speech and MLX resources: excluded.

The ad-hoc QA image exercises package assembly, installation, launch, and MCP discovery. It is not a public distributable artifact.

## Release profiles

`scripts/check-intel-release.sh` separates requirements by operation:

| Profile | Required inputs |
| --- | --- |
| `sign` | Developer ID identity, Team ID, and Intel bundle identifier |
| `distribution` | Signing inputs plus Apple notary profile, public GitHub repository, exact Intel feed URL, and matching Sparkle key pair |
| `publish` | Distribution inputs plus online Apple notary validation, GitHub authentication, public-repository validation, and exact remote ownership |

An editor-only build may leave `CLERK_PUBLISHABLE_KEY`, `CONVEX_DEPLOYMENT_URL`, and `CONVEX_HTTP_URL` empty. If any one is supplied, all three must be supplied. A Cloud-enabled public release additionally requires `INTEL_CLOUD_ACCEPTANCE_CONFIRMED=1`; an editor-only release does not.

The default app keychain requires no provisioning profile. A custom Clerk access group is optional and requires a matching Developer ID provisioning profile. Preflight validates its expiry, Team ID, application identifier, keychain group, distribution entitlements, and signing certificate.

## Packaging pipeline

`scripts/bundle.sh release --intel --dist`:

1. Rejects debug distribution and conflicting bundle modes.
2. Builds the canonical `x86_64-apple-macosx15.0` target without `BundledSpeech`.
3. Injects the configured fork bundle identifier and exact Intel Sparkle identity.
4. Signs nested Sparkle code and the application with hardened runtime.
5. Notarizes and staples both the application and DMG.
6. Reopens the DMG read-only and verifies architecture, deployment target, resources, Developer ID, Team ID, Gatekeeper, and both tickets.
7. Signs the final DMG with the configured Sparkle Ed25519 key.

DMG creation stages the complete image on the destination volume before replacing the previous build artifact. Bundle assembly validates the checked-in MCP connector instead of mutating repository source during a release build.

## Publication and recovery

`scripts/release-intel.sh X.Y.Z` requires a clean configured release branch and manual Intel editor UI acceptance. It builds and validates the signed DMG, updates version and appcast metadata, commits them together, and creates the Intel tag.

Publication is resumable. A retry recognizes the prepared release commit or tag, verifies that it points to the expected version, and continues instead of refusing an existing tag. The script:

1. Publishes or reuses the immutable Intel tag.
2. Creates or completes the GitHub release and DMG asset.
3. Downloads the public asset and verifies its length, hash when a local artifact exists, and Sparkle signature.
4. Pushes the feed-bearing branch only after the public artifact passes verification.
5. Fetches the live raw GitHub feed and requires it to match the committed appcast.

This closes the partial-failure cases where a tag or GitHub release exists but the branch push failed. The configured feed must exactly equal `https://raw.githubusercontent.com/OWNER/REPOSITORY/BRANCH/appcast-intel.xml`; a merely plausible URL is rejected.

## Local verification

The following repository-owned checks are available:

```bash
./scripts/test-intel-release-tools.sh
shellcheck scripts/build-convex-intel.sh scripts/bundle.sh scripts/check-intel-release.sh scripts/prepare-intel-visual-search.sh scripts/release-intel.sh scripts/smoke-intel-app.sh scripts/smoke-intel-dmg.sh scripts/test-intel-release-tools.sh scripts/verify-intel-app.sh scripts/verify-intel-distribution.sh
./scripts/bundle.sh release --intel --qa-dmg
./scripts/smoke-intel-dmg.sh
swift test --triple x86_64-apple-macosx15.0
```

The release-tool suite covers appcast creation and lookup, repository/feed mismatch rejection, duplicate builds, timezone-bearing publication dates, editor-only preflight, partial Cloud configuration rejection, debug distribution rejection, conflicting bundle modes, and recovery from an already-published tag and release asset when the feed branch is still behind. The runtime smoke uses an isolated temporary Foundation home and does not write into the user's application data.

## External release operations

For a public release, the operator must install:

- a valid `Developer ID Application` certificate and Team ID;
- an Apple `notarytool` keychain profile;
- a dedicated Sparkle private key in Keychain and its public key;
- the final bundle identifier, public GitHub repository, release branch, and exact feed URL.

These values may be exported directly or stored in ignored `.env.prod` using `scripts/intel-release.env.example`. Clerk and Convex values are not required unless the operator intentionally enables Palmier Cloud.

After completing the Stage 3 manual editor UI checklist:

```bash
./scripts/check-intel-release.sh --profile publish --online
./scripts/release-intel.sh X.Y.Z
```

Only that signed, notarized, publicly re-downloaded path is a distributable Intel release. The ad-hoc QA DMG must not be published.
