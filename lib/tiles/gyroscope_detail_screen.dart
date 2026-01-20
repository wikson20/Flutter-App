import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:sensors/charts/gyro_snapshot_screen.dart';
import 'package:sensors/charts/gyro_live_chart_screen.dart';
import 'dart:math';

// Ekran szczegółowy żyroskopu
class GyroscopeDetailScreen extends StatefulWidget {
  const GyroscopeDetailScreen({super.key});

  @override
  State<GyroscopeDetailScreen> createState() => _GyroscopeDetailScreenState();
}

// Klasa pomocnicza – zapis pojedynczej próbki
class _GyroSample {
  final DateTime time;            // czas odebrania próbki
  final GyroscopeEvent event;     // wartości x/y/z

  _GyroSample({required this.time, required this.event});
}

class _GyroscopeDetailScreenState extends State<GyroscopeDetailScreen> {
  final List<_GyroSample> _log = [];                // lista próbek
  StreamSubscription<GyroscopeEvent>? _sub;         // subskrypcja sensora
  DateTime? _lastAdded;                             // timestamp ostatniego wpisu

  @override
  void initState() {
    super.initState();

    // Subskrybowanie strumienia żyroskopu
    _sub = gyroscopeEventStream().listen((event) {
      final now = DateTime.now();

      // Throttling – zapisujemy co ~100 ms
      if (_lastAdded == null ||
          now.difference(_lastAdded!).inMilliseconds >= 100) {
        _lastAdded = now;

        setState(() {
          _log.insert(0, _GyroSample(time: now, event: event));
          if (_log.length > 1000) _log.removeLast();
        });
      }
    });
  }


  Future<void> _exportToFile() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/gyroscope_export.txt');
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
    _sub?.cancel(); // zatrzymujemy odbiór danych
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latest = _log.isNotEmpty ? _log.first.event : null;

    return Scaffold(
      appBar: AppBar(title: const Text("Żyroskop - szczegóły")),
      body: Column(
        children: [
          // Aktualna wartość live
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
                      Text("x: ${latest.x.toStringAsFixed(2)} rad/s"),
                      Text("y: ${latest.y.toStringAsFixed(2)} rad/s"),
                      Text("z: ${latest.z.toStringAsFixed(2)} rad/s"),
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
                      builder: (_) => GyroSnapshotChartScreen(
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
                      builder: (_) => GyroLiveChartScreen(
                        chartTitle: "Żyroskop LIVE",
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