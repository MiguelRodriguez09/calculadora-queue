import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/history_item.dart';
import '../models/queue_models.dart';
import '../services/queue_calculator.dart';
import '../state/app_state.dart';
import '../widgets/section_header.dart';
import '../widgets/unit_dropdown.dart';
import 'result_screen.dart';

class InputScreenArgs {
  final QueueModelType model;

  const InputScreenArgs({required this.model});
}

class InputScreen extends StatefulWidget {
  static const routeName = '/input';

  final InputScreenArgs args;

  const InputScreen({super.key, required this.args});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lambdaController = TextEditingController();
  final _muController = TextEditingController();
  final _serversController = TextEditingController(text: '2');
  RateUnit _lambdaUnit = RateUnit.perHour;
  RateUnit _muUnit = RateUnit.perHour;

  @override
  void dispose() {
    _lambdaController.dispose();
    _muController.dispose();
    _serversController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMms = widget.args.model == QueueModelType.mms;
    return Scaffold(
      appBar: AppBar(
        title: Text(isMms ? 'Datos M/M/S' : 'Datos M/M/1'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Ingreso de datos',
              subtitle: 'Completa los campos y valida la estabilidad.',
            ),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _lambdaController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Tasa de llegada λ',
                    ),
                    validator: _positiveValidator,
                  ),
                  const SizedBox(height: 12),
                  UnitDropdown(
                    value: _lambdaUnit,
                    onChanged: (value) => setState(() => _lambdaUnit = value),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _muController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Tasa de servicio μ',
                    ),
                    validator: _positiveValidator,
                  ),
                  const SizedBox(height: 12),
                  UnitDropdown(
                    value: _muUnit,
                    onChanged: (value) => setState(() => _muUnit = value),
                  ),
                  if (isMms) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _serversController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Numero de servidores s',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingresa el numero de servidores.';
                        }
                        final parsed = int.tryParse(value);
                        if (parsed == null || parsed <= 0) {
                          return 'Debe ser un entero positivo.';
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text('Calcular'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _positiveValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      return 'Ingresa un numero positivo.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final lambda =
        double.parse(_lambdaController.text.replaceAll(',', '.'));
    final mu = double.parse(_muController.text.replaceAll(',', '.'));
    final servers = widget.args.model == QueueModelType.mms
        ? int.parse(_serversController.text)
        : 1;

    final lambdaPerHour = _lambdaUnit.toPerHour(lambda);
    final muPerHour = _muUnit.toPerHour(mu);
    if (widget.args.model == QueueModelType.mm1 && lambdaPerHour >= muPerHour) {
      _showError('El sistema es inestable: λ debe ser menor que μ.');
      return;
    }
    if (widget.args.model == QueueModelType.mms &&
        lambdaPerHour >= servers * muPerHour) {
      _showError('El sistema es inestable: λ debe ser menor que sμ.');
      return;
    }

    final input = QueueInput(
      model: widget.args.model,
      lambda: lambda,
      mu: mu,
      servers: servers,
      lambdaUnit: _lambdaUnit,
      muUnit: _muUnit,
    );

    final result = QueueCalculator.compute(input);
    final historyItem = HistoryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      input: input,
      result: result,
    );

    context.read<AppState>().addHistory(historyItem);

    Navigator.pushNamed(
      context,
      ResultScreen.routeName,
      arguments: ResultScreenArgs(historyItem: historyItem),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
