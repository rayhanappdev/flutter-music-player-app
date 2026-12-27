import 'dart:math';

import 'track.dart';

/// Repeat behaviour for the queue.
enum QueueRepeatMode { off, all, one }

extension QueueRepeatModeCycle on QueueRepeatMode {
  /// off -> all -> one -> off, the order the player button cycles.
  QueueRepeatMode get next => switch (this) {
    QueueRepeatMode.off => QueueRepeatMode.all,
    QueueRepeatMode.all => QueueRepeatMode.one,
    QueueRepeatMode.one => QueueRepeatMode.off,
  };
}

/// Pure-Dart playback queue: ordering, shuffle, repeat, next/previous.
///
/// No Flutter or plugin imports, so every rule is unit-testable:
/// - shuffle keeps the current track playing and shuffles the rest;
///   un-shuffling restores the original order around the current track.
/// - repeat-one replays the current track on auto-advance only; a manual
///   "next" still moves on.
/// - repeat-all wraps at both ends; repeat-off stops at the end.
class PlaybackQueue {
  PlaybackQueue({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<Track> _tracks = const [];
  List<Track> _originalOrder = const [];
  int _currentIndex = -1;
  bool _shuffle = false;
  QueueRepeatMode repeatMode = QueueRepeatMode.off;

  List<Track> get tracks => List.unmodifiable(_tracks);
  int get currentIndex => _currentIndex;
  bool get shuffle => _shuffle;
  bool get isEmpty => _tracks.isEmpty;
  int get length => _tracks.length;

  Track? get current => (_currentIndex >= 0 && _currentIndex < _tracks.length)
      ? _tracks[_currentIndex]
      : null;

  bool get hasNext =>
      _tracks.isNotEmpty &&
      (_currentIndex < _tracks.length - 1 || repeatMode == QueueRepeatMode.all);

  bool get hasPrevious =>
      _tracks.isNotEmpty &&
      (_currentIndex > 0 || repeatMode == QueueRepeatMode.all);

  /// Replaces the queue and points at [startIndex] (clamped).
  /// Shuffle state resets; repeat mode is kept.
  void setQueue(List<Track> tracks, {int startIndex = 0}) {
    _tracks = List.of(tracks);
    _originalOrder = List.of(tracks);
    _shuffle = false;
    _currentIndex = _tracks.isEmpty
        ? -1
        : startIndex.clamp(0, _tracks.length - 1);
  }

  void clear() {
    _tracks = const [];
    _originalOrder = const [];
    _currentIndex = -1;
    _shuffle = false;
  }

  /// Jumps to [index]; returns the track there, or null if out of range.
  Track? jumpTo(int index) {
    if (index < 0 || index >= _tracks.length) return null;
    _currentIndex = index;
    return current;
  }

  /// Advances to the next track.
  ///
  /// [auto] is true when the previous track finished by itself: with
  /// repeat-one that replays the current track. Returns null when playback
  /// should stop (end of queue with repeat off).
  Track? next({bool auto = false}) {
    if (_tracks.isEmpty) return null;
    if (auto && repeatMode == QueueRepeatMode.one) return current;
    if (_currentIndex < _tracks.length - 1) {
      _currentIndex++;
      return current;
    }
    if (repeatMode == QueueRepeatMode.all) {
      _currentIndex = 0;
      return current;
    }
    return null;
  }

  /// Goes to the previous track; wraps only with repeat-all, otherwise
  /// stays on the first track.
  Track? previous() {
    if (_tracks.isEmpty) return null;
    if (_currentIndex > 0) {
      _currentIndex--;
    } else if (repeatMode == QueueRepeatMode.all) {
      _currentIndex = _tracks.length - 1;
    }
    return current;
  }

  /// Toggles shuffle. The current track never changes: enabling shuffle
  /// keeps it in place and shuffles everything after/around it; disabling
  /// restores the original order with the current track re-located.
  void setShuffle(bool enabled) {
    if (enabled == _shuffle || _tracks.length < 2) {
      _shuffle = enabled;
      return;
    }
    final playing = current;
    if (enabled) {
      final rest = List<Track>.of(_tracks)..removeAt(_currentIndex);
      rest.shuffle(_random);
      _tracks = [?playing, ...rest];
      _currentIndex = 0;
    } else {
      _tracks = List.of(_originalOrder);
      _currentIndex = playing == null
          ? (_tracks.isEmpty ? -1 : 0)
          : _tracks.indexWhere((t) => t.id == playing.id);
      if (_currentIndex < 0 && _tracks.isNotEmpty) _currentIndex = 0;
    }
    _shuffle = enabled;
  }

  /// Appends [track] to the end of the queue (and the original order).
  void add(Track track) {
    _tracks = [..._tracks, track];
    _originalOrder = [..._originalOrder, track];
    if (_currentIndex < 0) _currentIndex = 0;
  }

  /// Inserts [track] right after the current track ("play next").
  void playNext(Track track) {
    if (_tracks.isEmpty) {
      add(track);
      return;
    }
    _tracks = List.of(_tracks)..insert(_currentIndex + 1, track);
    _originalOrder = List.of(_originalOrder)..add(track);
  }

  /// Removes the track at [index]. Removing the current track keeps the
  /// index on whatever slides into its place (clamped at the end) and
  /// returns true so the caller can load the new current track.
  bool removeAt(int index) {
    if (index < 0 || index >= _tracks.length) return false;
    final removed = _tracks[index];
    final wasCurrent = index == _currentIndex;
    _tracks = List.of(_tracks)..removeAt(index);
    _originalOrder = _originalOrder.where((t) => t.id != removed.id).toList();
    if (_tracks.isEmpty) {
      _currentIndex = -1;
      return true;
    }
    if (index < _currentIndex) _currentIndex--;
    if (_currentIndex >= _tracks.length) _currentIndex = _tracks.length - 1;
    return wasCurrent;
  }
}
