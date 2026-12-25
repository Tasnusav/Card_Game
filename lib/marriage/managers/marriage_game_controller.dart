import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/cards/generators/card_generate.dart.dart';
import '../../core/cards/manager/card_zone_manager.dart';
import '../../core/cards/models/cards.dart' as core;
import '../../core/game_engine/enums/player_type.dart';
import '../../core/game_engine/managers/game_manager.dart';
import '../../core/game_engine/services/card_movement_service.dart';
import '../../core/game_engine/validators/game_rule_validation_result.dart';
import '../../core/game_engine/validators/game_rule_validator.dart';
import '../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
import '../../core/games/implementations/marriage/enums/marriage_turn_stage.dart';
import '../../core/games/implementations/marriage/managers/marriage_deal_end_manager.dart';
import '../../core/games/implementations/marriage/managers/marriage_game_coordinator.dart';
import '../../core/games/implementations/marriage/managers/marriage_maal_manager.dart';
import '../../core/games/implementations/marriage/managers/marriage_maal_reveal_manager.dart';
import '../../core/games/implementations/marriage/managers/marriage_match_score_manager.dart';
import '../../core/games/implementations/marriage/managers/marriage_round_two_completion_manager.dart';
import '../../core/games/implementations/marriage/managers/marriage_show_manager.dart';
import '../../core/games/implementations/marriage/mirraage_game.dart';
import '../../core/games/implementations/marriage/models/marriage_combination.dart';
import '../../core/games/implementations/marriage/models/marriage_deal_result.dart';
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
import '../../core/players/models/player.dart';
import '../models/marriage_player_view_model.dart';
import '../state/marriage_ui_state.dart';
import '../utils/marriage_card_display_helper.dart';
import '../utils/marriage_combination_helper.dart';
import 'marriage_bot_manager.dart';
import '../../core/games/implementations/marriage/validators/marriage_player_hand_validator.dart';

/// Central UI controller bridging the Flutter Marriage UI with `lib/core`.
///
/// Holds no duplicate game rules or scoring logic; all operations delegate to
/// [GameManager] and [MarriageGameCoordinator].
class MarriageGameController extends ChangeNotifier {
  static const String humanPlayerId = 'player_human';
  static const List<String> _botNames = ['Aarav', 'Sita', 'Bikash', 'Maya'];

  final int playerCount;
  final String humanPlayerName;

  late final List<Player> _players;
  late final CardZoneManager _cardZoneManager;
  late final CardMovementService _cardMovementService;
  late final GameManager _gameManager;
  late final MarriageMatchScoreManager _matchScoreManager;
  late MarriageGameCoordinator _coordinator;
  late MarriageMaal _dealMaal;
  late MarriageCombinationHelper _combinationHelper;

  final MarriageBotManager _botManager = MarriageBotManager();
  MarriageUiState _uiState = const MarriageUiState();
  MarriageDealResult? _dealResult;

  Timer? _botTimer;
  Timer? _bannerTimer;
  int _dealCounter = 1;
  bool _disposed = false;
  int _nextInteractionToken = 1;
  int? _activeInteractionToken;
  List<List<String>>? _sequenceDraftCardIds;
  List<List<String>>? _dubleeDraftCardIds;

  MarriageGameController({
    required this.playerCount,
    required this.humanPlayerName,
  }) {
    _initializeMatch();
  }

  // ---------------------------------------------------------------------------
  // PUBLIC GETTERS
  // ---------------------------------------------------------------------------

  MarriageUiState get uiState => _uiState;
  MarriageDealResult? get dealResult => _dealResult;
  MarriageCombinationHelper get combinationHelper => _combinationHelper;
  MarriageGameCoordinator get coordinator => _coordinator;
  List<Player> get players => _players;

  bool get isDealFinished => _coordinator.gameState.isDealFinished;
  int get roundNumber => _gameManager.gameState.roundNumber;

  String? get currentTurnPlayerId => _gameManager.turnManager.hasStarted
      ? _gameManager.turnManager.currentPlayer.id
      : null;

