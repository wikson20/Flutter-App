import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors/charts/useracc_live_chart_screen.dart';
import 'package:sensors/charts/useracc_snapshot_screen.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:math';

class UserAccelerometerDetailScreen extends StatefulWidget {
  const UserAccelerometerDetailScreen({super.key});

  @override
  State<UserAccelerometerDetailScreen> createState() =>
      _UserAccelerometerDetailScreenState();
}

// Klasa pomocnicza – zapis pojedynczej próbki
class _UserAccelSample {
  final DateTime time;
  final UserAccelerometerEvent event;

  _UserAccelSample({required this.time, required this.event});
}

class _UserAccelerometerDetailScreenState
    extends State<UserAccelerometerDetailScreen> {
  final List<_UserAccelSample> _log = [];
  StreamSubscription<UserAccelerometerEvent>? _sub;
  DateTime? _lastAdded;

  @override
  void initState() {
    super.initState();

    _sub = userAccelerometerEventStream().listen((event) {
      final now = DateTime.now();

      if (_lastAdded == null ||
          now.difference(_lastAdded!).inMilliseconds >= 10) {
        _lastAdded = now;

        setState(() {
          _log.insert(0, _UserAccelSample(time: now, event: event));
          if (_log.length > 1000) _log.removeLast();
        });
      }
    });
  }

    Future<void> _exportToFile() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/user_accelerometer_export_upadek.txt');
      final buffer = StringBuffer();

      buffer.writeln('=== LOG AKCELEROMETRU ===');
      buffer.writeln('czas; x; y; z');

      for (final sample in _log) {
        final t = sample.time.toIso8601String();
        buffer.writeln(
          '$t; '
          '${sample.event.x.toStringAsFixed(3)}; '
          '${sample.event.y.toStringAsFixed(3)}; '
          '${sample.event.z.toStringAsFixed(3)}'
        );
      }

      await file.writeAsString(buffer.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Wyeksportowano do:\n${file.path}'),
          duration: const Duration(seconds: 5),
        ),
      );
  }


  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latest = _log.isNotEmpty ? _log.first.event : null;

    return Scaffold(
      appBar: AppBar(title: const Text("Akcelerometr (bez grawitacji)")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: latest == null
                ? const Text("Oczekiwanie na dane...")
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Aktualny odczyt:",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text("x: ${latest.x.toStringAsFixed(2)} m/s²"),
                      Text("y: ${latest.y.toStringAsFixed(2)} m/s²"),
                      Text("z: ${latest.z.toStringAsFixed(2)} m/s²"),
                    ],
                  ),
          ),

          const Divider(),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: _exportToFile, // najważniejsze!
              child: const Text(
                "EKSPORTUJ DANE DO PLIKU",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              child: OutlinedButton(
                child: const Text(
                  "WYKRES SNAPSHOT",
                  style: TextStyle(fontSize: 16),
                ),
                onPressed: () {
                  final List<double> series = _log.map((sample) {
                    final x = sample.event.x;
                    final y = sample.event.y;
                    final z = sample.event.z;
                    return sqrt(x * x + y * y + z * z);
                  }).toList();
                  final reversedSeries = series.reversed.toList();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserAccSnapshotChartScreen(
                        dataSeries: reversedSeries,
                        chartTitle: "Wykres modułu (Snapshot)",
                      )
                    )
                  );
                },
              )
            )
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              child: OutlinedButton(
                child: const Text("WYKRES LIVE", style: TextStyle(color: Colors.red)), 
                onPressed: () {                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserAccLiveChartScreen(
                        chartTitle: "Akcelerometr (bez grawitacji) LIVE",
                        getSeries: () {
                          return _log.map((sample) {
                             return sqrt(
                               sample.event.x * sample.event.x + 
                               sample.event.y * sample.event.y + 
                               sample.event.z * sample.event.z
                             );
                          }).toList().reversed.toList();
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Historia (co ~0.5 s):",
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: _log.length,
              itemBuilder: (context, index) {
                final sample = _log[index];

                final t =
                    "${sample.time.hour.toString().padLeft(2, '0')}:"
                    "${sample.time.minute.toString().padLeft(2, '0')}:"
                    "${sample.time.second.toString().padLeft(2, '0')}";

                return ListTile(
                  dense: true,
                  title: Text(
                    "x: ${sample.event.x.toStringAsFixed(2)}, "
                    "y: ${sample.event.y.toStringAsFixed(2)}, "
                    "z: ${sample.event.z.toStringAsFixed(2)}",
                  ),
                  subtitle: Text("czas: $t"),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}