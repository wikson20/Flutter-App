import 'dart:async';
import 'package:chart_sparkline/chart_sparkline.dart';
import 'package:flutter/material.dart';

class UserAccLiveChartScreen extends StatefulWidget {
  final List<double> Function() getSeries;
  final String chartTitle;
  const UserAccLiveChartScreen({
    super.key,
    required this.getSeries,
    required this.chartTitle
    });

    @override
    State<UserAccLiveChartScreen> createState() => _UserAccLiveChartScreenState();
}

class _UserAccLiveChartScreenState extends State<UserAccLiveChartScreen> {
  Timer? _timer;

  int stepCount = 0;
  bool wasAboveThreshold = false;
  DateTime? lastStepTime;
  final double stepThreshold = 1.2;
  final int cooldownMs = 300;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      final data = widget.getSeries();
      if (data.isNotEmpty) {
        final double val = data.last; 
        final DateTime now = DateTime.now();

        bool isAbove = val > stepThreshold;

        if (isAbove && !wasAboveThreshold) {
          if (lastStepTime == null || now.difference(lastStepTime!).inMilliseconds > cooldownMs) {
            
            stepCount++;
            lastStepTime = now;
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
                      Colors.deepOrangeAccent,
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
                    "SHAKES: $stepCount",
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