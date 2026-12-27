import 'dart:io';

import 'package:flutter_music_player_app/providers/library_provider.dart';
import 'package:flutter_music_player_app/providers/settings_provider.dart';
import 'package:flutter_music_player_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory dir;
  late StorageService storage;
  late LibraryProvider library;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('shurbd_library_');
    storage = StorageService(overrideDir: dir);
    library = LibraryProvider(storage);
    await library.load();
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('starts empty with the full catalogue', () {
    expect(library.loaded, isTrue);
    expect(library.totalTracks, 16);
    expect(library.favourites, isEmpty);
    expect(library.playlists, isEmpty);
    expect(library.recentlyPlayed, isEmpty);
    expect(library.genreCount, greaterThan(3));
    expect(library.totalDuration.inMinutes, greaterThan(60));
  });

  test('favourites toggle and persist across reload', () async {
    await library.toggleFavourite('demo-03');
    await library.toggleFavourite('demo-01');
    expect(library.favouriteCount, 2);
    expect(library.isFavourite('demo-03'), isTrue);

    final reloaded = LibraryProvider(storage);
    await reloaded.load();
    expect(reloaded.favouriteIds, {'demo-03', 'demo-01'});

    await library.toggleFavourite('demo-03');
    expect(library.isFavourite('demo-03'), isFalse);
  });

  test('playlists: create, add (no dupes), rename, remove, delete', () async {
    final playlist = await library.createPlaylist('Evening Adda');
    expect(await library.addToPlaylist(playlist.id, 'demo-01'), isTrue);
    expect(await library.addToPlaylist(playlist.id, 'demo-01'), isFalse);
    expect(await library.addToPlaylist(playlist.id, 'demo-02'), isTrue);
    expect(library.playlistTracks(playlist), hasLength(2));

    await library.renamePlaylist(playlist.id, 'Night Adda');
    expect(library.playlistById(playlist.id)?.name, 'Night Adda');

    await library.removeFromPlaylist(playlist.id, 'demo-01');
    expect(library.playlistTracks(playlist), hasLength(1));

    final reloaded = LibraryProvider(storage);
    await reloaded.load();
    expect(reloaded.playlists.single.name, 'Night Adda');
    expect(reloaded.playlists.single.trackIds, ['demo-02']);

    await library.deletePlaylist(playlist.id);
    expect(library.playlists, isEmpty);
  });

  test('blank playlist name falls back to a default', () async {
    final playlist = await library.createPlaylist('   ');
    expect(playlist.name, 'My Playlist');
  });

  test('recently played is most-recent-first, deduped and capped', () async {
    await library.recordPlayed('demo-01');
    await library.recordPlayed('demo-02');
    await library.recordPlayed('demo-01');
    expect(library.recentlyPlayed.map((t) => t.id).toList(), [
      'demo-01',
      'demo-02',
    ]);
    await library.clearHistory();
    expect(library.recentlyPlayed, isEmpty);
  });

  test('search and genre filter', () {
    expect(library.search('dhaka'), isNotEmpty);
    expect(library.search('zzzz-no-match'), isEmpty);
    final folk = library.byGenre('Folk Fusion');
    expect(folk, isNotEmpty);
    expect(folk.every((t) => t.genre == 'Folk Fusion'), isTrue);
    expect(library.byGenre(null), hasLength(16));
  });

  test('settings provider persists theme/speed/volume', () async {
    final settings = SettingsProvider(storage);
    await settings.load();
    expect(settings.themeMode, ThemeMode.system);

    await settings.setThemeMode(ThemeMode.dark);
    await settings.setDefaultSpeed(1.5);
    await settings.setVolume(0.3);

    final reloaded = SettingsProvider(storage);
    await reloaded.load();
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.defaultSpeed, 1.5);
    expect(reloaded.volume, 0.3);
  });

  test('corrupt storage file loads as a fresh library', () async {
    File('${dir.path}/shurbd_library.json').writeAsStringSync('not json{{{');
    final fresh = LibraryProvider(storage);
    await fresh.load();
    expect(fresh.loaded, isTrue);
    expect(fresh.favourites, isEmpty);
  });
}
