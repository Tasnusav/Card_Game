import 'package:material_ui/material_ui.dart';

import '../../../core/games/implementations/marriage/enums/marriage_phase.dart';
import '../../../core/games/implementations/marriage/enums/marriage_qualification_route.dart';
import '../../theme/marriage_colors.dart';
import '../../theme/marriage_text_styles.dart';

/// Compact counter pill for hand metrics (e.g., DUB, SEQ, PHASE).
class HandCounterBadge extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final VoidCallback? onTap;

  const HandCounterBadge({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(110), blurRadius: 3),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: MarriageTextStyles.counterLabel),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(75),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$count', style: MarriageTextStyles.counterValue),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays the player's current Round 1 / Round 2 qualification status.
class QualificationStatusWidget extends StatelessWidget {
  final MarriagePhase phase;
  final MarriageQualificationRoute? route;
  final bool hasSeenMaal;

  const QualificationStatusWidget({
    super.key,
    required this.phase,
    required this.route,
    required this.hasSeenMaal,
  });

  @override
  Widget build(BuildContext context) {
    final isRound2 = phase == MarriagePhase.secondRound;
    final label = isRound2
        ? (route == MarriageQualificationRoute.dublees
              ? 'R2 · 7 Dublees'
              : 'R2 · Qualified')
        : 'Round 1';
    final color = isRound2
        ? MarriageColors.validGreen
        : MarriageColors.metallicGold;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withAlpha(35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(180), width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRound2 ? Icons.verified : Icons.flag_outlined,
            size: 11,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (hasSeenMaal) ...[
            const SizedBox(width: 5),
            const Icon(
              Icons.visibility,
              size: 11,
              color: MarriageColors.brightGold,
            ),
          ],
        ],
      ),
    );
  }
}
