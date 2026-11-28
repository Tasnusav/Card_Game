import '../models/game_rules.dart';
import '../enums/discard_pickup_mode.dart';
import 'game_rule_validation_result.dart';

class GameRuleValidator {
  const GameRuleValidator();

  // --------------------------------------------------
  // PLAYER COUNT VALIDATION
  // --------------------------------------------------

  GameRuleValidationResult validatePlayerCount({
    required GameRules rules,
    required int playerCount,
  }) {
    if (playerCount < rules.minPlayers) {
      return GameRuleValidationResult.invalid(
        'At least ${rules.minPlayers} players are required.',
      );
    }

    if (playerCount > rules.maxPlayers) {
      return GameRuleValidationResult.invalid(
        'Maximum ${rules.maxPlayers} players are allowed.',
      );
    }

    if (!rules.canDistributeTo(playerCount)) {
      return GameRuleValidationResult.invalid(
        'There are not enough cards for $playerCount players.',
      );
    }

    return const GameRuleValidationResult.valid();
  }

  // --------------------------------------------------
  // CARD THROW VALIDATION
  // --------------------------------------------------

  GameRuleValidationResult validateCardThrow({
    required GameRules rules,
    required List<String> cardIds,
  }) {
    if (cardIds.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'You must select at least one card.',
      );
    }

    if (cardIds.toSet().length != cardIds.length) {
      return const GameRuleValidationResult.invalid(
        'Duplicate cards cannot be thrown.',
      );
    }

    if (!rules.allowMultipleCardThrowing && cardIds.length > 1) {
      return const GameRuleValidationResult.invalid(
        'This game allows only one card per throw.',
      );
    }

    if (cardIds.length > rules.maxCardsPerThrow) {
      return GameRuleValidationResult.invalid(
        'You can throw a maximum of '
        '${rules.maxCardsPerThrow} cards at once.',
      );
    }

    return const GameRuleValidationResult.valid();
  }

  // --------------------------------------------------
  // DISCARD PICKUP VALIDATION
  // --------------------------------------------------

  GameRuleValidationResult validateDiscardPickup({
    required GameRules rules,
    required String playerId,
    required List<String> cardIds,

    // Maps each discarded card ID to the player who discarded it.
    required Map<String, String> discardedByPlayerId,

    // ID of the latest discarded card.
    required String? topDiscardCardId,
  }) {
    if (playerId.trim().isEmpty) {
      return const GameRuleValidationResult.invalid('Invalid player ID.');
    }

    if (cardIds.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'You must select at least one discarded card.',
      );
    }

    if (cardIds.toSet().length != cardIds.length) {
      return const GameRuleValidationResult.invalid(
        'Duplicate cards cannot be picked up.',
      );
    }

    if (rules.discardPickupMode == DiscardPickupMode.none) {
      return const GameRuleValidationResult.invalid(
        'Picking up discarded cards is not allowed.',
      );
    }

    // Check whether every requested card is actually discarded.
    for (final cardId in cardIds) {
      if (!discardedByPlayerId.containsKey(cardId)) {
        return GameRuleValidationResult.invalid(
          'Card $cardId is not in the discard pile.',
        );
      }
    }

    // Top-only pickup must contain exactly the latest discarded card.
    if (rules.discardPickupMode == DiscardPickupMode.topOnly) {
      if (cardIds.length != 1 || cardIds.first != topDiscardCardId) {
        return const GameRuleValidationResult.invalid(
          'You can only pick up the latest discarded card.',
        );
      }
    }

    // Check whether the player is allowed to pick up
    // their own or another player's discarded cards.
    for (final cardId in cardIds) {
      final discardedBy = discardedByPlayerId[cardId]!;

      final isOwnDiscard = discardedBy == playerId;

      if (isOwnDiscard && !rules.canPickupOwnDiscard) {
        return const GameRuleValidationResult.invalid(
          'You cannot pick up your own discarded cards.',
        );
      }

      if (!isOwnDiscard && !rules.canPickupOpponentDiscard) {
        return const GameRuleValidationResult.invalid(
          'You cannot pick up another player\'s discarded cards.',
        );
      }
    }

    return const GameRuleValidationResult.valid();
  }
}
