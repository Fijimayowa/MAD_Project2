import 'dart:math';

enum Risk { unknown, low, moderate, high, extreme }

class RiskInput {
  final double tempF, gustMph, rainPct, miles, daylightHrs;
  final int hazardReports, clearReports;
  final bool? alert; // null = alert data unavailable
  final DateTime? fetchedAt; // null = weather unavailable
  const RiskInput({this.tempF = 70, this.gustMph = 5, this.rainPct = 0,
      this.miles = 3, this.daylightHrs = 8, this.hazardReports = 0,
      this.clearReports = 0, this.alert = false, this.fetchedAt});
}

class RiskResult {
  final Risk level;
  final int? score;
  final List<String> factors;
  final String confidence;
  const RiskResult(this.level, this.score, this.factors, this.confidence);
}

/// Proposal baseline: an active alert means High, otherwise Low.
Risk baseline(RiskInput i) => i.alert == true ? Risk.high : Risk.low;

double _unit(double v) => v.clamp(0, 1).toDouble();

/// PLACEHOLDER weights, chosen by hand. Replace with fitted weights.
RiskResult assess(RiskInput i, DateTime now) {
  final stale = i.fetchedAt == null ||
      now.difference(i.fetchedAt!) > const Duration(hours: 3);
  if (stale) {
    return RiskResult(i.alert == true ? Risk.high : Risk.unknown, null,
        const ['Check official park sources before hiking'], 'Low');
  }
  final parts = <String, double>{
    'Temperature ${i.tempF.round()}°F': _unit((i.tempF - 75) / 30) * 35,
    'Gusts of ${i.gustMph.round()} mph': _unit((i.gustMph - 15) / 35) * 25,
    'Rain chance ${i.rainPct.round()}%': _unit(i.rainPct / 100) * 10,
    'Length ${i.miles.toStringAsFixed(1)} mi': _unit(i.miles / 12) * 10,
    'Limited daylight': i.daylightHrs < i.miles / 2 + 1 ? 35 : 0,
    '${i.hazardReports} hazard reports': min(i.hazardReports * 18, 54).toDouble(),
    if (i.alert == true) 'Active weather alert': 50,
  };
  final score = min(100, parts.values.fold(0.0, (a, b) => a + b).round());
  final level = score < 25 ? Risk.low
      : score < 50 ? Risk.moderate
      : score < 75 ? Risk.high
      : Risk.extreme;
  final top = parts.entries.where((e) => e.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final conflict = i.hazardReports > 0 && i.clearReports > 0;
  return RiskResult(level, score, top.take(3).map((e) => e.key).toList(),
      conflict || i.alert == null ? 'Low' : 'Medium');
}
