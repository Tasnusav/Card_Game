import '../../cards/manager/card_zone_manager.dart';
import '../models/game_rules.dart';
import '../validators/game_rule_validator.dart';
import 'card_movement_result.dart';
import '../../cards/models/discarded_card.dart';

class CardMovementService {
  final CardZoneManager _cardZoneManager;
  final GameRuleValidator _ruleValidator;

  const CardMovementService({
    required this._cardZoneManager,
    required this._ruleValidator,
  });

  // const CardMovementService({
  //   required CardZoneManager cardZoneManager,
  //   required GameRuleValidator ruleValidator,
  // }) : _cardZoneManager = cardZoneManager,
  //      _ruleValidator = ruleValidator;
  // --------------------------------------------------
  // DRAW CARDS
  // --------------------------------------------------

  // CardMovementResult drawCards({required String playerId, required int count}) {
  //   if (playerId.trim().isEmpty) {
  //     return CardMovementResult.failure('Invalid player ID.');
  //   }

  //   if (count <= 0) {
  //     return CardMovementResult.failure(
  //       'The number of cards to draw must be greater than zero.',
  //     );
  //   }

  //   try {
  //     final cards = _cardZoneManager.drawManyToPlayer(
  //       playerId: playerId,
  //       count: count,
  //     );

  //     return CardMovementResult.success(
  //       message: '$count card(s) drawn successfully.',
  //       cards: cards,
  //     );
  //   } catch (e) {
  //     return CardMovementResult.failure(e.toString());
  //   }
  // }

  CardMovementResult drawCards({
    required String playerId,
    required int count,
    bool Function(DiscardedCard discard, DiscardedCard topCard)? recycleRule,
    int? seed,
  }) {
    if (playerId.trim().isEmpty) {
      return CardMovementResult.failure('Invalid player ID.');
    }

    if (count <= 0) {
      return CardMovementResult.failure(
        'The number of cards to draw must be greater than zero.',
      );
    }

    try {
      final cards = _cardZoneManager.drawManyToPlayer(
        playerId: playerId,
        count: count,
        recycleRule: recycleRule,
        seed: seed,
      );

      return CardMovementResult.success(
        message: '$count card(s) drawn successfully.',
        cards: cards,
      );
    } catch (e) {
      return CardMovementResult.failure(e.toString());
    }
  }
  // --------------------------------------------------
  // DISCARD / THROW CARDS
  // --------------------------------------------------

  CardMovementResult discardCards({
    required GameRules rules,
    required String playerId,
    required List<String> cardIds,
  }) {
    if (playerId.trim().isEmpty) {
      return CardMovementResult.failure('Invalid player ID.');
    }

    // Validate the throwing rules.
    final validation = _ruleValidator.validateCardThrow(
      rules: rules,
      cardIds: cardIds,
    );

    if (!validation.isValid) {
      return CardMovementResult.failure(
        validation.reason ?? 'Invalid card throw.',
      );
    }

    // Check that every selected card belongs to the player.
    final playerHand = _cardZoneManager.getPlayerHand(playerId);

    final handCardIds = playerHand.map((card) => card.id).toSet();

    for (final cardId in cardIds) {
      if (!handCardIds.contains(cardId)) {
        return CardMovementResult.failure('Player does not own card: $cardId');
      }
    }

    try {
      final discardedCards = cardIds
          .map((cardId) => playerHand.firstWhere((card) => card.id == cardId))
          .toList();

      _cardZoneManager.discardManyFromPlayer(
        playerId: playerId,
        cardIds: cardIds,
      );

      return CardMovementResult.success(
        message: '${cardIds.length} card(s) discarded successfully.',
        cards: discardedCards,
      );
    } catch (e) {
      return CardMovementResult.failure(e.toString());
    }
  }

  // --------------------------------------------------
  // PICK UP DISCARDED CARDS
  // --------------------------------------------------

  CardMovementResult pickUpDiscardedCards({
    required GameRules rules,
    required String playerId,
    required List<String> cardIds,
  }) {
    if (playerId.trim().isEmpty) {
      return CardMovementResult.failure('Invalid player ID.');
    }

    final discardPile = _cardZoneManager.discardPile;

    // Prepare information required by GameRuleValidator.
    final discardedByPlayerId = {
      for (final discard in discardPile)
        discard.card.id: discard.discardedByPlayerId,
    };

    final topDiscardCardId = discardPile.isEmpty
        ? null
        : discardPile.last.card.id;

    // Validate the pickup rules.
    final validation = _ruleValidator.validateDiscardPickup(
      rules: rules,
      playerId: playerId,
      cardIds: cardIds,
      discardedByPlayerId: discardedByPlayerId,
      topDiscardCardId: topDiscardCardId,
    );

    if (!validation.isValid) {
      return CardMovementResult.failure(
        validation.reason ?? 'Invalid discard pickup.',
      );
    }

    try {
      final discardedCards = cardIds.map((cardId) {
        return discardPile
            .firstWhere((discard) => discard.card.id == cardId)
            .card;
      }).toList();

      _cardZoneManager.pickUpDiscardedCards(
        playerId: playerId,
        cardIds: cardIds,
      );

      return CardMovementResult.success(
        message: '${cardIds.length} discarded card(s) picked up successfully.',
        cards: discardedCards,
      );
    } catch (e) {
      return CardMovementResult.failure(e.toString());
    }
  }
}
