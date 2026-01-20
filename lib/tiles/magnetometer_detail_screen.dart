import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:math';
import 'package:sensors/charts/mag_snapshot_screen.dart';
import 'package:sensors/charts/mag_live_chart_screen.dart';

class MagnetometerDetailScreen extends StatefulWidget {
  const MagnetometerDetailScreen({super.key});

  @override
  State<MagnetometerDetailScreen> createState() =>
      _MagnetometerDetailScreenState();
}

// Klasa pomocnicza – zapis pojedynczej próbki
class _MagSample {
  final DateTime time;
  final MagnetometerEvent event;

  _MagSample({required this.time, required this.event});
}

class _MagnetometerDetailScreenState
    extends State<MagnetometerDetailScreen> {
  final List<_MagSample> _log = [];
  StreamSubscription<MagnetometerEvent>? _sub;
  DateTime? _lastAdded;

  @override
  void initState() {
    super.initState();

    _sub = magnetometerEventStream().listen((event) {
      final now = DateTime.now();

      if (_lastAdded == null ||
          now.difference(_lastAdded!).inMilliseconds >= 100) {
        _lastAdded = now;

        setState(() {
          _log.insert(0, _MagSample(time: now, event: event));
          if (_log.length > 1000) _log.removeLast();
        });
      }
    });
  }

    Future<void> _exportToFile() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/magnetometer_export.txt');
      final buffer = StringBuffer();

      buffer.writeln('=== LOG MAGNETOMETRU ===');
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
      appBar: AppBar(title: const Text("Magnetometr - szczegóły")),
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
                      Text("x: ${latest.x.toStringAsFixed(1)} µT"),
                      Text("y: ${latest.y.toStringAsFixed(1)} µT"),
                      Text("z: ${latest.z.toStringAsFixed(1)} µT"),
                    ],
                  ),
          ),

          const Divider(),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: _exportToFile,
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
                      builder: (_) => MagSnapshotChartScreen(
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
                      builder: (_) => MagLiveChartScreen(
                        chartTitle: "Magnetometr LIVE",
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
                    "x: ${sample.event.x.toStringAsFixed(1)}, "
                    "y: ${sample.event.y.toStringAsFixed(1)}, "
                    "z: ${sample.event.z.toStringAsFixed(1)}",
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