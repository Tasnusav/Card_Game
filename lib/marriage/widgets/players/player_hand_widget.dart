import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/cards/models/cards.dart' as core;
import '../../../core/games/implementations/marriage/models/marriage_maal.dart';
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
  final void Function(String source)? onDrawDrop;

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
    this.onDrawDrop,
  });

  @override
  State<CardHandView> createState() => _CardHandViewState();
}

class _CardHandViewState extends State<CardHandView> {
  String? _draggingId;
  String? _hoverTargetId;
  bool _isDragging = false;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double get _cardHeight => widget.cardWidth * 1.42;

  @override
  Widget build(BuildContext context) {
    final n = widget.cards.length;
    if (n == 0) {
      return SizedBox(height: _cardHeight + 16);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final avail = constraints.maxWidth - 24;
        final maxStep = widget.cardWidth * 0.9;
        final minExposed = math.max(20.0, widget.cardWidth * 0.42);
        final step = n <= 1
            ? widget.cardWidth
            : ((avail - widget.cardWidth) / (n - 1)).clamp(minExposed, maxStep);
        final totalW = widget.cardWidth + (n - 1) * step;

        return DragTarget<Object>(
          onWillAcceptWithDetails: (d) =>
              d.data == 'stock' || d.data == 'discard',
          onAcceptWithDetails: (d) {
            if (d.data is String) {
              widget.onDrawDrop?.call(d.data as String);
            }
          },
          builder: (context, candidates, _) {
            final hoverDraw = candidates.isNotEmpty;
            return Container(
              height: _cardHeight + 16,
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
                physics: _isDragging
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: math.max(totalW, avail),
                  height: _cardHeight + 16,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomLeft,
                    children: [
                      for (int i = 0; i < n; i++)
                        _buildAnimatedCard(
                          widget.cards[i],
                          i,
                          step,
                          math.max(0.0, (avail - totalW) / 2),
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

    final shift = isHoverTarget && _draggingId != null ? 8.0 : 0.0;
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

    // Draggable card.
    final draggableChild = Draggable<String>(
      data: card.id,
      maxSimultaneousDrags: 1,
      onDragStarted: () {
        setState(() {
          _draggingId = card.id;
          _isDragging = true;
        });
      },
      onDragEnd: (_) {
        setState(() {
          _draggingId = null;
          _hoverTargetId = null;
          _isDragging = false;
        });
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
      childWhenDragging: Opacity(
        opacity: 0.25,
        child: PlayingCardWidget(
          card: viewModel,
          width: widget.cardWidth,
          badge: badge,
        ),
      ),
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
