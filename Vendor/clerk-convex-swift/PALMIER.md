# Palmier Pro Intel integration

This package preserves the source of `clerk-convex-swift` 0.1.0 at revision `5c7e62ee329a00df0f9ed73462c54b069a7286ab`.

Its only Palmier-specific change is replacing the remote `convex-swift` dependency with `../convex-swift`. This guarantees that Clerk authentication and Palmier Pro use the same vendored Intel-compatible `ConvexMobile` module without a SwiftPM identity conflict.

The upstream license is preserved in `LICENSE`.
