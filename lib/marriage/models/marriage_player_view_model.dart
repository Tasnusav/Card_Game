import '../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
import '../../core/games/implementations/marriage/models/marriage_combination.dart';

/// Public, privacy-safe view model of a player at the Marriage table.
///
/// Opponents never expose private hand cards or unrevealed Maal data.
class MarriagePlayerViewModel {
  final String id;
  final String name;
  final int seatIndex;
  final bool isBot;
  final bool isHuman;
  final int cardCount;
  final int matchScore;
  final bool isCurrentTurn;
  final bool isDealer;
  final bool hasQualified;
  final bool hasSeenMaal;
  final bool hasResigned;
  final bool hasFinished;
  final MarriagePhase phase;
  final MarriageQualificationRoute? qualificationRoute;
  final List<MarriageCombination> lockedCombinations;
  final List<MarriageCombination> additionalCombinations;
  final bool isThinking;

  const MarriagePlayerViewModel({
    required this.id,
    required this.name,
    required this.seatIndex,
    required this.isBot,
    required this.isHuman,
    required this.cardCount,
    required this.matchScore,
    required this.isCurrentTurn,
    required this.isDealer,
    required this.hasQualified,
    required this.hasSeenMaal,
    required this.hasResigned,
    required this.hasFinished,
    required this.phase,
    required this.qualificationRoute,
    required this.lockedCombinations,
    required this.additionalCombinations,
    this.isThinking = false,
  });

  List<MarriageCombination> get allShownCombinations => [
    ...lockedCombinations,
    ...additionalCombinations,
  ];
}