  bool get isHumanTurn =>
      !isDealFinished && currentTurnPlayerId == humanPlayerId;

  MarriageTurnStage get turnStage => _coordinator.turnProgressManager.stage;

  bool get canHumanDraw =>
      isHumanTurn && _coordinator.turnProgressManager.canDraw(humanPlayerId);

  bool get canHumanDiscard =>
      isHumanTurn && _coordinator.turnProgressManager.canDiscard(humanPlayerId);

  bool get canHumanEndTurn =>
      isHumanTurn && _coordinator.turnProgressManager.canEndTurn(humanPlayerId);

  bool get canHumanPickupTopDiscard {
    if (!canHumanDraw) return false;
    final top = _cardZoneManager.topDiscard;
    if (top == null) return false;
    return _coordinator.discardPickupService.turnRules
        .validateDiscardPickup(
          gameState: _coordinator.gameState,
          turnManager: _gameManager.turnManager,
          requestedPlayerId: humanPlayerId,
          discardOwnerPlayerId: top.discardedByPlayerId,
        )
        .isValid;
  }

  MarriagePhase get humanPhase =>
      _coordinator.gameState.getPhaseForPlayer(humanPlayerId);

  MarriageMaal? get visibleMaalForHuman =>
      _coordinator.getMaalForPlayer(playerId: humanPlayerId);

  int get stockCount => _cardZoneManager.drawPileCount;
  int get discardCount => _cardZoneManager.discardPileCount;
  core.Card? get topDiscardCard => _cardZoneManager.topDiscard?.card;

  /// Read-only peek at the exact next card to be drawn from the draw pile.
  /// Does not remove the card or alter its zone.
  core.Card? get topDrawCard =>
      _cardZoneManager.drawPile.isEmpty ? null : _cardZoneManager.drawPile.last;

  bool get isInteractionLocked => _activeInteractionToken != null;
  int? get activeInteractionToken => _activeInteractionToken;

  /// Acquires the single-interaction lock for a drag or tap card transfer.
  /// Returns a unique token on success, or `null` if another interaction is active.
  int? tryBeginCardInteraction() {
    if (_disposed || _activeInteractionToken != null) return null;
    final token = _nextInteractionToken++;
    _activeInteractionToken = token;
    return token;
  }

  /// Releases the single-interaction lock if [token] owns it.
  void endCardInteraction(int? token) {
    if (token == null || _activeInteractionToken != token) return;
    _activeInteractionToken = null;
  }

  /// Authoritative read-only check from core whether [cardId] can be discarded.
  GameRuleValidationResult validateDiscardCard(String cardId) {
    return _coordinator.validateDiscardCard(
      playerId: humanPlayerId,
      cardId: cardId,
    );
  }

  List<core.Card> get humanHandOrdered {
    final lockedIds = humanLockedCardIds;
    final hand = _cardZoneManager
        .getPlayerHand(humanPlayerId)
        .where((card) => !lockedIds.contains(card.id))
        .toList(growable: false);
    final byId = {for (final c in hand) c.id: c};
    final ordered = <core.Card>[];
    for (final id in _uiState.handOrderIds) {
      final c = byId.remove(id);
      if (c != null) ordered.add(c);
    }
    ordered.addAll(byId.values);
    return ordered;
  }

  Set<String> get humanLockedCardIds => {
    ..._coordinator.gameState.getLockedCardIds(humanPlayerId),
    ...humanShownCombinations
        .expand((combo) => combo.cards)
        .map((card) => card.id),
  };

  List<MarriageCombination> get humanShownCombinations => [
    ..._coordinator.gameState.getLockedCombinations(humanPlayerId),
    ...(_coordinator
            .gameState
            .additionalCompletedCombinationsByPlayer[humanPlayerId] ??
        const []),
  ];

  Set<String> get humanInitialDealtCardIds =>
      _coordinator.gameState.initialDealtCardIdsByPlayer[humanPlayerId] ??
      const {};

  int get humanDubleeCount => _combinationHelper.countDublees(humanHandOrdered);

