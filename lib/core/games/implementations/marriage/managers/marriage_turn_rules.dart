import '../../../../game_engine/managers/turn_manager.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../marriage_game_state.dart';

class MarriageTurnRules {
  const MarriageTurnRules();

  /// Validates whether the requested player can take the current turn.
  GameRuleValidationResult validatePlayerTurn({
    required MarriageGameState gameState,
    required TurnManager turnManager,
    required String requestedPlayerId,
  }) {
    if (!turnManager.hasStarted) {
      return const GameRuleValidationResult.invalid(
        'The turn manager has not started.',
      );
    }

    if (turnManager.currentPlayer.id != requestedPlayerId) {
      return const GameRuleValidationResult.invalid(
        'It is not this player\'s turn.',
      );
    }

    if (gameState.resignedPlayerIds.contains(requestedPlayerId)) {
      return const GameRuleValidationResult.invalid(
        'A resigned player cannot take a turn.',
      );
    }

    return const GameRuleValidationResult.valid();
  }

  /// Validates whether the current player can pick up a discard.
  ///
  /// Only the discard made by the immediately preceding player is allowed.
  GameRuleValidationResult validateDiscardPickup({
    required MarriageGameState gameState,
    required TurnManager turnManager,
    required String requestedPlayerId,
    required String discardOwnerPlayerId,
  }) {
    final turnResult = validatePlayerTurn(
      gameState: gameState,
      turnManager: turnManager,
      requestedPlayerId: requestedPlayerId,
    );

    if (!turnResult.isValid) {
      return turnResult;
    }

    if (requestedPlayerId == discardOwnerPlayerId) {
      return const GameRuleValidationResult.invalid(
        'A player cannot pick up their own discard.',
      );
    }

    if (gameState.resignedPlayerIds.contains(discardOwnerPlayerId)) {
      return const GameRuleValidationResult.invalid(
        'A resigned player\'s discard cannot be picked up.',
      );
    }

    final previousPlayerId = turnManager.previousPlayerId;

    if (previousPlayerId == null || discardOwnerPlayerId != previousPlayerId) {
      return const GameRuleValidationResult.invalid(
        'Only the immediately preceding player\'s discard can be picked up.',
      );
    }

    return const GameRuleValidationResult.valid();
  }
}
