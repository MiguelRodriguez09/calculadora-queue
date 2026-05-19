import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_item.dart';
import '../models/queue_models.dart';
import '../services/ai_service.dart';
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
  final _descriptionController = TextEditingController();
  RateUnit _lambdaUnit = RateUnit.perHour;
  RateUnit _muUnit = RateUnit.perHour;
  bool _showDescriptionStep = true;

  @override
  void dispose() {
    _lambdaController.dispose();
    _muController.dispose();
    _serversController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMms = widget.args.model == QueueModelType.mms;
    final customContext = context.watch<AppState>().customContext;
    final isLoading = context.watch<AppState>().isLoadingLabels;

    _showDescriptionStep = customContext == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isMms ? 'Datos M/M/S' : 'Datos M/M/1'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_showDescriptionStep) ...[
              const SectionHeader(
                title: 'Descripcion del sistema',
                subtitle: 'Describe tu entorno para personalizar las etiquetas.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Describe tu sistema',
                  hintText: 'Ej: "Un puesto de comida rapida en horas de la noche" o "Un servidor cloud procesando peticiones HTTP"',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isLoading ? null : _generateLabels,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(isLoading ? 'Generando...' : 'Generar etiquetas con IA'),
                ),
              ),
            ] else ...[
              SectionHeader(
                title: customContext!.systemTitle,
                subtitle: 'Ingresa los valores para el calculo.',
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _lambdaController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: customContext!.lambdaLabel,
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
                      decoration: InputDecoration(
                        labelText: customContext!.muLabel,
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
                        decoration: InputDecoration(
                          labelText: customContext!.serverLabel,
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
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              context.read<AppState>().clearAIContext();
                              setState(() {});
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Reiniciar descripcion'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _submit,
                            child: const Text('Calcular'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _generateLabels() async {
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor describe tu sistema')),
      );
      return;
    }

    context.read<AppState>().setLoadingLabels(true);

    try {
      final apiKey = await _getApiKey();
      final aiService = AIService(apiKey: apiKey);
      final customContext = await aiService.generateContextLabels(description);
      
      if (mounted) {
        await context.read<AppState>().updateAIContext(customContext);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        context.read<AppState>().setLoadingLabels(false);
      }
    }
  }

  Future<String> _getApiKey() async {
    const apiKey = String.fromEnvironment('GEMINI_API_KEY');
    if (apiKey.isNotEmpty) {
      return apiKey;
    }
    
    final prefs = await SharedPreferences.getInstance();
    final storedKey = prefs.getString('gemini_api_key');
    if (storedKey != null && storedKey.isNotEmpty) {
      return storedKey;
    }
    
    throw Exception(
      'API key de Gemini no configurada. Ve a Configuracion para ingresar tu API key.',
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
