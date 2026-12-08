"""Run the same pin-level cocotb tests without GNU Make (e.g. on Windows)."""
import argparse
import sys
from pathlib import Path

from cocotb_tools.check_results import get_results
from cocotb_tools.runner import get_runner


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--sim", choices=["icarus", "questa"], default="icarus")
    sim = parser.parse_args().sim
    tests = Path(__file__).resolve().parent
    build = tests / "sim_build" / sim
    src = tests.parent / "src"
    source_line = next(line for line in (tests / "Makefile").read_text().splitlines()
                       if line.startswith("PROJECT_SOURCES = "))
    sources = [src / name for name in source_line.split("=", 1)[1].split()]
    runner = get_runner(sim)
    runner.build(sources=[*sources, tests / "tb.v"], hdl_toplevel="tb",
                 build_dir=build, always=True, timescale=("1ns", "1ps"))
    sys.path.insert(0, str(tests))
    report = runner.test(hdl_toplevel="tb", test_module="test", test_dir=build,
                         results_xml=str(build / "results.xml"))
    count, failures = get_results(report)
    if count == 0 or failures:
        raise SystemExit(f"{failures} failures in {count} tests")
    print(f"{sim}: {count} cocotb tests passed. {report}")


if __name__ == "__main__":
    main()
