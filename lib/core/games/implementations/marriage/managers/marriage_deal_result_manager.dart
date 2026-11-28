import 'marriage_discard_penalty_calculator.dart';
import '../../../../game_engine/managers/turn_manager.dart';
import '../marriage_game_state.dart';
import '../models/marriage_deal_result.dart';
import 'marriage_deal_end_manager.dart';
import 'marriage_maal_discard_penalty_calculator.dart';
import '../../../../cards/models/cards.dart';
import 'marriage_player_maal_value_calculator.dart';
import 'marriage_settlement_calculator.dart';
import 'marriage_winner_payment_calculator.dart';
import '../enums/marriage_qualification_route.dart';
import '../enums/marriage_combination_type.dart';
import '../models/marriage_combination.dart';

class MarriageDealResultManager {
  final MarriageDealEndManager dealEndManager;

  final MarriageDiscardPenaltyCalculator discardPenaltyCalculator;

  final MarriageMaalDiscardPenaltyCalculator maalDiscardPenaltyCalculator;

  final MarriagePlayerMaalValueCalculator playerMaalValueCalculator;

  final MarriageSettlementCalculator settlementCalculator;

  final MarriageWinnerPaymentCalculator winnerPaymentCalculator;

  const MarriageDealResultManager({
    required this.dealEndManager,
    this.discardPenaltyCalculator = const MarriageDiscardPenaltyCalculator(),
    this.maalDiscardPenaltyCalculator =
        const MarriageMaalDiscardPenaltyCalculator(),
    this.playerMaalValueCalculator = const MarriagePlayerMaalValueCalculator(),
    this.settlementCalculator = const MarriageSettlementCalculator(),
    this.winnerPaymentCalculator = const MarriageWinnerPaymentCalculator(),
  });

  MarriageDealResult? createResult({
    required MarriageGameState gameState,
    required TurnManager turnManager,
    required Map<String, List<Card>> playerHands,
  }) {
    if (!dealEndManager.hasDealEnded(
      gameState: gameState,
      turnManager: turnManager,
    )) {
      return null;
    }

    final activePlayerIds = dealEndManager.getActivePlayerIds(
      gameState: gameState,
      turnManager: turnManager,
    );

    final resignedPlayerIds = turnManager.players
        .where((player) => gameState.resignedPlayerIds.contains(player.id))
        .map((player) => player.id)
        .toList(growable: false);

    final endReason =
        gameState.dealEndReason ??
        (activePlayerIds.isEmpty
            ? MarriageDealEndReason.noActivePlayers
            : MarriageDealEndReason.lastPlayerRemaining);

    final winnerPlayerId =
        gameState.dealWinnerPlayerId ??
        (endReason == MarriageDealEndReason.lastPlayerRemaining
            ? activePlayerIds.first
            : null);

    final effectiveMaalValues = <String, int>{};
    final marriageBonuses = <String, int>{};
    final normalTunnelaBonuses = <String, int>{};
    final jokerTunnelaValues = <String, int>{};

    final winnerAdditionalCombinations = winnerPlayerId == null
        ? const <MarriageCombination>[]
        : gameState.additionalCompletedCombinationsByPlayer[winnerPlayerId] ??
              const <MarriageCombination>[];
    final completedEighthDublee =
        winnerPlayerId != null &&
        gameState.finishedPlayerIds.contains(winnerPlayerId) &&
        gameState.getQualificationRoute(winnerPlayerId) ==
            MarriageQualificationRoute.dublees &&
        winnerAdditionalCombinations.length == 1 &&
        winnerAdditionalCombinations.single.type ==
            MarriageCombinationType.dublee;
    final eightDubleeBonus = completedEighthDublee ? 5 : 0;

    for (final player in turnManager.players) {
      final playerId = player.id;

      final currentHand = playerHands[playerId] ?? const <Card>[];
      final resignedHand =
          gameState.resignedPlayerHandsByPlayer[playerId] ?? const <Card>[];

      final settlementHand = [...currentHand, ...resignedHand];
      final hasSeenMaal = gameState.playersWhoHaveSeenMaal.contains(playerId);
      final heldValue = playerMaalValueCalculator.calculate(
        playerHand: settlementHand,
        maal: gameState.maal,
        hasSeenMaal: hasSeenMaal,
      );

      final marriageBonus = playerMaalValueCalculator.calculateMarriageBonus(
        playerHand: settlementHand,
        maal: gameState.maal,
        hasSeenMaal: hasSeenMaal,
      );
      marriageBonuses[playerId] = marriageBonus;

      final initialCardIds =
          gameState.initialDealtCardIdsByPlayer[playerId] ?? const <String>{};
      final shownCombinations = [
        ...gameState.getLockedCombinations(playerId),
        ...(gameState.additionalCompletedCombinationsByPlayer[playerId] ??
            const <MarriageCombination>[]),
      ];

      var normalTunnelaBonus = 0;
      var jokerTunnelaTotalValue = 0;
      for (final combination in shownCombinations) {
        if (combination.type == MarriageCombinationType.tunnela) {
          final allInitiallyDealt = combination.cards.every(
            (card) => initialCardIds.contains(card.id),
          );
          if (allInitiallyDealt) {
            normalTunnelaBonus += 5;
          }
        } else if (combination.type == MarriageCombinationType.jokerTunnela) {
          final allInitiallyDealt = combination.cards.every(
            (card) => initialCardIds.contains(card.id),
          );
          jokerTunnelaTotalValue += allInitiallyDealt ? 45 : 25;
        }
      }
      normalTunnelaBonuses[playerId] = normalTunnelaBonus;
      jokerTunnelaValues[playerId] = jokerTunnelaTotalValue;

      // The regular three-Joker value (25) is already part of heldValue.
      // A declared Joker Tunnela replaces that value with its total value.
      final jokerValueToReplace = jokerTunnelaTotalValue > 0
          ? playerMaalValueCalculator.calculateJokerValue(settlementHand)
          : 0;

      final jokerAndSupermanPenalty =
          discardPenaltyCalculator.calculate(
            discardedCardsByPlayer: gameState.discardedCardsByPlayer,
          )[playerId] ??
          0;

      final maalPenalty =
          maalDiscardPenaltyCalculator.calculate(
            maal: gameState.maal,
            discardedCardsByPlayer:
                gameState.maalPenaltyEligibleDiscardsByPlayer,
          )[playerId] ??
          0;

      final winnerBonus = playerId == winnerPlayerId ? eightDubleeBonus : 0;

      effectiveMaalValues[playerId] =
          heldValue -
          jokerValueToReplace +
          normalTunnelaBonus +
          jokerTunnelaTotalValue +
          winnerBonus -
          jokerAndSupermanPenalty -
          maalPenalty;
    }
    final discardPenalties = discardPenaltyCalculator.calculate(
      discardedCardsByPlayer: gameState.discardedCardsByPlayer,
    );
    final maalDiscardPenalties = maalDiscardPenaltyCalculator.calculate(
      maal: gameState.maal,
      discardedCardsByPlayer: gameState.maalPenaltyEligibleDiscardsByPlayer,
    );
    final playerIds = turnManager.players
        .map((player) => player.id)
        .toList(growable: false);

    final settlementPoints = settlementCalculator.calculate(
      playerIds: playerIds,
      effectiveMaalValuesByPlayer: effectiveMaalValues,
    );

    final totalEffectiveMaalValue = effectiveMaalValues.values.fold<int>(
      0,
      (total, value) => total + value,
    );
    final winnerPayments = winnerPaymentCalculator.calculate(
      playerIds: playerIds,
      winnerPlayerId: winnerPlayerId,
      playersWhoHaveSeenMaal: gameState.playersWhoHaveSeenMaal,
    );

    final finalScores = <String, int>{
      for (final playerId in playerIds)
        playerId:
            (settlementPoints[playerId] ?? 0) + (winnerPayments[playerId] ?? 0),
    };

    return MarriageDealResult(
      activePlayerIds: activePlayerIds,
      resignedPlayerIds: resignedPlayerIds,
      lastActivePlayerId: winnerPlayerId,
      endReason: endReason,
      effectiveMaalValuesByPlayer: effectiveMaalValues,
      discardPenaltiesByPlayer: discardPenalties,
      maalDiscardPenaltiesByPlayer: maalDiscardPenalties,
      settlementPointsByPlayer: settlementPoints,
      totalEffectiveMaalValue: totalEffectiveMaalValue,
      winnerPaymentsByPlayer: winnerPayments,
      finalScoresByPlayer: finalScores,
      eightDubleeBonus: eightDubleeBonus,
      marriageBonusesByPlayer: marriageBonuses,
      normalTunnelaBonusesByPlayer: normalTunnelaBonuses,
      jokerTunnelaValuesByPlayer: jokerTunnelaValues,
      dealId: gameState.dealId,
    );
  }

