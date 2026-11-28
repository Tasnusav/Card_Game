import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';

class MarriageTrailValidator {
  const MarriageTrailValidator();

  GameRuleValidationResult validate({
    required List<Card> cards,
    required Set<String> eligibleWildcardCardIds,
  }) {
    if (cards.length != 3) {
      return const GameRuleValidationResult.invalid(
        'A Trail must contain exactly 3 cards.',
      );
    }

    final wildcards = cards
        .where((card) => eligibleWildcardCardIds.contains(card.id))
        .toList();

    final naturalCards = cards
        .where((card) => !eligibleWildcardCardIds.contains(card.id))
        .toList();

    if (naturalCards.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'A Trail must contain at least one natural card.',
      );
    }

    final firstCard = naturalCards.first;

    if (firstCard.type != CardType.normal ||
        firstCard.suit == CardSuit.special) {
      return const GameRuleValidationResult.invalid(
        'Natural Trail cards must be standard suited cards.',
      );
    }

    final rank = firstCard.rank;

    if (naturalCards.any(
      (card) =>
          card.type != CardType.normal ||
          card.rank != rank ||
          card.suit == CardSuit.special,
    )) {
      return const GameRuleValidationResult.invalid(
        'All natural cards in a Trail must have the same rank.',
      );
    }

    final naturalSuits = naturalCards.map((card) => card.suit).toSet();

    if (naturalSuits.length != naturalCards.length) {
      return const GameRuleValidationResult.invalid(
        'Trail cards must have different suits.',
      );
    }

    if (naturalCards.length + wildcards.length != 3) {
      return const GameRuleValidationResult.invalid(
        'Invalid Trail card count.',
      );
    }

    return const GameRuleValidationResult.valid();
  }
}
