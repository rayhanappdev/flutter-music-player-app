import '../models/track.dart';

/// The bundled demo catalogue.
///
/// Streams are the royalty-free SoundHelix sample MP3s
/// (soundhelix.com/examples/mp3/SoundHelix-Song-N.mp3). Titles, artists and
/// albums are Bengali-flavoured *demo labels* for the UI — they are not
/// real Bengali songs, and the app says so in Settings → About.
class CatalogueService {
  CatalogueService._();

  static String _stream(int n) =>
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-$n.mp3';

  static final List<Track> tracks = [
    Track(
      id: 'demo-01',
      title: 'Borsha Bikel (Demo)',
      artist: 'Shur Demo Ensemble',
      album: 'Megh Brishti Sessions',
      genre: 'Folk Fusion',
      streamUrl: _stream(1),
      durationSeconds: 372,
      colorSeed: 0,
      plays: 48210,
    ),
    Track(
      id: 'demo-02',
      title: 'Nodi R Dhare (Demo)',
      artist: 'Padma Waves',
      album: 'River Songs Vol. 1',
      genre: 'Folk Fusion',
      streamUrl: _stream(2),
      durationSeconds: 425,
      colorSeed: 1,
      plays: 39140,
    ),
    Track(
      id: 'demo-03',
      title: 'Dhaka Nights (Demo)',
      artist: 'City Lights BD',
      album: 'Neon Rickshaw',
      genre: 'Pop',
      streamUrl: _stream(3),
      durationSeconds: 344,
      colorSeed: 2,
      plays: 61880,
    ),
    Track(
      id: 'demo-04',
      title: 'Cha Er Adda (Demo)',
      artist: 'Tong Ghor Trio',
      album: 'Bikel Belar Gaan',
      genre: 'Acoustic',
      streamUrl: _stream(4),
      durationSeconds: 389,
      colorSeed: 3,
      plays: 27450,
    ),
    Track(
      id: 'demo-05',
      title: 'Shondha Tara (Demo)',
      artist: 'Akash Choya',
      album: 'Evening Skies',
      genre: 'Lo-fi',
      streamUrl: _stream(5),
      durationSeconds: 402,
      colorSeed: 4,
      plays: 33920,
    ),
    Track(
      id: 'demo-06',
      title: 'Baul Mon (Demo)',
      artist: 'Ektara Project',
      album: 'Mati R Gaan',
      genre: 'Folk Fusion',
      streamUrl: _stream(6),
      durationSeconds: 358,
      colorSeed: 5,
      plays: 45760,
    ),
    Track(
      id: 'demo-07',
      title: 'Metro Line (Demo)',
      artist: 'Dhaka Metro Club',
      album: 'Uttara to Motijheel',
      genre: 'Electronic',
      streamUrl: _stream(7),
      durationSeconds: 331,
      colorSeed: 6,
      plays: 52930,
    ),
    Track(
      id: 'demo-08',
      title: 'Rabindra Bhabna (Demo)',
      artist: 'Shantiniketan Strings',
      album: 'Classical Fusion BD',
      genre: 'Classical Fusion',
      streamUrl: _stream(8),
      durationSeconds: 441,
      colorSeed: 7,
      plays: 21870,
    ),
    Track(
      id: 'demo-09',
      title: 'Rickshaw Ride (Demo)',
      artist: 'Bell & Pedal',
      album: 'Old Dhaka Grooves',
      genre: 'Jazz Fusion',
      streamUrl: _stream(9),
      durationSeconds: 367,
      colorSeed: 8,
      plays: 30110,
    ),
    Track(
      id: 'demo-10',
      title: 'Monsoon Rock (Demo)',
      artist: 'Bijli Band',
      album: 'Kalboishakhi',
      genre: 'Rock',
      streamUrl: _stream(10),
      durationSeconds: 395,
      colorSeed: 9,
      plays: 57420,
    ),
    Track(
      id: 'demo-11',
      title: 'Haor Er Hawa (Demo)',
      artist: 'Tanguar Collective',
      album: 'Wetland Diaries',
      genre: 'Acoustic',
      streamUrl: _stream(11),
      durationSeconds: 413,
      colorSeed: 10,
      plays: 18960,
    ),
    Track(
      id: 'demo-12',
      title: 'Boishakh Beat (Demo)',
      artist: 'Pohela Crew',
      album: 'New Year Carnival',
      genre: 'Pop',
      streamUrl: _stream(12),
      durationSeconds: 338,
      colorSeed: 11,
      plays: 66480,
    ),
    Track(
      id: 'demo-13',
      title: 'Late Night Lo-fi Dhaka (Demo)',
      artist: 'Farmgate Beats',
      album: 'Midnight Study Tapes',
      genre: 'Lo-fi',
      streamUrl: _stream(13),
      durationSeconds: 376,
      colorSeed: 12,
      plays: 44310,
    ),
    Track(
      id: 'demo-14',
      title: 'Sundarban Echo (Demo)',
      artist: 'Mangrove Sound',
      album: 'Forest Frequencies',
      genre: 'Electronic',
      streamUrl: _stream(14),
      durationSeconds: 428,
      colorSeed: 13,
      plays: 25740,
    ),
    Track(
      id: 'demo-15',
      title: 'Jazz Adda Gulshan (Demo)',
      artist: 'Banani Quartet',
      album: 'Coffee & Chords',
      genre: 'Jazz Fusion',
      streamUrl: _stream(15),
      durationSeconds: 392,
      colorSeed: 14,
      plays: 29680,
    ),
    Track(
      id: 'demo-16',
      title: 'Shesh Bikel (Demo)',
      artist: 'Shur Demo Ensemble',
      album: 'Megh Brishti Sessions',
      genre: 'Classical Fusion',
      streamUrl: _stream(16),
      durationSeconds: 447,
      colorSeed: 15,
      plays: 36590,
    ),
  ];

  /// Distinct genres in catalogue order, for filter chips.
  static List<String> get genres {
    final seen = <String>{};
    return [
      for (final t in tracks)
        if (seen.add(t.genre)) t.genre,
    ];
  }

  static Track? byId(String id) {
    for (final t in tracks) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Most-played tracks first — the home "featured" rail.
  static List<Track> get featured =>
      List.of(tracks)..sort((a, b) => b.plays.compareTo(a.plays));
}
