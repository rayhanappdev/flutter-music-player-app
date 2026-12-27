/// One streamable track in the ShurBD catalogue.
///
/// The bundled catalogue is a demo set: audio streams are royalty-free
/// SoundHelix sample MP3s and the titles/artists are demo labels (see
/// README). [durationSeconds] is the catalogue length shown in lists; the
/// player shows the real streamed duration once loaded.
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.genre,
    required this.streamUrl,
    required this.durationSeconds,
    required this.colorSeed,
    this.year = 2026,
    this.plays = 0,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final String streamUrl;
  final int durationSeconds;

  /// Picks the generated gradient artwork for this track.
  final int colorSeed;
  final int year;

  /// Catalogue play count shown as a popularity hint.
  final int plays;

  Duration get duration => Duration(seconds: durationSeconds);
  Uri get uri => Uri.parse(streamUrl);

  /// Lower-cased haystack for search across title/artist/album/genre.
  String get searchText => '$title $artist $album $genre'.toLowerCase();

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return q.split(RegExp(r'\s+')).every(searchText.contains);
  }

  Track copyWith({int? plays}) => Track(
    id: id,
    title: title,
    artist: artist,
    album: album,
    genre: genre,
    streamUrl: streamUrl,
    durationSeconds: durationSeconds,
    colorSeed: colorSeed,
    year: year,
    plays: plays ?? this.plays,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'album': album,
    'genre': genre,
    'streamUrl': streamUrl,
    'durationSeconds': durationSeconds,
    'colorSeed': colorSeed,
    'year': year,
    'plays': plays,
  };

  factory Track.fromJson(Map<String, dynamic> json) => Track(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'Untitled',
    artist: json['artist'] as String? ?? 'Unknown artist',
    album: json['album'] as String? ?? 'Unknown album',
    genre: json['genre'] as String? ?? 'Music',
    streamUrl: json['streamUrl'] as String? ?? '',
    durationSeconds: json['durationSeconds'] as int? ?? 0,
    colorSeed: json['colorSeed'] as int? ?? 0,
    year: json['year'] as int? ?? 2026,
    plays: json['plays'] as int? ?? 0,
  );

  @override
  bool operator ==(Object other) => other is Track && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Track($id, $title)';
}
