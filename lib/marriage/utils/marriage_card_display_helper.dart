import '../../core/cards/models/cards.dart' as core;
import '../../core/games/implementations/marriage/enums/marriage_combination_type.dart';
import '../../core/games/implementations/marriage/managers/marriage_maal_manager.dart';
import '../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../models/marriage_card_view_model.dart';
import '../theme/marriage_colors.dart';

/// Pure presentation helpers for converting core cards and Maal types
/// into display labels, symbols, sort orders, and UI badges.
abstract final class MarriageCardDisplayHelper {
  static String rankLabel(core.CardRank rank) {
    switch (rank) {
      case core.CardRank.ace:
        return 'A';
      case core.CardRank.two:
        return '2';
      case core.CardRank.three:
        return '3';
      case core.CardRank.four:
        return '4';
      case core.CardRank.five:
        return '5';
      case core.CardRank.six:
        return '6';
      case core.CardRank.seven:
        return '7';
      case core.CardRank.eight:
        return '8';
      case core.CardRank.nine:
        return '9';
      case core.CardRank.ten:
        return '10';
      case core.CardRank.jack:
        return 'J';
      case core.CardRank.queen:
        return 'Q';
      case core.CardRank.king:
        return 'K';
      case core.CardRank.joker:
        return 'JK';
      case core.CardRank.superman:
        return 'SM';
    }
  }

  static String suitSymbol(core.CardSuit suit) {
    switch (suit) {
      case core.CardSuit.hearts:
        return '♥';
      case core.CardSuit.diamonds:
        return '♦';
      case core.CardSuit.clubs:
        return '♣';
      case core.CardSuit.spades:
        return '♠';
      case core.CardSuit.special:
        return '★';
    }
  }

  static bool isRedSuit(core.CardSuit suit) {
    return suit == core.CardSuit.hearts || suit == core.CardSuit.diamonds;
  }

  static MarriageCardViewModel toViewModel(
    core.Card card, {
    MarriageMaal? visibleMaal,
  }) {
    final isJoker = card.rank == core.CardRank.joker;
    final isSuperman = card.rank == core.CardRank.superman;
    var isManCard = false;
    if (visibleMaal != null && card.isNormal) {
      final maalType = MarriageMaalManager(maal: visibleMaal).getMaalType(card);
      isManCard = maalType == MarriageMaalType.alter;
    }

    return MarriageCardViewModel(
      id: card.id,
      rank: rankLabel(card.rank),
      suit: suitSymbol(card.suit),
      isRed: isRedSuit(card.suit),
      isJoker: isJoker,
      isSuperman: isSuperman,
      isManCard: isManCard,
      sourceCard: card,
    );
  }

  /// Creates a synthetic [MarriageCardViewModel] for displaying the revealed Tiplu.
  static MarriageCardViewModel tipluToViewModel(MarriageMaal maal) {
    return MarriageCardViewModel(
      id: 'tiplu_${maal.tipluSuit.name}_${maal.tipluRank.name}',
      rank: rankLabel(maal.tipluRank),
      suit: suitSymbol(maal.tipluSuit),
      isRed: isRedSuit(maal.tipluSuit),
    );
  }

  /// Returns a [CardBadge] for a card if Maal is visible to the viewer.
  static CardBadge? badgeForCard(core.Card card, {MarriageMaal? visibleMaal}) {
    if (visibleMaal == null) return null;

    if (card.rank == core.CardRank.joker) {
      return const CardBadge(text: 'JOK', color: MarriageColors.jokerInk);
    }
    if (card.rank == core.CardRank.superman) {
      return const CardBadge(text: 'SUP', color: MarriageColors.supermanBlue);
    }

    final maalType = MarriageMaalManager(maal: visibleMaal).getMaalType(card);
    if (maalType == null) return null;

    switch (maalType) {
      case MarriageMaalType.tiplu:
        return const CardBadge(text: 'TIP', color: MarriageColors.brightGold);
      case MarriageMaalType.poplu:
        return const CardBadge(text: 'POP', color: MarriageColors.diamondBlue);
      case MarriageMaalType.jhiplu:
        return const CardBadge(
          text: 'JHI',
          color: MarriageColors.champagneGold,
        );
      case MarriageMaalType.alter:
        return const CardBadge(text: 'ALT', color: MarriageColors.manCardGreen);
    }
  }

  /// Display label for a combination type.
  static String combinationTypeLabel(MarriageCombinationType type) {
    switch (type) {
      case MarriageCombinationType.pureSequence:
        return 'Pure Seq';
      case MarriageCombinationType.dirtySequence:
        return 'Dirty Seq';
      case MarriageCombinationType.trail:
        return 'Trail';
      case MarriageCombinationType.tunnela:
        return 'Tunnela';
      case MarriageCombinationType.dublee:
        return 'Dublee';
      case MarriageCombinationType.jokerSet:
        return 'Joker Set';
      case MarriageCombinationType.jokerTunnela:
        return 'Joker Tunnela';
    }
  }

  /// Sorts cards cleanly for UI hand display (suit then rank, wildcards at end).
  static List<core.Card> sortForDisplay(List<core.Card> cards) {
    final sorted = List<core.Card>.from(cards);
    sorted.sort((a, b) {
      final suitCmp = a.suit.index.compareTo(b.suit.index);
      if (suitCmp != 0) return suitCmp;
      final rankCmp = a.rank.index.compareTo(b.rank.index);
      if (rankCmp != 0) return rankCmp;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }
}
