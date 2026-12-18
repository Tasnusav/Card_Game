import 'marriage_combination.dart';
import 'marriage_maal.dart';

class MarriagePendingShow {
  final List<MarriageCombination> combinations;
  final MarriageMaal? firstRevealedMaal;

  MarriagePendingShow({
    required List<MarriageCombination> combinations,
    this.firstRevealedMaal,
  }) : combinations = List.unmodifiable(combinations);
}
