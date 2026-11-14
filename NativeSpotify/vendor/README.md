# iOS compatibility patches

## sysinfo

`sysinfo/` vendors sysinfo 0.36.1 from crates.io, whose Apple backend references macOS process-file APIs missing from iOS libc. The patch returns `None` from `ProcessInner::open_files` on iOS while leaving macOS unchanged.

Spotify pulls this crate for platform information; Slowroom does not enumerate other processes. Retain `sysinfo/LICENSE` and drop this override once the pinned Spotify dependency accepts a sysinfo release with the iOS fix.

## librespot-core

`librespot-core/` vendors librespot commit `99b6088bf3ea028f90192676ac1a337fa4b2ed12`, retaining `librespot-core/LICENSE`.

- `ios-desktop-client` feature: selects the macOS protocol profile on iOS to match the desktop OAuth client used for device authorization, avoiding `LoginFailed(TryAnotherAP)` on a physical iPhone ([upstream issue 1477](https://github.com/librespot-org/librespot/issues/1477)). The client still identifies as librespot, uses the account's authorization, and decodes on the iPhone.
- Build metadata: resolves workspace fields and sibling dependencies against that pinned commit and uses the upstream revision and commit date instead of Slowroom's Git history.
- Audio-key backoff: applies the pacing and bounded backoff from [upstream pull request 1844](https://github.com/librespot-org/librespot/pull/1844) with its simulated-time tests, retaining Spotify's numeric refusal code rather than substituting keys.
