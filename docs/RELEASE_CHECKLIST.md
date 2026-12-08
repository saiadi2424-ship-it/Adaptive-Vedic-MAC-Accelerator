# Release & Quality Checklist

## 1. RTL & Hardware Integrity
- [x] All 13 original Verilog modules preserved without logic or port modifications (`rtl/`).
- [x] Active module hierarchy verified (`vedic_mac_axi` → `vedic_mac_accelerator` → `adaptive_control_fsm`, `vedic_8x8` → `vedic_4x4` → `vedic_2x2`, `hybrid_rca_cla_16bit` → `rca_8bit` + 2× `cla_4bit`).
- [x] Unused developmental modules (`cla_16bit.v`, `vedic_mac_datapath.v`, `vedic_mac_accumulator.v`) preserved and clearly documented.
- [x] All 9 testbenches preserved (`simulation/testbenches/`).
- [x] Vivado `.xpr` project references updated to `$PPRDIR/rtl/...` and `$PPRDIR/simulation/testbenches/...` with original `.xpr` backed up at `vivado/project_info/original_MAC_CapstoneProject.xpr`.
- [x] Block design (`design_1.bd`, `design_1.bda`, `design_1_wrapper.v`, `design_1.hwh`) and IP packaging metadata (`design_1_vedic_mac_axi_0_0.xml`, `.xci`, stub, wrapper) preserved.

## 2. Software, Visual Evidence & Documentation Accuracy
- [x] Vitis application (`main.c`, `lscript.ld`, `CMakeLists.txt`, `UserConfig.cmake`, `app.yaml`, component configs) preserved in `software/vitis/` while keeping local `vitis_MAC/` intact.
- [x] All architecture diagrams, RTL waveforms, Vivado implementation reports, and ZedBoard/PuTTY photos extracted from `Design and FPGA Implementation of a Vedic MAC Accelerator on Zynq SoC.pptx.pdf` into `images/`.
- [x] `docs/PROJECT_AUDIT.md` accurately catalogs all present and missing assets.
- [x] AXI4-Lite register map matches `vedic_mac_axi.v` and `software/vitis/src/main.c` (`0x00`–`0x1C`, base `0x40000000`).
- [x] Known `OPERATION` (`0x1C`) unlatched readback limitation and software inference documented honestly.
- [x] Hybrid RCA–CLA documentation reflects exact RTL (`rca_8bit` `[7:0]` + two `cla_4bit` `[11:8]`, `[15:12]`).
- [x] Adaptive Control FSM documentation reflects exact RTL (`IDLE`, `EXECUTE`, `DONE`; `ZERO`, `ONE`, `NORMAL`) and notes differences from conceptual diagram.
- [x] Only genuine measurements from Vivado `.rpt` files, `simulate.log`, `sysdef.xml`, and Vivado GUI screenshots are reported; missing raw `impl_1/*.rpt` text files are explicitly noted.
- [x] Mermaid diagrams, images, and relative Markdown links verified.

## 3. GitHub & Security Readiness
- [x] `LICENSE` created with standard **MIT License** (`Copyright (c) 2026 Sandeep Kumar, Sai Krishna S`).
- [x] `.gitignore` excludes Vivado/Vitis temporary folders (`.cache/`, `.gen/`, `.runs/`, `.sim/`, `.hw/`, `.Xil/`, `xsim.dir/`, `vitis_MAC/`) and large binary release artifacts (`*.bit`, `*.xsa`, `*.elf`), while retaining RTL, testbenches, `.xpr`, `.bd`, `.xci`, `.tcl`, `software/vitis/`, `images/`, docs, and curated reports/logs.
- [x] Secret/token/credential scan completed (no secrets or private keys present).
- [ ] **Optional Local Cleanup**: Fix `simulation/testbenches/tb_adaptive_control_fsm.v` port bindings (`.A_latched`, `.B_latched`) and optionally re-run `impl_1` in Vivado 2025.2 to archive raw `.rpt` files.
- [ ] **Pending User Approval**: Authorize `git add`, `git commit`, `git remote add origin`, and `git push`.
