import 'package:flutter/material.dart';
import 'package:sensors/tiles/accel_gyro_detail_screen.dart';
import 'package:sensors_plus/sensors_plus.dart';

class AccelGyroTile extends StatelessWidget {
  const AccelGyroTile({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AccelGyroDetailScreen(),
          ),
        );
      },
      child: Card(
        color: Colors.cyan,
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Ruch urządzenia',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 16),

              /// ===== AKCELEROMETR =====
              StreamBuilder<AccelerometerEvent>(
                stream: accelerometerEventStream(),
                initialData: AccelerometerEvent(0, 0, 0),
                builder: (context, snapshot) {
                  final a = snapshot.data!;
                  return Column(
                    children: [
                      const Text(
                        'Akcelerometr (m/s²)',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'x: ${a.x.toStringAsFixed(2)}   '
                        'y: ${a.y.toStringAsFixed(2)}   '
                        'z: ${a.z.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 12),

              /// ===== ŻYROSKOP =====
              StreamBuilder<GyroscopeEvent>(
                stream: gyroscopeEventStream(),
                initialData: GyroscopeEvent(0, 0, 0),
                builder: (context, snapshot) {
                  final g = snapshot.data!;
                  return Column(
                    children: [
                      const Text(
                        'Żyroskop (rad/s)',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'x: ${g.x.toStringAsFixed(2)}   '
                        'y: ${g.y.toStringAsFixed(2)}   '
                        'z: ${g.z.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 10),

              const Text(
                'Tap to open details →',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
