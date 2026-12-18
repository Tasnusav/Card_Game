import 'enums/marriage_phase.dart';
import 'enums/marriage_qualification_route.dart';
import 'models/marriage_combination.dart';
import 'models/marriage_deal_result.dart';
import 'models/marriage_maal.dart';
import '../../../cards/models/cards.dart';
import 'models/marriage_pending_show.dart';

class MarriageGameState {
  // Deal-level phase. Individual player rounds are tracked separately.
  final MarriagePhase phase;

  final MarriageMaal? maal;
  final String dealId;
  final Map<String, MarriagePendingShow> pendingShowsByPlayer;
  final Set<String> qualifiedPlayerIds;
  final Set<String> playersWhoHaveSeenMaal;
  final Set<String> resignedPlayerIds;
  final Set<String> finishedPlayerIds;

  // Players who have successfully entered Round 2.
  final Set<String> secondRoundPlayerIds;

  // Exact combinations declared during initial qualification.
  // These combinations are locked for the remainder of the deal.
  final Map<String, List<MarriageCombination>>
  initialValidatedCombinationsByPlayer;

  // Records whether a player qualified through normal sets or Dublees.
  final Map<String, MarriageQualificationRoute> qualificationRoutesByPlayer;

  final MarriageDealEndReason? dealEndReason;
  final String? dealWinnerPlayerId;
  // Cards discarded by each player during this deal.
  final Map<String, List<Card>> discardedCardsByPlayer;

  final Map<String, List<Card>> maalPenaltyEligibleDiscardsByPlayer;
  final Map<String, List<Card>> resignedPlayerHandsByPlayer;

  // Physical cards received by each player in the initial deal.
  final Map<String, Set<String>> initialDealtCardIdsByPlayer;

  // Additional Round 2 combinations successfully declared by each player.
  final Map<String, List<MarriageCombination>>
  additionalCompletedCombinationsByPlayer;

  const MarriageGameState({
    required this.phase,
    this.pendingShowsByPlayer = const {},
    this.maal,
    required this.dealId,
    this.qualifiedPlayerIds = const {},
    this.playersWhoHaveSeenMaal = const {},
    this.resignedPlayerIds = const {},
    this.secondRoundPlayerIds = const {},
    this.initialValidatedCombinationsByPlayer = const {},
    this.qualificationRoutesByPlayer = const {},
    this.dealEndReason,
    this.dealWinnerPlayerId,
    this.finishedPlayerIds = const {},
    this.discardedCardsByPlayer = const {},
    this.maalPenaltyEligibleDiscardsByPlayer = const {},
    this.resignedPlayerHandsByPlayer = const {},
    this.initialDealtCardIdsByPlayer = const {},
    this.additionalCompletedCombinationsByPlayer = const {},
  });

  bool get isMaalRevealed => maal != null;

  bool get isDealFinished => dealEndReason != null;

  MarriagePhase getPhaseForPlayer(String playerId) {
    if (isDealFinished) {
      return MarriagePhase.finished;
    }

    return secondRoundPlayerIds.contains(playerId)
        ? MarriagePhase.secondRound
        : MarriagePhase.firstRound;
  }

  List<MarriageCombination> getLockedCombinations(String playerId) {
    return List.unmodifiable(
      initialValidatedCombinationsByPlayer[playerId] ?? const [],
    );
  }

  MarriageQualificationRoute? getQualificationRoute(String playerId) {
    return qualificationRoutesByPlayer[playerId];
  }

  Set<String> getLockedCardIds(String playerId) {
    return Set.unmodifiable(
      getLockedCombinations(playerId)
          .expand((combination) => combination.cards)
          .map((card) => card.id),
    );
  }

  MarriageGameState copyWith({
    MarriagePhase? phase,
    MarriageMaal? maal,
    bool clearMaal = false,
    Set<String>? qualifiedPlayerIds,
    Set<String>? playersWhoHaveSeenMaal,
    Set<String>? resignedPlayerIds,
    Set<String>? secondRoundPlayerIds,
    Map<String, List<MarriageCombination>>?
    initialValidatedCombinationsByPlayer,
    Map<String, MarriageQualificationRoute>? qualificationRoutesByPlayer,
    MarriageDealEndReason? dealEndReason,
    String? dealWinnerPlayerId,
    bool clearDealEnd = false,
    bool clearDealWinner = false,
    Set<String>? finishedPlayerIds,
    Map<String, List<Card>>? discardedCardsByPlayer,
    bool clearDiscardedCards = false,
    Map<String, List<Card>>? maalPenaltyEligibleDiscardsByPlayer,
    bool clearMaalPenaltyEligibleDiscards = false,
    Map<String, List<Card>>? resignedPlayerHandsByPlayer,
    bool clearResignedPlayerHands = false,
    Map<String, Set<String>>? initialDealtCardIdsByPlayer,
    bool clearInitialDealtCardIds = false,
    Map<String, List<MarriageCombination>>?
    additionalCompletedCombinationsByPlayer,
    bool clearAdditionalCompletedCombinations = false,
    Map<String, MarriagePendingShow>? pendingShowsByPlayer,
    bool clearPendingShows = false,
  }) {
    return MarriageGameState(
      pendingShowsByPlayer: clearPendingShows
          ? {}
          : (pendingShowsByPlayer ?? this.pendingShowsByPlayer),
      phase: phase ?? this.phase,
      maal: clearMaal ? null : (maal ?? this.maal),
      dealId: dealId,
      qualifiedPlayerIds: qualifiedPlayerIds ?? this.qualifiedPlayerIds,
      playersWhoHaveSeenMaal:
          playersWhoHaveSeenMaal ?? this.playersWhoHaveSeenMaal,
      resignedPlayerIds: resignedPlayerIds ?? this.resignedPlayerIds,
      secondRoundPlayerIds: secondRoundPlayerIds ?? this.secondRoundPlayerIds,
      initialValidatedCombinationsByPlayer:
          initialValidatedCombinationsByPlayer ??
          this.initialValidatedCombinationsByPlayer,
      qualificationRoutesByPlayer:
          qualificationRoutesByPlayer ?? this.qualificationRoutesByPlayer,
      dealEndReason: clearDealEnd
          ? null
          : (dealEndReason ?? this.dealEndReason),
      dealWinnerPlayerId: clearDealWinner
          ? null
          : (dealWinnerPlayerId ?? this.dealWinnerPlayerId),
      finishedPlayerIds: finishedPlayerIds ?? this.finishedPlayerIds,
      discardedCardsByPlayer: clearDiscardedCards
          ? {}
          : (discardedCardsByPlayer ?? this.discardedCardsByPlayer),
      maalPenaltyEligibleDiscardsByPlayer: clearMaalPenaltyEligibleDiscards
          ? {}
          : (maalPenaltyEligibleDiscardsByPlayer ??
                this.maalPenaltyEligibleDiscardsByPlayer),
      resignedPlayerHandsByPlayer: clearResignedPlayerHands
          ? {}
          : (resignedPlayerHandsByPlayer ?? this.resignedPlayerHandsByPlayer),
      initialDealtCardIdsByPlayer: clearInitialDealtCardIds
          ? {}
          : (initialDealtCardIdsByPlayer ?? this.initialDealtCardIdsByPlayer),
      additionalCompletedCombinationsByPlayer:
          clearAdditionalCompletedCombinations
          ? {}
          : (additionalCompletedCombinationsByPlayer ??
                this.additionalCompletedCombinationsByPlayer),
    );
  }
}
