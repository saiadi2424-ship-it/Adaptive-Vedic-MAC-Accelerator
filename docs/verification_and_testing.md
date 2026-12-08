# Verification and Testing

This document organizes all verification evidence across unit-level RTL simulation, MAC integration, AXI4-Lite simulation, FPGA implementation, and ZedBoard hardware validation.

---

## 1. Verification Matrix (Strictly Evidence-Based)

| Layer | Testbench / Artifact | Scope & Cases Covered | Evidence Status |
| :--- | :--- | :--- | :--- |
| **AXI4-Lite Integration** | [tb_vedic_mac_axi.v](../simulation/testbenches/tb_vedic_mac_axi.v) | AXI4-Lite write/read tasks; `12×13+5=161`, `1×25+10=35`, `50×0+200=200` | **PASS** — Verified in [tb_vedic_mac_axi_simulate.log](../simulation/results/simulation_logs/tb_vedic_mac_axi_simulate.log) (`830 ns`, `ERROR COUNT = 0`) |
| **MAC Core Integration** | [tb_vedic_mac_accelerator.v](../simulation/testbenches/tb_vedic_mac_accelerator.v) | 10 directed tests (`0×25+10`, `1×25+10`, `15×1+20`, `12×13+5`, `19×7+100`, `20×10+0`, `255×255+0`, `100×10+50`, `64×1+50`, `0×50+200`) | **PASS (Waveform Capture)** — Verified in [sim_vedic_mac_accelerator.png](../images/rtl_simulation/sim_vedic_mac_accelerator.png) (`error_count = 00000000`); elaborates in `xelab` |
| **Adaptive FSM Unit** | [tb_adaptive_control_fsm.v](../simulation/testbenches/tb_adaptive_control_fsm.v) | 5 directed tests (`A=0`, `B=0`, `A=1`, `B=1`, `12×7`) | **Historical PASS / Current Code Fails Elaboration** — Earlier run passed in [sim_adaptive_control_fsm.png](../images/rtl_simulation/sim_adaptive_control_fsm.png), but current RTL renamed `.A`/`.B` to `.A_latched`/`.B_latched` and updated `accumulator_enable` |
| **Hybrid Adder Unit** | [tb_hybrid_rca_cla_16bit.v](../simulation/testbenches/tb_hybrid_rca_cla_16bit.v) | 7 directed + 1,000 random vectors (`Cin=0` and `Cin=1`) | **PASS (Waveform Capture)** — Verified in [sim_hybrid_rca_cla_16bit.png](../images/rtl_simulation/sim_hybrid_rca_cla_16bit.png) (`error_count = 00000000`) |
| **Developmental Datapath** | [tb_vedic_mac_datapath.v](../simulation/testbenches/tb_vedic_mac_datapath.v) | 7 directed + 1,000 random vectors (`vedic_mac_datapath`) | **PASS (Waveform Capture)** — Verified in [sim_vedic_mac_datapath.png](../images/rtl_simulation/sim_vedic_mac_datapath.png) (`error_count = 00000000`) |
| **Developmental Accumulator** | [tb_vedic_mac_accumulator.v](../simulation/testbenches/tb_vedic_mac_accumulator.v) | 5 directed + reset + 1,000 random chained vectors (`vedic_mac_accumulator`) | **PASS (Waveform Capture)** — Verified in [sim_vedic_mac_accumulator.png](../images/rtl_simulation/sim_vedic_mac_accumulator.png) (`error_count = 00000000`) |
| **8×8 / 4×4 / 2×2 Multipliers** | `tb_vedic_8x8.v`, `tb_vedic_4x4.v`, `tb_vedic_2x2.v` | Exhaustive `2×2` (16), exhaustive `4×4` (256), directed `8×8` (6) | Elaborate cleanly in `xelab`; **no standalone saved logs/screenshots** |
| **FPGA Implementation** | `design_1_wrapper` (`xc7z020clg484-1`) | Synthesis, place, route, timing (`WNS=7.924 ns`), power (`1.716 W`), bitstream (`.bit` inside `.xsa`) | **Verified** — See [results_analysis.md](results_analysis.md) and `images/vivado/` |
| **ZedBoard Hardware Validation** | Vitis `App.elf` + PuTTY (`115200 8N1`) | On-board execution (`1×25+10=35`, `0×2+35=35`, `4×3+35=47`) | **PASS** — Photo & PuTTY capture in `images/zedboard/` |

