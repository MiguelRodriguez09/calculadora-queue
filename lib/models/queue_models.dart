import '../utils/formatters.dart';

enum QueueModelType {
  mm1,
  mms,
}

enum RateUnit {
  perHour,
  perMinute,
  perSecond,
}

extension RateUnitX on RateUnit {
  String get label {
    switch (this) {
      case RateUnit.perHour:
        return 'por hora';
      case RateUnit.perMinute:
        return 'por minuto';
      case RateUnit.perSecond:
        return 'por segundo';
    }
  }

  double toPerHour(double value) {
    switch (this) {
      case RateUnit.perHour:
        return value;
      case RateUnit.perMinute:
        return value * 60;
      case RateUnit.perSecond:
        return value * 3600;
    }
  }
}

class QueueInput {
  final QueueModelType model;
  final double lambda;
  final double mu;
  final int servers;
  final RateUnit lambdaUnit;
  final RateUnit muUnit;

  const QueueInput({
    required this.model,
    required this.lambda,
    required this.mu,
    required this.servers,
    required this.lambdaUnit,
    required this.muUnit,
  });

  double get lambdaPerHour => lambdaUnit.toPerHour(lambda);
  double get muPerHour => muUnit.toPerHour(mu);

  String describe() {
    final lambdaLabel = '${formatNumber(lambda)} ${lambdaUnit.label}';
    final muLabel = '${formatNumber(mu)} ${muUnit.label}';
    if (model == QueueModelType.mm1) {
      return 'λ = $lambdaLabel, μ = $muLabel';
    }
    return 'λ = $lambdaLabel, μ = $muLabel, s = $servers';
  }
}

class CalculationResult {
  final QueueModelType model;
  final double lambdaPerHour;
  final double muPerHour;
  final int servers;
  final double utilization;
  final double p0;
  final double lq;
  final double l;
  final double wqHours;
  final double wHours;
  final Map<String, List<String>> steps;

  const CalculationResult({
    required this.model,
    required this.lambdaPerHour,
    required this.muPerHour,
    required this.servers,
    required this.utilization,
    required this.p0,
    required this.lq,
    required this.l,
    required this.wqHours,
    required this.wHours,
    required this.steps,
  });
}

class CustomAIContext {
  final String systemTitle;
  final String lambdaLabel;
  final String muLabel;
  final String serverLabel;

  const CustomAIContext({
    required this.systemTitle,
    required this.lambdaLabel,
    required this.muLabel,
    required this.serverLabel,
  });

  factory CustomAIContext.fromJson(Map<String, dynamic> json) {
    return CustomAIContext(
      systemTitle: json['systemTitle'] as String,
      lambdaLabel: json['lambdaLabel'] as String,
      muLabel: json['muLabel'] as String,
      serverLabel: json['serverLabel'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'systemTitle': systemTitle,
      'lambdaLabel': lambdaLabel,
      'muLabel': muLabel,
      'serverLabel': serverLabel,
    };
  }
}

class ServerScenario {
  final int servers;
  final double utilization;
  final double lq;
  final double l;
  final double wqHours;
  final double wHours;

  const ServerScenario({
    required this.servers,
    required this.utilization,
    required this.lq,
    required this.l,
    required this.wqHours,
    required this.wHours,
  });

  factory ServerScenario.fromResult(CalculationResult result) {
    return ServerScenario(
      servers: result.servers,
      utilization: result.utilization,
      lq: result.lq,
      l: result.l,
      wqHours: result.wqHours,
      wHours: result.wHours,
    );
  }
}

class OptimizationAnalysis {
  final List<ServerScenario> scenarios;
  final int recommendedServers;
  final String aiRecommendation;
  final Map<String, String> percentageChanges;

  const OptimizationAnalysis({
    required this.scenarios,
    required this.recommendedServers,
    required this.aiRecommendation,
    required this.percentageChanges,
  });
}
