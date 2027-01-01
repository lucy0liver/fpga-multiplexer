# Four-bit counter with reset and enable

My second FPGA exercise extends the multiplexer work to clocked storage. I wrote a four-bit counter, verified it with a self-checking testbench, then added a Basys 3 wrapper so the LEDs count at a visible rate.

**Status:** all 27 core-counter simulation checks passed at 266 ns. Synthesis, implementation and bitstream generation completed, and all manual board tests passed on 1 January 2027.

[Download the Basys 3 demo (MP4, 25 seconds, silent)](https://raw.githubusercontent.com/lucy0liver/fpga-multiplexer/main/counter/evidence/counter4-board.mp4) · [Board tests and timestamps](evidence/board-tests.md)

![LD3 to LD0 show 1111, 0000 and 0001 in three frames one second apart](evidence/counter4-wrap.jpg)

At 15, 16 and 17 seconds, the four LEDs show 15, 0 and 1. The counter wraps because four bits can only store values from 0 to 15.

## Core behaviour

On each rising clock edge, synchronous reset sets the count to zero. Otherwise, enable increments the count; with enable low it holds the stored value. Reset has priority. Four bits represent 0-15, so 15 wraps to zero.

## Verification

The testbench checks reset, holding at zero and non-zero values, counting through 1-15, reset while enabled, repeated reset, wraparound, continued counting and reset waiting for a rising edge. Inputs change on falling edges and checks run 1 ns after rising edges to allow nonblocking assignments to update. The 27 checks are directed functional tests, not exhaustive coverage of every possible input sequence.

![Counter simulation and passing console output](evidence/counter4_27_checks_pass.png)

[Recorded simulation log](evidence/simulate.txt)

The initial X is the unknown count before reset. The trace displays hexadecimal; a-f represent 10-15. Simulation time is not measured hardware performance. These tests exercise `counter4`; the timer and switch synchronisers in `counter4_board` are separately exercised through the physical board tests, not by this testbench.

## Board wrapper

The design keeps the board's 100 MHz clock. A 27-bit timer counts from 0 through 99,999,999 and produces a one-cycle enable once per 100 million cycles. The four-bit counter advances only when that tick and the synchronised enable switch are both high. No slow clock is generated.

Each switch passes through two registers marked `ASYNC_REG`, reducing the risk of metastability propagating into the control logic. This is synchronisation, not switch debouncing. Reset acts through the synchroniser and the counter's synchronous reset, without waiting for the one-second tick.

Disabling clears the timer while preserving the four-bit count. Re-enabling starts a fresh interval, so the next increment is about one second later. The timer and synchroniser startup values use FPGA-supported register initialisation; apply reset after programming to establish the core count.

| Board component | Top-level port | Package pin |
| --- | --- | --- |
| 100 MHz clock | clk | W5 |
| SW0 | reset_sw | V17 |
| SW1 | enable_sw | V16 |
| LD0 | led[0] | U16 |
| LD1 | led[1] | E19 |
| LD2 | led[2] | U19 |
| LD3 | led[3] | V19 |

The XDC specifies LVCMOS33 and a 10 ns clock period. Pin assignments follow [Digilent's Basys 3 master XDC](https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc).

## Run the simulation

From this `counter` directory, with Vivado 2025.2 available:

```text
vivado -mode batch -source scripts/simulate.tcl
```

Expect `PASS: all 27 counter checks passed` and `$finish` at 266 ns. Inspect the simulator messages; process completion alone is not proof of a passing test. Generated files go under the ignored `build/` directory.

## Build and test on Basys 3

1. Create an RTL project for `xc7a35tcpg236-1`.
2. Add both files from `rtl/` as design sources and the XDC from `constraints/`.
3. Set `counter4_board` as the design top. For core simulation, add `sim/tb_counter4.v` as a simulation source and use `tb_counter4` as the simulation top.
4. Run synthesis, implementation and Generate Bitstream.
5. Set SW0 high and SW1 low, then program the board with `counter4_board.bit` through Hardware Manager. This is a volatile JTAG configuration.
6. Release reset and enable counting. Read LD3-LD0 as a binary number, with LD0 worth 1, LD1 worth 2, LD2 worth 4 and LD3 worth 8.
7. Check pause/resume, reset while enabled and 15-to-0 wraparound using the [manual test record](evidence/board-tests.md).

The board tests confirmed visible counting and control behaviour. No precise frequency measurement or timing-report analysis is claimed.
