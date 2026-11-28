import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';

class MarriageJokerSetValidator {
  const MarriageJokerSetValidator();

  GameRuleValidationResult validate(List<Card> cards) {
    if (cards.length != 3) {
      return const GameRuleValidationResult.invalid(
        'The special combination must contain exactly 3 cards.',
      );
    }

    final uniqueIds = cards.map((card) => card.id).toSet();

    if (uniqueIds.length != 3) {
      return const GameRuleValidationResult.invalid(
        'The combination must contain three different physical cards.',
      );
    }

    final jokerCount = cards
        .where((card) => card.rank == CardRank.joker)
        .length;

    final supermanCount = cards
        .where((card) => card.rank == CardRank.superman)
        .length;

    if (jokerCount != 2 || supermanCount != 1) {
      return const GameRuleValidationResult.invalid(
        'The special combination requires exactly 2 Jokers and 1 Superman.',
      );
    }

    return const GameRuleValidationResult.valid();
  }
}
