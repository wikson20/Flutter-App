import 'dart:async';
import 'package:chart_sparkline/chart_sparkline.dart';
import 'package:flutter/material.dart';

class FreeFallScreen extends StatefulWidget {
  final List<double> Function() getSeries;
  final String chartTitle;

  const FreeFallScreen({
    super.key,
    required this.getSeries,
    required this.chartTitle,
  });

  @override
  State<FreeFallScreen> createState() => _FreeFallScreenState();
}

class _FreeFallScreenState extends State<FreeFallScreen> {
  Timer? _timer;

  double lastHeight = 0.0;
  bool inFreeFall = false;
  DateTime? tStart;
  
  double gStartThreshold = 0.3;
  final double gEndThreshold = 1.2;
  final double minDt = 0.15;
  final double g0 = 9.81;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      final data = widget.getSeries();
      
      if (data.isNotEmpty) {
        final double val = data.last;
        double g = val / g0; 
        
        DateTime now = DateTime.now();

        if (!inFreeFall && g < gStartThreshold) {
          inFreeFall = true;
          tStart = now;
        }

        if (inFreeFall && g > gEndThreshold) {
          inFreeFall = false;
          
          if (tStart != null) {
            double dt = now.difference(tStart!).inMilliseconds / 1000.0;
            
            if (dt >= minDt) {
              double h = 0.5 * g0 * dt * dt;
              
              lastHeight = h;
            }
          }
        }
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
        backgroundColor: Colors.purpleAccent.withOpacity(0.2),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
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
                      child: Sparkline(
                        data: data,
                        lineGradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.topRight,
                          colors: [Colors.purpleAccent, Colors.deepPurple],
                        ),
                        lineWidth: 3.0,
                        fillMode: FillMode.below,
                        fillGradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.topRight,
                          colors: [
                            Colors.purple.withOpacity(0.4),
                            Colors.blue.withOpacity(0.1),
                          ],
                        ),
                        pointsMode: PointsMode.last,
                        pointSize: 8.0,
                        pointColor: Colors.deepPurple,
                        gridLinesEnable: true,
                        averageLine: true,
                      ),
                    ),
                  ),

                  Positioned(
                    top: 10,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                          "HEIGHT: ${lastHeight.toStringAsFixed(2)} m",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Czułość (Próg startu)",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${gStartThreshold.toStringAsFixed(2)} g",
                        style: const TextStyle(
                          fontSize: 16, 
                          fontWeight: FontWeight.bold, 
                          color: Colors.deepPurple
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Slider(
                    value: gStartThreshold,
                    min: 0.05,
                    max: 0.8, 
                    divisions: 15,
                    activeColor: Colors.deepPurple,
                    label: gStartThreshold.toStringAsFixed(2),
                    onChanged: (double value) {
                      setState(() {
                        gStartThreshold = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}