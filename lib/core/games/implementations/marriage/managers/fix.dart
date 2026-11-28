
// import '../../../../game_engine/validators/game_rule_validation_result.dart';
// import '../../../../cards/models/cards.dart';

// import '../enums/marriage_phase.dart';
// import '../enums/marriage_qualification_route.dart';
// import '../enums/marriage_combination_type.dart';
// import '../models/marriage_combination.dart';
// import '../models/marriage_maal.dart';
// import '../validators/marriage_qualification_validator.dart';
// import '../validators/marriage_player_hand_validator.dart';
// import 'marriage_maal_reveal_manager.dart';
// import '../marriage_game_state.dart';

// class MarriageShowResult {
//   final GameRuleValidationResult validationResult;
//   final MarriageGameState gameState;

//   const MarriageShowResult({
//     required this.validationResult,
//     required this.gameState,
//   });

//   bool get isSuccessful => validationResult.isValid;
// }

// class MarriageShowManager {
//   final MarriageQualificationValidator qualificationValidator;
//   final MarriageMaalRevealManager maalRevealManager;
//   final MarriagePlayerHandValidator handValidator;

//   const MarriageShowManager({
//     required this.qualificationValidator,
//     required this.maalRevealManager,
//     required this.handValidator,
//   });

//   MarriageShowResult processShow({
//     required MarriageGameState currentState,
//     required String playerId,
//     required List<MarriageCombination> combinations,
//     required List<Card> playerHand,
//     MarriageMaal? firstRevealedMaal,
//   }) {
//     if (currentState.isDealFinished) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'The deal has already ended.',
//         ),
//         gameState: currentState,
//       );
//     }

//     if (currentState.resignedPlayerIds.contains(playerId)) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'A resigned player cannot show.',
//         ),
//         gameState: currentState,
//       );
//     }

//     if (currentState.getPhaseForPlayer(playerId) !=
//         MarriagePhase.firstRound) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'This player has already qualified for Round 2.',
//         ),
//         gameState: currentState,
//       );
//     }

//     if (firstRevealedMaal != null &&
//         (firstRevealedMaal.tipluRank == CardRank.joker ||
//             firstRevealedMaal.tipluRank == CardRank.superman ||
//             firstRevealedMaal.tipluSuit == CardSuit.special)) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'Tiplu must be a normal card with a standard suit.',
//         ),
//         gameState: currentState,
//       );
//     }

//     if (currentState.maal == null &&
//         firstRevealedMaal == null) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'The first successful show must establish the Maal identity.',
//         ),
//         gameState: currentState,
//       );
//     }

//     if (currentState.maal != null &&
//         firstRevealedMaal != null &&
//         (currentState.maal!.tipluRank != firstRevealedMaal.tipluRank ||
//             currentState.maal!.tipluSuit != firstRevealedMaal.tipluSuit)) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'The Maal identity has already been established for this deal.',
//         ),
//         gameState: currentState,
//       );
//     }

//     // Validate exactly 21 cards before allowing Maal reveal.
//     final handSizeResult = handValidator.validateHandSize(
//       playerHand: playerHand,
//       expectedSize: 21,
//     );

//     if (!handSizeResult.isValid) {
//       return MarriageShowResult(
//         validationResult: handSizeResult,
//         gameState: currentState,
//       );
//     }

//     // Validate Marriage combinations.
//     final validationResult = qualificationValidator.validate(
//       phase: MarriagePhase.firstRound,
//       combinations: combinations,
//     );

//     if (!validationResult.isValid) {
//       return MarriageShowResult(
//         validationResult: validationResult,
//         gameState: currentState,
//       );
//     }

//     final route = combinations.first.type ==
//             MarriageCombinationType.dublee
//         ? MarriageQualificationRoute.dublees
//         : MarriageQualificationRoute.normalSets;

//     // Reveal Maal only after all validations succeed.
//     final revealedState = maalRevealManager.recordSuccessfulShow(
//       currentState: currentState,
//       playerId: playerId,
//       firstRevealedMaal: firstRevealedMaal,
//     );

//     // Lock initial combinations.
//     final lockedCombinations =
//         List<MarriageCombination>.unmodifiable(
//       combinations.map(
//         (combination) => MarriageCombination(
//           type: combination.type,
//           cards: List.unmodifiable(combination.cards),
//         ),
//       ),
//     );

//     final updatedLockedSets =
//         Map<String, List<MarriageCombination>>.from(
//       revealedState.initialValidatedCombinationsByPlayer,
//     )..[playerId] = lockedCombinations;

//     final updatedRoutes =
//         Map<String, MarriageQualificationRoute>.from(
//       revealedState.qualificationRoutesByPlayer,
//     )..[playerId] = route;

//     final updatedState = revealedState.copyWith(
//       secondRoundPlayerIds: {
//         ...revealedState.secondRoundPlayerIds,
//         playerId,
//       },
//       initialValidatedCombinationsByPlayer: updatedLockedSets,
//       qualificationRoutesByPlayer: updatedRoutes,
//     );

//     return MarriageShowResult(
//       validationResult: validationResult,
//       gameState: updatedState,
//     );
//   }
// }
// import '../../../../cards/manager/card_zone_manager.dart';
// import '../../../../game_engine/managers/turn_manager.dart';
// import '../../../../game_engine/models/game_rules.dart';
// import '../../../../game_engine/services/card_movement_result.dart';
// import '../../../../game_engine/services/card_movement_service.dart';
// import '../../../../game_engine/validators/game_rule_validation_result.dart';
// import '../../../../game_engine/validators/game_rule_validator.dart';
// import '../../../../players/models/player.dart';
// import '../marriage_game_state.dart';
// import '../models/marriage_deal_result.dart';
// import '../services/marriage_discard_recycle_rules.dart';
// import '../services/marriage_discard_service.dart';
// import '../services/marriage_discard_pickup_service.dart';
// import '../services/marriage_draw_service.dart';
// import '../services/marriage_turn_service.dart';
// import 'marriage_deal_end_manager.dart';
// import 'marriage_deal_result_manager.dart';
// import 'marriage_resignation_manager.dart';
// import 'marriage_turn_progress_manager.dart';
// import 'marriage_turn_rules.dart';
// import '../models/marriage_combination.dart';
// import '../models/marriage_round_two_completion_result.dart';
// import 'marriage_round_two_completion_manager.dart';
// import 'marriage_show_manager.dart';
// import '../models/marriage_maal.dart';
// import '../validators/marriage_player_hand_validator.dart';
// import '../../../../cards/models/cards.dart';
// import 'marriage_match_score_manager.dart';

