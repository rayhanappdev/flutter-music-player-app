/// A user playlist: an ordered list of track ids.
class Playlist {
  Playlist({
    required this.id,
    required this.name,
    List<String>? trackIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : trackIds = trackIds ?? <String>[],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String name;
  final List<String> trackIds;
  final DateTime createdAt;
  DateTime updatedAt;

  int get length => trackIds.length;
  bool get isEmpty => trackIds.isEmpty;
  bool contains(String trackId) => trackIds.contains(trackId);

  /// Adds [trackId]; returns false if it was already present.
  bool add(String trackId) {
    if (trackIds.contains(trackId)) return false;
    trackIds.add(trackId);
    updatedAt = DateTime.now();
    return true;
  }

  /// Removes [trackId]; returns false if it was not present.
  bool remove(String trackId) {
    final removed = trackIds.remove(trackId);
    if (removed) updatedAt = DateTime.now();
    return removed;
  }

  void rename(String newName) {
    name = newName.trim();
    updatedAt = DateTime.now();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'trackIds': trackIds,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? 'Untitled playlist',
    trackIds: (json['trackIds'] as List? ?? const [])
        .whereType<String>()
        .toList(),
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
  );
}
