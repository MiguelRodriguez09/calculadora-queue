import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/history_item.dart';
import '../models/queue_models.dart';
import '../utils/formatters.dart';

class PdfService {
  static Future<void> shareReport(HistoryItem item) async {
    final doc = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            pw.Text('QueueCalc',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                )),
            pw.SizedBox(height: 8),
            pw.Text('Reporte de teoria de colas'),
            pw.SizedBox(height: 12),
            pw.Text('Fecha y hora: ${dateFormat.format(item.timestamp)}'),
            pw.SizedBox(height: 12),
            _sectionTitle('Modelo'),
            pw.Text(item.input.model == QueueModelType.mm1 ? 'M/M/1' : 'M/M/S'),
            pw.SizedBox(height: 12),
            _sectionTitle('Datos ingresados'),
            pw.Text(item.input.describe()),
            pw.SizedBox(height: 12),
            _sectionTitle('Resultados'),
            _metricRow('Utilizacion (ρ)', formatNumber(item.result.utilization)),
            _metricRow('P0', formatNumber(item.result.p0)),
            _metricRow('Lq', formatNumber(item.result.lq)),
            _metricRow('L', formatNumber(item.result.l)),
            _metricRow('Wq (horas)', formatNumber(item.result.wqHours)),
            _metricRow('W (horas)', formatNumber(item.result.wHours)),
            pw.SizedBox(height: 12),
            _sectionTitle('Desarrollo matematico'),
            _stepsBlock('Utilizacion', item.result.steps['rho'] ?? []),
            _stepsBlock('P0', item.result.steps['p0'] ?? []),
            _stepsBlock('Lq', item.result.steps['lq'] ?? []),
            _stepsBlock('L', item.result.steps['l'] ?? []),
            _stepsBlock('Wq', item.result.steps['wq'] ?? []),
            _stepsBlock('W', item.result.steps['w'] ?? []),
            pw.SizedBox(height: 12),
            _sectionTitle('Interpretacion'),
            pw.Text(_interpretation(item.result.utilization)),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'QueueCalc-${item.id}.pdf',
    );
  }

  static pw.Widget _sectionTitle(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
    );
  }

  static pw.Widget _metricRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label),
        pw.Text(value),
      ],
    );
  }

  static pw.Widget _stepsBlock(String title, List<String> steps) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ...steps.map((step) => pw.Text(step)).toList(),
        pw.SizedBox(height: 6),
      ],
    );
  }

  static String _interpretation(double utilization) {
    if (utilization < 0.7) {
      return 'El sistema opera con margen amplio. La congestión es baja.';
    }
    if (utilization < 0.85) {
      return 'El sistema esta en una zona media. Se recomienda monitorear.';
    }
    return 'El sistema esta altamente utilizado. Es probable que haya colas.';
  }
}
