import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/player_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/track_tile.dart';

/// The play queue: tap to jump, swipe/button to remove, clear all.
class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final tracks = player.queue.tracks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Play queue'),
        actions: [
          if (tracks.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                await player.clearQueue();
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear'),
            ),
        ],
      ),
      body: tracks.isEmpty
          ? const EmptyState(
              icon: Icons.queue_music_outlined,
              title: 'Queue is empty',
              message: 'Play a track and its queue will show up here.',
            )
          : ListView.builder(
              itemCount: tracks.length,
              itemBuilder: (context, i) {
                final track = tracks[i];
                final isCurrent = i == player.queue.currentIndex;
                return TrackTile(
                  track: track,
                  queueTracks: tracks,
                  onTap: () => player.jumpToQueueIndex(i),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isCurrent)
                        const Chip(
                          label: Text('Playing'),
                          visualDensity: VisualDensity.compact,
                        ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        tooltip: 'Remove from queue',
                        onPressed: () => player.removeFromQueue(i),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
