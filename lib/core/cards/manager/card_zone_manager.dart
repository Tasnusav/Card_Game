import '../models/cards.dart';
import '../models/discarded_card.dart';

import 'dart:math';

class CardZoneManager {
  // Registry of all cards belonging to this game.
  final Map<String, Card> _allCards = {};

  // Physical card locations.
  final List<Card> _drawPile = [];
  final List<DiscardedCard> _discardPile = [];

  // Each player's hand.
  final Map<String, List<Card>> _playerHands = {};

  // Snapshot of each player's cards at the end of the initial deal for the
  // current round. Game-specific rules can use this to distinguish cards
  // received initially from cards drawn later.
  Map<String, Set<String>> _initialDealtCardIdsByPlayer = {};

  // ---------------------------------------------------------------------------
  // 1. RESET
  // ---------------------------------------------------------------------------

  // Put every registered card back into the draw pile and empty all hands
  // and the discard pile. Players stay registered so a new round can start
  // immediately.
  //
  // Pass [shuffle] = true to shuffle right away (optionally with a [seed]).
  // Pass [clearPlayers] = true to also drop all registered players.
  //
  // UI: call from the "New Round" button / round-summary dialog, then
  // trigger your deal animation.
  void resetForNewRound({
    bool shuffle = true,
    int? seed,
    bool clearPlayers = false,
  }) {
    // Clear every location first.
    _drawPile.clear();
    _discardPile.clear();
    _initialDealtCardIdsByPlayer = {};

    if (clearPlayers) {
      _playerHands.clear();
    } else {
      for (final hand in _playerHands.values) {
        hand.clear();
      }
    }

    // _allCards is the source of truth, so rebuild the draw pile from it.
    _drawPile.addAll(_allCards.values);

    if (shuffle) {
      shuffleDrawPile(seed);
    }

    _validateCardLocations();
  }

  // ---------------------------------------------------------------------------
  // 2. DISCARD PILE RECYCLING
  // ---------------------------------------------------------------------------

  // Decides which discarded cards may go back into the draw pile.
  // Return true to recycle the card, false to leave it in the discard pile.
  // [topCard] is the current top discard, passed so rules can protect it.
  //
  // Default rule: everything is eligible EXCEPT the top discard, so players
  // can still see and pick up the most recent discard after recycling.
  static bool defaultRecycleRule(DiscardedCard discard, DiscardedCard topCard) {
    return !identical(discard, topCard);
  }

  bool canRecycleDiscardPile({
    required bool Function(DiscardedCard discard, DiscardedCard topCard)
    isEligible,
  }) {
    if (_drawPile.isNotEmpty || _discardPile.isEmpty) {
      return false;
    }

    final topCard = _discardPile.last;

    return _discardPile.any((discard) => isEligible(discard, topCard));
  }

  // Move eligible discards into the draw pile and shuffle it.
  // Only allowed when the draw pile is empty. Ineligible cards stay in the
  // discard pile in their original order. Returns how many cards were recycled.
  //
  // UI: play a "reshuffling" animation on the draw pile widget, and show a
  // short toast such as "Discard pile reshuffled".
  int recycleDiscardPile({
    required bool Function(DiscardedCard discard, DiscardedCard topCard)
    isEligible,
    int? seed,
  }) {
    if (_drawPile.isNotEmpty) {
      throw StateError('Draw pile must be empty before recycling.');
    }

    if (_discardPile.isEmpty) {
      return 0;
    }

    final topCard = _discardPile.last;

    final eligible = <DiscardedCard>[];
    final remaining = <DiscardedCard>[];

    // Determine all movements before changing either pile.
    for (final discard in _discardPile) {
      if (isEligible(discard, topCard)) {
        eligible.add(discard);
      } else {
        remaining.add(discard);
      }
    }

    // Nothing eligible: leave both piles unchanged.
    if (eligible.isEmpty) {
      return 0;
    }

    // Move the actual cards, not copies.
    _discardPile
      ..clear()
      ..addAll(remaining);

    _drawPile.addAll(eligible.map((discard) => discard.card));

    shuffleDrawPile(seed);

    _validateCardLocations();

    return eligible.length;
  }

