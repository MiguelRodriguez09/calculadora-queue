import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/queue_models.dart';

class OptimizationChart extends StatelessWidget {
  final List<ServerScenario> scenarios;
  final int? recommendedServers;
  final Map<String, String>? percentageChanges;

  const OptimizationChart({
    super.key,
    required this.scenarios,
    this.recommendedServers,
    this.percentageChanges,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Comparacion de servidores',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Metricas vs Numero de servidores',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: _calculateGridInterval(scenarios),
                    verticalInterval: 1,
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: _calculateGridInterval(scenarios),
                        getTitlesWidget: (value, meta) {
                          return Text(
                            _formatAxisValue(value),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= scenarios.length) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            '${scenarios[index].servers}',
                            style: const TextStyle(fontSize: 11),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (scenarios.length - 1).toDouble(),
                  minY: 0,
                  maxY: _calculateMaxY(scenarios),
                  lineBarsData: [
                    _lineBar(
                      data: scenarios.map((s) => s.lq).toList(),
                      color: Colors.teal,
                      label: 'Lq',
                    ),
                    _lineBar(
                      data: scenarios.map((s) => s.l).toList(),
                      color: Colors.indigo,
                      label: 'L',
                    ),
                    _lineBar(
                      data: scenarios.map((s) => s.wqHours * 10).toList(),
                      color: Colors.orange,
                      label: 'Wq (x10)',
                    ),
                    _lineBar(
                      data: scenarios.map((s) => s.wHours * 10).toList(),
                      color: Colors.pink,
                      label: 'W (x10)',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _legend(),
            if (percentageChanges != null && percentageChanges!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _percentageChanges(context),
            ],
          ],
        ),
      ),
    );
  }

  LineChartBarData _lineBar({
    required List<double> data,
    required Color color,
    required String label,
  }) {
    return LineChartBarData(
      spots: List.generate(
        data.length,
        (index) => FlSpot(index.toDouble(), data[index]),
      ),
      isCurved: true,
      color: color,
      barWidth: 2.5,
      dotData: const FlDotData(show: true),
      belowBarData: BarAreaData(
        show: true,
        color: color.withOpacity(0.1),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.0),
          ],
        ),
      ),
    );
  }

  Widget _legend() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _legendItem('Lq', Colors.teal),
        _legendItem('L', Colors.indigo),
        _legendItem('Wq (x10)', Colors.orange),
        _legendItem('W (x10)', Colors.pink),
        if (recommendedServers != null)
          _legendItem('Recomendado: $recommendedServers servidores', Colors.green, isText: true),
      ],
    );
  }

  Widget _legendItem(String label, Color color, {bool isText = false}) {
    if (isText) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _percentageChanges(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mejora con configuracion recomendada:',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: percentageChanges!.entries.map((entry) {
              final isNegative = entry.value.startsWith('-');
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isNegative ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${entry.key}: ${entry.value}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isNegative ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  double _calculateGridInterval(List<ServerScenario> scenarios) {
    final maxY = _calculateMaxY(scenarios);
    if (maxY > 10) return 5;
    if (maxY > 5) return 2;
    if (maxY > 2) return 1;
    return 0.5;
  }

  double _calculateMaxY(List<ServerScenario> scenarios) {
    double max = 0;
    for (final scenario in scenarios) {
      max = max.max(scenario.l);
      max = max.max(scenario.lq);
      max = max.max(scenario.wHours * 10);
      max = max.max(scenario.wqHours * 10);
    }
    return max * 1.2;
  }

  String _formatAxisValue(double value) {
    if (value >= 10) {
      return value.toStringAsFixed(0);
    } else if (value >= 1) {
      return value.toStringAsFixed(1);
    } else {
      return value.toStringAsFixed(2);
    }
  }
}

extension on double {
  double max(double other) => this > other ? this : other;
}
