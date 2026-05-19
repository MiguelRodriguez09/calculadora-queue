import 'dart:math';

import '../models/queue_models.dart';
import '../utils/formatters.dart';

class QueueCalculator {
  static CalculationResult compute(QueueInput input) {
    final lambda = input.lambdaPerHour;
    final mu = input.muPerHour;
    final steps = <String, List<String>>{};

    if (input.model == QueueModelType.mm1) {
      final rho = lambda / mu;
      steps['rho'] = [
        'ρ = λ / μ',
        'ρ = ${formatNumber(lambda)} / ${formatNumber(mu)}',
        'ρ = ${formatNumber(rho)}',
      ];

      final p0 = 1 - rho;
      steps['p0'] = [
        'P0 = 1 - ρ',
        'P0 = 1 - ${formatNumber(rho)}',
        'P0 = ${formatNumber(p0)}',
      ];

      final lq = (lambda * lambda) / (mu * (mu - lambda));
      steps['lq'] = [
        'Lq = λ² / (μ(μ - λ))',
        'Lq = ${formatNumber(lambda * lambda)} / (${formatNumber(mu)}(${formatNumber(mu - lambda)}))',
        'Lq = ${formatNumber(lq)}',
      ];

      final l = lambda / (mu - lambda);
      steps['l'] = [
        'L = λ / (μ - λ)',
        'L = ${formatNumber(lambda)} / ${formatNumber(mu - lambda)}',
        'L = ${formatNumber(l)}',
      ];

      final wq = lambda / (mu * (mu - lambda));
      steps['wq'] = [
        'Wq = λ / (μ(μ - λ))',
        'Wq = ${formatNumber(lambda)} / (${formatNumber(mu)}(${formatNumber(mu - lambda)}))',
        'Wq = ${formatNumber(wq)} horas',
      ];

      final w = 1 / (mu - lambda);
      steps['w'] = [
        'W = 1 / (μ - λ)',
        'W = 1 / ${formatNumber(mu - lambda)}',
        'W = ${formatNumber(w)} horas',
      ];

      return CalculationResult(
        model: input.model,
        lambdaPerHour: lambda,
        muPerHour: mu,
        servers: 1,
        utilization: rho,
        p0: p0,
        lq: lq,
        l: l,
        wqHours: wq,
        wHours: w,
        steps: steps,
      );
    }

    final s = input.servers;
    final rho = lambda / (s * mu);
    steps['rho'] = [
      'ρ = λ / (s μ)',
      'ρ = ${formatNumber(lambda)} / ($s × ${formatNumber(mu)})',
      'ρ = ${formatNumber(rho)}',
    ];

    final a = lambda / mu;
    double sum = 0;
    for (var n = 0; n < s; n++) {
      sum += pow(a, n) / _factorial(n);
    }
    final last = pow(a, s) / (_factorial(s) * (1 - rho));
    final p0 = 1 / (sum + last);
    steps['p0'] = [
      'P0 = 1 / [ Σ(n=0..s-1) ((λ/μ)^n / n!) + ((λ/μ)^s / (s!(1-ρ))) ]',
      'P0 = 1 / [ ${formatNumber(sum)} + ${formatNumber(last)} ]',
      'P0 = ${formatNumber(p0)}',
    ];

    final lq = (p0 * pow(a, s) * rho) /
        (_factorial(s) * pow(1 - rho, 2));
    steps['lq'] = [
      'Lq = P0( (λ/μ)^s ρ ) / ( s! (1-ρ)^2 )',
      'Lq = ${formatNumber(p0)}( ${formatNumber(pow(a, s).toDouble())} × ${formatNumber(rho)} ) / ( ${_factorial(s)} × ${formatNumber(pow(1 - rho, 2).toDouble())} )',
      'Lq = ${formatNumber(lq)}',
    ];

    final l = lq + a;
    steps['l'] = [
      'L = Lq + λ/μ',
      'L = ${formatNumber(lq)} + ${formatNumber(a)}',
      'L = ${formatNumber(l)}',
    ];

    final wq = lq / lambda;
    steps['wq'] = [
      'Wq = Lq / λ',
      'Wq = ${formatNumber(lq)} / ${formatNumber(lambda)}',
      'Wq = ${formatNumber(wq)} horas',
    ];

    final w = wq + 1 / mu;
    steps['w'] = [
      'W = Wq + 1/μ',
      'W = ${formatNumber(wq)} + ${formatNumber(1 / mu)}',
      'W = ${formatNumber(w)} horas',
    ];

    return CalculationResult(
      model: input.model,
      lambdaPerHour: lambda,
      muPerHour: mu,
      servers: s,
      utilization: rho,
      p0: p0,
      lq: lq,
      l: l,
      wqHours: wq,
      wHours: w,
      steps: steps,
    );
  }

  static int _factorial(int n) {
    var result = 1;
    for (var i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  static List<ServerScenario> computeForServerRange(
    QueueInput input, {
    int minServers = 1,
    int? maxServers,
  }) {
    final baseMax = maxServers ?? (input.servers + 4);
    final scenarios = <ServerScenario>[];

    for (var s = minServers; s <= baseMax; s++) {
      final newInput = QueueInput(
        model: QueueModelType.mms,
        lambda: input.lambda,
        mu: input.mu,
        servers: s,
        lambdaUnit: input.lambdaUnit,
        muUnit: input.muUnit,
      );
      final result = compute(newInput);
      scenarios.add(ServerScenario.fromResult(result));
    }

    return scenarios;
  }
}
