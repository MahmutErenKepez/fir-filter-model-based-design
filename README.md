# FIR Low-Pass Filter: Model-Based Design from MATLAB to FPGA

An end-to-end model-based design (MBD) flow for a digital FIR filter:
**MATLAB Filter Designer → Simulink → HDL Coder (SystemVerilog) → Vivado synthesis and simulation.**

## Filter specification

| Parameter | Value |
|---|---|
| Response | Low-pass |
| Method | FIR, Window (Kaiser, β = 0.5) |
| Order | 15 (16 taps) |
| Sampling frequency | 20 kHz |
| Cutoff frequency | 2 kHz |
| Arithmetic | Native double-precision floating point (HDL Coder `UseFloatingPoint = on`) |
| Architecture | Fully parallel (one multiplier per tap) |
| Pipeline latency | 174 clock cycles |

## Repository layout

```
model/        Simulink model (FIR_Filter_MEK.slx), cosimulation model, filter design (.fda)
hdl/          HDL Coder generated SystemVerilog: Filter.sv, Filter_pkg.sv, nfp_add/mul_double.sv
sim/          Generated self-checking testbench (Filter_tb.sv, stimulus and reference embedded)
constraints/  Clock constraint (100 MHz)
scripts/      run_sim.tcl: portable Vivado batch simulation
```

## Run the simulation

With Vivado:

```bash
vivado -mode batch -source scripts/run_sim.tcl
```

Or with xsim directly:

```bash
xvlog -sv hdl/Filter_pkg.sv hdl/nfp_add_double.sv hdl/nfp_mul_double.sv hdl/Filter.sv sim/Filter_tb.sv
xelab Filter_tb -s sim --override_timeunit --timescale 1ns/1ns
xsim sim -R           # -> **************TEST COMPLETED (PASSED)**************
```

The testbench compares the RTL output with the Simulink reference sample by sample.

## Notes
- **Cosimulation issue:** HDL Verifier cosimulation between MATLAB R2024b and Vivado 2024.2 failed because the Xilinx simulator kernel library was renamed in 2024.2 (`librdi_simulator_kernel.dll` → `xv_simulator_kernel.dll`). Verification was moved to a standalone HDL Coder testbench run natively in Vivado.
- **Resource usage:** On a small Zynq-7010 device the double-precision, fully parallel design is far larger than the chip (LUT 258 %, FF 113 %, DSP 100 %). A fixed-point or serialized architecture would be the next step toward a design that fits.

*Course project: EED4520 Fundamentals of VLSI Design, Assignment 1 (Dokuz Eylül University).*
