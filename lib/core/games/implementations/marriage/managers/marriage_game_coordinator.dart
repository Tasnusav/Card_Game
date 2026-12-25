import '../../../../cards/manager/card_zone_manager.dart';
import '../../../../game_engine/managers/turn_manager.dart';
import '../../../../game_engine/models/game_rules.dart';
import '../../../../game_engine/services/card_movement_result.dart';
import '../../../../game_engine/services/card_movement_service.dart';
import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../../../../game_engine/validators/game_rule_validator.dart';
import '../../../../players/models/player.dart';
import '../marriage_game_state.dart';
import '../models/marriage_deal_result.dart';
import '../services/marriage_discard_recycle_rules.dart';
import '../services/marriage_discard_service.dart';
import '../services/marriage_discard_pickup_service.dart';
import '../services/marriage_draw_service.dart';
import '../services/marriage_turn_service.dart';
import 'marriage_deal_end_manager.dart';
import 'marriage_deal_result_manager.dart';
import 'marriage_resignation_manager.dart';
import 'marriage_turn_progress_manager.dart';
import 'marriage_turn_rules.dart';
import '../models/marriage_combination.dart';
import '../models/marriage_round_two_completion_result.dart';
import 'marriage_round_two_completion_manager.dart';
import 'marriage_show_manager.dart';
import '../models/marriage_maal.dart';
import '../validators/marriage_player_hand_validator.dart';
import '../../../../cards/models/cards.dart';
import 'marriage_match_score_manager.dart';

class MarriageGameCoordinator {
  final GameRules rules;
  final CardZoneManager cardZoneManager;
  final TurnManager turnManager;
  final MarriageShowManager showManager;
  final MarriageMatchScoreManager matchScoreManager;

  final MarriagePlayerHandValidator playerHandValidator =
      const MarriagePlayerHandValidator();
  final MarriageTurnProgressManager turnProgressManager;

  late final MarriageDrawService drawService;
  late final MarriageDiscardPickupService discardPickupService;
  late final MarriageDiscardService discardService;
  late final MarriageTurnService turnService;
  late final MarriageResignationManager resignationManager;

  final MarriageDealEndManager dealEndManager;
  final MarriageDealResultManager dealResultManager;
  final MarriageRoundTwoCompletionManager roundTwoCompletionManager;

  MarriageGameState _gameState;

  // Map<String, int> get matchScores =>
  //   matchScoreManager.scoresByPlayer;

  MarriageGameCoordinator({
    required CardZoneManager cardZoneManager,
    required TurnManager turnManager,
    required MarriageGameState initialGameState,
    required this.rules,
    required this.roundTwoCompletionManager,
    required this.showManager,
    required this.matchScoreManager,
  }) : cardZoneManager = cardZoneManager,
       turnManager = turnManager,
       _gameState = initialGameState,
       turnProgressManager = MarriageTurnProgressManager(),
       dealEndManager = const MarriageDealEndManager(),
       dealResultManager = MarriageDealResultManager(
         dealEndManager: const MarriageDealEndManager(),
       ) {
    const turnRules = MarriageTurnRules();
    const recycleRules = MarriageDiscardRecycleRules();

    final movementService = CardMovementService(
      cardZoneManager: cardZoneManager,
      ruleValidator: const GameRuleValidator(),
    );

    // --------------------------------------------------
    // ROUND TWO COMPLETION
    // --------------------------------------------------

    drawService = MarriageDrawService(
      cardZoneManager: cardZoneManager,
      cardMovementService: movementService,
      turnManager: turnManager,
      turnRules: turnRules,
      discardRecycleRules: recycleRules,
      turnProgressManager: turnProgressManager,
    );

    discardPickupService = MarriageDiscardPickupService(
      cardZoneManager: cardZoneManager,
      cardMovementService: movementService,
      turnManager: turnManager,
      turnRules: turnRules,
      turnProgressManager: turnProgressManager,
    );

    discardService = MarriageDiscardService(
      cardZoneManager: cardZoneManager,
      cardMovementService: movementService,
      turnManager: turnManager,
      turnRules: turnRules,
      turnProgressManager: turnProgressManager,
    );

    turnService = MarriageTurnService(
      cardZoneManager: cardZoneManager,
      turnManager: turnManager,
      turnProgressManager: turnProgressManager,
    );

    resignationManager = MarriageResignationManager(
      turnProgressManager: turnProgressManager,
      dealEndManager: dealEndManager,
    );

    _captureInitialDealSnapshotIfAvailable();
  }
  MarriageGameState get gameState => _gameState;
  Map<String, int> get matchScores => matchScoreManager.scoresByPlayer;
  int getPlayerMatchScore(String playerId) {
    return matchScoreManager.getPlayerScore(playerId);
  }

