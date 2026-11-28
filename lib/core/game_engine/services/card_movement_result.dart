import '../../cards/models/cards.dart';

class CardMovementResult {
  final bool success;
  final String message;
  final List<Card> cards;

  const CardMovementResult({
    required this.success,
    required this.message,
    this.cards = const [],
  });

  factory CardMovementResult.success({
    required String message,
    List<Card> cards = const [],
  }) {
    return CardMovementResult(
      success: true,
      message: message,
      cards: List.unmodifiable(cards),
    );
  }

  factory CardMovementResult.failure(String message) {
    return CardMovementResult(success: false, message: message);
  }
}
