# Spotify alternatives investigated

Notes from evaluating direct Spotify audio alternatives before adopting YouTube matching.

- [Official iOS SDK](https://developer.spotify.com/documentation/ios): controls the installed Spotify app rather than exposing raw audio samples for live speed, pitch, and reverb processing.
- [Embedded Media Delivery API](https://developer.spotify.com/documentation/commercial-hardware/onboarding): separates fetching from decoding, but access requires hardware-company approval.
- [Dotify Web AAC fallback](https://github.com/AsHfIEXE/Dotify/blob/main/dotify/interface/audio.py): requires a supplied Widevine device file and does not provide an iPhone alternative to the native login.
- [Spotdown](https://spotdown.org/en2): resolves Spotify links server-side through third-party services without sign-in; upstream audio sources are unverified, though files downloaded via Safari can be imported into Slowroom's local library.
