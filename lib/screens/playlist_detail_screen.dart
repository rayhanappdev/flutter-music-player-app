import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/track_tile.dart';

/// One playlist: play/shuffle, swipe-to-remove tracks, rename/delete.
class PlaylistDetailScreen extends StatelessWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final playlist = library.playlistById(playlistId);
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Playlist')),
        body: const EmptyState(
          icon: Icons.queue_music_outlined,
          title: 'Playlist not found',
          message: 'It may have been deleted.',
        ),
      );
    }
    final tracks = library.playlistTracks(playlist);
    final total = Duration(
      seconds: tracks.fold(0, (sum, t) => sum + t.durationSeconds),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                await library.deletePlaylist(playlistId);
                if (context.mounted) Navigator.pop(context);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Delete playlist'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: tracks.isEmpty
          ? const EmptyState(
              icon: Icons.playlist_add_outlined,
              title: 'This playlist is empty',
              message: 'Use a track\'s ⋮ menu → "Add to playlist" to fill it.',
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${formatTrackCount(tracks.length)} • '
                          '${formatTotalTime(total)}',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => context
                            .read<PlayerProvider>()
                            .playTrack(tracks.first, queueTracks: tracks),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Play'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          final player = context.read<PlayerProvider>();
                          player.playTrack(tracks.first, queueTracks: tracks);
                          if (!player.shuffle) player.toggleShuffle();
                        },
                        icon: const Icon(Icons.shuffle),
                        label: const Text('Shuffle'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: tracks.length,
                    itemBuilder: (context, i) {
                      final track = tracks[i];
                      return Dismissible(
                        key: ValueKey('pl-${playlist.id}-${track.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Theme.of(context).colorScheme.error,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) =>
                            library.removeFromPlaylist(playlistId, track.id),
                        child: TrackTile(track: track, queueTracks: tracks),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
