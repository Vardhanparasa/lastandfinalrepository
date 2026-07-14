import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _rateCtrl;
  late TextEditingController _capCtrl;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    _rateCtrl = TextEditingController(text: app.settings.rate.toString());
    _capCtrl = TextEditingController(text: app.settings.capacity.toString());
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    _capCtrl.dispose();
    super.dispose();
  }

  void _persist(AppState app) {
    final rate = double.tryParse(_rateCtrl.text) ?? 0;
    final cap = double.tryParse(_capCtrl.text) ?? 0;
    app.saveRateAndCapacity(rate, cap);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SettingsBlock(colors: c, children: [
            _SettingsRow(
              colors: c,
              title: app.t('darkMode'),
              subtitle: app.t('darkModeSub'),
              trailing: Switch(
                value: app.settings.theme == 'dark',
                activeColor: c.accent,
                onChanged: (_) => app.toggleTheme(),
              ),
            ),
            _SettingsRow(
              colors: c,
              title: app.t('language'),
              subtitle: app.t('languageSub'),
              trailing: DropdownButton<String>(
                value: app.settings.lang,
                dropdownColor: c.card2,
                underline: const SizedBox(),
                style: TextStyle(color: c.text, fontWeight: FontWeight.bold),
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
                  DropdownMenuItem(value: 'hi', child: Text('हिंदी')),
                ],
                onChanged: (v) {
                  if (v != null) app.setLang(v);
                },
              ),
            ),
            _SettingsRow(
              colors: c,
              title: app.t('elecRate'),
              subtitle: app.t('elecRateSub'),
              trailing: SizedBox(
                width: 100,
                child: TextField(
                  controller: _rateCtrl,
                  textAlign: TextAlign.right,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(color: c.text, fontWeight: FontWeight.bold),
                  onChanged: (_) => _persist(app),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: c.card2,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: c.line),
                    ),
                  ),
                ),
              ),
            ),
            _SettingsRow(
              colors: c,
              title: app.t('battCap'),
              subtitle: app.t('battCapSub'),
              trailing: SizedBox(
                width: 100,
                child: TextField(
                  controller: _capCtrl,
                  textAlign: TextAlign.right,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(color: c.text, fontWeight: FontWeight.bold),
                  onChanged: (_) => _persist(app),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: c.card2,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: c.line),
                    ),
                  ),
                ),
              ),
            ),
            _SettingsRow(
              colors: c,
              title: app.t('bluetooth'),
              subtitle: app.t('deviceConn'),
              trailing: Text(
                app.connected ? app.t('connected') : app.t('disconnected'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: app.connected ? c.green : c.muted,
                ),
              ),
              isLast: true,
            ),
          ]),
          const SizedBox(height: 14),
          _SettingsBlock(colors: c, children: [
            _SettingsRow(
              colors: c,
              title: app.t('about'),
              subtitle: app.t('aboutBody'),
              trailing: const SizedBox.shrink(),
              isLast: true,
            ),
          ]),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _confirmReset(context, app),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(app.t('resetSettings'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            app.t('footer'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: c.muted, height: 1.5),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, AppState app) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(app.t('resetConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              app.resetSettings();
              _rateCtrl.text = app.settings.rate.toString();
              _capCtrl.text = app.settings.capacity.toString();
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _SettingsBlock extends StatelessWidget {
  final AppColors colors;
  final List<Widget> children;
  const _SettingsBlock({required this.colors, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final AppColors colors;
  final String title;
  final String subtitle;
  final Widget trailing;
  final bool isLast;

  const _SettingsRow({
    required this.colors,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600, color: colors.text)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(fontSize: 11.5, color: colors.muted, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          trailing,
        ],
      ),
    );
  }
}
