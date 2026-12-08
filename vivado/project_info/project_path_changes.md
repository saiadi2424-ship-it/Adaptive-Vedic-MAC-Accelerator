# Vivado Project Path & Reference Changes

To transform the uploaded Vivado project copy into an organized repository without modifying RTL logic or port interfaces, the following path updates were applied to `MAC_CapstoneProject.xpr`:

## 1. Backup of Original Project File
- The exact unmodified project file is preserved at [original_MAC_CapstoneProject.xpr](original_MAC_CapstoneProject.xpr).

## 2. Updated `sources_1` File References in `MAC_CapstoneProject.xpr`
Moved from `$PSRCDIR/sources_1/new/*.v` to `$PPRDIR/rtl/...`:
- `$PPRDIR/rtl/multiplier/vedic_2x2.v`
- `$PPRDIR/rtl/multiplier/vedic_4x4.v`
- `$PPRDIR/rtl/multiplier/vedic_8x8.v`
- `$PPRDIR/rtl/adder/full_adder.v`
- `$PPRDIR/rtl/adder/rca_8bit.v`
- `$PPRDIR/rtl/adder/cla_4bit.v`
- `$PPRDIR/rtl/adder/hybrid_rca_cla_16bit.v`
- `$PPRDIR/rtl/adder/cla_16bit.v`
- `$PPRDIR/rtl/control/adaptive_control_fsm.v`
- `$PPRDIR/rtl/mac/vedic_mac_accelerator.v`
- `$PPRDIR/rtl/mac/vedic_mac_datapath.v`
- `$PPRDIR/rtl/mac/vedic_mac_accumulator.v`
- `$PPRDIR/rtl/interface/vedic_mac_axi.v`

## 3. Updated `sim_1` File References in `MAC_CapstoneProject.xpr`
Moved from `$PSRCDIR/sim_1/new/*.v` to `$PPRDIR/simulation/testbenches/`:
- `tb_vedic_2x2.v`, `tb_vedic_4x4.v`, `tb_vedic_8x8.v`
- `tb_hybrid_rca_cla_16bit.v`, `tb_vedic_mac_datapath.v`, `tb_vedic_mac_accumulator.v`
- `tb_adaptive_control_fsm.v`, `tb_vedic_mac_accelerator.v`, `tb_vedic_mac_axi.v`

## 4. Preserved External / BD References (Requires Manual Check on New Machines)
- `MAC_CapstoneProject.xpr` still retains the original `<Project Path="C:/Users/SAI KRISHNA S/MAC_CapstoneProject/MAC_CapstoneProject.xpr">` header attribute, `<Option Name="TopModule" Val="vedic_mac_axi"/>`, and external `IPRepoPath` entries (`../AppData/Roaming/Xilinx/ip_repo`, `../ip_repo/vedic_mac_accelerator_1_0`).
- `MAC_CapstoneProject.srcs/sources_1/bd/design_1/` remains in place so Vivado can open `design_1.bd` directly; clean reference copies are also archived under `vivado/block_design/` and `vivado/ip/`.
