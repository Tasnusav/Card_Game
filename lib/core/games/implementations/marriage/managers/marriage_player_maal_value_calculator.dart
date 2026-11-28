import '../../../../cards/models/cards.dart';
import '../models/marriage_maal.dart';
import 'marriage_maal_manager.dart';
import 'marriage_maal_value_calculator.dart';
import 'marriage_special_card_value_calculator.dart';

class MarriagePlayerMaalValueCalculator {
  final MarriageMaalValueCalculator maalValueCalculator;
  final MarriageSpecialCardValueCalculator specialCardValueCalculator;

  const MarriagePlayerMaalValueCalculator({
    this.maalValueCalculator = const MarriageMaalValueCalculator(),
    this.specialCardValueCalculator =
        const MarriageSpecialCardValueCalculator(),
  });

  int calculate({
    required List<Card> playerHand,
    required MarriageMaal? maal,
    required bool hasSeenMaal,
  }) {
    if (!hasSeenMaal || maal == null) {
      return 0;
    }

    final counts = _getMaalCounts(playerHand: playerHand, maal: maal);
    final marriageCount = _getMarriageCount(counts);

    // A Marriage replaces the individual values of one Tiplu, one Poplu,
    // and one Jhiplu. One Marriage is worth 10; two are worth 30.
    var total = _getMarriageValue(marriageCount);

    total += maalValueCalculator.calculateValue(
      type: MarriageMaalType.tiplu,
      count: (counts[MarriageMaalType.tiplu] ?? 0) - marriageCount,
    );
    total += maalValueCalculator.calculateValue(
      type: MarriageMaalType.poplu,
      count: (counts[MarriageMaalType.poplu] ?? 0) - marriageCount,
    );
    total += maalValueCalculator.calculateValue(
      type: MarriageMaalType.jhiplu,
      count: (counts[MarriageMaalType.jhiplu] ?? 0) - marriageCount,
    );
    total += maalValueCalculator.calculateValue(
      type: MarriageMaalType.alter,
      count: counts[MarriageMaalType.alter] ?? 0,
    );

    final jokerCount = playerHand
        .where((card) => card.rank == CardRank.joker)
        .length;
    final supermanCount = playerHand
        .where((card) => card.rank == CardRank.superman)
        .length;

    total += specialCardValueCalculator.calculateValue(
      rank: CardRank.joker,
      count: jokerCount,
    );
    total += specialCardValueCalculator.calculateValue(
      rank: CardRank.superman,
      count: supermanCount,
    );

    return total;
  }

  int calculateMarriageBonus({
    required List<Card> playerHand,
    required MarriageMaal? maal,
    required bool hasSeenMaal,
  }) {
    if (!hasSeenMaal || maal == null) return 0;

    final counts = _getMaalCounts(playerHand: playerHand, maal: maal);
    return _getMarriageValue(_getMarriageCount(counts));
  }

  int calculateJokerValue(List<Card> playerHand) {
    final jokerCount = playerHand
        .where((card) => card.rank == CardRank.joker)
        .length;

    return specialCardValueCalculator.calculateValue(
      rank: CardRank.joker,
      count: jokerCount,
    );
  }

  Map<MarriageMaalType, int> _getMaalCounts({
    required List<Card> playerHand,
    required MarriageMaal maal,
  }) {
    final maalManager = MarriageMaalManager(maal: maal);
    final counts = <MarriageMaalType, int>{};

    for (final card in playerHand) {
      final type = maalManager.getMaalType(card);
      if (type != null) {
        counts[type] = (counts[type] ?? 0) + 1;
      }
    }

    return counts;
  }

  int _getMarriageCount(Map<MarriageMaalType, int> counts) {
    final tipluCount = counts[MarriageMaalType.tiplu] ?? 0;
    final popluCount = counts[MarriageMaalType.poplu] ?? 0;
    final jhipluCount = counts[MarriageMaalType.jhiplu] ?? 0;

    if (tipluCount <= popluCount && tipluCount <= jhipluCount) {
      return tipluCount;
    }
    if (popluCount <= jhipluCount) {
      return popluCount;
    }
    return jhipluCount;
  }

  int _getMarriageValue(int count) {
    switch (count) {
      case 0:
        return 0;
      case 1:
        return 10;
      case 2:
        return 30;
      default:
        throw ArgumentError('A player can have at most 2 Marriages.');
    }
  }
}
