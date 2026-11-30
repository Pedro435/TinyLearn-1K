`timescale 1ns/1ps

module tinylearn_phase4 (
    input clk,
    input reset,
    input start,
    input train,
    input [3:0] x,
    input label,

    output reg prediction,
    output reg done
);

// Banco de pesos
reg signed [3:0] w0;
reg signed [3:0] w1;
reg signed [3:0] w2;
reg signed [3:0] w3;
reg signed [3:0] bias;

// Registros de trabajo
reg [3:0] x_reg;
reg label_reg;
reg [1:0] index;

reg signed [6:0] acc;
reg update_dir;

// Control de la maquina de estados
localparam IDLE   = 4'd0,
           INIT   = 4'd1,
           ACCUM  = 4'd2,
           DECIDE = 4'd3,
           CHECK  = 4'd4,
           UPDATE = 4'd5,
           BIAS   = 4'd6,
           DONE   = 4'd7;

reg [3:0] state;

// Selector del peso
reg signed [3:0] selected_weight;
reg selected_input;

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

// Maquina de estados secuencial
always @(posedge clk) begin
    if (reset) begin
        w0 <= 0;
        w1 <= 0;
        w2 <= 0;
        w3 <= 0;
        bias <= 0;

        x_reg <= 0;
        label_reg <= 0;
        index <= 0;
        acc <= 0;
        update_dir <= 0;

        prediction <= 0;
        done <= 0;
        state <= IDLE;
    end
    else begin
        done <= 0;

        case (state)

        IDLE: begin
            if (start) begin
                x_reg <= x;
                label_reg <= label;
                state <= INIT;
            end
        end

        INIT: begin
            acc <= {{3{bias[3]}}, bias};
            index <= 0;
            state <= ACCUM;
        end

        ACCUM: begin
            if (selected_input)
                acc <= acc + {{3{selected_weight[3]}}, selected_weight};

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

            state <= CHECK;
        end

        CHECK: begin
            if (!train || (label_reg == prediction)) begin
                state <= DONE;
            end
            else begin
                if (label_reg == 1'b1)
                    update_dir <= 1'b1;
                else
                    update_dir <= 1'b0;

                index <= 0;
                state <= UPDATE;
            end
        end

        UPDATE: begin
            if (selected_input) begin
                case (index)
                    2'b00: begin
                        if (update_dir == 1'b1 && w0 < 7)
                            w0 <= w0 + 1;
                        else if (update_dir == 1'b0 && w0 > -8)
                            w0 <= w0 - 1;
                    end

                    2'b01: begin
                        if (update_dir == 1'b1 && w1 < 7)
                            w1 <= w1 + 1;
                        else if (update_dir == 1'b0 && w1 > -8)
                            w1 <= w1 - 1;
                    end

                    2'b10: begin
                        if (update_dir == 1'b1 && w2 < 7)
                            w2 <= w2 + 1;
                        else if (update_dir == 1'b0 && w2 > -8)
                            w2 <= w2 - 1;
                    end

                    2'b11: begin
                        if (update_dir == 1'b1 && w3 < 7)
                            w3 <= w3 + 1;
                        else if (update_dir == 1'b0 && w3 > -8)
                            w3 <= w3 - 1;
                    end
                endcase
            end

            if (index == 2'b11)
                state <= BIAS;
            else
                index <= index + 1'b1;
        end

        BIAS: begin
            if (update_dir == 1'b1 && bias < 7)
                bias <= bias + 1;
            else if (update_dir == 1'b0 && bias > -8)
                bias <= bias - 1;

            state <= DONE;
        end

        DONE: begin
            done <= 1'b1;
            state <= IDLE;
        end

        endcase
    end
end

endmodule
