import 'package:material_ui/material_ui.dart';

import '../models/playlist.dart';
import '../models/track.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'track_artwork.dart';

/// Playlist summary card with a 2x2 artwork collage (or gradient fallback).
class PlaylistCard extends StatelessWidget {
  const PlaylistCard({
    super.key,
    required this.playlist,
    required this.tracks,
    required this.onTap,
    this.onLongPress,
  });

  final Playlist playlist;
  final List<Track> tracks;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final total = Duration(
      seconds: tracks.fold(0, (sum, t) => sum + t.durationSeconds),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _collage(context),
              const SizedBox(height: 12),
              Text(
                playlist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tracks.isEmpty
                    ? 'No tracks yet'
                    : '${formatTrackCount(tracks.length)} • '
                          '${formatTotalTime(total)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _collage(BuildContext context) {
    if (tracks.isEmpty) {
      return Container(
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: AppColors.heroGradient,
        ),
        child: const Center(
          child: Icon(Icons.queue_music, size: 44, color: Colors.white),
        ),
      );
    }
    final shown = tracks.take(4).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 110,
        child: Row(
          children: [
            for (var i = 0; i < shown.length; i++)
              Expanded(
                child: TrackArtwork(
                  track: shown[i],
                  size: 110,
                  radius: 0,
                  showIcon: shown.length == 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
