import 'package:intl/intl.dart';

/// Mirrors fmtDur(s) from the JS: mm:ss
String fmtDur(int totalSeconds) {
  final m = totalSeconds ~/ 60;
  final s = totalSeconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

/// Mirrors fmtDate(ms) from the JS: locale date + short time
String fmtDate(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  final datePart = DateFormat('M/d/yyyy').format(d);
  final timePart = DateFormat('h:mm a').format(d);
  return '$datePart $timePart';
}
