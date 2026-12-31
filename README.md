# Slat Blood

The [Blood](https://github.com/anomalyco/blood) build of [Slat](https://github.com/xchrisbailey/slat), a keyboard-first macOS browser. It installs as `Slat Blood.app`, separate from the Rust `Slat.app`, so you can launch either one.

Both apps use the same config (`~/.config/slat/config.toml`) and the same Slat database. Each has its own Chromium profile, so website logins are separate.

## Build

Needs Apple Silicon, macOS 15 or later, Clang 16 or later, `zstd`, and Blood 0.0.25. Newer Blood CLIs refuse this pin unless `BLOOD_TOOLCHAIN` is set.

```sh
export BLOOD_TOOLCHAIN=0.0.25
./scripts/build-blood-app-bundle.sh --release
ditto "target/release/Slat Blood.app" "/Applications/Slat Blood.app"
```

## Test

```sh
./scripts/blood-verify.sh
```

## Benchmarks

`./benchmarks/run-all.sh` compares this build with the Rust app. It looks for a Rust checkout at `../slat`, or at `SLAT_RUST_DIR`. That checkout needs the `slat-bench` crate, which is on the `feat/blood-rewrite` branch. Latest results are in [benchmarks/REPORT.md](benchmarks/REPORT.md).
