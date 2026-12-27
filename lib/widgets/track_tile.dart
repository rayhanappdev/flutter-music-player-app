import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../utils/formatters.dart';
import 'equalizer_bars.dart';
import 'track_actions.dart';
import 'track_artwork.dart';

/// One track row: artwork, title/artist, duration, favourite + menu.
/// Highlights with animated equalizer bars while it is the playing track.
class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.queueTracks,
    this.trailing,
    this.onTap,
  });

  final Track track;

  /// The list this track should play inside when tapped.
  final List<Track> queueTracks;

  /// Overrides the default favourite/menu trailing cluster.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final library = context.watch<LibraryProvider>();
    final isCurrent = player.currentTrack?.id == track.id;
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: TrackArtwork(track: track, size: 54),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
          color: isCurrent ? scheme.primary : null,
        ),
      ),
      subtitle: Text(
        '${track.artist} • ${track.genre}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing:
          trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCurrent)
                EqualizerBars(playing: player.isPlaying)
              else
                Text(
                  formatDuration(track.duration),
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              IconButton(
                icon: Icon(
                  library.isFavourite(track.id)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: library.isFavourite(track.id)
                      ? scheme.error
                      : scheme.onSurfaceVariant,
                ),
                onPressed: () => library.toggleFavourite(track.id),
              ),
              TrackMenuButton(track: track),
            ],
          ),
      onTap:
          onTap ??
          () {
            if (isCurrent) {
              player.togglePlay();
            } else {
              player.playTrack(track, queueTracks: queueTracks);
            }
          },
    );
  }
}