  int get humanSequenceCount =>
      _combinationHelper.findRoundOneSets(humanHandOrdered).length;

  List<List<String>>? get showDraftCardIds {
    final useDublees = humanPhase == MarriagePhase.secondRound
        ? _coordinator.gameState.getQualificationRoute(humanPlayerId) ==
              MarriageQualificationRoute.dublees
        : _uiState.showDubleeMode;
    return useDublees ? _dubleeDraftCardIds : _sequenceDraftCardIds;
  }

  void saveShowDraft(bool dubleeMode, List<List<String>> groups) {
    final copy = groups.map((group) => List<String>.from(group)).toList();
    if (dubleeMode) {
      _dubleeDraftCardIds = copy;
    } else {
      _sequenceDraftCardIds = copy;
    }
  }

  bool get canHumanOpenShowModal {
    if (isDealFinished) return false;
    if (_coordinator.gameState.resignedPlayerIds.contains(humanPlayerId)) {
      return false;
    }
    // Show/Finish is allowed with 21 cards (awaitingDraw) or
    // 22 cards (awaitingEndTurn, after drawing or picking up a discard).
    final hand = _cardZoneManager.getPlayerHand(humanPlayerId);
    final cardsPerPlayer = MarriageGame.rules.cardsPerPlayer;
    return isHumanTurn &&
        (hand.length == cardsPerPlayer || hand.length == cardsPerPlayer + 1);
  }

  Map<String, int> get matchScores => _coordinator.matchScores;

  List<MarriagePlayerViewModel> get opponentViewModels {
    final humanIdx = _players.indexWhere((p) => p.id == humanPlayerId);
    final orderedOpponents = <Player>[];
    for (var i = 1; i < _players.length; i++) {
      orderedOpponents.add(_players[(humanIdx + i) % _players.length]);
    }
    return orderedOpponents.map(_toPlayerViewModel).toList(growable: false);
  }

  MarriagePlayerViewModel get humanViewModel =>
      _toPlayerViewModel(_players.firstWhere((p) => p.id == humanPlayerId));

  MarriagePlayerViewModel _toPlayerViewModel(Player p) {
    final state = _coordinator.gameState;
    final shownCardIds = {
      ...state.getLockedCardIds(p.id),
      ...(state.additionalCompletedCombinationsByPlayer[p.id] ?? const [])
          .expand((combo) => combo.cards)
          .map((card) => card.id),
    };
    final visibleCardCount = _cardZoneManager
        .getPlayerHand(p.id)
        .where((card) => !shownCardIds.contains(card.id))
        .length;
    return MarriagePlayerViewModel(
      id: p.id,
      name: p.name,
      seatIndex: p.seatIndex,
      isBot: p.isBot,
      isHuman: p.isHuman,
      cardCount: visibleCardCount,
      matchScore: _coordinator.getPlayerMatchScore(p.id),
      isCurrentTurn: currentTurnPlayerId == p.id,
      isDealer: _gameManager.gameState.dealerPlayerId == p.id,
      hasQualified: state.qualifiedPlayerIds.contains(p.id),
      hasSeenMaal: state.playersWhoHaveSeenMaal.contains(p.id),
      hasResigned: state.resignedPlayerIds.contains(p.id),
      hasFinished: state.finishedPlayerIds.contains(p.id),
      phase: state.getPhaseForPlayer(p.id),
      qualificationRoute: state.getQualificationRoute(p.id),
      lockedCombinations: state.getLockedCombinations(p.id),
      additionalCombinations:
          state.additionalCompletedCombinationsByPlayer[p.id] ?? const [],
      isThinking: _uiState.thinkingBotId == p.id,
    );
  }

