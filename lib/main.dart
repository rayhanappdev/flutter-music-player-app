import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/library_provider.dart';
import 'providers/player_provider.dart';
import 'providers/settings_provider.dart';
import 'services/audio_player_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final storage = StorageService();
  final settingsProvider = SettingsProvider(storage);
  final libraryProvider = LibraryProvider(storage);
  await settingsProvider.load();
  await libraryProvider.load();

  final playerProvider =
      PlayerProvider(
        VideoPlayerAudioEngine(),
        onTrackStarted: libraryProvider.recordPlayed,
      )..applyDefaults(
        speed: settingsProvider.defaultSpeed,
        volume: settingsProvider.volume,
      );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: libraryProvider),
        ChangeNotifierProvider.value(value: playerProvider),
      ],
      child: const ShurBdApp(),
    ),
  );
}
