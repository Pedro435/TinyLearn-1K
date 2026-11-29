`timescale 1ns/1ps

module tinylearn_phase4_tb;

reg clk;
reg reset;
reg start;
reg train;
reg [3:0] x;
reg label;

wire prediction;
wire done;

// Instancia del circuito
tinylearn_phase4 dut (
    .clk(clk),
    .reset(reset),
    .start(start),
    .train(train),
    .x(x),
    .label(label),
    .prediction(prediction),
    .done(done)
);

// Generador de reloj
always #5 clk = ~clk;

initial begin

    clk = 0;
    reset = 1;
    start = 0;
    train = 0;
    x = 0;
    label = 0;

    // Reiniciar circuito
    #20;
    reset = 0;

    // Ejemplo de entrenamiento
    x = 4'b1011;
    label = 0;
    train = 1;

    // Iniciar operacion
    #10;
    start = 1;
    #10;
    start = 0;

    // Esperar finalizacion
    wait(done == 1'b1);
    #1;

    // Mostrar resultados
    $display("--------------------------");
    $display("RESULTADO FASE 4");
    $display("Prediction: %0d", prediction);
    $display("w0: %0d", dut.w0);
    $display("w1: %0d", dut.w1);
    $display("w2: %0d", dut.w2);
    $display("w3: %0d", dut.w3);
    $display("Bias: %0d", dut.bias);
    $display("--------------------------");

        // SEGUNDA PRUEBA: APRENDIZAJE POSITIVO
    x = 4'b0001;
    label = 1'b1;
    train = 1'b1;

    #10;
    start = 1'b1;
    #10;
    start = 1'b0;

    wait(done == 1'b1);
    #1;

    $display("--------------------------");
    $display("SEGUNDA PRUEBA");
    $display("Prediction: %0d", prediction);
    $display("w0: %0d", dut.w0);
    $display("w1: %0d", dut.w1);
    $display("w2: %0d", dut.w2);
    $display("w3: %0d", dut.w3);
    $display("Bias: %0d", dut.bias);
    $display("--------------------------");
    // TERCERA PRUEBA: ERROR CERO
    x = 4'b0000;
    label = 1'b1;
    train = 1'b1;

    #10;
    start = 1'b1;
    #10;
    start = 1'b0;

    wait(done == 1'b1);
    #1;

    $display("--------------------------");
    $display("TERCERA PRUEBA: ERROR CERO");
    $display("Prediction: %0d", prediction);
    $display("w0: %0d", dut.w0);
    $display("w1: %0d", dut.w1);
    $display("w2: %0d", dut.w2);
    $display("w3: %0d", dut.w3);
    $display("Bias: %0d", dut.bias);
    $display("--------------------------");
        // CUARTA PRUEBA: SATURACION POSITIVA

    // Preparar pesos y bias para probar el limite
    dut.w0 = 4'sd7;
    dut.w1 = 4'sd0;
    dut.w2 = 4'sd0;
    dut.w3 = 4'sd0;
    dut.bias = -4'sd8;

    x = 4'b0001;
    label = 1'b1;
    train = 1'b1;

    #10;
    start = 1'b1;
    #10;
    start = 1'b0;

    wait(done == 1'b1);
    #1;

    $display("--------------------------");
    $display("CUARTA PRUEBA: SATURACION POSITIVA");
    $display("Prediction: %0d", prediction);
    $display("w0: %0d", dut.w0);
    $display("Bias: %0d", dut.bias);
    $display("--------------------------");
    // QUINTA PRUEBA: SATURACION NEGATIVA

    // Preparar pesos y bias
    dut.w0 = 4'b1000;  // -8
    dut.w1 = 4'sd7;    // +7
    dut.w2 = 4'sd0;
    dut.w3 = 4'sd0;
    dut.bias = 4'sd7;  // +7

    x = 4'b0011;
    label = 1'b0;
    train = 1'b1;

    #10;
    start = 1'b1;
    #10;
    start = 1'b0;

    wait(done == 1'b1);
    #1;

    $display("--------------------------");
    $display("QUINTA PRUEBA: SATURACION NEGATIVA");
    $display("Prediction: %0d", prediction);
    $display("w0: %0d", dut.w0);
    $display("w1: %0d", dut.w1);
    $display("Bias: %0d", dut.bias);
    $display("--------------------------");
    // SEXTA PRUEBA: APRENDIZAJE CONSECUTIVO

    // Primera muestra: aprendizaje negativo
    x = 4'b0010;
    label = 1'b0;
    train = 1'b1;

    #10;
    start = 1'b1;
    #10;
    start = 1'b0;

    wait(done == 1'b1);
    #1;

    $display("--------------------------");
    $display("SEXTA PRUEBA: PRIMER APRENDIZAJE");
    $display("w1: %0d", dut.w1);
    $display("Bias: %0d", dut.bias);

    // Segunda muestra: sin entradas activas
    x = 4'b0000;
    label = 1'b0;
    train = 1'b1;

    #10;
    start = 1'b1;
    #10;
    start = 1'b0;

    wait(done == 1'b1);
    #1;

    $display("--------------------------");
    $display("SEXTA PRUEBA: SEGUNDO APRENDIZAJE");
    $display("w1: %0d", dut.w1);
    $display("Bias: %0d", dut.bias);
    $display("--------------------------");
    $finish;
end

initial begin
    #2000;
    $display("ERROR: tiempo de espera agotado");
    $finish;
end
initial begin
    $dumpfile("tinylearn_phase4.vcd");
    $dumpvars(0, tinylearn_phase4_tb);
end
endmodule
