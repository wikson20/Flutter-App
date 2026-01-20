import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:math';

class ColouredMagnetometerTile extends StatelessWidget {
  const ColouredMagnetometerTile({super.key});

  Color _getColorForField(double strength) {
    if (strength < 30) {
      return Colors.green; // słabe pole magnetyczne
    } else if (strength < 60) {
      return Colors.orange; // umiarkowane
    } else {
      return Colors.red; // silne pole magnetyczne
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MagnetometerEvent>(
      stream: magnetometerEventStream(),
      initialData: MagnetometerEvent(0, 0, 0),
      builder: (context, snapshot) {
        final e = snapshot.data!;
        final double strength =
            sqrt(e.x * e.x + e.y * e.y + e.z * e.z); // całkowite natężenie

        final Color tileColor = _getColorForField(strength);

        return Card(
          color: tileColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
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
                const SizedBox(height: 10),
                Text(
                  'Siła: ${strength.toStringAsFixed(2)} µT',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
