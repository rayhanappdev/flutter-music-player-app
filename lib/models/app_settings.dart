/// Persisted user preferences: theme, default playback speed and volume.
class AppSettings {
  const AppSettings({
    this.themeModeIndex = 0, // 0 system, 1 light, 2 dark
    this.defaultSpeed = 1.0,
    this.volume = 1.0,
  });

  final int themeModeIndex;
  final double defaultSpeed;
  final double volume;

  AppSettings copyWith({
    int? themeModeIndex,
    double? defaultSpeed,
    double? volume,
  }) {
    return AppSettings(
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      defaultSpeed: defaultSpeed ?? this.defaultSpeed,
      volume: volume ?? this.volume,
    );
  }

  Map<String, dynamic> toJson() => {
    'themeModeIndex': themeModeIndex,
    'defaultSpeed': defaultSpeed,
    'volume': volume,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    themeModeIndex: ((json['themeModeIndex'] as num?)?.toInt() ?? 0).clamp(
      0,
      2,
    ),
    defaultSpeed: ((json['defaultSpeed'] as num?)?.toDouble() ?? 1.0).clamp(
      0.5,
      2.0,
    ),
    volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
  );
}
