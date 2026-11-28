import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/currency_display.dart';
import '../widgets/settings_dialog.dart';
import '../widgets/premium_game_button.dart';

import 'package:go_router/go_router.dart';

import '../router/app_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _glowController;
  late AnimationController _floatController;
  late AnimationController _bgController;

  late Animation<double> _topBarSlide;
  late Animation<double> _topBarFade;
  late Animation<double> _marriageFade;
  late Animation<double> _marriageScale;
  late Animation<double> _buttonsSlide;
  late Animation<double> _buttonsFade;
  late Animation<double> _glowAnim;
  late Animation<double> _floatAnim;
  late Animation<double> _bgRotate;

  final int _coins = 125000;
  final int _diamonds = 2500;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    _topBarSlide = Tween<double>(begin: -60, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    _topBarFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );
    _marriageFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
      ),
    );
    _marriageScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack),
      ),
    );
    _buttonsSlide = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );
    _buttonsFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );
    _glowAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    _floatAnim = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _bgRotate = Tween<double>(
      begin: 0,
      end: math.pi * 2,
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.linear));

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _glowController.dispose();
    _floatController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  void _openSettings() {
    SettingsDialog.show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.royalBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _LuxuryBackground(rotateAnim: _bgRotate),
          SafeArea(
            child: OrientationBuilder(
              builder: (context, orientation) {
                if (orientation == Orientation.landscape) {
                  return _buildLandscapeLayout();
                }
                return _buildPortraitLayout();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _entranceController,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, _topBarSlide.value),
            child: Opacity(opacity: _topBarFade.value, child: child),
          ),
          child: _TopBar(
            coins: _coins,
            diamonds: _diamonds,
            onSettingsTap: _openSettings,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: AnimatedBuilder(
                    animation: _entranceController,
                    builder: (_, child) => FadeTransition(
                      opacity: _marriageFade,
                      child: ScaleTransition(
                        scale: _marriageScale,
                        child: child,
                      ),
                    ),
                    child: _MarriageButton(
                      glowAnim: _glowAnim,
                      floatAnim: _floatAnim,
                      onTap: () => _onMarriageTap(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 7,
                  child: AnimatedBuilder(
                    animation: _entranceController,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(_buttonsSlide.value, 0),
                      child: Opacity(opacity: _buttonsFade.value, child: child),
                    ),
                    child: _SecondaryButtonsGrid(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPortraitLayout() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _entranceController,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, _topBarSlide.value),
            child: Opacity(opacity: _topBarFade.value, child: child),
          ),
          child: _TopBar(
            coins: _coins,
            diamonds: _diamonds,
            onSettingsTap: _openSettings,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                Expanded(
                  flex: 5,
                  child: AnimatedBuilder(
                    animation: _entranceController,
                    builder: (_, child) => FadeTransition(
                      opacity: _marriageFade,
                      child: ScaleTransition(
                        scale: _marriageScale,
                        child: child,
                      ),
                    ),
                    child: _MarriageButton(
                      glowAnim: _glowAnim,
                      floatAnim: _floatAnim,
                      onTap: () => _onMarriageTap(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  flex: 3,
                  child: AnimatedBuilder(
                    animation: _entranceController,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _buttonsSlide.value),
                      child: Opacity(opacity: _buttonsFade.value, child: child),
                    ),
                    child: _SecondaryButtonsGrid(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _onMarriageTap() {
    context.goNamed(
      AppRoutes.marriageName,
      extra: <String, dynamic>{'playerCount': 4, 'playerName': 'You'},
    );
  }
}

class _TopBar extends StatelessWidget {
  final int coins;
  final int diamonds;
  final VoidCallback? onSettingsTap;

  const _TopBar({
    required this.coins,
    required this.diamonds,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (bounds) =>
                AppTheme.goldGradient.createShader(bounds),
            child: const Text(
              'MARRIAGE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 4.0,
              ),
            ),
          ),
          const Spacer(),
          CurrencyDisplay(
            coins: coins,
            diamonds: diamonds,
            onSettingsTap: onSettingsTap,
          ),
        ],
      ),
    );
  }
}

class _MarriageButton extends StatefulWidget {
  final Animation<double> glowAnim;
  final Animation<double> floatAnim;
  final VoidCallback? onTap;

  const _MarriageButton({
    required this.glowAnim,
    required this.floatAnim,
    this.onTap,
  });

  @override
  State<_MarriageButton> createState() => _MarriageButtonState();
}

class _MarriageButtonState extends State<_MarriageButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _pressScale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) {
        _pressController.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          widget.glowAnim,
          widget.floatAnim,
          _pressScale,
        ]),
        builder: (_, child) {
          return Transform.translate(
            offset: Offset(0, widget.floatAnim.value),
            child: Transform.scale(
              scale: _pressScale.value,
              child: _buildButtonContent(context),
            ),
          );
        },
      ),
    );
  }

  Widget _buildButtonContent(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.glowAnim,
      builder: (_, child) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A4A28),
                Color(0xFF0D2B1A),
                Color(0xFF050D09),
                Color(0xFF0D2B1A),
                Color(0xFF1A4A28),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppTheme.metallicGold.withAlpha(
                (180 * widget.glowAnim.value).toInt(),
              ),
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.brightGold.withAlpha(
                  (100 * widget.glowAnim.value).toInt(),
                ),
                blurRadius: 30 * widget.glowAnim.value,
                spreadRadius: 4 * widget.glowAnim.value,
              ),
              BoxShadow(
                color: AppTheme.deepEmerald.withAlpha(200),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        );
      },
      child: _buildInnerContent(),
    );
  }

  Widget _buildInnerContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _CardSuitsRow(),
          const SizedBox(height: 10),
          _MarriageEmblem(),
          const SizedBox(height: 10),
          _CardSuitsRow(reversed: true),
          const SizedBox(height: 14),
          _PlayNowBadge(),
        ],
      ),
    );
  }
}

