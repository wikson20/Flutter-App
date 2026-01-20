import 'dart:async';
import 'package:chart_sparkline/chart_sparkline.dart';
import 'package:flutter/material.dart';

class GyroLiveChartScreen extends StatefulWidget {
  final List<double> Function() getSeries;
  final String chartTitle;
  const GyroLiveChartScreen({
    super.key,
    required this.getSeries,
    required this.chartTitle
    });

    @override
    State<GyroLiveChartScreen> createState() => _GyroLiveChartScreenState();
}

class _GyroLiveChartScreenState extends State<GyroLiveChartScreen> {
  Timer? _timer;

  int shakeCount = 0;
  bool wasAboveThreshold = false;
  DateTime? lastShakeTime;
  final double omegaThreshold = 4.0;
  final int cooldownMs = 500;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      final data = widget.getSeries();
      if (data.isNotEmpty) {
        final double val = data.last; 
        final DateTime now = DateTime.now();

        bool isAbove = val > omegaThreshold;

        if (isAbove && !wasAboveThreshold) {
          if (lastShakeTime == null || now.difference(lastShakeTime!).inMilliseconds > cooldownMs) {
            
            shakeCount++;
            lastShakeTime = now;
          }
        }
        wasAboveThreshold = isAbove;
      }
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
    final data = widget.getSeries();
    
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.chartTitle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Stack(
            children: [
              
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 200.0,
                  width: double.infinity,
                  child: Sparkline(
                    data: data,
                    
                    lineGradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.topRight,
                      colors: [
                        Colors.lightBlueAccent,
                        Colors.pinkAccent,
                      ],
                    ),
                    lineWidth: 3.0,
                    fillMode: FillMode.below,
                    fillGradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.topRight,
                      colors: [
                        Colors.yellow,
                        Colors.purpleAccent.withOpacity(0.5),
                      ],
                    ),
                    
                    pointsMode: PointsMode.last,
                    pointSize: 8.0,
                    pointColor: Colors.red,
                    
                    gridLinesEnable: true,
                    gridLineColor: Colors.grey.withOpacity(0.3),
                    averageLine: true,

                    useCubicSmoothing: true,
                  cubicSmoothingFactor: 0.2,
                  ),
                ),
              ),

              Positioned(
                top: 10,
                right: 50,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "SHAKES: $shakeCount",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}