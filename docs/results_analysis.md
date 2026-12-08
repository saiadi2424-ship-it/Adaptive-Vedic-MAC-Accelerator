# Results Analysis

All values reported below are extracted strictly from genuine Vivado v2025.2 files and Vivado GUI report captures in this repository. Each metric cites its exact source (raw `.rpt` file, XSA `sysdef.xml`, or Vivado GUI screenshot in `images/vivado/`).

---

## 1. Resource Utilization

### 1.1 Custom Accelerator IP — Post-Synthesis Reports (`.rpt` Files)
*Note: Standalone `synth_1` includes 73 IOB + 1 BUFG on AXI pins, whereas Out-of-Context (OOC) BD IP `design_1_vedic_mac_axi_0_0_synth_1` has 0 IOB and 0 BUFG.*

| Resource | Standalone `vedic_mac_axi` (`synth_1`) | OOC BD IP `design_1_vedic_mac_axi_0_0` | Available (`xc7z020clg484-1`) | Utilization (%) |
| :--- | :---: | :---: | :---: | :---: |
| **Slice LUTs** (LUT as Logic) | 200 | 202 | 53,200 | 0.38% |
| **LUT as Memory** | 0 | 0 | 17,400 | 0.00% |
| **Slice Registers (Flip-Flops)** | 110 | 110 | 106,400 | 0.10% |
| **CARRY4 (CarryLogic)** | 15 | 15 | — | — |
| **Block RAM Tile (BRAM)** | 0 | 0 | 140 | 0.00% |
| **DSP48E1 (DSPs)** | 0 | 0 | 220 | 0.00% |
| **Bonded IOB** | 73 (32 IBUF, 41 OBUF) | 0 (OOC) | 200 | 36.50% / 0.00% |
| **BUFGCTRL / BUFG** | 1 | 0 (OOC) | 32 | 3.13% / 0.00% |
| **Unique Control Sets** | 9 | 9 | 13,300 | 0.07% |

- [vedic_mac_axi_utilization_synth.rpt](../results/utilization/vedic_mac_axi_utilization_synth.rpt) (Synthesis date: `2026-11-20`)
- [design_1_vedic_mac_axi_0_0_utilization_synth.rpt](../results/utilization/design_1_vedic_mac_axi_0_0_utilization_synth.rpt) (Synthesis date: `2026-09-09`)

### 1.2 Full Block Design (`design_1`) OOC IP Synthesis Breakdown (`.rpt` Files)

| IP Instance | Slice LUTs | Slice FFs | CARRY4 | BRAM | DSP | BUFG | IOPADs | Report File |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `vedic_mac_axi_0` | 202 | 110 | 15 | 0 | 0 | 0 | 0 | [design_1_vedic_mac_axi_0_0_utilization_synth.rpt](../results/utilization/design_1_vedic_mac_axi_0_0_utilization_synth.rpt) |
| `axi_smc` | 521 | 632 | 11 | 0 | 0 | 0 | 0 | [design_1_axi_smc_0_utilization_synth.rpt](../results/utilization/design_1_axi_smc_0_utilization_synth.rpt) |
| `rst_ps7_0_50M` | 19 | 40 | 0 | 0 | 0 | 0 | 0 | [design_1_rst_ps7_0_50M_0_utilization_synth.rpt](../results/utilization/design_1_rst_ps7_0_50M_0_utilization_synth.rpt) |
| `processing_system7_0` | 24 | 0 | 0 | 0 | 0 | 1 | 130 | [design_1_processing_system7_0_0_utilization_synth.rpt](../results/utilization/design_1_processing_system7_0_0_utilization_synth.rpt) |

### 1.3 Full SoC Post-Implementation Resource Utilization (`design_1_wrapper`)
Extracted from Vivado Report Utilisation GUI captures ([vivado_utilization_hierarchy.jpg](../images/vivado/vivado_utilization_hierarchy.jpg), [vivado_utilization_summary.jpg](../images/vivado/vivado_utilization_summary.jpg)) and confirmed by XSA metadata ([sysdef.xml](../vivado/project_info/sysdef.xml)):

| Resource | Used (`design_1_wrapper`) | Used (`design_1_i`) | Available (`xc7z020clg484-1`) | Utilization (%) |
| :--- | :---: | :---: | :---: | :---: |
| **Slice LUTs** | 653 | 653 | 53,200 | 1.23% |
| **LUT as Logic** | 651 | 651 | 53,200 | — |
| **LUT as Memory (LUTRAM)** | 2 | 2 | 17,400 | 0.01% |
| **Slice Registers (FF)** | 653 | 653 | 106,400 | 0.61% |
| **Slice** | 255 | 255 | 13,300 | — |
| **Bonded IOPADs** | 130 | 0 | — | — |
| **BUFGCTRL** | 1 | 1 | 32 | — |
| **BRAM / DSP48E1** | 0 / 0 | 0 / 0 | 140 / 220 | 0.00% |

