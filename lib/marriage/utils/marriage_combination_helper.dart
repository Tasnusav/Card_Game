import '../../core/cards/models/cards.dart' as core;
import '../../core/games/implementations/marriage/enums/marriage_combination_type.dart';
import '../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
import '../../core/games/implementations/marriage/managers/marriage_maal_manager.dart';
import '../../core/games/implementations/marriage/models/marriage_combination.dart';
import '../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../../core/games/implementations/marriage/validators/marriage_combination_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_dirty_sequence_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_dublee_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_joker_set_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_joker_tunnela_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_pure_sequence_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_qualification_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_round_two_completion_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_trail_validator.dart';
import '../../core/games/implementations/marriage/validators/marriage_tunnela_validator.dart';

/// Helper that delegates all combination classification and validation
/// strictly to the core `lib/core` Marriage validators.
class MarriageCombinationHelper {
  final MarriageMaal dealMaal;
  late final MarriageMaalManager maalManager;
  late final MarriageCombinationValidator combinationValidator;
  late final MarriageQualificationValidator qualificationValidator;
  late final MarriageRoundTwoCompletionValidator roundTwoValidator;

  MarriageCombinationHelper({required this.dealMaal}) {
    maalManager = MarriageMaalManager(maal: dealMaal);
    combinationValidator = MarriageCombinationValidator(
      maalManager: maalManager,
      pureSequenceValidator: const MarriagePureSequenceValidator(),
      dirtySequenceValidator: const MarriageDirtySequenceValidator(),
      trailValidator: const MarriageTrailValidator(),
      tunnelaValidator: const MarriageTunnelaValidator(),
      dubleeValidator: const MarriageDubleeValidator(),
      jokerSetValidator: const MarriageJokerSetValidator(),
      jokerTunnelaValidator: const MarriageJokerTunnelaValidator(),
    );
    qualificationValidator = MarriageQualificationValidator(
      combinationValidator: combinationValidator,
    );
    roundTwoValidator = MarriageRoundTwoCompletionValidator(
      combinationValidator: combinationValidator,
    );
  }

  Set<String> eligibleWildcardsFor(
    List<core.Card> cards, {
    required MarriagePhase phase,
  }) {
    if (phase == MarriagePhase.firstRound) {
      return cards
          .where((c) => c.rank == core.CardRank.superman)
          .map((c) => c.id)
          .toSet();
    }
    return cards
        .where(
          (c) =>
              c.rank == core.CardRank.joker ||
              c.rank == core.CardRank.superman ||
              maalManager.isMaal(c),
        )
        .map((c) => c.id)
        .toSet();
  }

  /// Attempts to classify [cards] as a valid [MarriageCombination] for [phase]
  /// by calling the core [MarriageCombinationValidator].
  /// Returns null if no valid combination type matches.
  MarriageCombination? classifyCombination(
    List<core.Card> cards, {
    required MarriagePhase phase,
  }) {
    if (cards.isEmpty) return null;

    final candidateTypes = phase == MarriagePhase.firstRound
        ? const [
            MarriageCombinationType.jokerSet,
            MarriageCombinationType.jokerTunnela,
            MarriageCombinationType.tunnela,
            MarriageCombinationType.pureSequence,
            MarriageCombinationType.dirtySequence,
            MarriageCombinationType.dublee,
          ]
        : const [
            MarriageCombinationType.jokerSet,
            MarriageCombinationType.jokerTunnela,
            MarriageCombinationType.tunnela,
            MarriageCombinationType.pureSequence,
            MarriageCombinationType.dirtySequence,
            MarriageCombinationType.trail,
            MarriageCombinationType.dublee,
          ];

    final wildcards = eligibleWildcardsFor(cards, phase: phase);

    for (final type in candidateTypes) {
      final candidate = MarriageCombination(type: type, cards: cards);
      final result = combinationValidator.validate(
        combination: candidate,
        phase: phase,
        eligibleWildcardCardIds: wildcards,
      );
      if (result.isValid) {
        return candidate;
      }
    }
    return null;
  }

  /// Counts disjoint Dublees in [hand] validated by [MarriageCombinationValidator].
  int countDublees(List<core.Card> hand) {
    return findDublees(hand).length;
  }