// class MarriageGameCoordinator {
//   final GameRules rules;
//   final CardZoneManager cardZoneManager;
//   final TurnManager turnManager;
//   final MarriageShowManager showManager;
//   final MarriageMatchScoreManager matchScoreManager;

//   final MarriagePlayerHandValidator playerHandValidator =
//       const MarriagePlayerHandValidator();
//   final MarriageTurnProgressManager turnProgressManager;

//   late final MarriageDrawService drawService;
//   late final MarriageDiscardPickupService discardPickupService;
//   late final MarriageDiscardService discardService;
//   late final MarriageTurnService turnService;
//   late final MarriageResignationManager resignationManager;

//   final MarriageDealEndManager dealEndManager;
//   final MarriageDealResultManager dealResultManager;
//   final MarriageRoundTwoCompletionManager roundTwoCompletionManager;

//   MarriageGameState _gameState;

//   // Map<String, int> get matchScores =>
//   //   matchScoreManager.scoresByPlayer;

//   MarriageGameCoordinator({
//     required CardZoneManager cardZoneManager,
//     required TurnManager turnManager,
//     required MarriageGameState initialGameState,
//     required this.rules,
//     required this.roundTwoCompletionManager,
//     required this.showManager,
//     required this.matchScoreManager,
//   }) : cardZoneManager = cardZoneManager,
//        turnManager = turnManager,
//        _gameState = initialGameState,
//        turnProgressManager = MarriageTurnProgressManager(),
//        dealEndManager = const MarriageDealEndManager(),
//        dealResultManager = MarriageDealResultManager(
//          dealEndManager: const MarriageDealEndManager(),
//        ) {
//     const turnRules = MarriageTurnRules();
//     const recycleRules = MarriageDiscardRecycleRules();

//     final movementService = CardMovementService(
//       cardZoneManager: cardZoneManager,
//       ruleValidator: const GameRuleValidator(),
//     );

//     // --------------------------------------------------
//     // ROUND TWO COMPLETION
//     // --------------------------------------------------

//     drawService = MarriageDrawService(
//       cardZoneManager: cardZoneManager,
//       cardMovementService: movementService,
//       turnManager: turnManager,
//       turnRules: turnRules,
//       discardRecycleRules: recycleRules,
//       turnProgressManager: turnProgressManager,
//     );

//     discardPickupService = MarriageDiscardPickupService(
//       cardZoneManager: cardZoneManager,
//       cardMovementService: movementService,
//       turnManager: turnManager,
//       turnRules: turnRules,
//       turnProgressManager: turnProgressManager,
//     );

//     discardService = MarriageDiscardService(
//       cardZoneManager: cardZoneManager,
//       cardMovementService: movementService,
//       turnManager: turnManager,
//       turnRules: turnRules,
//       turnProgressManager: turnProgressManager,
//     );

//     turnService = MarriageTurnService(
//       cardZoneManager: cardZoneManager,
//       turnManager: turnManager,
//       turnProgressManager: turnProgressManager,
//     );

//     resignationManager = MarriageResignationManager(
//       turnProgressManager: turnProgressManager,
//       dealEndManager: dealEndManager,
//     );

//     _captureInitialDealSnapshotIfAvailable();
//   }
//   MarriageGameState get gameState => _gameState;
//   Map<String, int> get matchScores => matchScoreManager.scoresByPlayer;
//   int getPlayerMatchScore(String playerId) {
//     return matchScoreManager.getPlayerScore(playerId);
//   }

//   void resetMatchScores() {
//     matchScoreManager.reset();
//   }

//   // --------------------------------------------------
//   // ROUND TWO COMPLETION
//   // --------------------------------------------------

//   MarriageShowResult showInitialSets({
//     required String playerId,
//     required List<MarriageCombination> combinations,
//     MarriageMaal? firstRevealedMaal,
//   }) {
//     if (_gameState.isDealFinished) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'The deal has already ended.',
//         ),
//         gameState: _gameState,
//       );
//     }

//     final playerExists = turnManager.players.any(
//       (player) => player.id == playerId,
//     );

//     if (!playerExists) {
//       return MarriageShowResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'Player not found in this match.',
//         ),
//         gameState: _gameState,
//       );
//     }
//     final playerHand = cardZoneManager.getPlayerHand(playerId);

//     final handSizeValidation = playerHandValidator.validateHandSize(
//       playerHand: playerHand,
//       expectedSize: rules.cardsPerPlayer,
//       allowOneExtraCard: true,
//     );

//     if (!handSizeValidation.isValid) {
//       return MarriageShowResult(
//         validationResult: handSizeValidation,
//         gameState: _gameState,
//       );
//     }

//     final playerHandValidation = playerHandValidator.validate(
//       playerHand: cardZoneManager.getPlayerHand(playerId),
//       combinations: combinations,
//     );

//     if (!playerHandValidation.isValid) {
//       return MarriageShowResult(
//         validationResult: playerHandValidation,
//         gameState: _gameState,
//       );
//     }

//     final result = showManager.processShow(
//       currentState: _gameState,
//       playerId: playerId,
//       combinations: combinations,
//       playerHand: playerHand,
//       firstRevealedMaal: firstRevealedMaal,
//     );

