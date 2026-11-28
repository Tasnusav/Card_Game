import 'package:material_ui/material_ui.dart';

import '../../../core/cards/models/cards.dart' as core;
import '../../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
import '../../../core/games/implementations/marriage/models/marriage_combination.dart';
import '../../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../../theme/marriage_colors.dart';
import '../../theme/marriage_text_styles.dart';
import '../../theme/marriage_theme.dart';
import '../../utils/marriage_card_display_helper.dart';
import '../../utils/marriage_combination_helper.dart';
import '../cards/playing_card.dart';
import '../controls/gold_button.dart';

/// Interactive modal for arranging cards into valid Marriage combinations:
/// - Round 1: 3 normal qualifying sets OR 7 Dublees
/// - Round 2 (normal): all remaining cards into valid sets (Pure/Dirty/Tunnela/Trail/JokerSet)
/// - Round 2 (dublees): 1 additional Dublee (8th Dublee)
class CombinationSelectionWidget extends StatefulWidget {
  final List<core.Card> hand;
  final MarriagePhase phase;
  final MarriageQualificationRoute? qualificationRoute;
  final List<MarriageCombination> lockedCombinations;
  final MarriageMaal? visibleMaal;
  final MarriageCombinationHelper combinationHelper;
  final bool initialDubleeMode;
  final List<List<String>>? initialGroups;
  final ValueChanged<List<List<String>>>? onGroupsChanged;
  final String? Function(List<MarriageCombination> combinations) onSubmit;
  final VoidCallback onClose;

  const CombinationSelectionWidget({
    super.key,
    required this.hand,
    required this.phase,
    required this.qualificationRoute,
    required this.lockedCombinations,
    required this.visibleMaal,
    required this.combinationHelper,
    this.initialDubleeMode = false,
    this.initialGroups,
    this.onGroupsChanged,
    required this.onSubmit,
    required this.onClose,
  });

  @override
  State<CombinationSelectionWidget> createState() =>
      _CombinationSelectionWidgetState();
}

