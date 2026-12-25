import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/cards/models/cards.dart' as core;
import '../../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../../models/marriage_card_view_model.dart';
import '../../theme/marriage_colors.dart';
import '../../utils/marriage_card_display_helper.dart';
import '../cards/card_selection_widget.dart';
import '../cards/playing_card.dart';

/// Horizontal scrollable player hand supporting tap-to-select, drag-to-reorder,
/// drag-to-discard, and drop-from-pile drawing.
class CardHandView extends StatefulWidget {
  final List<core.Card> cards;
  final MarriageMaal? visibleMaal;
  final String? selectedId;
  final Set<String> highlightedIds;
  final Set<String> lockedIds;
  final double cardWidth;
  final bool canInteract;
  final void Function(String cardId) onSelect;
  final void Function(String movedId, String targetId) onReorder;
  final void Function(String cardId)? onDiscard;
  final void Function(CardDragPayload payload, int insertIndex, Offset fingerPos)?
  onPileDrop;
  final int? Function()? onTryBeginInteraction;
  final void Function(int? token)? onEndInteraction;
  final void Function(Offset globalPosition)? onDragPointerMove;
  final void Function(String cardId, Rect fromRect, Rect toRect)?
  onHandCardReturn;
  final Offset? Function()? getLatestPointerPosition;

  const CardHandView({
    super.key,
    required this.cards,
    required this.visibleMaal,
    required this.selectedId,
    this.highlightedIds = const {},
    this.lockedIds = const {},
    this.cardWidth = 54,
    required this.canInteract,
    required this.onSelect,
    required this.onReorder,
    this.onDiscard,
    this.onPileDrop,
    this.onTryBeginInteraction,
    this.onEndInteraction,
    this.onDragPointerMove,
    this.onHandCardReturn,
    this.getLatestPointerPosition,
  });

  @override
  State<CardHandView> createState() => CardHandViewState();
}

