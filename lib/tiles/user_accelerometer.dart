import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:sensors/tiles/user_accelerometer_detail_screen.dart';

class UserAccelerometerTile extends StatelessWidget {
  const UserAccelerometerTile({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const UserAccelerometerDetailScreen(),
          ),
        );
      },
      child: Card(
        color: Colors.indigo,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: StreamBuilder<UserAccelerometerEvent>(
            stream: userAccelerometerEventStream(),
            initialData: UserAccelerometerEvent(0, 0, 0),
            builder: (context, snapshot) {
              final e = snapshot.data!;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'User Accelerometer\n(bez grawitacji)',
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
