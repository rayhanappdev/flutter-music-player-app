import 'package:material_ui/material_ui.dart';

import '../models/track.dart';
import '../theme/app_colors.dart';

/// Generated album artwork: a per-track gradient with a genre icon and a
/// vinyl-ring motif. No external images needed.
class TrackArtwork extends StatelessWidget {
  const TrackArtwork({
    super.key,
    required this.track,
    this.size = 56,
    this.radius = 14,
    this.showIcon = true,
  });

  final Track track;
  final double size;
  final double radius;
  final bool showIcon;

  static IconData iconForGenre(String genre) => switch (genre) {
    'Folk Fusion' => Icons.eco_outlined,
    'Pop' => Icons.star_outline,
    'Rock' => Icons.bolt_outlined,
    'Lo-fi' => Icons.nightlight_outlined,
    'Acoustic' => Icons.music_note_outlined,
    'Electronic' => Icons.graphic_eq,
    'Jazz Fusion' => Icons.piano_outlined,
    'Classical Fusion' => Icons.library_music_outlined,
    _ => Icons.album_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.artworkGradient(track.colorSeed);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: .35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Vinyl rings.
          for (final scale in [0.86, 0.64, 0.42])
            Container(
              width: size * scale,
              height: size * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .22),
                  width: 1.2,
                ),
              ),
            ),
          if (showIcon)
            Icon(
              iconForGenre(track.genre),
              size: size * 0.34,
              color: Colors.white.withValues(alpha: .95),
            ),
        ],
      ),
    );
  }
}
