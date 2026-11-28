import '../../cards/manager/card_zone_manager.dart';
import '../../cards/models/cards.dart';
import '../../players/models/player.dart';
import '../enums/dealing_direction.dart';
import '../enums/game_status.dart';
import '../enums/turn_direction.dart';
import '../models/game_rules.dart';
import '../models/game_state.dart';
import '../models/seat_order.dart';
import '../services/card_movement_service.dart';
import 'dealer_manager.dart';
import 'turn_manager.dart';
import '../enums/dealer_dealing_position.dart';
import 'round_manager.dart';

class GameManager {
  final String matchId;
  final GameRules rules;
  final List<Player> _players;
  final List<Card> _cards;

  final CardZoneManager cardZoneManager;
  final CardMovementService cardMovementService;

  late final TurnManager turnManager;
  late final DealerManager dealerManager;
  late final RoundManager roundManager;

  late GameState _gameState;

  bool _isInitialized = false;

  // Turn direction the match starts with. Kept so a failed start can restore it.
  late final TurnDirection _initialTurnDirection;

  GameManager({
    required this.matchId,
    required this.rules,
    required List<Player> players,
    required List<Card> cards,
    required this.cardZoneManager,
    required this.cardMovementService,
  }) : _players = List.unmodifiable(players),
       _cards = List.unmodifiable(cards) {
    _initialTurnDirection = rules.dealingDirection == DealingDirection.clockwise
        ? TurnDirection.clockwise
        : TurnDirection.counterClockwise;

    turnManager = TurnManager(
      players: _players,
      initialDirection: _initialTurnDirection,
    );

    dealerManager = DealerManager(
      players: _players,
      rotation: rules.dealerRotation,
    );

    roundManager = RoundManager(
      cardZoneManager: cardZoneManager,
      dealerManager: dealerManager,
      turnManager: turnManager,
    );

    _gameState = GameState(
      matchId: matchId,
      rules: rules,
      players: _players,
      turnDirection: _initialTurnDirection,
    );
  }

  // Current match state
  GameState get gameState => _gameState;

  List<Player> get players => _players;

  bool get isInitialized => _isInitialized;

  bool get isPlaying => _gameState.isPlaying;

  // --------------------------------------------------
  // INITIALIZE MATCH
  // --------------------------------------------------

  void initializeMatch() {
    if (_isInitialized) {
      throw StateError('Match has already been initialized.');
    }

    if (!rules.canDistributeTo(_players.length)) {
      throw StateError(
        'The player count or available cards are insufficient '
        'for this game configuration.',
      );
    }

    final expectedCards = rules.totalAvailableCards;

    if (_cards.length < expectedCards) {
      throw StateError(
        'Not enough cards were provided. '
        'Expected at least $expectedCards cards, '
        'but received ${_cards.length}.',
      );
    }

    cardZoneManager.initialize(
      cards: _cards,
      playerIds: _players.map((player) => player.id).toList(),
    );

    cardZoneManager.shuffleDrawPile();

    _isInitialized = true;
  }

  // --------------------------------------------------
  // START GAME
  // --------------------------------------------------

  void startGame({String? initialDealerId}) {
    _ensureInitialized();

    if (_gameState.status != GameStatus.waiting) {
      throw StateError('Game can only start from the waiting state.');
    }

    _gameState = _gameState.copyWith(status: GameStatus.preparing);

    try {
      dealerManager.setInitialDealer(playerId: initialDealerId);

      _gameState = _gameState.copyWith(
        status: GameStatus.dealing,
        dealerPlayerId: dealerManager.currentDealer.id,
      );

      _dealCards();

      final firstPlayerId = _getFirstPlayerAfterDealer();

      turnManager.startTurn(startingPlayerId: firstPlayerId);

      _gameState = _gameState.copyWith(
        status: GameStatus.playing,
        currentPlayerId: turnManager.currentPlayer.id,
        startedAt: DateTime.now(),
      );
    } catch (_) {
      // Roll everything back so startGame() can be called again.
      // 1. Return every card to the draw pile (players stay registered).
      cardZoneManager.resetForNewRound(shuffle: true);

      // 2-4. Clear the dealer and the current turn, and restore the
      // starting direction, without selecting anyone again.
      dealerManager.clearDealer();
      turnManager.clearTurns();
      turnManager.setDirection(_initialTurnDirection);

      // 5. Put the match state back to waiting.
      _gameState = _gameState.copyWith(
        status: GameStatus.waiting,
        clearCurrentPlayerId: true,
        clearDealerPlayerId: true,
        clearStartedAt: true,
        clearFinishedAt: true,
      );

      rethrow;
    }
  }

  // --------------------------------------------------
  // DEAL CARDS
  // --------------------------------------------------

  /// Prepares and starts the next round.
  ///
  /// If dealing fails, the match remains in the dealing state.
  /// Call dealCurrentRound() to retry without rotating the dealer again.
  void startNextRound() {
    _ensureInitialized();
    _ensurePlaying();

    _gameState = roundManager.prepareNextRound(
      currentState: _gameState,
      initialTurnDirection: _initialTurnDirection,
    );

    dealCurrentRound();
  }

