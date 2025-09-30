import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../config/colors/app_colors.dart';


class ApplicationChart extends StatelessWidget {
  final List<BarChartGroupData> chartData;
  final List<String> bottomTitles;

  const ApplicationChart({
    Key? key,
    required this.chartData,
    required this.bottomTitles,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 350,
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Weekly Applications",
            style: TextStyle(
                color: AppColors.textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (chartData.map((d) => d.barRods.first.toY).reduce((a, b) => a > b ? a : b) * 1.2) + 1, // Dynamic max Y
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(

                
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Text(
                        bottomTitles[value.toInt()],
                        style: const TextStyle(color: AppColors.hintColor, fontSize: 12),
                      ),
                      reservedSize: 38,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value % 2 == 0) { // Show only even numbers to avoid clutter
                          return Text(value.toInt().toString(), style: const TextStyle(color: AppColors.hintColor, fontSize: 12));
                        }
                        return const Text('');
                      },
                      reservedSize: 30,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (value) => const FlLine(
                    color: AppColors.darkGrey,
                    strokeWidth: 0.5,
                  ),
                ),
                barGroups: chartData,
              ),
            ),
          ),
        ],
      ),
    );
  }
}