import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenMenu;
  final void Function(String page) onNavigate;

  const HomeScreen({
    super.key,
    required this.onOpenMenu,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);

    return Container(
      color: c.bg,
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            child: _MenuButton(colors: c, onTap: onOpenMenu),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: MediaQuery.of(context).size.width * 0.86 > 420
                        ? 420
                        : MediaQuery.of(context).size.width * 0.86,
                  ),
                  const SizedBox(height: 26),
                  Text(
                    app.t('tagline'),
                    style: TextStyle(
                      color: c.muted,
                      fontSize: 13,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 38),
                  ElevatedButton(
                    onPressed: () => onNavigate('dashboard'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: const Color(0xFF1A1200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      app.t('openDashboard'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    app.t('menuHint'),
                    style: TextStyle(color: c.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final AppColors colors;
  final VoidCallback onTap;
  const _MenuButton({required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: colors.line),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (i) => Container(
              width: 18,
              height: 2,
              margin: const EdgeInsets.symmetric(vertical: 2),
              color: colors.text,
            ),
          ),
        ),
      ),
    );
  }
}
