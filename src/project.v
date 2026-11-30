// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module tt_um_pedro435_tinylearn_1k (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    wire prediction;
    wire done;

    tinylearn_phase4 perceptron (
        .clk(clk),
        .reset(~rst_n),
        .start(ui_in[6]),
        .train(ui_in[5]),
        .x(ui_in[3:0]),
        .label(ui_in[4]),
        .prediction(prediction),
        .done(done)
    );

    assign uo_out = {6'b0, done, prediction};
    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;

    wire _unused = &{ena, uio_in, 1'b0};

endmodule

`default_nettype wire
