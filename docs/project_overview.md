# Project Overview

## 1. Project Identity
- **Project Title**: Design and FPGA Implementation of an Adaptive Vedic MAC Accelerator on Zynq SoC Using a Hybrid RCA–CLA Adder
- **Short Name**: Adaptive Vedic MAC Accelerator
- **Authors**: Sandeep Kumar (`CH.EN.U4ECE24042`), Sai Krishna S (`CH.EN.U4ECE24070`) — School of Engineering, Chennai, Amrita Vishwa Vidyapeetham
- **Target Hardware**: Digilent/Avnet ZedBoard (Zynq-7000 `xc7z020clg484-1`) — *Vivado project configured with `xilinx.com:zc702:part0:1.4` board preset on the same `xc7z020clg484-1` silicon*
- **Toolchain**: AMD Vivado v2025.2 & AMD Vitis Unified IDE v2025.2 (64-bit)

---

## 2. Problem Statement & Motivation
Multiply-Accumulate (MAC) operations form the computational backbone of DSP filters, matrix multiplication, and embedded AI/ML acceleration. Existing MAC designs face key limitations identified in the literature review:
1. **Standalone Implementations**: Many Vedic MAC designs stop at RTL simulation or standalone PL synthesis without Zynq PS–PL integration, AXI communication, or reusable IP packaging.
2. **Application-Specific or Approximate**: Existing accelerators are often tied to specific CNN pipelines or approximate arithmetic rather than forming a general-purpose exact AXI-accessible IP.
3. **Latency vs. Area Trade-Off**: Pure Ripple Carry Adders (RCA) minimize area but exhibit linear carry delay, while full Carry Look-Ahead (CLA) adders increase combinational complexity.
4. **Data-Independent Execution**: Without operand-aware control, trivial operands (`0` or `1`) pass through the same multiplier path as general operands.

---

## 3. Objectives
1. Implement an exact 8×8 unsigned multiplier in Verilog using the hierarchical **Urdhva Tiryakbhyam** (vertically and crosswise) Vedic multiplication sutra (`vedic_2x2` → `vedic_4x4` → `vedic_8x8`).
2. Design a **16-bit Hybrid RCA–CLA Adder** (`hybrid_rca_cla_16bit`) combining an 8-bit RCA (`[7:0]`) with two 4-bit CLA blocks (`[11:8]` and `[15:12]`).
3. Build an **Adaptive Control FSM** (`adaptive_control_fsm`) that detects `ZERO` (`A == 0` or `B == 0`) and `ONE` (`A == 1` or `B == 1`) operand cases and bypasses the multiplier output path.
4. Package the accelerator as a reusable **AXI4-Lite slave IP** (`vedic_mac_axi`) integrated with the Zynq-7000 Processing System (`M_AXI_GP0` at `0x40000000`).
5. Control and validate the hardware accelerator on **ZedBoard** via a bare-metal **Vitis Embedded C** application (`main.c`) over UART (`115200 8N1`).

---

## 4. Proposed Architecture Summary
- **Processing System (PS7)**: ARM Cortex-A9 (`666.67 MHz`) executes [main.c](../software/vitis/src/main.c), writing operands (`0x08`, `0x0C`, `0x10`) and start control (`0x00`) over `M_AXI_GP0` through `axi_smc` (`50 MHz`), polling `STATUS` (`0x04`), reading `PRODUCT`/`MAC_RESULT` (`0x14`/`0x18`), and interacting with the user over `UART1` (`MIO 48..49`).
- **Programmable Logic (PL)**: `vedic_mac_axi` wraps `vedic_mac_accelerator`, combining `adaptive_control_fsm`, `vedic_8x8`, adaptive bypass mux, and `hybrid_rca_cla_16bit` (`653` Slice LUTs, `653` FFs, `0` DSP48E1, `WNS = 7.924 ns`, `1.716 W` total SoC power).
