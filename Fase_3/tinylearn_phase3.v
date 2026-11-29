`timescale 1ns/1ps
module tinylearn_phase3 (
    input clk,
    input reset,
    input start,
    input [3:0] x,

    input load_en,
    input signed [3:0] load_w0,
    input signed [3:0] load_w1,
    input signed [3:0] load_w2,
    input signed [3:0] load_w3,
    input signed [3:0] load_bias,

    output reg prediction,
    output reg done
);

reg signed [3:0] w0, w1, w2, w3;
reg signed [3:0] bias;

reg [3:0] x_reg;
reg [1:0] index;

reg signed [6:0] acc;
reg signed [3:0] selected_weight;
reg selected_input;

localparam IDLE   = 3'd0;
localparam INIT   = 3'd1;
localparam ACCUM  = 3'd2;
localparam DECIDE = 3'd3;
localparam DONE   = 3'd4;

reg [2:0] state;

always @(*) begin
    case (index)
        2'b00: selected_weight = w0;
        2'b01: selected_weight = w1;
        2'b10: selected_weight = w2;
        2'b11: selected_weight = w3;
        default: selected_weight = 4'sd0;
    endcase
end

always @(*) begin
    selected_input = x_reg[index];
end

always @(posedge clk) begin

    if (reset) begin
        w0 <= 4'sd0;
        w1 <= 4'sd0;
        w2 <= 4'sd0;
        w3 <= 4'sd0;
        bias <= 4'sd0;

        x_reg <= 4'b0000;
        index <= 2'b00;
        acc <= 7'sd0;

        prediction <= 1'b0;
        done <= 1'b0;
        state <= IDLE;

    end else begin

        done <= 1'b0;

        case (state)

            IDLE: begin
                if (load_en) begin
                    w0 <= load_w0;
                    w1 <= load_w1;
                    w2 <= load_w2;
                    w3 <= load_w3;
                    bias <= load_bias;
                end
                else if (start) begin
                    x_reg <= x;
                    state <= INIT;
                end
            end

            INIT: begin
                acc <= {{3{bias[3]}}, bias};
                index <= 2'b00;
                state <= ACCUM;
            end

            ACCUM: begin
                if (selected_input)
                    acc <= acc +
                        {{3{selected_weight[3]}},
                         selected_weight};

                if (index == 2'b11)
                    state <= DECIDE;
                else
                    index <= index + 1'b1;
            end

            DECIDE: begin
                if (acc >= 0)
                    prediction <= 1'b1;
                else
                    prediction <= 1'b0;

                state <= DONE;
            end

            DONE: begin
                done <= 1'b1;
                state <= IDLE;
            end

            default: begin
                state <= IDLE;
            end

        endcase
    end
end

endmodule
