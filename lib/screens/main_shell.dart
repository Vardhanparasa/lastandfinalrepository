import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/app_drawer.dart';
import 'home_screen.dart';
import 'dashboard_screen.dart';
import 'charging_screen.dart';
import 'history_screen.dart';
import 'bill_screen.dart';
import 'settings_screen.dart';

/// Mirrors the SPA navigation in the HTML: a single shell that swaps
/// pages, shows/hides the topbar, and hosts the drawer.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  String _page = 'home';
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _navigate(String page) {
    setState(() => _page = page);
    if (page == 'history' || page == 'bill') {
      // refresh derived data mirrors renderHistory()/buildSessionPick()
      context.read<AppState>().refreshSessions();
    }
  }

  String _title(AppState app) {
    switch (_page) {
      case 'dashboard':
        return app.t('dashboard');
      case 'charging':
        return app.t('chargingNav');
      case 'history':
        return app.t('history');
      case 'bill':
        return app.t('billNav');
      case 'settings':
        return app.t('settings');
      default:
        return '';
    }
  }

  Widget _body() {
    switch (_page) {
      case 'dashboard':
        return const DashboardScreen();
      case 'charging':
        return const ChargingScreen();
      case 'history':
        return const HistoryScreen();
      case 'bill':
        return const BillScreen();
      case 'settings':
        return const SettingsScreen();
      default:
        return HomeScreen(
          onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
          onNavigate: _navigate,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);
    final isHome = _page == 'home';

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: c.bg,
      drawer: AppDrawer(currentPage: _page, onNavigate: _navigate),
      appBar: isHome
          ? null
          : AppBar(
              backgroundColor: c.bg,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: Builder(
                builder: (ctx) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: InkWell(
                    onTap: () => Scaffold.of(ctx).openDrawer(),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: c.card,
                        border: Border.all(color: c.line),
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
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              title: Text(
                _title(app),
                style: TextStyle(
                  color: c.text,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: app.connected ? c.green : c.red,
                          boxShadow: app.connected
                              ? [BoxShadow(color: c.green, blurRadius: 7)]
                              : null,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        app.connected ? app.t('live') : app.t('off'),
                        style: TextStyle(color: c.muted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      body: SafeArea(child: _body()),
    );
  }
}
