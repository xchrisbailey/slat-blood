# Slat Blood

The [Blood](https://github.com/anomalyco/blood) build of [Slat](https://github.com/xchrisbailey/slat), a keyboard-first macOS browser. It installs as `Slat Blood.app`, separate from the Rust `Slat.app`, so you can launch either one.

Both apps use the same config (`~/.config/slat/config.toml`) and the same Slat database. Each has its own Chromium profile, so website logins are separate.

## Build

Needs Apple Silicon, macOS 15 or later, Clang 16 or later, `zstd`, and Blood 0.0.30.

Run `make install` to build and sign the release app and engine, then copy the bundle to `/Applications/Slat Blood.app`. Quit Slat Blood first.

- `make build` leaves the bundle at `target/release/Slat Blood.app`.
- `make verify` builds the bundle, runs the Blood test suite, and smoke-tests the packaged app and engine.

## Benchmarks

`./benchmarks/run-all.sh` compares this build with the Rust app. It looks for a Rust checkout at `../slat`, or at `SLAT_RUST_DIR`. Latest results are in [benchmarks/REPORT.md](benchmarks/REPORT.md).

## Signed updates

Slat Blood uses [bsparkle](https://github.com/xchrisbailey/bsparkle) to check `https://github.com/xchrisbailey/slat-blood/releases/latest/download/update.json`. Use Settings → General → Check for Updates or `:update`. Install the first Developer ID–signed ZIP manually; local `make install` builds are ad hoc and lack the signing team needed for in-place updates.

To release from `main`:

1. Set GitHub Actions secrets `CSC_LINK` (base64 Developer ID Application P12), `CSC_KEY_PASSWORD`, `APPLE_API_KEY_P8` (raw key), `APPLE_API_KEY_ID`, `APPLE_API_ISSUER`, and `BSPARKLE_PRIVATE_KEY` (base64 Ed25519 seed matching `UPDATE_PUBLIC_KEY`). Keep the same bsparkle key across releases. Blood 0.0.30 labels the TLS implementation used by bsparkle as unaudited.
2. Set a newer version in `pkg/slat_app/package.blood` and `pkg/slat_core/src/slat_core.blood`. Merge the change.
3. Run **Actions → Release Slat Blood** on `main`. Leave **publish** unchecked to test signing, notarization and manifest verification. Download the workflow artifact to test the signed app.
4. Run again with **publish** checked to create the `v<version>` release. The signed manifest and ZIP must stay together on the latest public release. Until the first release, the feed URL returns 404.