  // Replaces the original drawToPlayer.
  // If the draw pile is empty and [autoRecycle] is true, the discard pile is
  // recycled first. The draw then proceeds as normal.
  //
  // UI: wire to the draw pile's onTap. Use [canRecycleDiscardPile] to decide
  // whether the pile should look tappable when it is empty.

  // Draw a card directly from the draw pile into a player's hand.
  // Card drawToPlayer(String playerId) {
  //   return drawManyToPlayer(playerId: playerId, count: 1).first;
  // }

  Card drawToPlayer(
    String playerId, {
    bool Function(DiscardedCard discard, DiscardedCard topCard)? recycleRule,
    int? seed,
  }) {
    return drawManyToPlayer(
      playerId: playerId,
      count: 1,
      recycleRule: recycleRule,
      seed: seed,
    ).first;
  }

  // Draw multiple cards into a player's hand.
  // The operation is validated before cards are moved.
  // List<Card> drawManyToPlayer({required String playerId, required int count}) {
  //   final hand = _getHand(playerId);

  //   if (count <= 0) {
  //     throw ArgumentError('Count must be greater than zero.');
  //   }

  //   if (_drawPile.length < count) {
  //     throw StateError('Not enough cards in the draw pile.');
  //   }

  //   final drawnCards = <Card>[];

  //   // All requested cards are available, so movement can proceed.
  //   for (var i = 0; i < count; i++) {
  //     drawnCards.add(_drawPile.removeLast());
  //   }

  //   hand.addAll(drawnCards);

  //   _validateCardLocations();

  //   return List.unmodifiable(drawnCards);
  // }
  List<Card> drawManyToPlayer({
    required String playerId,
    required int count,
    bool Function(DiscardedCard discard, DiscardedCard topCard)? recycleRule,
    int? seed,
  }) {
    final hand = _getHand(playerId);

    if (count <= 0) {
      throw ArgumentError('Count must be greater than zero.');
    }

    if (_drawPile.isEmpty && recycleRule != null && _discardPile.isNotEmpty) {
      recycleDiscardPile(isEligible: recycleRule, seed: seed);
    }

    if (_drawPile.length < count) {
      throw StateError('Not enough cards in the draw pile.');
    }

    final drawnCards = <Card>[];

    for (var i = 0; i < count; i++) {
      drawnCards.add(_drawPile.removeLast());
    }

    hand.addAll(drawnCards);

    _validateCardLocations();

    return List.unmodifiable(drawnCards);
  }

  // ---------------------------------------------------------------------------
  // 3. MULTIPLE-CARD OPERATIONS
  // ---------------------------------------------------------------------------

  // Discard several cards from one hand in a single all-or-nothing operation.
  // If any ID is duplicated in the request or not held by the player,
  // nothing moves. Cards land on the pile in the order given, so the last ID
  // becomes the top discard.
  //
  // UI: for multi-select in the hand widget, e.g. a "Discard selected" button
  // enabled when one or more cards are selected.
  List<Card> discardManyFromPlayer({
    required String playerId,
    required List<String> cardIds,
  }) {
    if (cardIds.isEmpty) {
      throw ArgumentError('No card IDs provided.');
    }

    if (cardIds.toSet().length != cardIds.length) {
      throw ArgumentError('Duplicate card IDs in request.');
    }

    final hand = _getHand(playerId);

    // Validate everything before changing anything.
    final cardsToMove = <Card>[];
    for (final cardId in cardIds) {
      final index = hand.indexWhere((card) => card.id == cardId);

      if (index == -1) {
        throw StateError('Player does not hold card: $cardId');
      }

      cardsToMove.add(hand[index]);
    }

    final now = DateTime.now();

    for (final card in cardsToMove) {
      hand.removeWhere((c) => c.id == card.id);

      _discardPile.add(
        DiscardedCard(
          card: card,
          discardedByPlayerId: playerId,
          discardedAt: now,
        ),
      );
    }

    _validateCardLocations();

    return List.unmodifiable(cardsToMove);
  }