  void resetMatchScores() {
    matchScoreManager.reset();
  }

  // --------------------------------------------------
  // ROUND TWO COMPLETION
  // --------------------------------------------------

  MarriageShowResult showInitialSets({
    required String playerId,
    required List<MarriageCombination> combinations,
    MarriageMaal? firstRevealedMaal,
  }) {
    if (_gameState.isDealFinished) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'The deal has already ended.',
        ),
        gameState: _gameState,
      );
    }

    final playerExists = turnManager.players.any(
      (player) => player.id == playerId,
    );

    if (!playerExists) {
      return MarriageShowResult(
        validationResult: const GameRuleValidationResult.invalid(
          'Player not found in this match.',
        ),
        gameState: _gameState,
      );
    }
    final playerHand = cardZoneManager.getPlayerHand(playerId);

    final handSizeValidation = playerHandValidator.validateHandSize(
      playerHand: playerHand,
      expectedSize: rules.cardsPerPlayer,
      allowOneExtraCard: true,
    );

    if (!handSizeValidation.isValid) {
      return MarriageShowResult(
        validationResult: handSizeValidation,
        gameState: _gameState,
      );
    }

    final playerHandValidation = playerHandValidator.validate(
      playerHand: cardZoneManager.getPlayerHand(playerId),
      combinations: combinations,
    );

    if (!playerHandValidation.isValid) {
      return MarriageShowResult(
        validationResult: playerHandValidation,
        gameState: _gameState,
      );
    }

    final result = showManager.processShow(
      currentState: _gameState,
      playerId: playerId,
      combinations: combinations,
      playerHand: playerHand,
      firstRevealedMaal: firstRevealedMaal,
    );

    if (result.isSuccessful) {
      _gameState = result.gameState;
    }

    return result;
  }

  MarriageMaal? getMaalForPlayer({required String playerId}) {
    return showManager.maalRevealManager.getMaalForPlayer(
      gameState: _gameState,
      playerId: playerId,
    );
  }

  MarriageRoundTwoCompletionResult completeRoundTwo({
    required String playerId,
    required List<MarriageCombination> additionalCombinations,
  }) {
    if (_gameState.isDealFinished) {
      return MarriageRoundTwoCompletionResult(
        validationResult: const GameRuleValidationResult.invalid(
          'The deal has already ended.',
        ),
        gameState: _gameState,
      );
    }
    final combinationsToValidate = [
      ..._gameState.getLockedCombinations(playerId),
      ...additionalCombinations,
    ];

    final playerHandValidation = playerHandValidator.validate(
      playerHand: cardZoneManager.getPlayerHand(playerId),
      combinations: combinationsToValidate,
    );
    final playerHand = cardZoneManager.getPlayerHand(playerId);

    final handSizeValidation = playerHandValidator.validateHandSize(
      playerHand: playerHand,
      expectedSize: rules.cardsPerPlayer,
      allowOneExtraCard: true,
    );

    if (!handSizeValidation.isValid) {
      return MarriageRoundTwoCompletionResult(
        validationResult: handSizeValidation,
        gameState: _gameState,
      );
    }
    if (!playerHandValidation.isValid) {
      return MarriageRoundTwoCompletionResult(
        validationResult: playerHandValidation,
        gameState: _gameState,
      );
    }
    final result = roundTwoCompletionManager.complete(
      playerId: playerId,
      currentState: _gameState,
      turnManager: turnManager,
      additionalCombinations: additionalCombinations,
    );

    if (result.isSuccessful) {
      _gameState = result.gameState;

      if (_gameState.isDealFinished) {
        _clearTurnProgress();
      }
    }

    return result;
  }

  // --------------------------------------------------
  // STARTING THE DEAL'S TURNS
  // --------------------------------------------------

  Player? startTurns({String? startingPlayerId}) {
    if (_gameState.isDealFinished) {
      throw StateError('The deal has already ended.');
    }

    if (turnManager.hasStarted) {
      throw StateError('Turns have already started.');
    }

    final activePlayers = turnManager.players
        .where((player) => !_gameState.resignedPlayerIds.contains(player.id))
        .toList();

    if (activePlayers.length <= 1) {
      _gameState = dealEndManager.completeAfterResignation(
        currentState: _gameState,
        turnManager: turnManager,
      );

      _clearTurnProgress();
      return null;
    }

    final selectedPlayerId = startingPlayerId ?? activePlayers.first.id;

    if (!activePlayers.any((player) => player.id == selectedPlayerId)) {
      throw ArgumentError('Starting player does not exist or has resigned.');
    }

    final startingPlayer = turnManager.startTurn(
      startingPlayerId: selectedPlayerId,
    );

    turnProgressManager.beginTurn(startingPlayer.id);

    return startingPlayer;
  }

  // --------------------------------------------------
  // DRAWING
  // --------------------------------------------------

  CardMovementResult drawFromDeck({required String playerId, int? seed}) {
    if (_gameState.isDealFinished) {
      return CardMovementResult.failure('The deal has already ended.');
    }

    return drawService.drawFromDeck(
      rules: rules,
      gameState: _gameState,
      playerId: playerId,
      seed: seed,
    );
  }

  // --------------------------------------------------
  // PICKING UP THE LATEST DISCARD
  // --------------------------------------------------

  CardMovementResult pickUpLatestDiscard({required String playerId}) {
    if (_gameState.isDealFinished) {
      return CardMovementResult.failure('The deal has already ended.');
    }

    return discardPickupService.pickUpLatestDiscard(
      rules: rules,
      gameState: _gameState,
      playerId: playerId,
    );
  }

  // --------------------------------------------------
  // DISCARDING
  // --------------------------------------------------

  /// Read-only check whether [playerId] can legally discard [cardId] right now.
  GameRuleValidationResult validateDiscardCard({
    required String playerId,
    required String cardId,
  }) {
    if (_gameState.isDealFinished) {
      return const GameRuleValidationResult.invalid(
        'The deal has already ended.',
      );
    }

    return discardService.validateDiscardCard(
      rules: rules,
      gameState: _gameState,
      playerId: playerId,
      cardId: cardId,
    );
  }

  CardMovementResult discardCard({
    required String playerId,
    required String cardId,
  }) {
    if (_gameState.isDealFinished) {
      return CardMovementResult.failure('The deal has already ended.');
    }
    final playerHand = cardZoneManager.getPlayerHand(playerId);

    final selectedCards = playerHand.where((card) => card.id == cardId);

    final discardedCard = selectedCards.isEmpty ? null : selectedCards.first;

    final result = discardService.discardCard(
      rules: rules,
      gameState: _gameState,
      playerId: playerId,
      cardId: cardId,
    );

    if (result.success && discardedCard != null) {
      final updatedDiscardedCards = Map<String, List<Card>>.from(
        _gameState.discardedCardsByPlayer,
      );

      updatedDiscardedCards[playerId] = [
        ...updatedDiscardedCards[playerId] ?? const [],
        discardedCard,
      ];

      _gameState = _gameState.copyWith(
        discardedCardsByPlayer: updatedDiscardedCards,
      );
    }

    if (result.success &&
        discardedCard != null &&
        _gameState.playersWhoHaveSeenMaal.contains(playerId)) {
      final updatedMaalDiscards = Map<String, List<Card>>.from(
        _gameState.maalPenaltyEligibleDiscardsByPlayer,
      );

      updatedMaalDiscards[playerId] = [
        ...updatedMaalDiscards[playerId] ?? const [],
        discardedCard,
      ];

      _gameState = _gameState.copyWith(
        maalPenaltyEligibleDiscardsByPlayer: updatedMaalDiscards,
      );
    }

    // Complete a pending Round 1 show after the player discards.
    if (result.success &&
        _gameState.pendingShowsByPlayer.containsKey(playerId)) {
      final handAfterDiscard = cardZoneManager.getPlayerHand(playerId);

      if (handAfterDiscard.length == rules.cardsPerPlayer) {
        final completion = showManager.completePendingShow(
          currentState: _gameState,
          playerId: playerId,
          playerHand: handAfterDiscard,
        );

        if (completion.isSuccessful) {
          _gameState = completion.gameState;
        }
      }
    }

    return result;
    // return discardService.discardCard(
    //   rules: rules,
    //   gameState: _gameState,
    //   playerId: playerId,
    //   cardId: cardId,
    // );
  }

  // --------------------------------------------------
  // ENDING A TURN
  // --------------------------------------------------

  GameRuleValidationResult endTurn({required String playerId}) {
    if (_gameState.isDealFinished) {
      return const GameRuleValidationResult.invalid(
        'The deal has already ended.',
      );
    }

    return turnService.endTurn(
      rules: rules,
      gameState: _gameState,
      playerId: playerId,
    );
  }

  // --------------------------------------------------
  // PLAYER RESIGNATION
  // --------------------------------------------------

  void resignPlayer({required String playerId}) {
    if (_gameState.isDealFinished) {
      throw StateError('The deal has already ended.');
    }

    _gameState = resignationManager.resignPlayer(
      currentState: _gameState,
      cardZoneManager: cardZoneManager,
      turnManager: turnManager,
      playerId: playerId,
    );

    if (_gameState.isDealFinished) {
      _clearTurnProgress();
    }
  }

  // --------------------------------------------------
  // DEAL RESULT
  // --------------------------------------------------

  void _captureInitialDealSnapshotIfAvailable() {
    if (_gameState.initialDealtCardIdsByPlayer.isNotEmpty) return;

    final initialCardIds = cardZoneManager.initialDealtCardIdsByPlayer;
    if (initialCardIds.isEmpty) return;

    _gameState = _gameState.copyWith(
      initialDealtCardIdsByPlayer: initialCardIds,
    );
  }

  MarriageDealResult? createDealResult() {
    // The generic GameManager records the original hand composition after
    // dealing. Sync it here as well in case this coordinator was created
    // before the generic game completed its deal.
    _captureInitialDealSnapshotIfAvailable();

    final result = dealResultManager.createResult(
      gameState: _gameState,
      turnManager: turnManager,
      playerHands: {
        for (final player in turnManager.players)
          player.id: cardZoneManager.getPlayerHand(player.id),
      },
    );

    if (result == null) {
      return null;
    }

    applyDealResultToMatch(result);

    return result;
  }

  bool validateDealResult(MarriageDealResult result) {
    return dealResultManager.validateResult(
      result: result,
      turnManager: turnManager,
    );
  }

  bool applyDealResultToMatch(MarriageDealResult result) {
    if (!validateDealResult(result)) {
      throw ArgumentError('Invalid deal result.');
    }

    return matchScoreManager.applyDealResult(result);
  }
  // --------------------------------------------------
  // STATE UPDATES
  // --------------------------------------------------

  void updateGameState(MarriageGameState updatedState) {
    if (_gameState.isDealFinished) {
      throw StateError('A finished deal cannot be updated.');
    }

    _gameState = updatedState;

    if (_gameState.isDealFinished) {
      _clearTurnProgress();
    }
  }

  // --------------------------------------------------
  // CLEANUP
  // --------------------------------------------------

  void _clearTurnProgress() {
    turnManager.clearTurns();
    turnProgressManager.reset();
  }
}
