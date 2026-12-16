# Task 01: Specify Logic (Simulated Digital Controller)

All data is synthetic: a fictional practice case.

## Signals
| Signal | Direction | Meaning |
|---|---|---|
| clk | input | Clock, rising edge active |
| reset | input | Synchronous reset, active high |
| enable | input | Active high |
| input_a, input_b | input | 1-bit data |
| out | output | Registered output |

## Truth table (value of out after a rising clock edge)
| reset | enable | input_a | input_b | out |
|---|---|---|---|---|
| 1 | - | - | - | 0 |
| 0 | 0 | - | - | 0 |
| 0 | 1 | 0 | - | 0 |
| 0 | 1 | 1 | 0 | 0 |
| 0 | 1 | 1 | 1 | 1 |

"-" means don't care. The full 16-row table is in `truth-table.csv`.

Boolean expression: `out(next) = ~reset & enable & input_a & input_b`

## Clock and reset assumptions
These are design decisions; the practice data has no clock column.
1. Clock period is 10 ns (assumed value for simulation).
2. `out` changes only on the rising edge of `clk`.
3. `reset` is synchronous and has priority over `enable`.
4. Inputs must be stable before the rising edge.
5. A reset pulse must cover a rising edge to take effect.
6. `expected_output` is the output after one rising edge.
7. Missing values are never replaced with 0 or 1.

## Workflow
1. `practice-data.csv` (original, unchanged, 16 records)
2. `controller.v` implements the truth table
3. `tb_controller.v` reads the CSV and compares results
4. `simulation.log` holds the output
5. `validation-results.csv` records three test cases

## How to reproduce
    iverilog -o sim controller.v tb_controller.v
    vvp sim

Tools: Icarus Verilog 12.0; AI assistant (Claude) used for drafting.

## Results
- Practice data: 16/16 passed
- Validation cases: 3/3 passed

## Limitations
- Simulation only: no synthesis, timing or setup/hold analysis.
- The unknown value `x` exists only in simulation; real hardware reads 0 or 1.
- An unknown `reset` is treated as not asserted by this Verilog code.
- A missing input does not always give `x` (for example, `x & 0 = 0`).
- Clock and reset behavior are assumptions, not supplied requirements.
- 
## Evidence
EDA Playground (Icarus Verilog 12.0): https://edaplayground.com/x/DYHX
