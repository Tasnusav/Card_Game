import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CurrencyDisplay extends StatelessWidget {
  final int coins;
  final int diamonds;
  final VoidCallback? onSettingsTap;

  const CurrencyDisplay({
    super.key,
    required this.coins,
    required this.diamonds,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CurrencyBadge(
          icon: Icons.monetization_on,
          iconColor: AppTheme.brightGold,
          value: _formatNumber(coins),
          gradientColors: const [Color(0xFF1A3A20), Color(0xFF0A1A0F)],
        ),
        const SizedBox(width: 8),
        _CurrencyBadge(
          icon: Icons.diamond,
          iconColor: AppTheme.diamondBlue,
          value: _formatNumber(diamonds),
          gradientColors: const [Color(0xFF0E1E2E), Color(0xFF050D18)],
        ),
        const SizedBox(width: 10),
        _SettingsButton(onTap: onSettingsTap),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      final formatted = number.toString();
      final result = StringBuffer();
      for (int i = 0; i < formatted.length; i++) {
        if (i > 0 && (formatted.length - i) % 3 == 0) {
          result.write(',');
        }
        result.write(formatted[i]);
      }
      return result.toString();
    }
    return number.toString();
  }
}

class _CurrencyBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final List<Color> gradientColors;

  const _CurrencyBadge({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.metallicGold.withAlpha(120),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.metallicGold.withAlpha(40),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 5),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.champagneGold,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _SettingsButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A3A20), Color(0xFF0A1A0F)],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppTheme.metallicGold.withAlpha(150),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.metallicGold.withAlpha(50),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: const Icon(
          Icons.settings,
          color: AppTheme.metallicGold,
          size: 20,
        ),
      ),
    );
  }
}
