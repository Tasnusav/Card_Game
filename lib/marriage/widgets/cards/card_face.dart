import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/marriage_card_view_model.dart';
import '../../theme/marriage_colors.dart';

/// Renders the front face of a playing card (standard, Joker, Superman, or Man Card).
class CardFaceWidget extends StatelessWidget {
  final MarriageCardViewModel card;
  final double width;

  const CardFaceWidget({super.key, required this.card, required this.width});

  @override
  Widget build(BuildContext context) {
    if (card.isSuperman) {
      return _supermanFace();
    }
    // if (card.isManCard) {
    //   return _manCardFace();
    // }
    return _standardOrJokerFace();
  }

  Widget _standardOrJokerFace() {
    final ink = card.isJoker
        ? MarriageColors.jokerInk
        : (card.isRed
              ? MarriageColors.redSuitInk
              : MarriageColors.blackSuitInk);

    Widget corner() => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          card.rank,
          style: TextStyle(
            color: ink,
            fontSize: width * 0.30,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        ),
        SizedBox(height: width * 0.06),
        Text(
          card.isJoker ? '★' : card.suit,
          style: TextStyle(color: ink, fontSize: width * 0.2, height: 1.0),
        ),
      ],
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: MarriageColors.ivoryCardGradient,
      ),
      child: Stack(
        children: [
          Positioned(left: width * 0.07, top: width * 0.05, child: corner()),
          Positioned(
            right: width * 0.07,
            bottom: width * 0.05,
            child: Transform.rotate(angle: math.pi, child: corner()),
          ),
          Center(
            child: card.isJoker
                ? RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      'JOKER',
                      style: TextStyle(
                        color: ink,
                        fontSize: width * 0.2,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : Text(
                    card.suit,
                    style: TextStyle(
                      color: ink.withAlpha(235),
                      fontSize: width * 0.54,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _supermanFace() {
    return Container(
      decoration: const BoxDecoration(
        gradient: MarriageColors.supermanCardGradient,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: EdgeInsets.all(width * 0.05),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(width * 0.08),
                border: Border.all(
                  color: const Color.fromARGB(159, 199, 197, 191),
                  width: 1,
                ),
              ),
            ),
          ),
          Positioned(
            left: width * 0.07,
            top: width * 0.05,
            child: _supermanCorner(),
          ),
          Positioned(
            right: width * 0.07,
            bottom: width * 0.05,
            child: Transform.rotate(angle: math.pi, child: _supermanCorner()),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: width * 0.44,
                  height: width * 0.44,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 224, 224, 224),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: MarriageColors.brightGold,
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: MarriageColors.goldGlowBright.withAlpha(140),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'S',
                    style: TextStyle(
                      color: MarriageColors.brightGold,
                      fontSize: width * 0.30,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                SizedBox(height: width * 0.04),
                Text(
                  'SUPERMAN',
                  style: TextStyle(
                    color: MarriageColors.brightGold,
                    fontSize: width * 0.13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _supermanCorner() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'SM',
          style: TextStyle(
            color: MarriageColors.brightGold,
            fontSize: width * 0.28,
            fontWeight: FontWeight.w900,
            height: 1.0,
          ),
        ),
        Text(
          '★',
          style: TextStyle(
            color: MarriageColors.supermanRed,
            fontSize: width * 0.24,
            height: 1.0,
          ),
        ),
      ],
    );
  }

  // Widget _manCardFace() {
  //   return Container(
  //     decoration: const BoxDecoration(
  //       gradient: MarriageColors.maalCardGradient,
  //     ),
  //     child: Stack(
  //       children: [
  //         Positioned.fill(
  //           child: Container(
  //             margin: EdgeInsets.all(width * 0.05),
  //             decoration: BoxDecoration(
  //               borderRadius: BorderRadius.circular(width * 0.08),
  //               border: Border.all(
  //                 color: MarriageColors.brightGold.withAlpha(180),
  //                 width: 1,
  //               ),
  //             ),
  //           ),
  //         ),
  //         Positioned(
  //           left: width * 0.07,
  //           top: width * 0.05,
  //           child: _manCardCorner(),
  //         ),
  //         Positioned(
  //           right: width * 0.07,
  //           bottom: width * 0.05,
  //           child: Transform.rotate(angle: math.pi, child: _manCardCorner()),
  //         ),
  //         Center(
  //           // child: Column(
  //           //   mainAxisSize: MainAxisSize.min,
  //           //   children: [
  //           //     Container(
  //           //       width: width * 0.44,
  //           //       height: width * 0.44,
  //           //       decoration: BoxDecoration(
  //           //         // color: const Color(0xFF0F3E22),
  //           //         shape: BoxShape.circle,
  //           //         border: Border.all(
  //           //           color: const Color.fromARGB(255, 87, 77, 18),
  //           //           width: 1.8,
  //           //         ),
  //           //         boxShadow: [
  //           //           BoxShadow(
  //           //             color: MarriageColors.brightGold.withAlpha(120),
  //           //             blurRadius: 8,
  //           //           ),
  //           //         ],
  //           //       ),
  //           //       alignment: Alignment.center,
  //           //       child: Icon(
  //           //         Icons.theater_comedy,
  //           //         color: MarriageColors.brightGold,
  //           //         size: width * 0.28,
  //           //       ),
  //           //     ),
  //           //     SizedBox(height: width * 0.04),
  //           //     Text(
  //           //       'MAN CARD',
  //           //       style: TextStyle(
  //           //         color: MarriageColors.brightGold,
  //           //         fontSize: width * 0.12,
  //           //         fontWeight: FontWeight.w900,
  //           //         letterSpacing: 0.9,
  //           //       ),
  //           //     ),
  //           //   ],
  //           // ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _manCardCorner() {
  //   return Column(
  //     mainAxisSize: MainAxisSize.min,
  //     children: [
  //       Text(
  //         card.rank,
  //         style: TextStyle(
  //           color: MarriageColors.brightGold,
  //           fontSize: width * (card.rank.length > 1 ? 0.25 : 0.28),
  //           fontWeight: FontWeight.w900,
  //           height: 1.0,
  //         ),
  //       ),
  //       Text(
  //         card.suit,
  //         style: TextStyle(
  //           color: MarriageColors.brightGold,
  //           fontSize: width * 0.24,
  //           height: 1.0,
  //         ),
  //       ),
  //     ],
  //   );
  // }
}
