import 'package:material_ui/material_ui.dart';

import '../../theme/marriage_colors.dart';
// import '../../theme/marriage_text_styles.dart';
import '../cards/playing_card.dart';

/// Interactive draw/stock pile with pulse highlight, tap-to-draw,
/// and drag-to-hand support.
class DrawPileWidget extends StatefulWidget {
  final int count;
  final bool highlight;
  final bool canDrag;
  final double cardWidth;
  final VoidCallback? onTap;

  const DrawPileWidget({
    super.key,
    required this.count,
    this.highlight = false,
    this.canDrag = false,
    this.cardWidth = 48,
    this.onTap,
  });

  @override
  State<DrawPileWidget> createState() => _DrawPileWidgetState();
}

class _DrawPileWidgetState extends State<DrawPileWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.highlight) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant DrawPileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlight && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.highlight && _pulse.isAnimating) {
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
      return AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) {
          final glowAlpha = widget.highlight ? (0.5 + 0.5 * _pulse.value) : 0.0;
          return Container(
            width: w + 6,
            height: h + 6,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(w * 0.14),
              boxShadow: widget.highlight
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
        child: widget.count == 0
            ? Container(
                width: w,
                height: h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(w * 0.12),
                  border: Border.all(
                    color: MarriageColors.metallicGold.withAlpha(110),
                  ),
                  color: Colors.black.withAlpha(70),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'RESHUFFLE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: MarriageColors.champagneGold,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  if (widget.count > 2)
                    Positioned(
                      left: -3,
                      top: 3,
                      child: PlayingCardWidget(card: null, width: w),
                    ),
                  if (widget.count > 1)
                    Positioned(
                      left: -1.5,
                      top: 1.5,
                      child: PlayingCardWidget(card: null, width: w),
                    ),
                  PlayingCardWidget(
                    card: null,
                    width: w,
                    highlighted: widget.highlight,
                  ),
                ],
              ),
      );
    }

    Widget pile = buildBody(false);

    if (widget.canDrag && widget.count > 0) {
      pile = Draggable<Object>(
        data: 'stock',
        feedback: Material(
          color: Colors.transparent,
          child: Transform.scale(
            scale: 1.08,
            child: PlayingCardWidget(card: null, width: w, highlighted: true),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.4, child: pile),
        child: pile,
      );
    }

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          pile,
          const SizedBox(height: 3),
          // Text('Stock (${widget.count})', style: MarriageTextStyles.pileLabel),
        ],
      ),
    );
  }
}
