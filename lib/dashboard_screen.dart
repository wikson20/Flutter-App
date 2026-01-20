import 'package:flutter/material.dart';
import 'package:sensors/tiles/accel_gyro_tile.dart';
import 'package:sensors/tiles/coloured_magnetometer_tile.dart';
import 'package:sensors/tiles/magnetometer_tile.dart';
import 'package:sensors/tiles/user_accelerometer.dart';
//import 'package:sensors_plus/sensors_plus.dart';
import 'tiles/accelerometer_tile.dart';
import 'tiles/gyroscope_tile.dart';
import 'tiles/battery_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensors Dashboard', style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 2,
        padding: EdgeInsets.all(10),
        children: [
          AccelerometerTile(),
          MagnetometerTile(),
          GyroscopeTile(),
          ColouredMagnetometerTile(),
          UserAccelerometerTile(),
          BatteryTile(),
          AccelGyroTile(),
          Card(color: Colors.lime),
        ],
      )
    );
  }
}