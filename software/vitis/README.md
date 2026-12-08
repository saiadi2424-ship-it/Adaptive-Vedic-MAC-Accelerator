# Vitis Embedded Software Application (`vitis_MAC` / `software/vitis`)

## 1. Preserved Software Artifacts
The bare-metal Vitis Unified IDE v2025.2 application (`App`) and platform (`MAC`) were provided in `vitis_MAC/` (preserved intact locally for direct Vitis workspace use) and curated into `software/vitis/` for Git version control:

| File | Description |
| :--- | :--- |
| [src/main.c](src/main.c) | Interactive UART-driven Vedic MAC controller running on `ps7_cortexa9_0` |
| [src/lscript.ld](src/lscript.ld) | Linker script placing `.text`/`.data`/stack/heap (`0x2000` each) in `ps7_ddr_0_memory_0` (`0x100000`) |
| [src/CMakeLists.txt](src/CMakeLists.txt) | Vitis CMake build script linking `xilstandalone`, `xiltimer`, and `xil` |
| [src/UserConfig.cmake](src/UserConfig.cmake) | Compiler flags (`-O0 -g3 -Wall -Wextra`), source list (`main.c`), and linker script reference |
| [src/app.yaml](src/app.yaml) | Application domain metadata (`standalone_ps7_cortexa9_0`, `empty_application`) |
| [config/app_vitis-comp.json](config/app_vitis-comp.json) | Vitis application component configuration (`App` targeting platform `MAC`) |
| [config/platform_vitis-comp.json](config/platform_vitis-comp.json) | Vitis platform component configuration (`zynq_fsbl` + `standalone_ps7_cortexa9_0`) |

---

## 2. Software Architecture & Register Access Flow (`main.c`)

### 2.1 Memory-Mapped Register Definitions
From [src/main.c](src/main.c) and BSP `xparameters.h` (`XPAR_VEDIC_MAC_AXI_0_BASEADDR = 0x40000000`):
```c
#define MAC_BASE        0x40000000U
#define REG_CONTROL     0x00U
#define REG_STATUS      0x04U
#define REG_A_INPUT     0x08U
#define REG_B_INPUT     0x0CU
#define REG_ACC_INPUT   0x10U
#define REG_PRODUCT     0x14U
#define REG_MAC_RESULT  0x18U
#define START_BIT       0x01U
#define DONE_BIT        0x02U
```

### 2.2 UART Input & Chained Accumulator Loop
1. **Initial Accumulator (`main`)**: Prompts the user once over UART1 (`115200 8N1` on `MIO 48..49`, `XPAR_UART1_BASEADDR = 0xE0001000`) via `read_number()` (blocking `inbyte()`/`outbyte()` decimal parser) for `ACC` (`0–65535`).
2. **Operand Entry**: Inside `while (1)`, reads `A` (`0–255`) and `B` (`0–255`) with bounds validation.
3. **Hardware Execution (`mac_run`)**:
   - Writes `A`, `B`, and `ACC` via `Xil_Out32()` to `0x08`, `0x0C`, and `0x10`.
   - Triggers execution via `Xil_Out32(MAC_BASE + REG_CONTROL, START_BIT)`.
   - Polls `Xil_In32(MAC_BASE + REG_STATUS)` until `(status & DONE_BIT) != 0U` (bit 1 = `done_latched`).
   - Reads `product = Xil_In32(MAC_BASE + REG_PRODUCT)` and `result = Xil_In32(MAC_BASE + REG_MAC_RESULT)`.
4. **Chained Accumulation**: Sets `ACC = mac_run(A, B, ACC)` so each transaction's `MAC Result` automatically becomes `ACC in` for the subsequent iteration until the user enters `'N'`/`'n'`.

### 2.3 Software Mode Inference vs. `REG_OPERATION` (`0x1C`)
Notice in [src/main.c](src/main.c) (lines 78–90) that `REG_OPERATION` (`0x1C`) is **not** read from hardware; instead, `mac_run()` infers and prints `ZERO`, `ONE`, or `NORMAL` directly from `A` and `B`.
- In an earlier hardware test shown in the project presentation ([zedboard_putty_uart_results.png](../../images/zedboard/zedboard_putty_uart_results.png)), reading unlatched `0x1C` after `DONE` returned `Mode = ZERO` for every test (`1×25`, `0×2`, `4×3`) because `adaptive_control_fsm` reverts `operation_mode` to `2'b00` in `IDLE`.
- The final `main.c` resolves the display issue cleanly in software without altering the RTL.

---

## 3. Building & Running in AMD Vitis v2025.2
1. Open **AMD Vitis Unified IDE v2025.2** and point the workspace to `vitis_MAC/` (or import `MAC_CapstoneProject.xsa` to regenerate the platform).
2. Note: `vitis_MAC/MAC/vitis-comp.json` originally referenced `C:/MAC_XSA/MAC_CapstoneProject.xsa` during platform creation, while the exported `.xsa` and `.bit` are already embedded under `vitis_MAC/MAC/hw/` and `MAC_CapstoneProject.xsa` at the repo root.
3. Connect the ZedBoard via USB-JTAG (`PROG`) and USB-UART (`UART`), open PuTTY (`115200 8N1`), and run `App` (`App.elf`) on `ps7_cortexa9_0`.
