import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/marriage_card_view_model.dart';
import '../../theme/marriage_colors.dart';
import 'card_back.dart';
import 'card_face.dart';

/// Reusable playing card widget supporting face-up, face-down, selected,
/// highlighted, disabled/dimmed, and Maal badge states.
class PlayingCardWidget extends StatelessWidget {
  final MarriageCardViewModel? card;
  final double width;
  final bool selected;
  final bool highlighted;
  final bool dimmed;
  final bool disabled;
  final CardBadge? badge;
  final VoidCallback? onTap;

  const PlayingCardWidget({
    super.key,
    required this.card,
    this.width = 60,
    this.selected = false,
    this.highlighted = false,
    this.dimmed = false,
    this.disabled = false,
    this.badge,
    this.onTap,
  });

  double get height => width * 1.6;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(width * 0.12);
    final isSpecial = (card?.isSuperman ?? false) || (card?.isManCard ?? false);
    // final borderColor = selected
    //     ? MarriageColors.brightGold
    //     : highlighted
    //     ? MarriageColors.metallicGold
    //     : (card == null
    //           ? MarriageColors.metallicGold.withAlpha(170)
    //           : (card!.isSuperman
    //                 ? MarriageColors.brightGold
    //                 : (card!.isManCard
    //                       ? const Color.fromARGB(255, 181, 209, 199)
    //                       : const Color(0xFFBFB38A))
    //                       ));

    Widget body = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        // border: Border.all(
        //   color: borderColor,
        //   width: (selected || highlighted || isSpecial) ? 2 : 1,
        // ),
        boxShadow: [
          if (selected || highlighted || isSpecial)
            BoxShadow(
              color: (card?.isSuperman ?? false)
                  ? MarriageColors.supermanBlue.withAlpha(160)
                  : (card?.isManCard ?? false)
                  ? MarriageColors.manCardGreen.withAlpha(160)
                  : MarriageColors.goldGlowBright,
              blurRadius: selected ? 14 : 9,
              spreadRadius: 1,
            ),
          BoxShadow(
            color: Colors.black.withAlpha(110),
            blurRadius: 4,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: card == null
            ? CardBackWidget(width: width, height: height)
            : CardFaceWidget(card: card!, width: width),
      ),
    );

    body = Stack(
      clipBehavior: Clip.none,
      children: [
        body,
        if (badge != null)
          Positioned(
            left: width * 0.3,
            bottom: width * 0.07,
            child: Container(
              width: width * 0.34,
              height: width * 0.34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badge!.color,
                shape: BoxShape.circle,
                border: Border.all(color: MarriageColors.royalBlack, width: 1),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(1.5),
                  child: Text(
                    badge!.text,
                    style: TextStyle(
                      color: MarriageColors.royalBlack,
                      fontSize: width * 0.17,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (dimmed || disabled) {
      body = Opacity(opacity: 0.45, child: body);
    }

    if (onTap != null && !disabled) {
      body = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: body,
      );
    }
    return body;
  }
}

/// 3D flip slot for revealing the Tiplu Maal card.
class FlipCardSlot extends StatelessWidget {
  final MarriageCardViewModel? card;
  final double width;

  const FlipCardSlot({super.key, required this.card, this.width = 34});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      transitionBuilder: (child, anim) {
        final flip = Tween(begin: math.pi, end: 0.0).animate(anim);
        return AnimatedBuilder(
          animation: flip,
          builder: (_, c) {
            final t = flip.value;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.002)
                ..rotateY(t),
              child: t > math.pi / 2 ? const SizedBox.shrink() : c,
            );
          },
          child: child,
        );
      },
      child: card == null
          ? SizedBox(
              key: const ValueKey('back'),
              child: PlayingCardWidget(card: null, width: width),
            )
          : SizedBox(
              key: ValueKey('face_${card!.id}'),
              child: PlayingCardWidget(
                card: card,
                width: width,
                highlighted: true,
              ),
            ),
    );
  }
}
