import 'package:material_ui/material_ui.dart';

import '../../theme/marriage_colors.dart';

/// Luxury gold-gradient action button used in Marriage modals and action bars.
class GoldButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool compact;

  const GoldButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(compact ? 10 : 12),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 16,
              vertical: compact ? 3 : 3,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFE14D),
                  MarriageColors.metallicGold,
                  Color(0xFFB8960C),
                  MarriageColors.deepGold,
                ],
              ),
              borderRadius: BorderRadius.circular(compact ? 10 : 12),
              boxShadow: [
                BoxShadow(
                  color: MarriageColors.goldGlow.withAlpha(90),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: compact ? 13 : 14,
                    color: MarriageColors.royalBlack,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: MarriageColors.royalBlack,
                    fontSize: compact ? 10 : 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
