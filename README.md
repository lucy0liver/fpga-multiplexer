# Verilog multiplexer: design and verification

My introductory FPGA project: a two-input, one-bit multiplexer written in Verilog and checked using a self-checking testbench in Vivado 2025.2.

**Status:** behavioral simulation passed all eight binary input combinations. Physical switch-to-LED testing on the Basys 3 is pending. This repository currently demonstrates RTL design and simulation, not completed board validation.

## What the circuit does

The select input chooses which data input reaches the output:

```verilog
assign y = sel ? b : a;
```

| sel | Output y |
| --- | --- |
| 0 | a |
| 1 | b |

This is combinational logic, so it needs no clock or reset.

## Verification

The testbench applies every combination of `{sel, a, b}`, holds each for 10 ns, then compares the output against an independently written truth table. A case-inequality check (`!==`) also detects unknown output values at the check point.

| Run | Result |
| --- | --- |
| Original design | All eight combinations passed; finished at 80 ns |
| Deliberate selection fault | Checker reported `sel=0 a=0 b=1 y=1 expected=0` at 20 ns |
| Restored design | All eight combinations passed again; finished at 80 ns |

For the fault test I reversed the selection expression to `sel ? a : b`, then restored the correct expression. The failure demonstrated that the checker detected this particular fault. It does not establish coverage of every possible fault.

### Restored passing simulation

![Restored passing waveform and console output](evidence/mux_restored_pass_full_waveform.png)

The applied inputs span 0-80 ns. The console records `PASS: all 8 input combinations passed`. The `expected` signal is assigned after each 10 ns delay, immediately before checking, so it may look delayed relative to `y` between checks. The test compares values at the check points, not continuously.

### Deliberate failure

![Deliberate selection fault detected at 20 ns](evidence/mux_deliberate_failure.png)

[Original passing screenshot](evidence/mux_baseline_pass.png) | [Restored passing console excerpt](evidence/restored-pass.txt)

## Files

```text
rtl/mux2.v                 Multiplexer RTL
sim/tb_mux2.v              Exhaustive binary-input testbench
scripts/simulate.tcl       Recreate and launch a simulation project
evidence/                 Recorded screenshots, console excerpt and waveform layout
```

The source and testbench are copied from my working project. Vivado-generated caches and simulation binaries are excluded. The `.wcfg` file stores the waveform display configuration, not the simulation data. Screenshots are historical evidence and may show local project paths.

## Run in Vivado

With Vivado 2025.2 available, run from the repository root:

```text
vivado -mode batch -source scripts/simulate.tcl
```

The script creates an ignored `build/` directory and uses the Basys 3 part `xc7a35tcpg236-1`. Check the simulator output for the PASS message or a test failure; process completion alone is not evidence of a passing test.

Alternatively, create an RTL project in Vivado, add `rtl/mux2.v` as a design source and `sim/tb_mux2.v` as a simulation source. Set `tb_mux2` as the simulation top and run behavioral simulation. Add `a`, `b`, `sel`, `y` and `expected` to the waveform, then use Zoom Fit.

## What I learnt

- How a Verilog module describes a combinational circuit.
- How a testbench drives inputs and checks expected outputs without physical hardware.
- Why a deliberate fault is useful for testing the checker itself.
- How waveform inspection complements a clear PASS/FAIL message.

## Next step

Assign switches and an LED using the Basys 3 constraints, build the bitstream and test the selection behaviour on the physical board. Record those results once tested.

