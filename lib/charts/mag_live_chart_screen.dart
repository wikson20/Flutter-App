import 'dart:async';
import 'package:chart_sparkline/chart_sparkline.dart';
import 'package:flutter/material.dart';

class MagLiveChartScreen extends StatefulWidget {
  final List<double> Function() getSeries;
  final String chartTitle;
  const MagLiveChartScreen({
    super.key,
    required this.getSeries,
    required this.chartTitle
    });

    @override
    State<MagLiveChartScreen> createState() => _MagLiveChartScreenState();
}

class _MagLiveChartScreenState extends State<MagLiveChartScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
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
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black,
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: SizedBox(
              height: 200.0,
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
                gridLineColor: Colors.grey,

                averageLine: true,
                useCubicSmoothing: true,
                cubicSmoothingFactor: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}