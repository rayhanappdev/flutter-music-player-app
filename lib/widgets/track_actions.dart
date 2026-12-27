import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';

/// Bottom sheet: add [track] to a playlist (or create one on the spot).
Future<void> showAddToPlaylistSheet(BuildContext context, Track track) async {
  final library = context.read<LibraryProvider>();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text(
                'Add to playlist',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(track.title),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final playlist in library.playlists)
                    ListTile(
                      leading: const Icon(Icons.queue_music),
                      title: Text(playlist.name),
                      subtitle: Text('${playlist.length} tracks'),
                      trailing: playlist.contains(track.id)
                          ? const Icon(Icons.check_circle)
                          : null,
                      onTap: () async {
                        final added = await library.addToPlaylist(
                          playlist.id,
                          track.id,
                        );
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                added
                                    ? 'Added to ${playlist.name}'
                                    : 'Already in ${playlist.name}',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('New playlist'),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      final name = await showPlaylistNameDialog(context);
                      if (name == null || !context.mounted) return;
                      final playlist = await library.createPlaylist(name);
                      await library.addToPlaylist(playlist.id, track.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added to ${playlist.name}')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Name prompt for creating/renaming a playlist. Null = cancelled.
Future<String?> showPlaylistNameDialog(
  BuildContext context, {
  String title = 'New playlist',
  String initial = '',
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Playlist name',
          hintText: 'e.g. Evening Adda',
        ),
        onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

/// Overflow menu for a track row: favourite, play next, queue, playlist.
class TrackMenuButton extends StatelessWidget {
  const TrackMenuButton({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final isFavourite = library.isFavourite(track.id);
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) async {
        final player = context.read<PlayerProvider>();
        switch (value) {
          case 'favourite':
            await library.toggleFavourite(track.id);
          case 'play-next':
            player.playNextInQueue(track);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Will play next')));
            }
          case 'queue':
            player.addToQueue(track);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Added to queue')));
            }
          case 'playlist':
            await showAddToPlaylistSheet(context, track);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'favourite',
          child: ListTile(
            leading: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
            title: Text(isFavourite ? 'Remove favourite' : 'Favourite'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuItem(
          value: 'play-next',
          child: ListTile(
            leading: Icon(Icons.skip_next_outlined),
            title: Text('Play next'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuItem(
          value: 'queue',
          child: ListTile(
            leading: Icon(Icons.queue_music_outlined),
            title: Text('Add to queue'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuItem(
          value: 'playlist',
          child: ListTile(
            leading: Icon(Icons.playlist_add),
            title: Text('Add to playlist'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