  /// Deals cards for a prepared round and starts its first turn.
  ///
  /// This can also be called again if a previous dealing attempt failed.
  void dealCurrentRound() {
    _ensureInitialized();

    if (_gameState.status != GameStatus.dealing) {
      throw StateError(
        'Cards can only be dealt when the game is in the dealing state.',
      );
    }

    if (!_dealerManagerHasExpectedDealer()) {
      throw StateError(
        'The current dealer does not match the prepared round state.',
      );
    }

    if (turnManager.hasStarted) {
      throw StateError(
        'TurnManager must not already be started before dealing.',
      );
    }

    try {
      // Deal cards using the existing configurable dealing order.
      _dealCards();

      // Start the first turn only after all cards are dealt.
      final firstPlayerId = _getFirstPlayerAfterDealer();

      turnManager.startTurn(startingPlayerId: firstPlayerId);

      _gameState = _gameState.copyWith(
        status: GameStatus.playing,
        currentPlayerId: turnManager.currentPlayer.id,
        turnDirection: turnManager.direction,
      );
    } catch (_) {
      // Remove any partially dealt cards so this round can be retried.
      cardZoneManager.resetForNewRound(shuffle: true);

      turnManager.clearTurns();
      turnManager.setDirection(_initialTurnDirection);

      _gameState = _gameState.copyWith(
        clearCurrentPlayerId: true,
        turnDirection: _initialTurnDirection,
      );

      rethrow;
    }
  }

  bool _dealerManagerHasExpectedDealer() {
    return dealerManager.hasDealer &&
        _gameState.dealerPlayerId == dealerManager.currentDealer.id;
  }

  void _dealCards() {
    final dealingOrder = _getDealingOrder();

    // Deal one card to each player per round.
    for (var round = 0; round < rules.cardsPerPlayer; round++) {
      for (final player in dealingOrder) {
        final result = cardMovementService.drawCards(
          playerId: player.id,
          count: 1,
        );

        if (!result.success) {
          throw StateError(
            'Failed to deal a card to ${player.name}: ${result.message}',
          );
        }
      }
    }

    // Preserve the initial hand composition for game-specific bonuses.
    cardZoneManager.recordInitialDeal();
  }

  // Players in the order they are dealt to, starting after the dealer.
  // Known issue: the dealer is not part of this list yet, so the dealer
  // currently receives no cards. This is fixed in the next step.

  List<Player> _getDealingOrder() {
    final dealer = dealerManager.currentDealer;

    final others = SeatOrder(_players).playersAfter(
      dealer.id,
      clockwise: rules.dealingDirection == DealingDirection.clockwise,
    );

    switch (rules.dealerDealingPosition) {
      case DealerDealingPosition.first:
        return [dealer, ...others];

      case DealerDealingPosition.last:
        return [...others, dealer];
    }
  }

  // The player immediately after the dealer in the dealing direction.
  String _getFirstPlayerAfterDealer() {
    return SeatOrder(_players)
        .next(
          dealerManager.currentDealer.id,
          clockwise: rules.dealingDirection == DealingDirection.clockwise,
        )
        .id;
  }

  // --------------------------------------------------
  // TURN MANAGEMENT
  // --------------------------------------------------

  void nextTurn({int skipCount = 0}) {
    _ensurePlaying();

    turnManager.nextTurn(skipCount: skipCount);

    _gameState = _gameState.copyWith(
      currentPlayerId: turnManager.currentPlayer.id,
    );
  }

  void reverseTurnDirection() {
    _ensurePlaying();

    turnManager.reverseDirection();

    _gameState = _gameState.copyWith(turnDirection: turnManager.direction);
  }

  // --------------------------------------------------
  // PAUSE AND RESUME
  // --------------------------------------------------

  void pauseGame() {
    _ensurePlaying();

    _gameState = _gameState.copyWith(status: GameStatus.paused);
  }

  void resumeGame() {
    if (_gameState.status != GameStatus.paused) {
      throw StateError('Only a paused game can be resumed.');
    }

    _gameState = _gameState.copyWith(status: GameStatus.playing);
  }

  // --------------------------------------------------
  // FINISH AND CANCEL
  // --------------------------------------------------

  void finishGame() {
    _ensurePlaying();

    _gameState = _gameState.copyWith(
      status: GameStatus.finished,
      finishedAt: DateTime.now(),
    );
  }

  void cancelGame() {
    if (_gameState.status == GameStatus.finished ||
        _gameState.status == GameStatus.cancelled) {
      throw StateError('This game has already ended.');
    }

    _gameState = _gameState.copyWith(
      status: GameStatus.cancelled,
      finishedAt: DateTime.now(),
    );
  }

  // --------------------------------------------------
  // INTERNAL VALIDATION
  // --------------------------------------------------

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError('Initialize the match before starting the game.');
    }
  }

  void _ensurePlaying() {
    if (_gameState.status != GameStatus.playing) {
      throw StateError(
        'This action is only allowed while the game is playing.',
      );
    }
  }
}
