import '../../players/models/player.dart';
import '../enums/turn_direction.dart';
import '../models/seat_order.dart';

class TurnManager {
  final List<Player> _players = [];

  TurnDirection _direction;
  String? _currentPlayerId;
  String? _previousPlayerId;

  TurnManager({
    required List<Player> players,
    TurnDirection initialDirection = TurnDirection.clockwise,
  }) : _direction = initialDirection {
    _initializePlayers(players);
  }

  // --------------------------------------------------
  // INITIALIZATION
  // --------------------------------------------------

  void _initializePlayers(List<Player> players) {
    if (players.length < 2) {
      throw ArgumentError('At least two players are required.');
    }

    final playerIds = players.map((player) => player.id).toSet();
    final seatIndexes = players.map((player) => player.seatIndex).toSet();

    if (playerIds.length != players.length) {
      throw ArgumentError('Player IDs must be unique.');
    }

    if (seatIndexes.length != players.length) {
      throw ArgumentError('Player seat indexes must be unique.');
    }

    if (players.any((player) => player.id.trim().isEmpty)) {
      throw ArgumentError('Player IDs cannot be empty.');
    }

    _players.addAll(
      players.toList()..sort((a, b) => a.seatIndex.compareTo(b.seatIndex)),
    );
  }

  // --------------------------------------------------
  // GETTERS
  // --------------------------------------------------

  List<Player> get players => List.unmodifiable(_players);

  TurnDirection get direction => _direction;

  bool get hasStarted => _currentPlayerId != null;

  String? get previousPlayerId => _previousPlayerId;

  Player get currentPlayer {
    if (_currentPlayerId == null) {
      throw StateError('TurnManager has not started.');
    }

    return _players.firstWhere((player) => player.id == _currentPlayerId);
  }

  int get playerCount => _players.length;

  // --------------------------------------------------
  // START TURN
  // --------------------------------------------------

  Player startTurn({String? startingPlayerId}) {
    if (hasStarted) {
      throw StateError('TurnManager has already started.');
    }

    _previousPlayerId = null;

    if (startingPlayerId == null) {
      _currentPlayerId = _players.first.id;
    } else {
      final exists = _players.any((player) => player.id == startingPlayerId);

      if (!exists) {
        throw ArgumentError(
          'Starting player does not exist: $startingPlayerId',
        );
      }

      _currentPlayerId = startingPlayerId;
    }

    return currentPlayer;
  }

  // --------------------------------------------------
  // NEXT TURN
  // --------------------------------------------------

  Player nextTurn({int skipCount = 0}) {
    if (!hasStarted) {
      throw StateError('Start the turns before advancing.');
    }

    if (skipCount < 0) {
      throw ArgumentError('Skip count cannot be negative.');
    }

    // Remember the player who just completed their turn.
    _previousPlayerId = currentPlayer.id;

    // Move one position forward, plus any skipped players.
    _currentPlayerId = SeatOrder(_players)
        .next(
          currentPlayer.id,
          clockwise: _direction == TurnDirection.clockwise,
          steps: skipCount + 1,
        )
        .id;

    return currentPlayer;
  }

  // --------------------------------------------------
  // SKIP PLAYERS
  // --------------------------------------------------

  Player skipPlayers(int count) {
    if (count <= 0) {
      throw ArgumentError('Skip count must be greater than zero.');
    }

    return nextTurn(skipCount: count);
  }

  // --------------------------------------------------
  // CHANGE DIRECTION
  // --------------------------------------------------

  void reverseDirection() {
    _direction = _direction == TurnDirection.clockwise
        ? TurnDirection.counterClockwise
        : TurnDirection.clockwise;
  }

  void setDirection(TurnDirection direction) {
    _direction = direction;
  }

  // --------------------------------------------------
  // REMOVE PLAYER
  // --------------------------------------------------

  void removePlayer(String playerId) {
    if (_players.length <= 2) {
      throw StateError('At least two players must remain in the game.');
    }

    final removedIndex = _players.indexWhere((player) => player.id == playerId);

    if (removedIndex == -1) {
      throw ArgumentError('Player not found: $playerId');
    }

    final wasCurrentPlayer = _currentPlayerId == playerId;

    // Work out who plays next while the removed player is still seated.
    final nextPlayerId = wasCurrentPlayer
        ? SeatOrder(_players)
              .next(playerId, clockwise: _direction == TurnDirection.clockwise)
              .id
        : null;

    _players.removeAt(removedIndex);

    if (nextPlayerId != null) {
      _currentPlayerId = nextPlayerId;
    }

    if (_previousPlayerId == playerId) {
      _previousPlayerId = null;
    }
  }

  // --------------------------------------------------
  // RESET
  // --------------------------------------------------

  void resetTurns({String? startingPlayerId}) {
    _currentPlayerId = null;
    _previousPlayerId = null;

    startTurn(startingPlayerId: startingPlayerId);
  }

  // Clear the current player without starting a new turn.
  // After this, hasStarted is false and startTurn() can be called again.
  void clearTurns() {
    _previousPlayerId = null;
    _currentPlayerId = null;
  }
}
