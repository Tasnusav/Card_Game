import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../models/marriage_combination.dart';

class MarriagePlayerHandValidator {
  const MarriagePlayerHandValidator();
  // GameRuleValidationResult validateHandSize({
  //   required List<Card> playerHand,
  //   required int expectedSize,
  // }) {
  //   if (playerHand.length != expectedSize) {
  //     return GameRuleValidationResult.invalid(
  //       'You must have exactly $expectedSize cards in your hand.',
  //     );
  //   }

  //   return const GameRuleValidationResult.valid();
  // }
  GameRuleValidationResult validateHandSize({
    required List<Card> playerHand,
    required int expectedSize,
    bool allowOneExtraCard = false,
  }) {
    final validSize =
        playerHand.length == expectedSize ||
        (allowOneExtraCard && playerHand.length == expectedSize + 1);

    if (!validSize) {
      return GameRuleValidationResult.invalid(
        allowOneExtraCard
            ? 'You must have $expectedSize or ${expectedSize + 1} cards in your hand.'
            : 'You must have exactly $expectedSize cards in your hand.',
      );
    }

    return const GameRuleValidationResult.valid();
  }

  GameRuleValidationResult validate({
    required List<Card> playerHand,
    required List<MarriageCombination> combinations,
  }) {
    final handById = {for (final card in playerHand) card.id: card};

    for (final combination in combinations) {
      for (final card in combination.cards) {
        final ownedCard = handById[card.id];

        if (ownedCard == null) {
          return const GameRuleValidationResult.invalid(
            'A combination contains a card that is not in the player hand.',
          );
        }

        if (ownedCard.rank != card.rank ||
            ownedCard.suit != card.suit ||
            ownedCard.type != card.type ||
            ownedCard.value != card.value) {
          return const GameRuleValidationResult.invalid(
            'A submitted card does not match the actual physical card.',
          );
        }
      }
    }

    return const GameRuleValidationResult.valid();
  }
}
