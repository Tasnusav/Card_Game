import 'package:material_ui/material_ui.dart';

import '../../models/marriage_player_view_model.dart';
import '../players/player_widget.dart';

/// Renders the Marriage felt table background, opponent seats,
/// center draw/discard piles, top HUD, and bottom player hand area.
class MarriageGameTable extends StatelessWidget {
  final List<MarriagePlayerViewModel> opponents;
  final Widget center;
  final Widget topHud;
  final Widget bottomHand;

  const MarriageGameTable({
    super.key,
    required this.opponents,
    required this.center,
    required this.topHud,
    required this.bottomHand,
  });

  /// Normalized (x, y) seat positions on the felt area.

static List<Offset> seatSlots(int n) {
  switch (n) {
    case 1:
      return const [Offset(0.44, 0.07)]; // was (0.50, 0.02)
    case 2:
      return const [Offset(0.0, 0.42), Offset(1.0, 0.42)];
    case 3:
      return const [
        Offset(0.0, 0.45),
        Offset(0.44, 0.10), // was (0.50, 0.02), the top player
        Offset(1.0, 0.45),
      ];
    default:
      return const [
        Offset(0.0, 0.45),
        Offset(0.30, 0.02),
        Offset(0.70, 0.02),
        Offset(1.0, 0.45),
      ];
  }
}

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final felt = Rect.fromLTRB(w * 0.115, h * 0.17, w * 0.885, h * 0.83);
        final slots = seatSlots(opponents.length);
        // final seatWidth = (w * 0.34).clamp(118.0, 164.0).toDouble();

        final baseSeatWidth = (w * 0.34).clamp(118.0, 164.0).toDouble();
        final wideSeatWidth = (w * 0.40).clamp(210.0, 240.0).toDouble();
        final seatHeight = 86.0;

        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'lib/assets/images/marriage_table.png',
              fit: BoxFit.cover,
              width: w,
              height: h,
              errorBuilder: (_, _, _) => Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Color(0xFF145233), Color(0xFF071D12)],
                    radius: 0.9,
                  ),
                ),
              ),
            ),
            for (int i = 0; i < opponents.length && i < slots.length; i++)
              Builder(
                builder: (context) {
                  final opp = opponents[i];
                  final seatWidth =
                      (opp.isBot && opp.allShownCombinations.isNotEmpty)
                      ? wideSeatWidth
                      : baseSeatWidth;
                  return Positioned(
                    left: (felt.left + felt.width * slots[i].dx - seatWidth / 2)
                        .clamp(0.0, w - seatWidth)
                        .toDouble(),
                    top: (felt.top + felt.height * slots[i].dy - seatHeight / 2)
                        .clamp(0.0, h - seatHeight - 126)
                        .toDouble(),
                    width: seatWidth,
                    child: Center(child: SeatView(player: opp)),
                  );
                },
              ),
            // Positioned(
            //   left: (felt.left + felt.width * slots[i].dx - seatWidth / 2)
            //       .clamp(0.0, w - seatWidth)
            //       .toDouble(),
            //   top: (felt.top + felt.height * slots[i].dy - seatHeight / 2)
            //       .clamp(0.0, h - seatHeight - 126)
            //       .toDouble(),
            //   width: seatWidth,
            //   child: Center(child: SeatView(player: opponents[i])),
            // ),

            Positioned.fromRect(
              rect: felt,
              child: Align(alignment: const Alignment(0, 0.08), child: center),
            ),
            Align(alignment: Alignment.topCenter, child: topHud),
            Align(alignment: Alignment.bottomCenter, child: bottomHand),
          ],
        );
      },
    );
  }
}
