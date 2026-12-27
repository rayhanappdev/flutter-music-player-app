import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/playback_queue.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/track_actions.dart';
import '../widgets/track_artwork.dart';
import 'queue_screen.dart';

/// Full-screen player: rotating artwork disc, seek, transport controls,
/// shuffle/repeat, speed, volume, favourite, queue and sleep timer.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );
  double? _dragProgress;
  int _lastErrorSerial = 0;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _syncSpin(bool playing) {
    if (playing && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!playing && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final library = context.watch<LibraryProvider>();
    final track = player.currentTrack;
    _syncSpin(player.isPlaying);

    if (player.errorSerial != _lastErrorSerial) {
      _lastErrorSerial = player.errorSerial;
      final message = player.errorMessage;
      if (message != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        });
      }
    }

    if (track == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Nothing playing')),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final isFavourite = library.isFavourite(track.id);
    final progress = _dragProgress ?? player.progress;
    final shownPosition = _dragProgress == null
        ? player.position
        : player.duration * _dragProgress!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Now playing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.queue_music),
            tooltip: 'Queue',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const QueueScreen())),
          ),
          IconButton(
            icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
            color: isFavourite ? scheme.error : null,
            tooltip: 'Favourite',
            onPressed: () => library.toggleFavourite(track.id),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Rotating disc artwork.
              AnimatedBuilder(
                animation: _spin,
                builder: (context, child) =>
                    Transform.rotate(angle: _spin.value * 2 * pi, child: child),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surfaceContainerHighest,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.artworkGradient(track.colorSeed).first
                            .withValues(alpha: .45),
                        blurRadius: 36,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: TrackArtwork(track: track, size: 250, radius: 125),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      track.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 10),
                  EqualizerBars(playing: player.isPlaying),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${track.artist} • ${track.album}',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Chip(
                label: Text('${track.genre} • Demo stream'),
                visualDensity: VisualDensity.compact,
              ),
              if (player.hasError) ...[
                const SizedBox(height: 14),
                MaterialBanner(
                  content: Text(
                    player.errorMessage ?? 'Could not stream this track.',
                  ),
                  leading: Icon(Icons.cloud_off_outlined, color: scheme.error),
                  actions: [
                    TextButton(
                      onPressed: () => player.playTrack(
                        track,
                        queueTracks: player.queue.tracks,
                      ),
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: player.clearError,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              Slider(
                value: progress.clamp(0.0, 1.0),
                onChanged: (value) => setState(() => _dragProgress = value),
                onChangeEnd: (value) {
                  setState(() => _dragProgress = null);
                  player.seekTo(player.duration * value);
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatDuration(shownPosition)),
                    Text(formatDuration(player.duration)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Transport controls.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.shuffle,
                      color: player.shuffle ? scheme.primary : null,
                    ),
                    tooltip: 'Shuffle',
                    onPressed: player.toggleShuffle,
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_previous),
                    iconSize: 40,
                    onPressed: player.previous,
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(18),
                    ),
                    onPressed: player.togglePlay,
                    child: player.isBuffering
                        ? const SizedBox(
                            width: 34,
                            height: 34,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            player.isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 38,
                          ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next),
                    iconSize: 40,
                    onPressed: player.next,
                  ),
                  IconButton(
                    icon: Icon(
                      player.repeatMode == QueueRepeatMode.one
                          ? Icons.repeat_one
                          : Icons.repeat,
                      color: player.repeatMode != QueueRepeatMode.off
                          ? scheme.primary
                          : null,
                    ),
                    tooltip: 'Repeat: ${player.repeatMode.name}',
                    onPressed: player.cycleRepeat,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Speed + sleep timer + add to playlist.
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final speed in AppConstants.speedOptions)
                    ChoiceChip(
                      label: Text(formatSpeed(speed)),
                      selected: player.speed == speed,
                      onSelected: (_) {
                        player.setSpeed(speed);
                        context.read<SettingsProvider>().setDefaultSpeed(speed);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.volume_down_outlined),
                  Expanded(
                    child: Slider(
                      value: player.volume,
                      onChanged: (value) {
                        player.setVolume(value);
                        context.read<SettingsProvider>().setVolume(value);
                      },
                    ),
                  ),
                  const Icon(Icons.volume_up_outlined),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () => _showSleepTimer(context, player),
                    icon: Icon(
                      Icons.bedtime_outlined,
                      color: player.sleepTimerActive ? scheme.primary : null,
                    ),
                    label: Text(
                      player.sleepTimerActive
                          ? 'Sleep in ${formatDuration(player.sleepRemaining ?? Duration.zero)}'
                          : 'Sleep timer',
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => showAddToPlaylistSheet(context, track),
                    icon: const Icon(Icons.playlist_add),
                    label: const Text('Add to playlist'),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        player.seekBy(const Duration(seconds: -10)),
                    icon: const Icon(Icons.replay_10_outlined),
                    label: const Text('10s'),
                  ),
                  TextButton.icon(
                    onPressed: () => player.seekBy(const Duration(seconds: 10)),
                    icon: const Icon(Icons.forward_10_outlined),
                    label: const Text('10s'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSleepTimer(
    BuildContext context,
    PlayerProvider player,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Sleep timer',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('Playback pauses when the timer ends.'),
            ),
            for (final minutes in AppConstants.sleepTimerOptions)
              ListTile(
                leading: const Icon(Icons.bedtime_outlined),
                title: Text(minutes == 0 ? 'Off' : '$minutes minutes'),
                onTap: () {
                  player.setSleepTimer(minutes);
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        minutes == 0
                            ? 'Sleep timer off'
                            : 'Sleep timer set for $minutes minutes',
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
