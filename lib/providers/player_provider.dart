import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/playback_queue.dart';
import '../models/track.dart';
import '../services/audio_engine.dart';

/// Playback state: queue, shuffle/repeat, speed/volume, sleep timer.
///
/// Talks to an [AudioEngine] (video_player in production, a fake in
/// tests) and re-notifies whenever the engine reports progress, so the
/// mini player and full player stay in sync.
class PlayerProvider extends ChangeNotifier {
  PlayerProvider(this._engine, {this.onTrackStarted}) {
    _engine.addListener(_onEngineChanged);
    _engine.onCompleted = _handleCompleted;
  }

  final AudioEngine _engine;

  /// Fired whenever a track starts (library records recently-played).
  final void Function(String trackId)? onTrackStarted;

  final PlaybackQueue _queue = PlaybackQueue();
  double _speed = 1.0;
  double _volume = 1.0;
  bool _loading = false;
  String? _errorMessage;
  int _errorSerial = 0;

  Timer? _sleepTimer;
  DateTime? _sleepEndsAt;

  PlaybackQueue get queue => _queue;
  Track? get currentTrack => _queue.current;
  bool get hasTrack => currentTrack != null;
  bool get isPlaying => _engine.isPlaying;
  bool get isBuffering => _engine.isBuffering || _loading;
  bool get isInitialized => _engine.isInitialized;
  bool get hasError => _engine.hasError || _errorMessage != null;
  String? get errorMessage => _errorMessage ?? _engine.errorDescription;

  /// Increments on every new error so the UI can show one snackbar each.
  int get errorSerial => _errorSerial;

  Duration get position => _engine.position;
  Duration get duration {
    final streamed = _engine.duration;
    if (streamed > Duration.zero) return streamed;
    return currentTrack?.duration ?? Duration.zero;
  }

  double get progress {
    final total = duration.inMilliseconds;
    if (total <= 0) return 0;
    return (position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  bool get shuffle => _queue.shuffle;
  QueueRepeatMode get repeatMode => _queue.repeatMode;
  double get speed => _speed;
  double get volume => _volume;
  bool get sleepTimerActive => _sleepTimer != null;
  Duration? get sleepRemaining {
    final ends = _sleepEndsAt;
    if (ends == null) return null;
    final left = ends.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  void _onEngineChanged() {
    if (_engine.hasError && _errorMessage == null) {
      _setError('Could not stream this track. Check your connection.');
    }
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _errorSerial++;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Applies persisted defaults before the first track loads.
  void applyDefaults({required double speed, required double volume}) {
    _speed = speed.clamp(0.5, 2.0);
    _volume = volume.clamp(0.0, 1.0);
  }

  /// Starts [track] inside [queueTracks] (defaults to just that track).
  Future<void> playTrack(Track track, {List<Track>? queueTracks}) async {
    final list = queueTracks ?? [track];
    final start = list.indexWhere((t) => t.id == track.id);
    _queue.setQueue(list, startIndex: start < 0 ? 0 : start);
    await _loadCurrent();
  }

  Future<void> _loadCurrent({bool autoplay = true}) async {
    final track = currentTrack;
    if (track == null) return;
    _loading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _engine.load(
        track,
        speed: _speed,
        volume: _volume,
        autoplay: autoplay,
      );
      onTrackStarted?.call(track.id);
    } catch (_) {
      _setError('Could not stream "${track.title}". Check your connection.');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> togglePlay() async {
    if (!hasTrack) return;
    if (isPlaying) {
      await _engine.pause();
    } else if (isInitialized) {
      await _engine.play();
    } else {
      await _loadCurrent();
    }
    notifyListeners();
  }

  Future<void> next() async {
    final track = _queue.next();
    if (track == null) {
      await _engine.pause();
      notifyListeners();
      return;
    }
    await _loadCurrent();
  }

  /// Previous track; restarts the current one if it played past 3 seconds
  /// (the behaviour every music player uses).
  Future<void> previous() async {
    if (position > const Duration(seconds: 3)) {
      await seekTo(Duration.zero);
      return;
    }
    if (_queue.previous() != null) await _loadCurrent();
  }

  void _handleCompleted() {
    final track = _queue.next(auto: true);
    if (track == null) {
      notifyListeners();
      return;
    }
    _loadCurrent();
  }

  Future<void> seekTo(Duration target) async {
    await _engine.seekTo(target);
    notifyListeners();
  }

  Future<void> seekBy(Duration delta) => seekTo(position + delta);

  void toggleShuffle() {
    _queue.setShuffle(!_queue.shuffle);
    notifyListeners();
  }

  void cycleRepeat() {
    _queue.repeatMode = _queue.repeatMode.next;
    notifyListeners();
  }

  Future<void> setSpeed(double speed) async {
    _speed = speed.clamp(0.5, 2.0);
    await _engine.setSpeed(_speed);
    notifyListeners();
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _engine.setVolume(_volume);
    notifyListeners();
  }

  // --- Queue editing ----------------------------------------------------

  Future<void> jumpToQueueIndex(int index) async {
    if (_queue.jumpTo(index) != null) await _loadCurrent();
  }

  Future<void> removeFromQueue(int index) async {
    final wasCurrent = _queue.removeAt(index);
    if (_queue.isEmpty) {
      await _engine.stop();
    } else if (wasCurrent) {
      await _loadCurrent();
    }
    notifyListeners();
  }

  Future<void> clearQueue() async {
    _queue.clear();
    cancelSleepTimer();
    await _engine.stop();
    notifyListeners();
  }

  void playNextInQueue(Track track) {
    _queue.playNext(track);
    notifyListeners();
  }

  void addToQueue(Track track) {
    _queue.add(track);
    notifyListeners();
  }

  // --- Sleep timer ------------------------------------------------------

  /// Pauses playback after [minutes]; 0 cancels.
  void setSleepTimer(int minutes) {
    cancelSleepTimer(notify: false);
    if (minutes > 0) {
      _sleepEndsAt = DateTime.now().add(Duration(minutes: minutes));
      _sleepTimer = Timer(Duration(minutes: minutes), () async {
        _sleepTimer = null;
        _sleepEndsAt = null;
        await _engine.pause();
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void cancelSleepTimer({bool notify = true}) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepEndsAt = null;
    if (notify) notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _engine.removeListener(_onEngineChanged);
    _engine.dispose();
    super.dispose();
  }
}
