
import 'package:flutter_test/flutter_test.dart';

import 'package:card_game/core/cards/models/cards.dart';
import 'package:card_game/core/cards/manager/card_zone_manager.dart';
import 'package:card_game/core/game_engine/models/game_rules.dart';
import 'package:card_game/core/game_engine/enums/discard_pickup_mode.dart';
import 'package:card_game/core/game_engine/services/card_movement_service.dart';
import 'package:card_game/core/game_engine/validators/game_rule_validator.dart';

void main() {
  late CardZoneManager cardZoneManager;
  late CardMovementService movementService;

  final rules = GameRules(
    gameId: 'test_game',
    gameName: 'Test Game',
    minPlayers: 2,
    maxPlayers: 4,
    cardsPerPlayer: 5,
    allowMultipleCardThrowing: true,
    maxCardsPerThrow: 3,
    discardPickupMode: DiscardPickupMode.topOnly,
    canPickupOwnDiscard: false,
    canPickupOpponentDiscard: true,
  );

  List<Card> createTestCards() {
    return List.generate(8, (index) {
      return Card(
        id: 'card_${index + 1}',
        name: 'Card ${index + 1}',
        suit: CardSuit.values[index % 4],
        rank: CardRank.values[index % 13],
        type: CardType.normal,
        value: index + 1,
      );
    });
  }

  setUp(() {
    cardZoneManager = CardZoneManager();

    cardZoneManager.initialize(
      cards: createTestCards(),
      playerIds: ['player_1', 'player_2'],
    );

    movementService = CardMovementService(
      cardZoneManager: cardZoneManager,
      ruleValidator: const GameRuleValidator(),
    );
  });

  // --------------------------------------------------
  // DRAW CARD TESTS
  // --------------------------------------------------

  group('drawCards', () {
    test('successfully draws cards into player hand', () {
      final result = movementService.drawCards(
        playerId: 'player_1',
        count: 2,
      );

      expect(result.success, isTrue);
      expect(result.cards.length, 2);
      expect(cardZoneManager.getPlayerHand('player_1').length, 2);
      expect(cardZoneManager.drawPileCount, 6);
    });

    test('rejects zero cards', () {
      final result = movementService.drawCards(
        playerId: 'player_1',
        count: 0,
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
      expect(cardZoneManager.drawPileCount, 8);
    });

    test('rejects negative card count', () {
      final result = movementService.drawCards(
        playerId: 'player_1',
        count: -1,
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.drawPileCount, 8);
    });

    test('rejects invalid player ID', () {
      final result = movementService.drawCards(
        playerId: '',
        count: 1,
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.drawPileCount, 8);
    });

    test('rejects drawing more cards than available', () {
      final result = movementService.drawCards(
        playerId: 'player_1',
        count: 10,
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
      expect(cardZoneManager.drawPileCount, 8);
    });
  });

  // --------------------------------------------------
  // DISCARD CARD TESTS
  // --------------------------------------------------

  group('discardCards', () {
    test('successfully discards a card', () {
      final drawnCards = cardZoneManager.drawManyToPlayer(
        playerId: 'player_1',
        count: 1,
      );

      final result = movementService.discardCards(
        rules: rules,
        playerId: 'player_1',
        cardIds: [drawnCards.first.id],
      );

      expect(result.success, isTrue);
      expect(result.cards.length, 1);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
      expect(cardZoneManager.discardPileCount, 1);
    });

    test('rejects discarding a card not owned by player', () {
      final result = movementService.discardCards(
        rules: rules,
        playerId: 'player_1',
        cardIds: ['card_8'],
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.discardPileCount, 0);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
    });

    test('rejects multiple cards when rules prohibit them', () {
      final drawnCards = cardZoneManager.drawManyToPlayer(
        playerId: 'player_1',
        count: 2,
      );

      final singleThrowRules = GameRules(
        gameId: 'single_throw',
        gameName: 'Single Throw Game',
        minPlayers: 2,
        maxPlayers: 4,
        cardsPerPlayer: 5,
      );

      final result = movementService.discardCards(
        rules: singleThrowRules,
        playerId: 'player_1',
        cardIds: drawnCards.map((card) => card.id).toList(),
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.getPlayerHand('player_1').length, 2);
      expect(cardZoneManager.discardPileCount, 0);
    });

    test('rejects duplicate card IDs', () {
      final drawnCards = cardZoneManager.drawManyToPlayer(
        playerId: 'player_1',
        count: 1,
      );

      final result = movementService.discardCards(
        rules: rules,
        playerId: 'player_1',
        cardIds: [
          drawnCards.first.id,
          drawnCards.first.id,
        ],
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.getPlayerHand('player_1').length, 1);
      expect(cardZoneManager.discardPileCount, 0);
    });
  });

  // --------------------------------------------------
  // PICKUP DISCARD TESTS
  // --------------------------------------------------

  group('pickUpDiscardedCards', () {
    test('successfully picks up opponent discarded card', () {
      final drawnCards = cardZoneManager.drawManyToPlayer(
        playerId: 'player_2',
        count: 1,
      );

      cardZoneManager.discardManyFromPlayer(
        playerId: 'player_2',
        cardIds: [drawnCards.first.id],
      );

      final result = movementService.pickUpDiscardedCards(
        rules: rules,
        playerId: 'player_1',
        cardIds: [drawnCards.first.id],
      );

      expect(result.success, isTrue);
      expect(result.cards.length, 1);
      expect(cardZoneManager.getPlayerHand('player_1').length, 1);
      expect(cardZoneManager.discardPileCount, 0);
    });

    test('rejects picking up own discarded card', () {
      final drawnCards = cardZoneManager.drawManyToPlayer(
        playerId: 'player_1',
        count: 1,
      );

      cardZoneManager.discardManyFromPlayer(
        playerId: 'player_1',
        cardIds: [drawnCards.first.id],
      );

      final result = movementService.pickUpDiscardedCards(
        rules: rules,
        playerId: 'player_1',
        cardIds: [drawnCards.first.id],
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
      expect(cardZoneManager.discardPileCount, 1);
    });

    test('rejects picking up older discarded card in top-only mode', () {
      final drawnCards = cardZoneManager.drawManyToPlayer(
        playerId: 'player_2',
        count: 2,
      );

      cardZoneManager.discardManyFromPlayer(
        playerId: 'player_2',
        cardIds: drawnCards.map((card) => card.id).toList(),
      );

      final olderCardId = drawnCards.first.id;

      final result = movementService.pickUpDiscardedCards(
        rules: rules,
        playerId: 'player_1',
        cardIds: [olderCardId],
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
      expect(cardZoneManager.discardPileCount, 2);
    });

    test('rejects picking up a card that is not discarded', () {
      final result = movementService.pickUpDiscardedCards(
        rules: rules,
        playerId: 'player_1',
        cardIds: ['unknown_card'],
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
    });

    test('rejects pickup when game rules disable it', () {
      final drawnCards = cardZoneManager.drawManyToPlayer(
        playerId: 'player_2',
        count: 1,
      );

      cardZoneManager.discardManyFromPlayer(
        playerId: 'player_2',
        cardIds: [drawnCards.first.id],
      );

      final noPickupRules = GameRules(
        gameId: 'no_pickup',
        gameName: 'No Pickup Game',
        minPlayers: 2,
        maxPlayers: 4,
        cardsPerPlayer: 5,
      );

      final result = movementService.pickUpDiscardedCards(
        rules: noPickupRules,
        playerId: 'player_1',
        cardIds: [drawnCards.first.id],
      );

      expect(result.success, isFalse);
      expect(cardZoneManager.discardPileCount, 1);
      expect(cardZoneManager.getPlayerHand('player_1'), isEmpty);
    });
  });
}