  // Pick up several specific discarded cards in one all-or-nothing operation.
  // Game rules (for example, which discards may be taken) must be checked
  // before calling this method.
  //
  // UI: for the discard pile viewer, e.g. a bottom sheet that lists the pile
  // with checkboxes and a "Pick up selected" button.
  /// Moves every card in a resigned player's hand into the discard pile
  /// as protected cards.
  ///
  /// Protected cards cannot be picked up by players. They can be recycled
  /// when the draw pile becomes empty, according to the game's recycle rules.
  ///
  /// The player remains registered, but their hand becomes empty.
  List<Card> discardPlayerHandAsProtected({required String playerId}) {
    final hand = _getHand(playerId);

    if (hand.isEmpty) {
      return const [];
    }

    final cardsToMove = List<Card>.from(hand);
    final now = DateTime.now();

    // Create all discard entries before changing the hand.
    final protectedDiscards = cardsToMove
        .map(
          (card) => DiscardedCard(
            card: card,
            discardedByPlayerId: playerId,
            discardedAt: now,
            isProtected: true,
          ),
        )
        .toList();

    hand.clear();
    _discardPile.addAll(protectedDiscards);

    _validateCardLocations();

    return List.unmodifiable(cardsToMove);
  }

  List<Card> pickUpDiscardedCards({
    required String playerId,
    required List<String> cardIds,
  }) {
    if (cardIds.isEmpty) {
      throw ArgumentError('No card IDs provided.');
    }

    if (cardIds.toSet().length != cardIds.length) {
      throw ArgumentError('Duplicate card IDs in request.');
    }

    final hand = _getHand(playerId);

    // Validate everything before changing anything.
    // for (final cardId in cardIds) {
    //   final exists = _discardPile.any((d) => d.card.id == cardId);

    //   if (!exists) {
    //     throw StateError('Card is not in the discard pile: $cardId');
    //   }
    // }
    for (final cardId in cardIds) {
      final discard = _discardPile.where((d) => d.card.id == cardId);

      if (discard.isEmpty) {
        throw StateError('Card is not in the discard pile: $cardId');
      }

      if (discard.first.isProtected) {
        throw StateError('This discarded card is protected.');
      }
    }

    final picked = <Card>[];

    for (final cardId in cardIds) {
      final index = _discardPile.indexWhere((d) => d.card.id == cardId);
      final discarded = _discardPile.removeAt(index);

      hand.add(discarded.card);
      picked.add(discarded.card);
    }

    _validateCardLocations();

    return List.unmodifiable(picked);
  }

  // Register all cards when initializing a game.
  void initialize({
    required List<Card> cards,
    required List<String> playerIds,
  }) {
    if (_allCards.isNotEmpty ||
        _drawPile.isNotEmpty ||
        _discardPile.isNotEmpty ||
        _playerHands.isNotEmpty) {
      throw StateError('CardZoneManager is already initialized.');
    }

    final cardIds = cards.map((card) => card.id).toSet();

    if (cardIds.length != cards.length) {
      throw ArgumentError('Duplicate card IDs detected.');
    }

    if (playerIds.toSet().length != playerIds.length) {
      throw ArgumentError('Duplicate player IDs detected.');
    }

    _allCards.addEntries(cards.map((card) => MapEntry(card.id, card)));

    _drawPile.addAll(cards);

    for (final playerId in playerIds) {
      _playerHands[playerId] = [];
    }

    _validateCardLocations();
  }

  // Add a player before dealing begins.
  void registerPlayer(String playerId) {
    if (_playerHands.containsKey(playerId)) {
      throw StateError('Player already registered: $playerId');
    }

    _playerHands[playerId] = [];
  }

