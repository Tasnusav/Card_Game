import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../../../../cards/models/cards.dart';

import '../enums/marriage_phase.dart';
import '../enums/marriage_qualification_route.dart';
import '../enums/marriage_combination_type.dart';
import '../models/marriage_combination.dart';
import '../models/marriage_maal.dart';
import '../models/marriage_pending_show.dart';
import '../validators/marriage_qualification_validator.dart';
import '../validators/marriage_player_hand_validator.dart';
import 'marriage_maal_reveal_manager.dart';
import '../marriage_game_state.dart';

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
  final MarriagePlayerHandValidator handValidator;

  const MarriageShowManager({
    required this.qualificationValidator,
    required this.maalRevealManager,
    required this.handValidator,
  });

  MarriageShowResult processShow({
    required MarriageGameState currentState,
    required String playerId,
    required List<MarriageCombination> combinations,
    required List<Card> playerHand,
    MarriageMaal? firstRevealedMaal,
  }) {
    if (currentState.isDealFinished) {
      return _failure('The deal has already ended.', currentState);
    }

    if (currentState.resignedPlayerIds.contains(playerId)) {
      return _failure('A resigned player cannot show.', currentState);
    }

    if (currentState.getPhaseForPlayer(playerId) != MarriagePhase.firstRound) {
      return _failure(
        'This player has already qualified for Round 2.',
        currentState,
      );
    }

    if (currentState.pendingShowsByPlayer.containsKey(playerId)) {
      return _failure(
        'You have already submitted your show. Discard one card.',
        currentState,
      );
    }

    if (playerHand.length != 21 && playerHand.length != 22) {
      return _failure(
        'You must have 21 or 22 cards in your hand to show.',
        currentState,
      );
    }

    if (firstRevealedMaal != null &&
        (firstRevealedMaal.tipluRank == CardRank.joker ||
            firstRevealedMaal.tipluRank == CardRank.superman ||
            firstRevealedMaal.tipluSuit == CardSuit.special)) {
      return _failure(
        'Tiplu must be a normal card with a standard suit.',
        currentState,
      );
    }

    if (currentState.maal == null && firstRevealedMaal == null) {
      return _failure(
        'The first successful show must establish the Maal identity.',
        currentState,
      );
    }

    if (currentState.maal != null &&
        firstRevealedMaal != null &&
        (currentState.maal!.tipluRank != firstRevealedMaal.tipluRank ||
            currentState.maal!.tipluSuit != firstRevealedMaal.tipluSuit)) {
      return _failure(
        'The Maal identity has already been established for this deal.',
        currentState,
      );
    }

    final handValidation = handValidator.validate(
      playerHand: playerHand,
      combinations: combinations,
    );

    if (!handValidation.isValid) {
      return MarriageShowResult(
        validationResult: handValidation,
        gameState: currentState,
      );
    }

    final qualificationResult = qualificationValidator.validate(
      phase: MarriagePhase.firstRound,
      combinations: combinations,
    );

    if (!qualificationResult.isValid) {
      return MarriageShowResult(
        validationResult: qualificationResult,
        gameState: currentState,
      );
    }

    // With 22 cards, save the show and wait for the discard.
    if (playerHand.length == 22) {
      final pendingShows = Map<String, MarriagePendingShow>.from(
        currentState.pendingShowsByPlayer,
      );

      pendingShows[playerId] = MarriagePendingShow(
        combinations: combinations,
        firstRevealedMaal: firstRevealedMaal,
      );

      final pendingState = currentState.copyWith(
        pendingShowsByPlayer: pendingShows,
      );

      return MarriageShowResult(
        validationResult: qualificationResult,
        gameState: pendingState,
      );
    }

    // With 21 cards, complete the show immediately.
    return _completeShow(
      currentState: currentState,
      playerId: playerId,
      combinations: combinations,
      firstRevealedMaal: firstRevealedMaal,
      validationResult: qualificationResult,
    );
  }

  MarriageShowResult completePendingShow({
    required MarriageGameState currentState,
    required String playerId,
    required List<Card> playerHand,
  }) {
    final pendingShow = currentState.pendingShowsByPlayer[playerId];

    if (pendingShow == null) {
      return _failure('No pending show was found.', currentState);
    }

    if (playerHand.length != 21) {
      return _failure(
        'You must have exactly 21 cards after discarding.',
        currentState,
      );
    }

    final handValidation = handValidator.validate(
      playerHand: playerHand,
      combinations: pendingShow.combinations,
    );

    if (!handValidation.isValid) {
      return MarriageShowResult(
        validationResult: handValidation,
        gameState: currentState,
      );
    }

    final qualificationResult = qualificationValidator.validate(
      phase: MarriagePhase.firstRound,
      combinations: pendingShow.combinations,
    );

    if (!qualificationResult.isValid) {
      return MarriageShowResult(
        validationResult: qualificationResult,
        gameState: currentState,
      );
    }

    return _completeShow(
      currentState: currentState,
      playerId: playerId,
      combinations: pendingShow.combinations,
      firstRevealedMaal: pendingShow.firstRevealedMaal,
      validationResult: qualificationResult,
    );
  }

  MarriageShowResult _completeShow({
    required MarriageGameState currentState,
    required String playerId,
    required List<MarriageCombination> combinations,
    required MarriageMaal? firstRevealedMaal,
    required GameRuleValidationResult validationResult,
  }) {
    final pendingShows = Map<String, MarriagePendingShow>.from(
      currentState.pendingShowsByPlayer,
    )..remove(playerId);

    final stateWithoutPending = currentState.copyWith(
      pendingShowsByPlayer: pendingShows,
    );

    final revealedState = maalRevealManager.recordSuccessfulShow(
      currentState: stateWithoutPending,
      playerId: playerId,
      firstRevealedMaal: firstRevealedMaal,
    );

    final route = combinations.first.type == MarriageCombinationType.dublee
        ? MarriageQualificationRoute.dublees
        : MarriageQualificationRoute.normalSets;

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

  MarriageShowResult _failure(String message, MarriageGameState state) {
    return MarriageShowResult(
      validationResult: GameRuleValidationResult.invalid(message),
      gameState: state,
    );
  }
}