class _CardSuitsRow extends StatelessWidget {
  final bool reversed;
  const _CardSuitsRow({this.reversed = false});

  @override
  Widget build(BuildContext context) {
    final suits = reversed ? ['♦', '♥', '♠', '♣'] : ['♣', '♠', '♥', '♦'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: suits.map((s) {
        final isRed = s == '♥' || s == '♦';
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            s,
            style: TextStyle(
              fontSize: 20,
              color: isRed
                  ? const Color(0xFFCC3333).withAlpha(180)
                  : AppTheme.metallicGold.withAlpha(180),
              shadows: [
                Shadow(
                  color: (isRed ? Colors.red : AppTheme.metallicGold).withAlpha(
                    100,
                  ),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MarriageEmblem extends StatelessWidget {
  const _MarriageEmblem();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _GoldDivider(),
            const SizedBox(width: 10),
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppTheme.goldGradient.createShader(bounds),
              child: const Text(
                'M',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                  fontFamily: 'serif',
                ),
              ),
            ),
            const SizedBox(width: 10),
            _GoldDivider(),
          ],
        ),
        ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.goldGradient.createShader(bounds),
          child: const Text(
            'MARRIAGE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: 10,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'THE ROYAL CARD GAME',
          style: TextStyle(
            color: AppTheme.champagneGold,
            fontSize: 11,
            fontWeight: FontWeight.w400,
            letterSpacing: 4,
          ),
        ),
      ],
    );
  }
}

class _GoldDivider extends StatelessWidget {
  const _GoldDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.metallicGold.withAlpha(0),
            AppTheme.metallicGold,
            AppTheme.metallicGold.withAlpha(0),
          ],
        ),
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}

class _PlayNowBadge extends StatelessWidget {
  const _PlayNowBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
      decoration: BoxDecoration(
        gradient: AppTheme.goldButtonGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.metallicGold.withAlpha(100),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Text(
        'ENTER THE ROOM',
        style: TextStyle(
          color: Color(0xFF1A0F00),
          fontSize: 14,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.5,
        ),
      ),
    );
  }
}

class _SecondaryButtonsGrid extends StatelessWidget {
  _SecondaryButtonsGrid();

