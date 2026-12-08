# Project Audit Report — Adaptive Vedic MAC Accelerator

This document provides a complete, evidence-based technical audit of the uploaded Vivado project (`MAC_CapstoneProject`), Vitis workspace (`vitis_MAC`), and presentation report (`Design and FPGA Implementation of a Vedic MAC Accelerator on Zynq SoC.pptx.pdf`). Every claim, file path, module name, register address, and metric is derived directly from the inspected project files.

---

## 1. Complete File Inventory

### 1.1 Root Project & Documentation Files
| File | Size | Purpose / Role | Status |
| :--- | :--- | :--- | :--- |
| `MAC_CapstoneProject.xpr` | ~31.6 KB | Vivado 2025.2 project definition XML | Updated to reference `rtl/` & `simulation/testbenches/`; original backed up |
| `MAC_CapstoneProject.xsa` | 669,780 B | Xilinx Support Archive exported `2026-09-12` (`.bit`, `.hwh`, `ps7_init.*`, `sysdef.xml`) | Present (gitignored as release artifact) |
| `Design and FPGA Implementation of a Vedic MAC Accelerator on Zynq SoC.pptx.pdf` | 12,064,572 B | 31-slide project presentation containing diagrams, waveforms, Vivado reports, and ZedBoard validation | Present |
| `vivado/scripts/disable_pr.tcl`, `export_xsa.tcl` | 190 B / 188 B | Helper Tcl scripts calling `open_run impl_1; write_hw_platform` | Moved from root (contain original hardcoded path) |

### 1.2 RTL Source Files (Moved to `rtl/`)
All 13 Verilog files were originally in `MAC_CapstoneProject.srcs/sources_1/new/` (and identically mirrored in `MAC_CapstoneProject.gen/sources_1/bd/design_1/ipshared/16f4/src/`):

| File | Module | Role in Active Top (`vedic_mac_axi`) |
| :--- | :--- | :--- |
| `rtl/interface/vedic_mac_axi.v` | `vedic_mac_axi` | Active AXI4-Lite slave interface top module |
| `rtl/mac/vedic_mac_accelerator.v` | `vedic_mac_accelerator` | Top-level MAC core (FSM, Vedic multiplier, bypass mux, hybrid adder, registers) |
| `rtl/control/adaptive_control_fsm.v` | `adaptive_control_fsm` | 3-state adaptive FSM (`IDLE`, `EXECUTE`, `DONE`) for Zero/One/Normal mode control |
| `rtl/multiplier/vedic_8x8.v` | `vedic_8x8` | 8×8 hierarchical Urdhva Tiryakbhyam Vedic multiplier |
| `rtl/multiplier/vedic_4x4.v` | `vedic_4x4` | 4×4 hierarchical Vedic multiplier |
| `rtl/multiplier/vedic_2x2.v` | `vedic_2x2` | 2×2 gate-level Vedic multiplier |
| `rtl/adder/hybrid_rca_cla_16bit.v` | `hybrid_rca_cla_16bit` | 16-bit hybrid accumulator adder (8-bit RCA + two 4-bit CLA blocks) |
| `rtl/adder/rca_8bit.v` | `rca_8bit` | 8-bit Ripple Carry Adder (`[7:0]`) |
| `rtl/adder/cla_4bit.v` | `cla_4bit` | 4-bit Carry Look-Ahead Adder (`[11:8]` and `[15:12]`) |
| `rtl/adder/full_adder.v` | `full_adder` | 1-bit full adder building block |
| `rtl/mac/vedic_mac_datapath.v` | `vedic_mac_datapath` | **Unused in top** — combinational MAC datapath unit from earlier stage |
| `rtl/mac/vedic_mac_accumulator.v` | `vedic_mac_accumulator` | **Unused in top** — sequential MAC accumulator unit from earlier stage |
| `rtl/adder/cla_16bit.v` | `cla_16bit` | **Unused in top** — pure 16-bit CLA (four 4-bit CLA blocks), no testbench or instantiation |

### 1.3 Testbench Files (Moved to `simulation/testbenches/`)
| File | Module Under Test | Simulation Status |
| :--- | :--- | :--- |
| `tb_vedic_2x2.v` | `vedic_2x2` | Elaborates cleanly; no saved log |
| `tb_vedic_4x4.v` | `vedic_4x4` | Elaborates cleanly; no saved log |
| `tb_vedic_8x8.v` | `vedic_8x8` | Elaborates cleanly; no saved log |
| `tb_hybrid_rca_cla_16bit.v` | `hybrid_rca_cla_16bit` | Waveform PASS (`error_count = 0`) in presentation; elaborates cleanly |
| `tb_vedic_mac_datapath.v` | `vedic_mac_datapath` | Waveform PASS (`error_count = 0`) in presentation; elaborates cleanly |
| `tb_vedic_mac_accumulator.v` | `vedic_mac_accumulator` | Waveform PASS (`error_count = 0`) in presentation; elaborates cleanly |
| `tb_adaptive_control_fsm.v` | `adaptive_control_fsm` | **Fails elaboration on current RTL** — port mismatch (`.A`/`.B` vs `.A_latched`/`.B_latched`) and outdated `accumulator_enable` assertions (waveform in PDF reflects pre-refactor revision) |
| `tb_vedic_mac_accelerator.v` | `vedic_mac_accelerator` | Waveform PASS (`error_count = 0`) in presentation; elaborates cleanly |
| `tb_vedic_mac_axi.v` | `vedic_mac_axi` | **Active simulation top**; **PASS** confirmed in `tb_vedic_mac_axi_simulate.log` (`830 ns`, `ERROR COUNT = 0`) |