  String get turnStatusText {
    if (isDealFinished) {
      final winnerId = _coordinator.gameState.dealWinnerPlayerId;
      final winnerName = winnerId == null
          ? 'No winner'
          : _players.firstWhere((p) => p.id == winnerId).name;
      return 'Deal finished · $winnerName';
    }
    if (isHumanTurn) {
      switch (turnStage) {
        case MarriageTurnStage.awaitingDraw:
          return 'Your turn · Draw from Stock or Discard';
        case MarriageTurnStage.awaitingDiscard:
          return 'Your turn · Discard 1 card';
        case MarriageTurnStage.awaitingEndTurn:
          return humanPhase == MarriagePhase.firstRound
              ? 'Show 3 sets / 7 Dublees or End Turn'
              : 'Finish Round 2 or End Turn';
      }
    }
    final activeId = currentTurnPlayerId;
    if (activeId == null) return 'Preparing deal...';
    final activeName = _players.firstWhere((p) => p.id == activeId).name;
    return '$activeName is playing...';
  }

  // ---------------------------------------------------------------------------
  // INITIALIZATION & DEAL LIFECYCLE
  // ---------------------------------------------------------------------------

  void _initializeMatch() {
    final count = playerCount.clamp(
      MarriageGame.rules.minPlayers,
      MarriageGame.rules.maxPlayers,
    );

    _players = [
      Player(
        id: humanPlayerId,
        name: humanPlayerName.trim().isEmpty ? 'You' : humanPlayerName.trim(),
        type: PlayerType.localHuman,
        seatIndex: 0,
      ),
      for (var i = 0; i < count - 1; i++)
        Player(
          id: 'bot_$i',
          name: _botNames[i % _botNames.length],
          type: PlayerType.bot,
          seatIndex: i + 1,
        ),
    ];

    final cards = CardGenerator.generateCards(
      numberOfDecks: MarriageGame.rules.numberOfDecks,
      jokerCount: MarriageGame.rules.jokerCount,
      supermanCount: MarriageGame.rules.supermanCount,
    );

    _cardZoneManager = CardZoneManager();
    _cardMovementService = CardMovementService(
      cardZoneManager: _cardZoneManager,
      ruleValidator: const GameRuleValidator(),
    );

    _gameManager = GameManager(
      matchId: 'marriage_match_${DateTime.now().millisecondsSinceEpoch}',
      rules: MarriageGame.rules,
      players: _players,
      cards: cards,
      cardZoneManager: _cardZoneManager,
      cardMovementService: _cardMovementService,
    );

    _matchScoreManager = MarriageMatchScoreManager();
    _gameManager.initializeMatch();
    _gameManager.startGame(initialDealerId: _players.last.id);

    _setupCoordinatorForCurrentDeal();
  }

  void _setupCoordinatorForCurrentDeal() {
    _dealResult = null;
    _sequenceDraftCardIds = null;
    _dubleeDraftCardIds = null;
    _dealMaal = _selectDealMaalFromDrawPile();
    _combinationHelper = MarriageCombinationHelper(dealMaal: _dealMaal);

    final maalManager = MarriageMaalManager(maal: _dealMaal);
    final combinationValidator = MarriageCombinationValidator(
      maalManager: maalManager,
      pureSequenceValidator: const MarriagePureSequenceValidator(),
      dirtySequenceValidator: const MarriageDirtySequenceValidator(),
      trailValidator: const MarriageTrailValidator(),
      tunnelaValidator: const MarriageTunnelaValidator(),
      dubleeValidator: const MarriageDubleeValidator(),
      jokerSetValidator: const MarriageJokerSetValidator(),
      jokerTunnelaValidator: const MarriageJokerTunnelaValidator(),
    );

    final showManager = MarriageShowManager(
      qualificationValidator: MarriageQualificationValidator(
        combinationValidator: combinationValidator,
      ),
      maalRevealManager: const MarriageMaalRevealManager(),
      handValidator: const MarriagePlayerHandValidator(),
    );

    final roundTwoCompletionManager = MarriageRoundTwoCompletionManager(
      completionValidator: MarriageRoundTwoCompletionValidator(
        combinationValidator: combinationValidator,
      ),
      dealEndManager: const MarriageDealEndManager(),
    );

    final dealId = 'deal_$_dealCounter';
    final initialState = const MarriageGame().createInitialState(
      dealId: dealId,
    );

    _coordinator = MarriageGameCoordinator(
      cardZoneManager: _cardZoneManager,
      turnManager: _gameManager.turnManager,
      initialGameState: initialState,
      rules: MarriageGame.rules,
      roundTwoCompletionManager: roundTwoCompletionManager,
      showManager: showManager,
      matchScoreManager: _matchScoreManager,
    );

    // Sync TurnProgressManager with GameManager's already-started TurnManager.
    _coordinator.turnProgressManager.beginTurn(
      _gameManager.turnManager.currentPlayer.id,
    );

    final sortedHand = MarriageCardDisplayHelper.sortForDisplay(
      _cardZoneManager.getPlayerHand(humanPlayerId),
    );
    _uiState = MarriageUiState(
      handOrderIds: sortedHand.map((c) => c.id).toList(),
    );

    _scheduleBotIfNeeded();
    notifyListeners();
  }

