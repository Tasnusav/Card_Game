import '../../../../game_engine/managers/turn_manager.dart';
import '../enums/marriage_phase.dart';
import '../marriage_game_state.dart';
import '../models/marriage_deal_result.dart';

class MarriageDealEndManager {
  const MarriageDealEndManager();

  List<String> getActivePlayerIds({
    required MarriageGameState gameState,
    required TurnManager turnManager,
  }) {
    return turnManager.players
        .where((player) => !gameState.resignedPlayerIds.contains(player.id))
        .map((player) => player.id)
        .toList(growable: false);
  }

  bool hasDealEnded({
    required MarriageGameState gameState,
    required TurnManager turnManager,
  }) {
    if (gameState.dealEndReason != null) {
      return true;
    }

    return getActivePlayerIds(
          gameState: gameState,
          turnManager: turnManager,
        ).length <=
        1;
  }

  String? getLastActivePlayerId({
    required MarriageGameState gameState,
    required TurnManager turnManager,
  }) {
    final activePlayerIds = getActivePlayerIds(
      gameState: gameState,
      turnManager: turnManager,
    );

    return activePlayerIds.length == 1 ? activePlayerIds.first : null;
  }

  /// Completes a deal after a player successfully finishes.
  ///
  /// This is deliberately separate from qualification/Maal revelation.
  MarriageGameState completeBySuccessfulShow({
    required MarriageGameState currentState,
    required TurnManager turnManager,
    required String playerId,
  }) {
    if (currentState.dealEndReason != null) {
      throw StateError('The deal has already ended.');
    }

    final playerExists = turnManager.players.any(
      (player) => player.id == playerId,
    );

    if (!playerExists) {
      throw ArgumentError('Player not found: $playerId');
    }

    if (currentState.resignedPlayerIds.contains(playerId)) {
      throw StateError('A resigned player cannot finish the deal.');
    }

    if (!currentState.qualifiedPlayerIds.contains(playerId)) {
      throw StateError('A player must qualify before finishing the deal.');
    }

    return currentState.copyWith(
      phase: MarriagePhase.finished,
      dealEndReason: MarriageDealEndReason.successfulShow,
      dealWinnerPlayerId: playerId,
    );
  }

  /// Completes a deal if a resignation leaves one or zero active players.
  MarriageGameState completeAfterResignation({
    required MarriageGameState currentState,
    required TurnManager turnManager,
  }) {
    if (currentState.dealEndReason != null) {
      return currentState;
    }

    final activePlayerIds = getActivePlayerIds(
      gameState: currentState,
      turnManager: turnManager,
    );

    if (activePlayerIds.length > 1) {
      return currentState;
    }

    final hasLastPlayer = activePlayerIds.length == 1;

    return currentState.copyWith(
      phase: MarriagePhase.finished,
      dealEndReason: hasLastPlayer
          ? MarriageDealEndReason.lastPlayerRemaining
          : MarriageDealEndReason.noActivePlayers,
      dealWinnerPlayerId: hasLastPlayer ? activePlayerIds.first : null,
      clearDealWinner: !hasLastPlayer,
    );
  }
}