![Vivado Utilization Hierarchy](../images/vivado/vivado_utilization_hierarchy.jpg)
![Vivado Utilization Summary](../images/vivado/vivado_utilization_summary.jpg)

---

## 2. Timing Results (`design_1_wrapper` Post-Implementation)
Extracted from the Vivado Design Timing Summary GUI capture ([vivado_timing_summary.jpg](../images/vivado/vivado_timing_summary.jpg)) and `FCLK_CLK0` (`50.000 MHz` / `20.000 ns` period) in [design_1.bd](../vivado/block_design/design_1.bd):

| Metric | Observed Value | Status / Notes |
| :--- | :--- | :--- |
| **Target Clock (`FCLK_CLK0`)** | `50.000 MHz` (`20.000 ns` period) | Configured in `design_1.bd` |
| **Worst Negative Slack (WNS)** | `7.924 ns` | Setup met (Vivado Timing Summary) |
| **Total Negative Slack (TNS)** | `0.000 ns` | 0 failing endpoints out of 1,447 |
| **Worst Hold Slack (WHS)** | `0.059 ns` | Hold met (Vivado Timing Summary) |
| **Total Hold Slack (THS)** | `0.000 ns` | 0 failing endpoints out of 1,447 |
| **Worst Pulse Width Slack (WPWS)** | `9.020 ns` | Pulse width met (Vivado Timing Summary) |
| **Total Pulse Width Negative Slack (TPWS)** | `0.000 ns` | 0 failing endpoints out of 656 |
| **Derived Critical Path Delay** | `12.076 ns` *(derived: $20.000\text{ ns} - 7.924\text{ ns}$)* | Derived assuming single-cycle `FCLK_CLK0` constraint |
| **Derived Maximum Frequency ($F_{\max}$)** | `82.81 MHz` *(derived: $1 / 12.076\text{ ns}$)* | Derived estimate; raw `.rpt` timing path text not in `impl_1/` |

![Vivado Design Timing Summary](../images/vivado/vivado_timing_summary.jpg)

---

## 3. Power Results (`design_1_wrapper` Post-Implementation)
Extracted from the Vivado Power Analysis GUI capture ([vivado_power_analysis.jpg](../images/vivado/vivado_power_analysis.jpg); implemented netlist, vectorless / constraints-based estimation, Confidence level: `Medium`):

| Power Component | Value | Share | Notes |
| :--- | :---: | :---: | :--- |
| **Total On-Chip Power** | **1.716 W** | 100% | Ambient `25.0 °C`, $\theta_{JA} = 11.5\text{ °C/W}$ |
| **Dynamic Power** | **1.575 W** | 92% | Total dynamic (PS7 + PL) |
| — PS7 (Zynq Processing System) | 1.571 W | 97% of dynamic | Hard ARM/DDR/IO subsystem |
| — Clocks | 0.002 W | <1% of dynamic | PL clock network |
| — Signals | 0.001 W | <1% of dynamic | PL routing/signals |
| — Logic | 0.001 W | <1% of dynamic | PL LUT/FF logic (`vedic_mac_axi` + `axi_smc` + reset) |
| **Device Static Power** | **0.141 W** | 8% | Quiescent device leakage |
| **Junction Temperature** | **44.8 °C** | — | Thermal Margin: `40.2 °C (3.4 W)` |

![Vivado Power Analysis](../images/vivado/vivado_power_analysis.jpg)

---

## 4. Package Pinout & DRC / Methodology Status
![Vivado Package Pinout](../images/vivado/vivado_package_pinout.jpg)

| Check | Result | Source |
| :--- | :--- | :--- |
| **Synthesis (`vedic_mac_axi`, `synth_1`)** | 0 Errors, 1 Critical Warning (`[Synth 8-6895]` stale incremental DCP ignored), 24 Warnings (`BRESP`/`RRESP` constant `0`, unused `AWPROT`/`ARPROT`/`ARADDR[1:0]`) | [vedic_mac_axi_synth_runme.log](../results/synthesis/vedic_mac_axi_synth_runme.log) |
| **OOC IP Synthesis (`design_1_vedic_mac_axi_0_0`)** | 0 Errors, 0 Critical Warnings, 0 Warnings | [design_1_vedic_mac_axi_0_0_synth_runme.log](../results/synthesis/design_1_vedic_mac_axi_0_0_synth_runme.log) |
| **Post-Implementation Text `.rpt` Files (`impl_1/`)** | `NOT AVAILABLE — REQUIRES VIVADO REPORT` *(Raw `.rpt` files for DRC, Methodology, Timing, and Power were not included on disk; Timing, Power, and Utilization summaries above come from Vivado GUI screenshots in `images/vivado/`.)* | — |
