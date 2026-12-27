/// App-wide constants for ShurBD.
class AppConstants {
  AppConstants._();

  static const String appName = 'ShurBD';
  static const String appTagline = 'Your pocket music player';
  static const String version = '1.0.0';
  static const String author = 'Md Rabbi Rayhan';
  static const String repoUrl =
      'https://github.com/rayhanappdev/flutter-music-player-app';

  static const String libraryFile = 'shurbd_library.json';
  static const String settingsFile = 'shurbd_settings.json';

  static const int maxRecentlyPlayed = 20;

  /// Playback speeds offered in the player and settings.
  static const List<double> speedOptions = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  /// Sleep-timer choices, in minutes (0 = off).
  static const List<int> sleepTimerOptions = [0, 5, 10, 15, 30, 45, 60];

  static const String demoStreamNote =
      'Demo catalogue: the streamed audio files are royalty-free SoundHelix '
      'sample MP3s. Track titles/artists are demo labels for the UI and are '
      'not real Bengali songs.';
}
