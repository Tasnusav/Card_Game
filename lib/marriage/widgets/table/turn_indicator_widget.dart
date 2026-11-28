import 'package:material_ui/material_ui.dart';

import '../../theme/marriage_colors.dart';
import '../../theme/marriage_text_styles.dart';

/// Displays the current turn / stage instruction in the top HUD.
class TurnIndicatorWidget extends StatelessWidget {
  final String statusText;
  final bool isBusy;

  const TurnIndicatorWidget({
    super.key,
    required this.statusText,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(110),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: MarriageColors.metallicGold.withAlpha(90),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              statusText,
              style: MarriageTextStyles.hudStatus,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isBusy) ...[
            const SizedBox(width: 8),
            const SizedBox(
              width: 11,
              height: 11,
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                color: MarriageColors.brightGold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
