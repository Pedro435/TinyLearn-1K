
`timescale 1ns/1ps

module tinylearn_phase5_tb;

    reg clk;
    reg [7:0] ui_in;
    wire [7:0] uo_out;

    // Instancia del modulo superior
    tinylearn_top dut (
        .clk(clk),
        .ui_in(ui_in),
        .uo_out(uo_out)
    );

    // Generador de reloj: periodo de 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("tinylearn_phase5.vcd");
        $dumpvars(0, tinylearn_phase5_tb);

        $display("==============================");
        $display(" TINYLEARN-1K - FASE 5");
        $display(" PRUEBAS DE INTEGRACION");
        $display("==============================");

        // Inicializacion
        ui_in = 8'b00000000;

        // PRUEBA 1: RESET
        $display("");
        $display("PRUEBA 1: RESET");

        @(negedge clk);
        ui_in[7] = 1'b1;

        repeat (2) @(negedge clk);

        ui_in[7] = 1'b0;

        $display("Reset aplicado.");

        // PRUEBA 2: PRIMER APRENDIZAJE
        // x=0000, label=0, train=1
        // Pesos y bias comienzan en cero.
        // Prediction esperada = 1.
        $display("");
        $display("PRUEBA 2: PRIMER APRENDIZAJE");

        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);

        if (uo_out[0] !== 1'b1)
            $display("ERROR: Prediccion incorrecta.");
        else
            $display("OK: Primera prediccion correcta.");

        wait (uo_out[1] == 1'b0);

        // PRUEBA 3: SEGUNDA PREDICCION
        // El bias ya debe haberse actualizado a -1.
        // Con x=0000, prediction esperada = 0.
        $display("");
        $display("PRUEBA 3: SEGUNDA PREDICCION");

        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);

        if (uo_out[0] !== 1'b0)
            $display("ERROR: Segunda prediccion incorrecta.");
        else
            $display("OK: Segunda prediccion correcta.");

        wait (uo_out[1] == 1'b0);

        // PRUEBA 4: ACTUALIZACION POSITIVA
        // El bias anterior es -1.
        // x=0000 y label=1 producen prediction=0.
        // El error es +1 y el bias debe incrementarse.
        $display("");
        $display("PRUEBA 4: ACTUALIZACION POSITIVA");

        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4]   = 1'b1;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);

        if (uo_out[0] !== 1'b0)
            $display("ERROR: Actualizacion positiva incorrecta.");
        else
            $display("OK: Prediccion previa a actualizacion correcta.");

        wait (uo_out[1] == 1'b0);

        // PRUEBA 5: TRAIN DESACTIVADO
        // x=0000 y label=0.
        // Prediction=1, pero TRAIN=0 impide actualizar.
        $display("");
        $display("PRUEBA 5: TRAIN DESACTIVADO");

        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b0;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);

        if (uo_out[0] !== 1'b1)
            $display("ERROR: Resultado inesperado con TRAIN=0.");
        else
            $display("OK: Prediccion sin entrenamiento correcta.");

        wait (uo_out[1] == 1'b0);

        // PRUEBA 6: CONFIRMAR QUE NO HUBO APRENDIZAJE
        // Repetimos la misma entrada.
        // La prediccion debe continuar siendo 1.
        $display("");
        $display("PRUEBA 6: CONSERVACION SIN TRAIN");

        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b0;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);

        if (uo_out[0] !== 1'b1)
            $display("ERROR: El modelo cambio sin TRAIN.");
        else
            $display("OK: El modelo conservo su comportamiento.");

        wait (uo_out[1] == 1'b0);

        // PRUEBA 7: APRENDIZAJE DE UN PESO
        // x0=1, label=0 y train=1.
        // La prediccion inicial es 1.
        // El error es -1.
        // w0 debe cambiar de 0 a -1.
        // El bias debe cambiar de 0 a -1.

        $display("");
        $display("PRUEBA 7: APRENDIZAJE DEL PESO W0");

        @(negedge clk);
        ui_in[3:0] = 4'b0001;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);
        $display("W0         = %0d",
                 $signed(dut.perceptron.w0));
        $display("Bias       = %0d",
                 $signed(dut.perceptron.bias));

        if (dut.perceptron.w0 !== 4'b1111)
            $display("ERROR: W0 no se actualizo correctamente.");
        else
            $display("OK: W0 cambio de 0 a -1.");

        if (dut.perceptron.bias !== 4'b1111)
            $display("ERROR: Bias no se actualizo correctamente.");
        else
            $display("OK: Bias cambio de 0 a -1.");

        wait (uo_out[1] == 1'b0);
        // PRUEBA 8: APRENDIZAJE DEL PESO W1
        // x1=1, label=1 y train=1.
        // Despues de la prueba 7:
        // bias=-1 y w1=0.
        // Prediction esperada=0.
        // Error=+1.
        // w1 debe cambiar de 0 a +1.
        // Bias debe cambiar de -1 a 0.

        $display("");
        $display("PRUEBA 8: APRENDIZAJE DEL PESO W1");

        @(negedge clk);
        ui_in[3:0] = 4'b0010;
        ui_in[4]   = 1'b1;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);
        if (uo_out[0] !== 1'b0)
            $display("ERROR: Prediction incorrecta en W1.");
        else
            $display("OK: Prediction correcta para W1.");
        $display("W1         = %0d",
                 $signed(dut.perceptron.w1));
        $display("Bias       = %0d",
                 $signed(dut.perceptron.bias));

        if (dut.perceptron.w1 !== 4'b0001)
            $display("ERROR: W1 no se actualizo correctamente.");
        else
            $display("OK: W1 cambio de 0 a +1.");

        if (dut.perceptron.bias !== 4'b0000)
            $display("ERROR: Bias no se actualizo correctamente.");
        else
            $display("OK: Bias cambio de -1 a 0.");

        wait (uo_out[1] == 1'b0);
        // PRUEBA 9: APRENDIZAJE DEL PESO W2
        // Estado anterior:
        // W0=-1, W1=+1, W2=0, Bias=0.
        // x2=1, label=0 y train=1.
        // W2 debe cambiar de 0 a -1.
        // Bias debe cambiar de 0 a -1.

        $display("");
        $display("PRUEBA 9: APRENDIZAJE DEL PESO W2");

        @(negedge clk);
        ui_in[3:0] = 4'b0100;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE       = %b", uo_out[1]);
        $display("W0         = %0d", $signed(dut.perceptron.w0));
        $display("W1         = %0d", $signed(dut.perceptron.w1));
        $display("W2         = %0d", $signed(dut.perceptron.w2));
        $display("Bias       = %0d", $signed(dut.perceptron.bias));

        if (uo_out[0] !== 1'b1)
            $display("ERROR: Prediction incorrecta en W2.");
        else
            $display("OK: Prediction correcta para W2.");

        if (dut.perceptron.w2 !== 4'b1111)
            $display("ERROR: W2 no se actualizo.");
        else
            $display("OK: W2 cambio de 0 a -1.");

        if (dut.perceptron.w0 !== 4'b1111)
            $display("ERROR: W0 fue modificado.");
        else
            $display("OK: W0 se conservo en -1.");

        if (dut.perceptron.w1 !== 4'b0001)
            $display("ERROR: W1 fue modificado.");
        else
            $display("OK: W1 se conservo en +1.");

        if (dut.perceptron.bias !== 4'b1111)
            $display("ERROR: Bias no se actualizo.");
        else
            $display("OK: Bias cambio de 0 a -1.");

        wait (uo_out[1] == 1'b0);
        // ==========================================
        // PRUEBA 10: APRENDIZAJE DEL PESO W3
        // ==========================================

        $display("");
        $display("PRUEBA 10: APRENDIZAJE DEL PESO W3");

        // Estado anterior:
        // W0=-1, W1=+1, W2=-1, W3=0, Bias=-1.

        // Entrada x=1000, label=1, train=1.
        // Prediction esperada=0.
        // W3 debe cambiar de 0 a +1.
        // Bias debe cambiar de -1 a 0.

        @(negedge clk);
        ui_in[3:0] = 4'b1000;
        ui_in[4]   = 1'b1;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        $display("Prediction = %b", uo_out[0]);
        $display("DONE = %b", uo_out[1]);
        $display("W0 = %0d", $signed(dut.perceptron.w0));
        $display("W1 = %0d", $signed(dut.perceptron.w1));
        $display("W2 = %0d", $signed(dut.perceptron.w2));
        $display("W3 = %0d", $signed(dut.perceptron.w3));
        $display("Bias = %0d", $signed(dut.perceptron.bias));

        if (uo_out[0] !== 1'b0)
            $display("ERROR: Prediction incorrecta en W3.");
        else
            $display("OK: Prediction correcta para W3.");

        if (dut.perceptron.w3 !== 4'b0001)
            $display("ERROR: W3 no se actualizo.");
        else
            $display("OK: W3 cambio de 0 a +1.");

        if (dut.perceptron.w0 !== 4'b1111)
            $display("ERROR: W0 fue modificado.");
        else
            $display("OK: W0 se conservo en -1.");

        if (dut.perceptron.w1 !== 4'b0001)
            $display("ERROR: W1 fue modificado.");
        else
            $display("OK: W1 se conservo en +1.");

        if (dut.perceptron.w2 !== 4'b1111)
            $display("ERROR: W2 fue modificado.");
        else
            $display("OK: W2 se conservo en -1.");

        if (dut.perceptron.bias !== 4'b0000)
            $display("ERROR: Bias no se actualizo a 0.");
        else
            $display("OK: Bias cambio de -1 a 0.");

        wait (uo_out[1] == 1'b0);
        // ==========================================
        // PRUEBA 11: HANDSHAKE START Y DONE
        // ==========================================

        $display("");
        $display("PRUEBA 11: HANDSHAKE START Y DONE");

        // TRAIN desactivado para evitar modificaciones.
        // Un solo pulso START debe producir una operacion.

        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b0;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        // Esperar la finalizacion.
        wait (uo_out[1] == 1'b1);
        #1;

        if (uo_out[1] !== 1'b1)
            $display("ERROR: DONE no se activo.");
        else
            $display("OK: DONE se activo.");

        // Comprobar que DONE regrese a cero.
        @(posedge clk);
        #1;

        if (uo_out[1] !== 1'b0)
            $display("ERROR: DONE no regreso a cero.");
        else
            $display("OK: DONE genero un pulso.");

        // Comprobar que no exista otra operacion
        // sin enviar un nuevo START.
        repeat (3) begin
            @(posedge clk);
            #1;
            if (uo_out[1] !== 1'b0)
                $display("ERROR: Se detecto otro pulso DONE.");
        end

        $display("Fin de verificacion del handshake.");

        $display("");
        $display("==============================");
        $display(" FIN DE PRUEBAS DE INTEGRACION");
        $display("==============================");

        #20;
        $finish;

    end

    // Proteccion contra esperas infinitas
    initial begin
        #10000;
        $display("ERROR: Tiempo de simulacion agotado.");
        $finish;
    end


endmodule
