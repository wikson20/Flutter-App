import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors/charts/acc_live_chart_screen.dart';
import 'package:sensors/charts/free_fall_screen.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:math';
import 'package:sensors/charts/acc_snapshot_screen.dart';

// Ekran szczegółowy akcelerometru
class AccelerometerDetailScreen extends StatefulWidget {
  const AccelerometerDetailScreen({super.key});

  @override
  State<AccelerometerDetailScreen> createState() =>
      _AccelerometerDetailScreenState();
}

// Klasa pojedynczej próbki
class _AccelSample {
  final DateTime time;               // timestamp
  final AccelerometerEvent event;    // x,y,z

  _AccelSample({required this.time, required this.event});
}

class _AccelerometerDetailScreenState extends State<AccelerometerDetailScreen> {
  final List<_AccelSample> _log = [];
  StreamSubscription<AccelerometerEvent>? _sub;

  DateTime? _lastAdded;

  @override
  void initState() {
    super.initState();

    // Odbiór danych z akcelerometru
    _sub = accelerometerEventStream().listen((event) {
      final now = DateTime.now();

      // throttling – co 100 ms
      if (_lastAdded == null ||
          now.difference(_lastAdded!).inMilliseconds >= 10) {
        _lastAdded = now;

        setState(() {
          _log.insert(0, _AccelSample(time: now, event: event));
          if (_log.length > 1000) _log.removeLast();
        });
      }
    });
  }

  // Eksport danych do pliku TXT
  Future<void> _exportToFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/accelerometer_export.txt');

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
      appBar: AppBar(title: const Text("Akcelerometr – szczegóły")),

      body: Column(
        children: [
          // Aktualne wartości
          Padding(
            padding: const EdgeInsets.all(16),
            child: latest == null
                ? const Text("Oczekiwanie na dane...")
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Aktualny odczyt:",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text("x: ${latest.x.toStringAsFixed(2)} m/s²"),
                      Text("y: ${latest.y.toStringAsFixed(2)} m/s²"),
                      Text("z: ${latest.z.toStringAsFixed(2)} m/s²"),
                    ],
                  ),
          ),

          const Divider(),

          // Przycisk eksportu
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
                      builder: (_) => AccSnapshotChartScreen(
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
                      builder: (_) => AccLiveChartScreen(
                        chartTitle: "Akcelerometr LIVE",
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

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SizedBox(
              child: OutlinedButton(
                child: const Text("RZUT W GÓRĘ LIVE (FREE FALL)", style: TextStyle(color: Colors.deepPurple)), 
                onPressed: () {                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FreeFallScreen(
                        chartTitle: "Detekcja Spadku",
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

          // Historia
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Historia (co ~0.1 s):",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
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
