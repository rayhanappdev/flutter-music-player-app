import 'dart:io';

import 'package:flutter_music_player_app/app.dart';
import 'package:flutter_music_player_app/providers/library_provider.dart';
import 'package:flutter_music_player_app/providers/player_provider.dart';
import 'package:flutter_music_player_app/providers/settings_provider.dart';
import 'package:flutter_music_player_app/services/audio_engine.dart';
import 'package:flutter_music_player_app/services/storage_service.dart';
import 'package:flutter_music_player_app/models/track.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Minimal engine so the widget tree never touches platform plugins.
class _IdleEngine extends AudioEngine {
  @override
  bool get isInitialized => false;
  @override
  bool get isPlaying => false;
  @override
  bool get isBuffering => false;
  @override
  bool get hasError => false;
  @override
  String? get errorDescription => null;
  @override
  Duration get position => Duration.zero;
  @override
  Duration get duration => Duration.zero;

  @override
  Future<void> load(
    Track track, {
    double speed = 1.0,
    double volume = 1.0,
    bool autoplay = true,
  }) async {}
  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> seekTo(Duration target) async {}
  @override
  Future<void> setSpeed(double speed) async {}
  @override
  Future<void> setVolume(double volume) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  testWidgets('app boots to home with catalogue and bottom nav', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('shurbd_widget_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final storage = StorageService(overrideDir: dir);
    final settings = SettingsProvider(storage);
    final library = LibraryProvider(storage);
    final player = PlayerProvider(_IdleEngine());
    await tester.runAsync(() async {
      await settings.load();
      await library.load();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: library),
          ChangeNotifierProvider.value(value: player),
        ],
        child: const ShurBdApp(),
      ),
    );
    await tester.pump();

    expect(find.text('ShurBD'), findsWidgets);
    expect(find.text('Featured'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('Playlists'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    // No mini player until a track is loaded.
    expect(find.text('Now playing'), findsNothing);

    // Search tab opens with its search field.
    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(find.textContaining('Search title'), findsOneWidget);

    // Favourites tab shows its empty state.
    await tester.tap(find.text('Favourites'));
    await tester.pump();
    expect(find.text('No favourites yet'), findsOneWidget);
  });
}
