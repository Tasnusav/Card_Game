import 'package:material_ui/material_ui.dart';

import '../../theme/marriage_colors.dart';

/// Player avatar circle with turn glow, dealer badge, and thinking indicator.
class PlayerAvatarWidget extends StatefulWidget {
  final String name;
  final bool isCurrentTurn;
  final bool isThinking;
  final bool isResigned;
  final bool isDealer;

  const PlayerAvatarWidget({
    super.key,
    required this.name,
    this.isCurrentTurn = false,
    this.isThinking = false,
    this.isResigned = false,
    this.isDealer = false,
  });

  @override
  State<PlayerAvatarWidget> createState() => _PlayerAvatarWidgetState();
}

class _PlayerAvatarWidgetState extends State<PlayerAvatarWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _thinkingController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _thinkingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.name.isEmpty ? '?' : widget.name[0].toUpperCase();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isResigned
                    ? Colors.grey.shade900
                    : MarriageColors.darkEmerald,
                border: Border.all(
                  color: widget.isResigned
                      ? Colors.white24
                      : widget.isCurrentTurn
                      ? MarriageColors.brightGold
                      : MarriageColors.metallicGold.withAlpha(140),
                  width: widget.isCurrentTurn ? 2.2 : 1.2,
                ),
                boxShadow: widget.isCurrentTurn && !widget.isResigned
                    ? [
                        const BoxShadow(
                          color: MarriageColors.goldGlowBright,
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: TextStyle(
                  color: widget.isResigned
                      ? Colors.white38
                      : widget.isCurrentTurn
                      ? MarriageColors.brightGold
                      : MarriageColors.warmIvory,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (widget.isDealer)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: MarriageColors.brightGold,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: MarriageColors.royalBlack,
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'D',
                    style: TextStyle(
                      color: MarriageColors.royalBlack,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: widget.isThinking
              ? Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: AnimatedBuilder(
                    animation: _thinkingController,
                    builder: (_, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        final alpha =
                            ((_thinkingController.value + i * 0.33) %
                                        1.0 *
                                        200 +
                                    55)
                                .round()
                                .clamp(55, 255);
                        return Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MarriageColors.brightGold.withAlpha(alpha),
                          ),
                        );
                      }),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