---

## 2. Unit & Datapath Simulation Waveforms

### 2.1 Hybrid RCA–CLA 16-bit Adder (`tb_hybrid_rca_cla_16bit`)
![Hybrid RCA-CLA Simulation](../images/rtl_simulation/sim_hybrid_rca_cla_16bit.png)

### 2.2 Vedic MAC Datapath (`tb_vedic_mac_datapath`)
![Vedic MAC Datapath Simulation](../images/rtl_simulation/sim_vedic_mac_datapath.png)

### 2.3 Vedic MAC Accumulator (`tb_vedic_mac_accumulator`)
![Vedic MAC Accumulator Simulation](../images/rtl_simulation/sim_vedic_mac_accumulator.png)

### 2.4 Adaptive Control FSM (`tb_adaptive_control_fsm` — Pre-Refactor Run)
![Adaptive Control FSM Simulation](../images/rtl_simulation/sim_adaptive_control_fsm.png)

---

## 3. Complete MAC Accelerator & AXI Verification

### 3.1 `tb_vedic_mac_accelerator` Waveform
![Complete Vedic MAC Accelerator Simulation](../images/rtl_simulation/sim_vedic_mac_accelerator.png)

*Tcl Console output from an earlier accelerator simulation run (`A=00*07`, `19*00`, `01*19`, `19*01`, `0c*07`, `0f*0a`, `0c*07+64`, `19*04+1f4`):*
![Accelerator Tcl Console Output](../images/rtl_simulation/sim_vedic_mac_accelerator_console.png)

### 3.2 `tb_vedic_mac_axi` Simulation Log (Verified Current RTL)
From [tb_vedic_mac_axi_simulate.log](../simulation/results/simulation_logs/tb_vedic_mac_axi_simulate.log):
```text
Time resolution is 1 ps
PASS: PRODUCT = 156
PASS: MAC_RESULT = 161
PASS: A=1 BYPASS PRODUCT = 25
PASS: A=1 BYPASS MAC = 35
PASS: B=0 BYPASS MAC = 200
----------------------------------------
ALL AXI TESTS PASSED - ERROR COUNT = 0
----------------------------------------
$finish called at time : 830 ns
```

### 3.3 Reference Conventional MAC Baseline (Presentation Slide 30)
The presentation also includes a behavioral simulation and RTL schematic (`80 Cells, 69 I/O Ports, 148 Nets`) of a baseline conventional MAC (`tb_conventional_mac` / `MAC.s`):
![Conventional MAC Baseline Simulation](../images/rtl_simulation/sim_conventional_mac_baseline.png)
![Conventional MAC Baseline Schematic](../images/rtl_simulation/rtl_schematic_conventional_mac_baseline.png)

---

## 4. ZedBoard Hardware Validation (Vitis + PuTTY)

![ZedBoard Hardware Setup](../images/zedboard/zedboard_hardware_setup.png)

![PuTTY UART Terminal Output](../images/zedboard/zedboard_putty_uart_results.png)

**Observed Hardware Results on ZedBoard (`COM5 - PuTTY`)**:
1. `A = 1, B = 25, ACC in = 10` → `Product = 25`, `MAC Result = 35`
2. `A = 0, B = 2, ACC in = 35` → `Product = 0`, `MAC Result = 35`
3. `A = 4, B = 3, ACC in = 35` → `Product = 12`, `MAC Result = 47`

*(Note: In the PuTTY screenshot above from an earlier `main.c` build that read unlatched `0x1C`, `Mode` displayed `ZERO` on all three runs. The final [main.c](../software/vitis/src/main.c) resolves this by evaluating `ZERO`/`ONE`/`NORMAL` directly from `A` and `B`.)*

---

## 5. How to Run Simulations Locally (Vivado `xsim`)
```bat
xvlog rtl/multiplier/*.v rtl/adder/*.v rtl/control/*.v rtl/mac/*.v rtl/interface/*.v simulation/testbenches/tb_vedic_mac_axi.v
xelab work.tb_vedic_mac_axi -s tb_vedic_mac_axi_sim
xsim tb_vedic_mac_axi_sim -runall
```
