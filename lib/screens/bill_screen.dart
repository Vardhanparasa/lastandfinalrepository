import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/bill_service.dart';
import '../theme.dart';
import '../utils/formatters.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> {
  String _category = 'Domestic';
  final TextEditingController _houseCtrl = TextEditingController();
  final TextEditingController _evCtrl = TextEditingController(text: '0');
  String _sessionPick = 'manual';

  BillResult? _result;
  double _resultDuty = 0;
  double _resultGrand = 0;
  String _resultReason = '';
  String _resultCatLabel = '';
  double _resultEv = 0;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    final reading = app.getLastReading();
    if (reading != null && _houseCtrl.text.isEmpty) {
      _houseCtrl.text = '${reading['u']}';
    }
  }

  @override
  void dispose() {
    _houseCtrl.dispose();
    _evCtrl.dispose();
    super.dispose();
  }

  void _onSessionPick(String? v, AppState app) {
    if (v == null) return;
    setState(() => _sessionPick = v);
    final sessions = app.sessions;
    if (v == 'manual') return;
    if (v == 'today') {
      final total = sessions.where((s) => s.isToday()).fold<double>(0, (a, s) => a + s.kwh);
      _evCtrl.text = total.toStringAsFixed(3);
      return;
    }
    if (v.startsWith('i')) {
      final idx = int.tryParse(v.substring(1));
      if (idx != null && idx < sessions.length) {
        _evCtrl.text = sessions[idx].kwh.toStringAsFixed(3);
      }
    }
  }

  void _generateBill(AppState app) {
    final hh = double.tryParse(_houseCtrl.text);
    final ev = double.tryParse(_evCtrl.text);

    if (hh == null || hh < 0) {
      _showAlert(app.t('billAskHouse'));
      return;
    }
    if (ev == null || ev <= 0) {
      _showAlert(app.t('billAskEv'));
      return;
    }

    final res = BillService.billEnergy(_category, hh, ev);
    final duty = ev * BillService.slabs[_category]!.duty;
    final grand = res.total + duty;
    final r1 = res.lines.isNotEmpty ? res.lines.first.rate : 0.0;
    final r2 = res.lines.isNotEmpty ? res.lines.last.rate : 0.0;

    var reason = app
        .t('billR1')
        .replaceAll('{hh}', _fmtNum(hh))
        .replaceAll('{ev}', ev.toStringAsFixed(3));
    if (r1 == r2) {
      reason += app.t('billRSame').replaceAll('{r}', r1.toStringAsFixed(2));
    } else {
      reason += app
          .t('billRSplit')
          .replaceAll('{r1}', r1.toStringAsFixed(2))
          .replaceAll('{r2}', r2.toStringAsFixed(2));
    }

    final catLabel =
        _category == 'Domestic' ? app.t('catDomestic') : app.t('catCommercial');

    setState(() {
      _result = res;
      _resultDuty = duty;
      _resultGrand = grand;
      _resultReason = reason;
      _resultCatLabel = catLabel;
      _resultEv = ev;
    });

    app.saveReading(hh);
  }

  String _fmtNum(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toString();
  }

  void _showAlert(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = AppColors.of(app.settings.theme);
    final sessions = app.sessions;
    final reading = app.getLastReading();

    final todayTotal =
        sessions.where((s) => s.isToday()).fold<double>(0, (a, s) => a + s.kwh);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.card,
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _label(app.t('billCat'), c),
                const SizedBox(height: 6),
                _dropdownField(
                  value: _category,
                  items: [
                    DropdownMenuItem(value: 'Domestic', child: Text(app.t('catDomestic'))),
                    DropdownMenuItem(value: 'Commercial', child: Text(app.t('catCommercial'))),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? 'Domestic'),
                  colors: c,
                ),
                const SizedBox(height: 13),
                _label(app.t('billHouse'), c),
                const SizedBox(height: 6),
                _textField(_houseCtrl, colors: c, keyboardType: TextInputType.number),
                if (reading != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      app
                          .t('lastRead')
                          .replaceAll('{u}', '${reading['u']}')
                          .replaceAll(
                            '{d}',
                            DateFormat('M/d/yyyy').format(
                              DateTime.fromMillisecondsSinceEpoch(reading['t'] as int),
                            ),
                          ),
                      style: TextStyle(fontSize: 11, color: c.muted),
                    ),
                  ),
                const SizedBox(height: 13),
                _label(app.t('billPick'), c),
                const SizedBox(height: 6),
                _dropdownField(
                  value: _sessionPick,
                  items: [
                    DropdownMenuItem(value: 'manual', child: Text(app.t('billManual'))),
                    if (todayTotal > 0)
                      DropdownMenuItem(
                        value: 'today',
                        child: Text('${app.t('billToday')} (${todayTotal.toStringAsFixed(3)} kWh)'),
                      ),
                    for (int i = 0; i < sessions.length && i < 20; i++)
                      DropdownMenuItem(
                        value: 'i$i',
                        child: Text('${fmtDate(sessions[i].t)} · ${sessions[i].kwh.toStringAsFixed(3)} kWh'),
                      ),
                  ],
                  onChanged: (v) => _onSessionPick(v, app),
                  colors: c,
                ),
                const SizedBox(height: 13),
                _label(app.t('billEv'), c),
                const SizedBox(height: 6),
                _textField(_evCtrl, colors: c, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                const SizedBox(height: 13),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _generateBill(app),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: const Color(0xFF1A1200),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(app.t('billGen'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 9),
                Text(app.t('billNote'), style: TextStyle(fontSize: 11, color: c.muted)),
              ],
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 14),
            _buildResult(app, c),
          ],
        ],
      ),
    );
  }

  Widget _buildResult(AppState app, AppColors c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.accent.withOpacity(0.06),
        border: Border.all(color: c.accent),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(app.t('billTitle'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.accent)),
          const SizedBox(height: 4),
          Text(
            '$_resultCatLabel · ${DateFormat('M/d/yyyy, h:mm a').format(DateTime.now())}',
            style: TextStyle(fontSize: 12, color: c.muted),
          ),
          const SizedBox(height: 12),
          for (final line in _result!.lines)
            _billLine(
              '${line.units.toStringAsFixed(3)} kWh × ₹${line.rate.toStringAsFixed(2)}',
              '₹${line.amt.toStringAsFixed(2)}',
              c,
            ),
          _billLine(
            '${app.t('billDuty')} (${_resultEv.toStringAsFixed(3)} × ₹${BillService.slabs[_category]!.duty.toStringAsFixed(2)})',
            '₹${_resultDuty.toStringAsFixed(2)}',
            c,
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 11),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: c.card2,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              _resultReason,
              style: TextStyle(fontSize: 12, color: c.muted, height: 1.5),
            ),
          ),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.accent, width: 2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(app.t('billTotal'),
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800, color: c.accent)),
                Text('₹${_resultGrand.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800, color: c.accent)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(app.t('billDisc'), style: TextStyle(fontSize: 10, color: c.muted, height: 1.5)),
        ],
      ),
    );
  }

  Widget _billLine(String label, String amount, AppColors c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 13, color: c.text))),
          Text(amount, style: TextStyle(fontSize: 13, color: c.text)),
        ],
      ),
    );
  }

  Widget _label(String text, AppColors c) {
    return Text(text, style: TextStyle(fontSize: 12.5, color: c.muted));
  }

  Widget _textField(
    TextEditingController ctrl, {
    required AppColors colors,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: TextStyle(color: colors.text, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        filled: true,
        fillColor: colors.card2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(color: colors.line),
        ),
      ),
    );
  }

  Widget _dropdownField<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    required AppColors colors,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.card2,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colors.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: colors.card2,
          style: TextStyle(color: colors.text, fontWeight: FontWeight.w600),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
