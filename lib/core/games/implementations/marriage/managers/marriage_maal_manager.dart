import '../../../../cards/models/cards.dart';
import '../models/marriage_maal.dart';

enum MarriageMaalType { tiplu, poplu, jhiplu, alter }

class MarriageMaalManager {
  final MarriageMaal maal;

  MarriageMaalManager({required this.maal});

  /// Natural card ranks used for Maal relationships.
  ///
  /// Ace wraps around:
  /// King -> Ace -> Two.
  static const List<CardRank> _maalRankOrder = [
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

  /// Returns the Maal category of a card.
  ///
  /// Returns null if the card is not a Maal card.
  MarriageMaalType? getMaalType(Card card) {
    final tipluRank = maal.tipluRank;
    final tipluSuit = maal.tipluSuit;

    // Tiplu: Same rank and same suit.
    if (card.rank == tipluRank && card.suit == tipluSuit) {
      return MarriageMaalType.tiplu;
    }

    // Poplu: One rank above OR below Tiplu, same suit.
    final popluRanks = _getPopluRanks(tipluRank);

    if (popluRanks.contains(card.rank) && card.suit == tipluSuit) {
      return MarriageMaalType.poplu;
    }

    // Jhiplu: Same rank as Tiplu, other suit of the same colour.
    final jhipluSuits = _getJhipluSuits(tipluSuit);

    if (card.rank == tipluRank && jhipluSuits.contains(card.suit)) {
      return MarriageMaalType.jhiplu;
    }

    // Alter: Same rank, opposite-colour suit.
    final alterSuit = _getAlterSuit(tipluSuit);

    if (card.rank == tipluRank && card.suit == alterSuit) {
      return MarriageMaalType.alter;
    }

    return null;
  }

  /// Checks whether a card belongs to any Maal category.
  bool isMaal(Card card) {
    return getMaalType(card) != null;
  }

  /// Returns both ranks immediately above and below Tiplu.
  ///
  /// King wraps around to Ace.
  /// Ace wraps around to King.
  List<CardRank> _getPopluRanks(CardRank tipluRank) {
    final index = _maalRankOrder.indexOf(tipluRank);

    if (index == -1) {
      throw ArgumentError('Tiplu must have a normal card rank.');
    }

    final previousIndex =
        (index - 1 + _maalRankOrder.length) % _maalRankOrder.length;

    final nextIndex = (index + 1) % _maalRankOrder.length;

    return [_maalRankOrder[previousIndex], _maalRankOrder[nextIndex]];
  }

  /// Returns the other suits of the same colour as Tiplu.
  ///
  /// Hearts <-> Diamonds
  /// Clubs  <-> Spades
  List<CardSuit> _getJhipluSuits(CardSuit tipluSuit) {
    switch (tipluSuit) {
      case CardSuit.clubs:
      case CardSuit.spades:
        return [CardSuit.hearts, CardSuit.diamonds];

      case CardSuit.hearts:
      case CardSuit.diamonds:
        return [CardSuit.clubs, CardSuit.spades];

      case CardSuit.special:
        throw ArgumentError('Tiplu cannot have a special suit.');
    }
  }

  /// Returns the opposite-colour suit.
  ///
  /// Hearts <-> Clubs
  /// Diamonds <-> Spades
  CardSuit _getAlterSuit(CardSuit tipluSuit) {
    switch (tipluSuit) {
      case CardSuit.hearts:
        return CardSuit.diamonds;
      case CardSuit.diamonds:
        return CardSuit.hearts;
      case CardSuit.clubs:
        return CardSuit.spades;
      case CardSuit.spades:
        return CardSuit.clubs;
      case CardSuit.special:
        throw ArgumentError('Tiplu cannot have a special suit.');
    }
  }
}
