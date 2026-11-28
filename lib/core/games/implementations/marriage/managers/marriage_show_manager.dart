import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../enums/marriage_phase.dart';
import '../enums/marriage_qualification_route.dart';
import '../models/marriage_combination.dart';
import '../models/marriage_maal.dart';
import '../validators/marriage_qualification_validator.dart';
import 'marriage_maal_reveal_manager.dart';
import '../enums/marriage_combination_type.dart';
import '../marriage_game_state.dart';
import '../../../../cards/models/cards.dart';


class MarriageShowResult {
  final GameRuleValidationResult validationResult;
  final MarriageGameState gameState;

  const MarriageShowResult({
    required this.validationResult,
    required this.gameState,
  });

  bool get isSuccessful => validationResult.isValid;
}

class MarriageShowManager {
  final MarriageQualificationValidator qualificationValidator;
  final MarriageMaalRevealManager maalRevealManager;

  const MarriageShowManager({
    required this.qualificationValidator,
    required this.maalRevealManager,
  });

  MarriageShowResult processShow({
    required MarriageGameState currentState,
    required String playerId,
    required List<MarriageCombination> combinations,
    MarriageMaal? firstRevealedMaal,
  }) {
    if (currentState.isDealFinished) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'The deal has already ended.',
        ),
        gameState: currentState,
      );
    }

    if (currentState.resignedPlayerIds.contains(playerId)) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'A resigned player cannot show.',
        ),
        gameState: currentState,
      );
    }

    if (currentState.getPhaseForPlayer(playerId) != MarriagePhase.firstRound) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'This player has already qualified for Round 2.',
        ),
        gameState: currentState,
      );
    }
    if (firstRevealedMaal != null &&
        (firstRevealedMaal.tipluRank == CardRank.joker ||
            firstRevealedMaal.tipluRank == CardRank.superman ||
            firstRevealedMaal.tipluSuit == CardSuit.special)) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'Tiplu must be a normal card with a standard suit.',
        ),
        gameState: currentState,
      );
    }
    if (currentState.maal == null && firstRevealedMaal == null) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'The first successful show must establish the Maal identity.',
        ),
        gameState: currentState,
      );
    }
    if (currentState.maal != null &&
        firstRevealedMaal != null &&
        (currentState.maal!.tipluRank != firstRevealedMaal.tipluRank ||
            currentState.maal!.tipluSuit != firstRevealedMaal.tipluSuit)) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'The Maal identity has already been established for this deal.',
        ),
        gameState: currentState,
      );
    }

    final validationResult = qualificationValidator.validate(
      phase: MarriagePhase.firstRound,
      combinations: combinations,
    );

    if (!validationResult.isValid) {
      return MarriageShowResult(
        validationResult: validationResult,
        gameState: currentState,
      );
    }

    final route = combinations.first.type == MarriageCombinationType.dublee
        ? MarriageQualificationRoute.dublees
        : MarriageQualificationRoute.normalSets;

    // Only a successful initial validation can reveal Maal
    // and qualify this player.
    final revealedState = maalRevealManager.recordSuccessfulShow(
      currentState: currentState,
      playerId: playerId,
      firstRevealedMaal: firstRevealedMaal,
    );

    // Preserve the exact combinations and card grouping.
    // These are the player's permanently locked initial sets.
    final lockedCombinations = List<MarriageCombination>.unmodifiable(
      combinations.map(
        (combination) => MarriageCombination(
          type: combination.type,
          cards: List.unmodifiable(combination.cards),
        ),
      ),
    );

    final updatedLockedSets = Map<String, List<MarriageCombination>>.from(
      revealedState.initialValidatedCombinationsByPlayer,
    )..[playerId] = lockedCombinations;

    final updatedRoutes = Map<String, MarriageQualificationRoute>.from(
      revealedState.qualificationRoutesByPlayer,
    )..[playerId] = route;

    final updatedState = revealedState.copyWith(
      secondRoundPlayerIds: {...revealedState.secondRoundPlayerIds, playerId},
      initialValidatedCombinationsByPlayer: updatedLockedSets,
      qualificationRoutesByPlayer: updatedRoutes,
    );

    return MarriageShowResult(
      validationResult: validationResult,
      gameState: updatedState,
    );
  }
}
