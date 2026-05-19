import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/history_item.dart';
import '../utils/formatters.dart';

class ExportService {
  static Future<void> shareCsv(HistoryItem item) async {
    final buffer = StringBuffer();
    buffer.writeln('Metric,Value');
    buffer.writeln('Utilizacion,${formatNumber(item.result.utilization)}');
    buffer.writeln('P0,${formatNumber(item.result.p0)}');
    buffer.writeln('Lq,${formatNumber(item.result.lq)}');
    buffer.writeln('L,${formatNumber(item.result.l)}');
    buffer.writeln('Wq (horas),${formatNumber(item.result.wqHours)}');
    buffer.writeln('W (horas),${formatNumber(item.result.wHours)}');

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/QueueCalc-${item.id}.csv');
    await file.writeAsString(buffer.toString());

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Resultados de QueueCalc',
    );
  }
}
