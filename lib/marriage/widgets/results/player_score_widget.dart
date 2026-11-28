import 'package:material_ui/material_ui.dart';

import '../../theme/marriage_colors.dart';

/// Renders one player's deal settlement breakdown row.
class PlayerScoreWidget extends StatelessWidget {
  final String playerName;
  final bool isWinner;
  final bool isResigned;
  final int effectiveMaal;
  final int settlementPoints;
  final int winnerPayment;
  final int finalScore;
  final int totalMatchScore;

  const PlayerScoreWidget({
    super.key,
    required this.playerName,
    required this.isWinner,
    required this.isResigned,
    required this.effectiveMaal,
    required this.settlementPoints,
    required this.winnerPayment,
    required this.finalScore,
    required this.totalMatchScore,
  });

  @override
  Widget build(BuildContext context) {
    final scoreColor = finalScore >= 0
        ? MarriageColors.validGreenBright
        : MarriageColors.murderedRed;
    final sign = finalScore >= 0 ? '+' : '';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isWinner
            ? MarriageColors.metallicGold.withAlpha(30)
            : Colors.black.withAlpha(90),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isWinner
              ? MarriageColors.brightGold
              : MarriageColors.metallicGold.withAlpha(65),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                if (isWinner) ...[
                  const Icon(
                    Icons.emoji_events,
                    size: 14,
                    color: MarriageColors.brightGold,
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    isResigned ? '$playerName (Resigned)' : playerName,
                    style: const TextStyle(
                      color: MarriageColors.warmIvory,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Maal: $effectiveMaal',
              style: const TextStyle(
                color: MarriageColors.champagneGold,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Pay: ${winnerPayment >= 0 ? "+$winnerPayment" : winnerPayment}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '$sign$finalScore pt',
              style: TextStyle(
                color: scoreColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '($totalMatchScore)',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
