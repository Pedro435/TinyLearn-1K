`timescale 1ns/1ps
module tinylearn_top (
    input  wire       clk,
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out
);

    // Entradas de control y datos
    wire [3:0] x;
    wire label;
    wire train;
    wire start;
    wire reset;

    // Salidas del perceptron
    wire prediction;
    wire done;

    // Asignacion de entradas
    assign x     = ui_in[3:0];
    assign label = ui_in[4];
    assign train = ui_in[5];
    assign start = ui_in[6];
    assign reset = ui_in[7];

    // Instancia del modulo de Fase 4
    tinylearn_phase4 perceptron (
        .clk(clk),
        .reset(reset),
        .start(start),
        .train(train),
        .x(x),
        .label(label),
        .prediction(prediction),
        .done(done)
    );

    // Asignacion de salidas
    assign uo_out[0] = prediction;
    assign uo_out[1] = done;

    // Reservadas para la siguiente ampliacion
    assign uo_out[2] = 1'b0;  // LEARN
    assign uo_out[7] = 1'b0;  // SAT

    assign uo_out[6:3] = 4'b0000;

endmodule
