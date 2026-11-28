import '../../../../cards/models/cards.dart';
import 'marriage_special_card_value_calculator.dart';

class MarriageDiscardPenaltyCalculator {
  final MarriageSpecialCardValueCalculator specialCardValueCalculator;

  const MarriageDiscardPenaltyCalculator({
    this.specialCardValueCalculator =
        const MarriageSpecialCardValueCalculator(),
  });

  Map<String, int> calculate({
    required Map<String, List<Card>> discardedCardsByPlayer,
  }) {
    final penalties = <String, int>{};

    for (final entry in discardedCardsByPlayer.entries) {
      final jokerCount = entry.value
          .where((card) => card.rank == CardRank.joker)
          .length;

      final supermanCount = entry.value
          .where((card) => card.rank == CardRank.superman)
          .length;

      final jokerPenalty = specialCardValueCalculator.calculateValue(
        rank: CardRank.joker,
        count: jokerCount,
      );

      final supermanPenalty = specialCardValueCalculator.calculateValue(
        rank: CardRank.superman,
        count: supermanCount,
      );

      penalties[entry.key] = jokerPenalty + supermanPenalty;
    }

    return Map.unmodifiable(penalties);
  }
}
