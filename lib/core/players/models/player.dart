import '../../game_engine/enums/player_type.dart';

class Player {
  final String id;
  final String name;
  final PlayerType type;

  // Position around the playing table
  final int seatIndex;

  const Player({
    required this.id,
    required this.name,
    required this.type,
    required this.seatIndex,
  });

  bool get isBot => type == PlayerType.bot;

  bool get isHuman => type != PlayerType.bot;

  bool get isOnline => type == PlayerType.onlineHuman;
}
