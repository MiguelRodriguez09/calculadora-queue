import 'package:intl/intl.dart';

String formatNumber(double value, {int decimals = 4}) {
  final fixed = value.toStringAsFixed(decimals);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

String formatDate(DateTime dateTime) {
  final formatter = DateFormat('dd/MM/yyyy HH:mm');
  return formatter.format(dateTime);
}

String formatPercent(double value) {
  return '${formatNumber(value * 100, decimals: 2)}%';
}