  // Remove a player only when their hand is empty.
  void unregisterPlayer(String playerId) {
    final hand = _playerHands[playerId];

    if (hand == null) {
      throw StateError('Player not found: $playerId');
    }

    if (hand.isNotEmpty) {
      throw StateError('Cannot unregister a player with cards.');
    }

    _playerHands.remove(playerId);
  }

  // Shuffle cards in the draw pile.
  void shuffleDrawPile([int? seed]) {
    _drawPile.shuffle(seed == null ? Random() : Random(seed));
  }

  // Draw a card directly into a player's hand.
  // Card drawToPlayer(String playerId) {
  //   final hand = _getHand(playerId);

  //   if (_drawPile.isEmpty) {
  //     throw StateError('Draw pile is empty.');
  //   }

  //   final card = _drawPile.removeLast();
  //   hand.add(card);

  //   _validateCardLocations();

  //   return card;
  // }

  // Discard a card from a player's hand.
  void discardFromPlayer({required String playerId, required String cardId}) {
    discardManyFromPlayer(playerId: playerId, cardIds: [cardId]);
  }

  // Pick up a specific discarded card.
  // Game rules must be checked before calling this method.
  Card pickUpDiscardedCard({required String playerId, required String cardId}) {
    return pickUpDiscardedCards(playerId: playerId, cardIds: [cardId]).first;
  }

  // Records the exact physical cards each player received in the initial
  // deal of the current round. GameManager calls this after dealing finishes.
  void recordInitialDeal() {
    _initialDealtCardIdsByPlayer = {
      for (final entry in _playerHands.entries)
        entry.key: Set<String>.unmodifiable(entry.value.map((card) => card.id)),
    };
  }

  // Immutable snapshot used by game-specific scoring rules.
  Map<String, Set<String>> get initialDealtCardIdsByPlayer =>
      Map.unmodifiable(_initialDealtCardIdsByPlayer);

  // Return a player's cards without exposing the internal list.
  List<Card> getPlayerHand(String playerId) {
    return List.unmodifiable(_getHand(playerId));
  }

  // Get discard history in its current pile order.
  List<DiscardedCard> get discardPile {
    return List.unmodifiable(_discardPile);
  }

  // Get the top discarded card.
  DiscardedCard? get topDiscard {
    if (_discardPile.isEmpty) return null;

    return _discardPile.last;
  }

  // Get a snapshot of the draw pile.
  List<Card> get drawPile {
    return List.unmodifiable(_drawPile);
  }

  int get drawPileCount => _drawPile.length;

  int get discardPileCount => _discardPile.length;

  int get totalCardCount => _allCards.length;

  int get cardsInHandsCount {
    return _playerHands.values.fold(0, (total, hand) => total + hand.length);
  }

  // Check whether a card belongs to this game.
  bool containsCard(String cardId) {
    return _allCards.containsKey(cardId);
  }

  // Check that every registered card exists in exactly one location.
  void _validateCardLocations() {
    final locatedCardIds = <String>[];

    locatedCardIds.addAll(_drawPile.map((card) => card.id));

    locatedCardIds.addAll(_discardPile.map((discard) => discard.card.id));

    for (final hand in _playerHands.values) {
      locatedCardIds.addAll(hand.map((card) => card.id));
    }

    if (locatedCardIds.length != _allCards.length) {
      throw StateError(
        'Card location count does not match registered card count.',
      );
    }

    final uniqueIds = locatedCardIds.toSet();

    if (uniqueIds.length != locatedCardIds.length) {
      throw StateError('A card exists in multiple locations.');
    }

    if (!_allCards.keys.toSet().containsAll(uniqueIds)) {
      throw StateError('An unregistered card exists in a card location.');
    }
  }

  List<Card> _getHand(String playerId) {
    final hand = _playerHands[playerId];

    if (hand == null) {
      throw StateError('Player not registered: $playerId');
    }

    return hand;
  }
}
