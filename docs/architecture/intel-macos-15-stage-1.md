# Intel macOS 15 Stage 1 Result

Status: complete on August 10, 2026.

## Outcome

Convex is feasible on Intel macOS 15. Palmier Pro now owns a pinned, reproducible native `x86_64` Convex build instead of depending on the upstream arm64-only XCFramework. Clerk authentication and the application resolve the same local `ConvexMobile` module.

No Convex or Clerk dependency blocks the macOS 15 API migration. The application target compiles and links as `x86_64`, but still carries `minos 26.0` from the root package platform. `scripts/build-intel.sh` rejects that executable so a successful compile cannot be mistaken for a macOS 15-runnable build.

## Pinned inputs

| Input | Pin |
| --- | --- |
| `convex-swift` | `0.8.1` / `125b71b2f8725931a5b0e8252f0799ef2adad120` |
| `convex-mobile` | `720a79a752e76297cc8c905d4f6e2dfbbc82bae7` |
| `clerk-convex-swift` | `0.1.0` / `5c7e62ee329a00df0f9ed73462c54b069a7286ab` |
| Rust | `1.93.0` |
| Rust target | `x86_64-apple-darwin` |
| Deployment target | macOS 15.0 |

The checked-in static library checksum is stored in `Vendor/convex-swift/ARTIFACT.sha256`. The dependency preflight verifies the checksum, XCFramework metadata, architecture, and every archive member's deployment target before an Intel build.

## Verification evidence

The following checks passed on an Intel Mac running macOS 15.7.7 with Xcode 26.3 and Swift 6.2.4:

| Check | Result |
| --- | --- |
| `scripts/build-convex-intel.sh` from a clean temporary clone | Passed; regenerated and atomically installed the artifact |
| `scripts/check-intel-dependencies.sh` | Passed |
| Convex unit suite | 21 passed |
| Convex live network integration suite | 11 passed |
| Production `models:list` subscription through the x86_64 probe | 51 entries; audio, image, upscale, and video |
| Palmier debug compile and link | Passed; Mach-O `x86_64` |
| Intel build deployment validation | Correctly refused the current `minos 26.0` executable |
| Palmier focused test compilation | Passed |
| Palmier focused test execution | Deferred; the test bundle is still `minos 26.0` |

The upstream live suite exercises real query subscriptions, mutation, action, WebSocket state, errors, cancellation, authentication-token bridging, and numeric serialization through the rebuilt Rust core.

`Tools/ConvexIntelProbe` is a macOS 15-native diagnostic executable for the public production catalog. It accepts the deployment URL as its only argument and does not contain backend configuration or credentials.

## Source compatibility changes

The current Swift toolchain exposes `Float16` only to newer deployment targets. Palmier's embedding persistence and Core ML beat output now use an internal IEEE 754 binary16 codec over `UInt16`, preserving the existing two-byte data format on macOS 15. Focused tests cover finite values, subnormals, signed zero, infinities, NaN, overflow, and ties-to-even rounding.

The Intel compile also exposed and fixed a missing return in the optional MLX transcription implementation. The feature remains unavailable in Intel builds; this change only keeps both trait configurations source-correct.

## Application integration gate

Authenticated upload, generation, and cloud transcription are not safe dependency probes: they require interactive Clerk login, consume account resources, create production records, and may spend credits. They will be verified after the app is runnable on macOS 15, with a user-approved test account and media fixture.

The next stage can start now. Its first hard gate is changing the root deployment target to macOS 15 and replacing or guarding every macOS 26-only API until the application and test bundles both report `minos 15.0`.
