import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'marriage_colors.dart';

/// Shared decorations and theme helpers for Nepali Marriage widgets.
abstract final class MarriageTheme {
  static BoxDecoration get hudGradientDecoration => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.black.withAlpha(190), Colors.transparent],
    ),
  );

  static BoxDecoration get bottomHandGradientDecoration => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        Colors.black.withAlpha(220),
        Colors.black.withAlpha(135),
        Colors.transparent,
      ],
    ),
  );

  static BoxDecoration get actionBarDecoration => BoxDecoration(
    gradient: AppTheme.darkSurfaceGradient,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(
      color: MarriageColors.metallicGold.withAlpha(180),
      width: 1.2,
    ),
    boxShadow: [
      BoxShadow(
        color: MarriageColors.goldGlowBright.withAlpha(70),
        blurRadius: 16,
      ),
      BoxShadow(
        color: Colors.black.withAlpha(200),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration get modalPanelDecoration => BoxDecoration(
    color: const Color(0xFF0A1D14).withAlpha(245),
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: MarriageColors.metallicGold.withAlpha(180),
      width: 1.4,
    ),
    boxShadow: [BoxShadow(color: Colors.black.withAlpha(220), blurRadius: 28)],
  );
}
