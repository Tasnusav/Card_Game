
import 'package:flutter_test/flutter_test.dart';

import 'package:card_game/core/game_engine/models/game_rules.dart';
import 'package:card_game/core/game_engine/validators/game_rule_validator.dart';
import 'package:card_game/core/game_engine/enums/discard_pickup_mode.dart';

void main() {
  const validator = GameRuleValidator();

  final rules = GameRules(
    gameId: 'test_game',
    gameName: 'Test Game',
    minPlayers: 2,
    maxPlayers: 6,
    cardsPerPlayer: 5,
    allowMultipleCardThrowing: true,
    maxCardsPerThrow: 3,
    discardPickupMode: DiscardPickupMode.topOnly,
    canPickupOwnDiscard: false,
    canPickupOpponentDiscard: true,
  );

  group('validatePlayerCount', () {
    test('accepts valid player count', () {
      final result = validator.validatePlayerCount(
        rules: rules,
        playerCount: 4,
      );

      expect(result.isValid, isTrue);
    });

    test('rejects player count below minimum', () {
      final result = validator.validatePlayerCount(
        rules: rules,
        playerCount: 1,
      );

      expect(result.isValid, isFalse);
      expect(result.reason, contains('At least'));
    });

    test('rejects player count above maximum', () {
      final result = validator.validatePlayerCount(
        rules: rules,
        playerCount: 7,
      );

      expect(result.isValid, isFalse);
      expect(result.reason, contains('Maximum'));
    });

    test('rejects player count when there are insufficient cards', () {
      final limitedRules = GameRules(
        gameId: 'limited',
        gameName: 'Limited Game',
        minPlayers: 2,
        maxPlayers: 6,
        cardsPerPlayer: 30,
      );

      final result = validator.validatePlayerCount(
        rules: limitedRules,
        playerCount: 2,
      );

      expect(result.isValid, isFalse);
      expect(result.reason, contains('not enough cards'));
    });
  });

  group('validateCardThrow', () {
    test('accepts a single card', () {
      final result = validator.validateCardThrow(
        rules: rules,
        cardIds: ['card_1'],
      );

      expect(result.isValid, isTrue);
    });

    test('accepts multiple cards within the limit', () {
      final result = validator.validateCardThrow(
        rules: rules,
        cardIds: ['card_1', 'card_2', 'card_3'],
      );

      expect(result.isValid, isTrue);
    });

    test('rejects an empty card list', () {
      final result = validator.validateCardThrow(
        rules: rules,
        cardIds: [],
      );

      expect(result.isValid, isFalse);
    });

    test('rejects duplicate card IDs', () {
      final result = validator.validateCardThrow(
        rules: rules,
        cardIds: ['card_1', 'card_1'],
      );

      expect(result.isValid, isFalse);
      expect(result.reason, contains('Duplicate'));
    });

    test('rejects more cards than the maximum', () {
      final result = validator.validateCardThrow(
        rules: rules,
        cardIds: ['card_1', 'card_2', 'card_3', 'card_4'],
      );

      expect(result.isValid, isFalse);
    });

    test('rejects multiple cards when multiple throwing is disabled', () {
      final singleThrowRules = GameRules(
        gameId: 'single',
        gameName: 'Single Throw Game',
        minPlayers: 2,
        maxPlayers: 4,
        cardsPerPlayer: 5,
      );

      final result = validator.validateCardThrow(
        rules: singleThrowRules,
        cardIds: ['card_1', 'card_2'],
      );

      expect(result.isValid, isFalse);
    });
  });

  group('validateDiscardPickup', () {
    const discardOwners = {
      'card_1': 'player_1',
      'card_2': 'player_2',
      'card_3': 'player_2',
    };

    test('allows picking up the top opponent discard', () {
      final result = validator.validateDiscardPickup(
        rules: rules,
        playerId: 'player_1',
        cardIds: ['card_3'],
        discardedByPlayerId: discardOwners,
        topDiscardCardId: 'card_3',
      );

      expect(result.isValid, isTrue);
    });

    test('rejects picking up own discard when disabled', () {
      final result = validator.validateDiscardPickup(
        rules: rules,
        playerId: 'player_1',
        cardIds: ['card_1'],
        discardedByPlayerId: discardOwners,
        topDiscardCardId: 'card_1',
      );

      expect(result.isValid, isFalse);
      expect(result.reason, contains('own discarded'));
    });

    test('rejects picking up an older discard in top-only mode', () {
      final result = validator.validateDiscardPickup(
        rules: rules,
        playerId: 'player_1',
        cardIds: ['card_2'],
        discardedByPlayerId: discardOwners,
        topDiscardCardId: 'card_3',
      );

      expect(result.isValid, isFalse);
    });

    test('rejects picking up multiple cards in top-only mode', () {
      final result = validator.validateDiscardPickup(
        rules: rules,
        playerId: 'player_1',
        cardIds: ['card_2', 'card_3'],
        discardedByPlayerId: discardOwners,
        topDiscardCardId: 'card_3',
      );

      expect(result.isValid, isFalse);
    });

    test('rejects a card that is not in the discard pile', () {
      final result = validator.validateDiscardPickup(
        rules: rules,
        playerId: 'player_1',
        cardIds: ['unknown_card'],
        discardedByPlayerId: discardOwners,
        topDiscardCardId: 'card_3',
      );

      expect(result.isValid, isFalse);
      expect(result.reason, contains('not in the discard pile'));
    });

    test('rejects pickup when discard pickup is disabled', () {
      final noPickupRules = GameRules(
        gameId: 'no_pickup',
        gameName: 'No Pickup Game',
        minPlayers: 2,
        maxPlayers: 4,
        cardsPerPlayer: 5,
      );

      final result = validator.validateDiscardPickup(
        rules: noPickupRules,
        playerId: 'player_1',
        cardIds: ['card_3'],
        discardedByPlayerId: discardOwners,
        topDiscardCardId: 'card_3',
      );

      expect(result.isValid, isFalse);
    });
  });
}
