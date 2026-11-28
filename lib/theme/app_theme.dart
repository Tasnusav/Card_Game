import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color deepEmerald = Color(0xFF0A2318);
  static const Color darkEmerald = Color(0xFF0D2B1E);
  static const Color midEmerald = Color(0xFF0F3524);
  static const Color royalBlack = Color(0xFF050D09);
  static const Color surfaceBlack = Color(0xFF0C1A12);
  static const Color metallicGold = Color(0xFFD4AF37);
  static const Color brightGold = Color(0xFFFFD700);
  static const Color champagneGold = Color(0xFFF7E7CE);
  static const Color deepGold = Color(0xFF8B6914);
  static const Color warmIvory = Color(0xFFFFFDF0);
  static const Color diamondBlue = Color(0xFFB8E0FF);
  static const Color iceBlue = Color(0xFFE8F4FD);
  static const Color goldGlow = Color(0x40D4AF37);
  static const Color goldGlowBright = Color(0x60FFD700);

  static LinearGradient get backgroundGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF050D09),
      Color(0xFF0A2318),
      Color(0xFF0C2A1A),
      Color(0xFF050F0A),
    ],
    stops: [0.0, 0.3, 0.7, 1.0],
  );

  static LinearGradient get goldGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFD700),
      Color(0xFFD4AF37),
      Color(0xFFF5C842),
      Color(0xFFB8960C),
      Color(0xFFD4AF37),
    ],
    stops: [0.0, 0.25, 0.5, 0.75, 1.0],
  );

  static LinearGradient get goldButtonGradient => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFE14D),
      Color(0xFFD4AF37),
      Color(0xFFB8960C),
      Color(0xFF8B6914),
    ],
  );

  static LinearGradient get darkSurfaceGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F2D1C), Color(0xFF0A1E12), Color(0xFF050D09)],
  );

  static LinearGradient get marriageButtonGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1A4A28),
      Color(0xFF0D2B1A),
      Color(0xFF050D09),
      Color(0xFF0D2B1A),
      Color(0xFF1A4A28),
    ],
    stops: [0.0, 0.25, 0.5, 0.75, 1.0],
  );

  static BoxDecoration get luxurySurface => BoxDecoration(
    gradient: darkSurfaceGradient,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: metallicGold.withAlpha(100), width: 1.0),
    boxShadow: [
      BoxShadow(
        color: metallicGold.withAlpha(30),
        blurRadius: 20,
        spreadRadius: 2,
      ),
      BoxShadow(
        color: royalBlack.withAlpha(200),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static ThemeData get theme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: deepEmerald,
    colorScheme: const ColorScheme.dark(
      primary: metallicGold,
      secondary: champagneGold,
      surface: surfaceBlack,
    ),
    fontFamily: 'Georgia',
  );
}