  final List<_ButtonData> _buttons = [
    _ButtonData(Icons.gamepad, 'Dhumbal', null),
    _ButtonData(Icons.gamepad_outlined, 'Call Break', null),
    _ButtonData(Icons.lock, 'Private\nRoom', null),
    _ButtonData(Icons.card_giftcard, 'Rewards', null),
    _ButtonData(Icons.storefront, 'Shop', null),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape =
            MediaQuery.of(context).orientation == Orientation.landscape;
        if (isLandscape) {
          return _buildLandscapeButtons(constraints);
        }
        return _buildPortraitButtons(constraints);
      },
    );
  }

  Widget _buildPortraitButtons(BoxConstraints constraints) {
    final buttonWidth = (constraints.maxWidth - 40) / 3;
    final buttonHeight = math.min(buttonWidth * 1.2, 100.0);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: _buttons.map((b) {
        return SizedBox(
          width: buttonWidth,
          height: buttonHeight,
          child: PremiumGameButton(
            icon: b.icon,
            label: b.label,
            onTap: b.onTap,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLandscapeButtons(BoxConstraints constraints) {
    final w = (constraints.maxWidth - 32) / 3;
    final h = (constraints.maxHeight - 20) / 2;
    final buttonWidth = w.clamp(0.0, 160.0);
    final buttonHeight = h.clamp(0.0, 110.0);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      children: _buttons.map((b) {
        return SizedBox(
          width: buttonWidth,
          height: buttonHeight,
          child: PremiumGameButton(
            icon: b.icon,
            label: b.label,
            onTap: b.onTap,
          ),
        );
      }).toList(),
    );
  }
}

class _ButtonData {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _ButtonData(this.icon, this.label, this.onTap);
}

class _LuxuryBackground extends StatelessWidget {
  final Animation<double> rotateAnim;
  const _LuxuryBackground({required this.rotateAnim});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF050D09),
                Color(0xFF0A2318),
                Color(0xFF0C2A1A),
                Color(0xFF050F0A),
              ],
              stops: [0.0, 0.3, 0.7, 1.0],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: rotateAnim,
          builder: (context2, _) =>
              CustomPaint(painter: _BackgroundPainter(rotateAnim.value)),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2,
              colors: [AppTheme.metallicGold.withAlpha(8), Colors.transparent],
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withAlpha(100),
                Colors.transparent,
                Colors.black.withAlpha(80),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final double rotation;
  _BackgroundPainter(this.rotation);

  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..color = const Color(0x08D4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final goldFillPaint = Paint()
      ..color = const Color(0x06D4AF37)
      ..style = PaintingStyle.fill;

    final rng = math.Random(42);
    for (int i = 0; i < 12; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final w = 60.0 + rng.nextDouble() * 80;
      final h = w * 0.45;
      final rot = rotation + rng.nextDouble() * math.pi * 2;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(rrect, goldFillPaint);
      canvas.drawRRect(rrect, goldPaint);
      canvas.restore();
    }

    final cardPaint = Paint()
      ..color = const Color(0x0AFFFFFF)
      ..style = PaintingStyle.fill;
    final cardBorder = Paint()
      ..color = const Color(0x12D4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final cardRng = math.Random(99);
    for (int i = 0; i < 8; i++) {
      final x = cardRng.nextDouble() * size.width;
      final y = cardRng.nextDouble() * size.height;
      const w = 42.0;
      const h = 60.0;
      final rot = rotation * 0.3 + cardRng.nextDouble() * math.pi * 2;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(5));
      canvas.drawRRect(rrect, cardPaint);
      canvas.drawRRect(rrect, cardBorder);
      canvas.restore();
    }

    final coinPaint = Paint()
      ..color = const Color(0x0AFFD700)
      ..style = PaintingStyle.fill;
    final coinBorder = Paint()
      ..color = const Color(0x15D4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final coinRng = math.Random(77);
    for (int i = 0; i < 15; i++) {
      final x = coinRng.nextDouble() * size.width;
      final y = coinRng.nextDouble() * size.height;
      final radius = 8.0 + coinRng.nextDouble() * 18;

      canvas.drawCircle(Offset(x, y), radius, coinPaint);
      canvas.drawCircle(Offset(x, y), radius, coinBorder);
      canvas.drawCircle(Offset(x, y), radius * 0.6, coinBorder);
    }

    final dotPaint = Paint()
      ..color = const Color(0x20D4AF37)
      ..style = PaintingStyle.fill;
    final dotRng = math.Random(55);
    for (int i = 0; i < 40; i++) {
      final x = dotRng.nextDouble() * size.width;
      final y = dotRng.nextDouble() * size.height;
      final r = 1.0 + dotRng.nextDouble() * 2;
      canvas.drawCircle(Offset(x, y), r, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.rotation != rotation;
}
