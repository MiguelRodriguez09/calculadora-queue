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

  Future<OptimizationAnalysis> generateOptimizationAnalysis(
    List<ServerScenario> scenarios,
  ) async {
    if (scenarios.isEmpty) {
      throw Exception('No hay escenarios para analizar');
    }

    final currentScenario = scenarios.firstWhere(
      (s) => s.servers == scenarios.first.servers,
      orElse: () => scenarios.first,
    );

    final prompt = '''
Eres un experto en optimizacion de sistemas de colas. Analiza los siguientes escenarios de configuracion de servidores y proporciona una recomendacion cuantificada.

Escenarios analizados (todos con las mismas tasas de llegada y servicio):
${scenarios.map((s) => '- ${s.servers} servidores: Utilizacion=${(s.utilization * 100).toStringAsFixed(1)}%, Lq=${s.lq.toStringAsFixed(4)}, L=${s.l.toStringAsFixed(4)}, Wq=${s.wqHours.toStringAsFixed(6)}h, W=${s.wHours.toStringAsFixed(6)}h').join('\n')}

Configuracion actual: ${currentScenario.servers} servidores

Tu tarea:
1. Analizar las mejoras en metricas (Lq, L, Wq, W) al aumentar servidores
2. Calcular porcentajes de mejora para cada metrica clave
3. Recomendar el numero optimo de servidores basado en balance entre costo y rendimiento
4. Generar una recomendacion clara y concisa en espanol

Devuelve UNICAMENTE un JSON valido con esta estructura:
{
  "recommendedServers": <numero entero de servidores recomendados>,
  "aiRecommendation": "<texto de recomendacion en espanol, maximo 150 caracteres>",
  "percentageChanges": {
    "Lq": "<porcentaje de cambio desde configuracion actual hasta la recomendada, ej: '-45%'>",
    "L": "<porcentaje de cambio>",
    "Wq": "<porcentaje de cambio>",
    "W": "<porcentaje de cambio>"
  }
}

Requisitos:
- Los porcentajes deben mostrar la mejora desde la configuracion actual hasta la recomendada
- Usar formato "-XX%" para mejoras o "+XX%" para empeoramientos
- La recomendacion debe mencionar el impacto en tiempo de espera y congestión
- NO incluir texto adicional, solo el JSON

Ejemplo de salida:
{
  "recommendedServers": 3,
  "aiRecommendation": "Con 3 servidores, el tiempo de espera Wq se reduce 52% y la congestión Lq baja 68%. Mejor balance costo-beneficio.",
  "percentageChanges": {
    "Lq": "-68%",
    "L": "-45%",
    "Wq": "-52%",
    "W": "-38%"
  }
}

Ahora genera el JSON para los escenarios proporcionados:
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
            'maxOutputTokens': 600,
          }
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
        
        if (text == null || text.isEmpty) {
          throw Exception('La IA no generó una respuesta valida');
        }

        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
        if (jsonMatch == null) {
          throw Exception('No se encontro JSON valido en la respuesta');
        }

        final jsonString = jsonMatch.group(0)!;
        final decoded = _parseJson(jsonString);
        
        final recommendedServers = decoded['recommendedServers'] as int;
        final recommendedScenario = scenarios.firstWhere(
          (s) => s.servers == recommendedServers,
          orElse: () => currentScenario,
        );

        final percentageChanges = <String, String>{};
        if (currentScenario.lq > 0) {
          final lqChange = ((recommendedScenario.lq - currentScenario.lq) / currentScenario.lq) * 100;
          percentageChanges['Lq'] = '${lqChange > 0 ? '+' : ''}${lqChange.toStringAsFixed(0)}%';
        } else {
          percentageChanges['Lq'] = '0%';
        }

        if (currentScenario.l > 0) {
          final lChange = ((recommendedScenario.l - currentScenario.l) / currentScenario.l) * 100;
          percentageChanges['L'] = '${lChange > 0 ? '+' : ''}${lChange.toStringAsFixed(0)}%';
        } else {
          percentageChanges['L'] = '0%';
        }

        if (currentScenario.wqHours > 0) {
          final wqChange = ((recommendedScenario.wqHours - currentScenario.wqHours) / currentScenario.wqHours) * 100;
          percentageChanges['Wq'] = '${wqChange > 0 ? '+' : ''}${wqChange.toStringAsFixed(0)}%';
        } else {
          percentageChanges['Wq'] = '0%';
        }

        if (currentScenario.wHours > 0) {
          final wChange = ((recommendedScenario.wHours - currentScenario.wHours) / currentScenario.wHours) * 100;
          percentageChanges['W'] = '${wChange > 0 ? '+' : ''}${wChange.toStringAsFixed(0)}%';
        } else {
          percentageChanges['W'] = '0%';
        }

        return OptimizationAnalysis(
          scenarios: scenarios,
          recommendedServers: recommendedServers,
          aiRecommendation: decoded['aiRecommendation'] as String,
          percentageChanges: percentageChanges,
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
}
