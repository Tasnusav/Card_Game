import '../models/cards.dart';

class CardGenerator {
  static List<Card> generateCards({
    required int numberOfDecks,
    int jokerCount = 0,
    int supermanCount = 0,
  }) {
    if (numberOfDecks < 1) {
      throw ArgumentError('At least one standard deck is required');
    }

    if (jokerCount < 0 || supermanCount < 0) {
      throw ArgumentError('Wild card counts cannot be negative');
    }

    final List<Card> cards = [];

    const suits = [
      CardSuit.hearts,
      CardSuit.diamonds,
      CardSuit.clubs,
      CardSuit.spades,
    ];

    const ranks = [
      CardRank.ace,
      CardRank.two,
      CardRank.three,
      CardRank.four,
      CardRank.five,
      CardRank.six,
      CardRank.seven,
      CardRank.eight,
      CardRank.nine,
      CardRank.ten,
      CardRank.jack,
      CardRank.queen,
      CardRank.king,
    ];

    // Generate standard decks
    for (int deck = 1; deck <= numberOfDecks; deck++) {
      for (final suit in suits) {
        for (final rank in ranks) {
          cards.add(
            Card(
              id: 'deck_${deck}_${suit.name}_${rank.name}',
              name: '${rank.name.toUpperCase()} OF ${suit.name.toUpperCase()}',
              suit: suit,
              rank: rank,
              type: CardType.normal,
              value: _getCardValue(rank),
            ),
          );
        }
      }
    }

    // Generate Jokers independently
    for (int i = 1; i <= jokerCount; i++) {
      cards.add(
        Card(
          id: 'joker_$i',
          name: 'Joker $i',
          description: 'Wild card',
          suit: CardSuit.special,
          rank: CardRank.joker,
          type: CardType.wild,
          value: 0,
        ),
      );
    }

    // Generate Superman cards independently
    for (int i = 1; i <= supermanCount; i++) {
      cards.add(
        Card(
          id: 'superman_$i',
          name: 'Superman $i',
          description: 'Special wild card',
          suit: CardSuit.special,
          rank: CardRank.superman,
          type: CardType.wild,
          value: 0,
        ),
      );
    }

    return cards;
  }

  static int _getCardValue(CardRank rank) {
    switch (rank) {
      case CardRank.ace:
        return 14;
      case CardRank.jack:
        return 11;
      case CardRank.queen:
        return 12;
      case CardRank.king:
        return 13;
      case CardRank.two:
        return 2;
      case CardRank.three:
        return 3;
      case CardRank.four:
        return 4;
      case CardRank.five:
        return 5;
      case CardRank.six:
        return 6;
      case CardRank.seven:
        return 7;
      case CardRank.eight:
        return 8;
      case CardRank.nine:
        return 9;
      case CardRank.ten:
        return 10;
      default:
        return 0;
    }
  }
}