//     if (result.isSuccessful) {
//       _gameState = result.gameState;
//     }

//     return result;
//   }

//   MarriageMaal? getMaalForPlayer({required String playerId}) {
//     return showManager.maalRevealManager.getMaalForPlayer(
//       gameState: _gameState,
//       playerId: playerId,
//     );
//   }

//   MarriageRoundTwoCompletionResult completeRoundTwo({
//     required String playerId,
//     required List<MarriageCombination> additionalCombinations,
//   }) {
//     if (_gameState.isDealFinished) {
//       return MarriageRoundTwoCompletionResult(
//         validationResult: const GameRuleValidationResult.invalid(
//           'The deal has already ended.',
//         ),
//         gameState: _gameState,
//       );
//     }
//     final combinationsToValidate = [
//       ..._gameState.getLockedCombinations(playerId),
//       ...additionalCombinations,
//     ];

//     final playerHandValidation = playerHandValidator.validate(
//       playerHand: cardZoneManager.getPlayerHand(playerId),
//       combinations: combinationsToValidate,
//     );
//     final playerHand = cardZoneManager.getPlayerHand(playerId);

//     final handSizeValidation = playerHandValidator.validateHandSize(
//       playerHand: playerHand,
//       expectedSize: rules.cardsPerPlayer,
//       allowOneExtraCard: true,
//     );

//     if (!handSizeValidation.isValid) {
//       return MarriageRoundTwoCompletionResult(
//         validationResult: handSizeValidation,
//         gameState: _gameState,
//       );
//     }
//     if (!playerHandValidation.isValid) {
//       return MarriageRoundTwoCompletionResult(
//         validationResult: playerHandValidation,
//         gameState: _gameState,
//       );
//     }
//     final result = roundTwoCompletionManager.complete(
//       playerId: playerId,
//       currentState: _gameState,
//       turnManager: turnManager,
//       additionalCombinations: additionalCombinations,
//     );

//     if (result.isSuccessful) {
//       _gameState = result.gameState;

//       if (_gameState.isDealFinished) {
//         _clearTurnProgress();
//       }
//     }

//     return result;
//   }

//   // --------------------------------------------------
//   // STARTING THE DEAL'S TURNS
//   // --------------------------------------------------

//   Player? startTurns({String? startingPlayerId}) {
//     if (_gameState.isDealFinished) {
//       throw StateError('The deal has already ended.');
//     }

//     if (turnManager.hasStarted) {
//       throw StateError('Turns have already started.');
//     }

//     final activePlayers = turnManager.players
//         .where((player) => !_gameState.resignedPlayerIds.contains(player.id))
//         .toList();

//     if (activePlayers.length <= 1) {
//       _gameState = dealEndManager.completeAfterResignation(
//         currentState: _gameState,
//         turnManager: turnManager,
//       );

//       _clearTurnProgress();
//       return null;
//     }

//     final selectedPlayerId = startingPlayerId ?? activePlayers.first.id;

//     if (!activePlayers.any((player) => player.id == selectedPlayerId)) {
//       throw ArgumentError('Starting player does not exist or has resigned.');
//     }

//     final startingPlayer = turnManager.startTurn(
//       startingPlayerId: selectedPlayerId,
//     );

//     turnProgressManager.beginTurn(startingPlayer.id);

//     return startingPlayer;
//   }

//   // --------------------------------------------------
//   // DRAWING
//   // --------------------------------------------------

//   CardMovementResult drawFromDeck({required String playerId, int? seed}) {
//     if (_gameState.isDealFinished) {
//       return CardMovementResult.failure('The deal has already ended.');
//     }

//     return drawService.drawFromDeck(
//       rules: rules,
//       gameState: _gameState,
//       playerId: playerId,
//       seed: seed,
//     );
//   }

//   // --------------------------------------------------
//   // PICKING UP THE LATEST DISCARD
//   // --------------------------------------------------

//   CardMovementResult pickUpLatestDiscard({required String playerId}) {
//     if (_gameState.isDealFinished) {
//       return CardMovementResult.failure('The deal has already ended.');
//     }

//     return discardPickupService.pickUpLatestDiscard(
//       rules: rules,
//       gameState: _gameState,
//       playerId: playerId,
//     );
//   }

//   // --------------------------------------------------
//   // DISCARDING
//   // --------------------------------------------------

//   CardMovementResult discardCard({
//     required String playerId,
//     required String cardId,
//   }) {
//     if (_gameState.isDealFinished) {
//       return CardMovementResult.failure('The deal has already ended.');
//     }
//     final playerHand = cardZoneManager.getPlayerHand(playerId);

//     final selectedCards = playerHand.where((card) => card.id == cardId);

//     final discardedCard = selectedCards.isEmpty ? null : selectedCards.first;

//     final result = discardService.discardCard(
//       rules: rules,
//       gameState: _gameState,
//       playerId: playerId,
//       cardId: cardId,
//     );

//     if (result.success && discardedCard != null) {
//       final updatedDiscardedCards = Map<String, List<Card>>.from(
//         _gameState.discardedCardsByPlayer,
//       );

//       updatedDiscardedCards[playerId] = [
//         ...updatedDiscardedCards[playerId] ?? const [],
//         discardedCard,
//       ];

//       _gameState = _gameState.copyWith(
//         discardedCardsByPlayer: updatedDiscardedCards,
//       );
//     }

//     if (result.success &&
//         discardedCard != null &&
//         _gameState.playersWhoHaveSeenMaal.contains(playerId)) {
//       final updatedMaalDiscards = Map<String, List<Card>>.from(
//         _gameState.maalPenaltyEligibleDiscardsByPlayer,
//       );

//       updatedMaalDiscards[playerId] = [
//         ...updatedMaalDiscards[playerId] ?? const [],
//         discardedCard,
//       ];

