import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';

/// Validates a Tunnela made from all three physical Jokers.
class MarriageJokerTunnelaValidator {
  const MarriageJokerTunnelaValidator();

  GameRuleValidationResult validate(List<Card> cards) {
    if (cards.length != 3) {
      return const GameRuleValidationResult.invalid(
        'A Joker Tunnela must contain exactly 3 Jokers.',
      );
    }

    if (cards.map((card) => card.id).toSet().length != 3) {
      return const GameRuleValidationResult.invalid(
        'A Joker Tunnela must contain three different physical cards.',
      );
    }

    if (cards.any((card) => card.rank != CardRank.joker)) {
      return const GameRuleValidationResult.invalid(
        'A Joker Tunnela must contain exactly three Jokers and no other cards.',
      );
    }

    return const GameRuleValidationResult.valid();
  }
}
