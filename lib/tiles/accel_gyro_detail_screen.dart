import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sensors/charts/dual_charts_screen.dart';

class AccelGyroDetailScreen extends StatefulWidget {
  const AccelGyroDetailScreen({super.key});

  @override
  State<AccelGyroDetailScreen> createState() => _AccelGyroScreenState();
}

/// Pojedyncza próbka (oba sensory)
class _AccelGyroSample {
  final DateTime time;
  final AccelerometerEvent accel;
  final GyroscopeEvent gyro;

  _AccelGyroSample({
    required this.time,
    required this.accel,
    required this.gyro,
  });
}

class _AccelGyroScreenState extends State<AccelGyroDetailScreen> {
  final List<_AccelGyroSample> _log = [];

  StreamSubscription<AccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  AccelerometerEvent? _latestAcc;
  GyroscopeEvent? _latestGyro;

  DateTime? _lastAdded;

  @override
  void initState() {
    super.initState();

    _accSub = accelerometerEventStream().listen((event) {
      _latestAcc = event;
      _tryAddCombinedSample();
    });

    _gyroSub = gyroscopeEventStream().listen((event) {
      _latestGyro = event;
      _tryAddCombinedSample();
    });
  }

  void _tryAddCombinedSample() {
    final acc = _latestAcc;
    final gyro = _latestGyro;

    if (acc == null || gyro == null) return;

    final now = DateTime.now();

    // throttling – co 1 ms
    if (_lastAdded == null ||
        now.difference(_lastAdded!).inMilliseconds >= 1) {
      _lastAdded = now;

      setState(() {
        _log.insert(
          0,
          _AccelGyroSample(
            time: now,
            accel: _latestAcc!,
            gyro: _latestGyro!,
          ),
        );

        if (_log.length > 1000) _log.removeLast();
      });
    }
  }

  double _calcMagnitude(double x, double y, double z) {
    return sqrt(x * x + y * y + z * z);
  }

  // Eksport do pliku
  Future<void> _exportToFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/motion_export.txt');

    final buffer = StringBuffer();
    buffer.writeln('=== LOG AKCELEROMETR + ŻYROSKOP ===');
    buffer.writeln(
        'czas; ax; ay; az; gx; gy; gz');

    for (final s in _log) {
      buffer.writeln(
        '${s.time.toIso8601String()}; '
        '${s.accel.x.toStringAsFixed(3)}; '
        '${s.accel.y.toStringAsFixed(3)}; '
        '${s.accel.z.toStringAsFixed(3)}; '
        '${s.gyro.x.toStringAsFixed(3)}; '
        '${s.gyro.y.toStringAsFixed(3)}; '
        '${s.gyro.z.toStringAsFixed(3)}'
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
    _accSub?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latest = _log.isNotEmpty ? _log.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ruch urządzenia - szczegóły"),
      ),
      body: Column(
        children: [
          /// Aktualne dane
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
                      Text(
                        "ACC  x: ${latest.accel.x.toStringAsFixed(2)}  "
                        "y: ${latest.accel.y.toStringAsFixed(2)}  "
                        "z: ${latest.accel.z.toStringAsFixed(2)} m/s²",
                      ),
                      Text(
                        "GYRO x: ${latest.gyro.x.toStringAsFixed(2)}  "
                        "y: ${latest.gyro.y.toStringAsFixed(2)}  "
                        "z: ${latest.gyro.z.toStringAsFixed(2)} rad/s",
                      ),
                    ],
                  ),
          ),

          const Divider(),

          /// Eksport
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

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                // Przycisk SNAPSHOT
                SizedBox(
                  child: OutlinedButton(
                    child: const Text("WYKRESY SNAPSHOT (ACC+GYRO)"),
                    onPressed: () {
                      if (_log.isEmpty) return;

                      // Przygotowanie danych (mapowanie na moduł wektora)
                      final accSeries = _log.map((s) => 
                        _calcMagnitude(s.accel.x, s.accel.y, s.accel.z)
                      ).toList().reversed.toList();

                      final gyroSeries = _log.map((s) => 
                        _calcMagnitude(s.gyro.x, s.gyro.y, s.gyro.z)
                      ).toList().reversed.toList();

                      // Przejście do ekranu z dwoma wykresami
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DualSnapshotChartScreen(
                            accData: accSeries,
                            gyroData: gyroSeries,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 8),

                // Przycisk LIVE
                SizedBox(
                  child: OutlinedButton(
                    child: const Text("WYKRESY LIVE (ACC+GYRO)", style: TextStyle(color: Colors.red)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DualLiveChartScreen(
                            // Przekazujemy funkcje, które będą wywoływane co 100ms przez Timer
                            getAccSeries: () => _log.map((s) => 
                              _calcMagnitude(s.accel.x, s.accel.y, s.accel.z)
                            ).toList().reversed.toList(),
                            
                            getGyroSeries: () => _log.map((s) => 
                              _calcMagnitude(s.gyro.x, s.gyro.y, s.gyro.z)
                            ).toList().reversed.toList(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          /// Historia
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
                final s = _log[index];
                final t =
                    "${s.time.hour.toString().padLeft(2, '0')}:"
                    "${s.time.minute.toString().padLeft(2, '0')}:"
                    "${s.time.second.toString().padLeft(2, '0')}";

                return ListTile(
                  dense: true,
                  title: Text(
                    "ACC (${s.accel.x.toStringAsFixed(2)}, "
                    "${s.accel.y.toStringAsFixed(2)}, "
                    "${s.accel.z.toStringAsFixed(2)})  |  "
                    "GYRO (${s.gyro.x.toStringAsFixed(2)}, "
                    "${s.gyro.y.toStringAsFixed(2)}, "
                    "${s.gyro.z.toStringAsFixed(2)})",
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
