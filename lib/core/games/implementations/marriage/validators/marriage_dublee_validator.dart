import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';

class MarriageDubleeValidator {
  const MarriageDubleeValidator();

  GameRuleValidationResult validate(List<Card> cards) {
    if (cards.length != 2) {
      return const GameRuleValidationResult.invalid(
        'A Dublee must contain exactly 2 cards.',
      );
    }

    final firstCard = cards.first;
    final secondCard = cards.last;

    if (firstCard.id == secondCard.id) {
      return const GameRuleValidationResult.invalid(
        'A Dublee must contain two different physical cards.',
      );
    }

    // Special rule: two Jokers form a valid Dublee.
    if (firstCard.rank == CardRank.joker && secondCard.rank == CardRank.joker) {
      return const GameRuleValidationResult.valid();
    }

    // Other special cards and wildcards cannot form a Dublee.
    if (firstCard.type != CardType.normal ||
        secondCard.type != CardType.normal ||
        firstCard.suit == CardSuit.special ||
        secondCard.suit == CardSuit.special) {
      return const GameRuleValidationResult.invalid(
        'A Dublee cannot contain wildcards or special cards.',
      );
    }

    if (firstCard.rank != secondCard.rank ||
        firstCard.suit != secondCard.suit) {
      return const GameRuleValidationResult.invalid(
        'A Dublee requires the same rank and suit.',
      );
    }

    return const GameRuleValidationResult.valid();
  }
}
