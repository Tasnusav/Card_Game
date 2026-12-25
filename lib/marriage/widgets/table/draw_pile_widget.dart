import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/marriage_card_view_model.dart';
import '../../theme/marriage_colors.dart';
import '../cards/playing_card.dart';

/// Interactive draw/stock pile with pulse highlight, tap-to-draw,
/// and drag-with-3D-flip-to-hand support.
class DrawPileWidget extends StatefulWidget {
  final int count;
  final MarriageCardViewModel? topCard;
  final bool highlight;
  final bool canDrag;
  final double cardWidth;
  final VoidCallback? onTap;
  final int? Function()? onTryBeginInteraction;
  final void Function(int? token)? onEndInteraction;
  final void Function(Offset globalPosition)? onDragPointerMove;
  final void Function(
    CardDragPayload payload,
    bool wasRevealed,
    Offset releaseTopLeft,
    Offset? fingerPos,
  )?
  onDrawDragEnd;

  const DrawPileWidget({
    super.key,
    required this.count,
    this.topCard,
    this.highlight = false,
    this.canDrag = false,
    this.cardWidth = 48,
    this.onTap,
    this.onTryBeginInteraction,
    this.onEndInteraction,
    this.onDragPointerMove,
    this.onDrawDragEnd,
  });

  @override
  State<DrawPileWidget> createState() => _DrawPileWidgetState();
}

class _DrawPileWidgetState extends State<DrawPileWidget>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _flipController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  int? _activeToken;
  CardDragPayload? _activePayload;
  Offset? _dragStartCenter;
  Offset? _lastFingerPos;
  bool _hasRevealed = false;
  bool _dragHandled = false;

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
    if (_activeToken != null) {
      widget.onEndInteraction?.call(_activeToken);
      _activeToken = null;
    }
    _pulse.dispose();
    _flipController.dispose();
    super.dispose();
  }

  Offset _pileGlobalCenter() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return Offset.zero;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _handleDragEnd({
    required bool wasAccepted,
    required Offset releaseTopLeft,
  }) {
    if (_dragHandled) return;
    _dragHandled = true;

    final payload = _activePayload;
    final token = _activeToken;
    final revealed = _hasRevealed;
    final finger = _lastFingerPos;

    _activePayload = null;
    _activeToken = null;
    _dragStartCenter = null;
    _lastFingerPos = null;
    _hasRevealed = false;

    if (payload == null) {
      widget.onEndInteraction?.call(token);
      return;
    }

    if (!wasAccepted) {
      widget.onDrawDragEnd?.call(payload, revealed, releaseTopLeft, finger);
    } else {
      widget.onEndInteraction?.call(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.cardWidth;
    final h = w * 1.6;

    Widget buildBody() {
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

    Widget pile = buildBody();

    if (widget.canDrag && widget.count > 0 && widget.topCard != null) {
      final token = _activeToken ?? -1;
      pile = Draggable<CardDragPayload>(
        data:
            _activePayload ??
            CardDragPayload(
              source: CardDragSource.stock,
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
            source: CardDragSource.stock,
            dragToken: acquired,
            expectedCardId: widget.topCard!.id,
          );
          _dragStartCenter = _pileGlobalCenter();
          _lastFingerPos = _dragStartCenter;
          _hasRevealed = false;
          _flipController.value = 0.0;
        },
        onDragUpdate: (details) {
          if (_activePayload == null) return;
          _lastFingerPos = details.globalPosition;
          widget.onDragPointerMove?.call(details.globalPosition);
          if (!_hasRevealed && _dragStartCenter != null) {
            final dist = (details.globalPosition - _dragStartCenter!).distance;
            if (dist > 44.0) {
              _hasRevealed = true;
              _flipController.forward();
            }
          }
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
          child: AnimatedBuilder(
            animation: _flipController,
            builder: (_, _) {
              final t = Curves.easeInOut.transform(_flipController.value);
              final angle = t * math.pi;
              final showFace = t >= 0.5 && widget.topCard != null;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002)
                  ..rotateY(angle),
                child: Transform.scale(
                  scale: 1.08,
                  child: showFace
                      ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(math.pi),
                          child: PlayingCardWidget(
                            card: widget.topCard,
                            width: w,
                            highlighted: true,
                          ),
                        )
                      : PlayingCardWidget(
                          card: null,
                          width: w,
                          highlighted: true,
                        ),
                ),
              );
            },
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
        ],
      ),
    );
  }
}
