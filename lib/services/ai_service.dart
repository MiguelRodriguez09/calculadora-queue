import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/queue_models.dart';

class AIService {
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const String _model = 'gemini-3.1-flash-lite';
  final String _apiKey;

  AIService({required String apiKey}) : _apiKey = apiKey;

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

    final url = Uri.parse(
      '$_baseUrl/models/$_model:generateContent?key=$_apiKey',
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.3,
            'maxOutputTokens': 500,
          }
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
        
        if (text == null || text.isEmpty) {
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
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception(
          'Error en la solicitud: ${error['error']?['message'] ?? 'Datos invalidos'}',
        );
      } else if (response.statusCode == 403) {
        throw Exception(
          'API key invalida o sin permisos.\n\n'
          'Verifica tu API key en Configuración o visita:\n'
          'https://aistudio.google.com/apikey',
        );
      } else if (response.statusCode == 429) {
        throw Exception(
          'Demasiadas solicitudes. Espera unos segundos e intenta de nuevo.',
        );
      } else {
        throw Exception(
          'Error HTTP ${response.statusCode}: ${response.reasonPhrase}\n\n'
          'Detalles: ${response.body}',
        );
      }
    } on SocketException catch (e) {
      throw Exception(
        'Sin conexion a internet.\n\n'
        'Detalles: ${e.message}\n\n'
        'Verifica:\n'
        '- WiFi o datos moviles estan activos\n'
        '- No estas en modo avion',
      );
    } on http.ClientException catch (e) {
      if (e.toString().contains('Failed host lookup') ||
          e.toString().contains('No address associated')) {
        throw Exception(
          'No se pudo conectar con Google AI Studio.\n\n'
          'Esto puede deberse a:\n'
          '- Problemas temporales del servidor\n'
          '- DNS bloqueado en tu red\n'
          '- Firewall corporativo\n\n'
          'Intenta:\n'
          '1. Cambiar entre WiFi y datos\n'
          '2. Reiniciar la app\n'
          '3. Verificar tu API key',
        );
      }
      throw Exception(
        'Error de red: ${e.message}\n\n'
        'Verifica tu conexion a internet.',
      );
    } on TimeoutException catch (e) {
      throw Exception(
        'La solicitud tardo demasiado.\n\n'
        'Intenta de nuevo con mejor conexion.',
      );
    } catch (e) {
      throw Exception('Error inesperado: $e');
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
