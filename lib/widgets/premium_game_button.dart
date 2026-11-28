import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PremiumGameButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? iconColor;

  const PremiumGameButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.iconColor,
  });

  @override
  State<PremiumGameButton> createState() => _PremiumGameButtonState();
}

class _PremiumGameButtonState extends State<PremiumGameButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
    _pressController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    _pressController.reverse();
    widget.onTap?.call();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (_, child) =>
            Transform.scale(scale: _scaleAnim.value, child: child),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isPressed
                  ? [const Color(0xFF1A4A28), const Color(0xFF0A2318)]
                  : [const Color(0xFF0F3524), const Color(0xFF07180E)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isPressed
                  ? AppTheme.brightGold.withAlpha(200)
                  : AppTheme.metallicGold.withAlpha(120),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.metallicGold.withAlpha(_isPressed ? 60 : 30),
                blurRadius: _isPressed ? 16 : 8,
                spreadRadius: _isPressed ? 2 : 1,
              ),
              const BoxShadow(
                color: Color(0xAA000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.metallicGold.withAlpha(40),
                      AppTheme.metallicGold.withAlpha(10),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.metallicGold.withAlpha(80),
                    width: 1.0,
                  ),
                ),
                child: Icon(
                  widget.icon,
                  color: widget.iconColor ?? AppTheme.metallicGold,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.champagneGold,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
