import 'dart:math';

import '../models/cards.dart';
import '../models/game_card_config.dart';
import '../generators/card_generate.dart.dart';

class DeckManager {
  final GameCardConfig config;
  final Random _random;
  final List<Card> _discardedCards = [];
  // Pick up the most recently discarded card
  Card? pickUpDiscardedCard() {
    if (_discardedCards.isEmpty) return null;

    final card = _discardedCards.removeLast();

    _drawnCards.add(card);

    return card;
  }

  late List<Card> _allCards;
  late List<Card> _remainingCards;

  final List<Card> _drawnCards = [];

  DeckManager({required this.config, Random? random})
    : _random = random ?? Random() {
    initialize();
  }

  // Generate cards
  void initialize() {
    _allCards = CardGenerator.generateCards(
      numberOfDecks: config.numberOfDecks,
      jokerCount: config.jokerCount,
      supermanCount: config.supermanCount,
    );

    _remainingCards = List<Card>.from(_allCards);
    _drawnCards.clear();
  }

  // Shuffle remaining cards
  void shuffle() {
    _remainingCards.shuffle(_random);
  }

  // Draw one card
  Card? drawCard() {
    if (isEmpty) return null;

    final card = _remainingCards.removeLast();

    _drawnCards.add(card);

    return card;
  }

  // Draw multiple cards
  List<Card> drawCards(int count) {
    if (count < 0) {
      throw ArgumentError('Count cannot be negative');
    }

    final drawn = <Card>[];

    for (int i = 0; i < count; i++) {
      final card = drawCard();

      if (card == null) break;

      drawn.add(card);
    }

    return drawn;
  }

  // Reset deck to original order
  void reset() {
    _remainingCards = List<Card>.from(_allCards);
    _drawnCards.clear();
    _discardedCards.clear();
  }

  // Reset and shuffle
  void resetAndShuffle() {
    reset();
    shuffle();
  }

  // Get all cards
  List<Card> getAllCards() {
    return List.unmodifiable(_allCards);
  }

  // Get remaining cards
  List<Card> get remainingCards {
    return List.unmodifiable(_remainingCards);
  }

  // Get drawn cards
  List<Card> get drawnCards {
    return List.unmodifiable(_drawnCards);
  }

  // Total cards
  int get totalCards => _allCards.length;

  // Remaining card count
  int get remainingCount => _remainingCards.length;

  // Drawn card count
  int get drawnCount => _drawnCards.length;

  // Check if deck is empty
  bool get isEmpty => _remainingCards.isEmpty;

  // Check if deck has cards
  bool get isNotEmpty => _remainingCards.isNotEmpty;
}
