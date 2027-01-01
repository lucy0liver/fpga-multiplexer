# Verilog multiplexer: design and verification

My introductory FPGA project: a two-input, one-bit multiplexer written in Verilog and checked using a self-checking testbench in Vivado 2025.2.

**Status:** behavioral simulation passed all eight binary input combinations. On 1 January 2027, I programmed the Basys 3 and manually checked all eight switch combinations against the same truth table; all eight passed.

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
constraints/basys3_mux.xdc Basys 3 switch and LED pin assignments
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

## Physical board validation - 1 January 2027

I used a Digilent Basys 3 (Artix-7, `xc7a35tcpg236-1`) and Vivado 2025.2. With the new UGREEN data cable, Windows detected USB Serial Converter A and B and Vivado opened the JTAG target. I added the XDC constraints, completed synthesis, implementation and bitstream generation, then loaded `mux2.bit` through Hardware Manager.

| Verilog port | Board component | Package pin |
| --- | --- | --- |
| a | SW0 | V17 |
| b | SW1 | V16 |
| sel | SW2 | W16 |
| y | LD0 | U16 |

All four ports use `LVCMOS33`. Pin assignments follow [Digilent's Basys 3 master XDC](https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc).

| SW2 (sel) | SW0 (a) | SW1 (b) | Expected LD0 | Manual result |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | OFF | Pass |
| 0 | 0 | 1 | OFF | Pass |
| 0 | 1 | 0 | ON | Pass |
| 0 | 1 | 1 | ON | Pass |
| 1 | 0 | 0 | OFF | Pass |
| 1 | 0 | 1 | ON | Pass |
| 1 | 1 | 0 | OFF | Pass |
| 1 | 1 | 1 | ON | Pass |

With SW2 low, LD0 followed SW0. With SW2 high, LD0 followed SW1. Changing the unselected input did not change the output. This is a manual functional test, not a measurement of propagation delay or timing closure.

| LD0 on | LD0 off |
| --- | --- |
| ![LD0 illuminated during physical mux testing](evidence/mux_board_ld0_on.jpg) | ![LD0 off during physical mux testing](evidence/mux_board_ld0_off.jpg) |

The photographs show representative output states. The eight-case results above are my manual test record; the photos alone do not document every input combination. The seven-segment display is outside this design's test scope.

### Reproduce the board test

Create a Vivado RTL project for `xc7a35tcpg236-1`. Add `rtl/mux2.v` as a design source and `constraints/basys3_mux.xdc` as a constraints source, with `mux2` as the top module. Add `sim/tb_mux2.v` as a simulation source to repeat the simulation separately.

Run synthesis, implementation and Generate Bitstream. In Hardware Manager, open the target, select the FPGA and use Program Device to load the generated `mux2.bit`. Apply the switch combinations above and check LD0. A JTAG load is volatile: the mux must be loaded again after power removal unless separately written to configuration flash.

## Related project: four-bit counter

The [counter project](counter/README.md) adds synchronous reset, enable and a one-second board enable. All 27 core simulation checks and the manual Basys 3 tests passed. It includes the Verilog, testbench, pin constraints and test records.
