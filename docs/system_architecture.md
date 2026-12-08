# System Architecture

## 1. End-to-End Zynq SoC Architecture

The system integrates the custom `vedic_mac_axi` peripheral into the Zynq-7000 Programmable Logic (PL) and connects it to the ARM Cortex-A9 Processing System (PS) via `M_AXI_GP0` and an AXI SmartConnect (`axi_smc`).

![Proposed Architecture Overview](../images/architecture/proposed_architecture_overview.png)

![Proposed Vedic MAC Accelerator Architecture](../images/architecture/proposed_vedic_mac_architecture.png)

> [!NOTE]
> The conceptual overview diagram (`proposed_architecture_overview.png`) includes an illustrative `BRAM` block connected to the Control FSM. In the actual implemented RTL (`vedic_mac_axi.v` and `vedic_mac_accelerator.v`), operands and results are held in memory-mapped AXI4-Lite registers and internal flip-flops with **0 Block RAM tiles** used.

### Vivado IP Integrator Block Design (`design_1`)
![Vivado Block Design](../images/vivado/vivado_block_design.jpg)

```mermaid
flowchart TD
    PS["Zynq-7000 Processing System (processing_system7_0)\nARM Cortex-A9 @ 666.67 MHz | UART1 MIO 48..49"]
    SMC["AXI SmartConnect (axi_smc)\nAXI4 -> AXI4-Lite Bridge"]
    RST["Processor System Reset (rst_ps7_0_50M)\nFCLK_RESET0_N -> peripheral_aresetn"]
    CLK["FCLK_CLK0 (50 MHz)"]
    AXI["vedic_mac_axi (S_AXI @ 0x40000000 - 0x40000FFF)\nAXI4-Lite Slave Registers"]
    CORE["vedic_mac_accelerator\nInput/Acc Registers + Adaptive Mux"]
    FSM["adaptive_control_fsm\nIDLE -> EXECUTE -> DONE"]
    MUL["vedic_8x8\nHierarchical Vedic Multiplier"]
    ADD["hybrid_rca_cla_16bit\n8-bit RCA + 2x 4-bit CLA"]

    PS -->|"M_AXI_GP0"| SMC
    SMC -->|"M00_AXI (AXI4-Lite)"| AXI
    CLK --> PS
    CLK --> SMC
    CLK --> RST
    CLK --> AXI
    RST -->|"aresetn / S_AXI_ARESETN"| SMC
    RST -->|"S_AXI_ARESETN"| AXI
    AXI --> CORE
    CORE --> FSM
    CORE --> MUL
    CORE --> ADD
```

---

## 2. Clocking & Reset Domains
Extracted from [design_1.bd](../vivado/block_design/design_1.bd) and [design_1.hwh](../vivado/block_design/design_1.hwh):

| Signal / Domain | Frequency / Polarity | Source | Consumers |
| :--- | :--- | :--- | :--- |
| `FCLK_CLK0` | `50.000000 MHz` (20 ns) | `processing_system7_0/FCLK_CLK0` | `M_AXI_GP0_ACLK`, `axi_smc/aclk`, `vedic_mac_axi_0/S_AXI_ACLK`, `rst_ps7_0_50M/slowest_sync_clk` |
| `APU Clock` | `666.666687 MHz` (`6:2:1`) | PS7 PLL | ARM Cortex-A9 CPU |
| `DDR3 Clock` | `533.333374 MHz` | PS7 DDR PLL | External DDR3 (`0x00100000`–`0x3FFFFFFF`) |
| `FCLK_RESET0_N` | Active-Low | `processing_system7_0/FCLK_RESET0_N` | `rst_ps7_0_50M/ext_reset_in` |
| `peripheral_aresetn` | Active-Low (Sync) | `rst_ps7_0_50M/peripheral_aresetn` | `axi_smc/aresetn`, `vedic_mac_axi_0/S_AXI_ARESETN` |

Inside `vedic_mac_axi`, `S_AXI_ARESETN` is inverted (`~S_AXI_ARESETN`) to drive the synchronous active-high `reset` port of `vedic_mac_accelerator`.

---

## 3. Memory Map & Address Decoding
From [design_1.bda](../vivado/block_design/design_1.bda):
- **Master**: `/processing_system7_0/M_AXI_GP0` (Address space `Data`)
- **Slave**: `/vedic_mac_axi_0/S_AXI` (`reg0`)
- **Base Address**: `0x40000000`
- **High Address**: `0x40000FFF` (4 KB range)
- **Local Decoding**: `vedic_mac_axi` uses `C_S_AXI_ADDR_WIDTH = 6` (64-byte register window) and decodes word offsets via `addr[5:2]` (`0x00` through `0x1C`).

---

## 4. Board & External Interface Configuration
- **Top Wrapper**: [design_1_wrapper.v](../vivado/block_design/design_1_wrapper.v) exposes `DDR` (`DDR_addr[14:0]`, `DDR_dq[31:0]`, control/strobes) and `FIXED_IO` (`MIO[53:0]`, `PS_CLK`, `PS_PORB`, `PS_SRSTB`, `DDR_VRN`, `DDR_VRP`).
- **UART1**: Enabled on `MIO 48..49` at `50 MHz` (`PCW_EN_UART1 = 1`) for serial console I/O with the host terminal (`XPAR_UART1_BASEADDR = 0xE0001000`).
- **Note on Board Preset**: Hardware validation was performed on a **Digilent/Avnet ZedBoard** (`xc7z020clg484-1`), while the Vivado `.xpr`/`.bd` configuration uses `preset = "ZC702"` (`xilinx.com:zc702:part0:1.4`), which shares the `xc7z020clg484-1` silicon and `MIO 48..49` UART1 mapping.
