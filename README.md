# ShurBD 🎧 — Flutter Music Player

A beautiful, full-featured music player app built with Flutter and Material 3:
streaming playback, a real play queue with shuffle/repeat, playlists,
favourites, search, recently played, sleep timer and persistent settings.

**Author:** Md Rabbi Rayhan — [@rayhanappdev](https://github.com/rayhanappdev)

> **Demo catalogue note:** the 16 bundled tracks stream royalty-free
> [SoundHelix](https://www.soundhelix.com/audio-examples) sample MP3s.
> Titles, artists and albums are Bengali-flavoured **demo labels** for the UI —
> they are not real Bengali songs. Swap `CatalogueService` for your own
> catalogue/API to make it yours.

## Features

- **Home** — time-of-day greeting hero, featured rail (most played),
  recently played, genre filter chips, full catalogue, shuffle play
- **Full player** — rotating vinyl-style artwork disc, animated equalizer
  bars, seek slider with position/duration, play/pause, next/previous
  (restarts track if past 3s), shuffle, repeat off/all/one, playback speed
  0.5x–2x, volume, favourite toggle, ±10s skip, sleep timer, add to playlist
- **Mini player** — pinned above the bottom navigation with progress bar,
  play/pause and next; tap to open the full player
- **Queue** — view the play queue, tap to jump, remove tracks, clear all;
  "play next" and "add to queue" from any track menu
- **Playlists** — create, rename, delete; add/remove tracks; artwork
  collage cards; play/shuffle a playlist; swipe to remove
- **Favourites** — heart any track; play-all / shuffle
- **Search** — across title, artist, album and genre (multi-word)
- **Persistence** — favourites, playlists, recently played, theme, default
  speed and volume survive restarts (atomic JSON writes)
- **Theming** — Material 3, system/light/dark, generated gradient artwork
  per track (no external images)
- **States** — empty, buffering and stream-error states with retry +
  snackbar feedback

## Playback engine (honest note)

There is no dedicated audio plugin in this build. MP3 streams play through
[`video_player`](https://pub.dev/packages/video_player)'s platform players —
ExoPlayer on Android and AVPlayer on iOS both play audio-only URLs natively,
with buffering, seeking, speed and volume. The trade-off: no
background-audio / lock-screen controls. The engine sits behind an
`AudioEngine` interface (`lib/services/audio_engine.dart`), so swapping in
`just_audio` + `audio_service` later touches one file.

## Tech stack

- Flutter (Material 3) + Dart
- `provider` — state management (library, player, settings)
- `video_player` — streaming playback engine (see note above)
- `path_provider` — on-device JSON persistence with atomic writes
- `intl`, `cupertino_icons`

## Project structure

```
lib/
├── main.dart                  # entry point, provider wiring
├── app.dart                   # MaterialApp + theme wiring
├── theme/
│   ├── app_colors.dart        # brand + artwork gradients
│   └── app_theme.dart         # Material 3 light/dark themes
├── models/
│   ├── track.dart             # catalogue track
│   ├── playlist.dart          # user playlist
│   ├── library_state.dart     # favourites/playlists/recent (persisted)
│   ├── app_settings.dart      # theme/speed/volume (persisted)
│   └── playback_queue.dart    # pure-Dart queue: shuffle/repeat/next/prev
├── services/
│   ├── catalogue_service.dart # bundled demo catalogue (SoundHelix streams)
│   ├── storage_service.dart   # atomic JSON persistence
│   ├── audio_engine.dart      # playback engine contract
│   └── audio_player_service.dart # video_player-backed engine
├── providers/
│   ├── library_provider.dart  # catalogue, favourites, playlists, recent
│   ├── player_provider.dart   # playback, queue, sleep timer, errors
│   └── settings_provider.dart # theme / speed / volume
├── screens/
│   ├── home_shell.dart        # bottom nav + mini player
│   ├── home_screen.dart       # greeting, featured, genres, catalogue
│   ├── search_screen.dart
│   ├── favourites_screen.dart
│   ├── playlists_screen.dart
│   ├── playlist_detail_screen.dart
│   ├── player_screen.dart     # full-screen player
│   ├── queue_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── track_tile.dart        # track row w/ equalizer highlight
│   ├── track_artwork.dart     # generated gradient artwork
│   ├── track_actions.dart     # track menu + add-to-playlist sheet
│   ├── mini_player.dart
│   ├── equalizer_bars.dart    # animated playing indicator
│   ├── playlist_card.dart
│   ├── section_header.dart
│   └── empty_state.dart
└── utils/
    ├── constants.dart
    └── formatters.dart        # duration/speed/greeting helpers
test/                          # queue, models, providers, widget tests
```

## Screenshots

<!-- Add screenshots here: home, player, playlists, dark theme. -->

| Home | Player | Playlists |
| --- | --- | --- |
| _coming soon_ | _coming soon_ | _coming soon_ |

## How to run

```bash
git clone https://github.com/rayhanappdev/flutter-music-player-app.git
cd flutter-music-player-app
flutter pub get
flutter run          # needs internet for the demo streams
flutter test         # unit + widget tests
flutter analyze      # static analysis (clean)
```

## Tests

Queue rules (shuffle keeps current, repeat modes, wrap/stop, remove),
model JSON round-trips, formatters, library provider
(favourites/playlists/recent + persistence), player provider against a
fake audio engine (auto-advance, sleep timer, errors) and a widget smoke
test that boots the app.

## License

MIT © 2026 Md Rabbi Rayhan — see [LICENSE](LICENSE).
