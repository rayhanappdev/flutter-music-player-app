import 'dart:math';

import 'package:flutter_music_player_app/models/playback_queue.dart';
import 'package:flutter_music_player_app/models/track.dart';
import 'package:flutter_test/flutter_test.dart';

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

List<Track> tracks(int n) => [for (var i = 0; i < n; i++) track('t$i')];

void main() {
  group('PlaybackQueue basics', () {
    test('setQueue points at start index and clamps it', () {
      final q = PlaybackQueue()..setQueue(tracks(4), startIndex: 99);
      expect(q.current?.id, 't3');
      expect(q.length, 4);
    });

    test('empty queue has no current and next/previous are null', () {
      final q = PlaybackQueue()..setQueue(const []);
      expect(q.current, isNull);
      expect(q.next(), isNull);
      expect(q.previous(), isNull);
      expect(q.hasNext, isFalse);
    });

    test('next walks forward and stops at the end with repeat off', () {
      final q = PlaybackQueue()..setQueue(tracks(3));
      expect(q.next()?.id, 't1');
      expect(q.next()?.id, 't2');
      expect(q.next(), isNull);
      expect(q.current?.id, 't2');
    });

    test('previous walks back and stays on first with repeat off', () {
      final q = PlaybackQueue()..setQueue(tracks(3), startIndex: 1);
      expect(q.previous()?.id, 't0');
      expect(q.previous()?.id, 't0');
    });

    test('jumpTo rejects out-of-range indexes', () {
      final q = PlaybackQueue()..setQueue(tracks(3));
      expect(q.jumpTo(2)?.id, 't2');
      expect(q.jumpTo(5), isNull);
      expect(q.current?.id, 't2');
    });
  });

  group('repeat modes', () {
    test('repeat all wraps next and previous', () {
      final q = PlaybackQueue()
        ..setQueue(tracks(3), startIndex: 2)
        ..repeatMode = QueueRepeatMode.all;
      expect(q.next()?.id, 't0');
      expect(q.previous()?.id, 't2');
      expect(q.hasNext, isTrue);
      expect(q.hasPrevious, isTrue);
    });

    test('repeat one replays on auto-advance but manual next moves on', () {
      final q = PlaybackQueue()
        ..setQueue(tracks(3), startIndex: 1)
        ..repeatMode = QueueRepeatMode.one;
      expect(q.next(auto: true)?.id, 't1');
      expect(q.next()?.id, 't2');
    });

    test('repeat mode cycles off -> all -> one -> off', () {
      expect(QueueRepeatMode.off.next, QueueRepeatMode.all);
      expect(QueueRepeatMode.all.next, QueueRepeatMode.one);
      expect(QueueRepeatMode.one.next, QueueRepeatMode.off);
    });
  });

  group('shuffle', () {
    test('enabling shuffle keeps the current track playing', () {
      final q = PlaybackQueue(random: Random(42))
        ..setQueue(tracks(10), startIndex: 4);
      q.setShuffle(true);
      expect(q.shuffle, isTrue);
      expect(q.current?.id, 't4');
      expect(q.tracks.map((t) => t.id).toSet(), hasLength(10));
    });

    test('disabling shuffle restores original order around current', () {
      final q = PlaybackQueue(random: Random(7))
        ..setQueue(tracks(10), startIndex: 4);
      q.setShuffle(true);
      q.next();
      final playing = q.current?.id;
      q.setShuffle(false);
      expect(q.shuffle, isFalse);
      expect(q.current?.id, playing);
      expect(q.tracks.map((t) => t.id).toList(), [
        for (var i = 0; i < 10; i++) 't$i',
      ]);
    });
  });

  group('queue editing', () {
    test('playNext inserts after current, add appends', () {
      final q = PlaybackQueue()..setQueue(tracks(3), startIndex: 0);
      q.playNext(track('x'));
      q.add(track('y'));
      expect(q.tracks.map((t) => t.id).toList(), ['t0', 'x', 't1', 't2', 'y']);
      expect(q.next()?.id, 'x');
    });

    test('removeAt before current shifts index, keeps current track', () {
      final q = PlaybackQueue()..setQueue(tracks(4), startIndex: 2);
      expect(q.removeAt(0), isFalse);
      expect(q.current?.id, 't2');
      expect(q.currentIndex, 1);
    });

    test('removeAt current reports true and lands on the next track', () {
      final q = PlaybackQueue()..setQueue(tracks(3), startIndex: 1);
      expect(q.removeAt(1), isTrue);
      expect(q.current?.id, 't2');
    });

    test('removing the last track empties the queue', () {
      final q = PlaybackQueue()..setQueue(tracks(1));
      expect(q.removeAt(0), isTrue);
      expect(q.isEmpty, isTrue);
      expect(q.current, isNull);
    });

    test('clear resets everything', () {
      final q = PlaybackQueue()
        ..setQueue(tracks(3), startIndex: 1)
        ..setShuffle(true);
      q.clear();
      expect(q.isEmpty, isTrue);
      expect(q.shuffle, isFalse);
      expect(q.currentIndex, -1);
    });
  });
}
