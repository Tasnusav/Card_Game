import 'package:material_ui/material_ui.dart';

import '../../../core/games/implementations/marriage/models/marriage_deal_result.dart';
import '../../theme/marriage_colors.dart';

/// Displays bonus and penalty summary chips from [MarriageDealResult].
class SettlementSummaryWidget extends StatelessWidget {
  final MarriageDealResult result;
  final Map<String, String> playerNamesById;

  const SettlementSummaryWidget({
    super.key,
    required this.result,
    required this.playerNamesById,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <String>[
      'Total Effective Maal: ${result.totalEffectiveMaalValue}',
      if (result.eightDubleeBonus > 0)
        '8-Dublee Bonus: +${result.eightDubleeBonus}',
    ];

    for (final entry in result.marriageBonusesByPlayer.entries) {
      if (entry.value > 0) {
        final name = playerNamesById[entry.key] ?? entry.key;
        chips.add('$name Marriage: +${entry.value}');
      }
    }
    for (final entry in result.normalTunnelaBonusesByPlayer.entries) {
      if (entry.value > 0) {
        final name = playerNamesById[entry.key] ?? entry.key;
        chips.add('$name Tunnela: +${entry.value}');
      }
    }
    for (final entry in result.jokerTunnelaValuesByPlayer.entries) {
      if (entry.value > 0) {
        final name = playerNamesById[entry.key] ?? entry.key;
        chips.add('$name Joker Tunnela: ${entry.value}');
      }
    }
    for (final entry in result.discardPenaltiesByPlayer.entries) {
      if (entry.value > 0) {
        final name = playerNamesById[entry.key] ?? entry.key;
        chips.add('$name Joker/SM Discard Penalty: -${entry.value}');
      }
    }
    for (final entry in result.maalDiscardPenaltiesByPlayer.entries) {
      if (entry.value > 0) {
        final name = playerNamesById[entry.key] ?? entry.key;
        chips.add('$name Maal Discard Penalty: -${entry.value}');
      }
    }

    return Wrap(
      spacing: 6,
      runSpacing: 5,
      children: chips
          .map(
            (text) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(110),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: MarriageColors.metallicGold.withAlpha(80),
                ),
              ),
              child: Text(
                text,
                style: const TextStyle(
                  color: MarriageColors.champagneGold,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
