# Contributing Guidelines

Thank you for your interest in contributing to the **Adaptive Vedic MAC Accelerator** repository.

## 1. Repository Conventions
- **RTL Sources (`rtl/`)**: Organized by subsystem (`multiplier/`, `adder/`, `control/`, `mac/`, `interface/`). Keep module names and port interfaces consistent with [vedic_mac_axi.v](rtl/interface/vedic_mac_axi.v) and [design_1.bd](vivado/block_design/design_1.bd).
- **Testbenches (`simulation/testbenches/`)**: Place new or updated Verilog testbenches here and save verified simulation logs under `simulation/results/simulation_logs/`.
- **Vivado Project (`MAC_CapstoneProject.xpr`)**: Reference sources via `$PPRDIR/rtl/...` and `$PPRDIR/simulation/testbenches/...` rather than absolute machine paths.
- **Reports (`results/`)**: Store genuine Vivado synthesis, implementation, timing, power, and utilization `.rpt` / `.log` files in their corresponding subdirectories. Do not commit unverified or extrapolated metrics.

## 2. Pull Request Checklist
1. Verify all modified RTL modules compile cleanly with `xvlog` and pass unit + AXI integration testbenches (`tb_vedic_mac_axi.v`).
2. Update relevant documentation under `docs/` if register maps, FSM states, or module hierarchies change.
3. Ensure `git status` does not include Vivado/Vitis temporary build directories (`.cache/`, `.gen/`, `.runs/`, `.sim/`, `.hw/`, `.Xil/`, `*.jou`, `*.wdb`, `*.dcp`).
4. Never commit personal paths, license files/keys, or credentials.
