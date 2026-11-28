import '../../../../cards/manager/card_zone_manager.dart';
import '../../../../game_engine/managers/turn_manager.dart';
import '../../../../game_engine/models/game_rules.dart';
import '../../../../game_engine/services/card_movement_result.dart';
import '../../../../game_engine/services/card_movement_service.dart';
import '../managers/marriage_turn_progress_manager.dart';
import '../managers/marriage_turn_rules.dart';
import '../marriage_game_state.dart';
import 'marriage_discard_recycle_rules.dart';

class MarriageDrawService {
  final CardZoneManager cardZoneManager;
  final CardMovementService cardMovementService;
  final TurnManager turnManager;
  final MarriageTurnRules turnRules;
  final MarriageDiscardRecycleRules discardRecycleRules;
  final MarriageTurnProgressManager turnProgressManager;

  const MarriageDrawService({
    required this.cardZoneManager,
    required this.cardMovementService,
    required this.turnManager,
    required this.turnRules,
    required this.discardRecycleRules,
    required this.turnProgressManager,
  });

  CardMovementResult drawFromDeck({
    required GameRules rules,
    required MarriageGameState gameState,
    required String playerId,
    int? seed,
  }) {
    final validation = turnRules.validatePlayerTurn(
      gameState: gameState,
      turnManager: turnManager,
      requestedPlayerId: playerId,
    );

    if (!validation.isValid) {
      return CardMovementResult.failure(
        validation.reason ?? 'Invalid player turn.',
      );
    }

    if (!turnProgressManager.canDraw(playerId)) {
      return CardMovementResult.failure(
        'You have already drawn during this turn or it is not your turn stage.',
      );
    }

    final playerHand = cardZoneManager.getPlayerHand(playerId);

    if (playerHand.length != rules.cardsPerPlayer) {
      return CardMovementResult.failure(
        'You must have exactly ${rules.cardsPerPlayer} cards before drawing.',
      );
    }

    final result = cardMovementService.drawCards(
      playerId: playerId,
      count: 1,
      recycleRule: discardRecycleRules.canRecycleDiscard,
      seed: seed,
    );

    if (result.success) {
      turnProgressManager.markDrawCompleted(playerId);
    }

    return result;
  }
}
