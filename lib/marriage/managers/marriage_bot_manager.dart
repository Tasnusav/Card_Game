import 'dart:math' as math;

import '../../core/cards/models/cards.dart' as core;
import '../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../core/games/implementations/marriage/managers/marriage_game_coordinator.dart';
import '../../core/games/implementations/marriage/managers/marriage_maal_manager.dart';
import '../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../utils/marriage_combination_helper.dart';

/// Handles bot turn decisions using the core coordinator and validators.
class MarriageBotManager {
  final math.Random _random = math.Random();

  /// Decides whether the bot should pick up the top discard or draw from deck,
  /// then executes the draw through [coordinator].
  void performDraw({
    required MarriageGameCoordinator coordinator,
    required String botId,
    required MarriageCombinationHelper combinationHelper,
  }) {
    final topDiscard = coordinator.cardZoneManager.topDiscard;
    final canTryPickup =
        topDiscard != null &&
        coordinator.discardPickupService.turnRules
            .validateDiscardPickup(
              gameState: coordinator.gameState,
              turnManager: coordinator.turnManager,
              requestedPlayerId: botId,
              discardOwnerPlayerId: topDiscard.discardedByPlayerId,
            )
            .isValid;

    if (canTryPickup && _botWantsCard(coordinator, botId, topDiscard.card)) {
      final pickupRes = coordinator.pickUpLatestDiscard(playerId: botId);
      if (pickupRes.success) return;
    }

    coordinator.drawFromDeck(playerId: botId);
  }

  /// Discards one legal card, attempts Round 1 Show or Round 2 Finish if ready,
  /// and ends the bot's turn if the deal has not finished.
  void performActionAndEndTurn({
    required MarriageGameCoordinator coordinator,
    required String botId,
    required MarriageMaal dealMaal,
    required MarriageCombinationHelper combinationHelper,
  }) {
    final cardToDiscard = _chooseDiscardCard(
      coordinator: coordinator,
      botId: botId,
      dealMaal: dealMaal,
    );

    if (cardToDiscard != null) {
      final discardRes = coordinator.discardCard(
        playerId: botId,
        cardId: cardToDiscard.id,
      );
      if (!discardRes.success) {
        // Fallback: try any legal non-locked, non-maal card
        final hand = coordinator.cardZoneManager.getPlayerHand(botId);
        for (final candidate in hand) {
          final res = coordinator.discardCard(
            playerId: botId,
            cardId: candidate.id,
          );
          if (res.success) break;
        }
      }
    }

    if (coordinator.gameState.isDealFinished) return;

    final hand = coordinator.cardZoneManager.getPlayerHand(botId);
    final phase = coordinator.gameState.getPhaseForPlayer(botId);

    if (phase == MarriagePhase.firstRound) {
      final showCombos = combinationHelper.findRoundOneQualification(hand);
      if (showCombos != null) {
        coordinator.showInitialSets(
          playerId: botId,
          combinations: showCombos,
          firstRevealedMaal: coordinator.gameState.maal == null
              ? dealMaal
              : null,
        );
      }
    } else if (phase == MarriagePhase.secondRound) {
      final route = coordinator.gameState.getQualificationRoute(botId);
      final locked = coordinator.gameState.getLockedCombinations(botId);
      if (route != null && locked.isNotEmpty) {
        final additional = combinationHelper.findRoundTwoCompletion(
          route: route,
          lockedCombinations: locked,
          fullHand: hand,
        );
        if (additional != null) {
          coordinator.completeRoundTwo(
            playerId: botId,
            additionalCombinations: additional,
          );
        }
      }
    }

    if (!coordinator.gameState.isDealFinished) {
      coordinator.endTurn(playerId: botId);
    }
  }

  bool _botWantsCard(
    MarriageGameCoordinator coordinator,
    String botId,
    core.Card candidate,
  ) {
    final hand = coordinator.cardZoneManager.getPlayerHand(botId);
    final visibleMaal = coordinator.getMaalForPlayer(playerId: botId);
    if (candidate.isWild) return true;
    if (visibleMaal != null &&
        MarriageMaalManager(maal: visibleMaal).isMaal(candidate)) {
      return true;
    }

    // Check if candidate pairs with or extends an existing card in hand
    return hand.any(
      (c) =>
          c.suit == candidate.suit &&
          (c.rank == candidate.rank ||
              (c.rank.index - candidate.rank.index).abs() == 1),
    );
  }

  core.Card? _chooseDiscardCard({
    required MarriageGameCoordinator coordinator,
    required String botId,
    required MarriageMaal dealMaal,
  }) {
    final hand = coordinator.cardZoneManager.getPlayerHand(botId);
    if (hand.isEmpty) return null;

    final lockedIds = coordinator.gameState.getLockedCardIds(botId);
    final hasSeenMaal = coordinator.gameState.playersWhoHaveSeenMaal.contains(
      botId,
    );
    final maalManager = MarriageMaalManager(maal: dealMaal);

    final eligible = hand.where((card) {
      if (lockedIds.contains(card.id)) return false;
      if (hasSeenMaal) {
        if (card.rank == core.CardRank.joker ||
            card.rank == core.CardRank.superman) {
          return false;
        }
        if (maalManager.isMaal(card)) return false;
      }
      return true;
    }).toList();

    if (eligible.isEmpty) return hand.first;

    // Score each eligible card (lower = safer to discard)
    eligible.sort((a, b) {
      final scoreA = _keepScore(a, eligible, hasSeenMaal ? dealMaal : null);
      final scoreB = _keepScore(b, eligible, hasSeenMaal ? dealMaal : null);
      return scoreA.compareTo(scoreB);
    });

    // Small randomness among the bottom 2 lowest-value cards
    if (eligible.length > 1 && _random.nextDouble() < 0.25) {
      return eligible[1];
    }
    return eligible.first;
  }

  int _keepScore(
    core.Card card,
    List<core.Card> hand,
    MarriageMaal? visibleMaal,
  ) {
    if (card.isWild) return 100;
    if (visibleMaal != null &&
        MarriageMaalManager(maal: visibleMaal).isMaal(card)) {
      return 90;
    }

    var score = 0;
    for (final other in hand) {
      if (other.id == card.id || !other.isNormal) continue;
      if (other.suit == card.suit && other.rank == card.rank) {
        score += 14; // Pair / Dublee potential
      } else if (other.suit == card.suit &&
          (other.rank.index - card.rank.index).abs() == 1) {
        score += 10; // Sequence adjacency
      } else if (other.suit == card.suit &&
          (other.rank.index - card.rank.index).abs() == 2) {
        score += 4; // Gap sequence
      }
    }
    return score;
  }
}
