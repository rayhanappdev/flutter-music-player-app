import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/track_tile.dart';

/// Favourite tracks, with play-all / shuffle actions.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key, this.onBrowse});

  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final favourites = library.favourites;

    if (favourites.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border,
        title: 'No favourites yet',
        message: 'Tap the heart on any track and it will live here.',
        actionLabel: onBrowse == null ? null : 'Browse music',
        onAction: onBrowse,
      );
    }

    final total = Duration(
      seconds: favourites.fold(0, (sum, t) => sum + t.durationSeconds),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${formatTrackCount(favourites.length)} • '
                  '${formatTotalTime(total)}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => context.read<PlayerProvider>().playTrack(
                  favourites.first,
                  queueTracks: favourites,
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Play all'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  final player = context.read<PlayerProvider>();
                  player.playTrack(favourites.first, queueTracks: favourites);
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
            itemCount: favourites.length,
            itemBuilder: (context, i) =>
                TrackTile(track: favourites[i], queueTracks: favourites),
          ),
        ),
      ],
    );
  }
}
