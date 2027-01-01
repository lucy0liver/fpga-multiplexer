# Manual Basys 3 counter test - 1 January 2027

All tests below were reported as passing during the physical board test.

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
Video evidence is awaiting attachment and review.
