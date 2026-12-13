import 'package:my_app/risk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 13, 12);
  test('mild short hike is low', () {
    expect(assess(RiskInput(fetchedAt: now), now).level, Risk.low);
  });
  test('missing weather is unknown, never low', () {
    expect(assess(const RiskInput(), now).level, Risk.unknown);
  });
  test('stale weather with an alert stays high', () {
    final i = RiskInput(
      alert: true,
      fetchedAt: now.subtract(const Duration(hours: 4)),
    );
    expect(assess(i, now).level, Risk.high);
  });
  test('three hazard reports is high', () {
    expect(
      assess(RiskInput(hazardReports: 3, fetchedAt: now), now).level,
      Risk.high,
    );
  });
}
