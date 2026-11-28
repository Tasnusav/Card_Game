import 'package:material_ui/material_ui.dart';

import '../../models/marriage_card_view_model.dart';
import '../../theme/marriage_colors.dart';
// import '../../theme/marriage_text_styles.dart';
import '../cards/playing_card.dart';

/// Interactive discard pile with drop-to-discard, tap-to-pickup,
/// and drag-to-hand support.
class DiscardPileWidget extends StatefulWidget {
  final MarriageCardViewModel? topCard;
  final int count;
  final bool highlightForPickup;
  final bool canAcceptDrop;
  final bool canDragPickup;
  final double cardWidth;
  final VoidCallback? onTap;
  final void Function(String cardId)? onCardDropped;

  const DiscardPileWidget({
    super.key,
    required this.topCard,
    required this.count,
    this.highlightForPickup = false,
    this.canAcceptDrop = false,
    this.canDragPickup = false,
    this.cardWidth = 48,
    this.onTap,
    this.onCardDropped,
  });

  @override
  State<DiscardPileWidget> createState() => _DiscardPileWidgetState();
}

class _DiscardPileWidgetState extends State<DiscardPileWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.highlightForPickup) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant DiscardPileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlightForPickup && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.highlightForPickup && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.cardWidth;
    final h = w * 1.42;

    Widget buildBody(bool hovering) {
      final isHighlighted = widget.highlightForPickup || hovering;
      return AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) {
          final glowAlpha = isHighlighted
              ? (hovering ? 1.0 : (0.5 + 0.5 * _pulse.value))
              : 0.0;
          return Container(
            width: w + 6,
            height: h + 6,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(w * 0.14),
              boxShadow: isHighlighted
                  ? [
                      BoxShadow(
                        color: MarriageColors.goldGlowBright.withAlpha(
                          (160 * glowAlpha).round(),
                        ),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: child,
          );
        },
        child: widget.topCard == null
            ? Container(
                width: w,
                height: h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(w * 0.12),
                  border: Border.all(
                    color: hovering
                        ? MarriageColors.brightGold
                        : MarriageColors.metallicGold.withAlpha(90),
                    width: hovering ? 2 : 1,
                  ),
                  color: hovering
                      ? MarriageColors.goldGlow.withAlpha(45)
                      : Colors.black.withAlpha(70),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'DROP',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : PlayingCardWidget(
                card: widget.topCard,
                width: w,
                highlighted: isHighlighted,
              ),
      );
    }

    Widget target = DragTarget<String>(
      onWillAcceptWithDetails: (_) => widget.canAcceptDrop,
      onAcceptWithDetails: (d) => widget.onCardDropped?.call(d.data),
      builder: (_, candidates, _) => buildBody(candidates.isNotEmpty),
    );

    if (widget.canDragPickup && widget.topCard != null) {
      target = Draggable<Object>(
        data: 'discard',
        feedback: Material(
          color: Colors.transparent,
          child: Transform.scale(
            scale: 1.08,
            child: PlayingCardWidget(
              card: widget.topCard,
              width: w,
              highlighted: true,
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.4, child: target),
        child: target,
      );
    }

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          target,
          const SizedBox(height: 3),
          // Text(
          //   'Discard (${widget.count})',
          //   style: MarriageTextStyles.pileLabel,
          // ),
        ],
      ),
    );
  }
}
