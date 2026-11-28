import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../enums/marriage_combination_type.dart';
import '../enums/marriage_phase.dart';
import '../models/marriage_combination.dart';
import 'marriage_combination_validator.dart';

class MarriageQualificationValidator {
  final MarriageCombinationValidator combinationValidator;

  const MarriageQualificationValidator({required this.combinationValidator});

  GameRuleValidationResult validate({
    required MarriagePhase phase,
    required List<MarriageCombination> combinations,
  }) {
    if (phase != MarriagePhase.firstRound) {
      return const GameRuleValidationResult.invalid(
        'Initial qualification is allowed only in Round 1.',
      );
    }

    if (combinations.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'No combinations were provided.',
      );
    }

    final usedCardIds = <String>{};

    for (final combination in combinations) {
      for (final card in combination.cards) {
        if (!usedCardIds.add(card.id)) {
          return const GameRuleValidationResult.invalid(
            'A physical card cannot be used in multiple combinations.',
          );
        }
      }
    }

    var normalSetCount = 0;
    var dubleeCount = 0;

    for (final combination in combinations) {
      final result = combinationValidator.validate(
        combination: combination,
        phase: MarriagePhase.firstRound,
      );

      if (!result.isValid) {
        return result;
      }

      switch (combination.type) {
        case MarriageCombinationType.pureSequence:
        case MarriageCombinationType.dirtySequence:
        case MarriageCombinationType.tunnela:
        case MarriageCombinationType.jokerSet:
        case MarriageCombinationType.jokerTunnela:
          normalSetCount++;
          break;

        case MarriageCombinationType.dublee:
          dubleeCount++;
          break;

        case MarriageCombinationType.trail:
          return const GameRuleValidationResult.invalid(
            'Trail cannot be used for Round 1 qualification.',
          );
      }
    }

    // Normal qualification requires exactly 3 sets.
    // A player cannot submit 4 or more sets to bypass this restriction.
    if (normalSetCount == 3 && dubleeCount == 0 && combinations.length == 3) {
      return const GameRuleValidationResult.valid();
    }

    // The separate Dublee route requires exactly 7 Dublees.
    if (dubleeCount == 7 && normalSetCount == 0 && combinations.length == 7) {
      return const GameRuleValidationResult.valid();
    }

    return const GameRuleValidationResult.invalid(
      'Round 1 requires exactly 3 normal qualifying sets '
      'or exactly 7 Dublees.',
    );
  }
}
