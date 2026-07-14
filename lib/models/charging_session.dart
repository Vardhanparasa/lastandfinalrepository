/// Mirrors the JS session object: {t: startTimeMs, dur: seconds, kwh: energy}
class ChargingSession {
  final int t; // session start time, epoch millis
  final int dur; // duration in seconds
  final double kwh; // energy delivered

  ChargingSession({required this.t, required this.dur, required this.kwh});

  Map<String, dynamic> toJson() => {'t': t, 'dur': dur, 'kwh': kwh};

  factory ChargingSession.fromJson(Map<String, dynamic> json) {
    return ChargingSession(
      t: json['t'] as int,
      dur: json['dur'] as int,
      kwh: (json['kwh'] as num).toDouble(),
    );
  }

  bool isToday() {
    final d = DateTime.fromMillisecondsSinceEpoch(t);
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }
}
