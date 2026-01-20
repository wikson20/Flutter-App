import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'accelerometer_detail_screen.dart';

class AccelerometerTile extends StatelessWidget {
  const AccelerometerTile({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // onTap to funkcja, która wykona się, gdy użytkownik dotknie (kliknie) ten element
      onTap: () {
        // Navigator.push() służy do przejścia na nowy ekran.
        // Flutter traktuje ekrany jak stos kart – push() dokłada nową kartę (nowy ekran) na wierzch.
        Navigator.push(
          context,  
          // MaterialPageRoute to standardowy sposób otwierania nowej strony
          // z animacją zgodną z Material Design.
          MaterialPageRoute(
            // builder to funkcja, która tworzy ("buduje") nowy ekran.
            // (_) oznacza, że przyjmujemy parametr (context), ale go nie wykorzystujemy.
            builder: (_) => const AccelerometerDetailScreen(),
            // builder: (_) => const AccelerometerDetailExportScreen(),
            // => to tzw. "arrow function", skrócony zapis: return AccelerometerDetailScreen();
          ),
        );
      },
    child: Card(
      color: Colors.teal,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: StreamBuilder<AccelerometerEvent>(
          stream: accelerometerEventStream(),
          initialData: AccelerometerEvent(0, 0, 0),
          builder: (context, snapshot) {
            final e = snapshot.data!;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Akcelerometr\n(m/s2)',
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
          }
        ),
      )
    ),
    );
  }
}