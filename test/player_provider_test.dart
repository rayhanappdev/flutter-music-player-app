import 'package:flutter_music_player_app/models/playback_queue.dart';
import 'package:flutter_music_player_app/models/track.dart';
import 'package:flutter_music_player_app/providers/player_provider.dart';
import 'package:flutter_music_player_app/services/audio_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory engine: no platform plugin, full control from tests.
class FakeEngine extends AudioEngine {
  Track? loaded;
  bool playing = false;
  bool failNextLoad = false;
  Duration pos = Duration.zero;
  double speed = 1;
  double volume = 1;

  @override
  bool get isInitialized => loaded != null;
  @override
  bool get isPlaying => playing;
  @override
  bool get isBuffering => false;
  @override
  bool get hasError => false;
  @override
  String? get errorDescription => null;
  @override
  Duration get position => pos;
  @override
  Duration get duration => loaded?.duration ?? Duration.zero;

  @override
  Future<void> load(
    Track track, {
    double speed = 1.0,
    double volume = 1.0,
    bool autoplay = true,
  }) async {
    if (failNextLoad) {
      failNextLoad = false;
      throw StateError('stream failed');
    }
    loaded = track;
    this.speed = speed;
    this.volume = volume;
    pos = Duration.zero;
    playing = autoplay;
    notifyListeners();
  }

  @override
  Future<void> play() async {
    playing = true;
    notifyListeners();
  }

  @override
  Future<void> pause() async {
    playing = false;
    notifyListeners();
  }

  @override
  Future<void> seekTo(Duration target) async {
    pos = target;
    notifyListeners();
  }

  @override
  Future<void> setSpeed(double speed) async => this.speed = speed;

  @override
  Future<void> setVolume(double volume) async => this.volume = volume;

  @override
  Future<void> stop() async {
    loaded = null;
    playing = false;
    notifyListeners();
  }

  void complete() => onCompleted?.call();
}

Track track(String id) => Track(
  id: id,
  title: 'Track $id',
  artist: 'Artist',
  album: 'Album',
  genre: 'Pop',
  streamUrl: 'https://example.com/$id.mp3',
  durationSeconds: 200,
  colorSeed: 0,
);

void main() {
  late FakeEngine engine;
  late PlayerProvider player;
  late List<String> started;

  setUp(() {
    engine = FakeEngine();
    started = [];
    player = PlayerProvider(engine, onTrackStarted: started.add);
  });

  tearDown(() => player.dispose());

  test('playTrack loads, plays and reports the started track', () async {
    final list = [track('a'), track('b'), track('c')];
    await player.playTrack(list[1], queueTracks: list);
    expect(player.currentTrack?.id, 'b');
    expect(player.isPlaying, isTrue);
    expect(started, ['b']);
    expect(player.queue.length, 3);
  });

  test('togglePlay pauses and resumes', () async {
    await player.playTrack(track('a'));
    await player.togglePlay();
    expect(player.isPlaying, isFalse);
    await player.togglePlay();
    expect(player.isPlaying, isTrue);
  });

  test('next/previous move through the queue', () async {
    final list = [track('a'), track('b'), track('c')];
    await player.playTrack(list[0], queueTracks: list);
    await player.next();
    expect(player.currentTrack?.id, 'b');
    await player.previous();
    expect(player.currentTrack?.id, 'a');
  });

  test('previous restarts the track when past 3 seconds', () async {
    final list = [track('a'), track('b')];
    await player.playTrack(list[1], queueTracks: list);
    engine.pos = const Duration(seconds: 30);
    await player.previous();
    expect(player.currentTrack?.id, 'b');
    expect(engine.pos, Duration.zero);
  });

  test('auto-advance on completion, repeat-one replays', () async {
    final list = [track('a'), track('b')];
    await player.playTrack(list[0], queueTracks: list);
    engine.complete();
    await Future<void>.delayed(Duration.zero);
    expect(player.currentTrack?.id, 'b');

    player.cycleRepeat(); // all
    player.cycleRepeat(); // one
    expect(player.repeatMode, QueueRepeatMode.one);
    engine.complete();
    await Future<void>.delayed(Duration.zero);
    expect(player.currentTrack?.id, 'b');
  });

  test('completion at queue end with repeat off stops advancing', () async {
    final list = [track('a')];
    await player.playTrack(list[0], queueTracks: list);
    engine.complete();
    await Future<void>.delayed(Duration.zero);
    expect(player.currentTrack?.id, 'a');
    expect(started, ['a']);
  });

  test('shuffle toggle keeps current track', () async {
    final list = [for (var i = 0; i < 8; i++) track('t$i')];
    await player.playTrack(list[3], queueTracks: list);
    player.toggleShuffle();
    expect(player.shuffle, isTrue);
    expect(player.currentTrack?.id, 't3');
    player.toggleShuffle();
    expect(player.shuffle, isFalse);
    expect(player.currentTrack?.id, 't3');
  });

  test('speed and volume clamp and reach the engine', () async {
    await player.playTrack(track('a'));
    await player.setSpeed(1.5);
    expect(engine.speed, 1.5);
    await player.setSpeed(9);
    expect(player.speed, 2.0);
    await player.setVolume(0.25);
    expect(engine.volume, 0.25);
    await player.setVolume(-1);
    expect(player.volume, 0.0);
  });

  test('stream failure surfaces an error and bumps the serial', () async {
    engine.failNextLoad = true;
    await player.playTrack(track('a'));
    expect(player.hasError, isTrue);
    expect(player.errorMessage, contains('Could not stream'));
    expect(player.errorSerial, 1);
    player.clearError();
    expect(player.errorMessage, isNull);
  });

  test('queue editing: jump, remove current, clear', () async {
    final list = [track('a'), track('b'), track('c')];
    await player.playTrack(list[0], queueTracks: list);
    await player.jumpToQueueIndex(2);
    expect(player.currentTrack?.id, 'c');

    await player.removeFromQueue(2);
    expect(player.currentTrack?.id, 'b');

    await player.clearQueue();
    expect(player.hasTrack, isFalse);
    expect(engine.loaded, isNull);
  });

  test('sleep timer sets, reports remaining and cancels', () async {
    await player.playTrack(track('a'));
    player.setSleepTimer(30);
    expect(player.sleepTimerActive, isTrue);
    expect(player.sleepRemaining!.inMinutes, greaterThan(28));
    player.setSleepTimer(0);
    expect(player.sleepTimerActive, isFalse);
    expect(player.sleepRemaining, isNull);
  });

  test('progress reflects engine position', () async {
    await player.playTrack(track('a'));
    engine.pos = const Duration(seconds: 50);
    expect(player.progress, closeTo(0.25, 0.001));
    expect(player.duration, const Duration(seconds: 200));
  });
}