  /// Finds disjoint Dublees in [hand] validated by the core validator.
  List<MarriageCombination> findDublees(List<core.Card> hand) {
    final used = <String>{};
    final result = <MarriageCombination>[];

    for (var i = 0; i < hand.length; i++) {
      if (used.contains(hand[i].id)) continue;
      for (var j = i + 1; j < hand.length; j++) {
        if (used.contains(hand[j].id)) continue;
        final pair = [hand[i], hand[j]];
        final combo = MarriageCombination(
          type: MarriageCombinationType.dublee,
          cards: pair,
        );
        if (combinationValidator
            .validate(combination: combo, phase: MarriagePhase.firstRound)
            .isValid) {
          result.add(combo);
          used.add(hand[i].id);
          used.add(hand[j].id);
          break;
        }
      }
    }
    return result;
  }

  /// Finds disjoint Round 1 normal qualifying sets (Tunnela, JokerSet,
  /// JokerTunnela, PureSequence, DirtySequence) validated by the core.
  List<MarriageCombination> findRoundOneSets(List<core.Card> hand) {
    final remaining = List<core.Card>.from(hand);
    final found = <MarriageCombination>[];

    // 1. Try JokerTunnela / JokerSet / Tunnela first
    _extractMatchingTriplets(
      remaining,
      found,
      MarriageCombinationType.jokerTunnela,
      MarriagePhase.firstRound,
    );
    _extractMatchingTriplets(
      remaining,
      found,
      MarriageCombinationType.jokerSet,
      MarriagePhase.firstRound,
    );
    _extractMatchingTriplets(
      remaining,
      found,
      MarriageCombinationType.tunnela,
      MarriagePhase.firstRound,
    );

    // 2. Pure sequences (3 cards)
    _extractPureSequences(remaining, found, MarriagePhase.firstRound);

    // 3. Dirty sequences (with Superman in Round 1)
    _extractDirtySequences(remaining, found, MarriagePhase.firstRound);

    return found;
  }

  /// Finds a valid Round 1 qualification (either 3 normal sets or 7 Dublees)
  /// verified by [MarriageQualificationValidator].
  List<MarriageCombination>? findRoundOneQualification(List<core.Card> hand) {
    final sets = findRoundOneSets(hand);
    if (sets.length >= 3) {
      final three = sets.take(3).toList();
      if (qualificationValidator
          .validate(phase: MarriagePhase.firstRound, combinations: three)
          .isValid) {
        return three;
      }
    }

    final dublees = findDublees(hand);
    if (dublees.length >= 7) {
      final seven = dublees.take(7).toList();
      if (qualificationValidator
          .validate(phase: MarriagePhase.firstRound, combinations: seven)
          .isValid) {
        return seven;
      }
    }

    return null;
  }

  /// Attempts to partition [remainingHand] (cards not in [lockedCombinations])
  /// into valid Round 2 combinations that pass [MarriageRoundTwoCompletionValidator].
  List<MarriageCombination>? findRoundTwoCompletion({
    required MarriageQualificationRoute route,
    required List<MarriageCombination> lockedCombinations,
    required List<core.Card> fullHand,
  }) {
    final lockedIds = lockedCombinations
        .expand((c) => c.cards)
        .map((c) => c.id)
        .toSet();
    final remaining = fullHand.where((c) => !lockedIds.contains(c.id)).toList();

    if (route == MarriageQualificationRoute.dublees) {
      final dublees = findDublees(remaining);
      if (dublees.isEmpty) return null;
      final candidate = [dublees.first];
      if (roundTwoValidator
          .validate(
            route: route,
            lockedInitialCombinations: lockedCombinations,
            additionalCombinations: candidate,
          )
          .isValid) {
        return candidate;
      }
      return null;
    }

    // Normal route: all remaining cards must form valid Round 2 combinations.
    final additional = _partitionAllCardsForRoundTwo(remaining);
    if (additional == null) return null;

    if (roundTwoValidator
        .validate(
          route: route,
          lockedInitialCombinations: lockedCombinations,
          additionalCombinations: additional,
        )
        .isValid) {
      return additional;
    }
    return null;
  }