//       _gameState = _gameState.copyWith(
//         maalPenaltyEligibleDiscardsByPlayer: updatedMaalDiscards,
//       );
//     }

//     return result;
//     // return discardService.discardCard(
//     //   rules: rules,
//     //   gameState: _gameState,
//     //   playerId: playerId,
//     //   cardId: cardId,
//     // );
//   }

//   // --------------------------------------------------
//   // ENDING A TURN
//   // --------------------------------------------------

//   GameRuleValidationResult endTurn({required String playerId}) {
//     if (_gameState.isDealFinished) {
//       return const GameRuleValidationResult.invalid(
//         'The deal has already ended.',
//       );
//     }

//     return turnService.endTurn(
//       rules: rules,
//       gameState: _gameState,
//       playerId: playerId,
//     );
//   }

//   // --------------------------------------------------
//   // PLAYER RESIGNATION
//   // --------------------------------------------------

//   void resignPlayer({required String playerId}) {
//     if (_gameState.isDealFinished) {
//       throw StateError('The deal has already ended.');
//     }

//     _gameState = resignationManager.resignPlayer(
//       currentState: _gameState,
//       cardZoneManager: cardZoneManager,
//       turnManager: turnManager,
//       playerId: playerId,
//     );

//     if (_gameState.isDealFinished) {
//       _clearTurnProgress();
//     }
//   }

//   // --------------------------------------------------
//   // DEAL RESULT
//   // --------------------------------------------------

//   void _captureInitialDealSnapshotIfAvailable() {
//     if (_gameState.initialDealtCardIdsByPlayer.isNotEmpty) return;

//     final initialCardIds = cardZoneManager.initialDealtCardIdsByPlayer;
//     if (initialCardIds.isEmpty) return;

//     _gameState = _gameState.copyWith(
//       initialDealtCardIdsByPlayer: initialCardIds,
//     );
//   }

//   MarriageDealResult? createDealResult() {
//     // The generic GameManager records the original hand composition after
//     // dealing. Sync it here as well in case this coordinator was created
//     // before the generic game completed its deal.
//     _captureInitialDealSnapshotIfAvailable();

//     final result = dealResultManager.createResult(
//       gameState: _gameState,
//       turnManager: turnManager,
//       playerHands: {
//         for (final player in turnManager.players)
//           player.id: cardZoneManager.getPlayerHand(player.id),
//       },
//     );

//     if (result == null) {
//       return null;
//     }

//     applyDealResultToMatch(result);

//     return result;
//   }

//   bool validateDealResult(MarriageDealResult result) {
//     return dealResultManager.validateResult(
//       result: result,
//       turnManager: turnManager,
//     );
//   }

//   bool applyDealResultToMatch(MarriageDealResult result) {
//     if (!validateDealResult(result)) {
//       throw ArgumentError('Invalid deal result.');
//     }

//     return matchScoreManager.applyDealResult(result);
//   }
//   // --------------------------------------------------
//   // STATE UPDATES
//   // --------------------------------------------------

//   void updateGameState(MarriageGameState updatedState) {
//     if (_gameState.isDealFinished) {
//       throw StateError('A finished deal cannot be updated.');
//     }

//     _gameState = updatedState;

//     if (_gameState.isDealFinished) {
//       _clearTurnProgress();
//     }
//   }

//   // --------------------------------------------------
//   // CLEANUP
//   // --------------------------------------------------

//   void _clearTurnProgress() {
//     turnManager.clearTurns();
//     turnProgressManager.reset();
//   }
// }

// import 'dart:async';

// import 'package:material_ui/material_ui.dart';

// import '../../core/cards/generators/card_generate.dart.dart';
// import '../../core/cards/manager/card_zone_manager.dart';
// import '../../core/cards/models/cards.dart' as core;
// import '../../core/game_engine/enums/player_type.dart';
// import '../../core/game_engine/managers/game_manager.dart';
// import '../../core/game_engine/services/card_movement_service.dart';
// import '../../core/game_engine/validators/game_rule_validator.dart';
// import '../../core/games/implementations/marriage/enums/marriage_phase.dart';
// import '../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
// import '../../core/games/implementations/marriage/enums/marriage_turn_stage.dart';
// import '../../core/games/implementations/marriage/managers/marriage_deal_end_manager.dart';
// import '../../core/games/implementations/marriage/managers/marriage_game_coordinator.dart';
// import '../../core/games/implementations/marriage/managers/marriage_maal_manager.dart';
// import '../../core/games/implementations/marriage/managers/marriage_maal_reveal_manager.dart';
// import '../../core/games/implementations/marriage/managers/marriage_match_score_manager.dart';
// import '../../core/games/implementations/marriage/managers/marriage_round_two_completion_manager.dart';
// import '../../core/games/implementations/marriage/managers/marriage_show_manager.dart';
// import '../../core/games/implementations/marriage/mirraage_game.dart';
// import '../../core/games/implementations/marriage/models/marriage_combination.dart';
// import '../../core/games/implementations/marriage/models/marriage_deal_result.dart';
// import '../../core/games/implementations/marriage/models/marriage_maal.dart';
// import '../../core/games/implementations/marriage/validators/marriage_combination_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_dirty_sequence_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_dublee_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_joker_set_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_joker_tunnela_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_pure_sequence_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_qualification_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_round_two_completion_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_trail_validator.dart';
// import '../../core/games/implementations/marriage/validators/marriage_tunnela_validator.dart';
// import '../../core/players/models/player.dart';
// import '../models/marriage_player_view_model.dart';
// import '../state/marriage_ui_state.dart';
// import '../utils/marriage_card_display_helper.dart';
// import '../utils/marriage_combination_helper.dart';
// import 'marriage_bot_manager.dart';
// import '../../core/games/implementations/marriage/validators/marriage_player_hand_validator.dart';

