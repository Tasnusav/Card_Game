import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
import '../../router/app_router.dart';
import '../managers/marriage_game_controller.dart';
import '../theme/marriage_colors.dart';
import '../theme/marriage_text_styles.dart';
import '../theme/marriage_theme.dart';
import '../utils/marriage_card_display_helper.dart';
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
class MarriageGameScreen extends StatelessWidget {
  final MarriageGameController controller;

  const MarriageGameScreen({super.key, required this.controller});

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
            children: [
              MarriageGameTable(
                opponents: controller.opponentViewModels,
                center: _buildCenterPiles(),
                topHud: _buildTopHud(context),
                bottomHand: _buildBottomHandArea(),
              ),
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

  Widget _buildCenterPiles() {
    final topDiscard = controller.topDiscardCard;
    final topDiscardVm = topDiscard != null
        ? MarriageCardDisplayHelper.toViewModel(
            topDiscard,
            visibleMaal: controller.visibleMaalForHuman,
          )
        : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DrawPileWidget(
          count: controller.stockCount,
          highlight: controller.canHumanDraw,
          canDrag: controller.canHumanDraw,
          onTap: controller.canHumanDraw ? controller.drawFromDeck : null,
        ),
        const SizedBox(width: 22),
        DiscardPileWidget(
          topCard: topDiscardVm,
          count: controller.discardCount,
          highlightForPickup: controller.canHumanPickupTopDiscard,
          canAcceptDrop: controller.canHumanDiscard,
          canDragPickup: controller.canHumanPickupTopDiscard,
          onTap: controller.canHumanPickupTopDiscard
              ? controller.pickUpLatestDiscard
              : null,
          onCardDropped: controller.discardCard,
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
            onDrawDrop: (source) {
              if (source == 'stock') {
                controller.drawFromDeck();
              } else if (source == 'discard') {
                controller.pickUpLatestDiscard();
              }
            },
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
