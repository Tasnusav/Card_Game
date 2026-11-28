import '../../../../game_engine/managers/turn_manager.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../enums/marriage_phase.dart';
import '../marriage_game_state.dart';
import '../models/marriage_combination.dart';
import '../models/marriage_round_two_completion_result.dart';
import '../validators/marriage_round_two_completion_validator.dart';
import 'marriage_deal_end_manager.dart';

class MarriageRoundTwoCompletionManager {
  final MarriageRoundTwoCompletionValidator completionValidator;
  final MarriageDealEndManager dealEndManager;

  const MarriageRoundTwoCompletionManager({
    required this.completionValidator,
    required this.dealEndManager,
  });

  MarriageRoundTwoCompletionResult complete({
    required String playerId,
    required MarriageGameState currentState,
    required TurnManager turnManager,
    required List<MarriageCombination> additionalCombinations,
  }) {
    if (currentState.isDealFinished) {
      return MarriageRoundTwoCompletionResult(
        validationResult: const GameRuleValidationResult.invalid(
          'The deal has already finished.',
        ),
        gameState: currentState,
      );
    }
    final playerExists = turnManager.players.any(
      (player) => player.id == playerId,
    );

    if (!playerExists) {
      return MarriageRoundTwoCompletionResult(
        validationResult: const GameRuleValidationResult.invalid(
          'Player not found in this match.',
        ),
        gameState: currentState,
      );
    }
    if (currentState.resignedPlayerIds.contains(playerId)) {
      return MarriageRoundTwoCompletionResult(
        validationResult: const GameRuleValidationResult.invalid(
          'A resigned player cannot complete the deal.',
        ),
        gameState: currentState,
      );
    }

    if (currentState.finishedPlayerIds.contains(playerId)) {
      return MarriageRoundTwoCompletionResult(
        validationResult: const GameRuleValidationResult.invalid(
          'This player has already completed Round 2.',
        ),
        gameState: currentState,
      );
    }

    if (currentState.getPhaseForPlayer(playerId) != MarriagePhase.secondRound) {
      return MarriageRoundTwoCompletionResult(
        validationResult: const GameRuleValidationResult.invalid(
          'This player has not qualified for Round 2.',
        ),
        gameState: currentState,
      );
    }

    final route = currentState.getQualificationRoute(playerId);
    final lockedCombinations = currentState.getLockedCombinations(playerId);

    if (route == null || lockedCombinations.isEmpty) {
      return MarriageRoundTwoCompletionResult(
        validationResult: const GameRuleValidationResult.invalid(
          'The player’s initial qualification data is missing.',
        ),
        gameState: currentState,
      );
    }

    final validationResult = completionValidator.validate(
      route: route,
      lockedInitialCombinations: lockedCombinations,
      additionalCombinations: additionalCombinations,
    );

    if (!validationResult.isValid) {
      return MarriageRoundTwoCompletionResult(
        validationResult: validationResult,
        gameState: currentState,
      );
    }

    final updatedFinishedPlayerIds = {
      ...currentState.finishedPlayerIds,
      playerId,
    };

    final updatedAdditionalCombinations =
        Map<String, List<MarriageCombination>>.from(
            currentState.additionalCompletedCombinationsByPlayer,
          )
          ..[playerId] = List<MarriageCombination>.unmodifiable(
            additionalCombinations.map(
              (combination) => MarriageCombination(
                type: combination.type,
                cards: List.unmodifiable(combination.cards),
              ),
            ),
          );

    final stateWithFinishedPlayer = currentState.copyWith(
      finishedPlayerIds: updatedFinishedPlayerIds,
      additionalCompletedCombinationsByPlayer: updatedAdditionalCombinations,
    );

    final completedState = dealEndManager.completeBySuccessfulShow(
      currentState: stateWithFinishedPlayer,
      turnManager: turnManager,
      playerId: playerId,
    );

    return MarriageRoundTwoCompletionResult(
      validationResult: validationResult,
      gameState: completedState,
    );
  }
}
