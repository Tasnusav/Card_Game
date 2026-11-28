
import 'package:flutter_test/flutter_test.dart';

import 'package:card_game/core/cards/models/cards.dart';
import 'package:card_game/core/cards/manager/card_zone_manager.dart';

void main() {
  late CardZoneManager manager;

  late List<Card> cards;

  setUp(() {
    manager = CardZoneManager();

    cards = [
      createCard('card_1', CardRank.ace),
      createCard('card_2', CardRank.king),
      createCard('card_3', CardRank.queen),
      createCard('card_4', CardRank.jack),
    ];

    manager.initialize(
      cards: cards,
      playerIds: ['player1', 'player2'],
    );
  });


  group('CardZoneManager initialization', () {
    test('all cards should initially be in draw pile', () {
      expect(manager.totalCardCount, 4);
      expect(manager.drawPileCount, 4);
      expect(manager.discardPileCount, 0);
      expect(manager.cardsInHandsCount, 0);
    });

    test('duplicate card IDs should be rejected', () {
      final duplicateCards = [
        createCard('duplicate', CardRank.ace),
        createCard('duplicate', CardRank.king),
      ];

      final newManager = CardZoneManager();

      expect(
        () => newManager.initialize(
          cards: duplicateCards,
          playerIds: ['player1'],
        ),
        throwsArgumentError,
      );
    });

    test('duplicate player IDs should be rejected', () {
      final newManager = CardZoneManager();

      expect(
        () => newManager.initialize(
          cards: cards,
          playerIds: ['player1', 'player1'],
        ),
        throwsArgumentError,
      );
    });
  });

  group('Drawing cards', () {
    test('drawing moves card from draw pile to player hand', () {
      final card = manager.drawToPlayer('player1');

      expect(manager.drawPileCount, 3);
      expect(manager.getPlayerHand('player1').length, 1);
      expect(manager.getPlayerHand('player1').first.id, card.id);
    });

    test('drawing from empty pile should throw error', () {
      final newManager = CardZoneManager();

      newManager.initialize(
        cards: [cards.first],
        playerIds: ['player1'],
      );

      newManager.drawToPlayer('player1');

      expect(
        () => newManager.drawToPlayer('player1'),
        throwsStateError,
      );
    });

    test('drawing for an unregistered player should fail', () {
      expect(
        () => manager.drawToPlayer('unknown_player'),
        throwsStateError,
      );
    });
  });

  group('Discarding cards', () {
    test('discarding moves card from hand to discard pile', () {
      final card = manager.drawToPlayer('player1');

      manager.discardFromPlayer(
        playerId: 'player1',
        cardId: card.id,
      );

      expect(manager.getPlayerHand('player1'), isEmpty);
      expect(manager.discardPileCount, 1);
      expect(manager.discardPile.last.card.id, card.id);
    });

    test('discard should record who discarded the card', () {
      final card = manager.drawToPlayer('player1');

      manager.discardFromPlayer(
        playerId: 'player1',
        cardId: card.id,
      );

      expect(
        manager.topDiscard!.discardedByPlayerId,
        'player1',
      );
    });

    test('discarding a card not held by player should fail', () {
      expect(
        () => manager.discardFromPlayer(
          playerId: 'player1',
          cardId: 'card_1',
        ),
        throwsStateError,
      );
    });
  });

  group('Picking up discarded cards', () {
    test('another player can physically pick up a discarded card', () {
      final card = manager.drawToPlayer('player1');

      manager.discardFromPlayer(
        playerId: 'player1',
        cardId: card.id,
      );

      final pickedUpCard = manager.pickUpDiscardedCard(
        playerId: 'player2',
        cardId: card.id,
      );

      expect(pickedUpCard.id, card.id);
      expect(manager.discardPileCount, 0);
      expect(manager.getPlayerHand('player2').length, 1);
      expect(manager.getPlayerHand('player1'), isEmpty);
    });

    test('picking up nonexistent card should fail', () {
      expect(
        () => manager.pickUpDiscardedCard(
          playerId: 'player2',
          cardId: 'unknown_card',
        ),
        throwsStateError,
      );
    });
  });

  group('Player management', () {
    test('player with cards cannot be unregistered', () {
      manager.drawToPlayer('player1');

      expect(
        () => manager.unregisterPlayer('player1'),
        throwsStateError,
      );
    });

    test('player with empty hand can be unregistered', () {
      manager.unregisterPlayer('player1');

      expect(
        () => manager.getPlayerHand('player1'),
        throwsStateError,
      );
    });
  });

  group('Card location integrity', () {
    test('card should move through all locations without duplication', () {
      final card = manager.drawToPlayer('player1');

      expect(manager.drawPileCount, 3);
      expect(manager.cardsInHandsCount, 1);

      manager.discardFromPlayer(
        playerId: 'player1',
        cardId: card.id,
      );

      expect(manager.drawPileCount, 3);
      expect(manager.cardsInHandsCount, 0);
      expect(manager.discardPileCount, 1);

      manager.pickUpDiscardedCard(
        playerId: 'player2',
        cardId: card.id,
      );

      expect(manager.drawPileCount, 3);
      expect(manager.cardsInHandsCount, 1);
      expect(manager.discardPileCount, 0);

      final allLocatedCards = [
        ...manager.drawPile,
        ...manager.discardPile.map((item) => item.card),
        ...manager.getPlayerHand('player1'),
        ...manager.getPlayerHand('player2'),
      ];

      final uniqueIds = allLocatedCards.map((card) => card.id).toSet();

      expect(allLocatedCards.length, manager.totalCardCount);
      expect(uniqueIds.length, manager.totalCardCount);
    });

    test('player cannot directly modify their hand', () {
      manager.drawToPlayer('player1');

      final hand = manager.getPlayerHand('player1');

      expect(
        () => hand.clear(),
        throwsUnsupportedError,
      );
    });
  });
}


Card createCard(String id, CardRank rank) {
  return Card(
    id: id,
    name: rank.name,
    suit: CardSuit.hearts,
    rank: rank,
    type: CardType.normal,
    value: 10,
  );
}
