# Palmier Pro Intel build

This package preserves the public Swift sources from `convex-swift` 0.8.1 and replaces only its Rust XCFramework with a native Intel macOS build.

- `convex-mobile`: `720a79a752e76297cc8c905d4f6e2dfbbc82bae7`
- `convex-swift`: `125b71b2f8725931a5b0e8252f0799ef2adad120`
- Rust toolchain: 1.93.0
- Rust target: `x86_64-apple-darwin`
- Deployment target: macOS 15.0

Run `scripts/build-convex-intel.sh` from the Palmier Pro repository root to rebuild and atomically replace the checked-in XCFramework. The script verifies the pinned revisions, generated UniFFI binding, architecture, deployment target, and artifact checksum before installation.

The upstream license is preserved in `LICENSE`. The upstream tests remain vendored so the package can be verified independently with `swift test` from this directory.
