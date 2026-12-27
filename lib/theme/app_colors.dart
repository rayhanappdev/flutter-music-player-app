import 'package:material_ui/material_ui.dart';

/// Brand colours for ShurBD — deep violet + warm coral, music-player energy.
class AppColors {
  AppColors._();

  static const Color seed = Color(0xFF6D28D9); // deep violet
  static const Color accent = Color(0xFFF43F5E); // coral rose
  static const Color amber = Color(0xFFF59E0B);

  static const Color lightBackground = Color(0xFFF8F7FC);
  static const Color darkBackground = Color(0xFF0D0A1A);

  /// Hero gradient used on the home header and featured cards.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6D28D9), Color(0xFFDB2777), Color(0xFFF59E0B)],
  );

  /// Gradient pair for a track's generated artwork, from its colour seed.
  static List<Color> artworkGradient(int seedValue) {
    final pairs = <List<Color>>[
      [const Color(0xFF6D28D9), const Color(0xFFDB2777)],
      [const Color(0xFF0F766E), const Color(0xFF22C55E)],
      [const Color(0xFF1D4ED8), const Color(0xFF06B6D4)],
      [const Color(0xFFB45309), const Color(0xFFF59E0B)],
      [const Color(0xFFBE123C), const Color(0xFFF97316)],
      [const Color(0xFF4338CA), const Color(0xFF818CF8)],
      [const Color(0xFF047857), const Color(0xFFA3E635)],
      [const Color(0xFF7C2D12), const Color(0xFFFB923C)],
      [const Color(0xFF0E7490), const Color(0xFF38BDF8)],
      [const Color(0xFF86198F), const Color(0xFFE879F9)],
      [const Color(0xFF166534), const Color(0xFF4ADE80)],
      [const Color(0xFF9A3412), const Color(0xFFFBBF24)],
      [const Color(0xFF1E40AF), const Color(0xFFA78BFA)],
      [const Color(0xFF9D174D), const Color(0xFFFB7185)],
      [const Color(0xFF155E75), const Color(0xFF2DD4BF)],
      [const Color(0xFF713F12), const Color(0xFFFDE047)],
    ];
    return pairs[seedValue.abs() % pairs.length];
  }
}
