
`timescale 1ns/1ps

module tinylearn_phase5_tb;

    reg clk;
    reg [7:0] ui_in;
    wire [7:0] uo_out;
    integer i;
    integer expected_score;
    integer expected_prediction;
    // Variables del modelo de referencia
    integer ref_w0;
    integer ref_w1;
    integer ref_w2;
    integer ref_w3;
    integer ref_bias;
    integer ref_acc;

    // Instancia del modulo superior
    tinylearn_top dut (
        .clk(clk),
        .ui_in(ui_in),
        .uo_out(uo_out)
    );
    // ==========================================
    // MODELO DE REFERENCIA INDEPENDIENTE
    // ==========================================

    task check_reference;
        input [3:0] test_x;
        begin

            // Inicializar acumulador con el bias
            ref_acc = ref_bias;

            // Sumar cada peso cuando su entrada sea 1
            if (test_x[0])
                ref_acc = ref_acc + ref_w0;

            if (test_x[1])
                ref_acc = ref_acc + ref_w1;

            if (test_x[2])
                ref_acc = ref_acc + ref_w2;

            if (test_x[3])
                ref_acc = ref_acc + ref_w3;

            // Calcular prediccion esperada
            if (ref_acc >= 0)
                expected_prediction = 1;
            else
                expected_prediction = 0;

            // Comparar modelo contra circuito
            if (uo_out[0] !== expected_prediction[0])
                $display("ERROR MODELO: Entrada=%b Esperado=%0d Obtenido=%0d",
                         test_x, expected_prediction, uo_out[0]);
            else
                $display("OK MODELO: Entrada=%b Prediccion=%0d",
                         test_x, uo_out[0]);

        end
    endtask
    // ==========================================
    // COMPARAR PESOS Y BIAS CONTRA REFERENCIA
    // ==========================================

    task check_reference_weights;
        begin

            if ($signed(dut.perceptron.w0) !== ref_w0)
                $display("ERROR MODELO: W0 esperado=%0d obtenido=%0d",
                         ref_w0, $signed(dut.perceptron.w0));
            else
                $display("OK MODELO: W0=%0d", ref_w0);

            if ($signed(dut.perceptron.w1) !== ref_w1)
                $display("ERROR MODELO: W1 esperado=%0d obtenido=%0d",
                         ref_w1, $signed(dut.perceptron.w1));
            else
                $display("OK MODELO: W1=%0d", ref_w1);

            if ($signed(dut.perceptron.w2) !== ref_w2)
                $display("ERROR MODELO: W2 esperado=%0d obtenido=%0d",
                         ref_w2, $signed(dut.perceptron.w2));
            else
                $display("OK MODELO: W2=%0d", ref_w2);

            if ($signed(dut.perceptron.w3) !== ref_w3)
                $display("ERROR MODELO: W3 esperado=%0d obtenido=%0d",
                         ref_w3, $signed(dut.perceptron.w3));
            else
                $display("OK MODELO: W3=%0d", ref_w3);

            if ($signed(dut.perceptron.bias) !== ref_bias)
                $display("ERROR MODELO: Bias esperado=%0d obtenido=%0d",
                         ref_bias, $signed(dut.perceptron.bias));
            else
                $display("OK MODELO: Bias=%0d", ref_bias);

        end
    endtask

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
        // ==========================================
               // ==========================================
        // PRUEBA 12: SATURACION DEL PESO EN +7
        // ==========================================

        $display("");
        $display("PRUEBA 12: SATURACION DEL PESO EN +7");

        // Forzar W0=+7 y Bias=-8.
        dut.perceptron.w0 = 4'b0111;
        dut.perceptron.bias = 4'b1000;

        // Score = +7 - 8 = -1.
        // Prediction=0, label=1.
        // El aprendizaje intenta incrementar W0.

        @(negedge clk);
        ui_in[3:0] = 4'b0001;
        ui_in[4]   = 1'b1;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        if (uo_out[0] !== 1'b0)
            $display("ERROR: Prediction incorrecta en saturacion +7.");
        else
            $display("OK: Prediction=0, se requiere incrementar W0.");

        wait (uo_out[1] == 1'b0);

        if (dut.perceptron.w0 !== 4'b0111)
            $display("ERROR: W0 excedio el limite +7.");
        else
            $display("OK: W0 permanecio en +7.");

        if (dut.perceptron.bias !== 4'b1001)
            $display("ERROR: Bias no cambio de -8 a -7.");
        else
            $display("OK: Bias cambio de -8 a -7.");

        ui_in[5] = 1'b0;
        // ==========================================
        // PRUEBA 13: SATURACION DEL PESO EN -8
        // ==========================================

        $display("");
        $display("PRUEBA 13: SATURACION DEL PESO EN -8");

        // Forzar W0=-8, W1=+7 y Bias=+7.
        dut.perceptron.w0 = 4'b1000;
        dut.perceptron.w1 = 4'b0111;
        dut.perceptron.bias = 4'b0111;

        // Score = -8 + 7 + 7 = +6.
        // Prediction=1, label=0.
        // El aprendizaje intenta disminuir W0.

        @(negedge clk);
        ui_in[3:0] = 4'b0011;
        ui_in[4]   = 1'b0;
        ui_in[5]   = 1'b1;
        ui_in[6]   = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;

        wait (uo_out[1] == 1'b1);
        #1;

        if (uo_out[0] !== 1'b1)
            $display("ERROR: Prediction incorrecta en saturacion -8.");
        else
            $display("OK: Prediction=1, se requiere disminuir W0.");

        wait (uo_out[1] == 1'b0);

        if (dut.perceptron.w0 !== 4'b1000)
            $display("ERROR: W0 descendio del limite -8.");
        else
            $display("OK: W0 permanecio en -8.");

        if (dut.perceptron.w1 !== 4'b0110)
            $display("ERROR: W1 no cambio de +7 a +6.");
        else
            $display("OK: W1 cambio de +7 a +6.");

        if (dut.perceptron.bias !== 4'b0110)
            $display("ERROR: Bias no cambio de +7 a +6.");
        else
            $display("OK: Bias cambio de +7 a +6.");

        ui_in[5] = 1'b0;
        // ==========================================
        // PRUEBA 14: REGRESION DE 16 COMBINACIONES
        // ==========================================

        $display("");
        $display("PRUEBA 14: REGRESION DE 16 COMBINACIONES");
        // Inicializar modelo de referencia
        ref_w0 = 1;
        ref_w1 = 1;
        ref_w2 = 1;
        ref_w3 = 1;
        ref_bias = -2;

        // Configuracion conocida:
        // W0=+1, W1=+1, W2=+1, W3=+1.
        // Bias=-2.

        dut.perceptron.w0 = 4'b0001;
        dut.perceptron.w1 = 4'b0001;
        dut.perceptron.w2 = 4'b0001;
        dut.perceptron.w3 = 4'b0001;
        dut.perceptron.bias = 4'b1110;

        // Desactivar entrenamiento.
        ui_in[5] = 1'b0;
        ui_in[4] = 1'b0;

        for (i = 0; i < 16; i = i + 1) begin

            expected_score =
                ((i >> 0) & 1) +
                ((i >> 1) & 1) +
                ((i >> 2) & 1) +
                ((i >> 3) & 1) - 2;

            if (expected_score >= 0)
                expected_prediction = 1;
            else
                expected_prediction = 0;

            @(negedge clk);
            ui_in[3:0] = i;
            ui_in[6] = 1'b1;

            @(negedge clk);
            ui_in[6] = 1'b0;

            wait (uo_out[1] == 1'b1);
            #1;
            check_reference(i[3:0]);
            check_reference_weights();

            if (uo_out[0] !== expected_prediction)
                $display("ERROR: Entrada=%b Esperado=%0d Obtenido=%0d",
                         i[3:0], expected_prediction, uo_out[0]);
            else
                $display("OK: Entrada=%b Prediccion=%0d",
                         i[3:0], uo_out[0]);

            wait (uo_out[1] == 1'b0);

        end
        $display("Fin de primera regresion.");

        // ==========================================
        // PRUEBA 15: SEGUNDA CONFIGURACION DE PESOS
        // ==========================================

        $display("");
        $display("PRUEBA 15: SEGUNDA CONFIGURACION DE PESOS");
        // Inicializar modelo de referencia
        ref_w0 = -1;
        ref_w1 =  2;
        ref_w2 =  0;
        ref_w3 =  1;
        ref_bias = -1;

        // Configuracion:
        // W0=-1, W1=+2, W2=0, W3=+1.
        // Bias=-1.

        dut.perceptron.w0 = 4'b1111;
        dut.perceptron.w1 = 4'b0010;
        dut.perceptron.w2 = 4'b0000;
        dut.perceptron.w3 = 4'b0001;
        dut.perceptron.bias = 4'b1111;

        ui_in[5] = 1'b0;
        ui_in[4] = 1'b0;

        for (i = 0; i < 16; i = i + 1) begin

            expected_score =
                -((i >> 0) & 1) +
                (2 * ((i >> 1) & 1)) +
                ((i >> 3) & 1) - 1;

            if (expected_score >= 0)
                expected_prediction = 1;
            else
                expected_prediction = 0;
            // Verificacion con modelo independiente

            @(negedge clk);
            ui_in[3:0] = i;
            ui_in[6] = 1'b1;

            @(negedge clk);
            ui_in[6] = 1'b0;

            wait (uo_out[1] == 1'b1);
            #1;
            // Comparar contra el modelo independiente
            check_reference(i[3:0]);
            check_reference_weights();

            if (uo_out[0] !== expected_prediction)
                $display("ERROR: Entrada=%b Esperado=%0d Obtenido=%0d",
                         i[3:0], expected_prediction, uo_out[0]);
            else
                $display("OK: Entrada=%b Prediccion=%0d",
                         i[3:0], uo_out[0]);

            wait (uo_out[1] == 1'b0);

        end

        $display("Fin de segunda regresion.");
        // ==========================================
        // PRUEBA 16: ENTRENAMIENTO Y CONVERGENCIA
        // ==========================================

        $display("");
        $display("PRUEBA 16: ENTRENAMIENTO Y CONVERGENCIA");
        // Inicializar modelo independiente de entrenamiento
        ref_w0 = 0;
        ref_w1 = 0;
        ref_w2 = 0;
        ref_w3 = 0;
        ref_bias = 0;

        // Inicializar pesos y bias en cero.
        dut.perceptron.w0 = 4'b0000;
        dut.perceptron.w1 = 4'b0000;
        dut.perceptron.w2 = 4'b0000;
        dut.perceptron.w3 = 4'b0000;
        dut.perceptron.bias = 4'b0000;

        // Activar entrenamiento.
        ui_in[5] = 1'b1;

        // Muestra 1: entrada 0000, etiqueta 0.
        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4] = 1'b0;
        ui_in[6] = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;
        wait (uo_out[1] == 1'b1);
        wait (uo_out[1] == 1'b0);
// Actualizacion esperada del modelo independiente
ref_bias = -1;

// Comparar los pesos y bias del circuito
check_reference_weights();

        // Muestra 2: entrada 0001, etiqueta 1.
        @(negedge clk);
        ui_in[3:0] = 4'b0001;
        ui_in[4] = 1'b1;
        ui_in[6] = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;
        wait (uo_out[1] == 1'b1);
        wait (uo_out[1] == 1'b0);
// Actualizacion esperada del modelo independiente
ref_w0 = 1;
ref_bias = 0;

// Comparar los pesos y bias del circuito
check_reference_weights();

        // Muestra 3: entrada 0000, etiqueta 0.
        @(negedge clk);
        ui_in[3:0] = 4'b0000;
        ui_in[4] = 1'b0;
        ui_in[6] = 1'b1;

        @(negedge clk);
        ui_in[6] = 1'b0;
        wait (uo_out[1] == 1'b1);
        wait (uo_out[1] == 1'b0);
// Actualizacion esperada del modelo independiente
ref_bias = -1;

// Comparar los pesos y bias del circuito
check_reference_weights();

        // Finalizar entrenamiento.
        ui_in[5] = 1'b0;
// Verificacion final del modelo independiente
check_reference_weights();

        // Verificar pesos aprendidos.
        if (dut.perceptron.w0 == 4'b0001 &&
            dut.perceptron.w1 == 4'b0000 &&
            dut.perceptron.w2 == 4'b0000 &&
            dut.perceptron.w3 == 4'b0000 &&
            dut.perceptron.bias == 4'b1111)
            $display("OK: Pesos y bias convergieron.");
        else
            $display("ERROR: Los pesos no alcanzaron el resultado esperado.");

        // Verificar las 16 combinaciones.
        $display("");
        $display("VERIFICACION DESPUES DEL ENTRENAMIENTO");

        for (i = 0; i < 16; i = i + 1) begin

            expected_prediction = i & 1;

            @(negedge clk);
            ui_in[3:0] = i;
            ui_in[6] = 1'b1;

            @(negedge clk);
            ui_in[6] = 1'b0;

            wait (uo_out[1] == 1'b1);
            #1;
check_reference(i[3:0]);
check_reference_weights();

            if (uo_out[0] !== expected_prediction)
                $display("ERROR: Entrada=%b Esperado=%0d Obtenido=%0d",
                         i[3:0], expected_prediction, uo_out[0]);
            else
                $display("OK: Entrada=%b Prediccion=%0d",
                         i[3:0], uo_out[0]);

            wait (uo_out[1] == 1'b0);

        end

        $display("Fin de prueba de entrenamiento.");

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