// /// Central UI controller bridging the Flutter Marriage UI with `lib/core`.
// ///
// /// Holds no duplicate game rules or scoring logic; all operations delegate to
// /// [GameManager] and [MarriageGameCoordinator].
// class MarriageGameController extends ChangeNotifier {
//   static const String humanPlayerId = 'player_human';
//   static const List<String> _botNames = ['Aarav', 'Sita', 'Bikash', 'Maya'];

//   final int playerCount;
//   final String humanPlayerName;

//   late final List<Player> _players;
//   late final CardZoneManager _cardZoneManager;
//   late final CardMovementService _cardMovementService;
//   late final GameManager _gameManager;
//   late final MarriageMatchScoreManager _matchScoreManager;
//   late MarriageGameCoordinator _coordinator;
//   late MarriageMaal _dealMaal;
//   late MarriageCombinationHelper _combinationHelper;

//   final MarriageBotManager _botManager = MarriageBotManager();
//   MarriageUiState _uiState = const MarriageUiState();
//   MarriageDealResult? _dealResult;

//   Timer? _botTimer;
//   Timer? _bannerTimer;
//   int _dealCounter = 1;
//   bool _disposed = false;
//   List<List<String>>? _sequenceDraftCardIds;
//   List<List<String>>? _dubleeDraftCardIds;

//   MarriageGameController({
//     required this.playerCount,
//     required this.humanPlayerName,
//   }) {
//     _initializeMatch();
//   }

//   // ---------------------------------------------------------------------------
//   // PUBLIC GETTERS
//   // ---------------------------------------------------------------------------

//   MarriageUiState get uiState => _uiState;
//   MarriageDealResult? get dealResult => _dealResult;
//   MarriageCombinationHelper get combinationHelper => _combinationHelper;
//   MarriageGameCoordinator get coordinator => _coordinator;
//   List<Player> get players => _players;

//   bool get isDealFinished => _coordinator.gameState.isDealFinished;
//   int get roundNumber => _gameManager.gameState.roundNumber;

//   String? get currentTurnPlayerId => _gameManager.turnManager.hasStarted
//       ? _gameManager.turnManager.currentPlayer.id
//       : null;

//   bool get isHumanTurn =>
//       !isDealFinished && currentTurnPlayerId == humanPlayerId;

//   MarriageTurnStage get turnStage => _coordinator.turnProgressManager.stage;

//   bool get canHumanDraw =>
//       isHumanTurn && _coordinator.turnProgressManager.canDraw(humanPlayerId);

//   bool get canHumanDiscard =>
//       isHumanTurn && _coordinator.turnProgressManager.canDiscard(humanPlayerId);

//   bool get canHumanEndTurn =>
//       isHumanTurn && _coordinator.turnProgressManager.canEndTurn(humanPlayerId);

//   bool get canHumanPickupTopDiscard {
//     if (!canHumanDraw) return false;
//     final top = _cardZoneManager.topDiscard;
//     if (top == null) return false;
//     return _coordinator.discardPickupService.turnRules
//         .validateDiscardPickup(
//           gameState: _coordinator.gameState,
//           turnManager: _gameManager.turnManager,
//           requestedPlayerId: humanPlayerId,
//           discardOwnerPlayerId: top.discardedByPlayerId,
//         )
//         .isValid;
//   }

//   MarriagePhase get humanPhase =>
//       _coordinator.gameState.getPhaseForPlayer(humanPlayerId);

//   MarriageMaal? get visibleMaalForHuman =>
//       _coordinator.getMaalForPlayer(playerId: humanPlayerId);

//   int get stockCount => _cardZoneManager.drawPileCount;
//   int get discardCount => _cardZoneManager.discardPileCount;
//   core.Card? get topDiscardCard => _cardZoneManager.topDiscard?.card;

//   List<core.Card> get humanHandOrdered {
//     final lockedIds = humanLockedCardIds;
//     final hand = _cardZoneManager
//         .getPlayerHand(humanPlayerId)
//         .where((card) => !lockedIds.contains(card.id))
//         .toList(growable: false);
//     final byId = {for (final c in hand) c.id: c};
//     final ordered = <core.Card>[];
//     for (final id in _uiState.handOrderIds) {
//       final c = byId.remove(id);
//       if (c != null) ordered.add(c);
//     }
//     ordered.addAll(byId.values);
//     return ordered;
//   }

//   Set<String> get humanLockedCardIds => {
//     ..._coordinator.gameState.getLockedCardIds(humanPlayerId),
//     ...humanShownCombinations
//         .expand((combo) => combo.cards)
//         .map((card) => card.id),
//   };

//   List<MarriageCombination> get humanShownCombinations => [
//     ..._coordinator.gameState.getLockedCombinations(humanPlayerId),
//     ...(_coordinator
//             .gameState
//             .additionalCompletedCombinationsByPlayer[humanPlayerId] ??
//         const []),
//   ];

//   Set<String> get humanInitialDealtCardIds =>
//       _coordinator.gameState.initialDealtCardIdsByPlayer[humanPlayerId] ??
//       const {};

//   int get humanDubleeCount => _combinationHelper.countDublees(humanHandOrdered);

//   int get humanSequenceCount =>
//       _combinationHelper.findRoundOneSets(humanHandOrdered).length;

//   List<List<String>>? get showDraftCardIds {
//     final useDublees = humanPhase == MarriagePhase.secondRound
//         ? _coordinator.gameState.getQualificationRoute(humanPlayerId) ==
//               MarriageQualificationRoute.dublees
//         : _uiState.showDubleeMode;
//     return useDublees ? _dubleeDraftCardIds : _sequenceDraftCardIds;
//   }

//   void saveShowDraft(bool dubleeMode, List<List<String>> groups) {
//     final copy = groups.map((group) => List<String>.from(group)).toList();
//     if (dubleeMode) {
//       _dubleeDraftCardIds = copy;
//     } else {
//       _sequenceDraftCardIds = copy;
//     }
//   }

