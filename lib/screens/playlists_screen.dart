import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/playlist_card.dart';
import '../widgets/track_actions.dart';
import 'playlist_detail_screen.dart';

/// Playlist grid with create / rename / delete.
class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final library = context.read<LibraryProvider>();
    final name = await showPlaylistNameDialog(context);
    if (name == null) return;
    await library.createPlaylist(name);
  }

  Future<void> _manage(BuildContext context, String playlistId) async {
    final library = context.read<LibraryProvider>();
    final playlist = library.playlistById(playlistId);
    if (playlist == null) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                playlist.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename'),
              onTap: () => Navigator.pop(sheetContext, 'rename'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete playlist'),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    if (action == 'rename') {
      final name = await showPlaylistNameDialog(
        context,
        title: 'Rename playlist',
        initial: playlist.name,
      );
      if (name != null) await library.renamePlaylist(playlistId, name);
    } else if (action == 'delete') {
      await library.deletePlaylist(playlistId);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Deleted "${playlist.name}"')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final playlists = library.playlists;

    return Scaffold(
      body: playlists.isEmpty
          ? EmptyState(
              icon: Icons.queue_music_outlined,
              title: 'No playlists yet',
              message:
                  'Create one for your evening adda, study session or '
                  'rickshaw ride.',
              actionLabel: 'Create playlist',
              onAction: () => _create(context),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.82,
              ),
              itemCount: playlists.length,
              itemBuilder: (context, i) {
                final playlist = playlists[i];
                return PlaylistCard(
                  playlist: playlist,
                  tracks: library.playlistTracks(playlist),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PlaylistDetailScreen(playlistId: playlist.id),
                    ),
                  ),
                  onLongPress: () => _manage(context, playlist.id),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('New playlist'),
      ),
    );
  }
}
