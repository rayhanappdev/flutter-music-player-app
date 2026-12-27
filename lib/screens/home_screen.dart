import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/section_header.dart';
import '../widgets/track_artwork.dart';
import '../widgets/track_tile.dart';

/// Home: greeting hero, featured rail, recently played, genre filter,
/// and the full catalogue.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _genre;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final featured = library.featured.take(6).toList();
    final recent = library.recentlyPlayed;
    final tracks = library.byGenre(_genre);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _hero(context, library)),
        if (featured.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SectionHeader(title: 'Featured')),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: featured.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, i) =>
                    _FeaturedCard(track: featured[i], queue: featured),
              ),
            ),
          ),
        ],
        if (recent.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Recently played',
              actionLabel: 'Clear',
              onAction: library.clearHistory,
            ),
          ),
          SliverList.builder(
            itemCount: recent.length > 5 ? 5 : recent.length,
            itemBuilder: (context, i) =>
                TrackTile(track: recent[i], queueTracks: recent),
          ),
        ],
        const SliverToBoxAdapter(
          child: SectionHeader(title: 'Browse by genre'),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _genre == null,
                  onSelected: (_) => setState(() => _genre = null),
                ),
                for (final genre in library.genres) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(genre),
                    selected: _genre == genre,
                    onSelected: (_) => setState(() => _genre = genre),
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: _genre ?? 'All tracks',
            actionLabel: 'Shuffle play',
            onAction: tracks.isEmpty
                ? null
                : () {
                    final player = context.read<PlayerProvider>();
                    player.playTrack(tracks.first, queueTracks: tracks);
                    if (!player.shuffle) player.toggleShuffle();
                  },
          ),
        ),
        SliverList.builder(
          itemCount: tracks.length,
          itemBuilder: (context, i) =>
              TrackTile(track: tracks[i], queueTracks: tracks),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _hero(BuildContext context, LibraryProvider library) {
    final greeting = greetingForHour(DateTime.now().hour);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: AppColors.heroGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$greeting 🎧',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ShurBD • ${formatTrackCount(library.totalTracks)} • '
            '${formatTotalTime(library.totalDuration)} of music',
            style: TextStyle(color: Colors.white.withValues(alpha: .9)),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.seed,
            ),
            onPressed: library.catalogue.isEmpty
                ? null
                : () => context.read<PlayerProvider>().playTrack(
                    library.featured.first,
                    queueTracks: library.featured,
                  ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Play featured'),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.track, required this.queue});

  final Track track;
  final List<Track> queue;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () =>
            context.read<PlayerProvider>().playTrack(track, queueTracks: queue),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                TrackArtwork(track: track, size: 150, radius: 18),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white.withValues(alpha: .92),
                    child: const Icon(
                      Icons.play_arrow,
                      color: AppColors.seed,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
