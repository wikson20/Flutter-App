import 'package:flutter/material.dart';
import 'package:chart_sparkline/chart_sparkline.dart';

class UserAccSnapshotChartScreen extends StatelessWidget {
  final List<double> dataSeries;
  final String chartTitle;

  const UserAccSnapshotChartScreen({
    super.key,
    required this.dataSeries,
    required this.chartTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(chartTitle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ]
            ),
            child: SizedBox(
              height: 200.0,
              width: double.infinity,
              child: Sparkline(
                data: dataSeries,
                lineColor: Colors.indigoAccent,
                lineWidth: 3.0,
                fillMode: FillMode.below,
                fillGradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blueAccent.withOpacity(0.4), // Wyraźniejszy kolor u góry
                    Colors.green.withOpacity(0.0), // Zanika do przezroczystości na dole
                  ],
                ),
                pointsMode: PointsMode.all,
                pointSize: 4.0,
                pointColor: Colors.amber,

                
                gridLinesEnable: true,
                gridLineColor: Colors.grey,

                averageLine: true,
                //useCubicSmoothing: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}