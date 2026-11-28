import '../../../../cards/manager/card_zone_manager.dart';
import '../../../../game_engine/enums/turn_direction.dart';
import '../../../../game_engine/managers/turn_manager.dart';
import '../marriage_game_state.dart';
import 'marriage_deal_end_manager.dart';
import 'marriage_turn_progress_manager.dart';
import '../../../../cards/models/cards.dart';

class MarriageResignationManager {
  final MarriageDealEndManager dealEndManager;
  final MarriageTurnProgressManager turnProgressManager;

  const MarriageResignationManager({
    this.dealEndManager = const MarriageDealEndManager(),
    required this.turnProgressManager,
  });

  MarriageGameState resignPlayer({
    required MarriageGameState currentState,
    required CardZoneManager cardZoneManager,
    required TurnManager turnManager,
    required String playerId,
  }) {
    if (currentState.isDealFinished) {
      throw StateError('The deal has already ended.');
    }

    if (currentState.resignedPlayerIds.contains(playerId)) {
      throw StateError('Player has already resigned.');
    }

    if (!turnManager.players.any((player) => player.id == playerId)) {
      throw ArgumentError('Player not found: $playerId');
    }

    final wasCurrentPlayer =
        turnManager.hasStarted && turnManager.currentPlayer.id == playerId;

    final resignedHand = cardZoneManager.discardPlayerHandAsProtected(
      playerId: playerId,
    );

    final updatedResignedHands = Map<String, List<Card>>.from(
      currentState.resignedPlayerHandsByPlayer,
    );

    updatedResignedHands[playerId] = resignedHand;

    final updatedState = currentState.copyWith(
      resignedPlayerIds: {...currentState.resignedPlayerIds, playerId},
      resignedPlayerHandsByPlayer: updatedResignedHands,
    );

    final completedState = dealEndManager.completeAfterResignation(
      currentState: updatedState,
      turnManager: turnManager,
    );

    if (completedState.isDealFinished) {
      turnManager.clearTurns();
      turnProgressManager.reset();
      return completedState;
    }

    if (!wasCurrentPlayer) {
      return completedState;
    }

    final players = turnManager.players;
    final currentIndex = players.indexWhere((player) => player.id == playerId);

    final step = turnManager.direction == TurnDirection.clockwise ? 1 : -1;

    for (var distance = 1; distance < players.length; distance++) {
      final nextIndex = (currentIndex + step * distance) % players.length;

      final normalizedIndex = (nextIndex + players.length) % players.length;

      final nextPlayer = players[normalizedIndex];

      if (completedState.resignedPlayerIds.contains(nextPlayer.id)) {
        continue;
      }

      turnManager.nextTurn(skipCount: distance - 1);
      turnProgressManager.beginTurn(nextPlayer.id);

      return completedState;
    }

    turnManager.clearTurns();
    turnProgressManager.reset();

    return completedState;
  }

  bool hasPlayerResigned({
    required MarriageGameState gameState,
    required String playerId,
  }) {
    return gameState.resignedPlayerIds.contains(playerId);
  }
}
