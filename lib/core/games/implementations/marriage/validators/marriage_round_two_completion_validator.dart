import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../enums/marriage_combination_type.dart';
import '../enums/marriage_phase.dart';
import '../enums/marriage_qualification_route.dart';
import '../models/marriage_combination.dart';
import 'marriage_combination_validator.dart';

class MarriageRoundTwoCompletionValidator {
  final MarriageCombinationValidator combinationValidator;

  const MarriageRoundTwoCompletionValidator({
    required this.combinationValidator,
  });

  GameRuleValidationResult validate({
    required MarriageQualificationRoute route,
    required List<MarriageCombination> lockedInitialCombinations,
    required List<MarriageCombination> additionalCombinations,
  }) {
    if (lockedInitialCombinations.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'The players initial qualification combinations are missing.',
      );
    }

    if (route == MarriageQualificationRoute.normalSets) {
      return _validateNormalRoute(
        lockedInitialCombinations: lockedInitialCombinations,
        additionalCombinations: additionalCombinations,
      );
    }

    return _validateDubleeRoute(
      lockedInitialCombinations: lockedInitialCombinations,
      additionalCombinations: additionalCombinations,
    );
  }

  GameRuleValidationResult _validateNormalRoute({
    required List<MarriageCombination> lockedInitialCombinations,
    required List<MarriageCombination> additionalCombinations,
  }) {
    if (lockedInitialCombinations.length != 3 ||
        lockedInitialCombinations.any(
          (combination) =>
              combination.type == MarriageCombinationType.dublee ||
              combination.type == MarriageCombinationType.trail,
        )) {
      return const GameRuleValidationResult.invalid(
        'The normal route must have exactly 3 locked qualifying sets.',
      );
    }

    final allCombinations = [
      ...lockedInitialCombinations,
      ...additionalCombinations,
    ];

    final usedCardIds = <String>{};

    for (final combination in allCombinations) {
      for (final card in combination.cards) {
        if (!usedCardIds.add(card.id)) {
          return const GameRuleValidationResult.invalid(
            'A physical card cannot be reused in multiple combinations.',
          );
        }
      }
    }

    if (usedCardIds.length != 21) {
      return GameRuleValidationResult.invalid(
        'The normal route must arrange all 21 cards into valid sets. '
        'Currently arranged: ${usedCardIds.length}.',
      );
    }

    for (final combination in additionalCombinations) {
      final eligibleWildcards = combination.cards
          .where(
            (card) =>
                card.rank.name == 'joker' ||
                card.rank.name == 'superman' ||
                combinationValidator.maalManager.isMaal(card),
          )
          .map((card) => card.id)
          .toSet();

      final result = combinationValidator.validate(
        combination: combination,
        phase: MarriagePhase.secondRound,
        eligibleWildcardCardIds: eligibleWildcards,
      );

      if (!result.isValid) {
        return result;
      }
    }

    return const GameRuleValidationResult.valid();
  }

  GameRuleValidationResult _validateDubleeRoute({
    required List<MarriageCombination> lockedInitialCombinations,
    required List<MarriageCombination> additionalCombinations,
  }) {
    if (lockedInitialCombinations.length != 7 ||
        lockedInitialCombinations.any(
          (combination) => combination.type != MarriageCombinationType.dublee,
        )) {
      return const GameRuleValidationResult.invalid(
        'The Dublee route must have exactly 7 locked initial Dublees.',
      );
    }

    if (additionalCombinations.length != 1 ||
        additionalCombinations.single.type != MarriageCombinationType.dublee) {
      return const GameRuleValidationResult.invalid(
        'The Dublee route requires exactly 1 additional Dublee.',
      );
    }

    final usedCardIds = <String>{};

    for (final combination in [
      ...lockedInitialCombinations,
      ...additionalCombinations,
    ]) {
      for (final card in combination.cards) {
        if (!usedCardIds.add(card.id)) {
          return const GameRuleValidationResult.invalid(
            'A physical card cannot be reused in multiple Dublees.',
          );
        }
      }
    }

    return combinationValidator.validate(
      combination: additionalCombinations.single,
      phase: MarriagePhase.secondRound,
    );
  }
}
