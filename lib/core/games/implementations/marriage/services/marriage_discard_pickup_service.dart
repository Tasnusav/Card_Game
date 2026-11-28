import '../../../../cards/manager/card_zone_manager.dart';
import '../../../../game_engine/managers/turn_manager.dart';
import '../../../../game_engine/models/game_rules.dart';
import '../../../../game_engine/services/card_movement_result.dart';
import '../../../../game_engine/services/card_movement_service.dart';
import '../managers/marriage_turn_progress_manager.dart';
import '../managers/marriage_turn_rules.dart';
import '../marriage_game_state.dart';

class MarriageDiscardPickupService {
  final CardZoneManager cardZoneManager;
  final CardMovementService cardMovementService;
  final TurnManager turnManager;
  final MarriageTurnRules turnRules;
  final MarriageTurnProgressManager turnProgressManager;

  const MarriageDiscardPickupService({
    required this.cardZoneManager,
    required this.cardMovementService,
    required this.turnManager,
    required this.turnRules,
    required this.turnProgressManager,
  });

  CardMovementResult pickUpLatestDiscard({
    required GameRules rules,
    required MarriageGameState gameState,
    required String playerId,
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
        'You have already drawn during this turn.',
      );
    }

    final playerHand = cardZoneManager.getPlayerHand(playerId);

    if (playerHand.length != rules.cardsPerPlayer) {
      return CardMovementResult.failure(
        'You must have exactly ${rules.cardsPerPlayer} cards before picking up a discard.',
      );
    }

    final topDiscard = cardZoneManager.topDiscard;

    if (topDiscard == null) {
      return CardMovementResult.failure(
        'There are no discarded cards to pick up.',
      );
    }

    final pickupValidation = turnRules.validateDiscardPickup(
      gameState: gameState,
      turnManager: turnManager,
      requestedPlayerId: playerId,
      discardOwnerPlayerId: topDiscard.discardedByPlayerId,
    );

    if (!pickupValidation.isValid) {
      return CardMovementResult.failure(
        pickupValidation.reason ?? 'Invalid discard pickup.',
      );
    }

    final result = cardMovementService.pickUpDiscardedCards(
      rules: rules,
      playerId: playerId,
      cardIds: [topDiscard.card.id],
    );

    if (result.success) {
      turnProgressManager.markDrawCompleted(playerId);
    }

    return result;
  }
}
