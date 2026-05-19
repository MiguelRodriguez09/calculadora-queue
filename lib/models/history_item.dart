import 'queue_models.dart';

class HistoryItem {
  final String id;
  final DateTime timestamp;
  final QueueInput input;
  final CalculationResult result;

  const HistoryItem({
    required this.id,
    required this.timestamp,
    required this.input,
    required this.result,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'model': input.model.name,
      'lambda': input.lambda,
      'mu': input.mu,
      'servers': input.servers,
      'lambdaUnit': input.lambdaUnit.name,
      'muUnit': input.muUnit.name,
      'lambdaPerHour': result.lambdaPerHour,
      'muPerHour': result.muPerHour,
      'utilization': result.utilization,
      'p0': result.p0,
      'lq': result.lq,
      'l': result.l,
      'wqHours': result.wqHours,
      'wHours': result.wHours,
      'steps': result.steps,
    };
  }

  static HistoryItem fromJson(Map<String, dynamic> json) {
    final model = QueueModelType.values.firstWhere(
      (value) => value.name == json['model'],
    );
    final lambdaUnit = RateUnit.values.firstWhere(
      (value) => value.name == json['lambdaUnit'],
    );
    final muUnit = RateUnit.values.firstWhere(
      (value) => value.name == json['muUnit'],
    );
    final input = QueueInput(
      model: model,
      lambda: (json['lambda'] as num).toDouble(),
      mu: (json['mu'] as num).toDouble(),
      servers: (json['servers'] as num).toInt(),
      lambdaUnit: lambdaUnit,
      muUnit: muUnit,
    );
    final steps = (json['steps'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, List<String>.from(value as List)),
    );
    final result = CalculationResult(
      model: model,
      lambdaPerHour: (json['lambdaPerHour'] as num).toDouble(),
      muPerHour: (json['muPerHour'] as num).toDouble(),
      servers: (json['servers'] as num).toInt(),
      utilization: (json['utilization'] as num).toDouble(),
      p0: (json['p0'] as num).toDouble(),
      lq: (json['lq'] as num).toDouble(),
      l: (json['l'] as num).toDouble(),
      wqHours: (json['wqHours'] as num).toDouble(),
      wHours: (json['wHours'] as num).toDouble(),
      steps: steps,
    );

    return HistoryItem(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      input: input,
      result: result,
    );
  }
}
