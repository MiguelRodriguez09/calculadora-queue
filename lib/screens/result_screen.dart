import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_item.dart';
import '../models/queue_models.dart';
import '../services/ai_service.dart';
import '../services/queue_calculator.dart';
import '../utils/formatters.dart';
import '../widgets/formula_block.dart';
import '../widgets/metric_card.dart';
import '../widgets/optimization_chart.dart';
import '../widgets/section_header.dart';
import '../services/export_service.dart';
import '../services/pdf_service.dart';

class ResultScreenArgs {
  final HistoryItem historyItem;

  const ResultScreenArgs({required this.historyItem});
}

class ResultScreen extends StatefulWidget {
  static const routeName = '/result';

  final ResultScreenArgs args;

  const ResultScreen({super.key, required this.args});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  List<ServerScenario>? _scenarios;
  OptimizationAnalysis? _analysis;
  bool _isLoadingAnalysis = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOptimizationAnalysis();
  }

  Future<void> _loadOptimizationAnalysis() async {
    final item = widget.args.historyItem;
    if (item.input.model != QueueModelType.mms) {
      return;
    }

    setState(() => _isLoadingAnalysis = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final apiKey = prefs.getString('gemini_api_key');

      final scenarios = QueueCalculator.computeForServerRange(
        item.input,
        minServers: 1,
        maxServers: item.input.servers + 4,
      );

      setState(() => _scenarios = scenarios);

      if (apiKey != null && apiKey.isNotEmpty) {
        try {
          final aiService = AIService(apiKey: apiKey);
          final analysis = await aiService.generateOptimizationAnalysis(scenarios);
          if (mounted) {
            setState(() => _analysis = analysis);
          }
        } catch (e) {
          // Silently fail - don't show error for AI analysis
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingAnalysis = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.args.historyItem;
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
            if (_scenarios != null && _scenarios!.isNotEmpty) ...[
              const SizedBox(height: 20),
              OptimizationChart(
                scenarios: _scenarios!,
                recommendedServers: _analysis?.recommendedServers,
                percentageChanges: _analysis?.percentageChanges,
              ),
            ],
            if (_analysis != null) ...[
              const SizedBox(height: 20),
              _aiRecommendationCard(),
            ],
            if (_isLoadingAnalysis) ...[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
            ],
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
          childAspectRatio: 1.6,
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

  Widget _aiRecommendationCard() {
    if (_analysis == null) return const SizedBox.shrink();

    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.auto_awesome,
                color: Colors.green.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recomendacion de optimizacion',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _analysis!.aiRecommendation,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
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