//   bool get canHumanOpenShowModal {
//     if (isDealFinished) return false;
//     if (_coordinator.gameState.resignedPlayerIds.contains(humanPlayerId)) {
//       return false;
//     }
//     // Show/Finish is allowed with 21 cards (awaitingDraw) or
//     // 22 cards (awaitingEndTurn, after drawing or picking up a discard).
//     final hand = _cardZoneManager.getPlayerHand(humanPlayerId);
//     final cardsPerPlayer = MarriageGame.rules.cardsPerPlayer;
//     return isHumanTurn &&
//         (hand.length == cardsPerPlayer || hand.length == cardsPerPlayer + 1);
//   }

//   Map<String, int> get matchScores => _coordinator.matchScores;

//   List<MarriagePlayerViewModel> get opponentViewModels {
//     final humanIdx = _players.indexWhere((p) => p.id == humanPlayerId);
//     final orderedOpponents = <Player>[];
//     for (var i = 1; i < _players.length; i++) {
//       orderedOpponents.add(_players[(humanIdx + i) % _players.length]);
//     }
//     return orderedOpponents.map(_toPlayerViewModel).toList(growable: false);
//   }

//   MarriagePlayerViewModel get humanViewModel =>
//       _toPlayerViewModel(_players.firstWhere((p) => p.id == humanPlayerId));

//   MarriagePlayerViewModel _toPlayerViewModel(Player p) {
//     final state = _coordinator.gameState;
//     final shownCardIds = {
//       ...state.getLockedCardIds(p.id),
//       ...(state.additionalCompletedCombinationsByPlayer[p.id] ?? const [])
//           .expand((combo) => combo.cards)
//           .map((card) => card.id),
//     };
//     final visibleCardCount = _cardZoneManager
//         .getPlayerHand(p.id)
//         .where((card) => !shownCardIds.contains(card.id))
//         .length;
//     return MarriagePlayerViewModel(
//       id: p.id,
//       name: p.name,
//       seatIndex: p.seatIndex,
//       isBot: p.isBot,
//       isHuman: p.isHuman,
//       cardCount: visibleCardCount,
//       matchScore: _coordinator.getPlayerMatchScore(p.id),
//       isCurrentTurn: currentTurnPlayerId == p.id,
//       isDealer: _gameManager.gameState.dealerPlayerId == p.id,
//       hasQualified: state.qualifiedPlayerIds.contains(p.id),
//       hasSeenMaal: state.playersWhoHaveSeenMaal.contains(p.id),
//       hasResigned: state.resignedPlayerIds.contains(p.id),
//       hasFinished: state.finishedPlayerIds.contains(p.id),
//       phase: state.getPhaseForPlayer(p.id),
//       qualificationRoute: state.getQualificationRoute(p.id),
//       lockedCombinations: state.getLockedCombinations(p.id),
//       additionalCombinations:
//           state.additionalCompletedCombinationsByPlayer[p.id] ?? const [],
//       isThinking: _uiState.thinkingBotId == p.id,
//     );
//   }

//   String get turnStatusText {
//     if (isDealFinished) {
//       final winnerId = _coordinator.gameState.dealWinnerPlayerId;
//       final winnerName = winnerId == null
//           ? 'No winner'
//           : _players.firstWhere((p) => p.id == winnerId).name;
//       return 'Deal finished · $winnerName';
//     }
//     if (isHumanTurn) {
//       switch (turnStage) {
//         case MarriageTurnStage.awaitingDraw:
//           return 'Your turn · Draw from Stock or Discard';
//         case MarriageTurnStage.awaitingDiscard:
//           return 'Your turn · Discard 1 card';
//         case MarriageTurnStage.awaitingEndTurn:
//           return humanPhase == MarriagePhase.firstRound
//               ? 'Show 3 sets / 7 Dublees or End Turn'
//               : 'Finish Round 2 or End Turn';
//       }
//     }
//     final activeId = currentTurnPlayerId;
//     if (activeId == null) return 'Preparing deal...';
//     final activeName = _players.firstWhere((p) => p.id == activeId).name;
//     return '$activeName is playing...';
//   }

//   // ---------------------------------------------------------------------------
//   // INITIALIZATION & DEAL LIFECYCLE
//   // ---------------------------------------------------------------------------

//   void _initializeMatch() {
//     final count = playerCount.clamp(
//       MarriageGame.rules.minPlayers,
//       MarriageGame.rules.maxPlayers,
//     );

//     _players = [
//       Player(
//         id: humanPlayerId,
//         name: humanPlayerName.trim().isEmpty ? 'You' : humanPlayerName.trim(),
//         type: PlayerType.localHuman,
//         seatIndex: 0,
//       ),
//       for (var i = 0; i < count - 1; i++)
//         Player(
//           id: 'bot_$i',
//           name: _botNames[i % _botNames.length],
//           type: PlayerType.bot,
//           seatIndex: i + 1,
//         ),
//     ];

//     final cards = CardGenerator.generateCards(
//       numberOfDecks: MarriageGame.rules.numberOfDecks,
//       jokerCount: MarriageGame.rules.jokerCount,
//       supermanCount: MarriageGame.rules.supermanCount,
//     );

//     _cardZoneManager = CardZoneManager();
//     _cardMovementService = CardMovementService(
//       cardZoneManager: _cardZoneManager,
//       ruleValidator: const GameRuleValidator(),
//     );

//     _gameManager = GameManager(
//       matchId: 'marriage_match_${DateTime.now().millisecondsSinceEpoch}',
//       rules: MarriageGame.rules,
//       players: _players,
//       cards: cards,
//       cardZoneManager: _cardZoneManager,
//       cardMovementService: _cardMovementService,
//     );

//     _matchScoreManager = MarriageMatchScoreManager();
//     _gameManager.initializeMatch();
//     _gameManager.startGame(initialDealerId: _players.last.id);

