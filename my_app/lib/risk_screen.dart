import 'package:flutter/material.dart';
import 'risk.dart';

class RiskScreen extends StatefulWidget {
  const RiskScreen({super.key});
  @override
  State<RiskScreen> createState() => _RiskScreenState();
}

class _RiskScreenState extends State<RiskScreen> {
  double temp = 70, gust = 5, miles = 3, daylight = 8, reports = 0;
  bool alert = false, weather = true;

  Widget slider(String label, double v, double lo, double hi,
          ValueChanged<double> set) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$label: ${v.round()}'),
        Slider(value: v, min: lo, max: hi, onChanged: (x) => setState(() => set(x))),
      ]);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final r = assess(RiskInput(tempF: temp, gustMph: gust, miles: miles,
        daylightHrs: daylight, hazardReports: reports.round(), alert: alert,
        fetchedAt: weather ? now : null), now);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Stack(children: [
        Image.asset('assets/images/${switch (r.level) {
          Risk.unknown => 'bigfoot',
          Risk.extreme => 'extreme',
          Risk.high => 'avatar',
          _ => 'hikers',
        }}.jpg', height: 180, width: double.infinity, fit: BoxFit.cover),
      ]),
      Text(r.level == Risk.unknown ? 'Risk unknown' : '${r.level.name.toUpperCase()} risk',
          style: Theme.of(context).textTheme.headlineMedium),
      Text('Score: ${r.score ?? "none"}, confidence: ${r.confidence}'),
      for (final f in r.factors) Text('• $f'),
      if (weather) Text('Simulated data at ${TimeOfDay.fromDateTime(now).format(context)}'),
      const Divider(),
      slider('Temperature °F', temp, 30, 115, (x) => temp = x),
      slider('Wind gust mph', gust, 0, 60, (x) => gust = x),
      slider('Trail miles', miles, 1, 15, (x) => miles = x),
      slider('Daylight hours', daylight, 0, 14, (x) => daylight = x),
      slider('Hazard reports', reports, 0, 5, (x) => reports = x),
      SwitchListTile(title: const Text('Active alert'), value: alert,
          onChanged: (x) => setState(() => alert = x)),
      SwitchListTile(title: const Text('Weather available'), value: weather,
          onChanged: (x) => setState(() => weather = x)),
    ]);
  }
}
