import '../../../../cards/manager/card_zone_manager.dart';
import '../../../../cards/models/cards.dart';
import '../../../../game_engine/managers/turn_manager.dart';
import '../../../../game_engine/models/game_rules.dart';
import '../../../../game_engine/services/card_movement_result.dart';
import '../../../../game_engine/services/card_movement_service.dart';
import '../managers/marriage_maal_manager.dart';
import '../managers/marriage_turn_progress_manager.dart';
import '../managers/marriage_turn_rules.dart';
import '../marriage_game_state.dart';

class MarriageDiscardService {
  final CardZoneManager cardZoneManager;
  final CardMovementService cardMovementService;
  final TurnManager turnManager;
  final MarriageTurnRules turnRules;
  final MarriageTurnProgressManager turnProgressManager;

  const MarriageDiscardService({
    required this.cardZoneManager,
    required this.cardMovementService,
    required this.turnManager,
    required this.turnRules,
    required this.turnProgressManager,
  });

  CardMovementResult discardCard({
    required GameRules rules,
    required MarriageGameState gameState,
    required String playerId,
    required String cardId,
  }) {
    final turnValidation = turnRules.validatePlayerTurn(
      gameState: gameState,
      turnManager: turnManager,
      requestedPlayerId: playerId,
    );

    if (!turnValidation.isValid) {
      return CardMovementResult.failure(
        turnValidation.reason ?? 'Invalid player turn.',
      );
    }

    if (!turnProgressManager.canDiscard(playerId)) {
      return CardMovementResult.failure(
        'You must draw exactly one card before discarding.',
      );
    }

    final playerHand = cardZoneManager.getPlayerHand(playerId);
    final expectedHandSize = rules.cardsPerPlayer + 1;

    if (playerHand.length != expectedHandSize) {
      return CardMovementResult.failure(
        'You must have exactly $expectedHandSize cards before discarding.',
      );
    }

    final selectedCards = playerHand.where((card) => card.id == cardId);

    if (selectedCards.isEmpty) {
      return CardMovementResult.failure(
        'You do not have this card in your hand.',
      );
    }

    final selectedCard = selectedCards.first;

    final lockedCardIds = gameState.getLockedCardIds(playerId);

    final pendingShow = gameState.pendingShowsByPlayer[playerId];

    final pendingShowCardIds = pendingShow == null
        ? <String>{}
        : pendingShow.combinations
              .expand((combination) => combination.cards)
              .map((card) => card.id)
              .toSet();

    if (pendingShowCardIds.contains(selectedCard.id)) {
      return CardMovementResult.failure(
        'You cannot discard a card used in your submitted show.',
      );
    }
    if (lockedCardIds.contains(selectedCard.id)) {
      return CardMovementResult.failure(
        'You cannot discard a card from your locked combinations.',
      );
    }

    final hasSeenMaal = gameState.playersWhoHaveSeenMaal.contains(playerId);

    if (selectedCard.rank == CardRank.joker ||
        selectedCard.rank == CardRank.superman) {
      return CardMovementResult.failure(
        'You cannot discard Joker or Superman after seeing Maal.',
      );
    }

    if (hasSeenMaal) {
      final maal = gameState.maal;

      if (maal == null) {
        return CardMovementResult.failure('Maal information is missing.');
      }

      final maalManager = MarriageMaalManager(maal: maal);

      if (maalManager.isMaal(selectedCard)) {
        return CardMovementResult.failure(
          'You cannot discard a Maal card after seeing Maal.',
        );
      }
    }

    final result = cardMovementService.discardCards(
      rules: rules,
      playerId: playerId,
      cardIds: [cardId],
    );

    if (result.success) {
      turnProgressManager.markDiscardCompleted(playerId);
    }

    return result;
  }
}
