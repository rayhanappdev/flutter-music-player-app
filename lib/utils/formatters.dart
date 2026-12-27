/// Small, pure formatting helpers (unit-tested).
library;

/// `m:ss` for durations under an hour, `h:mm:ss` above it.
/// Negative durations clamp to `0:00`.
String formatDuration(Duration duration) {
  final total = duration.isNegative ? 0 : duration.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  final ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    final mm = minutes.toString().padLeft(2, '0');
    return '$hours:$mm:$ss';
  }
  return '$minutes:$ss';
}

/// Human total for a library, e.g. `1 h 24 min` or `42 min`.
String formatTotalTime(Duration duration) {
  final minutes = duration.inMinutes;
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}

/// `1 track` / `16 tracks`.
String formatTrackCount(int count) => count == 1 ? '1 track' : '$count tracks';

/// Speed label: `1x`, `0.75x`, `1.5x`.
String formatSpeed(double speed) {
  final text = speed == speed.roundToDouble()
      ? speed.toInt().toString()
      : speed.toString();
  return '${text}x';
}

/// Time-of-day greeting for the home header.
String greetingForHour(int hour) {
  if (hour < 5) return 'Good night';
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  if (hour < 21) return 'Good evening';
  return 'Good night';
}

/// Clamps a seek target into `[0, duration]`.
Duration clampSeek(Duration target, Duration duration) {
  if (target.isNegative) return Duration.zero;
  if (duration > Duration.zero && target > duration) return duration;
  return target;
}
