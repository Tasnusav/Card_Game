import '../../players/models/player.dart';
import '../enums/game_status.dart';
import '../enums/turn_direction.dart';
import 'game_rules.dart';

class GameState {
  // Match identification
  final String matchId;
  final GameRules rules;

  // Players participating in this match
  final List<Player> players;

  // Match progress
  final GameStatus status;
  final int roundNumber;

  // Current match positions
  final String? currentPlayerId;
  final String? dealerPlayerId;

  // Current turn direction
  final TurnDirection turnDirection;

  // Timestamps
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  GameState({
    required this.matchId,
    required this.rules,
    required List<Player> players,
    this.status = GameStatus.waiting,
    this.roundNumber = 1,
    this.currentPlayerId,
    this.dealerPlayerId,
    this.turnDirection = TurnDirection.clockwise,
    DateTime? createdAt,
    this.startedAt,
    this.finishedAt,
  }) : players = List.unmodifiable(players),
       createdAt = createdAt ?? DateTime.now() {
    _validate();
  }

  // --------------------------------------------------
  // VALIDATION
  // --------------------------------------------------

  void _validate() {
    if (matchId.trim().isEmpty) {
      throw ArgumentError('Match ID cannot be empty.');
    }

    if (roundNumber < 1) {
      throw ArgumentError('Round number must be at least 1.');
    }

    if (players.length < 2) {
      throw ArgumentError('At least two players are required.');
    }

    if (!rules.isValidPlayerCount(players.length)) {
      throw ArgumentError('Player count does not match game rules.');
    }

    final playerIds = players.map((player) => player.id).toSet();

    if (playerIds.length != players.length) {
      throw ArgumentError('Player IDs must be unique.');
    }

    if (currentPlayerId != null && !playerIds.contains(currentPlayerId)) {
      throw ArgumentError('Current player does not exist.');
    }

    if (dealerPlayerId != null && !playerIds.contains(dealerPlayerId)) {
      throw ArgumentError('Dealer does not exist.');
    }

    if (startedAt != null && startedAt!.isBefore(createdAt)) {
      throw ArgumentError('Start time cannot be before creation time.');
    }

    if (finishedAt != null &&
        startedAt != null &&
        finishedAt!.isBefore(startedAt!)) {
      throw ArgumentError('Finish time cannot be before start time.');
    }
  }

  // --------------------------------------------------
  // GETTERS
  // --------------------------------------------------

  bool get isWaiting => status == GameStatus.waiting;

  bool get isPlaying => status == GameStatus.playing;

  bool get isPaused => status == GameStatus.paused;

  bool get isFinished => status == GameStatus.finished;

  bool get isCancelled => status == GameStatus.cancelled;

  int get playerCount => players.length;

  Player? get currentPlayer {
    if (currentPlayerId == null) return null;

    for (final player in players) {
      if (player.id == currentPlayerId) {
        return player;
      }
    }

    return null;
  }

  Player? get dealer {
    if (dealerPlayerId == null) return null;

    for (final player in players) {
      if (player.id == dealerPlayerId) {
        return player;
      }
    }

    return null;
  }

  // --------------------------------------------------
  // COPY WITH
  // --------------------------------------------------

  GameState copyWith({
    String? matchId,
    GameRules? rules,
    List<Player>? players,
    GameStatus? status,
    int? roundNumber,
    String? currentPlayerId,
    bool clearCurrentPlayerId = false,
    String? dealerPlayerId,
    bool clearDealerPlayerId = false,
    TurnDirection? turnDirection,
    DateTime? createdAt,
    DateTime? startedAt,
    bool clearStartedAt = false,
    DateTime? finishedAt,
    bool clearFinishedAt = false,
  }) {
    return GameState(
      matchId: matchId ?? this.matchId,
      rules: rules ?? this.rules,
      players: players ?? this.players,
      status: status ?? this.status,
      roundNumber: roundNumber ?? this.roundNumber,
      currentPlayerId: clearCurrentPlayerId
          ? null
          : currentPlayerId ?? this.currentPlayerId,
      dealerPlayerId: clearDealerPlayerId
          ? null
          : dealerPlayerId ?? this.dealerPlayerId,
      turnDirection: turnDirection ?? this.turnDirection,
      createdAt: createdAt ?? this.createdAt,
      startedAt: clearStartedAt ? null : startedAt ?? this.startedAt,
      finishedAt: clearFinishedAt ? null : finishedAt ?? this.finishedAt,
    );
  }
}
