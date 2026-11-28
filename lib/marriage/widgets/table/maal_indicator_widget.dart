import 'package:material_ui/material_ui.dart';

import '../../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../../theme/marriage_colors.dart';
import '../../utils/marriage_card_display_helper.dart';
import '../cards/playing_card.dart';

/// Displays the Tiplu Maal card when visible to the current human player,
/// or a face-down card back while Maal remains hidden.
class MaalIndicatorWidget extends StatelessWidget {
  final MarriageMaal? visibleMaal;

  const MaalIndicatorWidget({super.key, required this.visibleMaal});

  @override
  Widget build(BuildContext context) {
    final tipluVm = visibleMaal != null
        ? MarriageCardDisplayHelper.tipluToViewModel(visibleMaal!)
        : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'TIPLU',
              style: TextStyle(
                color: MarriageColors.metallicGold,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
            Text(
              visibleMaal == null ? 'Hidden' : 'Revealed',
              style: TextStyle(
                color: visibleMaal == null
                    ? Colors.white54
                    : MarriageColors.validGreenBright,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(width: 6),
        FlipCardSlot(card: tipluVm, width: 32),
      ],
    );
  }
}
