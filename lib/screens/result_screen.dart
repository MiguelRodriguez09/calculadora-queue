import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/history_item.dart';
import '../models/queue_models.dart';
import '../utils/formatters.dart';
import '../widgets/formula_block.dart';
import '../widgets/metric_card.dart';
import '../widgets/section_header.dart';
import '../services/export_service.dart';
import '../services/pdf_service.dart';

class ResultScreenArgs {
  final HistoryItem historyItem;

  const ResultScreenArgs({required this.historyItem});
}

class ResultScreen extends StatelessWidget {
  static const routeName = '/result';

  final ResultScreenArgs args;

  const ResultScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final item = args.historyItem;
    final result = item.result;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultados'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () => PdfService.shareReport(item),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => ExportService.shareCsv(item),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Modelo ${item.input.model == QueueModelType.mm1 ? 'M/M/1' : 'M/M/S'}',
              subtitle: item.input.describe(),
            ),
            const SizedBox(height: 12),
            _metricsGrid(result),
            const SizedBox(height: 20),
            _chartCard(context, result),
            const SizedBox(height: 20),
            const SectionHeader(
              title: 'Desarrollo matematico',
              subtitle: 'Formulas y sustitucion numerica.',
            ),
            const SizedBox(height: 12),
            FormulaBlock(title: 'Utilizacion (ρ)', steps: result.steps['rho']!),
            FormulaBlock(title: 'P0', steps: result.steps['p0']!),
            FormulaBlock(title: 'Lq', steps: result.steps['lq']!),
            FormulaBlock(title: 'L', steps: result.steps['l']!),
            FormulaBlock(title: 'Wq', steps: result.steps['wq']!),
            FormulaBlock(title: 'W', steps: result.steps['w']!),
            const SizedBox(height: 20),
            _interpretationCard(result.utilization),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => PdfService.shareReport(item),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Generar reporte PDF'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricsGrid(CalculationResult result) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        return GridView.count(
          crossAxisCount: isWide ? 3 : 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.4,
          children: [
            MetricCard(
              title: 'Utilizacion (ρ)',
              value: formatPercent(result.utilization),
            ),
            MetricCard(
              title: 'P0',
              value: formatNumber(result.p0),
            ),
            MetricCard(
              title: 'Lq',
              value: formatNumber(result.lq),
              subtitle: 'Clientes en cola',
            ),
            MetricCard(
              title: 'L',
              value: formatNumber(result.l),
              subtitle: 'Clientes en sistema',
            ),
            MetricCard(
              title: 'Wq',
              value: '${formatNumber(result.wqHours)} h',
              subtitle: '${formatNumber(result.wqHours * 60, decimals: 2)} min',
            ),
            MetricCard(
              title: 'W',
              value: '${formatNumber(result.wHours)} h',
              subtitle: '${formatNumber(result.wHours * 60, decimals: 2)} min',
            ),
          ],
        );
      },
    );
  }

  Widget _chartCard(BuildContext context, CalculationResult result) {
    final bars = [
      _bar('Lq', result.lq, Colors.teal),
      _bar('L', result.l, Colors.indigo),
      _bar('Wq', result.wqHours, Colors.orange),
      _bar('W', result.wHours, Colors.pink),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Graficas rapidas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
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
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= bars.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(bars[index].label),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(
                    bars.length,
                    (index) {
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: bars[index].value,
                            color: bars[index].color,
                            width: 18,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _interpretationCard(double utilization) {
    String message;
    if (utilization < 0.7) {
      message = 'El sistema tiene baja congestión y buena capacidad.';
    } else if (utilization < 0.85) {
      message = 'El sistema esta en un nivel medio. Monitorea la demanda.';
    } else {
      message = 'El sistema esta cerca del limite. Considera mas servidores.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline_rounded),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class _BarData {
  final String label;
  final double value;
  final Color color;

  const _BarData({
    required this.label,
    required this.value,
    required this.color,
  });
}

_BarData _bar(String label, double value, Color color) {
  return _BarData(label: label, value: value, color: color);
}
