
`timescale 1ns/1ps

module tinylearn_mapped_tb;

    reg clk;
    reg [7:0] ui_in;
    wire [7:0] uo_out;

    integer errors;

    tinylearn_top dut (
        .clk(clk),
        .ui_in(ui_in),
        .uo_out(uo_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        ui_in = 8'b00000000;
        errors = 0;

        $display("==================================");
        $display(" PRUEBA DEL NETLIST FISICO SKY130");
        $display("==================================");

        // Aplicar RESET
        @(negedge clk);
        ui_in[7] = 1'b1;

        repeat (3) @(negedge clk);
        ui_in[7] = 1'b0;

        repeat (3) @(negedge clk);

        $display("Reset aplicado");
        $display("Salida despues de reset: %b", uo_out);

        // Activar START
        ui_in[6] = 1'b1;
        @(negedge clk);
        ui_in[6] = 1'b0;

        // Esperar DONE
        repeat (30) begin
            @(negedge clk);

            if (uo_out[1] === 1'b1) begin
                $display("DONE detectado");
                $display("Prediction = %b", uo_out[0]);
                $display("Salida completa = %b", uo_out);
                $display("PRUEBA DE HANDSHAKE: OK");
                $finish;
            end
        end

        $display("ERROR: no se detecto DONE");
        $finish;
    end

endmodule

