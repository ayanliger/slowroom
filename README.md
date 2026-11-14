# Slowroom

[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](Packages/SlowroomCore/Package.swift) [![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-147EFB?logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/) [![iOS 18+](https://img.shields.io/badge/iOS-18%2B-000000?logo=apple&logoColor=white)](Slowroom.xcodeproj/project.pbxproj) [![Xcode 27.1](https://img.shields.io/badge/Xcode-27.1-147EFB?logo=xcode&logoColor=white)](https://developer.apple.com/xcode/) [![Rust 2024](https://img.shields.io/badge/Rust-2024-CE422B?logo=rust&logoColor=white)](NativeSpotify/Cargo.toml) [![Personal prototype](https://img.shields.io/badge/State-personal_prototype-9A6700?logo=apple&logoColor=white&labelColor=555555)](#status-and-limits)

Personal iPhone audio deck with live speed, pitch, and reverb controls for YouTube audio, Spotify track lookups, and local files. Includes a local library stored in Files for keeping source tracks and exported mixes.

> [!NOTE]
> Personal prototype (v0.1.0, no tagged release or source license) signed for a physical iPhone. Direct Spotify playback is disabled after audio-key refusals; Spotify links resolve through public embed metadata and YouTube matching.

## Build and run

Requires an Apple silicon Mac with Xcode 27.1, Rust (edition 2024), and an iOS 18+ device; the Mac is only needed to build and install the app.

1. Add the iOS Rust targets:

   ```sh
   rustup target add aarch64-apple-ios aarch64-apple-ios-sim
   ```

2. Copy `Config/Signing.local.xcconfig.example` to `Config/Signing.local.xcconfig` and replace `YOUR_TEAM_ID` with your Apple development team ID. The local signing file, credentials, downloaded audio, and build artifacts stay untracked in Git.
3. Open `Slowroom.xcodeproj`, select the `Slowroom` scheme, and run on your iPhone. Xcode compiles the Rust library via `scripts/build-spotify.sh` using the toolchain under `build/` if present, otherwise `cargo` on `PATH`.

To play a track in the app, paste a Spotify link and tap Find on YouTube (using Edit YouTube search if the match misses), or load a YouTube link or local file directly. Any saved Spotify login from earlier builds can be cleared under Load a link > Spotify account > Sign out.

## Audio sources

| Input | Mode | Audio source | Requirement |
| --- | --- | --- | --- |
| Spotify track link | ![YouTube match](https://img.shields.io/badge/mode-YouTube_match-D97706?style=flat-square) | Matched YouTube upload selected in the app | Internet access; no Spotify sign-in |
| YouTube video or Music link | ![Direct extract](https://img.shields.io/badge/mode-direct_extract-D97706?style=flat-square) | Linked YouTube upload | Internet access; accessible stereo AAC stream |
| Audio or video file | ![On-device](https://img.shields.io/badge/mode-on--device-16A34A?style=flat-square) | Selected local file | Format decoded by AVFoundation |

```mermaid
flowchart LR
    Spotify["Spotify link"] -->|"Embed metadata"| Rank["Rank up to 5 YouTube matches"]
    Rank -->|"User selects"| Deck["Live deck (speed, pitch, reverb)"]
    YouTube["YouTube / Music link"] -->|"Extract AAC"| Deck
    Local["Files audio / video"] --> Deck
    Deck -->|"Keep source / Save mix"| Library["Files > Slowroom Library"]

    classDef unofficial fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef local fill:#dcfce7,stroke:#16a34a,color:#14532d
    class Spotify,Rank,YouTube unofficial
    class Local,Deck,Library local
```

Spotify's public embed provides the song title, artist, and duration to rank up to five YouTube candidates, favoring official audio over covers, remixes, and speed edits. Metadata lookup and audio extraction run on-device, and the app waits for your selection before loading. See [Spotify alternatives investigated](docs/spotify-alternatives.md) for why direct Spotify playback was replaced.

## Local library

Saved tracks live under `Files > On My iPhone > Slowroom > Slowroom Library`, split into `Sources` (raw audio for editing) and `Slowed + Reverb` (finished mixes).

- Importing and naming: `Library > Import` scans selected files or folders, reads embedded tags (falling back to cleaned filenames while keeping remaster/version labels), skips byte-identical duplicates, and copies files without deleting originals.
- Playback and export: library tracks play at saved speed without effects; `Open in deck` loads them for editing, and `Save mix to library` renders an M4A copy (WAV export is in the deck menu).
- Lossless compression: enabling `Reduce lossless file sizes` transcodes WAV, AIFF, FLAC, and ALAC to AAC in M4A (256 kb/s stereo, 128 kb/s mono, max 48 kHz), verifies decoded duration, and keeps whichever copy is smaller; MP3 and AAC copy directly.
- Original cleanup: `Library options > Delete imported originals` matches files by name, size, and SHA-256, verifies the library copy checksum before deleting under file coordination, writes a receipt to Application Support, and skips symlinks or modified files.
- Catalog paths: entries store relative paths in Application Support so app-container changes survive, though moving or renaming files outside Slowroom requires re-importing them.

## Checks

```sh
swift test --package-path Packages/SlowroomCore --scratch-path build/core
cargo test --manifest-path NativeSpotify/Cargo.toml --locked
cargo test --manifest-path NativeSpotify/Cargo.toml --locked -p librespot-core --no-default-features --features rustls-tls-webpki-roots audio_key::tests
swift run --package-path Packages/SlowroomCore --scratch-path build/core SourceProbe 'YOUTUBE_URL'
```

- `SlowroomCore` tests: 29 core tests covering YouTube parsing, match ranking, audio rendering (duration, frequency, reverb tails), AAC compression, duplicate detection, and catalog persistence; UI tests in the Xcode scheme cover deck controls, library flows, and WAV export.
- `NativeSpotify` tests: Rust unit tests for the retained Spotify experiment and audio-key pacing; see [NativeSpotify/vendor/README.md](NativeSpotify/vendor/README.md) for iOS compatibility patches.
- `SourceProbe`: CLI helper that lists YouTube candidates for a URL, or downloads the top match when passed `--load-match`.

## Status and limits

- Direct Spotify audio: earlier builds signed in and opened an audio session, but playback failed with audio-key refusal code 1 on the tested Premium account ([librespot issue 1649](https://github.com/librespot-org/librespot/issues/1649)); the Rust code remains in the repo for reference.
- Unofficial integrations: Spotify embed scraping and YouTube extraction run on-device and can break if either service changes.
- Verification scope: live controls, YouTube/Spotify matching, compressed imports, original cleanup, and library playback were checked on a physical iPhone; WAV export was checked only in the simulator.
- Data and credentials: cached source audio is replaced when a new track loads unless saved to the library; Spotify tokens stay in the iPhone Keychain until signed out, and no audio is uploaded anywhere.
- Third-party notices: dependency versions are pinned in Swift and Cargo lockfiles, with notices in [ThirdPartyNotices.txt](Slowroom/ThirdPartyNotices.txt).
