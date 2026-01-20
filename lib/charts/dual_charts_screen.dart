import 'dart:async';
import 'package:flutter/material.dart';
import 'package:chart_sparkline/chart_sparkline.dart';

// ==========================================
// 1. EKRAN SNAPSHOT (STATYCZNY)
// ==========================================
class DualSnapshotChartScreen extends StatelessWidget {
  final List<double> accData;
  final List<double> gyroData;

  const DualSnapshotChartScreen({
    super.key,
    required this.accData,
    required this.gyroData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(title: const Text("Snapshot: Acc + Gyro")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              
              // --- WYKRES 1: AKCELEROMETR ---
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Akcelerometr",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigoAccent),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 150.0,
                      child: Sparkline(
                        data: accData, // Dane akcelerometru
                        lineColor: Colors.indigoAccent,
                        lineWidth: 3.0,
                        fillMode: FillMode.below,
                        fillColor: Colors.indigoAccent.withOpacity(0.2),
                        pointsMode: PointsMode.all,
                        pointSize: 3.0,
                        pointColor: Colors.indigoAccent,
                        useCubicSmoothing: true,
                        enableGridLines: true,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20), // Odstęp

              // --- WYKRES 2: ŻYROSKOP ---
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Żyroskop",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orangeAccent),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 150.0,
                      child: Sparkline(
                        data: gyroData, // Dane żyroskopu
                        lineColor: Colors.orangeAccent,
                        lineWidth: 3.0,
                        fillMode: FillMode.below,
                        fillColor: Colors.orangeAccent.withOpacity(0.2),
                        pointsMode: PointsMode.all,
                        pointSize: 3.0,
                        pointColor: Colors.orangeAccent,
                        useCubicSmoothing: true,
                        enableGridLines: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. EKRAN LIVE (ŻYWY)
// ==========================================
class DualLiveChartScreen extends StatefulWidget {
  final List<double> Function() getAccSeries;
  final List<double> Function() getGyroSeries;

  const DualLiveChartScreen({
    super.key,
    required this.getAccSeries,
    required this.getGyroSeries,
  });

  @override
  State<DualLiveChartScreen> createState() => _DualLiveChartScreenState();
}

class _DualLiveChartScreenState extends State<DualLiveChartScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Odświeżanie co 100ms
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("LIVE: Acc + Gyro"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 10,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Akcelerometr LIVE",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 150.0,
                      child: Sparkline(
                        data: widget.getAccSeries(), // Pobieramy dane funkcją
                        lineColor: Colors.redAccent,
                        lineWidth: 3.0,
                        fillMode: FillMode.below,
                        fillColor: Colors.redAccent.withAlpha(50),
                        pointsMode: PointsMode.last,
                        pointSize: 6.0,
                        pointColor: Colors.redAccent,
                        useCubicSmoothing: true,
                        gridLinesEnable: true,
                        averageLine: true,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 10,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Żyroskop LIVE",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 150.0,
                      child: Sparkline(
                        data: widget.getGyroSeries(), // Pobieramy dane funkcją
                        lineColor: Colors.blueAccent,
                        lineWidth: 3.0,
                        fillMode: FillMode.below,
                        fillColor: Colors.blueAccent.withAlpha(50),
                        pointsMode: PointsMode.last,
                        pointSize: 6.0,
                        pointColor: Colors.blueAccent,
                        useCubicSmoothing: true,
                        gridLinesEnable: true,
                        averageLine: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}