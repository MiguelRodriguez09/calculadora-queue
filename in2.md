# QueueCalc - Aplicación móvil de teoría de colas

## Objetivo principal

Desarrollar una App móvil que permita:

- Ingresar datos tomados en campo.
- Seleccionar el modelo de teoría de colas.
- Calcular automáticamente métricas del sistema.
- Mostrar ecuaciones utilizadas.
- Generar un informe PDF descargable.
- Compilar un APK instalable en Android.

---

# Requerimientos funcionales

## 1. Pantalla principal

Crear una interfaz intuitiva con:

- Nombre del proyecto: “QueueCalc”
- Descripción breve
- Botón “Iniciar cálculo”
- Diseño responsive y moderno
- Compatible con celulares y tablets

---

# 2. Selección del modelo de colas

La aplicación debe permitir seleccionar:

## Modelos soportados

### Modelo M/M/1

- Un servidor
- Llegadas Poisson
- Servicio exponencial

### Modelo M/M/S

- Múltiples servidores
- Llegadas Poisson
- Servicio exponencial

Usar tarjetas o dropdown moderno para seleccionar el modelo.

---

# 3. Formulario de entrada de datos

Permitir ingresar:

## Para M/M/1

- λ (lambda): tasa de llegada
- μ (mu): tasa de servicio

## Para M/M/S

- λ (lambda)
- μ (mu)
- s: número de servidores

## Validaciones obligatorias

- No permitir campos vacíos
- No permitir números negativos
- Validar estabilidad:
  - M/M/1 → λ < μ
  - M/M/S → λ < sμ

Mostrar mensajes de error claros y amigables.

---

# 4. Cálculos automáticos

## Para M/M/1 calcular:

- Factor de utilización (ρ)
- Probabilidad de sistema vacío (P0)
- Número promedio en cola (Lq)
- Número promedio en sistema (L)
- Tiempo promedio en cola (Wq)
- Tiempo promedio en sistema (W)

## Fórmulas requeridas

### M/M/1

```text
ρ = λ / μ

P0 = 1 - ρ

Lq = λ² / (μ(μ - λ))

L = λ / (μ - λ)

Wq = λ / (μ(μ - λ))

W = 1 / (μ - λ)
```

---

## Para M/M/S calcular

- Utilización del sistema
- P0
- Lq
- L
- Wq
- W

Implementar correctamente las fórmulas del modelo M/M/S usando factoriales y sumatorias.

---

# 5. Mostrar desarrollo matemático

La App debe mostrar:

- Fórmula usada
- Sustitución numérica
- Resultado final

Ejemplo:

```text
ρ = λ / μ
ρ = 8 / 10
ρ = 0.8
```

Mostrar las ecuaciones en formato limpio y entendible.

---

# 6. Generación automática de PDF

Crear un reporte PDF descargable que incluya:

## Contenido del informe

- Nombre de la aplicación
- Fecha y hora
- Modelo utilizado
- Datos ingresados
- Fórmulas utilizadas
- Desarrollo matemático
- Resultados finales
- Interpretación breve de resultados

## Requisitos

- Diseño profesional
- PDF descargable
- Compatible con Android

Agregar botón:

```text
Generar reporte PDF
```

---

# 7. APK instalable

El proyecto debe:

- Generar APK funcional
- Ejecutarse correctamente en Android
- Ser instalable directamente en celular o tablet
- Incluir instrucciones de compilación

---

# Requerimientos técnicos

## Tecnologías sugeridas

Puedes elegir cualquiera de estas:

- Flutter (preferido)
- React Native
- Kotlin Android

## Requisitos técnicos

- Arquitectura limpia
- Código modular
- Buenas prácticas
- Comentarios claros
- Manejo de estados
- Navegación funcional

---

# Diseño UI/UX

## Estilo visual

- Moderno
- Minimalista
- Profesional
- Colores suaves
- Tarjetas elegantes
- Inputs modernos

## Debe incluir

- Iconos
- Animaciones suaves
- Responsive design
- Tema claro

---

# Extras deseados

Si es posible, incluir:

- Historial de cálculos
- Exportar resultados
- Gráficas simples
- Conversión de unidades
- Modo oscuro

---

# Entregables esperados

El agente debe generar:

1. Código fuente completo.
2. Estructura del proyecto.
3. Pantallas funcionales.
4. Lógica matemática correcta.
5. Generación de PDF.
6. APK compilado.
7. Instrucciones de instalación.
8. README profesional.

---

# Importante

- Validar todos los cálculos matemáticos.
- Priorizar exactitud en teoría de colas.
- Evitar errores de división por cero.
- Manejar casos inestables.
- Optimizar rendimiento móvil.

El resultado final debe ser una aplicación completamente funcional, lista para instalar y usar en Android.
