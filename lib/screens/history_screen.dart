import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils/formatters.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);
    final sessions = app.sessions;

    if (sessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text(
            app.t('historyEmpty'),
            textAlign: TextAlign.center,
            style: TextStyle(color: c.muted, fontSize: 14, height: 1.6),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      itemCount: sessions.length,
      itemBuilder: (context, i) {
        final s = sessions[i];
        final num = sessions.length - i;
        final cost = s.kwh * app.settings.rate;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: c.card,
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '#$num',
                      style: const TextStyle(
                        color: Color(0xFF1A1200),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    fmtDate(s.t),
                    style: TextStyle(color: c.muted, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _row(app.t('hDuration'), fmtDur(s.dur), c),
              _row(app.t('hEnergy'), '${s.kwh.toStringAsFixed(3)} kWh', c),
              _row(
                '${app.t('hCost')} (₹${app.settings.rate}/u)',
                '₹${cost.toStringAsFixed(2)}',
                c,
                valueColor: c.accent,
                valueBold: true,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String k, String v, AppColors c,
      {Color? valueColor, bool valueBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(color: c.muted, fontSize: 14)),
          Text(
            v,
            style: TextStyle(
              color: valueColor ?? c.text,
              fontSize: 14,
              fontWeight: valueBold ? FontWeight.w800 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
