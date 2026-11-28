import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';

class MarriageTunnelaValidator {
  const MarriageTunnelaValidator();

  GameRuleValidationResult validate(List<Card> cards) {
    if (cards.length != 3) {
      return const GameRuleValidationResult.invalid(
        'A Tunnela must contain exactly 3 cards.',
      );
    }

    final uniqueIds = cards.map((card) => card.id).toSet();

    if (uniqueIds.length != 3) {
      return const GameRuleValidationResult.invalid(
        'A Tunnela must contain three different physical cards.',
      );
    }

    final firstCard = cards.first;

    if (firstCard.type != CardType.normal ||
        firstCard.suit == CardSuit.special) {
      return const GameRuleValidationResult.invalid(
        'A Tunnela can only contain natural cards.',
      );
    }

    final sameRankAndSuit = cards.every(
      (card) =>
          card.type == CardType.normal &&
          card.rank == firstCard.rank &&
          card.suit == firstCard.suit,
    );

    if (!sameRankAndSuit) {
      return const GameRuleValidationResult.invalid(
        'All Tunnela cards must have the same rank and suit.',
      );
    }

    return const GameRuleValidationResult.valid();
  }
}
