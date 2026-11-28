import '../../../../cards/models/cards.dart';
import '../models/marriage_maal.dart';
import 'marriage_maal_manager.dart';
import 'marriage_maal_value_calculator.dart';

class MarriageMaalDiscardPenaltyCalculator {
  final MarriageMaalValueCalculator valueCalculator;

  const MarriageMaalDiscardPenaltyCalculator({
    this.valueCalculator = const MarriageMaalValueCalculator(),
  });

  Map<String, int> calculate({
    required MarriageMaal? maal,
    required Map<String, List<Card>> discardedCardsByPlayer,
  }) {
    if (maal == null) {
      return const {};
    }

    final maalManager = MarriageMaalManager(maal: maal);
    final penalties = <String, int>{};

    for (final entry in discardedCardsByPlayer.entries) {
      final counts = <MarriageMaalType, int>{};

      for (final card in entry.value) {
        final type = maalManager.getMaalType(card);

        if (type != null) {
          counts[type] = (counts[type] ?? 0) + 1;
        }
      }

      var totalPenalty = 0;

      for (final type in MarriageMaalType.values) {
        totalPenalty += valueCalculator.calculateValue(
          type: type,
          count: counts[type] ?? 0,
        );
      }

      penalties[entry.key] = totalPenalty;
    }

    return Map.unmodifiable(penalties);
  }
}
