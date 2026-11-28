import '../../../../cards/models/cards.dart';

class MarriageSpecialCardValueCalculator {
  const MarriageSpecialCardValueCalculator();

  /// Calculates the value of Joker and Superman cards.
  int calculateValue({required CardRank rank, required int count}) {
    if (count < 0) {
      throw ArgumentError('Card count cannot be negative.');
    }

    switch (rank) {
      case CardRank.joker:
        switch (count) {
          case 0:
            return 0;
          case 1:
            return 5;
          case 2:
            return 15;
          case 3:
            return 25;
          default:
            throw ArgumentError('Invalid Joker count: $count');
        }

      case CardRank.superman:
        if (count > 1) {
          throw ArgumentError('Only one Superman exists in this game.');
        }
        return count * 10;

      default:
        throw ArgumentError(
          'Only Joker and Superman have special card values.',
        );
    }
  }
}
