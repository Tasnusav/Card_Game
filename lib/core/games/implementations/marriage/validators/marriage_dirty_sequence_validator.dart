import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';

class MarriageDirtySequenceValidator {
  const MarriageDirtySequenceValidator();

  static const List<CardRank> _aceLowOrder = [
    CardRank.ace,
    CardRank.two,
    CardRank.three,
    CardRank.four,
    CardRank.five,
    CardRank.six,
    CardRank.seven,
    CardRank.eight,
    CardRank.nine,
    CardRank.ten,
    CardRank.jack,
    CardRank.queen,
    CardRank.king,
  ];

  static const List<CardRank> _aceHighOrder = [
    CardRank.two,
    CardRank.three,
    CardRank.four,
    CardRank.five,
    CardRank.six,
    CardRank.seven,
    CardRank.eight,
    CardRank.nine,
    CardRank.ten,
    CardRank.jack,
    CardRank.queen,
    CardRank.king,
    CardRank.ace,
  ];

  GameRuleValidationResult validate({
    required List<Card> cards,
    required Set<String> eligibleWildcardCardIds,
  }) {
    if (cards.length < 3) {
      return const GameRuleValidationResult.invalid(
        'A Dirty Sequence must contain at least 3 cards.',
      );
    }

    final wildcards = cards
        .where((card) => eligibleWildcardCardIds.contains(card.id))
        .toList();

    if (wildcards.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'A Dirty Sequence must contain at least one wildcard.',
      );
    }

    final naturalCards = cards
        .where((card) => !eligibleWildcardCardIds.contains(card.id))
        .toList();

    if (naturalCards.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'A Dirty Sequence must contain at least one natural card.',
      );
    }

    final suit = naturalCards.first.suit;

    if (suit == CardSuit.special ||
        naturalCards.any(
          (card) =>
              card.type != CardType.normal ||
              card.suit != suit ||
              !_aceLowOrder.contains(card.rank),
        )) {
      return const GameRuleValidationResult.invalid(
        'Natural cards must have the same standard suit.',
      );
    }

    final ranks = naturalCards.map((card) => card.rank).toSet();

    if (ranks.length != naturalCards.length) {
      return const GameRuleValidationResult.invalid(
        'Natural cards cannot contain duplicate ranks.',
      );
    }

    final isValid =
        _canCompleteSequence(naturalCards, wildcards.length, _aceLowOrder) ||
        _canCompleteSequence(naturalCards, wildcards.length, _aceHighOrder);

    if (isValid) {
      return const GameRuleValidationResult.valid();
    }

    return const GameRuleValidationResult.invalid(
      'Cards cannot form a consecutive sequence using the eligible wildcards.',
    );
  }

  bool _canCompleteSequence(
    List<Card> naturalCards,
    int wildcardCount,
    List<CardRank> order,
  ) {
    final sequenceLength = naturalCards.length + wildcardCount;

    if (sequenceLength > order.length) {
      return false;
    }

    final naturalIndexes = naturalCards
        .map((card) => order.indexOf(card.rank))
        .toSet();

    if (naturalIndexes.contains(-1)) {
      return false;
    }

    for (var start = 0; start <= order.length - sequenceLength; start++) {
      final sequenceIndexes = List.generate(
        sequenceLength,
        (index) => start + index,
      ).toSet();

      if (naturalIndexes.every(sequenceIndexes.contains)) {
        return true;
      }
    }

    return false;
  }
}