  List<MarriageCombination>? _partitionAllCardsForRoundTwo(
    List<core.Card> cards,
  ) {
    if (cards.isEmpty) return const [];
    if (cards.length < 3) return null;

    final first = cards.first;
    final rest = cards.sublist(1);

    // Try 3-card combinations containing `first`
    for (var i = 0; i < rest.length; i++) {
      for (var j = i + 1; j < rest.length; j++) {
        final triplet = [first, rest[i], rest[j]];
        final combo = classifyCombination(
          triplet,
          phase: MarriagePhase.secondRound,
        );
        if (combo == null) continue;

        final nextCards = <core.Card>[];
        for (var k = 0; k < rest.length; k++) {
          if (k != i && k != j) nextCards.add(rest[k]);
        }

        final sub = _partitionAllCardsForRoundTwo(nextCards);
        if (sub != null) {
          return [combo, ...sub];
        }
      }
    }

    // Try 4-card sequences containing `first` if 3-card failed
    if (cards.length >= 4) {
      for (var i = 0; i < rest.length; i++) {
        for (var j = i + 1; j < rest.length; j++) {
          for (var k = j + 1; k < rest.length; k++) {
            final quad = [first, rest[i], rest[j], rest[k]];
            final combo = classifyCombination(
              quad,
              phase: MarriagePhase.secondRound,
            );
            if (combo == null) continue;

            final nextCards = <core.Card>[];
            for (var m = 0; m < rest.length; m++) {
              if (m != i && m != j && m != k) nextCards.add(rest[m]);
            }

            final sub = _partitionAllCardsForRoundTwo(nextCards);
            if (sub != null) {
              return [combo, ...sub];
            }
          }
        }
      }
    }

    return null;
  }

  void _extractMatchingTriplets(
    List<core.Card> remaining,
    List<MarriageCombination> found,
    MarriageCombinationType type,
    MarriagePhase phase,
  ) {
    var changed = true;
    while (changed) {
      changed = false;
      for (var i = 0; i < remaining.length && !changed; i++) {
        for (var j = i + 1; j < remaining.length && !changed; j++) {
          for (var k = j + 1; k < remaining.length && !changed; k++) {
            final cards = [remaining[i], remaining[j], remaining[k]];
            final combo = MarriageCombination(type: type, cards: cards);
            if (combinationValidator
                .validate(combination: combo, phase: phase)
                .isValid) {
              found.add(combo);
              remaining.removeAt(k);
              remaining.removeAt(j);
              remaining.removeAt(i);
              changed = true;
            }
          }
        }
      }
    }
  }

  void _extractPureSequences(
    List<core.Card> remaining,
    List<MarriageCombination> found,
    MarriagePhase phase,
  ) {
    var changed = true;
    while (changed) {
      changed = false;
      for (var i = 0; i < remaining.length && !changed; i++) {
        if (!remaining[i].isNormal) continue;
        for (var j = i + 1; j < remaining.length && !changed; j++) {
          if (remaining[j].suit != remaining[i].suit ||
              !remaining[j].isNormal) {
            continue;
          }
          for (var k = j + 1; k < remaining.length && !changed; k++) {
            if (remaining[k].suit != remaining[i].suit ||
                !remaining[k].isNormal) {
              continue;
            }
            final cards = [remaining[i], remaining[j], remaining[k]];
            final combo = MarriageCombination(
              type: MarriageCombinationType.pureSequence,
              cards: cards,
            );
            if (combinationValidator
                .validate(combination: combo, phase: phase)
                .isValid) {
              found.add(combo);
              remaining.removeAt(k);
              remaining.removeAt(j);
              remaining.removeAt(i);
              changed = true;
            }
          }
        }
      }
    }
  }

  void _extractDirtySequences(
    List<core.Card> remaining,
    List<MarriageCombination> found,
    MarriagePhase phase,
  ) {
    var changed = true;
    while (changed) {
      changed = false;
      for (var i = 0; i < remaining.length && !changed; i++) {
        for (var j = i + 1; j < remaining.length && !changed; j++) {
          for (var k = j + 1; k < remaining.length && !changed; k++) {
            final cards = [remaining[i], remaining[j], remaining[k]];
            final wildcards = eligibleWildcardsFor(cards, phase: phase);
            if (wildcards.isEmpty) continue;
            final combo = MarriageCombination(
              type: MarriageCombinationType.dirtySequence,
              cards: cards,
            );
            if (combinationValidator
                .validate(
                  combination: combo,
                  phase: phase,
                  eligibleWildcardCardIds: wildcards,
                )
                .isValid) {
              found.add(combo);
              remaining.removeAt(k);
              remaining.removeAt(j);
              remaining.removeAt(i);
              changed = true;
            }
          }
        }
      }
    }
  }
}
