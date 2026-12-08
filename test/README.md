# Pin-level RTL simulation

Run the commands below from the repository root with Python 3.11+ and a simulator on PATH. The Python runner uses the same Verilog source list and cocotb tests as the template CI.

```sh
python -m pip install -r test/requirements.txt
python test/run_rtl.py --sim icarus
```

For the Questa simulator supplied with Quartus Prime, add its executable directory to PATH and select `--sim questa`. The cocotb tests drive the external clock, reset and byte interface on the template testbench. They check the three published verdicts, frame restarts, input gaps, result timing and retention, all 231 double-error position pairs, and all 22 single-error positions.

The Python runner writes its result XML in `test/sim_build/<simulator>/`. On Linux the template runs the following commands in `test/`.

```sh
make
python -m cocotb_tools.check_results results.xml
```

The GDS action supplies the standard cell models and gate-level netlist for `make GATES=yes`.
