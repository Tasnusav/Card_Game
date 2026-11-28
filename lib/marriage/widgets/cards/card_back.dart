import 'package:material_ui/material_ui.dart';

import '../../theme/marriage_colors.dart';

/// Custom painter for the luxury emerald-and-gold crosshatch card back.
class CardBackPainter extends CustomPainter {
  const CardBackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = MarriageColors.metallicGold.withAlpha(120)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final inset = size.width * 0.1;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.06)),
      gold,
    );

    canvas.save();
    canvas.clipRect(rect);
    final step = size.width * 0.22;
    final thin = Paint()
      ..color = MarriageColors.metallicGold.withAlpha(55)
      ..strokeWidth = 0.8;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), thin);
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), thin);
    }
    canvas.restore();

    final center = size.center(Offset.zero);
    final d = size.width * 0.16;
    final path = Path()
      ..moveTo(center.dx, center.dy - d * 1.3)
      ..lineTo(center.dx + d, center.dy)
      ..lineTo(center.dx, center.dy + d * 1.3)
      ..lineTo(center.dx - d, center.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = MarriageColors.metallicGold.withAlpha(210),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Renders the back of a playing card at the given [width] and [height].
class CardBackWidget extends StatelessWidget {
  final double width;
  final double height;

  const CardBackWidget({super.key, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: MarriageColors.cardBackGradient,
      ),
      child: CustomPaint(
        painter: const CardBackPainter(),
        size: Size(width, height),
      ),
    );
  }
}