//     _setupCoordinatorForCurrentDeal();
//   }

//   void _setupCoordinatorForCurrentDeal() {
//     _dealResult = null;
//     _sequenceDraftCardIds = null;
//     _dubleeDraftCardIds = null;
//     _dealMaal = _selectDealMaalFromDrawPile();
//     _combinationHelper = MarriageCombinationHelper(dealMaal: _dealMaal);

//     final maalManager = MarriageMaalManager(maal: _dealMaal);
//     final combinationValidator = MarriageCombinationValidator(
//       maalManager: maalManager,
//       pureSequenceValidator: const MarriagePureSequenceValidator(),
//       dirtySequenceValidator: const MarriageDirtySequenceValidator(),
//       trailValidator: const MarriageTrailValidator(),
//       tunnelaValidator: const MarriageTunnelaValidator(),
//       dubleeValidator: const MarriageDubleeValidator(),
//       jokerSetValidator: const MarriageJokerSetValidator(),
//       jokerTunnelaValidator: const MarriageJokerTunnelaValidator(),
//     );

// final showManager = MarriageShowManager(
//   qualificationValidator: MarriageQualificationValidator(
//     combinationValidator: combinationValidator,
//   ),
//   maalRevealManager: const MarriageMaalRevealManager(),
//   handValidator: const MarriagePlayerHandValidator(),
// );

//     final roundTwoCompletionManager = MarriageRoundTwoCompletionManager(
//       completionValidator: MarriageRoundTwoCompletionValidator(
//         combinationValidator: combinationValidator,
//       ),
//       dealEndManager: const MarriageDealEndManager(),
//     );

//     final dealId = 'deal_$_dealCounter';
//     final initialState = const MarriageGame().createInitialState(
//       dealId: dealId,
//     );

//     _coordinator = MarriageGameCoordinator(
//       cardZoneManager: _cardZoneManager,
//       turnManager: _gameManager.turnManager,
//       initialGameState: initialState,
//       rules: MarriageGame.rules,
//       roundTwoCompletionManager: roundTwoCompletionManager,
//       showManager: showManager,
//       matchScoreManager: _matchScoreManager,
//     );

//     // Sync TurnProgressManager with GameManager's already-started TurnManager.
//     _coordinator.turnProgressManager.beginTurn(
//       _gameManager.turnManager.currentPlayer.id,
//     );

//     final sortedHand = MarriageCardDisplayHelper.sortForDisplay(
//       _cardZoneManager.getPlayerHand(humanPlayerId),
//     );
//     _uiState = MarriageUiState(
//       handOrderIds: sortedHand.map((c) => c.id).toList(),
//     );

//     _scheduleBotIfNeeded();
//     notifyListeners();
//   }

//   MarriageMaal _selectDealMaalFromDrawPile() {
//     final normalCards = _cardZoneManager.drawPile
//         .where((c) => c.isNormal && c.suit != core.CardSuit.special)
//         .toList();
//     if (normalCards.isEmpty) {
//       return const MarriageMaal(
//         tipluRank: core.CardRank.ace,
//         tipluSuit: core.CardSuit.spades,
//       );
//     }
//     final picked = normalCards.first;
//     return MarriageMaal(tipluRank: picked.rank, tipluSuit: picked.suit);
//   }

//   void startNextDeal() {
//     _botTimer?.cancel();
//     _dealCounter++;
//     _gameManager.startNextRound();
//     _setupCoordinatorForCurrentDeal();
//     showBanner('Deal $_dealCounter started');
//   }

//   // ---------------------------------------------------------------------------
//   // HUMAN PLAYER ACTIONS (ALL DELEGATE TO CORE)
//   // ---------------------------------------------------------------------------

//   void drawFromDeck() {
//     final result = _coordinator.drawFromDeck(playerId: humanPlayerId);
//     if (!result.success) {
//       showBanner(result.message);
//       return;
//     }
//     _syncHandOrder();
//     if (result.cards.isNotEmpty) {
//       _uiState = _uiState.copyWith(selectedCardId: result.cards.first.id);
//     }
//     notifyListeners();
//   }

//   void pickUpLatestDiscard() {
//     final result = _coordinator.pickUpLatestDiscard(playerId: humanPlayerId);
//     if (!result.success) {
//       showBanner(result.message);
//       return;
//     }
//     _syncHandOrder();
//     if (result.cards.isNotEmpty) {
//       _uiState = _uiState.copyWith(selectedCardId: result.cards.first.id);
//     }
//     notifyListeners();
//   }

//   bool _endingHumanTurn = false;

//   void discardCard(String cardId) {
//     if (humanLockedCardIds.contains(cardId)) {
//       showBanner('That card is already shown and cannot be discarded.');
//       return;
//     }
//     final result = _coordinator.discardCard(
//       playerId: humanPlayerId,
//       cardId: cardId,
//     );
//     if (!result.success) {
//       showBanner(result.message);
//       return;
//     }
//     _uiState = _uiState.copyWith(clearSelectedCard: true);
//     _syncHandOrder();
//     endHumanTurn();
//   }

//   void endHumanTurn() {
//     if (_endingHumanTurn || !isHumanTurn) return;
//     _endingHumanTurn = true;
//     final result = _coordinator.endTurn(playerId: humanPlayerId);
//     if (!result.isValid) {
//       _endingHumanTurn = false;
//       showBanner(result.reason ?? 'Cannot end turn yet.');
//       return;
//     }
//     _uiState = _uiState.copyWith(
//       clearSelectedCard: true,
//       showModalOpen: false,
//       modalCardIds: const {},
//     );
//     _scheduleBotIfNeeded();
//     notifyListeners();
//     _endingHumanTurn = false;
//   }

