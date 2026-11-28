enum CardSuit { hearts, diamonds, clubs, spades, special }

enum CardRank {
  ace,
  two,
  three,
  four,
  five,
  six,
  seven,
  eight,
  nine,
  ten,
  jack,
  queen,
  king,
  joker,
  superman,
}

enum CardType { normal, wild }

class Card {
  final String id;
  final String name;
  final String description;

  final CardSuit suit;
  final CardRank rank;
  final CardType type;

  final int value;

  const Card({
    required this.id,
    required this.name,
    this.description = '',
    required this.suit,
    required this.rank,
    required this.type,
    required this.value,
  });

  bool get isWild => type == CardType.wild;

  bool get isNormal => type == CardType.normal;
}
