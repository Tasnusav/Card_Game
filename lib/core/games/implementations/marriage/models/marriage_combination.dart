import '../../../../cards/models/cards.dart';
import '../enums/marriage_combination_type.dart';

class MarriageCombination {
  final MarriageCombinationType type;
  final List<Card> cards;

  const MarriageCombination({required this.type, required this.cards});
}