//   String? submitInitialShow(List<MarriageCombination> combinations) {
//     final result = _coordinator.showInitialSets(
//       playerId: humanPlayerId,
//       combinations: combinations,
//       firstRevealedMaal: _coordinator.gameState.maal == null ? _dealMaal : null,
//     );
//     if (!result.isSuccessful) {
//       return result.validationResult.reason ?? 'Invalid combinations for Show.';
//     }
//     _uiState = _uiState.copyWith(
//       showModalOpen: false,
//       modalCardIds: const {},
//       clearSelectedCard: true,
//     );
//     showBanner('Qualified for Round 2! Maal revealed.');
//     notifyListeners();
//     return null;
//   }

//   String? submitRoundTwoCompletion(
//     List<MarriageCombination> additionalCombinations,
//   ) {
//     final result = _coordinator.completeRoundTwo(
//       playerId: humanPlayerId,
//       additionalCombinations: additionalCombinations,
//     );
//     if (!result.isSuccessful) {
//       return result.validationResult.reason ??
//           'Invalid combinations for Round 2 completion.';
//     }
//     _uiState = _uiState.copyWith(
//       showModalOpen: false,
//       modalCardIds: const {},
//       clearSelectedCard: true,
//     );
//     _finalizeDealIfFinished();
//     notifyListeners();
//     return null;
//   }

//   void resignHumanPlayer() {
//     if (isDealFinished) return;
//     _botTimer?.cancel();
//     _coordinator.resignPlayer(playerId: humanPlayerId);
//     _syncHandOrder();
//     _finalizeDealIfFinished();
//     if (!isDealFinished) {
//       _scheduleBotIfNeeded();
//     }
//     notifyListeners();
//   }

//   // ---------------------------------------------------------------------------
//   // UI-ONLY HAND INTERACTIONS
//   // ---------------------------------------------------------------------------

//   void selectCard(String cardId) {
//     final next = _uiState.selectedCardId == cardId ? null : cardId;
//     _uiState = _uiState.copyWith(
//       selectedCardId: next,
//       clearSelectedCard: next == null,
//     );
//     notifyListeners();
//   }

//   void reorderHand(String movedId, String targetId) {
//     if (movedId == targetId) return;
//     final order = List<String>.from(humanHandOrdered.map((c) => c.id));
//     final oldIdx = order.indexOf(movedId);
//     final newIdx = order.indexOf(targetId);
//     if (oldIdx == -1 || newIdx == -1) return;
//     final item = order.removeAt(oldIdx);
//     order.insert(newIdx, item);
//     _uiState = _uiState.copyWith(handOrderIds: order);
//     notifyListeners();
//   }

//   void arrangeHand() {
//     final sorted = MarriageCardDisplayHelper.sortForDisplay(humanHandOrdered);
//     _uiState = _uiState.copyWith(
//       handOrderIds: sorted.map((c) => c.id).toList(),
//     );
//     notifyListeners();
//   }

//   void openShowModal({bool dubleeMode = false}) {
//     _uiState = _uiState.copyWith(
//       showModalOpen: true,
//       showDubleeMode: dubleeMode,
//     );
//     notifyListeners();
//   }

//   void closeShowModal() {
//     _uiState = _uiState.copyWith(showModalOpen: false, modalCardIds: const {});
//     notifyListeners();
//   }

//   void showBanner(String message) {
//     _bannerTimer?.cancel();
//     _uiState = _uiState.copyWith(bannerMessage: message);
//     notifyListeners();
//     _bannerTimer = Timer(const Duration(milliseconds: 2400), () {
//       if (_disposed) return;
//       _uiState = _uiState.copyWith(clearBanner: true);
//       notifyListeners();
//     });
//   }

//   void _syncHandOrder() {
//     final lockedIds = humanLockedCardIds;
//     final currentIds = _cardZoneManager
//         .getPlayerHand(humanPlayerId)
//         .where((card) => !lockedIds.contains(card.id))
//         .map((c) => c.id)
//         .toSet();
//     final kept = _uiState.handOrderIds.where(currentIds.contains).toList();
//     for (final id in currentIds) {
//       if (!kept.contains(id)) kept.add(id);
//     }
//     _uiState = _uiState.copyWith(handOrderIds: kept);
//   }

//   // ---------------------------------------------------------------------------
//   // BOT TURN ORCHESTRATION
//   // ---------------------------------------------------------------------------

//   void _scheduleBotIfNeeded() {
//     _botTimer?.cancel();
//     if (_disposed || isDealFinished) return;

//     final currentId = currentTurnPlayerId;
//     if (currentId == null || currentId == humanPlayerId) {
//       _uiState = _uiState.copyWith(clearThinkingBot: true);
//       return;
//     }

//     _uiState = _uiState.copyWith(thinkingBotId: currentId);
//     notifyListeners();

//     _botTimer = Timer(const Duration(milliseconds: 950), () {
//       if (_disposed || isDealFinished) return;
//       _botManager.performDraw(
//         coordinator: _coordinator,
//         botId: currentId,
//         combinationHelper: _combinationHelper,
//       );
//       notifyListeners();

//       _botTimer = Timer(const Duration(milliseconds: 950), () {
//         if (_disposed || isDealFinished) return;
//         _botManager.performActionAndEndTurn(
//           coordinator: _coordinator,
//           botId: currentId,
//           dealMaal: _dealMaal,
//           combinationHelper: _combinationHelper,
//         );
//         _uiState = _uiState.copyWith(clearThinkingBot: true);
//         _finalizeDealIfFinished();
//         if (!isDealFinished) {
//           _scheduleBotIfNeeded();
//         }
//         notifyListeners();
//       });
//     });
//   }

//   void _finalizeDealIfFinished() {
//     if (!isDealFinished || _dealResult != null) return;
//     _botTimer?.cancel();
//     _dealResult = _coordinator.createDealResult();
//   }

//   @override
//   void dispose() {
//     _disposed = true;
//     _botTimer?.cancel();
//     _bannerTimer?.cancel();
//     super.dispose();
//   }
// }



