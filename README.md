# QueueCalc

Aplicacion movil para teoria de colas con modelos M/M/1 y M/M/S. Incluye
calculo automatico de metricas, desarrollo matematico, graficas, historial y
generacion de reportes PDF.

## Funciones principales

- Modelos M/M/1 y M/M/S con validaciones de estabilidad.
- Formularios con conversion de unidades.
- Resultados con formulas paso a paso.
- Reporte PDF descargable y exportacion CSV.
- Historial de calculos y modo oscuro.

## Requisitos

- Flutter 3.29+
- Android SDK configurado

## Ejecutar en modo debug

```bash
flutter pub get
flutter run
```

## Compilar APK

```bash
flutter build apk
```

El APK generado estara en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Estructura relevante

- lib/screens: pantallas principales
- lib/services: calculos, PDF y exportacion
- lib/models: datos y resultados
- lib/state: estado global

## Notas

- Las unidades de tiempo de W y Wq se muestran en horas y minutos.
- Para M/M/S se utiliza la formulacion clasica con factoriales y sumatorias.