  MarriageMaal _selectDealMaalFromDrawPile() {
    final normalCards = _cardZoneManager.drawPile
        .where((c) => c.isNormal && c.suit != core.CardSuit.special)
        .toList();
    if (normalCards.isEmpty) {
      return const MarriageMaal(
        tipluRank: core.CardRank.ace,
        tipluSuit: core.CardSuit.spades,
      );
    }
    final picked = normalCards.first;
    return MarriageMaal(tipluRank: picked.rank, tipluSuit: picked.suit);
  }

  void startNextDeal() {
    _botTimer?.cancel();
    _dealCounter++;
    _gameManager.startNextRound();
    _setupCoordinatorForCurrentDeal();
    showBanner('Deal $_dealCounter started');
  }

  // ---------------------------------------------------------------------------
  // HUMAN PLAYER ACTIONS (ALL DELEGATE TO CORE)
  // ---------------------------------------------------------------------------

  core.Card? drawFromDeck({
    int? insertIndex,
    String? expectedCardId,
    int? interactionToken,
  }) {
    if (interactionToken != null &&
        _activeInteractionToken != null &&
        _activeInteractionToken != interactionToken) {
      return null;
    }
    if (interactionToken == null && _activeInteractionToken != null) {
      return null;
    }

    final ownedToken = interactionToken ?? tryBeginCardInteraction();
    if (ownedToken == null) return null;

    try {
      if (expectedCardId != null && topDrawCard?.id != expectedCardId) {
        showBanner('Draw pile changed before card could be drawn.');
        return null;
      }

      final result = _coordinator.drawFromDeck(playerId: humanPlayerId);
      if (!result.success) {
        showBanner(result.message);
        return null;
      }

      final drawn = result.cards.isNotEmpty ? result.cards.first : null;
      _syncHandOrder(
        insertedCardId: drawn?.id,
        insertIndex: insertIndex,
      );
      if (drawn != null) {
        _uiState = _uiState.copyWith(selectedCardId: drawn.id);
      }
      notifyListeners();
      return drawn;
    } finally {
      endCardInteraction(ownedToken);
    }
  }

  core.Card? pickUpLatestDiscard({
    int? insertIndex,
    String? expectedCardId,
    int? interactionToken,
  }) {
    if (interactionToken != null &&
        _activeInteractionToken != null &&
        _activeInteractionToken != interactionToken) {
      return null;
    }
    if (interactionToken == null && _activeInteractionToken != null) {
      return null;
    }

    final ownedToken = interactionToken ?? tryBeginCardInteraction();
    if (ownedToken == null) return null;

    try {
      if (expectedCardId != null && topDiscardCard?.id != expectedCardId) {
        showBanner('Discard pile changed before card could be picked up.');
        return null;
      }

      final result = _coordinator.pickUpLatestDiscard(playerId: humanPlayerId);
      if (!result.success) {
        showBanner(result.message);
        return null;
      }

      final picked = result.cards.isNotEmpty ? result.cards.first : null;
      _syncHandOrder(
        insertedCardId: picked?.id,
        insertIndex: insertIndex,
      );
      if (picked != null) {
        _uiState = _uiState.copyWith(selectedCardId: picked.id);
      }
      notifyListeners();
      return picked;
    } finally {
      endCardInteraction(ownedToken);
    }
  }

