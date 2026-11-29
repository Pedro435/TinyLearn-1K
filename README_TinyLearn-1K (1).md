# TinyLearn-1K
## Implementación progresiva de un perceptrón en Verilog

**Proyecto académico:** TinyLearn-1K  
**Área:** Diseño digital y sistemas de hardware  
**Lenguaje HDL:** Verilog  
**Herramientas de simulación:** Icarus Verilog y GTKWave  
**Estado documentado:** Fases 1 a 4 trabajadas; integración final de la Fase 5 pendiente.

---

## 1. Descripción general

TinyLearn-1K es un proyecto académico orientado a construir progresivamente un perceptrón sencillo en hardware digital utilizando Verilog. El desarrollo avanza desde una función lógica de clasificación con pesos fijos hasta una arquitectura secuencial que almacena pesos y realiza actualizaciones de aprendizaje.

El propósito de esta carpeta es conservar el código fuente, bancos de prueba, respaldos, resultados de simulación y documentación técnica necesarios para revisar y reproducir el trabajo.

## 2. Organización del proyecto

```text
TinyLearn-1K/
├── README.md
├── Documentacion/
│   └── Informe_Tecnico_Fases_1_a_4.pdf
├── Fase_1_Pesos_Fijos/
├── Fase_2_Pesos_Controlables/
├── Fase_3_Pesos_Almacenados/
│   ├── tinylearn_phase3.v
│   └── tinylearn_phase3_tb.v
├── Fase_4_Aprendizaje/
│   ├── tinylearn_phase4.v
│   └── tinylearn_phase4_tb.v
├── Respaldos/
└── Resultados_Simulacion/
```

> Coloca cada archivo en la carpeta correspondiente. Las carpetas de las fases 1 y 2 pueden contener sus respectivos módulos y bancos de prueba cuando se incorporen sus versiones finales.

## 3. Descripción de las fases

### Fase 1 — Pesos fijos

Se implementa un clasificador de cuatro entradas que produce una salida activa cuando al menos tres entradas son iguales a 1.

- Pesos: `w0 = w1 = w2 = w3 = 1`.
- Bias: `bias = -3`.
- Función: `score = -3 + x0 + x1 + x2 + x3`.
- Criterio indicado en la guía: comprobar las 16 combinaciones posibles de entrada.

### Fase 2 — Pesos controlables

Se introduce el control de pesos binarios mediante señales externas.

- Entradas: `x0`, `x1`.
- Pesos: `w0`, `w1`.
- Función: `y = (x0 AND w0) OR (x1 AND w1)`.
- Objetivo: observar cómo cambia la clasificación al modificar los pesos sin modificar la estructura lógica.

### Fase 3 — Pesos almacenados

Se desarrolla una arquitectura secuencial que almacena cuatro pesos y un bias, realiza la acumulación y genera una predicción.

- Pesos y bias: registros signed de 4 bits.
- Acumulador: signed de 7 bits.
- Selector: índice de 2 bits para recorrer los pesos.
- Control: señales de inicio (`START`) y finalización (`DONE`).
- Verificación reportada: 7 pruebas funcionales aprobadas.

### Fase 4 — Aprendizaje en línea

Se incorpora una etapa de actualización de pesos a partir de la diferencia entre la etiqueta esperada y la predicción.

- Error: `error = label - prediction`.
- Si la entrada correspondiente está activa, se actualiza su peso.
- El bias también se actualiza.
- Los pesos y el bias se saturan al rango signed de 4 bits: de -8 a +7.
- Verificación reportada: 7 transacciones funcionales distribuidas en 6 grupos de prueba.

### Fase 5 — Integración y síntesis

Esta fase queda pendiente de completar y documentar. Incluye integración del diseño, verificación final, asignación de pines, síntesis y comprobación del límite de área indicado por la guía.

## 4. Requisitos de software

Instalar y disponer de:

- Icarus Verilog (`iverilog` y `vvp`).
- GTKWave para visualizar archivos de formas de onda (`.vcd`).
- MSYS2 con entorno UCRT64, si se utiliza el mismo entorno de trabajo.

## 5. Compilación y ejecución

Abrir una terminal en la carpeta de la fase correspondiente.

### Fase 3

```bash
iverilog -g2012 -Wall -o phase3_sim tinylearn_phase3.v tinylearn_phase3_tb.v
vvp phase3_sim
```

Para abrir las formas de onda, si el testbench genera el archivo VCD:

```bash
gtkwave tinylearn_phase3.vcd
```

### Fase 4

```bash
iverilog -g2012 -Wall -o phase4_sim tinylearn_phase4.v tinylearn_phase4_tb.v
vvp phase4_sim
```

Para abrir las formas de onda, si el testbench genera el archivo VCD:

```bash
gtkwave tinylearn_phase4.vcd
```

**Nota:** Los nombres de salida y de los archivos VCD deben coincidir con los utilizados en cada testbench. Si se modifican los nombres de los módulos o archivos, actualizar también los comandos.

## 6. Archivos que deben conservarse

| Tipo de archivo | Propósito |
|---|---|
| `.v` | Código fuente Verilog |
| `_tb.v` | Banco de pruebas |
| `.vcd` | Formas de onda para GTKWave |
| `.pdf` | Informe técnico |
| `*_backup.v` | Copias de respaldo del código |

No es necesario compartir los ejecutables temporales de simulación; pueden generarse nuevamente con los comandos anteriores.

## 7. Estado de verificación

| Fase | Alcance | Estado documentado |
|---|---|---|
| 1 | Clasificador de mayoría con pesos fijos | Trabajada; conservar evidencia de verificación |
| 2 | Pesos binarios controlables | Trabajada; conservar evidencia de verificación |
| 3 | Pesos almacenados y acumulación secuencial | 7 pruebas funcionales reportadas como aprobadas |
| 4 | Actualización de pesos y bias con saturación | 7 transacciones funcionales reportadas |
| 5 | Integración, síntesis y preparación final | Pendiente |

Los resultados anteriores reflejan el historial de trabajo documentado. No deben interpretarse como una certificación de síntesis, implementación física o fabricación.

## 8. Recomendaciones para compartir

1. Mantener separados el código fuente y los respaldos.
2. No sobrescribir los archivos de respaldo al hacer cambios.
3. Incluir los testbenches junto con cada módulo.
4. Adjuntar archivos `.vcd` cuando se requiera revisar visualmente una simulación.
5. Indicar la versión de las herramientas utilizadas si el proyecto se ejecuta en otro equipo.
6. Comprimir la carpeta completa en formato ZIP para compartirla.

## 9. Información de autoría

Completar antes de entregar:

- Autor: __________________________________
- Institución: ______________________________
- Programa académico: ______________________
- Asignatura o bootcamp: ____________________
- Fecha de entrega: _________________________
- Versión del proyecto: 1.0

---

**Fin del documento.**  
TinyLearn-1K — documentación de organización y reproducción del proyecto.
