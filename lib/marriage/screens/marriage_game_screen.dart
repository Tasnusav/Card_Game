import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cards/models/cards.dart' as core;
import '../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
import '../../router/app_router.dart';
import '../managers/marriage_game_controller.dart';
import '../models/marriage_card_view_model.dart';
import '../theme/marriage_colors.dart';
import '../theme/marriage_text_styles.dart';
import '../theme/marriage_theme.dart';
import '../utils/marriage_card_display_helper.dart';
import '../widgets/cards/playing_card.dart';
import '../widgets/combinations/combination_group_widget.dart';
import '../widgets/combinations/combination_selection_widget.dart';
import '../widgets/combinations/qualification_status_widget.dart';
import '../widgets/controls/game_action_panel.dart';
import '../widgets/players/player_hand_widget.dart';
import '../widgets/table/discard_pile_widget.dart';
import '../widgets/table/draw_pile_widget.dart';
import '../widgets/table/maal_indicator_widget.dart';
import '../widgets/table/marriage_game_table.dart';
import '../widgets/table/turn_indicator_widget.dart';
import 'marriage_result_screen.dart';

/// Main Nepali Marriage gameplay screen.
///
/// Observes [MarriageGameController] and delegates all game rules to `lib/core`.
class MarriageGameScreen extends StatefulWidget {
  final MarriageGameController controller;

  const MarriageGameScreen({super.key, required this.controller});

  @override
  State<MarriageGameScreen> createState() => _MarriageGameScreenState();
}

class _ActiveFlight {
  final MarriageCardViewModel? card;
  final Rect fromGlobal;
  final Rect toGlobal;
  final AnimationController controller;

  const _ActiveFlight({
    required this.card,
    required this.fromGlobal,
    required this.toGlobal,
    required this.controller,
  });
}