  bool _endingHumanTurn = false;

  bool discardCard(String cardId, {int? interactionToken}) {
    if (interactionToken != null &&
        _activeInteractionToken != null &&
        _activeInteractionToken != interactionToken) {
      return false;
    }
    if (interactionToken == null && _activeInteractionToken != null) {
      return false;
    }

    final ownedToken = interactionToken ?? tryBeginCardInteraction();
    if (ownedToken == null) return false;

    try {
      if (humanLockedCardIds.contains(cardId)) {
        showBanner('That card is already shown and cannot be discarded.');
        return false;
      }
      final result = _coordinator.discardCard(
        playerId: humanPlayerId,
        cardId: cardId,
      );
      if (!result.success) {
        showBanner(result.message);
        return false;
      }
      _uiState = _uiState.copyWith(clearSelectedCard: true);
      _syncHandOrder();
      endHumanTurn();
      return true;
    } finally {
      endCardInteraction(ownedToken);
    }
  }

  void endHumanTurn() {
    if (_endingHumanTurn || !isHumanTurn) return;
    _endingHumanTurn = true;
    final result = _coordinator.endTurn(playerId: humanPlayerId);
    if (!result.isValid) {
      _endingHumanTurn = false;
      showBanner(result.reason ?? 'Cannot end turn yet.');
      return;
    }
    _uiState = _uiState.copyWith(
      clearSelectedCard: true,
      showModalOpen: false,
      modalCardIds: const {},
    );
    _scheduleBotIfNeeded();
    notifyListeners();
    _endingHumanTurn = false;
  }

  String? submitInitialShow(List<MarriageCombination> combinations) {
    // print(
    //   'HUMAN HAND COUNT: ${_cardZoneManager.getPlayerHand(humanPlayerId).length}',
    // );
    // print(
    //   'HAS SEEN MAAL: ${_coordinator.gameState.playersWhoHaveSeenMaal.contains(humanPlayerId)}',
    // );
    final result = _coordinator.showInitialSets(
      playerId: humanPlayerId,
      combinations: combinations,
      firstRevealedMaal: _coordinator.gameState.maal == null ? _dealMaal : null,
    );
    if (!result.isSuccessful) {
      return result.validationResult.reason ?? 'Invalid combinations for Show.';
    }
    _uiState = _uiState.copyWith(
      showModalOpen: false,
      modalCardIds: const {},
      clearSelectedCard: true,
    );
    showBanner('Show submitted successfully! Discard one card to reveal Maal.',);
    notifyListeners();
    return null;
  }

  String? submitRoundTwoCompletion(
    List<MarriageCombination> additionalCombinations,
  ) {
    final result = _coordinator.completeRoundTwo(
      playerId: humanPlayerId,
      additionalCombinations: additionalCombinations,
    );
    if (!result.isSuccessful) {
      return result.validationResult.reason ??
          'Invalid combinations for Round 2 completion.';
    }
    _uiState = _uiState.copyWith(
      showModalOpen: false,
      modalCardIds: const {},
      clearSelectedCard: true,
    );
    _finalizeDealIfFinished();
    notifyListeners();
    return null;
  }

