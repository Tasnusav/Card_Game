import '../../cards/manager/card_zone_manager.dart';
import '../enums/game_status.dart';
import '../enums/turn_direction.dart';
import '../managers/dealer_manager.dart';
import '../managers/turn_manager.dart';
import '../models/game_state.dart';

class RoundManager {
  final CardZoneManager _cardZoneManager;
  final DealerManager _dealerManager;
  final TurnManager _turnManager;

  RoundManager({
    required this._cardZoneManager,
    required this._dealerManager,
    required this._turnManager,
  });

  /// Prepares the next round without dealing cards.
  ///
  /// GameManager is responsible for dealing and starting the first turn.
  GameState prepareNextRound({
    required GameState currentState,
    required TurnDirection initialTurnDirection,
  }) {
    if (currentState.status != GameStatus.playing) {
      throw StateError(
        'A new round can only be prepared while the match is playing.',
      );
    }

    if (!_dealerManager.hasDealer) {
      throw StateError('The dealer has not been initialized.');
    }

    final currentDealerId = _dealerManager.currentDealer.id;

    final playerIds = currentState.players.map((player) => player.id).toSet();

    if (!playerIds.contains(currentDealerId)) {
      throw StateError('The current dealer does not belong to this match.');
    }

    // Return all cards to the draw pile and shuffle.
    _cardZoneManager.resetForNewRound(shuffle: true);

    // Rotate the dealer according to DealerManager configuration.
    _dealerManager.rotateDealer();

    // Clear the previous round's turn and restore the original direction.
    _turnManager.clearTurns();
    _turnManager.setDirection(initialTurnDirection);

    return currentState.copyWith(
      roundNumber: currentState.roundNumber + 1,
      status: GameStatus.dealing,
      dealerPlayerId: _dealerManager.currentDealer.id,
      clearCurrentPlayerId: true,
      clearFinishedAt: true,
      turnDirection: initialTurnDirection,
    );
  }
}