class _MarriageGameScreenState extends State<MarriageGameScreen>
    with TickerProviderStateMixin {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _drawPileKey = GlobalKey();
  final GlobalKey _discardPileKey = GlobalKey();
  final GlobalKey<CardHandViewState> _handKey = GlobalKey<CardHandViewState>();

  final Set<int> _committedDragTokens = {};
  final List<_ActiveFlight> _flights = [];
  Offset? _latestPointerGlobal;

  MarriageGameController get controller => widget.controller;

  @override
  void dispose() {
    for (final flight in _flights) {
      flight.controller.dispose();
    }
    _flights.clear();
    super.dispose();
  }

  Rect? _globalRectForKey(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _launchFlight({
    required MarriageCardViewModel? card,
    required Rect fromGlobal,
    required Rect toGlobal,
    Duration duration = const Duration(milliseconds: 380),
  }) {
    if (!mounted) return;
    final anim = AnimationController(vsync: this, duration: duration);
    final flight = _ActiveFlight(
      card: card,
      fromGlobal: fromGlobal,
      toGlobal: toGlobal,
      controller: anim,
    );
    setState(() => _flights.add(flight));
    anim.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (mounted) {
          setState(() => _flights.remove(flight));
        }
        anim.dispose();
      }
    });
    anim.forward();
  }

  void _scheduleFlightToHandCard({
    required core.Card card,
    required Rect? fromRect,
    Duration duration = const Duration(milliseconds: 380),
  }) {
    if (fromRect == null) return;
    final vm = MarriageCardDisplayHelper.toViewModel(
      card,
      visibleMaal: controller.visibleMaalForHuman,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final toRect = _handKey.currentState?.cardGlobalRect(card.id);
      if (toRect == null) return;
      _launchFlight(
        card: vm,
        fromGlobal: fromRect,
        toGlobal: toRect,
        duration: duration,
      );
    });
  }

  void _handleTapDraw() {
    final fromRect = _globalRectForKey(_drawPileKey);
    final drawn = controller.drawFromDeck();
    if (drawn != null) {
      _scheduleFlightToHandCard(card: drawn, fromRect: fromRect);
    }
  }

  void _handleTapDiscardPickup() {
    final fromRect = _globalRectForKey(_discardPileKey);
    final picked = controller.pickUpLatestDiscard();
    if (picked != null) {
      _scheduleFlightToHandCard(card: picked, fromRect: fromRect);
    }
  }

  void _handlePileDrop(
    CardDragPayload payload,
    int insertIndex,
    Offset fingerPos,
  ) {
    if (!_committedDragTokens.add(payload.dragToken)) {
      controller.endCardInteraction(payload.dragToken);
      return;
    }

    final fromRect = fingerPos - const Offset(27, 43) & const Size(54, 86.4);
    if (payload.source == CardDragSource.stock) {
      final drawn = controller.drawFromDeck(
        insertIndex: insertIndex,
        expectedCardId: payload.expectedCardId,
        interactionToken: payload.dragToken,
      );
      if (drawn != null) {
        _scheduleFlightToHandCard(
          card: drawn,
          fromRect: fromRect,
          duration: const Duration(milliseconds: 220),
        );
      }
    } else {
      final picked = controller.pickUpLatestDiscard(
        insertIndex: insertIndex,
        expectedCardId: payload.expectedCardId,
        interactionToken: payload.dragToken,
      );
      if (picked != null) {
        _scheduleFlightToHandCard(
          card: picked,
          fromRect: fromRect,
          duration: const Duration(milliseconds: 220),
        );
      }
    }
  }

  void _handleDrawDragEnd(
    CardDragPayload payload,
    bool wasRevealed,
    Offset releaseTopLeft,
    Offset? fingerPos,
  ) {
    if (!wasRevealed) {
      controller.endCardInteraction(payload.dragToken);
      final toRect = _globalRectForKey(_drawPileKey);
      if (toRect != null) {
        _launchFlight(
          card: null,
          fromGlobal: releaseTopLeft & const Size(48, 76.8),
          toGlobal: toRect,
          duration: const Duration(milliseconds: 280),
        );
      }
      return;
    }

    if (!_committedDragTokens.add(payload.dragToken)) {
      controller.endCardInteraction(payload.dragToken);
      return;
    }

    final effectiveFinger =
        fingerPos ?? _latestPointerGlobal ?? (releaseTopLeft + const Offset(24, 38));
    final insertIndex =
        _handKey.currentState?.insertionIndexForGlobalPosition(effectiveFinger) ??
        controller.humanHandOrdered.length;

    final drawn = controller.drawFromDeck(
      insertIndex: insertIndex,
      expectedCardId: payload.expectedCardId,
      interactionToken: payload.dragToken,
    );
    if (drawn != null) {
      _scheduleFlightToHandCard(
        card: drawn,
        fromRect: releaseTopLeft & const Size(48, 76.8),
        duration: const Duration(milliseconds: 360),
      );
    }
  }

  void _handleDiscardPickupCanceled(
    CardDragPayload payload,
    Offset releaseTopLeft,
  ) {
    controller.endCardInteraction(payload.dragToken);
    final toRect = _globalRectForKey(_discardPileKey);
    final top = controller.topDiscardCard;
    if (toRect != null && top != null) {
      final vm = MarriageCardDisplayHelper.toViewModel(
        top,
        visibleMaal: controller.visibleMaalForHuman,
      );
      _launchFlight(
        card: vm,
        fromGlobal: releaseTopLeft & const Size(48, 76.8),
        toGlobal: toRect,
        duration: const Duration(milliseconds: 280),
      );
    }
  }

  void _handleHandCardReturn(String cardId, Rect fromRect, Rect toRect) {
    final matching = controller.humanHandOrdered.where((c) => c.id == cardId);
    if (matching.isEmpty) return;
    final vm = MarriageCardDisplayHelper.toViewModel(
      matching.first,
      visibleMaal: controller.visibleMaalForHuman,
    );
    _launchFlight(
      card: vm,
      fromGlobal: fromRect,
      toGlobal: toRect,
      duration: const Duration(milliseconds: 260),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final ui = controller.uiState;
        final dealResult = controller.dealResult;

        return Scaffold(
          backgroundColor: MarriageColors.deepEmerald,
          body: Stack(
            key: _stackKey,
            children: [
              MarriageGameTable(
                opponents: controller.opponentViewModels,
                center: _buildCenterPiles(),
                topHud: _buildTopHud(context),
                bottomHand: _buildBottomHandArea(),
              ),
              ..._buildFlightOverlays(),
              if (ui.showModalOpen)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withAlpha(155),
                    child: CombinationSelectionWidget(
                      hand: controller.humanHandOrdered,
                      phase: controller.humanPhase,
                      qualificationRoute: controller.coordinator.gameState
                          .getQualificationRoute(
                            MarriageGameController.humanPlayerId,
                          ),
                      lockedCombinations: controller.coordinator.gameState
                          .getLockedCombinations(
                            MarriageGameController.humanPlayerId,
                          ),
                      visibleMaal: controller.visibleMaalForHuman,
                      combinationHelper: controller.combinationHelper,
                      initialDubleeMode: ui.showDubleeMode,
                      initialGroups: controller.showDraftCardIds,
                      onGroupsChanged: (groups) => controller.saveShowDraft(
                        controller.humanPhase == MarriagePhase.secondRound
                            ? controller.coordinator.gameState
                                      .getQualificationRoute(
                                        MarriageGameController.humanPlayerId,
                                      ) ==
                                  MarriageQualificationRoute.dublees
                            : ui.showDubleeMode,
                        groups,
                      ),
                      onSubmit: (combos) {
                        if (controller.humanPhase == MarriagePhase.firstRound) {
                          return controller.submitInitialShow(combos);
                        }
                        return controller.submitRoundTwoCompletion(combos);
                      },
                      onClose: controller.closeShowModal,
                    ),
                  ),
                ),
              if (dealResult != null)
                Positioned.fill(
                  child: MarriageResultScreen(
                    result: dealResult,
                    players: controller.players,
                    matchScores: controller.matchScores,
                    maal: controller.coordinator.gameState.maal,
                    onNextDeal: controller.startNextDeal,
                    onExit: () => context.go(AppRoutes.home),
                  ),
                ),
              if (ui.bannerMessage != null)
                Positioned(
                  top: 82,
                  right: 8,
                  width: 142,
                  child: IgnorePointer(
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 104),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(220),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: MarriageColors.metallicGold.withAlpha(160),
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          ui.bannerMessage!,
                          softWrap: true,
                          style: MarriageTextStyles.toastBanner.copyWith(
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildFlightOverlays() {
    if (_flights.isEmpty) return const [];
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) return const [];

    return [
      for (final flight in _flights)
        AnimatedBuilder(
          animation: flight.controller,
          builder: (_, _) {
            final t = Curves.easeOutCubic.transform(flight.controller.value);
            final fromLocal = stackBox.globalToLocal(flight.fromGlobal.topLeft);
            final toLocal = stackBox.globalToLocal(flight.toGlobal.topLeft);
            final left = fromLocal.dx + (toLocal.dx - fromLocal.dx) * t;
            final top = fromLocal.dy + (toLocal.dy - fromLocal.dy) * t;
            final width =
                flight.fromGlobal.width +
                (flight.toGlobal.width - flight.fromGlobal.width) * t;

            return Positioned(
              left: left,
              top: top,
              child: IgnorePointer(
                child: PlayingCardWidget(
                  card: flight.card,
                  width: width,
                  highlighted: true,
                ),
              ),
            );
          },
        ),
    ];
  }

  Widget _buildCenterPiles() {
    final topDiscard = controller.topDiscardCard;
    final topDiscardVm = topDiscard != null
        ? MarriageCardDisplayHelper.toViewModel(
            topDiscard,
            visibleMaal: controller.visibleMaalForHuman,
          )
        : null;
    final topDraw = controller.topDrawCard;
    final topDrawVm = topDraw != null
        ? MarriageCardDisplayHelper.toViewModel(
            topDraw,
            visibleMaal: controller.visibleMaalForHuman,
          )
        : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DrawPileWidget(
          key: _drawPileKey,
          count: controller.stockCount,
          topCard: topDrawVm,
          highlight: controller.canHumanDraw,
          canDrag: controller.canHumanDraw,
          onTap: controller.canHumanDraw ? _handleTapDraw : null,
          onTryBeginInteraction: controller.tryBeginCardInteraction,
          onEndInteraction: controller.endCardInteraction,
          onDragPointerMove: (pos) => _latestPointerGlobal = pos,
          onDrawDragEnd: _handleDrawDragEnd,
        ),
        const SizedBox(width: 18),
        DiscardPileWidget(
          key: _discardPileKey,
          topCard: topDiscardVm,
          count: controller.discardCount,
          highlightForPickup: controller.canHumanPickupTopDiscard,
          canAcceptDrop: controller.canHumanDiscard,
          canDragPickup: controller.canHumanPickupTopDiscard,
          onTap: controller.canHumanPickupTopDiscard
              ? _handleTapDiscardPickup
              : null,
          canAcceptCard: (cardId) =>
              controller.validateDiscardCard(cardId).isValid,
          onCardDropped: (cardId) => controller.discardCard(
            cardId,
            interactionToken: controller.activeInteractionToken,
          ),
          onTryBeginInteraction: controller.tryBeginCardInteraction,
          onEndInteraction: controller.endCardInteraction,
          onDragPointerMove: (pos) => _latestPointerGlobal = pos,
          onPickupDragCanceled: _handleDiscardPickupCanceled,
        ),
      ],
    );
  }

  Widget _buildTopHud(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: MarriageTheme.hudGradientDecoration,
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.go(AppRoutes.home),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: MarriageColors.champagneGold,
              size: 18,
            ),
          ),
          Text(
            'Marriage · Deal ${controller.roundNumber}',
            style: MarriageTextStyles.hudTitle,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Center(
              child: TurnIndicatorWidget(
                statusText: controller.turnStatusText,
                isBusy: controller.uiState.thinkingBotId != null,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Resign Deal',
            onPressed: controller.isDealFinished
                ? null
                : () => _confirmResign(context),
            icon: const Icon(
              Icons.flag_outlined,
              color: MarriageColors.murderedRed,
              size: 19,
            ),
          ),
          IconButton(
            tooltip: 'Match Scoreboard',
            onPressed: () => _openScoreboard(context),
            icon: const Icon(
              Icons.leaderboard_outlined,
              color: MarriageColors.champagneGold,
              size: 20,
            ),
          ),
          const SizedBox(width: 4),
          MaalIndicatorWidget(visibleMaal: controller.visibleMaalForHuman),
        ],
      ),
    );
  }

  Widget _buildBottomHandArea() {
    final human = controller.humanViewModel;
    final shown = controller.humanShownCombinations;

    return Container(
      padding: const EdgeInsets.only(top: 6),
      decoration: MarriageTheme.bottomHandGradientDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (shown.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // const Text(
                  //   'SET ADDED',
                  //   style: TextStyle(
                  //     color: MarriageColors.brightGold,
                  //     fontSize: 8,
                  //     fontWeight: FontWeight.w900,
                  //     letterSpacing: 0.8,
                  //   ),
                  // ),
                  CompactCombinationView(
                    combinations: shown,
                    initialDealtCardIds: controller.humanInitialDealtCardIds,
                  ),
                ],
              ),
            ),
          CardHandView(
            key: _handKey,
            cards: controller.humanHandOrdered,
            visibleMaal: controller.visibleMaalForHuman,
            selectedId: controller.uiState.selectedCardId,
            lockedIds: controller.humanLockedCardIds,
            canInteract: controller.isHumanTurn,
            onSelect: controller.selectCard,
            onReorder: controller.reorderHand,
            onDiscard: controller.canHumanDiscard
                ? controller.discardCard
                : null,
            onPileDrop: _handlePileDrop,
            onTryBeginInteraction: controller.tryBeginCardInteraction,
            onEndInteraction: controller.endCardInteraction,
            onDragPointerMove: (pos) => _latestPointerGlobal = pos,
            onHandCardReturn: _handleHandCardReturn,
            getLatestPointerPosition: () => _latestPointerGlobal,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // LEFT: round status, DUB, SEQ
                if (controller.humanPhase != MarriagePhase.secondRound)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      QualificationStatusWidget(
                        phase: human.phase,
                        route: human.qualificationRoute,
                        hasSeenMaal: human.hasSeenMaal,
                      ),
                      const SizedBox(width: 6),
                      HandCounterBadge(
                        label: 'DUB',
                        count: controller.humanDubleeCount,
                        color: MarriageColors.dubleeGreen,
                        onTap: () => controller.openShowModal(dubleeMode: true),
                      ),
                      const SizedBox(width: 6),
                      HandCounterBadge(
                        label: 'SEQ',
                        count: controller.humanSequenceCount,
                        color: MarriageColors.sequenceOrange,
                        onTap: () =>
                            controller.openShowModal(dubleeMode: false),
                      ),
                    ],
                  ),

                // MIDDLE: action buttons (discard / show / finish)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: GameActionPanel(
                        canDiscard:
                            controller.canHumanDiscard &&
                            controller.uiState.selectedCardId != null,
                        canFinish:
                            controller.canHumanOpenShowModal &&
                            controller.humanPhase == MarriagePhase.secondRound,
                        onDiscard: controller.uiState.selectedCardId == null
                            ? null
                            : () => controller.discardCard(
                                controller.uiState.selectedCardId!,
                              ),
                        onFinish: controller.openShowModal,
                      ),
                    ),
                  ),
                ),

                // RIGHT: score, then ARRANGE
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Score: ${human.matchScore} pt',
                      style: MarriageTextStyles.seatMeta,
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: controller.arrangeHand,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: MarriageColors.arrangeBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'ARRANGE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmResign(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: MarriageColors.surfaceBlack,
        title: const Text(
          'Resign This Deal?',
          style: TextStyle(color: MarriageColors.brightGold),
        ),
        content: const Text(
          'Your remaining cards will be protected and you will sit out until the next deal.',
          style: TextStyle(color: MarriageColors.champagneGold, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              controller.resignHumanPlayer();
            },
            child: const Text(
              'Resign',
              style: TextStyle(color: MarriageColors.murderedRed),
            ),
          ),
        ],
      ),
    );
  }

  void _openScoreboard(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: MarriageColors.surfaceBlack,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Match Scoreboard',
              style: MarriageTextStyles.modalTitle,
            ),
            const SizedBox(height: 10),
            for (final p in controller.players)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      p.name,
                      style: const TextStyle(
                        color: MarriageColors.warmIvory,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${controller.coordinator.getPlayerMatchScore(p.id)} pt',
                      style: const TextStyle(
                        color: MarriageColors.brightGold,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
