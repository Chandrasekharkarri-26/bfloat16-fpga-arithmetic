# BFLOAT16 Arithmetic on FPGA

Verilog implementation of **bfloat16 (Brain Floating Point) addition and subtraction**, deployed on the **Basys 3 (Artix-7)** FPGA board with Xilinx Vivado.

Bfloat16 uses 1 sign bit, 8 exponent bits (same range as IEEE 754 single precision) and 7 mantissa bits, trading precision for hardware efficiency in AI/ML workloads. This project implements the arithmetic datapath from scratch in RTL and interacts with it through the board's switches, buttons, LEDs and seven-segment display.

## Modules

- `rtl/bfloat16_adder.v` — combinational bfloat16 adder: exponent comparison, mantissa alignment with guard/round/sticky bits, sign handling, normalisation and rounding
- `rtl/bfloat16_subtractor.v` — bfloat16 subtractor with the same datapath structure
- `rtl/bfloat16_ssd.v` — top module (`ssd`): switch/button input selection for operands A and B, operation select, seven-segment display output
- `rtl/clk.v` — clock divider for display multiplexing

## Board interaction

Operands are entered with the Basys 3 switches and buttons; the selected operation (add or subtract) result is shown on the LEDs and seven-segment display.

## Documentation

`docs/project-report.docx` — full project report: format summary, module descriptions and implementation details.

## Skills demonstrated

Verilog RTL design · floating-point datapath design · mantissa alignment and rounding · FPGA implementation on Artix-7 · Vivado flow · board-level I/O interfacing

*Chandra Sekhar Karri, ECE, IIT Bhubaneswar*
