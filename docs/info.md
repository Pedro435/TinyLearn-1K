## How it works

TinyLearn-1K es un perceptrón digital de cuatro entradas binarias implementado en Verilog HDL.

El circuito utiliza cuatro pesos con signo de 4 bits y un bias de 4 bits. Durante cada operación captura las entradas X0–X3 y la etiqueta LABEL.

El acumulador comienza con el valor del bias y suma los pesos correspondientes a las entradas activas. La predicción es 1 cuando el acumulador es mayor o igual a cero y 0 cuando es negativo.

Cuando TRAIN está activo y la predicción no coincide con LABEL, el circuito actualiza los pesos asociados a las entradas activas y el bias. Los pesos y el bias se limitan al intervalo de -8 a +7.

Una máquina de estados controla la captura, acumulación, decisión, actualización y señal DONE.

## How to test

El diseño utiliza las señales estándar de Tiny Tapeout.

### Entradas

- ui[0]: X0
- ui[1]: X1
- ui[2]: X2
- ui[3]: X3
- ui[4]: LABEL
- ui[5]: TRAIN
- ui[6]: START
- ui[7]: No utilizada
- rst_n: Reset activo en bajo.
- clk: Reloj.

### Salidas

- uo[0]: PREDICTION
- uo[1]: DONE
- uo[7:2]: No utilizadas.

### Procedimiento de prueba

1. Aplicar reset colocando rst_n en 0.
2. Regresar rst_n a 1.
3. Colocar los valores de X0–X3.
4. Para inferencia, mantener TRAIN en 0.
5. Para entrenamiento, activar TRAIN y proporcionar LABEL.
6. Aplicar un pulso en START.
7. Esperar a que DONE indique que terminó la operación.

## External hardware

No se requiere hardware externo. El proyecto utiliza las señales estándar de reloj, reset, entradas y salidas de Tiny Tapeout.
