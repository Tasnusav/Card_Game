import 'package:material_ui/material_ui.dart';

import '../../models/marriage_card_view_model.dart';
import '../../theme/marriage_colors.dart';
import '../cards/playing_card.dart';

/// Interactive discard pile with adaptive drop-to-discard, tap-to-pickup,
/// and drag-to-hand support.
class DiscardPileWidget extends StatefulWidget {
  final MarriageCardViewModel? topCard;
  final int count;
  final bool highlightForPickup;
  final bool canAcceptDrop;
  final bool canDragPickup;
  final double cardWidth;
  final VoidCallback? onTap;
  final bool Function(String cardId)? canAcceptCard;
  final bool Function(String cardId)? onCardDropped;
  final int? Function()? onTryBeginInteraction;
  final void Function(int? token)? onEndInteraction;
  final void Function(Offset globalPosition)? onDragPointerMove;
  final void Function(CardDragPayload payload, Offset releaseTopLeft)?
  onPickupDragCanceled;

  const DiscardPileWidget({
    super.key,
    required this.topCard,
    required this.count,
    this.highlightForPickup = false,
    this.canAcceptDrop = false,
    this.canDragPickup = false,
    this.cardWidth = 48,
    this.onTap,
    this.canAcceptCard,
    this.onCardDropped,
    this.onTryBeginInteraction,
    this.onEndInteraction,
    this.onDragPointerMove,
    this.onPickupDragCanceled,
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

  int? _activeToken;
  CardDragPayload? _activePayload;
  bool _dragHandled = false;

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
    if (_activeToken != null) {
      widget.onEndInteraction?.call(_activeToken);
      _activeToken = null;
    }
    _pulse.dispose();
    super.dispose();
  }

  void _handleDragEnd({
    required bool wasAccepted,
    required Offset releaseTopLeft,
  }) {
    if (_dragHandled) return;
    _dragHandled = true;

    final payload = _activePayload;
    final token = _activeToken;
    _activePayload = null;
    _activeToken = null;

    if (payload == null) {
      widget.onEndInteraction?.call(token);
      return;
    }

    if (!wasAccepted) {
      widget.onPickupDragCanceled?.call(payload, releaseTopLeft);
    } else {
      widget.onEndInteraction?.call(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.cardWidth;
    final h = w * 1.42;

    Widget buildBody({required bool hoveringValid, required bool hoveringInvalid}) {
      final isHighlighted = widget.highlightForPickup || hoveringValid;
      return AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) {
          final glowAlpha = isHighlighted
              ? (hoveringValid ? 1.0 : (0.5 + 0.5 * _pulse.value))
              : 0.0;
          return Container(
            width: w + 6,
            height: h + 6,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(w * 0.14),
              border: hoveringInvalid
                  ? Border.all(color: MarriageColors.murderedRed, width: 2)
                  : null,
              color: hoveringInvalid
                  ? MarriageColors.murderedRed.withAlpha(42)
                  : null,
              boxShadow: hoveringInvalid
                  ? [
                      BoxShadow(
                        color: MarriageColors.murderedRed.withAlpha(150),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : (isHighlighted
                        ? [
                            BoxShadow(
                              color: MarriageColors.goldGlowBright.withAlpha(
                                (160 * glowAlpha).round(),
                              ),
                              blurRadius: 14,
                              spreadRadius: 1,
                            ),
                          ]
                        : null),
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
                    color: hoveringInvalid
                        ? MarriageColors.murderedRed
                        : (hoveringValid
                              ? MarriageColors.brightGold
                              : MarriageColors.metallicGold.withAlpha(90)),
                    width: (hoveringValid || hoveringInvalid) ? 2 : 1,
                  ),
                  color: hoveringInvalid
                      ? MarriageColors.murderedRed.withAlpha(40)
                      : (hoveringValid
                            ? MarriageColors.goldGlow.withAlpha(45)
                            : Colors.black.withAlpha(70)),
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
      onWillAcceptWithDetails: (d) {
        if (!widget.canAcceptDrop) return false;
        return widget.canAcceptCard?.call(d.data) ?? true;
      },
      onAcceptWithDetails: (d) => widget.onCardDropped?.call(d.data),
      builder: (_, candidates, rejected) => Padding(
        padding: const EdgeInsets.all(4),
        child: buildBody(
          hoveringValid: candidates.isNotEmpty,
          hoveringInvalid: rejected.isNotEmpty,
        ),
      ),
    );

    if (widget.canDragPickup && widget.topCard != null) {
      final token = _activeToken ?? -1;
      target = Draggable<CardDragPayload>(
        data:
            _activePayload ??
            CardDragPayload(
              source: CardDragSource.discard,
              dragToken: token,
              expectedCardId: widget.topCard!.id,
            ),
        maxSimultaneousDrags: 1,
        onDragStarted: () {
          final acquired = widget.onTryBeginInteraction?.call();
          if (acquired == null) {
            _activeToken = null;
            _activePayload = null;
            _dragHandled = true;
            return;
          }
          _dragHandled = false;
          _activeToken = acquired;
          _activePayload = CardDragPayload(
            source: CardDragSource.discard,
            dragToken: acquired,
            expectedCardId: widget.topCard!.id,
          );
        },
        onDragUpdate: (details) {
          if (_activePayload == null) return;
          widget.onDragPointerMove?.call(details.globalPosition);
        },
        onDragEnd: (details) => _handleDragEnd(
          wasAccepted: details.wasAccepted,
          releaseTopLeft: details.offset,
        ),
        onDraggableCanceled: (_, offset) => _handleDragEnd(
          wasAccepted: false,
          releaseTopLeft: offset,
        ),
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
        ],
      ),
    );
  }
}
