import 'package:material_ui/material_ui.dart';

import '../models/track.dart';

/// Playback engine contract the player provider talks to.
///
/// The production implementation is [VideoPlayerAudioEngine] (in
/// audio_player_service.dart); tests use a fake, so queue/provider logic
/// is verified without any platform plugin.
abstract class AudioEngine extends ChangeNotifier {
  bool get isInitialized;
  bool get isPlaying;
  bool get isBuffering;
  bool get hasError;
  String? get errorDescription;
  Duration get position;
  Duration get duration;

  /// Called once when the loaded track finishes by itself.
  VoidCallback? onCompleted;

  /// Loads [track] and (by default) starts playing it.
  Future<void> load(
    Track track, {
    double speed = 1.0,
    double volume = 1.0,
    bool autoplay = true,
  });

  Future<void> play();
  Future<void> pause();
  Future<void> seekTo(Duration target);
  Future<void> setSpeed(double speed);
  Future<void> setVolume(double volume);

  /// Stops and releases the underlying player.
  Future<void> stop();
}
