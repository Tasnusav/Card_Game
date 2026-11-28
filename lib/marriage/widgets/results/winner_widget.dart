import 'package:material_ui/material_ui.dart';

import '../../../core/games/implementations/marriage/models/marriage_deal_result.dart';
import '../../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../../theme/marriage_colors.dart';
import '../../utils/marriage_card_display_helper.dart';
import '../cards/playing_card.dart';

/// Displays the deal winner, end reason, and revealed Tiplu card.
class WinnerWidget extends StatelessWidget {
  final String? winnerName;
  final MarriageDealEndReason endReason;
  final MarriageMaal? maal;

  const WinnerWidget({
    super.key,
    required this.winnerName,
    required this.endReason,
    required this.maal,
  });

  @override
  Widget build(BuildContext context) {
    final reasonText = switch (endReason) {
      MarriageDealEndReason.successfulShow => 'Completed Round 2 Show',
      MarriageDealEndReason.lastPlayerRemaining =>
        'Last Remaining Active Player',
      MarriageDealEndReason.noActivePlayers => 'All Players Resigned',
    };

    return Row(
      children: [
        const Icon(
          Icons.emoji_events,
          color: MarriageColors.brightGold,
          size: 28,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                winnerName != null ? '$winnerName Wins!' : 'Deal Ended',
                style: const TextStyle(
                  color: MarriageColors.brightGold,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                reasonText,
                style: const TextStyle(
                  color: MarriageColors.champagneGold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        if (maal != null) ...[
          const Text(
            'Tiplu: ',
            style: TextStyle(
              color: MarriageColors.champagneGold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          PlayingCardWidget(
            card: MarriageCardDisplayHelper.tipluToViewModel(maal!),
            width: 30,
            highlighted: true,
          ),
        ],
      ],
    );
  }
}
