# Manual Basys 3 counter test - 1 January 2027

I programmed the Basys 3 with `counter4_board.bit` and checked the four rightmost LEDs. All six checks passed.

| Test | Observed result |
| --- | --- |
| Reset and disabled start | LD3-LD0 showed 0000 |
| Enabled counting | Binary count advanced approximately once per second |
| Pause | Non-zero value held while SW1 was low |
| Resume | Counting continued from the held value |
| Reset priority | SW0 high returned the count to zero while SW1 remained high |
| Wraparound | 1110 -> 1111 -> 0000 -> 0001 |

SW0 is reset, SW1 is enable. Read the LEDs LD3, LD2, LD1, LD0.
This records a manual functional test, not a measured frequency or timing-closure result.

## Video guide

[Download the board demo (MP4, 24.6 seconds, silent)](https://raw.githubusercontent.com/lucy0liver/fpga-multiplexer/main/counter/evidence/counter4-board.mp4)

| Time | What to look for on LD3-LD0 |
| --- | --- |
| 0:09-0:12 | The count holds at `1011` (11) and then advances to `1100` (12). |
| 0:15-0:17 | All four LEDs light, go out together and then LD0 lights. |
| 0:18-0:22 | I reset the count to zero, release reset and the count starts again. |

![Counter wraparound at 15, 16 and 17 seconds](counter4-wrap.jpg)

From left to right, the LEDs show `1111` (15), `0000` (0) and `0001` (1). The last frame shows that the counter carried on counting after it wrapped.
