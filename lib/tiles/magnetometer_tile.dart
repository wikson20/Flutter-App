import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'magnetometer_detail_screen.dart';

class MagnetometerTile extends StatelessWidget {
  const MagnetometerTile({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MagnetometerDetailScreen(),
          ),
        );
      },
      child: Card(
        color: Colors.amber,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: StreamBuilder<MagnetometerEvent>(
            stream: magnetometerEventStream(),
            initialData: MagnetometerEvent(0, 0, 0),
            builder: (context, snapshot) {
              final e = snapshot.data!;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Magnetometr\n(µT)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('x: ${e.x.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white)),
                  Text('y: ${e.y.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white)),
                  Text('z: ${e.z.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap to open details →',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  )
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
