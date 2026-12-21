![CPU Scheduling Tournament](assets/banner.svg)

Three classic CPU scheduling algorithms run on the same processes, and the one with the lowest average waiting time wins. Written in 8086 Assembly for EMU8086.

## Features

- Validated keyboard input: 1 to 5 processes, burst times and quantum from 1 to 99
- FCFS, non-preemptive SJF (bubble sort) and Round Robin (circular queue)
- Text Gantt chart, results table and time complexity for each algorithm
- Automatic winner, including ties

## Quick start

1. Install EMU8086 (Windows).
2. Open `src/main.asm`.
3. Click **Emulate**, then **Run**.

Full steps and test cases are in [INSTRUCTIONS.txt](INSTRUCTIONS.txt). To try the logic in a browser, open `docs/index.html`.

## Sample result

Bursts `6 8 7 3`, quantum `4`:

| Algorithm | Average waiting | Average turnaround |
|---|---|---|
| FCFS | 10.25 | 16.25 |
| **SJF (winner)** | **7.00** | **13.00** |
| Round Robin | 13.25 | 19.25 |

![Gantt charts](assets/gantt.png)

![Effect of the time quantum](assets/quantum.png)

## Design

![Module flow](assets/flow.png)

| Module | Procedures | Time |
|---|---|---|
| Input | `READ_INPUT`, `READ_NUM` | O(N) |
| FCFS | `CALC_FCFS` | O(N) |
| SJF | `SORT_SJF`, `CALC_SJF` | O(N²) |
| Round Robin | `CALC_RR` | O(S) |
| Comparison | `CALC_COMPARE` | O(N) |
| Output | `PRINT_RESULTS` and helpers | O(N + S) |

N is the number of processes and S the number of Round Robin slices.

## Layout

```
src/       main.asm, the complete program
modules/   per-module excerpts and hand-checked notes
report/    project report (Word and PDF)
docs/      browser demo and expected output
tools/     Python reference model, tests and chart script
assets/    images
```

Run the tests with `python -m unittest discover tools`. They check the Python model against the documented results; they do not execute the assembly.

## Limits

All processes arrive at time 0. There are no priorities, preemptive SJF or I/O waits.

## Team

Mahnoor Irfan (modules 1, 3, 5) and Momina Habib (modules 2, 4, 6).
BSSE/Cyber, CS2151s COAL Lab, HIFA Tameer-e-Millat University. Instructor: Mr. Hammad Ahmed Abbasi.

## License

[MIT](LICENSE)
