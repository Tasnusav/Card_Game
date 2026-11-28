import 'package:material_ui/material_ui.dart';

import '../../models/marriage_card_view_model.dart';
import 'playing_card.dart';

/// Animated selection lift and drag feedback wrapper for a playing card.
class CardSelectionWidget extends StatelessWidget {
  final MarriageCardViewModel card;
  final double width;
  final bool selected;
  final bool highlighted;
  final bool dimmed;
  final bool disabled;
  final CardBadge? badge;
  final VoidCallback? onTap;

  const CardSelectionWidget({
    super.key,
    required this.card,
    required this.width,
    this.selected = false,
    this.highlighted = false,
    this.dimmed = false,
    this.disabled = false,
    this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, selected ? -12 : 0, 0),
      child: PlayingCardWidget(
        card: card,
        width: width,
        selected: selected,
        highlighted: highlighted,
        dimmed: dimmed,
        disabled: disabled,
        badge: badge,
        onTap: onTap,
      ),
    );
  }
}
