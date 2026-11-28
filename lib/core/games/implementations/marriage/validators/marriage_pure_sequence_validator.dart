import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';

class MarriagePureSequenceValidator {
  const MarriagePureSequenceValidator();

  /// Ace-low order: A, 2, 3, ... K.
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

  /// Ace-high order: 2, 3, ... K, A.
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

  GameRuleValidationResult validate(List<Card> cards) {
    if (cards.length < 3) {
      return const GameRuleValidationResult.invalid(
        'A Pure Sequence must contain at least 3 cards.',
      );
    }

    final suit = cards.first.suit;

    if (suit == CardSuit.special) {
      return const GameRuleValidationResult.invalid(
        'A Pure Sequence must use a standard card suit.',
      );
    }

    if (cards.any(
      (card) =>
          card.type != CardType.normal ||
          card.suit != suit ||
          !_aceLowOrder.contains(card.rank),
    )) {
      return const GameRuleValidationResult.invalid(
        'A Pure Sequence must contain only natural cards of the same suit.',
      );
    }

    final ranks = cards.map((card) => card.rank).toSet();

    if (ranks.length != cards.length) {
      return const GameRuleValidationResult.invalid(
        'A Pure Sequence cannot contain duplicate ranks.',
      );
    }

    if (_isConsecutive(ranks, _aceLowOrder) ||
        _isConsecutive(ranks, _aceHighOrder)) {
      return const GameRuleValidationResult.valid();
    }

    return const GameRuleValidationResult.invalid(
      'Cards must have consecutive ranks. K-A-2 is not a valid sequence.',
    );
  }

  bool _isConsecutive(Set<CardRank> ranks, List<CardRank> order) {
    final indexes = ranks.map(order.indexOf).toList()..sort();

    if (indexes.any((index) => index == -1)) {
      return false;
    }

    for (var i = 1; i < indexes.length; i++) {
      if (indexes[i] != indexes[i - 1] + 1) {
        return false;
      }
    }

    return true;
  }
}
