import 'package:flutter_music_player_app/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatDuration', () {
    test('minutes and seconds', () {
      expect(formatDuration(Duration.zero), '0:00');
      expect(formatDuration(const Duration(seconds: 65)), '1:05');
      expect(formatDuration(const Duration(minutes: 6, seconds: 12)), '6:12');
    });

    test('hours above sixty minutes', () {
      expect(
        formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });

    test('negative clamps to zero', () {
      expect(formatDuration(const Duration(seconds: -5)), '0:00');
    });
  });

  test('formatTotalTime', () {
    expect(formatTotalTime(const Duration(minutes: 42)), '42 min');
    expect(formatTotalTime(const Duration(hours: 2)), '2 h');
    expect(
      formatTotalTime(const Duration(hours: 1, minutes: 24)),
      '1 h 24 min',
    );
  });

  test('formatTrackCount and formatSpeed', () {
    expect(formatTrackCount(1), '1 track');
    expect(formatTrackCount(16), '16 tracks');
    expect(formatSpeed(1), '1x');
    expect(formatSpeed(0.75), '0.75x');
    expect(formatSpeed(1.5), '1.5x');
    expect(formatSpeed(2), '2x');
  });

  test('greetingForHour covers the day', () {
    expect(greetingForHour(2), 'Good night');
    expect(greetingForHour(9), 'Good morning');
    expect(greetingForHour(14), 'Good afternoon');
    expect(greetingForHour(19), 'Good evening');
    expect(greetingForHour(23), 'Good night');
  });

  test('clampSeek stays inside the track', () {
    const total = Duration(minutes: 5);
    expect(clampSeek(const Duration(seconds: -1), total), Duration.zero);
    expect(clampSeek(const Duration(minutes: 9), total), total);
    expect(
      clampSeek(const Duration(minutes: 2), total),
      const Duration(minutes: 2),
    );
  });
}
