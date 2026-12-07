阿杰·库马尔·达什与吉特哈布代码助手合作开发了此设计，仍需进一步研究。
AJAY DASH
🎸 ✈️ ❤️ 😴 😴

<img src="docs/figures/china_flag_waving.gif" alt="Flag of China" width="120">

---
# SystemVerilog Adder RTL & UVM Testbench — Verilator (WSL/Linux) + Surfer Waveform

[![SystemVerilog](https://img.shields.io/badge/HDL-SystemVerilog-blue.svg)](rtl/adder.sv)
[![UVM](https://img.shields.io/badge/Verification-UVM%202020.3.2-indigo.svg)](tb/adder_pkg.sv)
[![Verilator](https://img.shields.io/badge/Sim-Verilator%205.055%2B-orange.svg)](Makefile)
[![Surfer](https://img.shields.io/badge/Waveform-Surfer-teal.svg)](How_to.txt)

This repository provides a clean, self-contained **8-bit Parameterized Synchronous Adder (`adder.sv`)** and a complete **UVM Testbench (`adder_pkg.sv`, `adder_if.sv`, `tb_top.sv`)** compiled and simulated with **Verilator (`--binary --timing --trace`)** on WSL / Linux, with VCD waveform inspection in **Surfer**.

---

## Repository Structure

| Directory / File | Component | Description |
| :--- | :--- | :--- |
| **`rtl/adder.sv`** | RTL Design | Parameterized (`WIDTH = 8`) synchronous adder with `rst_n`, `valid_in`, `a`, `b`, `valid_out`, and 9-bit `sum` (including carry-out). |
| **`tb/adder_if.sv`** | Virtual Interface | SystemVerilog interface connecting the `adder` DUT signals to the UVM driver and monitor. |
| **`tb/adder_pkg.sv`** | UVM Testbench | Full UVM environment: `adder_seq_item`, `adder_sequence` (edge cases `0+0`, `255+255` + 16 random txns), `adder_driver`, `adder_monitor`, `adder_scoreboard`, `adder_agent`, `adder_env`, and `adder_test`. |
| **`tb/tb_top.sv`** | Top Module | Clock generator (`10ns` period), DUT & interface instantiation, `$dumpfile("adder.vcd")`, `uvm_config_db` setup, and `run_test("adder_test")`. |
| **`Makefile`** | Build & Run | Targets for `all`, `compile`, `run`, `wave`, and `clean` using `oss-cad-suite` Verilator and `uvm-verilator`. |
| **`How_to.txt`** | Setup Guide | Complete WSL / Linux installation instructions for Verilator (`oss-cad-suite`), `chipsalliance/uvm-verilator`, and Surfer. |

---

## Quick Start (WSL / Linux)

See [How_to.txt](How_to.txt) for full prerequisite installation steps (Verilator `>= 5.052` via `oss-cad-suite`, `uvm-verilator`, and Surfer).

### 1. Compile & Run UVM Simulation
```bash
make
```
Expected scoreboard output:
```text
UVM_INFO tb/adder_pkg.sv(177) @ 435000: uvm_test_top.env.scb [SCB] Summary: 18 passed, 0 failed
```

### 2. Open Waveform in Surfer
```bash
surfer adder.vcd
# or:
make wave
```
*(If WSLg Wayland has display issues, run `env -u WAYLAND_DISPLAY surfer adder.vcd`, or open [app.surfer-project.org](https://app.surfer-project.org/) in your browser and drag-and-drop `adder.vcd`.)*

### 3. Clean Build Artifacts
```bash
make clean
```

---

<p align="center">
  <img src="docs/figures/guns_and_roses.gif" alt="Guns N' Roses" width="240">
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/figures/china_flag_download_now.gif" alt="Git Download Now" width="320">
</p>
