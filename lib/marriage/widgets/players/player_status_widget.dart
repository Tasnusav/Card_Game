import 'package:material_ui/material_ui.dart';

import '../../models/marriage_player_view_model.dart';
import '../../theme/marriage_colors.dart';
import '../../theme/marriage_text_styles.dart';

/// Displays an opponent's card count, match score, qualification, Maal visibility,
/// and resignation status without leaking private cards.
class PlayerStatusWidget extends StatelessWidget {
  final MarriagePlayerViewModel player;

  const PlayerStatusWidget({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(140),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: player.hasResigned
              ? MarriageColors.errorRed.withAlpha(150)
              : MarriageColors.metallicGold.withAlpha(90),
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (player.hasResigned) ...[
            const Text(
              'RESIGNED',
              style: TextStyle(
                color: MarriageColors.murderedRed,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ] else ...[
            Text(
              '${player.cardCount} · ${player.matchScore}pt',
              style: MarriageTextStyles.seatMeta,
            ),
            if (player.hasQualified) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.verified,
                size: 11,
                color: MarriageColors.validGreenBright,
              ),
            ],
            if (player.hasSeenMaal) ...[
              const SizedBox(width: 3),
              const Icon(
                Icons.visibility,
                size: 11,
                color: MarriageColors.brightGold,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
