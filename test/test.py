import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_tinylearn(dut):

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0

    # Iniciar reloj
    cocotb.start_soon(
        Clock(dut.clk, 10, unit="ns").start()
    )

    # Reset activo en bajo
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 3)

    # Liberar reset
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    # Iniciar inferencia con X=0000 y TRAIN=0
    dut.ui_in.value = 0b01000000

    await ClockCycles(dut.clk, 1)

    # Retirar START
    dut.ui_in.value = 0

    # Esperar finalización
    for _ in range(15):
        await ClockCycles(dut.clk, 1)
        if int(dut.uo_out.value) & 0b10:
            break

    # Con pesos y bias inicializados en cero,
    # la predicción esperada es 1.
    assert (int(dut.uo_out.value) & 1) == 1

    # Las salidas no utilizadas deben permanecer en cero
    assert (int(dut.uo_out.value) & 0b11111100) == 0
