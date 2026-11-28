import 'cards.dart';

class DiscardedCard {
  final Card card;
  final String discardedByPlayerId;
  final DateTime discardedAt;

  /// Protected cards cannot be picked up by players.
  /// They become eligible for recycling when the draw pile is empty.
  final bool isProtected;

  const DiscardedCard({
    required this.card,
    required this.discardedByPlayerId,
    required this.discardedAt,
    this.isProtected = false,
  });
}
