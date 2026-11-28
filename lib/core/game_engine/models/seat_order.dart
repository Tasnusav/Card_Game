import '../../players/models/player.dart';

// Single source of truth for how players are ordered around the table.
//
// Engine-wide convention:
//   * Increasing seatIndex = clockwise.
//   * Decreasing seatIndex = anticlockwise.
//   * Movement wraps around the table in both directions.
//
// Managers must use this class instead of doing their own seat arithmetic.
// It only knows about seating. It has no knowledge of turns, dealers or rules.
class SeatOrder {
  // Players sorted by seatIndex, lowest first.
  final List<Player> _players;

  SeatOrder(Iterable<Player> players)
    : _players = List.unmodifiable(
        players.toList()..sort((a, b) => a.seatIndex.compareTo(b.seatIndex)),
      ) {
    if (_players.isEmpty) {
      throw ArgumentError('At least one player is required.');
    }
  }

  // Players in ascending seatIndex order.
  List<Player> get players => _players;

  int get length => _players.length;

  // Position of a player in the seat order.
  int indexOf(String playerId) {
    final index = _players.indexWhere((player) => player.id == playerId);

    if (index == -1) {
      throw StateError('Player not found in seat order: $playerId');
    }

    return index;
  }

  // The player [steps] seats away from [fromPlayerId], wrapping around.
  Player next(String fromPlayerId, {required bool clockwise, int steps = 1}) {
    if (steps < 1) {
      throw ArgumentError.value(steps, 'steps', 'Must be at least 1.');
    }

    final offset = clockwise ? steps : -steps;

    // Dart's % never returns a negative result for a positive divisor,
    // so this wraps correctly in both directions.
    return _players[(indexOf(fromPlayerId) + offset) % _players.length];
  }

  // Every player except [playerId], in the order they are reached when
  // moving around the table from [playerId]. The nearest player is first.
  List<Player> playersAfter(String playerId, {required bool clockwise}) {
    final start = indexOf(playerId);
    final step = clockwise ? 1 : -1;

    return [
      for (var i = 1; i < _players.length; i++)
        _players[(start + step * i) % _players.length],
    ];
  }
}
