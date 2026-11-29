# TinyLearn-1K — Perceptrón digital en Verilog

## Descripción
TinyLearn-1K es una implementación digital de un perceptrón de cuatro entradas desarrollada en Verilog HDL. El diseño permite realizar predicciones y actualizar sus pesos mediante un proceso de entrenamiento secuencial.

## Arquitectura
- 4 entradas de datos.
- Pesos y bias con representación signed de 4 bits.
- Acumulador signed de 7 bits.
- Máquina de estados finitos para controlar el procesamiento y entrenamiento.
- Interfaz de control START, TRAIN, RESET y señal DONE.

## Archivos principales
| Archivo | Descripción |
|---|---|
| tinylearn_top.v | Módulo superior |
| tinylearn_phase4_original.v | Diseño original |
| tinylearn_phase4_opt1.v | Diseño optimizado |
| tinylearn_phase5_tb.v | Banco de pruebas RTL |
| tinylearn_mapped.v | Netlist mapeado a celdas SKY130 |
| tinylearn_mapped_report.txt | Reporte de síntesis |
| tinylearn_netlist_check.txt | Verificación estructural |
| tinylearn_ge_summary.txt | Resumen de área y GE |
| tinylearn_phase5_results.txt | Resultados de simulación RTL |

## Herramientas
- Icarus Verilog
- Yosys
- SKY130 HD Standard Cell Library
- GTKWave (visualización de señales)

## Simulación funcional RTL
Para compilar y ejecutar:

```bash
iverilog -g2012 -Wall -s tinylearn_phase5_tb -o phase5_opt1_sim tinylearn_top.v tinylearn_phase4_opt1.v tinylearn_phase5_tb.v
vvp phase5_opt1_sim
