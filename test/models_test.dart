import 'package:flutter_music_player_app/models/app_settings.dart';
import 'package:flutter_music_player_app/models/library_state.dart';
import 'package:flutter_music_player_app/models/playlist.dart';
import 'package:flutter_music_player_app/models/track.dart';
import 'package:flutter_music_player_app/services/catalogue_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Track', () {
    const track = Track(
      id: 'demo-01',
      title: 'Borsha Bikel (Demo)',
      artist: 'Shur Demo Ensemble',
      album: 'Megh Brishti Sessions',
      genre: 'Folk Fusion',
      streamUrl:
          'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      durationSeconds: 372,
      colorSeed: 3,
      plays: 100,
    );

    test('JSON round-trip preserves every field', () {
      final restored = Track.fromJson(track.toJson());
      expect(restored.id, track.id);
      expect(restored.title, track.title);
      expect(restored.artist, track.artist);
      expect(restored.album, track.album);
      expect(restored.genre, track.genre);
      expect(restored.streamUrl, track.streamUrl);
      expect(restored.durationSeconds, 372);
      expect(restored.colorSeed, 3);
      expect(restored.plays, 100);
    });

    test('fromJson tolerates missing fields', () {
      final restored = Track.fromJson(const {});
      expect(restored.title, 'Untitled');
      expect(restored.durationSeconds, 0);
    });

    test('matches searches title/artist/album/genre, multi-word', () {
      expect(track.matches('borsha'), isTrue);
      expect(track.matches('SHUR demo'), isTrue);
      expect(track.matches('megh folk'), isTrue);
      expect(track.matches('rock'), isFalse);
      expect(track.matches(''), isTrue);
    });

    test('equality is by id', () {
      expect(track, track.copyWith(plays: 999));
      expect(track.hashCode, track.copyWith(plays: 1).hashCode);
    });
  });

  group('Playlist', () {
    test('add/remove/rename with duplicate protection', () {
      final p = Playlist(id: 'p1', name: 'Adda');
      expect(p.add('a'), isTrue);
      expect(p.add('a'), isFalse);
      expect(p.add('b'), isTrue);
      expect(p.length, 2);
      expect(p.remove('a'), isTrue);
      expect(p.remove('a'), isFalse);
      p.rename('  Evening Adda  ');
      expect(p.name, 'Evening Adda');
    });

    test('JSON round-trip', () {
      final p = Playlist(id: 'p1', name: 'Adda', trackIds: ['a', 'b']);
      final restored = Playlist.fromJson(p.toJson());
      expect(restored.id, 'p1');
      expect(restored.name, 'Adda');
      expect(restored.trackIds, ['a', 'b']);
    });
  });

  group('LibraryState + AppSettings', () {
    test('library JSON round-trip', () {
      final state = LibraryState(
        favouriteIds: {'a', 'b'},
        playlists: [
          Playlist(id: 'p1', name: 'X', trackIds: ['a']),
        ],
        recentlyPlayedIds: ['b', 'a'],
      );
      final restored = LibraryState.fromJson(state.toJson());
      expect(restored.favouriteIds, {'a', 'b'});
      expect(restored.playlists.single.trackIds, ['a']);
      expect(restored.recentlyPlayedIds, ['b', 'a']);
    });

    test('settings JSON round-trip and clamping', () {
      const settings = AppSettings(
        themeModeIndex: 2,
        defaultSpeed: 1.5,
        volume: 0.4,
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.themeModeIndex, 2);
      expect(restored.defaultSpeed, 1.5);
      expect(restored.volume, 0.4);

      final wild = AppSettings.fromJson(const {
        'themeModeIndex': 99,
        'defaultSpeed': 10,
        'volume': -1,
      });
      expect(wild.themeModeIndex, 2);
      expect(wild.defaultSpeed, 2.0);
      expect(wild.volume, 0.0);
    });
  });

  group('CatalogueService', () {
    test('has 16 unique demo tracks with SoundHelix streams', () {
      expect(CatalogueService.tracks, hasLength(16));
      expect(CatalogueService.tracks.map((t) => t.id).toSet(), hasLength(16));
      for (final t in CatalogueService.tracks) {
        expect(t.streamUrl, startsWith('https://www.soundhelix.com/'));
        expect(t.title, contains('(Demo)'));
        expect(t.durationSeconds, greaterThan(0));
      }
    });

    test('genres are distinct and featured is most-played first', () {
      expect(
        CatalogueService.genres.toSet(),
        hasLength(CatalogueService.genres.length),
      );
      final featured = CatalogueService.featured;
      for (var i = 1; i < featured.length; i++) {
        expect(featured[i - 1].plays, greaterThanOrEqualTo(featured[i].plays));
      }
      expect(CatalogueService.byId('demo-01')?.id, 'demo-01');
      expect(CatalogueService.byId('nope'), isNull);
    });
  });
}