### 1.4 Vitis Embedded Workspace (`vitis_MAC/` & Curated `software/vitis/`)
| Artifact | Contents / Purpose |
| :--- | :--- |
| `vitis_MAC/App/src/main.c` | Bare-metal Cortex-A9 UART application (`0x40000000` AXI4-Lite driver + chained accumulator loop) |
| `vitis_MAC/App/src/lscript.ld`, `CMakeLists.txt`, `UserConfig.cmake`, `app.yaml` | Vitis Unified IDE v2025.2 build and DDR3 (`0x100000`) linker configuration |
| `vitis_MAC/App/vitis-comp.json`, `vitis_MAC/MAC/vitis-comp.json` | Vitis application (`App`) and platform (`MAC`) component descriptors |
| `vitis_MAC/App/build/App.elf` | Compiled ARM Cortex-A9 ELF (`156,076 B`) |
| `vitis_MAC/MAC/export/MAC/sw/standalone_ps7_cortexa9_0/include/xparameters.h` | Confirms `XPAR_VEDIC_MAC_AXI_0_BASEADDR = 0x40000000` and `XPAR_UART1_BASEADDR = 0xE0001000` |

### 1.5 Block Design, Synthesis Outputs & Visual Evidence
- **Block Design**: `MAC_CapstoneProject.srcs/sources_1/bd/design_1/` (mirrored in `vivado/block_design/` and `vivado/ip/vedic_mac_axi_v1_0/`).
- **Synthesis Runs**: `MAC_CapstoneProject.runs/synth_1/` and `design_1_*_synth_1/` (curated reports in `results/utilization/` and `results/synthesis/`).
- **Visual Captures**: 22 images extracted from the uploaded presentation PDF into `images/{architecture,rtl_simulation,vivado,zedboard}/`.

---

## 2. RTL Module Hierarchy

```text
design_1_wrapper
└── design_1 (design_1_i)
    ├── processing_system7_0 (xilinx.com:ip:processing_system7:5.5)
    ├── axi_smc (xilinx.com:ip:smartconnect:1.0)
    ├── rst_ps7_0_50M (xilinx.com:ip:proc_sys_reset:5.0)
    └── vedic_mac_axi_0 (design_1_vedic_mac_axi_0_0 -> vedic_mac_axi)
        └── u_accelerator (vedic_mac_accelerator)
            ├── u_fsm (adaptive_control_fsm)
            ├── u_vedic (vedic_8x8)
            │   ├── u0..u3 (vedic_4x4) [4 instances]
            │   │   └── u0..u3 (vedic_2x2) [4 instances each = 16 total]
            └── u_mac_adder (hybrid_rca_cla_16bit)
                ├── rca_lower (rca_8bit) -> 8x full_adder
                ├── cla_upper_low (cla_4bit)   [bits 11:8]
                └── cla_upper_high (cla_4bit)  [bits 15:12]
```

---

## 3. Hardware Architecture
- **AXI4-Lite Interface (`vedic_mac_axi`)**: 32-bit data, 6-bit address (`addr[5:2]`), 1-cycle `start_reg` pulse, and `done_latched` status bit.
- **MAC Core (`vedic_mac_accelerator`)**: Latches `A_reg`, `B_reg`, `acc_reg` on `start && !busy`; selects `0`, `B_reg`, `A_reg`, or `vedic_8x8` output via `bypass_multiplier`; accumulates via `hybrid_rca_cla_16bit`.
- **RTL Limitations**:
  1. `operation_mode` (`0x1C`) reverts to `2'b00` in `IDLE` one cycle after `done` fires, before software polls completion.
  2. `multiplier_enable` is an observability flag and does not clock-gate or operand-isolate `vedic_8x8`.
  3. `ACC_in_reg` checks `wstrb_reg[0]` for `[15:0]` (safe for 32-bit `Xil_Out32`).

---

## 4. Software Architecture (`vitis_MAC/App/src/main.c`)
- Uses `Xil_Out32` / `Xil_In32` against `MAC_BASE = 0x40000000U`.
- Reads initial `ACC` (`0–65535`), then loops reading `A` (`0–255`) and `B` (`0–255`) over UART1 (`inbyte()`/`outbyte()`), chaining `ACC = mac_run(A, B, ACC)`.
- Infers `Mode = ZERO / ONE / NORMAL` in C from `A` and `B` (bypassing unlatched `0x1C`, which caused an earlier PuTTY run to print `Mode = ZERO` for all inputs).

---

