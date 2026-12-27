import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/track_tile.dart';

/// Search across title, artist, album and genre.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final results = library.search(_query);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: SearchBar(
            hintText: 'Search title, artist, album, genre…',
            leading: const Icon(Icons.search),
            trailing: _query.isEmpty
                ? null
                : [
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _query = ''),
                    ),
                  ],
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        if (_query.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${results.length} result${results.length == 1 ? '' : 's'} '
                'for "$_query"',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        Expanded(
          child: results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_outlined,
                  title: 'No matches',
                  message:
                      'Nothing in the catalogue matches "$_query". '
                      'Try an artist, album or genre.',
                )
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, i) =>
                      TrackTile(track: results[i], queueTracks: results),
                ),
        ),
      ],
    );
  }
}
