import 'playlist.dart';

/// Everything the user builds up: favourites, playlists, recently played.
/// Persisted as one JSON document by the storage service.
class LibraryState {
  LibraryState({
    Set<String>? favouriteIds,
    List<Playlist>? playlists,
    List<String>? recentlyPlayedIds,
  }) : favouriteIds = favouriteIds ?? <String>{},
       playlists = playlists ?? <Playlist>[],
       recentlyPlayedIds = recentlyPlayedIds ?? <String>[];

  final Set<String> favouriteIds;
  final List<Playlist> playlists;

  /// Most recent first, de-duplicated, capped by the provider.
  final List<String> recentlyPlayedIds;

  Map<String, dynamic> toJson() => {
    'favouriteIds': favouriteIds.toList(),
    'playlists': playlists.map((p) => p.toJson()).toList(),
    'recentlyPlayedIds': recentlyPlayedIds,
  };

  factory LibraryState.fromJson(Map<String, dynamic> json) => LibraryState(
    favouriteIds: (json['favouriteIds'] as List? ?? const [])
        .whereType<String>()
        .toSet(),
    playlists: (json['playlists'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Playlist.fromJson)
        .toList(),
    recentlyPlayedIds: (json['recentlyPlayedIds'] as List? ?? const [])
        .whereType<String>()
        .toList(),
  );
}
