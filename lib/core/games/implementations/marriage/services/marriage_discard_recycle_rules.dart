import '../../../../cards/models/discarded_card.dart';

class MarriageDiscardRecycleRules {
  const MarriageDiscardRecycleRules();

  /// Determines whether a discarded card can be recycled.
  ///
  /// Protected cards from resigned players can be recycled even when
  /// they are the current top discard.
  ///
  /// Ordinary top discards remain on the pile.
  // bool canRecycleDiscard({
  //   required DiscardedCard discard,
  //   required DiscardedCard topCard,
  // }) {
  //   return discard.isProtected || !identical(discard, topCard);
  // }
  bool canRecycleDiscard(DiscardedCard discard, DiscardedCard topCard) {
    return discard.isProtected || !identical(discard, topCard);
  }
}
