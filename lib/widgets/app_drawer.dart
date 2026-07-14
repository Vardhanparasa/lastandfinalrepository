import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class AppDrawer extends StatelessWidget {
  final String currentPage;
  final void Function(String page) onNavigate;

  const AppDrawer({
    super.key,
    required this.currentPage,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);

    final items = [
      ('dashboard', '📊', app.t('dashboard')),
      ('charging', '🔌', app.t('chargingNav')),
      ('history', '📜', app.t('history')),
      ('bill', '🧾', app.t('billNav')),
      ('settings', '⚙️', app.t('settings')),
      ('home', '🏠', app.t('home')),
    ];

    return Drawer(
      backgroundColor: c.card,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset('assets/images/logo.png', width: 150),
                  const SizedBox(height: 6),
                  Text(
                    app.t('tagline'),
                    style: TextStyle(
                      color: c.muted,
                      fontSize: 11,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(color: c.line, height: 1),
                ],
              ),
            ),
            for (final (page, icon, label) in items)
              _NavItem(
                icon: icon,
                label: label,
                active: currentPage == page,
                onTap: () {
                  Navigator.of(context).pop();
                  onNavigate(page);
                },
                colors: c,
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final AppColors colors;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: active ? colors.card2 : Colors.transparent,
          border: active
              ? Border(left: BorderSide(color: colors.accent, width: 3))
              : null,
        ),
        padding: EdgeInsets.fromLTRB(active ? 19 : 22, 15, 22, 15),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(icon, style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: active ? colors.accent : colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