class _CombinationSelectionWidgetState
    extends State<CombinationSelectionWidget> {
  late bool _dubleeMode;
  late List<List<core.Card>> _slots;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _dubleeMode = widget.phase == MarriagePhase.secondRound
        ? widget.qualificationRoute == MarriageQualificationRoute.dublees
        : widget.initialDubleeMode;
    _initSlots();
    if (widget.initialGroups != null) {
      final byId = {for (final card in widget.hand) card.id: card};
      final used = <String>{};
      for (
        var i = 0;
        i < _slots.length && i < widget.initialGroups!.length;
        i++
      ) {
        for (final id in widget.initialGroups![i]) {
          final card = byId[id];
          if (card != null && !_lockedIds.contains(id) && used.add(id)) {
            _slots[i].add(card);
          }
        }
      }
      _notifyDraftChanged();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _autoFill();
      });
    }
  }

  void _initSlots() {
    if (widget.phase == MarriagePhase.firstRound) {
      _slots = List.generate(_dubleeMode ? 7 : 3, (_) => <core.Card>[]);
    } else if (widget.qualificationRoute ==
        MarriageQualificationRoute.dublees) {
      _slots = [<core.Card>[]];
    } else {
      // Round 2 normal route: 4 remaining 3-card slots (12 cards)
      _slots = List.generate(4, (_) => <core.Card>[]);
    }
    _errorMessage = null;
  }

  Set<String> get _lockedIds =>
      widget.lockedCombinations.expand((c) => c.cards).map((c) => c.id).toSet();

  Set<String> get _usedInSlots =>
      _slots.expand((s) => s).map((c) => c.id).toSet();

  List<core.Card> get _availableCards => widget.hand
      .where((c) => !_lockedIds.contains(c.id) && !_usedInSlots.contains(c.id))
      .toList();

  void _addCardToFirstOpenSlot(core.Card card) {
    final maxPerSlot = _dubleeMode ? 2 : 3;
    for (var i = 0; i < _slots.length; i++) {
      if (_slots[i].length < maxPerSlot) {
        setState(() {
          _slots[i].add(card);
          _errorMessage = null;
          _notifyDraftChanged();
        });
        return;
      }
    }
    // If all slots have maxPerSlot in Round 2 normal mode, allow adding 4th card
    if (widget.phase == MarriagePhase.secondRound && !_dubleeMode) {
      setState(() {
        _slots.last.add(card);
        _errorMessage = null;
        _notifyDraftChanged();
      });
    }
  }

  void _removeCardFromSlot(int slotIndex, String cardId) {
    setState(() {
      _slots[slotIndex].removeWhere((c) => c.id == cardId);
      _errorMessage = null;
      _notifyDraftChanged();
    });
  }

  void _autoFill() {
    if (widget.phase == MarriagePhase.firstRound) {
      final found = _dubleeMode
          ? widget.combinationHelper.findDublees(widget.hand)
          : widget.combinationHelper.findRoundOneSets(widget.hand);
      final targetCount = _dubleeMode ? 7 : 3;
      setState(() {
        _initSlots();
        for (var i = 0; i < targetCount && i < found.length; i++) {
          _slots[i] = List<core.Card>.from(found[i].cards);
        }
        _errorMessage = found.length < targetCount
            ? 'Could only auto-fill ${found.length} of $targetCount combinations.'
            : null;
        _notifyDraftChanged();
      });
      return;
    }

    final route = widget.qualificationRoute;
    if (route == null) return;

    final found = widget.combinationHelper.findRoundTwoCompletion(
      route: route,
      lockedCombinations: widget.lockedCombinations,
      fullHand: widget.hand,
    );
    if (found == null) {
      setState(() {
        _errorMessage = 'No complete valid Round 2 arrangement found yet.';
      });
      return;
    }
    setState(() {
      _slots = found.map((c) => List<core.Card>.from(c.cards)).toList();
      _errorMessage = null;
      _notifyDraftChanged();
    });
  }

  void _notifyDraftChanged() {
    widget.onGroupsChanged?.call(
      _slots.map((group) => group.map((card) => card.id).toList()).toList(),
    );
  }

  void _submit() {
    final combos = <MarriageCombination>[];
    for (var i = 0; i < _slots.length; i++) {
      final cards = _slots[i];
      if (cards.isEmpty) {
        setState(() => _errorMessage = 'Group ${i + 1} is empty.');
        return;
      }
      final classified = widget.combinationHelper.classifyCombination(
        cards,
        phase: widget.phase,
      );
      if (classified == null) {
        setState(
          () => _errorMessage =
              'Group ${i + 1} is not a valid Marriage combination.',
        );
        return;
      }
      combos.add(classified);
    }

    final error = widget.onSubmit(combos);
    if (error != null) {
      setState(() => _errorMessage = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.phase == MarriagePhase.firstRound
        ? 'Qualify · Show Combinations'
        : 'Complete Round 2 · Finish Deal';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: MarriageTheme.modalPanelDecoration,
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.style,
                color: MarriageColors.brightGold,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(title, style: MarriageTextStyles.modalTitle),
              const Spacer(),
              const SizedBox(width: 8),
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(
                  Icons.close,
                  color: MarriageColors.champagneGold,
                  size: 18,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _slots.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    _buildSlotCard(i),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _availableCards.length,
              separatorBuilder: (_, _) => const SizedBox(width: 4),
              itemBuilder: (_, index) {
                final card = _availableCards[index];
                return PlayingCardWidget(
                  card: MarriageCardDisplayHelper.toViewModel(
                    card,
                    visibleMaal: widget.visibleMaal,
                  ),
                  width: 42,
                  badge: MarriageCardDisplayHelper.badgeForCard(
                    card,
                    visibleMaal: widget.visibleMaal,
                  ),
                  onTap: () => _addCardToFirstOpenSlot(card),
                );
              },
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: MarriageColors.errorRed.withAlpha(40),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: MarriageColors.errorRed.withAlpha(150),
                ),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  color: MarriageColors.murderedRed,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: _autoFill,
                icon: const Icon(
                  Icons.auto_awesome,
                  size: 15,
                  color: MarriageColors.brightGold,
                ),
                label: const Text(
                  'Auto Fill',
                  style: TextStyle(color: MarriageColors.champagneGold),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => setState(() {
                  _initSlots();
                  _notifyDraftChanged();
                }),
                icon: const Icon(
                  Icons.clear_all,
                  size: 15,
                  color: Colors.white70,
                ),
                label: const Text(
                  'Clear',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(width: 12),
              GoldButton(
                label: widget.phase == MarriagePhase.firstRound
                    ? 'Submit Show'
                    : 'Finish Deal',
                icon: Icons.check_circle_outline,
                compact: true,
                onTap: _submit,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCard(int index) {
    final cards = _slots[index];
    final classified = cards.isEmpty
        ? null
        : widget.combinationHelper.classifyCombination(
            cards,
            phase: widget.phase,
          );
    final isValid = classified != null;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(120),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isValid
              ? MarriageColors.validGreen
              : MarriageColors.metallicGold.withAlpha(100),
          width: isValid ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            classified != null
                ? MarriageCardDisplayHelper.combinationTypeLabel(
                    classified.type,
                  )
                : 'Group ${index + 1}',
            style: TextStyle(
              color: isValid
                  ? MarriageColors.validGreenBright
                  : MarriageColors.champagneGold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final card in cards)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PlayingCardWidget(
                        card: MarriageCardDisplayHelper.toViewModel(
                          card,
                          visibleMaal: widget.visibleMaal,
                        ),
                        width: 36,
                        onTap: () => _removeCardFromSlot(index, card.id),
                      ),
                      Positioned(
                        right: -4,
                        top: -4,
                        child: GestureDetector(
                          onTap: () => _removeCardFromSlot(index, card.id),
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: MarriageColors.errorRed,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (cards.length < (_dubleeMode ? 2 : 3))
                for (var e = cards.length; e < (_dubleeMode ? 2 : 3); e++)
                  Container(
                    width: 36,
                    height: 36 * 1.42,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Colors.white24),
                      color: Colors.white.withAlpha(10),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 14,
                      color: Colors.white38,
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
