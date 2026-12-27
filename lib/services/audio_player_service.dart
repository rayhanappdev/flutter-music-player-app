import 'package:video_player/video_player.dart';

import '../models/track.dart';
import '../utils/formatters.dart';
import 'audio_engine.dart';

/// Audio engine backed by `video_player`.
///
/// Honest note: there is no dedicated audio plugin in this build, so
/// ShurBD streams MP3s through video_player's platform players —
/// ExoPlayer on Android and AVPlayer on iOS both play audio-only URLs
/// natively, with buffering, seeking, speed and volume control. The
/// trade-off is no background-audio/lock-screen controls; see README.
class VideoPlayerAudioEngine extends AudioEngine {
  VideoPlayerController? _controller;
  bool _completionFired = false;

  @override
  bool get isInitialized => _controller?.value.isInitialized ?? false;
  @override
  bool get isPlaying => _controller?.value.isPlaying ?? false;
  @override
  bool get isBuffering => _controller?.value.isBuffering ?? false;
  @override
  bool get hasError => _controller?.value.hasError ?? false;
  @override
  String? get errorDescription => _controller?.value.errorDescription;
  @override
  Duration get position => _controller?.value.position ?? Duration.zero;
  @override
  Duration get duration => _controller?.value.duration ?? Duration.zero;

  @override
  Future<void> load(
    Track track, {
    double speed = 1.0,
    double volume = 1.0,
    bool autoplay = true,
  }) async {
    await _releaseController();
    _completionFired = false;
    final controller = VideoPlayerController.networkUrl(track.uri);
    _controller = controller;
    controller.addListener(_onValueChanged);
    await controller.initialize();
    await controller.setPlaybackSpeed(speed);
    await controller.setVolume(volume.clamp(0.0, 1.0));
    if (autoplay) await controller.play();
    notifyListeners();
  }

  void _onValueChanged() {
    final value = _controller?.value;
    if (value == null) return;
    final finished =
        value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration &&
        !value.isPlaying;
    if (finished && !_completionFired) {
      _completionFired = true;
      onCompleted?.call();
    }
    notifyListeners();
  }

  @override
  Future<void> play() async {
    final c = _controller;
    if (c == null) return;
    // Pressing play at the very end restarts the track.
    if (duration > Duration.zero && position >= duration) {
      _completionFired = false;
      await c.seekTo(Duration.zero);
    }
    await c.play();
  }

  @override
  Future<void> pause() async => _controller?.pause();

  @override
  Future<void> seekTo(Duration target) async {
    final c = _controller;
    if (c == null) return;
    if (target < duration) _completionFired = false;
    await c.seekTo(clampSeek(target, duration));
  }

  @override
  Future<void> setSpeed(double speed) async =>
      _controller?.setPlaybackSpeed(speed.clamp(0.5, 2.0));

  @override
  Future<void> setVolume(double volume) async =>
      _controller?.setVolume(volume.clamp(0.0, 1.0));

  @override
  Future<void> stop() async {
    await _releaseController();
    notifyListeners();
  }

  Future<void> _releaseController() async {
    final c = _controller;
    _controller = null;
    if (c == null) return;
    c.removeListener(_onValueChanged);
    await c.pause();
    await c.dispose();
  }

  @override
  void dispose() {
    _releaseController();
    super.dispose();
  }
}
