import 'marriage_maal_manager.dart';

class MarriageMaalValueCalculator {
  const MarriageMaalValueCalculator();

  /// Calculates the value of a Maal category based on card count.
  int calculateValue({required MarriageMaalType type, required int count}) {
    if (count <= 0) {
      return 0;
    }

    switch (type) {
      case MarriageMaalType.tiplu:
        switch (count) {
          case 1:
            return 3;
          case 2:
            return 8;
          default:
            throw ArgumentError(
              'A player cannot hold more than 2 Tiplu cards.',
            );
        }
      case MarriageMaalType.jhiplu:
        switch (count) {
          case 1:
            return 0;
          case 2:
            return 0;
          case 3:
            return 0;
          default:
            throw ArgumentError('Invalid Jhiplu card count: $count');
        }
      case MarriageMaalType.poplu:
        switch (count) {
          case 1:
            return 2;
          case 2:
            return 5;
          case 3:
            return 10;
          default:
            throw ArgumentError('Invalid Poplu card count: $count');
        }

      case MarriageMaalType.alter:
        switch (count) {
          case 1:
            return 5;
          case 2:
            return 15;
          case 3:
            return 25;
          default:
            throw ArgumentError('Invalid Alter card count: $count');
        }
    }
  }
}
