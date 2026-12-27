import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/storage_service.dart';

/// Theme / default speed / volume, persisted via [StorageService].
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;
  double get defaultSpeed => _settings.defaultSpeed;
  double get volume => _settings.volume;

  ThemeMode get themeMode => switch (_settings.themeModeIndex) {
    1 => ThemeMode.light,
    2 => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Future<void> load() async {
    _settings = await _storage.loadSettings();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final index = switch (mode) {
      ThemeMode.light => 1,
      ThemeMode.dark => 2,
      ThemeMode.system => 0,
    };
    _settings = _settings.copyWith(themeModeIndex: index);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setDefaultSpeed(double speed) async {
    _settings = _settings.copyWith(defaultSpeed: speed.clamp(0.5, 2.0));
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setVolume(double volume) async {
    _settings = _settings.copyWith(volume: volume.clamp(0.0, 1.0));
    notifyListeners();
    await _storage.saveSettings(_settings);
  }
}
