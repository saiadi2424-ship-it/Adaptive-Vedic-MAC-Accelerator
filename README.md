# Adaptive Vedic MAC Accelerator on Zynq SoC

**Design and FPGA Implementation of an Adaptive Vedic MAC Accelerator on Zynq SoC Using a Hybrid RCA–CLA Adder**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![FPGA](https://img.shields.io/badge/FPGA-Zynq--7000%20xc7z020clg484--1-blue.svg)](#12-hardware-and-software-requirements)
[![Vivado](https://img.shields.io/badge/Vivado%20%26%20Vitis-2025.2-orange.svg)](#13-tools-and-technologies)
[![AXI4--Lite](https://img.shields.io/badge/Interface-AXI4--Lite-green.svg)](#11-axi4-lite-interface)
[![DSP Usage](https://img.shields.io/badge/DSP48E1-0%20Used%20(LUT--Only)-brightgreen.svg)](#19-resource-utilization-results)

---

## 1. Short Description
An FPGA-based 8×8 unsigned Multiply-Accumulate (MAC) hardware accelerator integrated into a Xilinx Zynq-7000 System-on-Chip (`xc7z020clg484-1`) over AXI4-Lite and validated on a **Digilent/Avnet ZedBoard**. The accelerator combines a hierarchical **Urdhva Tiryakbhyam Vedic multiplier**, an **adaptive zero/unity operand-bypass FSM**, and a **16-bit Hybrid RCA–CLA accumulation adder** (`8-bit RCA + two 4-bit CLA blocks`), controlled by a bare-metal **Vitis Embedded C** application on the ARM Cortex-A9.

---

## 2. Project Objectives
- Design an exact 8×8 unsigned Vedic multiplier (`vedic_2x2` → `vedic_4x4` → `vedic_8x8`) based on the *Urdhva Tiryakbhyam* sutra with zero FPGA DSP slice usage.
- Implement a 16-bit **Hybrid RCA–CLA Adder** (`hybrid_rca_cla_16bit`) for MAC accumulation (`MAC_Result = Product + ACC`).
- Build an **Adaptive Control FSM** (`adaptive_control_fsm`) to classify `ZERO` (`0`), `ONE` (`1`), and `NORMAL` operands and bypass the multiplier output path when appropriate.
- Package the accelerator as a reusable **AXI4-Lite slave IP** (`vedic_mac_axi`) mapped to the Zynq Processing System (`M_AXI_GP0` @ `0x40000000`).
- Control and validate the hardware accelerator on **ZedBoard** using an interactive **Vitis Embedded C** UART application (`main.c`).

---

## 3. Problem Statement
Embedded DSP, filtering, matrix multiplication, and edge AI/ML workloads rely heavily on MAC operations. Existing academic and conventional FPGA MAC implementations commonly suffer from:
1. **Standalone Designs**: Stopping at RTL simulation without Zynq PS–PL integration, AXI4-Lite bus control, or reusable IP packaging.
2. **Application-Specific or Approximate Logic**: Restricting designs to fixed CNN pipelines or approximate arithmetic rather than a general-purpose exact MAC peripheral.
3. **Adder Carry-Chain Trade-Offs**: Pure Ripple Carry Adders (RCA) incur linear carry delay while full Carry Look-Ahead (CLA) adders increase combinational complexity.
4. **Data-Independent Execution**: Processing trivial `0` or `1` operands identically to general operands without adaptive bypass control.

---

## 4. Proposed Architecture
The complete hardware–software co-design spans the Zynq-7000 Processing System (PS) and Programmable Logic (PL):
1. **Processing System (`processing_system7_0`)**: ARM Cortex-A9 (`666.67 MHz`) runs bare-metal [main.c](software/vitis/src/main.c), interacting with the user over `UART1` (`MIO 48..49`, `115200 8N1`) and issuing AXI transactions over `M_AXI_GP0` (`50 MHz`).
2. **AXI Interconnect (`axi_smc`) & Reset (`rst_ps7_0_50M`)**: Bridges AXI4 to AXI4-Lite (`S_AXI` @ `0x40000000`–`0x40000FFF`) and provides synchronous active-low reset.
3. **Custom AXI IP (`vedic_mac_axi`)**: Decodes 8 memory-mapped 32-bit registers (`0x00`–`0x1C`) and drives `vedic_mac_accelerator`.
4. **MAC Core (`vedic_mac_accelerator`)**: Latches `A`, `B`, and `ACC_in`; sequences `adaptive_control_fsm` (`IDLE → EXECUTE → DONE`); selects `vedic_8x8` or bypass product; and accumulates via `hybrid_rca_cla_16bit`.

---

## 5. System Block Diagrams

### High-Level Hardware–Software Architecture
![Proposed Vedic MAC Accelerator Architecture](images/architecture/proposed_vedic_mac_architecture.png)

### Vivado IP Integrator Block Design (`design_1`)
![Vivado Block Design](images/vivado/vivado_block_design.jpg)

### System Connectivity Diagram
```mermaid
flowchart TD
    PS["Zynq-7000 PS (processing_system7_0)\nARM Cortex-A9 @ 666.67 MHz | UART1 MIO 48..49"]
    SMC["AXI SmartConnect (axi_smc)"]
    RST["proc_sys_reset (rst_ps7_0_50M)"]
    CLK["FCLK_CLK0 (50 MHz)"]
    AXI["vedic_mac_axi (S_AXI @ 0x40000000)"]
    CORE["vedic_mac_accelerator"]
    FSM["adaptive_control_fsm\n(ZERO / ONE / NORMAL)"]
    MUL["vedic_8x8\n(4x vedic_4x4 -> 16x vedic_2x2)"]
    ADD["hybrid_rca_cla_16bit\n(8-bit RCA + 2x 4-bit CLA)"]

    PS -->|"M_AXI_GP0"| SMC
    SMC -->|"AXI4-Lite"| AXI
    CLK --> PS
    CLK --> SMC
    CLK --> RST
    CLK --> AXI
    RST -->|"S_AXI_ARESETN"| AXI
    AXI --> CORE
    CORE --> FSM
    CORE --> MUL
    CORE --> ADD
```

---

## 6. Main Architectural Contributions
1. **Hierarchical Vedic Multiplier (`vedic_8x8`)**: Built bottom-up from 16× `vedic_2x2` and 4× `vedic_4x4` modules using zero DSP48E1 slices.
2. **16-Bit Hybrid RCA–CLA Adder (`hybrid_rca_cla_16bit`)**: Combines a compact 8-bit Ripple Carry Adder for `[7:0]` with two 4-bit Carry Look-Ahead Adders for `[11:8]` and `[15:12]`.
3. **Adaptive Bypass Control (`adaptive_control_fsm`)**: Detects `A == 0 || B == 0` (`ZERO`) and `A == 1 || B == 1` (`ONE`) in `EXECUTE`/`DONE` to bypass the multiplier output path.
4. **Reusable AXI4-Lite Zynq IP (`vedic_mac_axi`)**: Memory-mapped at `0x40000000` with bare-metal Vitis C driver and chained accumulation support.

---

## 7. Vedic Multiplier
`vedic_8x8` ([vedic_8x8.v](rtl/multiplier/vedic_8x8.v)) decomposes two 8-bit unsigned inputs into 4-bit halves and combines four `vedic_4x4` partial products:

$$P = p_0 + ((p_1 + p_2) \ll 4) + (p_3 \ll 8)$$

![8x8 Vedic Multiplier Block Diagram](images/architecture/vedic_8x8_block_diagram.png)

Each `vedic_4x4` ([vedic_4x4.v](rtl/multiplier/vedic_4x4.v)) similarly composes four `vedic_2x2` gate-level blocks ([vedic_2x2.v](rtl/multiplier/vedic_2x2.v)). Full details and algorithm diagram: [docs/vedic_multiplier.md](docs/vedic_multiplier.md).

---

## 8. Adaptive Control
`adaptive_control_fsm` ([adaptive_control_fsm.v](rtl/control/adaptive_control_fsm.v)) sequences `IDLE → EXECUTE → DONE → IDLE`:

| Mode | Condition | `operation_mode` | `bypass_multiplier` | `selected_product` |
| :--- | :--- | :---: | :---: | :--- |
| **ZERO** | `A_latched == 0 \|\| B_latched == 0` | `2'b00` | `1` | `16'd0` |
| **ONE** | `A_latched == 1 \|\| B_latched == 1` | `2'b01` | `1` | `{8'd0, B_reg}` or `{8'd0, A_reg}` |
| **NORMAL** | All other operands | `2'b10` | `0` | `vedic_8x8` output |

![Adaptive Control FSM Architecture](images/architecture/adaptive_control_fsm_diagram.png)

*(Note: The presentation figure above shows the conceptual 4-stage flow; the implemented Verilog consolidates execution into `IDLE → EXECUTE → DONE` with 3 mode encodings. Full state diagram and caveats: [docs/adaptive_control.md](docs/adaptive_control.md).)*

---

## 9. Hybrid RCA–CLA Adder
`hybrid_rca_cla_16bit` ([hybrid_rca_cla_16bit.v](rtl/adder/hybrid_rca_cla_16bit.v)) partitions the 16-bit sum into:
- **Lower 8 bits `[7:0]`**: `rca_8bit` (8× `full_adder`) generating `Sum[7:0]` and `carry_lower`.
- **Upper 8 bits `[15:8]`**: `cla_4bit` (`[11:8]`) fed by `carry_lower` → `carry_upper` → `cla_4bit` (`[15:12]`) → final `Cout`.

Full equations and architecture diagram: [docs/hybrid_rca_cla.md](docs/hybrid_rca_cla.md).

---

## 10. AXI4-Lite Interface
Base address in `design_1` and [main.c](software/vitis/src/main.c): **`0x40000000`** (`4K` window via `axi_smc`).

| Offset | Register | Access | Description |
| :--- | :--- | :---: | :--- |
| `0x00` | `CONTROL` | W | Bit `[0]` = `START` (1-cycle pulse when `!busy`; clears `done_latched`) |
| `0x04` | `STATUS` | R | Bit `[0]` = `busy`, Bit `[1]` = `done_latched` |
| `0x08` | `A_INPUT` | R/W | Bits `[7:0]` = Operand `A` |
| `0x0C` | `B_INPUT` | R/W | Bits `[7:0]` = Operand `B` |
| `0x10` | `ACC_INPUT` | R/W | Bits `[15:0]` = Initial accumulator `ACC_in` |
| `0x14` | `PRODUCT` | R | Bits `[15:0]` = `Product` |
| `0x18` | `MAC_RESULT` | R | Bits `[15:0]` = Accumulated `MAC_Result` |
| `0x1C` | `OPERATION` | R | Bits `[1:0]` = Live `operation_mode` *(unlatched in `IDLE`; inferred in `main.c`)* |

Full protocol timing and sequence diagram: [docs/axi_register_map.md](docs/axi_register_map.md).

---

## 11. Hardware and Software Requirements
- **Target Board**: Digilent/Avnet ZedBoard (Zynq-7000 `xc7z020clg484-1`) — *Note: `.xpr`/`.bd` currently uses `xilinx.com:zc702:part0:1.4` preset on the same `xc7z020clg484-1` silicon.*
- **Host Tools**: AMD Vivado v2025.2 & AMD Vitis Unified IDE v2025.2 (64-bit).
- **Peripherals & Terminal**: USB-JTAG (`PROG`), USB-UART (`UART1` @ `115200 8N1` via PuTTY).

---

## 12. Tools and Technologies
- **HDL**: Verilog-2001 (`rtl/*/*.v`)
- **EDA / Synthesis / Simulation**: AMD Vivado v2025.2, Vivado Simulator (`xsim`), IP Integrator (`design_1`)
- **Bus Standard**: ARM AMBA AXI4-Lite (32-bit data, 6-bit address)
- **Embedded Software**: Bare-metal C on ARM Cortex-A9 (`xil_io.h` `Xil_Out32`/`Xil_In32`, `xil_printf.h`)

---

## 13. Repository Structure
```text
Adaptive-Vedic-MAC-Accelerator/
├── README.md
├── LICENSE                              # MIT License
├── CONTRIBUTING.md
├── .gitignore
├── MAC_CapstoneProject.xpr              # Vivado 2025.2 project (updated to rtl/ & simulation/)
├── Design and FPGA Implementation of a Vedic MAC Accelerator on Zynq SoC.pptx.pdf
├── docs/                                # Detailed architecture, audit, verification, results & viva docs
├── rtl/                                 # Synthesizable Verilog RTL (multiplier, adder, control, mac, interface)
├── simulation/
│   ├── testbenches/                     # 9 Verilog testbenches (tb_*.v)
│   └── results/simulation_logs/         # Saved xsim logs (tb_vedic_mac_axi PASS)
├── vivado/
│   ├── block_design/                    # design_1.bd, design_1.bda, design_1_wrapper.v, design_1.hwh
│   ├── ip/vedic_mac_axi_v1_0/           # IP-XACT XML, XCI, synth stub & wrapper
│   ├── scripts/                         # disable_pr.tcl, export_xsa.tcl
│   └── project_info/                    # Original .xpr backup, XSA metadata, path changelog
├── software/vitis/
│   ├── src/                             # main.c, lscript.ld, CMakeLists.txt, UserConfig.cmake, app.yaml
│   ├── config/                          # Vitis application & platform component JSONs
│   └── README.md
├── results/
│   ├── synthesis/                       # Vivado synthesis run logs
│   └── utilization/                     # Post-synthesis utilization reports (.rpt)
└── images/
    ├── architecture/                    # Algorithm, SoC, 8x8 multiplier, datapath, and FSM diagrams
    ├── rtl_simulation/                  # Vivado behavioral simulation waveforms & console captures
    ├── vivado/                          # Block design, package pinout, utilization, power, timing captures
    └── zedboard/                        # ZedBoard hardware setup & PuTTY UART validation capture
```

---

## 14. How to Simulate
Using Vivado `2025.2` `xsim` (`tb_vedic_mac_axi` is the verified AXI integration testbench):
```bat
xvlog rtl/multiplier/*.v rtl/adder/*.v rtl/control/*.v rtl/mac/*.v rtl/interface/*.v simulation/testbenches/tb_vedic_mac_axi.v
xelab work.tb_vedic_mac_axi -s tb_vedic_mac_axi_sim
xsim tb_vedic_mac_axi_sim -runall
```
Or open [MAC_CapstoneProject.xpr](MAC_CapstoneProject.xpr) in Vivado → **Flow Navigator → Run Simulation → Run Behavioral Simulation**.
*(Note: `tb_adaptive_control_fsm.v` currently fails elaboration due to a port-name mismatch; see [docs/verification_and_testing.md](docs/verification_and_testing.md).)*

---

## 15. How to Open and Implement the Vivado Project
1. Open [MAC_CapstoneProject.xpr](MAC_CapstoneProject.xpr) in **Vivado v2025.2**.
2. Set `design_1_wrapper` as top before generating the full Zynq bitstream:
   ```tcl
   set_property top design_1_wrapper [current_fileset]
   update_compile_order -fileset sources_1
   ```
3. Run **Run Synthesis** → **Run Implementation** → **Generate Bitstream**.
4. Export hardware via **File → Export → Export Hardware** (include bitstream) or adapt [vivado/scripts/export_xsa.tcl](vivado/scripts/export_xsa.tcl).

---

## 16. How to Build and Run the Vitis Application
1. Open **AMD Vitis Unified IDE v2025.2** (the full local workspace is preserved in `vitis_MAC/`, and clean application sources are in [software/vitis/src/](software/vitis/src/)).
2. Create or open the `MAC` platform component from `MAC_CapstoneProject.xsa` (`standalone` on `ps7_cortexa9_0`) and the `App` application component containing [main.c](software/vitis/src/main.c).
3. Build `App.elf`, connect the ZedBoard via USB-JTAG and USB-UART (`115200 8N1`), and launch on hardware.
4. See [software/vitis/README.md](software/vitis/README.md) for the exact register access sequence and chained accumulator flow.

---

## 17. ZedBoard Validation
Hardware execution was verified on a **Digilent/Avnet ZedBoard (`xc7z020clg484-1`)** using PuTTY over `COM5` (`UART1`):
- `A = 1, B = 25, ACC in = 10` → `Product = 25`, `MAC Result = 35`
- `A = 0, B = 2, ACC in = 35` → `Product = 0`, `MAC Result = 35`
- `A = 4, B = 3, ACC in = 35` → `Product = 12`, `MAC Result = 47`

| ZedBoard Hardware Setup | PuTTY UART Terminal Output |
| :---: | :---: |
| ![ZedBoard Setup](images/zedboard/zedboard_hardware_setup.png) | ![PuTTY Output](images/zedboard/zedboard_putty_uart_results.png) |

---

## 18. Resource Utilization Results
Extracted from genuine Vivado v2025.2 `.rpt` files and Vivado GUI post-implementation captures ([docs/results_analysis.md](docs/results_analysis.md)):

| Design / Scope | Slice LUTs | LUTRAM | Slice FFs | CARRY4 | BRAM / DSP48E1 | Source |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `vedic_mac_axi` (`synth_1`, standalone) | 200 (0.38%) | 0 | 110 (0.10%) | 15 | 0 / 0 | [vedic_mac_axi_utilization_synth.rpt](results/utilization/vedic_mac_axi_utilization_synth.rpt) |
| `design_1_vedic_mac_axi_0_0` (OOC BD IP) | 202 (0.38%) | 0 | 110 (0.10%) | 15 | 0 / 0 | [design_1_vedic_mac_axi_0_0_utilization_synth.rpt](results/utilization/design_1_vedic_mac_axi_0_0_utilization_synth.rpt) |
| **`design_1_wrapper` (Full SoC Impl.)** | **653 (1.23%)** | **2 (0.01%)** | **653 (0.61%)** | — | **0 / 0** | [vivado_utilization_summary.jpg](images/vivado/vivado_utilization_summary.jpg) & `sysdef.xml` |

![Vivado Utilization Summary](images/vivado/vivado_utilization_summary.jpg)

---

## 19. Timing Results
Extracted from the Vivado post-implementation Design Timing Summary ([vivado_timing_summary.jpg](images/vivado/vivado_timing_summary.jpg)) at `FCLK_CLK0 = 50.000 MHz` (`20.000 ns` period):

| Metric | Value | Failing Endpoints |
| :--- | :---: | :---: |
| **Worst Negative Slack (WNS — Setup)** | `7.924 ns` | `0 / 1,447` |
| **Total Negative Slack (TNS)** | `0.000 ns` | `0 / 1,447` |
| **Worst Hold Slack (WHS — Hold)** | `0.059 ns` | `0 / 1,447` |
| **Total Hold Slack (THS)** | `0.000 ns` | `0 / 1,447` |
| **Worst Pulse Width Slack (WPWS)** | `9.020 ns` | `0 / 656` |
| **Derived Critical Path / $F_{\max}$** | `12.076 ns` / `82.81 MHz` *(derived from $20.000\text{ ns} - \text{WNS}$)* | — |

![Vivado Design Timing Summary](images/vivado/vivado_timing_summary.jpg)

---

## 20. Power Results
Extracted from the Vivado implemented-netlist Power Analysis ([vivado_power_analysis.jpg](images/vivado/vivado_power_analysis.jpg)):

| Metric | Value | Share |
| :--- | :---: | :---: |
| **Total On-Chip Power** | **1.716 W** | 100% |
| **Dynamic Power** | **1.575 W** | 92% (`PS7: 1.571 W`, `Clocks: 0.002 W`, `Signals: 0.001 W`, `Logic: 0.001 W`) |
| **Device Static Power** | **0.141 W** | 8% |
| **Junction Temperature** | **44.8 °C** | Thermal Margin: `40.2 °C (3.4 W)` at `25.0 °C` ambient |

![Vivado Power Analysis](images/vivado/vivado_power_analysis.jpg)

---

## 21. Waveforms & Verification Captures
- **Verified AXI Simulation Log**: [tb_vedic_mac_axi_simulate.log](simulation/results/simulation_logs/tb_vedic_mac_axi_simulate.log) (`ALL AXI TESTS PASSED - ERROR COUNT = 0`).
- **Complete Accelerator Simulation Waveform**:
![Complete Vedic MAC Accelerator Waveform](images/rtl_simulation/sim_vedic_mac_accelerator.png)
- Additional unit waveforms (`hybrid_rca_cla_16bit`, `vedic_mac_datapath`, `vedic_mac_accumulator`, `adaptive_control_fsm`, and baseline conventional MAC) are documented in [docs/verification_and_testing.md](docs/verification_and_testing.md).

---

## 22. Known Limitations
1. **`OPERATION` (`0x1C`) Readback Not Latched**: `operation_mode` reverts to `2'b00` in `IDLE` before software polls completion; `main.c` infers `ZERO`/`ONE`/`NORMAL` directly from `A` and `B` (an earlier PuTTY screenshot in `images/zedboard/` reflects the pre-fix readback showing `Mode = ZERO`).
2. **`vedic_8x8` Combinational Switching**: `multiplier_enable` is an FSM status flag and does not clock-gate or operand-isolate `vedic_8x8` during bypass modes.
3. **16-Bit Unsigned Accumulation Wrap**: Overflow past `65,535` wraps modulo $2^{16}$ (`.Cout()` unconnected).
4. **Stale `tb_adaptive_control_fsm.v`**: Uses `.A`/`.B` port names instead of `.A_latched`/`.B_latched` and fails elaboration on the current RTL.
5. **Board Preset & Missing Text `.rpt` Files**: `.xpr`/`.bd` uses the `zc702` preset on `xc7z020clg484-1` rather than a ZedBoard preset, and raw `impl_1/*.rpt` text files are absent on disk (implementation metrics are preserved via Vivado GUI screenshots).

---

## 23. Future Improvements
- Latch `operation_mode` into an AXI-readable register on `done` so `0x1C` persists after completion.
- Add operand isolation on `vedic_8x8` inputs gated by `multiplier_enable` to reduce dynamic switching power during `ZERO`/`ONE` bypass.
- Update `tb_adaptive_control_fsm.v` port bindings (`.A_latched`, `.B_latched`) and archive text logs for all 9 testbenches and `impl_1/*.rpt`.
- Scale to 16-bit/32-bit operands or systolic array integration for edge AI/ML matrix workloads.

---

## 24. Acknowledgements & License
- **Authors**: **Sandeep Kumar** (`CH.EN.U4ECE24042`) & **Sai Krishna S** (`CH.EN.U4ECE24070`), School of Engineering, Amrita Vishwa Vidyapeetham, Chennai.
- **Tools**: AMD Vivado Design Suite `2025.2` and AMD Vitis Unified IDE `2025.2`.
- **License**: Released under the [MIT License](LICENSE).