class CardHandViewState extends State<CardHandView> {
  String? _draggingId;
  String? _hoverTargetId;
  int? _draggingToken;
  int? _pileHoverIndex;
  double _lastAvailWidth = 0;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    if (_draggingToken != null) {
      widget.onEndInteraction?.call(_draggingToken);
      _draggingToken = null;
    }
    _scroll.dispose();
    super.dispose();
  }

  double get _cardHeight => widget.cardWidth * 1.42;

  ({double step, double totalW, double startX, double avail}) _metricsFor(
    int count,
    double maxWidth,
  ) {
    final avail = math.max(widget.cardWidth, maxWidth - 24);
    final maxStep = widget.cardWidth * 0.9;
    final minExposed = math.max(20.0, widget.cardWidth * 0.42);
    final step = count <= 1
        ? widget.cardWidth
        : ((avail - widget.cardWidth) / (count - 1))
              .clamp(minExposed, maxStep)
              .toDouble();
    final totalW = count <= 0 ? 0.0 : widget.cardWidth + (count - 1) * step;
    final startX = math.max(0.0, (avail - totalW) / 2);
    return (step: step, totalW: totalW, startX: startX, avail: avail);
  }

  /// Maps any global screen [globalPosition] (finger coordinate) to an exact
  /// insertion index `[0..cards.length]`, accounting for scroll & overlap.
  int insertionIndexForGlobalPosition(Offset globalPosition) {
    final n = widget.cards.length;
    if (n == 0) return 0;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return n;

    final local = box.globalToLocal(globalPosition);
    final scrollOffset = _scroll.hasClients ? _scroll.offset : 0.0;
    final maxWidth = _lastAvailWidth > 0 ? _lastAvailWidth : box.size.width;
    final m = _metricsFor(n, maxWidth);

    final contentX = local.dx - 12.0 + scrollOffset - m.startX;
    final raw = ((contentX - widget.cardWidth * 0.5) / m.step).round();
    return raw.clamp(0, n);
  }

  /// Computes the global [Rect] for a card at [index] in a hand of [projectedCount].
  Rect? slotGlobalRectForIndex(int index, {int? projectedCount}) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;

    final count = projectedCount ?? widget.cards.length;
    if (count <= 0) return null;
    final clampedIdx = index.clamp(0, count - 1);
    final maxWidth = _lastAvailWidth > 0 ? _lastAvailWidth : box.size.width;
    final m = _metricsFor(count, maxWidth);
    final scrollOffset = _scroll.hasClients ? _scroll.offset : 0.0;

    final localLeft = 12.0 + m.startX + clampedIdx * m.step - scrollOffset;
    final localTop = box.size.height - 8.0 - _cardHeight;
    final topLeft = box.localToGlobal(Offset(localLeft, localTop));
    return topLeft & Size(widget.cardWidth, _cardHeight);
  }

  Rect? cardGlobalRect(String cardId) {
    final idx = widget.cards.indexWhere((c) => c.id == cardId);
    if (idx == -1) return null;
    return slotGlobalRectForIndex(idx);
  }

  void _finishHandDrag({
    required String cardId,
    required bool wasAccepted,
    required Offset releaseTopLeft,
  }) {
    final token = _draggingToken;

    setState(() {
      _draggingId = null;
      _hoverTargetId = null;
      _draggingToken = null;
    });

    widget.onEndInteraction?.call(token);

    if (!wasAccepted) {
      final origRect = cardGlobalRect(cardId);
      if (origRect != null) {
        final fromRect = releaseTopLeft & Size(widget.cardWidth, _cardHeight);
        if ((fromRect.center - origRect.center).distance > 14.0) {
          widget.onHandCardReturn?.call(cardId, fromRect, origRect);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.cards.length;
    final handContainerHeight = _cardHeight + 24;

    if (n == 0) {
      return DragTarget<CardDragPayload>(
        onWillAcceptWithDetails: (_) => true,
        onAcceptWithDetails: (d) {
          final finger =
              widget.getLatestPointerPosition?.call() ?? d.offset;
          widget.onPileDrop?.call(d.data, 0, finger);
        },
        builder: (context, candidates, _) => SizedBox(height: handContainerHeight),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _lastAvailWidth = constraints.maxWidth;
        final m = _metricsFor(n, constraints.maxWidth);

        return DragTarget<CardDragPayload>(
          onWillAcceptWithDetails: (d) {
            final finger =
                widget.getLatestPointerPosition?.call() ??
                (d.offset + Offset(widget.cardWidth / 2, _cardHeight / 2));
            final idx = insertionIndexForGlobalPosition(finger);
            if (_pileHoverIndex != idx) {
              setState(() => _pileHoverIndex = idx);
            }
            return true;
          },
          onMove: (d) {
            final finger =
                widget.getLatestPointerPosition?.call() ??
                (d.offset + Offset(widget.cardWidth / 2, _cardHeight / 2));
            final idx = insertionIndexForGlobalPosition(finger);
            if (_pileHoverIndex != idx) {
              setState(() => _pileHoverIndex = idx);
            }
          },
          onLeave: (_) {
            if (_pileHoverIndex != null) {
              setState(() => _pileHoverIndex = null);
            }
          },
          onAcceptWithDetails: (d) {
            final finger =
                widget.getLatestPointerPosition?.call() ??
                (d.offset + Offset(widget.cardWidth / 2, _cardHeight / 2));
            final idx = insertionIndexForGlobalPosition(finger);
            setState(() => _pileHoverIndex = null);
            widget.onPileDrop?.call(d.data, idx, finger);
          },
          builder: (context, candidates, _) {
            final hoverDraw = candidates.isNotEmpty;
            return Container(
              height: handContainerHeight,
              decoration: hoverDraw
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MarriageColors.brightGold,
                        width: 1.5,
                      ),
                      color: MarriageColors.goldGlow.withAlpha(35),
                    )
                  : null,
              child: SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                physics: _draggingId != null
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: math.max(m.totalW, m.avail),
                  height: handContainerHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomLeft,
                    children: [
                      for (int i = 0; i < n; i++)
                        _buildAnimatedCard(
                          widget.cards[i],
                          i,
                          m.step,
                          m.startX,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAnimatedCard(
    core.Card card,
    int index,
    double step,
    double startX,
  ) {
    final isSelected = card.id == widget.selectedId;
    final isHighlighted = widget.highlightedIds.contains(card.id);
    final isLocked = widget.lockedIds.contains(card.id);
    final isHoverTarget = _hoverTargetId == card.id;

    final viewModel = MarriageCardDisplayHelper.toViewModel(
      card,
      visibleMaal: widget.visibleMaal,
    );

    final badge = MarriageCardDisplayHelper.badgeForCard(
      card,
      visibleMaal: widget.visibleMaal,
    );

    double shift = 0.0;
    if (_pileHoverIndex != null) {
      if (index >= _pileHoverIndex!) {
        shift = step * 0.72;
      }
    } else if (isHoverTarget && _draggingId != null) {
      shift = 8.0;
    }

    final left = startX + index * step + shift;

    // Actual card content. Keep this separate from the DragTarget.
    final cardContent = CardSelectionWidget(
      card: viewModel,
      width: widget.cardWidth,
      selected: isSelected,
      highlighted: isHighlighted,
      dimmed: isLocked,
      badge: badge,
      onTap: () => widget.onSelect(card.id),
    );

    // Drag target for reordering cards.
    final cardBody = DragTarget<String>(
      onWillAcceptWithDetails: (d) {
        if (d.data == card.id) return false;

        if (_hoverTargetId != card.id) {
          setState(() => _hoverTargetId = card.id);
        }

        return true;
      },
      onLeave: (_) {
        if (_hoverTargetId == card.id) {
          setState(() => _hoverTargetId = null);
        }
      },
      onAcceptWithDetails: (d) {
        setState(() => _hoverTargetId = null);
        widget.onReorder(d.data, card.id);
      },
      builder: (context, candidates, rejected) {
        return cardContent;
      },
    );

    final draggableChild = Draggable<String>(
      data: card.id,
      maxSimultaneousDrags: 1,
      onDragStarted: () {
        final token = widget.onTryBeginInteraction?.call();
        if (token == null) return;
        setState(() {
          _draggingId = card.id;
          _draggingToken = token;
        });
      },
      onDragUpdate: (details) {
        if (_draggingId != card.id) return;
        widget.onDragPointerMove?.call(details.globalPosition);
      },
      onDragEnd: (details) {
        if (_draggingId != card.id) return;
        _finishHandDrag(
          cardId: card.id,
          wasAccepted: details.wasAccepted,
          releaseTopLeft: details.offset,
        );
      },
      onDraggableCanceled: (_, offset) {
        if (_draggingId != card.id) return;
        _finishHandDrag(
          cardId: card.id,
          wasAccepted: false,
          releaseTopLeft: offset,
        );
      },
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.08,
          child: PlayingCardWidget(
            card: viewModel,
            width: widget.cardWidth,
            selected: true,
            badge: badge,
          ),
        ),
      ),
      childWhenDragging: _draggingId == card.id
          ? Opacity(
              opacity: 0.25,
              child: PlayingCardWidget(
                card: viewModel,
                width: widget.cardWidth,
                badge: badge,
              ),
            )
          : cardBody,
      child: cardBody,
    );

    return AnimatedPositioned(
      key: ValueKey('hand_${card.id}'),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeInOut,
      left: left,
      bottom: 8,
      child: draggableChild,
    );
  }
}
