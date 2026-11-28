import '../../../../cards/models/cards.dart';

/// Identifies the Maal card for the current Marriage deal.
///
/// This stores the card identity (rank and suit), not a physical
/// card instance. Multiple decks can contain the same card.
class MarriageMaal {
  final CardRank tipluRank;
  final CardSuit tipluSuit;

  const MarriageMaal({required this.tipluRank, required this.tipluSuit});
}
