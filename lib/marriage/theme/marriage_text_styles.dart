import 'package:material_ui/material_ui.dart';

import 'marriage_colors.dart';

/// Reusable typography styles for the Nepali Marriage UI.
abstract final class MarriageTextStyles {
  static const TextStyle hudTitle = TextStyle(
    color: MarriageColors.metallicGold,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle hudStatus = TextStyle(
    color: MarriageColors.champagneGold,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle seatName = TextStyle(
    color: MarriageColors.warmIvory,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    shadows: [Shadow(color: Colors.black, blurRadius: 4)],
  );

  static const TextStyle seatMeta = TextStyle(
    color: MarriageColors.champagneGold,
    fontSize: 10,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle pileLabel = TextStyle(
    color: MarriageColors.champagneGold,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    shadows: [Shadow(color: Colors.black, blurRadius: 4)],
  );

  static const TextStyle counterLabel = TextStyle(
    color: Colors.white,
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
  );

  static const TextStyle counterValue = TextStyle(
    color: Colors.white,
    fontSize: 11,
    fontWeight: FontWeight.w800,
  );

  static const TextStyle modalTitle = TextStyle(
    color: MarriageColors.brightGold,
    fontSize: 15.5,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle toastBanner = TextStyle(
    color: MarriageColors.warmIvory,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
}
