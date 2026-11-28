import '../../../../cards/models/cards.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../enums/marriage_combination_type.dart';
import '../enums/marriage_phase.dart';
import '../managers/marriage_maal_manager.dart';
import '../models/marriage_combination.dart';
import 'marriage_dublee_validator.dart';
import 'marriage_dirty_sequence_validator.dart';
import 'marriage_joker_set_validator.dart';
import 'marriage_joker_tunnela_validator.dart';
import 'marriage_pure_sequence_validator.dart';
import 'marriage_trail_validator.dart';
import 'marriage_tunnela_validator.dart';

class MarriageCombinationValidator {
  final MarriageMaalManager maalManager;

  final MarriagePureSequenceValidator pureSequenceValidator;
  final MarriageDirtySequenceValidator dirtySequenceValidator;
  final MarriageTrailValidator trailValidator;
  final MarriageTunnelaValidator tunnelaValidator;
  final MarriageDubleeValidator dubleeValidator;
  final MarriageJokerSetValidator jokerSetValidator;
  final MarriageJokerTunnelaValidator jokerTunnelaValidator;

  const MarriageCombinationValidator({
    required this.maalManager,
    required this.pureSequenceValidator,
    required this.dirtySequenceValidator,
    required this.trailValidator,
    required this.tunnelaValidator,
    required this.dubleeValidator,
    required this.jokerSetValidator,
    this.jokerTunnelaValidator = const MarriageJokerTunnelaValidator(),
  });

  GameRuleValidationResult validate({
    required MarriageCombination combination,
    required MarriagePhase phase,
    Set<String> eligibleWildcardCardIds = const {},
  }) {
    final cards = combination.cards;

    if (cards.isEmpty) {
      return const GameRuleValidationResult.invalid(
        'A combination cannot be empty.',
      );
    }

    final uniqueIds = cards.map((card) => card.id).toSet();

    if (uniqueIds.length != cards.length) {
      return const GameRuleValidationResult.invalid(
        'A combination cannot contain duplicate physical cards.',
      );
    }

    // Two Jokers and one Superman are a special combination
    // permitted in both rounds.
    if (_isJokerSupermanCombination(cards)) {
      if (combination.type != MarriageCombinationType.jokerSet) {
        return const GameRuleValidationResult.invalid(
          'Two Jokers and one Superman must be declared as a Joker Set.',
        );
      }

      return jokerSetValidator.validate(cards);
    }

    if (combination.type == MarriageCombinationType.jokerSet) {
      return const GameRuleValidationResult.invalid(
        'A Joker Set requires exactly two Jokers and one Superman.',
      );
    }

    if (combination.type == MarriageCombinationType.jokerTunnela) {
      return jokerTunnelaValidator.validate(cards);
    }

    if (combination.type == MarriageCombinationType.dublee) {
      if (cards.any(maalManager.isMaal)) {
        return const GameRuleValidationResult.invalid(
          'Maal cards cannot be used in a Dublee.',
        );
      }

      return dubleeValidator.validate(cards);
    }

    if (combination.type == MarriageCombinationType.tunnela) {
      if (cards.any(maalManager.isMaal)) {
        return const GameRuleValidationResult.invalid(
          'Maal cards cannot be used in a Tunnela.',
        );
      }

      return tunnelaValidator.validate(cards);
    }

    if (combination.type == MarriageCombinationType.pureSequence) {
      if (cards.any((card) => eligibleWildcardCardIds.contains(card.id))) {
        return const GameRuleValidationResult.invalid(
          'A Pure Sequence cannot contain wildcard cards.',
        );
      }

      return pureSequenceValidator.validate(cards);
    }

    if (combination.type == MarriageCombinationType.dirtySequence) {
      final wildcardIds = <String>{};

      if (phase == MarriagePhase.firstRound) {
        // Superman is the only wildcard allowed in a first-round
        // Dirty Sequence.
        wildcardIds.addAll(
          cards
              .where((card) => card.rank == CardRank.superman)
              .map((card) => card.id),
        );
      } else if (phase == MarriagePhase.secondRound) {
        wildcardIds.addAll(eligibleWildcardCardIds);
      }

      return dirtySequenceValidator.validate(
        cards: cards,
        eligibleWildcardCardIds: wildcardIds,
      );
    }

    if (combination.type == MarriageCombinationType.trail) {
      if (phase != MarriagePhase.secondRound) {
        return const GameRuleValidationResult.invalid(
          'Wildcard-assisted Trails are allowed only in the second round.',
        );
      }

      return trailValidator.validate(
        cards: cards,
        eligibleWildcardCardIds: eligibleWildcardCardIds,
      );
    }

    return const GameRuleValidationResult.invalid(
      'Unsupported Marriage combination.',
    );
  }

  bool _isJokerSupermanCombination(List<Card> cards) {
    if (cards.length != 3) return false;

    final jokerCount = cards
        .where((card) => card.rank == CardRank.joker)
        .length;

    final supermanCount = cards
        .where((card) => card.rank == CardRank.superman)
        .length;

    return jokerCount == 2 && supermanCount == 1;
  }
}
