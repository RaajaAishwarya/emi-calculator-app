import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PrincipalInterestPieChart extends StatefulWidget {
  final double principal;
  final double interest;

  const PrincipalInterestPieChart({
    super.key,
    required this.principal,
    required this.interest,
  });

  @override
  State<PrincipalInterestPieChart> createState() => _PrincipalInterestPieChartState();
}

class _PrincipalInterestPieChartState extends State<PrincipalInterestPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.5,
      child: PieChart(
        PieChartData(
          pieTouchData: PieTouchData(
            touchCallback: (FlTouchEvent event, pieTouchResponse) {
              setState(() {
                if (!event.isInterestedForInteractions ||
                    pieTouchResponse == null ||
                    pieTouchResponse.touchedSection == null) {
                  touchedIndex = -1;
                  return;
                }
                touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
              });
            },
          ),
          borderData: FlBorderData(show: false),
          sectionsSpace: 4,
          centerSpaceRadius: 50,
          sections: showingSections(),
        ),
      ),
    );
  }

  List<PieChartSectionData> showingSections() {
    return List.generate(2, (i) {
      final isTouched = i == touchedIndex;
      final fontSize = isTouched ? 20.0 : 12.0;
      final radius = isTouched ? 70.0 : 60.0;
      const shadows = [Shadow(color: Colors.black, blurRadius: 2)];

      switch (i) {
        case 0:
          return PieChartSectionData(
            color: const Color(0xFF00E5FF),
            value: widget.principal,
            title: isTouched ? '${(widget.principal / (widget.principal + widget.interest) * 100).toStringAsFixed(1)}%' : 'Principal',
            radius: radius,
            titleStyle: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              shadows: shadows,
            ),
          );
        case 1:
          return PieChartSectionData(
            color: const Color(0xFF9D00FF),
            value: widget.interest,
            title: isTouched ? '${(widget.interest / (widget.principal + widget.interest) * 100).toStringAsFixed(1)}%' : 'Interest',
            radius: radius,
            titleStyle: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: shadows,
            ),
          );
        default:
          throw Error();
      }
    });
  }
}

class BalanceLineChart extends StatelessWidget {
  final List<double> balances;

  const BalanceLineChart({super.key, required this.balances});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: balances.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), e.value);
              }).toList(),
              isCurved: true,
              color: const Color(0xFF00E5FF),
              barWidth: 4,
              shadow: const Shadow(color: Color(0xFF00E5FF), blurRadius: 10),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [const Color(0xFF00E5FF).withValues(alpha: 0.3), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
