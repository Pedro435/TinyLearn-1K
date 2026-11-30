# REPORTE TÉCNICO — TINYLEARN-1K

## Fase 5: Implementación y evaluación de un perceptrón digital en Verilog HDL

### 1. Introducción

Este proyecto presenta el desarrollo de un perceptrón digital implementado mediante Verilog HDL. El sistema realiza operaciones de predicción y actualización de pesos mediante una arquitectura secuencial controlada por una máquina de estados finitos (FSM).

La Fase 5 integra la validación funcional del diseño RTL y su síntesis tecnológica utilizando la biblioteca de celdas estándar SKY130 HD.

### 2. Objetivo

Implementar y evaluar un perceptrón digital de cuatro entradas, verificando su funcionamiento mediante simulación RTL y analizando su implementación sintetizada con una biblioteca de celdas estándar.

### 3. Descripción de la arquitectura

El diseño contempla:

- Cuatro entradas de datos.
- Cuatro pesos representados con signo y 4 bits.
- Bias con signo y 4 bits.
- Acumulador con signo de 7 bits.
- Máquina de estados finitos para controlar las operaciones.
- Señales de control START, TRAIN y RESET.
- Señales de salida prediction y done.

La arquitectura ejecuta el cálculo de la suma ponderada y determina la predicción. Cuando se activa el entrenamiento, el sistema puede actualizar los pesos y el bias de acuerdo con el resultado esperado.

### 4. Herramientas utilizadas

- Verilog HDL.
- Icarus Verilog para simulación.
- Yosys para síntesis lógica.
- Biblioteca SKY130 HD Standard Cells.
- GTKWave para visualización de señales.
- GitHub Actions para automatización de pruebas.

### 5. Metodología de validación

Se desarrolló un banco de pruebas RTL para evaluar el comportamiento del perceptrón.

La validación incluyó pruebas de predicción, entrenamiento, actualización de parámetros y pruebas de integración.

La simulación de la versión optimizada terminó mostrando:

- Fin de prueba de entrenamiento.
- Finalización de las pruebas de integración.
- Finalización mediante la instrucción `$finish`.
- Ausencia de mensajes ERROR en la salida observada.

Estos resultados respaldan la validación funcional del modelo RTL bajo los escenarios incluidos en el banco de pruebas.

### 6. Optimización del diseño

Se desarrolló una versión optimizada respecto al diseño original. Uno de los cambios consistió en simplificar la representación de la dirección de actualización de los pesos, utilizando un bit para distinguir entre incremento y decremento.

Los resultados de área reportados fueron:

| Parámetro | Resultado |
|---|---:|
| Área del diseño original | 2419.8208 µm² |
| Área del diseño optimizado | 2357.2608 µm² |
| Reducción de área | Aproximadamente 2.59 % |

La optimización permitió reducir el área estimada de implementación.

### 7. Resultados de síntesis SKY130 HD

El diseño optimizado fue sintetizado y mapeado utilizando la biblioteca SKY130 HD.

Resultados reportados:

| Parámetro | Resultado |
|---|---:|
| Área estimada | 2357.2608 µm² |
| Flip-flops | 45 |
| Celdas instanciadas en el netlist | 290 |
| Área de referencia NAND2 | 3.7536 µm² |
| Equivalentes NAND2 estimados | Aproximadamente 628 |

El valor de equivalentes NAND2 corresponde a una estimación basada en la relación entre el área total y el área de una celda NAND2 de referencia. No representa un conteo oficial de puertas lógicas.

### 8. Verificación estructural del netlist

El netlist generado fue revisado mediante Yosys utilizando la biblioteca SKY130 HD.

El reporte de comprobación estructural indicó:

- Jerarquía del módulo superior identificada correctamente.
- Cero problemas reportados por la herramienta.

Esta comprobación valida aspectos estructurales del netlist, pero no sustituye una simulación funcional completa del circuito mapeado.

### 9. Limitaciones

Se intentó realizar una simulación funcional del netlist físico con los modelos de celdas SKY130.

Durante ese intento se observaron valores desconocidos (X) en las salidas y no se detectó la señal DONE. Por lo tanto, esta prueba no se considera aprobada y la validación funcional del netlist físico queda pendiente.

Es importante distinguir entre la simulación RTL completada y la simulación funcional del netlist físico pendiente de resolver.

### 10. Conclusiones

Se desarrolló una implementación de un perceptrón digital de cuatro entradas en Verilog HDL.

La simulación RTL de la versión optimizada alcanzó el final de las pruebas de integración sin mensajes de error en la salida observada.

La síntesis con la biblioteca SKY130 HD permitió obtener un netlist tecnológico y estimar el área de implementación. La versión optimizada presentó una reducción aproximada del 2.59 % respecto al área reportada para el diseño original.

La comprobación estructural del netlist no reportó problemas. Sin embargo, la simulación funcional del netlist físico requiere trabajo adicional antes de considerarse validada.

### 11. Archivos de evidencia

Los archivos principales se encuentran en la carpeta `Fase_5/`:

- `tinylearn_top.v`
- `tinylearn_phase4_original.v`
- `tinylearn_phase4_opt1.v`
- `tinylearn_phase5_tb.v`
- `tinylearn_phase5_results.txt`
- `tinylearn_sky130_mapped.v`
- `tinylearn_sky130_report.txt`
- `tinylearn_netlist_check.txt`
- `tinylearn_ge_summary.txt`
- `tinylearn_phase5.vcd`

### 12. Estado del proyecto

- Simulación funcional RTL: completada para los escenarios del banco de pruebas.
- Síntesis y mapeo SKY130 HD: completados.
- Verificación estructural del netlist: completada.
- Simulación funcional del netlist físico: pendiente de validación definitiva.

### 13. Integración continua mediante GitHub Actions

El repositorio incluye un flujo de integración continua que instala Icarus Verilog, compila el diseño RTL y ejecuta el banco de pruebas.

El resultado exitoso de una ejecución confirma que el diseño RTL superó las pruebas automatizadas configuradas para esa ejecución.

La aprobación del workflow no representa por sí misma la validación funcional del netlist físico SKY130 HD. Esta última permanece pendiente de validación definitiva.

[Consultar ejecuciones de GitHub Actions](https://github.com/Pedro435/TinyLearn-1K/actions)
