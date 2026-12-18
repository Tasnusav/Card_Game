import '../enums/marriage_phase.dart';
import '../marriage_game_state.dart';
import '../models/marriage_maal.dart';

class MarriageMaalRevealManager {
  const MarriageMaalRevealManager();

  /// Records a player's successful show.
  ///
  /// The first successful show establishes the shared Maal identity.
  /// Later successful shows use the already-established identity.
  MarriageGameState recordSuccessfulShow({
    required MarriageGameState currentState,
    required String playerId,
    MarriageMaal? firstRevealedMaal,
  }) {
    if (currentState.resignedPlayerIds.contains(playerId)) {
      throw StateError('A resigned player cannot reveal Maal.');
    }

    final establishedMaal = currentState.maal;

    if (establishedMaal == null && firstRevealedMaal == null) {
      throw ArgumentError(
        'The first successful show must establish the Maal identity.',
      );
    }

    if (establishedMaal != null &&
        firstRevealedMaal != null &&
        (establishedMaal.tipluRank != firstRevealedMaal.tipluRank ||
            establishedMaal.tipluSuit != firstRevealedMaal.tipluSuit)) {
      throw StateError(
        'The Maal identity has already been established for this deal.',
      );
    }

    return currentState.copyWith(
      maal: establishedMaal ?? firstRevealedMaal,
      qualifiedPlayerIds: {...currentState.qualifiedPlayerIds, playerId},
      playersWhoHaveSeenMaal: {
        ...currentState.playersWhoHaveSeenMaal,
        playerId,
      },
    );
  }

  /// Returns the Maal identity only if this player has seen it.
  MarriageMaal? getMaalForPlayer({
    required MarriageGameState gameState,
    required String playerId,
  }) {
    if (!gameState.playersWhoHaveSeenMaal.contains(playerId)) {
      return null;
    }

    return gameState.maal;
  }

  /// Resets Maal information and player qualification
  /// when a new deal begins.
  MarriageGameState resetForNewDeal({required MarriageGameState currentState}) {
    return currentState.copyWith(
      phase: MarriagePhase.firstRound,
      clearMaal: true,
      qualifiedPlayerIds: {},
      playersWhoHaveSeenMaal: {},
      resignedPlayerIds: {},
      clearDealEnd: true,
      clearDealWinner: true,
      secondRoundPlayerIds: {},
      initialValidatedCombinationsByPlayer: {},
      qualificationRoutesByPlayer: {},
      finishedPlayerIds: {},
      clearDiscardedCards: true,
      clearMaalPenaltyEligibleDiscards: true,
      clearResignedPlayerHands: true,
      clearInitialDealtCardIds: true,
      clearAdditionalCompletedCombinations: true,
      clearPendingShows: true,
    );
  }

  /// Checks whether a player has seen Maal.
  bool hasPlayerSeenMaal({
    required MarriageGameState gameState,
    required String playerId,
  }) {
    return gameState.playersWhoHaveSeenMaal.contains(playerId);
  }
}