  /// Validates the result against every player seated in the match.
  bool validateResult({
    required MarriageDealResult result,
    required TurnManager turnManager,
  }) {
    if (result.dealId.trim().isEmpty) return false;

    if (result.activePlayerIds.toSet().length !=
        result.activePlayerIds.length) {
      return false;
    }

    if (result.resignedPlayerIds.toSet().length !=
        result.resignedPlayerIds.length) {
      return false;
    }

    final activeIds = result.activePlayerIds.toSet();
    final resignedIds = result.resignedPlayerIds.toSet();

    if (activeIds.intersection(resignedIds).isNotEmpty) {
      return false;
    }

    final seatedIds = turnManager.players.map((player) => player.id).toSet();

    // Every seated player must appear exactly once.
    if (activeIds.union(resignedIds).length != seatedIds.length ||
        !activeIds.union(resignedIds).containsAll(seatedIds)) {
      return false;
    }

    final scoredIds = result.finalScoresByPlayer.keys.toSet();
    if (scoredIds.length != seatedIds.length ||
        !scoredIds.containsAll(seatedIds)) {
      return false;
    }

    final scoreTotal = result.finalScoresByPlayer.values.fold<int>(
      0,
      (total, score) => total + score,
    );
    if (scoreTotal != 0) return false;

    switch (result.endReason) {
      case MarriageDealEndReason.successfulShow:
        return result.lastActivePlayerId != null &&
            activeIds.contains(result.lastActivePlayerId);

      case MarriageDealEndReason.lastPlayerRemaining:
        return activeIds.length == 1 &&
            result.lastActivePlayerId == activeIds.first;

      case MarriageDealEndReason.noActivePlayers:
        return activeIds.isEmpty && result.lastActivePlayerId == null;
    }
  }
}
