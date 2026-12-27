import 'package:material_ui/material_ui.dart';

import '../models/library_state.dart';
import '../models/playlist.dart';
import '../models/track.dart';
import '../services/catalogue_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

/// Catalogue + the user's library: favourites, playlists, recently played.
/// Every mutation persists through [StorageService].
class LibraryProvider extends ChangeNotifier {
  LibraryProvider(this._storage, {List<Track>? catalogue})
    : _catalogue = catalogue ?? CatalogueService.tracks;

  final StorageService _storage;
  final List<Track> _catalogue;
  LibraryState _state = LibraryState();
  bool _loaded = false;

  bool get loaded => _loaded;
  List<Track> get catalogue => List.unmodifiable(_catalogue);
  List<Playlist> get playlists => List.unmodifiable(_state.playlists);
  Set<String> get favouriteIds => Set.unmodifiable(_state.favouriteIds);

  List<String> get genres {
    final seen = <String>{};
    return [
      for (final t in _catalogue)
        if (seen.add(t.genre)) t.genre,
    ];
  }

  Future<void> load() async {
    _state = await _storage.loadLibrary();
    // Drop ids that no longer exist in the catalogue.
    final known = _catalogue.map((t) => t.id).toSet();
    _state.favouriteIds.removeWhere((id) => !known.contains(id));
    _state.recentlyPlayedIds.removeWhere((id) => !known.contains(id));
    for (final p in _state.playlists) {
      p.trackIds.removeWhere((id) => !known.contains(id));
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() => _storage.saveLibrary(_state);

  Track? trackById(String id) {
    for (final t in _catalogue) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<Track> tracksForIds(List<String> ids) => [
    for (final id in ids)
      if (trackById(id) != null) trackById(id)!,
  ];

  List<Track> get featured =>
      List.of(_catalogue)..sort((a, b) => b.plays.compareTo(a.plays));

  List<Track> byGenre(String? genre) => genre == null
      ? catalogue
      : _catalogue.where((t) => t.genre == genre).toList();

  List<Track> search(String query) =>
      _catalogue.where((t) => t.matches(query)).toList();

  // --- Favourites -------------------------------------------------------

  bool isFavourite(String trackId) => _state.favouriteIds.contains(trackId);

  List<Track> get favourites => tracksForIds(_state.favouriteIds.toList());

  Future<void> toggleFavourite(String trackId) async {
    if (!_state.favouriteIds.remove(trackId)) {
      _state.favouriteIds.add(trackId);
    }
    notifyListeners();
    await _persist();
  }

  // --- Recently played --------------------------------------------------

  List<Track> get recentlyPlayed => tracksForIds(_state.recentlyPlayedIds);

  Future<void> recordPlayed(String trackId) async {
    _state.recentlyPlayedIds
      ..remove(trackId)
      ..insert(0, trackId);
    if (_state.recentlyPlayedIds.length > AppConstants.maxRecentlyPlayed) {
      _state.recentlyPlayedIds.removeRange(
        AppConstants.maxRecentlyPlayed,
        _state.recentlyPlayedIds.length,
      );
    }
    notifyListeners();
    await _persist();
  }

  Future<void> clearHistory() async {
    _state.recentlyPlayedIds.clear();
    notifyListeners();
    await _persist();
  }

  // --- Playlists --------------------------------------------------------

  Playlist? playlistById(String id) {
    for (final p in _state.playlists) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Track> playlistTracks(Playlist playlist) =>
      tracksForIds(playlist.trackIds);

  Future<Playlist> createPlaylist(String name) async {
    final playlist = Playlist(
      id: 'pl-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'My Playlist' : name.trim(),
    );
    _state.playlists.add(playlist);
    notifyListeners();
    await _persist();
    return playlist;
  }

  Future<void> renamePlaylist(String id, String name) async {
    final playlist = playlistById(id);
    if (playlist == null || name.trim().isEmpty) return;
    playlist.rename(name);
    notifyListeners();
    await _persist();
  }

  Future<void> deletePlaylist(String id) async {
    _state.playlists.removeWhere((p) => p.id == id);
    notifyListeners();
    await _persist();
  }

  /// Returns true if the track was added (false = already in playlist).
  Future<bool> addToPlaylist(String playlistId, String trackId) async {
    final playlist = playlistById(playlistId);
    if (playlist == null) return false;
    final added = playlist.add(trackId);
    if (added) {
      notifyListeners();
      await _persist();
    }
    return added;
  }

  Future<void> removeFromPlaylist(String playlistId, String trackId) async {
    final playlist = playlistById(playlistId);
    if (playlist == null) return;
    if (playlist.remove(trackId)) {
      notifyListeners();
      await _persist();
    }
  }

  // --- Stats ------------------------------------------------------------

  int get totalTracks => _catalogue.length;
  int get favouriteCount => _state.favouriteIds.length;
  int get playlistCount => _state.playlists.length;
  int get genreCount => genres.length;

  Duration get totalDuration => Duration(
    seconds: _catalogue.fold(0, (sum, t) => sum + t.durationSeconds),
  );
}
