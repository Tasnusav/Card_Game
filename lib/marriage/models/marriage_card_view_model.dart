import 'package:material_ui/material_ui.dart';

import '../../core/cards/models/cards.dart' as core;

/// Badge overlay shown on a card (for example, Tiplu, Poplu, Jhiplu, Alter, Joker).
class CardBadge {
  final String text;
  final Color color;

  const CardBadge({required this.text, required this.color});
}

/// Presentation view model for a playing card.
///
/// Built from a core [core.Card] via [MarriageCardDisplayHelper],
/// keeping rendering widgets decoupled from raw engine internals.
class MarriageCardViewModel {
  final String id;
  final String rank;
  final String suit;
  final bool isRed;
  final bool isJoker;
  final bool isSuperman;
  final bool isManCard;
  final core.Card? sourceCard;

  const MarriageCardViewModel({
    required this.id,
    required this.rank,
    required this.suit,
    required this.isRed,
    this.isJoker = false,
    this.isSuperman = false,
    this.isManCard = false,
    this.sourceCard,
  });

  factory MarriageCardViewModel.back() => const MarriageCardViewModel(
    id: '__back__',
    rank: '',
    suit: '',
    isRed: false,
  );
}

/// Source pile for a drag-to-hand operation.
enum CardDragSource { stock, discard }

/// Typed drag payload for pile-to-hand drags so they never collide with
/// hand-card `String` drags.
class CardDragPayload {
  final CardDragSource source;
  final int dragToken;
  final String? expectedCardId;

  const CardDragPayload({
    required this.source,
    required this.dragToken,
    this.expectedCardId,
  });
}
