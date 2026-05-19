import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/queue_models.dart';

class AIService {
  final GenerativeModel _model;

  AIService({required String apiKey})
      : _model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: apiKey,
        );

  Future<CustomAIContext> generateContextLabels(String systemDescription) async {
    final prompt = '''
Eres un asistente especializado en teoria de colas. Tu tarea es analizar la descripcion de un sistema y generar etiquetas personalizadas para las variables de entrada de una calculadora de colas.

La descripcion del sistema es:
"$systemDescription"

Debes devolver UNICAMENTE un JSON valido con la siguiente estructura exacta:
{
  "systemTitle": "Titulo corto y profesional para el sistema",
  "lambdaLabel": "Etiqueta para la tasa de llegada (λ)",
  "muLabel": "Etiqueta para la tasa de servicio (μ)",
  "serverLabel": "Etiqueta para el numero de servidores (s)"
}

Requisitos:
- Las etiquetas deben ser concisas (maximo 40 caracteres)
- Usar lenguaje profesional y contextualizado al dominio descrito
- Incluir el simbolo griego correspondiente (λ, μ, s) al final de cada etiqueta
- El systemTitle debe ser descriptivo pero breve (maximo 60 caracteres)
- NO incluir texto adicional, solo el JSON

Ejemplos:

Input: "Un puesto de comida rapida en horas de la noche"
Output: {
  "systemTitle": "Puesto de Comida Rapida",
  "lambdaLabel": "Clientes por hora λ",
  "muLabel": "Pedidos atendidos μ",
  "serverLabel": "Cajeros disponibles s"
}

Input: "Un servidor cloud procesando peticiones HTTP"
Output: {
  "systemTitle": "Servidor Cloud HTTP",
  "lambdaLabel": "Peticiones entrantes λ",
  "muLabel": "Peticiones procesadas μ",
  "serverLabel": "Hilos de trabajo s"
}

Input: "Una linea de ensamblaje de automoviles"
Output: {
  "systemTitle": "Linea de Ensamblaje",
  "lambdaLabel": "Chasis llegando λ",
  "muLabel": "Autos ensamblados μ",
  "serverLabel": "Estaciones de trabajo s"
}

Ahora genera el JSON para la descripcion proporcionada:
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim() ?? '';
      
      if (text.isEmpty) {
        throw Exception('La IA no genero una respuesta valida');
      }

      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (jsonMatch == null) {
        throw Exception('No se encontro JSON valido en la respuesta');
      }

      final jsonString = jsonMatch.group(0)!;
      final decoded = _parseJson(jsonString);
      
      return CustomAIContext(
        systemTitle: decoded['systemTitle'] as String,
        lambdaLabel: decoded['lambdaLabel'] as String,
        muLabel: decoded['muLabel'] as String,
        serverLabel: decoded['serverLabel'] as String,
      );
    } on GenerativeAIException catch (e) {
      throw Exception('Error de la API de Gemini: ${e.message}');
    } catch (e) {
      throw Exception('Error al generar etiquetas: $e');
    }
  }

  Map<String, dynamic> _parseJson(String jsonString) {
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      throw FormatException('JSON invalido: $jsonString');
    }
  }
}
