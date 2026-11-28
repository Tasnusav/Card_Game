import '../../players/models/player.dart';
import '../enums/dealer_rotation.dart';
import '../models/seat_order.dart';

class DealerManager {
  final List<Player> _players;

  final DealerRotation _rotation;

  String? _currentDealerId;

  DealerManager({required List<Player> players, required this._rotation})
    : _players = _sortAndValidatePlayers(players);

  // --------------------------------------------------
  // INITIALIZATION
  // --------------------------------------------------

  static List<Player> _sortAndValidatePlayers(List<Player> players) {
    if (players.length < 2) {
      throw ArgumentError('At least two players are required.');
    }

    final ids = players.map((player) => player.id).toSet();
    final seats = players.map((player) => player.seatIndex).toSet();

    if (ids.length != players.length) {
      throw ArgumentError('Player IDs must be unique.');
    }

    if (seats.length != players.length) {
      throw ArgumentError('Player seat indexes must be unique.');
    }

    if (players.any((player) => player.id.trim().isEmpty)) {
      throw ArgumentError('Player IDs cannot be empty.');
    }

    return players.toList()..sort((a, b) => a.seatIndex.compareTo(b.seatIndex));
  }

  // --------------------------------------------------
  // GETTERS
  // --------------------------------------------------

  List<Player> get players => List.unmodifiable(_players);

  DealerRotation get rotation => _rotation;

  bool get hasDealer => _currentDealerId != null;

  Player get currentDealer {
    if (_currentDealerId == null) {
      throw StateError('Dealer has not been selected.');
    }

    return _players.firstWhere((player) => player.id == _currentDealerId);
  }

  // --------------------------------------------------
  // SET INITIAL DEALER
  // --------------------------------------------------

  Player setInitialDealer({String? playerId}) {
    if (hasDealer) {
      throw StateError('Initial dealer has already been selected.');
    }

    if (playerId == null) {
      _currentDealerId = _players.first.id;
    } else {
      final exists = _players.any((player) => player.id == playerId);

      if (!exists) {
        throw ArgumentError('Player not found: $playerId');
      }

      _currentDealerId = playerId;
    }

    return currentDealer;
  }

  // --------------------------------------------------
  // ROTATE DEALER
  // --------------------------------------------------

  Player rotateDealer() {
    if (!hasDealer) {
      throw StateError('Select an initial dealer first.');
    }

    if (_rotation == DealerRotation.fixed) {
      return currentDealer;
    }

    _currentDealerId = SeatOrder(_players)
        .next(
          currentDealer.id,
          clockwise: _rotation == DealerRotation.clockwise,
        )
        .id;

    return currentDealer;
  }

  // --------------------------------------------------
  // MANUAL DEALER SELECTION
  // --------------------------------------------------

  Player selectDealer(String playerId) {
    final exists = _players.any((player) => player.id == playerId);

    if (!exists) {
      throw ArgumentError('Player not found: $playerId');
    }

    _currentDealerId = playerId;

    return currentDealer;
  }

  // --------------------------------------------------
  // RESET
  // --------------------------------------------------

  Player resetDealer({String? playerId}) {
    _currentDealerId = null;

    return setInitialDealer(playerId: playerId);
  }

  // Remove the current dealer without selecting a new one.
  // After this, hasDealer is false and setInitialDealer() can be called again.
  void clearDealer() {
    _currentDealerId = null;
  }
}
