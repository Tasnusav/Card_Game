import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(180),
      builder: (_) => const SettingsDialog(),
    );
  }

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    await _controller.reverse();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480, maxHeight: 520),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F2D1C),
                  Color(0xFF08180F),
                  Color(0xFF050D09),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.metallicGold.withAlpha(180),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.metallicGold.withAlpha(60),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: Colors.black.withAlpha(200),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                const Divider(
                  color: Color(0x40D4AF37),
                  height: 1,
                  thickness: 1,
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        _ToggleSetting(
                          icon: Icons.volume_up,
                          label: 'Sound Effects',
                          value: _soundEnabled,
                          onChanged: (v) => setState(() => _soundEnabled = v),
                        ),
                        _ToggleSetting(
                          icon: Icons.music_note,
                          label: 'Music',
                          value: _musicEnabled,
                          onChanged: (v) => setState(() => _musicEnabled = v),
                        ),
                        _ToggleSetting(
                          icon: Icons.notifications,
                          label: 'Notifications',
                          value: _notificationsEnabled,
                          onChanged: (v) =>
                              setState(() => _notificationsEnabled = v),
                        ),
                        const SizedBox(height: 4),
                        _ActionSetting(
                          icon: Icons.language,
                          label: 'Language',
                          trailing: const Text(
                            'English',
                            style: TextStyle(
                              color: AppTheme.champagneGold,
                              fontSize: 13,
                            ),
                          ),
                          onTap: () {},
                        ),
                        _ActionSetting(
                          icon: Icons.help_outline,
                          label: 'Help & Support',
                          onTap: () {},
                        ),
                        _ActionSetting(
                          icon: Icons.info_outline,
                          label: 'About the Game',
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ),
                _buildCloseButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (bounds) =>
                AppTheme.goldGradient.createShader(bounds),
            child: const Icon(Icons.settings, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (bounds) =>
                AppTheme.goldGradient.createShader(bounds),
            child: const Text(
              'SETTINGS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 3.0,
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _close,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.metallicGold.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.metallicGold.withAlpha(100),
                  width: 1.0,
                ),
              ),
              child: const Icon(
                Icons.close,
                color: AppTheme.metallicGold,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: GestureDetector(
        onTap: _close,
        child: Container(
          width: double.infinity,
          height: 44,
          decoration: BoxDecoration(
            gradient: AppTheme.goldButtonGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppTheme.metallicGold.withAlpha(80),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'CLOSE',
              style: TextStyle(
                color: Color(0xFF1A0F00),
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToggleSetting extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleSetting({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.metallicGold.withAlpha(10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppTheme.metallicGold.withAlpha(40),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.metallicGold, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.warmIvory,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.brightGold,
            activeTrackColor: AppTheme.deepGold.withAlpha(150),
            inactiveThumbColor: Colors.grey.shade600,
            inactiveTrackColor: Colors.grey.shade800,
          ),
        ],
      ),
    );
  }
}

class _ActionSetting extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;

  const _ActionSetting({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.metallicGold.withAlpha(10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppTheme.metallicGold.withAlpha(40),
            width: 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.metallicGold, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.warmIvory,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: AppTheme.metallicGold.withAlpha(150),
                  size: 20,
                ),
          ],
        ),
      ),
    );
  }
}
