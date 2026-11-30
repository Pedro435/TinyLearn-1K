# TinyLearn-1K — Perceptrón digital en Verilog HDL

## 1. Descripción del proyecto

TinyLearn-1K es un proyecto de diseño digital que implementa un perceptrón de cuatro entradas mediante Verilog HDL.

El sistema permite realizar predicciones y actualizar sus pesos y bias mediante un proceso de entrenamiento secuencial controlado por una máquina de estados finitos (FSM).

## 2. Arquitectura del sistema

- 4 entradas de datos.
- 4 pesos con signo de 4 bits.
- Bias con signo de 4 bits.
- Acumulador con signo de 7 bits.
- Máquina de estados finitos (FSM).
- Control de predicción y entrenamiento.
- Señales de control: START, TRAIN y RESET.
- Señales de salida: prediction y done.

## 3. Estructura del repositorio

Los archivos principales de implementación y validación se encuentran en la carpeta `Fase_5/`.

| Archivo | Descripción |
|---|---|
| `tinylearn_top.v` | Módulo superior e interfaz del sistema |
| `tinylearn_phase4_original.v` | Diseño RTL original |
| `tinylearn_phase4_opt1.v` | Diseño RTL optimizado |
| `tinylearn_phase5_tb.v` | Banco de pruebas de integración RTL |
| `tinylearn_phase5_results.txt` | Resultados de simulación RTL |
| `tinylearn_sky130_mapped.v` | Netlist mapeado a celdas SKY130 HD |
| `tinylearn_sky130_report.txt` | Reporte de síntesis SKY130 |
| `tinylearn_netlist_check.txt` | Verificación estructural del netlist |
| `tinylearn_ge_summary.txt` | Resumen de área y equivalentes de compuertas |
| `tinylearn_phase5.vcd` | Formas de onda de simulación |

## 4. Herramientas utilizadas

- **Verilog HDL:** descripción del hardware digital.
- **Icarus Verilog:** compilación y simulación RTL.
- **Yosys:** síntesis lógica y mapeo tecnológico.
- **SKY130 HD:** biblioteca de celdas estándar.
- **GTKWave:** visualización de formas de onda.
- **GitHub Actions:** automatización de pruebas.

## 5. Simulación funcional RTL

Para ejecutar la simulación, se requiere tener Icarus Verilog instalado.

Desde la carpeta raíz del repositorio:

```bash
iverilog -g2012 -Wall -s tinylearn_phase5_tb -o phase5_sim Fase_5/tinylearn_top.v Fase_5/tinylearn_phase4_opt1.v Fase_5/tinylearn_phase5_tb.v
```

Ejecutar la simulación:

```bash
vvp phase5_sim
```

Para visualizar las formas de onda con GTKWave:

```bash
gtkwave Fase_5/tinylearn_phase5.vcd
```
## 6. Pruebas realizadas

El banco de pruebas RTL contempla:

- Inicialización y reset del sistema.
- Pruebas de predicción.
- Entrenamiento del perceptrón.
- Actualización de pesos y bias.
- Comportamiento con entrenamiento habilitado y deshabilitado.
- Pruebas de saturación.
- Evaluación de las 16 combinaciones de entrada.
- Pruebas de regresión y convergencia.

## 7. Resultados y validación

El proyecto cuenta con los siguientes resultados:

- Simulación funcional RTL: completada para los escenarios incluidos en el banco de pruebas.
- Síntesis y mapeo tecnológico SKY130 HD: realizados.
- Verificación estructural del netlist: realizada.
- Simulación funcional del netlist físico: pendiente de validación definitiva.

**Nota:** La aprobación de las pruebas RTL automatizadas no equivale a la validación funcional completa del netlist físico.

## 8. Documentación técnica

Para consultar la metodología, los resultados de síntesis, el análisis de área y las limitaciones del proyecto, revisa:

[Reporte técnico de la Fase 5](REPORTE_TECNICO_FASE5.md)

## 9. Integración continua

El repositorio cuenta con un workflow de GitHub Actions que automatiza la compilación y ejecución de las pruebas RTL.

[Consultar ejecuciones de GitHub Actions](https://github.com/Pedro435/TinyLearn-1K/actions)

## 10. Objetivo del proyecto

Desarrollar y evaluar una arquitectura de perceptrón digital mediante diseño RTL, simulación, síntesis lógica y análisis de implementación tecnológica utilizando una biblioteca de celdas estándar.
