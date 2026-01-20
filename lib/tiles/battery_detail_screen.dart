import 'dart:async';
import 'package:flutter/material.dart';
import 'package:battery_plus/battery_plus.dart';

class BatteryDetailsPage extends StatefulWidget {
  const BatteryDetailsPage({super.key});

  @override
  State<BatteryDetailsPage> createState() => _BatteryDetailsPageState();
}

class _BatteryDetailsPageState extends State<BatteryDetailsPage> {
  final Battery _battery = Battery();

  int batteryLevel = 0;
  BatteryState? batteryState;

  List<String> history = [];

  StreamSubscription<BatteryState>? _batteryStateSub;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadBattery();

    _batteryStateSub = _battery.onBatteryStateChanged.listen((state) {
      batteryState = state;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      batteryLevel = await _battery.batteryLevel;

      if (!mounted) return;

      setState(() {
        history.add(
          "$batteryLevel% — ${_getBatteryStatusText()}",
        );

        if (history.length > 15) {
          history.removeAt(0);
        }
      });
    });
  }

  Future<void> _loadBattery() async {
    batteryLevel = await _battery.batteryLevel;
    batteryState = await _battery.batteryState;
    setState(() {});
  }

  String _getBatteryStatusText() {
    switch (batteryState) {
      case BatteryState.charging:
        return "Ładowanie";
      case BatteryState.discharging:
        return "Rozładowywanie";
      case BatteryState.full:
        return "Naładowana";
      default:
        return "Brak danych";
    }
  }

  IconData _getBatteryIcon() {
    if (batteryState == BatteryState.charging) return Icons.battery_charging_full;
    if (batteryLevel > 80) return Icons.battery_full;
    if (batteryLevel > 60) return Icons.battery_6_bar;
    if (batteryLevel > 40) return Icons.battery_4_bar;
    if (batteryLevel > 20) return Icons.battery_2_bar;
    return Icons.battery_alert;
  }

  @override
  void dispose() {
    _batteryStateSub?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bateria — szczegóły")),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Aktualny poziom:", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text("Poziom: $batteryLevel%"),
            Text("Stan: ${_getBatteryStatusText()}"),

            const SizedBox(height: 24),

            const Text("Historia (max 15 wpisów):",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            Expanded(
              child: ListView.builder(
                itemCount: history.length,
                itemBuilder: (context, index) => ListTile(
                  leading: Icon(_getBatteryIcon()),
                  title: Text(history[index]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
