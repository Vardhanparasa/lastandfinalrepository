import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/charging_ring.dart';
import '../utils/formatters.dart';

class ChargingScreen extends StatelessWidget {
  const ChargingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);
    final o = app.last;

    final charging = o['C'] == '1';
    final on = o['R'] == '1';
    final fault = (o['F'] != null && o['F'] != 'NONE');

    final statusKey = fault
        ? 'stFault'
        : (charging ? 'stCharging' : (on ? 'stStarted' : 'stStopped'));

    double percent = 0;
    String big;
    String sub;
    String batt;
    if (app.settings.capacity > 0) {
      percent = (app.sEnergy / app.settings.capacity * 100).clamp(0, 100);
      big = '${percent.toStringAsFixed(0)}%';
      sub = '${app.sEnergy.toStringAsFixed(3)} kWh';
      batt = '${percent.toStringAsFixed(0)}%';
    } else {
      percent = charging ? 25 : 0;
      big = app.sEnergy.toStringAsFixed(3);
      sub = app.t('kwhDelivered');
      batt = '—';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: c.card,
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: ChargingRing(
                percent: percent,
                charging: charging,
                bigText: big,
                subText: sub,
                colors: c,
              ),
            ),
          ),
          InfoListCard(
            colors: c,
            rows: [
              (app.t('chargingStatus'), app.t(statusKey)),
              (app.t('duration'), fmtDur(app.currentDuration.inSeconds)),
              (app.t('batteryLevel'), batt),
            ],
          ),
          Text(
            app.t('chargingNote'),
            style: TextStyle(fontSize: 11, color: c.muted, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
