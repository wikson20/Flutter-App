import 'package:flutter/material.dart';
import 'package:battery_plus/battery_plus.dart';
import 'battery_detail_screen.dart';
import 'dart:async';

class BatteryTile extends StatefulWidget {
  const BatteryTile({super.key});

  @override
  State<BatteryTile> createState() => _BatteryTileState();
}

class _BatteryTileState extends State<BatteryTile> {
  final Battery _battery = Battery();

  int batteryLevel = 0;
  BatteryState? batteryState;

  StreamSubscription<BatteryState>? _batteryStateSub;

  @override
  void initState() {
    super.initState();
    _loadBattery();

    _batteryStateSub = _battery.onBatteryStateChanged.listen((state) {
      setState(() {
        batteryState = state;
      });
    });
  }

  @override
  void dispose() {
    _batteryStateSub?.cancel();
    super.dispose();
  }

  Future<void> _loadBattery() async {
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;

    setState(() {
      batteryLevel = level;
      batteryState = state;
    });
  }

  String getBatteryStatusText() {
    switch (batteryState) {
      case BatteryState.charging:
        return "Ładowanie";
      case BatteryState.discharging:
        return "Rozładowanie";
      case BatteryState.full:
        return "Naładowana";
      default:
        return "Brak danych";
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const BatteryDetailsPage(),
          ),
        );
      },
      child: Card(
        color: Colors.pink,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Bateria",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Poziom: $batteryLevel%",
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                "Status: ${getBatteryStatusText()}",
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap to open details →',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
