import 'package:flutter/material.dart';
import 'package:sensors/dashboard_screen.dart';
import 'start_screen.dart';
//import 'dashboard_screen.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IoT Sensors Dashboard',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white, 
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: StartScreen(
        onStart: (context) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DashboardScreen(),
            ),
          );
        },
      ) 
    ),
  );
}
