# Slat Blood Agent Guide

**Slat Blood** is the [Blood](https://github.com/anomalyco/blood) build of Slat, a keyboard-first macOS browser: Blood `pkg/ui` for the native GPU UI and a minimal macOS CEF 158 off-screen rendering (OSR) sidecar. It started as a 1:1 port of the Rust app in [`xchrisbailey/slat`](https://github.com/xchrisbailey/slat) and installs next to it.

Only the app identity differs (`Slat Blood.app`, `Slat Engine Blood.app`, `dev.slat.*.blood`). Everything else keeps the Slat name: packages, binaries, `SLAT_*` variables, `~/.config/slat` and `~/Library/Application Support/slat`.

## Issue Tracker

Issues live in GitHub Issues for `xchrisbailey/slat-blood` via the `gh` CLI. See [docs/agents/issue-tracker.md](docs/agents/issue-tracker.md) and [docs/agents/triage-labels.md](docs/agents/triage-labels.md). Port issues #37-#47 are in `xchrisbailey/slat`.

## Domain Docs

- [GLOSSARY.md](GLOSSARY.md): authoritative terminology (**Space**, **Strip**, **Tile mode**, **Slat**, **Hint mode**, **Vault**, **Filter list**).
- `docs/adr/`: 0001-0005 are carried over from the Rust app and explain the shared design. [0006](docs/adr/0006-blood-1to1-rewrite-and-benchmarking.md) covers the Blood port and the split into this repo.

## Workspace Layout (`toolchain: "0.0.25"`)

- `pkg/slat_core`: domain state machine, Strip/Tile/Overview layout, Hints, KeyRouter, TOML config, and macOS `libsqlite3` WAL + FTS5 store.
- `pkg/slat_privacy`: pure-Blood EasyList/uBlock network + cosmetic adblock engine, `HttpsFirstPolicy`, tracking-param stripper, and Chromium 158 policy catalog.
- `pkg/slat_ipc`: `v2` NDJSON `AF_UNIX` transport and macOS Mach `IOSurface` receiver (`0x534C_4154`), wire-compatible with Rust Slat.
- `pkg/slat_deadbolt`: pure-Blood Deadbolt `daemon.sock` (`v48`) async worker and mock layer.
- `pkg/slat_engine`: macOS CEF 158 OSR sidecar (`Slat Engine Blood.app`) using the pinned `Chromium Embedded Framework.framework`.
- `pkg/slat_app`: native `pkg/ui` GPU app with zero-copy `IOSurfaceRef` viewports, OKLCH themes, auto-updater, and headless `--smoke` harness.
- `pkg/slat_verify`: `pkg/verify` property and model-checking suites.
- `pkg/slat_bench` and `benchmarks/`: 4-tier Rust vs Blood benchmark harness. It needs a Rust Slat checkout, see [benchmarks/run-all.sh](benchmarks/run-all.sh).
- `assets/`: bundled fonts and app icon.

## Verification Gate

Run before committing or closing any ticket. Blood 0.0.28 and later refuse the 0.0.25 pin, so `export BLOOD_TOOLCHAIN=0.0.25` first:

- `./scripts/blood-verify.sh` (`blood check`, `blood lint`, `blood test`, `slat_verify` seeds, and `--smoke`)
- After packaging or engine changes: `./scripts/build-blood-app-bundle.sh`, then `python3 scripts/verify-packaged-engine.py "target/debug/Slat Blood.app"`

## Coding Standards

- Keep FFI in explicit `package.blood` `ffi` blocks and the narrow C23/ObjC shims under `pkg/*/native`.
- The updater must only ever accept Slat Blood releases, never the Rust app's.
- Database schema, config format and IPC protocol are shared with Rust Slat. Don't change them on one side only.
- Spaceman WM compatibility: never bind `Option`/`Option+Shift` chords or intercept 3-finger trackpad swipes.
- Public-repo hygiene: never commit user home paths, secrets, tokens, or `.db*` files; resolve `$HOME` paths dynamically at runtime.
