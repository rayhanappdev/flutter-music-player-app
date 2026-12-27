import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

/// Settings: theme, default speed/volume, library stats, history, about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final library = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          'Settings',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appearance',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_outlined),
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_outlined),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_outlined),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (selection) =>
                      settings.setThemeMode(selection.first),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Playback',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text('Default speed: ${formatSpeed(settings.defaultSpeed)}'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final speed in AppConstants.speedOptions)
                      ChoiceChip(
                        label: Text(formatSpeed(speed)),
                        selected: settings.defaultSpeed == speed,
                        onSelected: (_) {
                          settings.setDefaultSpeed(speed);
                          player.setSpeed(speed);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Volume: ${(settings.volume * 100).round()}%'),
                Slider(
                  value: settings.volume,
                  onChanged: (value) {
                    settings.setVolume(value);
                    player.setVolume(value);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your library',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _StatChip(
                      icon: Icons.library_music_outlined,
                      label: '${library.totalTracks} tracks',
                    ),
                    _StatChip(
                      icon: Icons.favorite_outline,
                      label: '${library.favouriteCount} favourites',
                    ),
                    _StatChip(
                      icon: Icons.queue_music_outlined,
                      label: '${library.playlistCount} playlists',
                    ),
                    _StatChip(
                      icon: Icons.category_outlined,
                      label: '${library.genreCount} genres',
                    ),
                    _StatChip(
                      icon: Icons.timer_outlined,
                      label: formatTotalTime(library.totalDuration),
                    ),
                    _StatChip(
                      icon: Icons.history,
                      label: '${library.recentlyPlayed.length} recently played',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: library.recentlyPlayed.isEmpty
                      ? null
                      : () async {
                          await library.clearHistory();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('History cleared')),
                            );
                          }
                        },
                  icon: const Icon(Icons.history_toggle_off_outlined),
                  label: const Text('Clear listening history'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'About ShurBD',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Version ${AppConstants.version} • '
                  'by ${AppConstants.author}\n'
                  '${AppConstants.repoUrl}',
                ),
                const SizedBox(height: 10),
                Text(
                  AppConstants.demoStreamNote,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Playback engine: MP3 streams play through the '
                  'video_player platform players (ExoPlayer / AVPlayer).',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
