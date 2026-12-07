#!/usr/bin/env python3
"""Run the original waveform scenarios and additional self-checking tests."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SUITES = {
    "tb_contadores": ("sim/unit/tb_contadores.v", 6),
    "tb_mapeo_matriz": ("sim/unit/tb_mapeo_matriz.v", 3),
    "tb_rom_caracteres": ("sim/unit/tb_rom_caracteres.v", 6),
    "tb_desplazamiento": ("sim/unit/tb_desplazamiento.v", 3),
    "tb_selector_color": ("sim/unit/tb_selector_color.v", 2),
    "tb_uart_rx": ("sim/unit/tb_uart_rx.v", 2),
    "tb_uart_frase": ("sim/unit/tb_uart_frase.v", 5),
    "tb_main": ("sim/integration/tb_main.v", 5),
}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--all", action="store_true", help="Run all 40 waveform scenarios")
    parser.add_argument("--checks", action="store_true", help="Run self-checking tests")
    parser.add_argument("--test", choices=SUITES, help="Run one original testbench")
    parser.add_argument("--case", type=int, default=0, help="PRUEBA value for --test")
    parser.add_argument("--list", action="store_true", help="List available scenarios")
    parser.add_argument("--timeout", type=float, default=180, help="Seconds per command")
    args = parser.parse_args()
    if args.list:
        for top, (_, last) in SUITES.items():
            print(f"{top}: PRUEBA=0..{last}")
        print("tb_checks: automatic mapping, color, and UART checks")
        return 0
    if not (args.all or args.checks or args.test):
        parser.error("Select --all, --checks, --test, or --list")
    if args.all and args.test:
        parser.error("--all and --test are mutually exclusive")
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    if args.test and not 0 <= args.case <= SUITES[args.test][1]:
        parser.error(f"Invalid case for {args.test}")

    executables = {name: shutil.which(name) for name in ("iverilog", "vvp")}
    missing = [name for name, path in executables.items() if not path]
    if missing:
        print("Missing tools in PATH: " + ", ".join(missing), file=sys.stderr)
        return 2
    rtl = sorted((ROOT / "rtl").glob("*.v"))
    if len(rtl) != 8:
        print("Expected the eight canonical RTL files in rtl/.", file=sys.stderr)
        return 2

    jobs = []
    if args.checks:
        jobs.append(("tb_checks", None, ROOT / "sim/checks/tb_checks.v"))
    if args.all:
        for top, (bench, last) in SUITES.items():
            jobs.extend((top, case, ROOT / bench) for case in range(last + 1))
    elif args.test:
        jobs.append((args.test, args.case, ROOT / SUITES[args.test][0]))

    build = ROOT / "build/sim"
    build.mkdir(parents=True, exist_ok=True)
    results = []
    versions = {}
    for name, executable in executables.items():
        info = subprocess.run([executable, "-V"], capture_output=True, text=True, timeout=args.timeout)
        lines = (info.stdout + info.stderr).splitlines()
        versions[name] = lines[0] if lines else "unknown"
    for top, case, bench in jobs:
        label = top if case is None else f"{top}_{case}"
        work = build / label
        work.mkdir(exist_ok=True)
        output = work / "sim.vvp"
        command = [executables["iverilog"], "-g2012", "-s", top]
        if case is not None:
            command.append(f"-P{top}.PRUEBA={case}")
        command += ["-o", str(output), str(bench)] + [str(path) for path in rtl]
        print(f"RUN {label}", flush=True)
        try:
            subprocess.run(command, cwd=work, check=True, timeout=args.timeout)
            subprocess.run([executables["vvp"], str(output)], cwd=work, check=True, timeout=args.timeout)
            results.append({"name": label, "status": "completed", "self_checking": case is None})
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired, OSError) as error:
            results.append({"name": label, "status": "failed", "error": str(error)})
            print(f"FAIL {label}: {error}", file=sys.stderr)
            break
    report = {"tool_versions": versions, "results": results}
    (build / "results.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    failed = any(item["status"] == "failed" for item in results)
    print(f"{len(results)} job(s) executed; report: {build / 'results.json'}")
    print("Original waveform scenarios require visual review; completion is not a functional assertion.")
    return 1 if failed else 0

if __name__ == "__main__":
    raise SystemExit(main())