## 5. Vivado Project Configuration
- **Vivado / Vitis Version**: `v2025.2 (64-bit)`
- **Part**: `xc7z020clg484-1`
- **Board Preset in `.xpr`/`.bd`**: `xilinx.com:zc702:part0:1.4` (`preset = "ZC702"`) — while physical hardware validation was run on a **Digilent/Avnet ZedBoard** (`xc7z020clg484-1`, `UART1` on `MIO 48..49`).
- **Clocks**: `FCLK_CLK0 = 50.000 MHz` (`20.000 ns`), `APU = 666.67 MHz`, `DDR3 = 533.33 MHz`.
- **Current `.xpr` TopModule**: `vedic_mac_axi` (standalone synth top; switch to `design_1_wrapper` for SoC bitstream regeneration).

---

## 6. IP Integration Details
- Custom IP VLNV: `xilinx.com:user:vedic_mac_axi:1.0` (rev `3`), mapped to `M_AXI_GP0` via `axi_smc` at `0x40000000`–`0x40000FFF`.
- `.xpr` references external host IP repo paths (`../AppData/Roaming/Xilinx/ip_repo`, `../ip_repo/vedic_mac_accelerator_1_0`), while cached IP definitions (`design_1_vedic_mac_axi_0_0.xml`, stub, netlist, `ipshared/16f4/src/*.v`) reside inside `MAC_CapstoneProject.gen/` and `vivado/ip/`.

---

## 7. Verification Evidence
- **AXI Simulation Log**: `tb_vedic_mac_axi_simulate.log` (`ALL AXI TESTS PASSED - ERROR COUNT = 0`, `830 ns`).
- **Waveform Captures**: `sim_hybrid_rca_cla_16bit.png`, `sim_vedic_mac_datapath.png`, `sim_vedic_mac_accumulator.png`, `sim_adaptive_control_fsm.png` (pre-refactor), `sim_vedic_mac_accelerator.png`, and `sim_vedic_mac_accelerator_console.png`.
- **ZedBoard Validation**: `zedboard_hardware_setup.png` (power + `DONE` LED lit) and `zedboard_putty_uart_results.png` (`1×25+10=35`, `0×2+35=35`, `4×3+35=47`).

---

## 8. Available Implementation Results
- **Post-Synthesis `.rpt` Files**: `vedic_mac_axi` (`200` LUTs, `110` FFs, `15` `CARRY4`, `0` DSP, `0` BRAM); OOC `design_1_vedic_mac_axi_0_0` (`202` LUTs, `110` FFs, `15` `CARRY4`).
- **Post-Implementation GUI Captures (`design_1_wrapper`)**:
  - Utilization (`vivado_utilization_*.jpg` & `sysdef.xml`): `653` LUTs (`1.23%`), `2` LUTRAM (`0.01%`), `653` FFs (`0.61%`), `255` Slices, `130` IOPADs, `1` BUFGCTRL, `0` DSP/BRAM.
  - Timing (`vivado_timing_summary.jpg`): `WNS = 7.924 ns`, `TNS = 0.000 ns`, `WHS = 0.059 ns`, `THS = 0.000 ns`, `WPWS = 9.020 ns`, `TPWS = 0.000 ns` (`0 / 1,447` failing endpoints).
  - Power (`vivado_power_analysis.jpg`): Total `1.716 W` (`1.575 W` dynamic [`1.571 W` PS7, `0.004 W` PL], `0.141 W` static, `44.8 °C` junction temp).

---

## 9. Missing Assets or Documentation
1. Raw `MAC_CapstoneProject.runs/impl_1/*.rpt` text files (GUI screenshots exist in `images/vivado/`, while `.rpt` text files were omitted when copying).
2. User `.xdc` constraint files (`constrs_1` is empty).
3. External IP repository folders referenced by `.xpr`.
4. Saved text simulation logs for the 7 non-AXI testbenches.

---

## 10. Duplicate, Obsolete, and Temporary Files
- `MAC_CapstoneProject.gen/sources_1/bd/design_1/ipshared/16f4/src/*.v` (auto-generated IP cache copies of `rtl/`).
- `synth_1/vedic_mac_axi_utilization_synth_1.rpt` (duplicate of `vedic_mac_axi_utilization_synth.rpt`).
- `vitis_MAC/` CMake build artifacts, `.rigel_lopper/`, `_ide/` verbose logs (26 MB / 5 MB), and duplicate `.bit`/`.elf`/BSP files (excluded from Git via `.gitignore`, while clean sources are tracked in `software/vitis/`).
- `cla_16bit.v`, `vedic_mac_datapath.v`, `vedic_mac_accumulator.v` (unused by `vedic_mac_axi`).
- Stale incremental checkpoint `MAC_CapstoneProject.srcs/utils_1/imports/synth_1/vedic_mac_axi.dcp`.

---

## 11. Repository Organization Summary
- Clean hand-written RTL (`rtl/`), testbenches (`simulation/`), curated Vivado BD/IP/scripts (`vivado/`), curated Vitis C application (`software/vitis/`), reports (`results/`), extracted visual evidence (`images/`), MIT `LICENSE`, and comprehensive documentation (`docs/`, `README.md`) are all organized and tracked, while temporary Vivado/Vitis build folders remain intact locally and excluded by `.gitignore`.
