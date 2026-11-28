import 'package:material_ui/material_ui.dart';

import '../../models/marriage_player_view_model.dart';
import '../../theme/marriage_text_styles.dart';
import '../combinations/combination_group_widget.dart';
import 'player_avatar_widget.dart';
import 'player_status_widget.dart';

/// Opponent seat widget rendered on the table felt.
class SeatView extends StatelessWidget {
  final MarriagePlayerViewModel player;

  const SeatView({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final shown = player.allShownCombinations;
    final identity = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerAvatarWidget(
          name: player.name,
          isCurrentTurn: player.isCurrentTurn,
          isThinking: player.isThinking,
          isResigned: player.hasResigned,
          isDealer: player.isDealer,
        ),
        const SizedBox(height: 3),
        SizedBox(
          width: 82,
          child: Text(
            player.name,
            textAlign: TextAlign.center,
            style: MarriageTextStyles.seatName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 2),
        PlayerStatusWidget(player: player),
      ],
    );
    final shownCards = shown.isEmpty
        ? const SizedBox.shrink()
        : ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 112, maxHeight: 96),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // const Text(
                  //   'SET ADDED',
                  //   style: TextStyle(
                  //     color: Color(0xFFE5C35B),
                  //     fontSize: 7,
                  //     fontWeight: FontWeight.w900,
                  //     letterSpacing: 0.6,
                  //   ),
                  // ),
                  CompactCombinationView(combinations: shown),
                ],
              ),
            ),
          );

    return Opacity(
      opacity: player.hasResigned ? 0.55 : 1.0,
      child: player.isBot && shown.isNotEmpty
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [identity, const SizedBox(width: 5), shownCards],
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                identity,
                if (shown.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  shownCards,
                ],
              ],
            ),
    );
  }
}
