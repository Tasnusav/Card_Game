import '../../../../cards/manager/card_zone_manager.dart';
import '../../../../game_engine/enums/turn_direction.dart';
import '../../../../game_engine/managers/turn_manager.dart';
import '../../../../game_engine/models/game_rules.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../managers/marriage_turn_progress_manager.dart';
import '../marriage_game_state.dart';

class MarriageTurnService {
  final CardZoneManager cardZoneManager;
  final TurnManager turnManager;
  final MarriageTurnProgressManager turnProgressManager;

  const MarriageTurnService({
    required this.cardZoneManager,
    required this.turnManager,
    required this.turnProgressManager,
  });

  GameRuleValidationResult validateEndTurn({
    required GameRules rules,
    required MarriageGameState gameState,
    required String playerId,
  }) {
    if (!turnManager.hasStarted) {
      return const GameRuleValidationResult.invalid(
        'The turn manager has not started.',
      );
    }

    if (turnManager.currentPlayer.id != playerId) {
      return const GameRuleValidationResult.invalid(
        'It is not this player\'s turn.',
      );
    }

    if (gameState.resignedPlayerIds.contains(playerId)) {
      return const GameRuleValidationResult.invalid(
        'A resigned player cannot end a turn.',
      );
    }

    if (!turnProgressManager.canEndTurn(playerId)) {
      return const GameRuleValidationResult.invalid(
        'You must draw and discard before ending your turn.',
      );
    }

    final hand = cardZoneManager.getPlayerHand(playerId);

    if (hand.length != rules.cardsPerPlayer) {
      return GameRuleValidationResult.invalid(
        'The player must have exactly ${rules.cardsPerPlayer} cards after discarding.',
      );
    }

    return const GameRuleValidationResult.valid();
  }

  GameRuleValidationResult endTurn({
    required GameRules rules,
    required MarriageGameState gameState,
    required String playerId,
  }) {
    final validation = validateEndTurn(
      rules: rules,
      gameState: gameState,
      playerId: playerId,
    );

    if (!validation.isValid) {
      return validation;
    }

    final players = turnManager.players;
    final currentIndex = players.indexWhere((player) => player.id == playerId);

    if (currentIndex == -1) {
      return const GameRuleValidationResult.invalid(
        'Current player was not found.',
      );
    }

    final direction = turnManager.direction;
    final step = direction == TurnDirection.clockwise ? 1 : -1;

    for (var distance = 1; distance < players.length; distance++) {
      final nextIndex = (currentIndex + step * distance) % players.length;

      final normalizedIndex = (nextIndex + players.length) % players.length;

      final nextPlayer = players[normalizedIndex];

      if (gameState.resignedPlayerIds.contains(nextPlayer.id)) {
        continue;
      }

      turnManager.nextTurn(skipCount: distance - 1);
      turnProgressManager.beginTurn(nextPlayer.id);

      return const GameRuleValidationResult.valid();
    }

    return const GameRuleValidationResult.invalid(
      'No other active player is available. The game must be finished.',
    );
  }
}
