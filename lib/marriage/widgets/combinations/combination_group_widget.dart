import 'package:material_ui/material_ui.dart';

import '../../../core/cards/models/cards.dart' as core;
import '../../../core/games/implementations/marriage/enums/marriage_combination_type.dart';
import '../../../core/games/implementations/marriage/models/marriage_combination.dart';
import '../../theme/marriage_colors.dart';
import '../../utils/marriage_card_display_helper.dart';

/// Compact pill-style display of a player's shown [MarriageCombination]s.
class CompactCombinationView extends StatelessWidget {
  final List<MarriageCombination> combinations;
  final Set<String> initialDealtCardIds;

  const CompactCombinationView({
    super.key,
    required this.combinations,
    this.initialDealtCardIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    if (combinations.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 4,
      runSpacing: 3,
      alignment: WrapAlignment.center,
      children: combinations.map(_buildPill).toList(),
    );
  }

  Widget _buildPill(MarriageCombination combo) {
    final isTunnela =
        combo.type == MarriageCombinationType.tunnela ||
        combo.type == MarriageCombinationType.jokerTunnela;

    final isInitialTunnela =
        isTunnela &&
        initialDealtCardIds.isNotEmpty &&
        combo.cards.every((c) => initialDealtCardIds.contains(c.id));

    // Group normal cards by suit, keeping special cards separate.
    final groupedCards = <core.CardSuit, List<core.Card>>{};

    for (final card in combo.cards) {
      if (card.rank != core.CardRank.joker &&
          card.rank != core.CardRank.superman) {
        groupedCards.putIfAbsent(card.suit, () => []).add(card);
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: isTunnela
            ? MarriageColors.metallicGold.withAlpha(35)
            : Colors.black.withAlpha(155),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: isTunnela
              ? MarriageColors.brightGold
              : MarriageColors.metallicGold.withAlpha(140),
          width: isTunnela ? 1.0 : 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isInitialTunnela) ...[
            const Icon(
              Icons.auto_awesome,
              size: 9,
              color: MarriageColors.brightGold,
            ),
            const SizedBox(width: 2),
          ],

          ...groupedCards.entries.map((entry) {
            final cards = entry.value;
            final isRed = MarriageCardDisplayHelper.isRedSuit(entry.key);
            final suit = MarriageCardDisplayHelper.suitSymbol(entry.key);

            return RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: suit,
                    style: TextStyle(
                      color: isRed ? const Color(0xFFFF5252) : Colors.white70,
                      fontSize: 9.5,
                    ),
                  ),
                  ...cards.map(
                    (card) => TextSpan(
                      text: MarriageCardDisplayHelper.rankLabel(card.rank),
                      style: TextStyle(
                        color: isRed
                            ? const Color(0xFFFF8A80)
                            : MarriageColors.warmIvory,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          ...combo.cards
              .where(
                (c) =>
                    c.rank == core.CardRank.joker ||
                    c.rank == core.CardRank.superman,
              )
              .map(
                (card) => Text(
                  card.rank == core.CardRank.joker ? 'JK★' : 'SM★',
                  style: TextStyle(
                    color: card.rank == core.CardRank.joker
                        ? const Color(0xFFD8B4FE)
                        : MarriageColors.brightGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
        ],
      ),
    );
  }
  //   Widget _buildCardChip(core.Card card) {
  //     if (card.rank == core.CardRank.joker) {
  //       return const Text(
  //         'JK★',
  //         style: TextStyle(
  //           color: Color(0xFFD8B4FE),
  //           fontSize: 10,
  //           fontWeight: FontWeight.w800,
  //         ),
  //       );
  //     }
  //     if (card.rank == core.CardRank.superman) {
  //       return const Text(
  //         'SM★',
  //         style: TextStyle(
  //           color: MarriageColors.brightGold,
  //           fontSize: 10,
  //           fontWeight: FontWeight.w800,
  //         ),
  //       );
  //     }

  //     final isRed = MarriageCardDisplayHelper.isRedSuit(card.suit);
  //     final rank = MarriageCardDisplayHelper.rankLabel(card.rank);
  //     final suit = MarriageCardDisplayHelper.suitSymbol(card.suit);

  // return RichText(
  //   text: TextSpan(
  //     children: [
  //       TextSpan(
  //         text: suit,
  //         style: TextStyle(
  //           color: isRed ? const Color(0xFFFF5252) : Colors.white70,
  //           fontSize: 9.5,
  //         ),
  //       ),
  //       TextSpan(
  //         text: rank,
  //         style: TextStyle(
  //           color: isRed ? const Color(0xFFFF8A80) : MarriageColors.warmIvory,
  //           fontSize: 10,
  //           fontWeight: FontWeight.w800,
  //         ),
  //       ),
  //     ],
  //   ),
  // );
  //   }
}
