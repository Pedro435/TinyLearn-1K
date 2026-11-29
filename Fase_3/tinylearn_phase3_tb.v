`timescale 1ns/1ps

module tinylearn_phase3_tb;

reg clk;
reg reset;
reg start;

reg [3:0] x;

reg load_en;

reg signed [3:0] load_w0;
reg signed [3:0] load_w1;
reg signed [3:0] load_w2;
reg signed [3:0] load_w3;
reg signed [3:0] load_bias;

wire prediction;
wire done;

// Instancia de nuestra neurona

tinylearn_phase3 uut (
    .clk(clk),
    .reset(reset),
    .start(start),
    .x(x),

    .load_en(load_en),
    .load_w0(load_w0),
    .load_w1(load_w1),
    .load_w2(load_w2),
    .load_w3(load_w3),
    .load_bias(load_bias),

    .prediction(prediction),
    .done(done)
);

// Reloj de 10 ns

always #5 clk = ~clk;

initial begin

    $dumpfile("tinylearn_phase3.vcd");
    $dumpvars(0, tinylearn_phase3_tb);

    clk = 0;
    reset = 1;
    start = 0;
    load_en = 0;

    x = 4'b0000;

    load_w0 = 0;
    load_w1 = 0;
    load_w2 = 0;
    load_w3 = 0;
    load_bias = 0;

    #20;
    reset = 0;

    // Cargar pesos y bias

    load_en = 1;

    load_w0 = 2;
    load_w1 = -1;
    load_w2 = 3;
    load_w3 = -2;
    load_bias = -1;

    #10;
    load_en = 0;

    // Aplicar entradas: x0=1, x1=0, x2=1, x3=1

    x = 4'b1101;

    #10;
    start = 1;

    #10;
    start = 0;

    wait(done == 1);

    #1;

    $display("--------------------------------");
    $display("Resultado de la neurona");
    $display("Entradas: %b", x);
    $display("Prediccion: %b", prediction);
    $display("Score esperado: 2");
    $display("--------------------------------");

    if (prediction == 1)
        $display("PRUEBA CORRECTA");
    else
        $display("REVISAR RESULTADO");

    #20;// Segunda prueba: todas las entradas en cero
x = 4'b0000;
#10;
start = 1;
#10;
start = 0;

wait(done == 1);
#1;

$display("--------------------------------");
$display("SEGUNDA PRUEBA");
$display("Entradas: %b", x);
$display("Prediccion: %b", prediction);
$display("Score esperado: -1");
$display("--------------------------------");

if (prediction == 0)
    $display("PRUEBA CORRECTA");
else
    $display("PRUEBA INCORRECTA");

#20;// Tercera prueba: activar solamente x1
x = 4'b0010;
#10;
start = 1;
#10;
start = 0;

wait(done == 1);
#1;

$display("--------------------------------");
$display("TERCERA PRUEBA");
$display("Entradas: %b", x);
$display("Prediccion: %b", prediction);
$display("Score esperado: -2");
$display("--------------------------------");

if (prediction == 0)
    $display("PRUEBA CORRECTA");
else
    $display("PRUEBA INCORRECTA");

#20;// Cuarta prueba: activar las cuatro entradas
x = 4'b1111;
#10;
start = 1;
#10;
start = 0;

wait(done == 1);
#1;

$display("--------------------------------");
$display("CUARTA PRUEBA");
$display("Entradas: %b", x);
$display("Prediccion: %b", prediction);
$display("Score esperado: 1");
$display("--------------------------------");

if (prediction == 1)
    $display("PRUEBA CORRECTA");
else
    $display("PRUEBA INCORRECTA");

#20;// Quinta prueba: verificar persistencia de pesos
x = 4'b1000;
#10;
start = 1;
#10;
start = 0;

wait(done == 1);
#1;

$display("--------------------------------");
$display("QUINTA PRUEBA");
$display("Entradas: %b", x);
$display("Prediccion: %b", prediction);
$display("Score esperado: -3");
$display("--------------------------------");

if (prediction == 0)
    $display("PRUEBA CORRECTA");
else
    $display("PRUEBA INCORRECTA");

#20;// Sexta prueba: verificar RESET
reset = 1'b1;
#10;
reset = 1'b0;
#1;

$display("--------------------------------");
$display("SEXTA PRUEBA: RESET");
$display("w0: %d", uut.w0);
$display("w1: %d", uut.w1);
$display("w2: %d", uut.w2);
$display("w3: %d", uut.w3);
$display("bias: %d", uut.bias);
$display("--------------------------------");

if ((uut.w0 == 0) &&
    (uut.w1 == 0) &&
    (uut.w2 == 0) &&
    (uut.w3 == 0) &&
    (uut.bias == 0))
    $display("RESET CORRECTO");
else
    $display("ERROR EN RESET");

#20;// Septima prueba: recuperar operacion despues del RESET

load_en = 1'b1;
load_w0 = 4'sd1;
load_w1 = 4'sd2;
load_w2 = -4'sd1;
load_w3 = 4'sd3;
load_bias = 4'sd0;

#10;
load_en = 1'b0;

// Activar solamente x3
x = 4'b1000;

#10;
start = 1'b1;
#10;
start = 1'b0;

wait(done == 1);
#1;

$display("--------------------------------");
$display("SEPTIMA PRUEBA");
$display("Entradas: %b", x);
$display("Prediccion: %b", prediction);
$display("Score esperado: 3");
$display("--------------------------------");

if (prediction == 1)
    $display("PRUEBA CORRECTA");
else
    $display("PRUEBA INCORRECTA");

#20;

    $finish;

end

endmodule
