# Task 02: Write Verilog (simulated digital controller)

All data is synthetic / fictional practice data.

## Function
`output_y = ~reset & enable & input_a & input_b`

`reset` is active-high and has priority. There is no clock, so the logic is combinational.

## Files
| Path | Purpose |
|---|---|
| `inputs/original/` | Supplied files, unchanged |
| `inputs/synthetic/` | Test inputs created for the missing, empty and violation cases |
| `src/digital_controller.v` | Design (synthesizable output) |
| `tb/tb_digital_controller.v` | Testbench (simulation only) |
| `results/` | Logs, `validation.csv`, synthesis report, waveform |
| `.vscode/tasks.json` | One-step build and test in VS Code |

## Setup and run
Tools: Icarus Verilog (tested with 12.0). Optional: Yosys (tested with 0.33) for the synthesis check.

1. Install Icarus Verilog. Windows: https://bleyer.org/icarus/ (tick "Add to PATH"). Ubuntu: `sudo apt install iverilog`. macOS: `brew install icarus-verilog`.
2. In VS Code, open this folder (File > Open Folder).
3. Press Ctrl+Shift+B (Cmd+Shift+B on macOS).

Synthesis check:
`yosys -p "read_verilog src/digital_controller.v; synth -top digital_controller; check -assert; stat"`

## Workflow (original to output)
1. Read the 16 practice rows and the data dictionary.
2. No preceding task output was available, so the baseline rule was reconstructed from the data:
   `expected_output` is 1 only in row T08.
3. Wrote the module and a CSV-driven testbench.
4. Ran the normal, missing, empty and violation cases, then synthesis.

`T01`-`T03` in `validation.csv` are test IDs, not the `case_id` values in the practice data.

## Assumptions and decisions
- All signals are 1 bit and may only be 0 or 1. Anything else is rejected by the testbench.
- Missing values are reported and never filled in.
- Windows (CRLF) line endings are accepted.

## Results
- 16/16 practice rows pass. These cover all 16 input combinations of the 4 signals.
- Synthesis: 3 logic cells; `check` found 0 problems.
- A copy of the design with `~reset` removed fails row T16, so the testbench detects that error.

## Limitations
- Input checking is done by the testbench, not by the hardware.
- Behaviour with unknown (x) or floating signals was not tested.
- Simulation and generic synthesis only: no timing analysis or FPGA test.
- The CSV reader expects the six columns in the given order, with no quoted fields.

## Debugging note
The first testbench rejected every normal row because Verilog has no `\r` escape,
so CRLF endings were not stripped. It now compares against `8'h0D`.
