import 'package:material_ui/material_ui.dart';

import '../../theme/marriage_theme.dart';
import 'gold_button.dart';

/// Compact bottom action controls for the active human turn.
class GameActionPanel extends StatelessWidget {
  final bool canDiscard;
  final bool canFinish;
  final VoidCallback? onDiscard;
  final VoidCallback? onFinish;

  const GameActionPanel({
    super.key,
    this.canDiscard = false,
    this.canFinish = false,
    this.onDiscard,
    this.onFinish,
  });

  bool get isVisible => canDiscard || canFinish;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isVisible ? 1 : 0,
      duration: const Duration(milliseconds: 180),
      child: IgnorePointer(
        ignoring: !isVisible,
        child: Container(
          // padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: MarriageTheme.actionBarDecoration,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canDiscard)
                GoldButton(
                  label: 'Discard',
                  icon: Icons.upload_rounded,
                  compact: true,
                  onTap: onDiscard,
                ),
              if (canDiscard && canFinish) const SizedBox(width: 6),
              if (canFinish)
                GoldButton(
                  label: 'Finish',
                  icon: Icons.emoji_events,
                  compact: true,
                  onTap: onFinish,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
