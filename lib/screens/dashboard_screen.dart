import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

const Map<String, String> _faultKey = {
  'HIGH V': 'fHighV',
  'LOW V': 'fLowV',
  'OVERLOAD': 'fOverload',
  'E-STOP': 'fEstop',
  'NO PZEM': 'fNoPzem',
};

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);
    final o = app.last;

    final hasFault = (o['F'] != null && o['F'] != 'NONE');
    String faultText = '';
    if (hasFault) {
      final key = _faultKey[o['F']];
      faultText = key != null ? app.t(key) : (o['F'] ?? '');
    }

    // banner logic mirrors renderLive()/dashboard banner block
    String bannerText;
    Color? bannerColor;
    if (!app.connected) {
      bannerText = app.t('notConnected');
      bannerColor = null;
    } else if (hasFault) {
      bannerText = '⚠ ${app.t('faultPrefix')}: $faultText';
      bannerColor = c.red;
    } else if (o['C'] == '1') {
      bannerText = app.t('chargingActive');
      bannerColor = c.green;
    } else if (o['R'] == '1') {
      bannerText = app.t('outputOn');
      bannerColor = c.blue;
    } else {
      bannerText = app.t('ready');
      bannerColor = null;
    }

    final volt = o['V'] != null ? double.tryParse(o['V']!)?.toStringAsFixed(0) : null;
    final power = o['P'] != null ? double.tryParse(o['P']!)?.toStringAsFixed(0) : null;
    final curr = o['I'] != null ? double.tryParse(o['I']!)?.toStringAsFixed(2) : null;
    final energy = app.sEnergy.toStringAsFixed(3);
    final cost = '₹${(app.sEnergy * app.settings.rate).toStringAsFixed(2)}';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (app.envWarningKey != null)
            InfoBanner(
              text: app.t(app.envWarningKey!),
              colors: c,
              color: c.accent,
            ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  await app.toggleConnect();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Connect failed: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: app.connected ? c.red : c.accent,
                foregroundColor: app.connected ? Colors.white : const Color(0xFF1A1200),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                app.connected ? app.t('disconnect') : app.t('connect'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 14),
          InfoBanner(text: bannerText, colors: c, color: bannerColor),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 11,
            crossAxisSpacing: 11,
            childAspectRatio: 1.35,
            children: [
              StatBox(
                value: volt ?? '--',
                unit: app.t('uVolt'),
                label: app.t('voltage'),
                colors: c,
              ),
              StatBox(
                value: power ?? '--',
                unit: app.t('uWatt'),
                label: app.t('power'),
                colors: c,
              ),
              StatBox(
                value: curr ?? '--',
                unit: app.t('uAmp'),
                label: app.t('current'),
                colors: c,
              ),
              StatBox(
                value: o['V'] != null ? energy : '--',
                unit: 'kWh',
                label: app.t('energy'),
                colors: c,
              ),
            ],
          ),
          const SizedBox(height: 11),
          StatBox(
            value: o['V'] != null ? cost : '₹0.00',
            unit: '',
            label: app.t('estCost'),
            colors: c,
            accent: true,
          ),
          const SizedBox(height: 11),
          InfoListCard(
            colors: c,
            rows: [
              (app.t('output'), o['R'] != null ? (o['R'] == '1' ? app.t('on') : app.t('off')) : '--'),
              (app.t('charging'), o['C'] != null ? (o['C'] == '1' ? app.t('yes') : app.t('no')) : '--'),
              (app.t('safety'), o['V'] != null ? (hasFault ? faultText : app.t('normal')) : '--'),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 5.5),
                  child: _ActionButton(
                    label: app.t('start'),
                    color: c.green,
                    enabled: app.connected,
                    onTap: () => app.send('START'),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 5.5),
                  child: _ActionButton(
                    label: app.t('stop'),
                    color: c.red,
                    enabled: app.connected,
                    onTap: () => app.send('STOP'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: app.connected ? () => app.send('RESET') : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.card2,
                foregroundColor: c.text,
                disabledBackgroundColor: c.card2.withOpacity(0.4),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: c.line),
                ),
              ),
              child: Text(
                app.t('reset'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: enabled ? onTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }
}