  void resignHumanPlayer() {
    if (isDealFinished) return;
    _botTimer?.cancel();
    _coordinator.resignPlayer(playerId: humanPlayerId);
    _syncHandOrder();
    _finalizeDealIfFinished();
    if (!isDealFinished) {
      _scheduleBotIfNeeded();
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // UI-ONLY HAND INTERACTIONS
  // ---------------------------------------------------------------------------

  void selectCard(String cardId) {
    final next = _uiState.selectedCardId == cardId ? null : cardId;
    _uiState = _uiState.copyWith(
      selectedCardId: next,
      clearSelectedCard: next == null,
    );
    notifyListeners();
  }

  void reorderHand(String movedId, String targetId) {
    if (movedId == targetId) return;
    final order = List<String>.from(humanHandOrdered.map((c) => c.id));
    final oldIdx = order.indexOf(movedId);
    final newIdx = order.indexOf(targetId);
    if (oldIdx == -1 || newIdx == -1) return;
    final item = order.removeAt(oldIdx);
    order.insert(newIdx, item);
    _uiState = _uiState.copyWith(handOrderIds: order);
    notifyListeners();
  }

  void arrangeHand() {
    final sorted = MarriageCardDisplayHelper.sortForDisplay(humanHandOrdered);
    _uiState = _uiState.copyWith(
      handOrderIds: sorted.map((c) => c.id).toList(),
    );
    notifyListeners();
  }

  void openShowModal({bool dubleeMode = false}) {
    _uiState = _uiState.copyWith(
      showModalOpen: true,
      showDubleeMode: dubleeMode,
    );
    notifyListeners();
  }

  void closeShowModal() {
    _uiState = _uiState.copyWith(showModalOpen: false, modalCardIds: const {});
    notifyListeners();
  }

  void showBanner(String message) {
    _bannerTimer?.cancel();
    _uiState = _uiState.copyWith(bannerMessage: message);
    notifyListeners();
    _bannerTimer = Timer(const Duration(milliseconds: 2400), () {
      if (_disposed) return;
      _uiState = _uiState.copyWith(clearBanner: true);
      notifyListeners();
    });
  }

  void _syncHandOrder({String? insertedCardId, int? insertIndex}) {
    final lockedIds = humanLockedCardIds;
    final currentIds = _cardZoneManager
        .getPlayerHand(humanPlayerId)
        .where((card) => !lockedIds.contains(card.id))
        .map((c) => c.id)
        .toSet();
    final kept = _uiState.handOrderIds.where(currentIds.contains).toList();
    if (insertedCardId != null &&
        insertIndex != null &&
        currentIds.contains(insertedCardId)) {
      kept.remove(insertedCardId);
      final clampedIndex = insertIndex.clamp(0, kept.length);
      kept.insert(clampedIndex, insertedCardId);
    }
    for (final id in currentIds) {
      if (!kept.contains(id)) kept.add(id);
    }
    _uiState = _uiState.copyWith(handOrderIds: kept);
  }

  // ---------------------------------------------------------------------------
  // BOT TURN ORCHESTRATION
  // ---------------------------------------------------------------------------

  void _scheduleBotIfNeeded() {
    _botTimer?.cancel();
    if (_disposed || isDealFinished) return;

    final currentId = currentTurnPlayerId;
    if (currentId == null || currentId == humanPlayerId) {
      _uiState = _uiState.copyWith(clearThinkingBot: true);
      return;
    }

    _uiState = _uiState.copyWith(thinkingBotId: currentId);
    notifyListeners();

    _botTimer = Timer(const Duration(milliseconds: 950), () {
      if (_disposed || isDealFinished) return;
      _botManager.performDraw(
        coordinator: _coordinator,
        botId: currentId,
        combinationHelper: _combinationHelper,
      );
      notifyListeners();

      _botTimer = Timer(const Duration(milliseconds: 950), () {
        if (_disposed || isDealFinished) return;
        _botManager.performActionAndEndTurn(
          coordinator: _coordinator,
          botId: currentId,
          dealMaal: _dealMaal,
          combinationHelper: _combinationHelper,
        );
        _uiState = _uiState.copyWith(clearThinkingBot: true);
        _finalizeDealIfFinished();
        if (!isDealFinished) {
          _scheduleBotIfNeeded();
        }
        notifyListeners();
      });
    });
  }

  void _finalizeDealIfFinished() {
    if (!isDealFinished || _dealResult != null) return;
    _botTimer?.cancel();
    _dealResult = _coordinator.createDealResult();
  }

  @override
  void dispose() {
    _disposed = true;
    _botTimer?.cancel();
    _bannerTimer?.cancel();
    super.dispose();
  }
}
