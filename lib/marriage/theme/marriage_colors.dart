import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Color palette for the Nepali Marriage game UI.
///
/// Builds on [AppTheme] while adding game-specific semantic colors
/// for cards, Maal badges, combination states, and player indicators.
abstract final class MarriageColors {
  static const Color deepEmerald = AppTheme.deepEmerald;
  static const Color darkEmerald = AppTheme.darkEmerald;
  static const Color midEmerald = AppTheme.midEmerald;
  static const Color royalBlack = AppTheme.royalBlack;
  static const Color surfaceBlack = AppTheme.surfaceBlack;

  static const Color metallicGold = AppTheme.metallicGold;
  static const Color brightGold = AppTheme.brightGold;
  static const Color champagneGold = AppTheme.champagneGold;
  static const Color deepGold = AppTheme.deepGold;
  static const Color warmIvory = AppTheme.warmIvory;
  static const Color diamondBlue = AppTheme.diamondBlue;
  static const Color iceBlue = AppTheme.iceBlue;
  static const Color goldGlow = AppTheme.goldGlow;
  static const Color goldGlowBright = AppTheme.goldGlowBright;

  // Card inks
  static const Color redSuitInk = Color(0xFFB71C1C);
  static const Color blackSuitInk = Color(0xFF16181B);
  static const Color jokerInk = Color(0xFF6A1B9A);

  // Special card accents
  static const Color supermanBlue = Color.fromARGB(255, 211, 214, 219);
  static const Color supermanRed = Color(0xFFEF4444);
  static const Color manCardGreen = Color(0xFF10B981);

  // Semantic UI accents
  static const Color validGreen = Color(0xFF22C55E);
  static const Color validGreenBright = Color(0xFF4ADE80);
  static const Color dubleeGreen = Color(0xFF21C55D);
  static const Color sequenceOrange = Color(0xFFF97316);
  static const Color arrangeBlue = Color(0xFF1457C5);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color murderedRed = Color(0xFFFF8A80);

  // Card face gradients
  static const LinearGradient ivoryCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warmIvory, Color(0xFFF0E8CF)],
  );

  static const LinearGradient supermanCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F1E36), Color(0xFF1D3557), Color(0xFF0A1128)],
  );

  static const LinearGradient maalCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A2618), Color(0xFF144D29), Color(0xFF07190F)],
  );

  static const LinearGradient cardBackGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A4A28), Color(0xFF0A2318), Color(0xFF050D09)],
  );
}
