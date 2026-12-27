# Contributing to ShurBD

Thanks for your interest! This is a personal project by Md Rabbi Rayhan,
but issues and pull requests are welcome.

## Getting started

```bash
git clone https://github.com/rayhanappdev/flutter-music-player-app.git
cd flutter-music-player-app
flutter pub get
flutter run
```

## Before you open a PR

- `flutter analyze` must be clean.
- `flutter test` must pass; add tests for new queue/provider logic.
- Keep the structure: models in `lib/models`, state in `lib/providers`,
  platform/plugin code behind `lib/services` interfaces.
- Playback changes go through the `AudioEngine` contract — don't call
  `video_player` from screens or providers.
- Use conventional commit messages (`feat:`, `fix:`, `docs:`, `test:`…).

## Ideas worth doing

- Swap the demo catalogue for a real API (keep the demo-stream note honest)
- Background audio + lock-screen controls via `just_audio`/`audio_service`
- Lyrics view, download/offline mode, equalizer presets
