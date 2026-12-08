# Vivado Implementation Process

## 1. Project Configuration Summary
Extracted from [MAC_CapstoneProject.xpr](../MAC_CapstoneProject.xpr) and [design_1.bd](../vivado/block_design/design_1.bd):
- **Vivado Version**: `Vivado v2025.2 (64-bit)` (SW Build `6299465`)
- **Device Part**: `xc7z020clg484-1` (Zynq-7000)
- **Configured Board Part**: `xilinx.com:zc702:part0:1.4` (`preset = "ZC702"`) — *Note: Targeted hardware is ZedBoard, which uses the same `xc7z020clg484-1` silicon; see [PROJECT_AUDIT.md](PROJECT_AUDIT.md) for board preset differences.*
- **PL Clock (`FCLK_CLK0`)**: `50.000000 MHz`
- **User XDC Constraints**: None (`constrs_1` has no user constraint files; PS7/SmartConnect/Reset IP constraints are auto-applied).

---

## 2. End-to-End Hardware Implementation Workflow

```mermaid
flowchart LR
    RTL["RTL Sources\n(rtl/*/*.v)"] --> PKG["Custom AXI IP\n(vedic_mac_axi_v1_0)"]
    PKG --> BD["Zynq Block Design\n(design_1.bd)"]
    BD --> WRAP["HDL Wrapper\n(design_1_wrapper.v)"]
    WRAP --> SYNTH["Vivado Synthesis\n(synth_design)"]
    SYNTH --> IMPL["Implementation\n(opt/place/phys_opt/route)"]
    IMPL --> BIT["Bitstream Generation\n(write_bitstream)"]
    BIT --> XSA["Hardware Export\n(write_hw_platform -fixed -include_bit)"]
    XSA --> VITIS["Vitis Embedded C App\n(Platform + App on Cortex-A9)"]
```

---

## 3. Reopening & Running the Organized Vivado Project

### 3.1 File Path Updates Applied
In the reorganized repository, all RTL sources were moved from `MAC_CapstoneProject.srcs/sources_1/new/` to `rtl/...`, and all testbenches were moved from `MAC_CapstoneProject.srcs/sim_1/new/` to `simulation/testbenches/`. `MAC_CapstoneProject.xpr` was updated to reference `$PPRDIR/rtl/...` and `$PPRDIR/simulation/testbenches/...`. The original `.xpr` is preserved at [original_MAC_CapstoneProject.xpr](../vivado/project_info/original_MAC_CapstoneProject.xpr).

### 3.2 Important Notes Before Re-Running Implementation
1. **Top Module Setting**: `MAC_CapstoneProject.xpr` currently sets `<Option Name="TopModule" Val="vedic_mac_axi"/>` (used for standalone synthesis on `2026-11-20`). To synthesize and implement the full Zynq SoC design for bitstream/XSA export, set `design_1_wrapper` as the top module in Vivado:
   ```tcl
   set_property top design_1_wrapper [current_fileset]
   update_compile_order -fileset sources_1
   ```
2. **External IP Repository References**: The original `.xpr` references `../AppData/Roaming/Xilinx/ip_repo` and `../ip_repo/vedic_mac_accelerator_1_0`. If Vivado prompts for missing IP repo paths when regenerating `design_1_vedic_mac_axi_0_0`, repackage `rtl/` as `xilinx.com:user:vedic_mac_axi:1.0` into a local IP repo or use the cached IP artifacts under `MAC_CapstoneProject.gen/`.
3. **Exporting XSA**: The helper script [export_xsa.tcl](../vivado/scripts/export_xsa.tcl) demonstrates the XSA export command (`write_hw_platform -fixed -include_bit -force`), though its hardcoded path (`C:/Users/SAI KRISHNA S/MAC_CapstoneProject/MAC_CapstoneProject.xsa`) should be adjusted to the current project path before sourcing.

---

## 4. Block Design (`design_1`) IP Inventory
1. `processing_system7_0` (`xilinx.com:ip:processing_system7:5.5`) — Zynq PS7 with `M_AXI_GP0`, `FCLK_CLK0` (`50 MHz`), `FCLK_RESET0_N`, `UART1` (`MIO 48..49`), `DDR3`.
2. `axi_smc` (`xilinx.com:ip:smartconnect:1.0`) — Bridges AXI4 `M_AXI_GP0` to AXI4-Lite `S_AXI`.
3. `rst_ps7_0_50M` (`xilinx.com:ip:proc_sys_reset:5.0`) — Generates synchronous `peripheral_aresetn`.
4. `vedic_mac_axi_0` (`xilinx.com:user:vedic_mac_axi:1.0`, rev `3`) — Custom Adaptive Vedic MAC Accelerator mapped at `0x40000000`–`0x40000FFF`.
