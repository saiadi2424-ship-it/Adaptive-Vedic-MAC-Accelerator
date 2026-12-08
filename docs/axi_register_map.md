# AXI4-Lite Interface & Register Map

## 1. Bus Configuration & Addressing
From [vedic_mac_axi.v](../rtl/interface/vedic_mac_axi.v), [design_1.bda](../vivado/block_design/design_1.bda), and [main.c](../software/vitis/src/main.c):
- **Protocol**: AXI4-Lite Slave (`S_AXI`)
- **Data Width (`C_S_AXI_DATA_WIDTH`)**: `32` bits
- **Address Width (`C_S_AXI_ADDR_WIDTH`)**: `6` bits (64-byte register space, word-decoded on `[5:2]`)
- **System Base Address**: `0x40000000` (`XPAR_VEDIC_MAC_AXI_0_BASEADDR`, mapped to `processing_system7_0/M_AXI_GP0` via `axi_smc`, range `4K` up to `0x40000FFF`)
- **Reset Polarity**: `S_AXI_ARESETN` active-low synchronous reset

---

## 2. Register Map

| Offset | Physical Address (`design_1`) | `main.c` Macro | Access | Reset Value | Bit Fields & Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0x00` | `0x40000000` | `REG_CONTROL` | W (R returns `0`) | `0x00000000` | Bit `[0]`: `START` (`START_BIT = 0x01U`; write `1` with `WSTRB[0]=1` when `!busy` to assert 1-cycle `start_reg` pulse and clear `done_latched`). |
| `0x04` | `0x40000004` | `REG_STATUS` | R | `0x00000000` | Bit `[0]`: `busy`. Bit `[1]`: `done_latched` (`DONE_BIT = 0x02U`). Bits `[31:2]`: `0`. |
| `0x08` | `0x40000008` | `REG_A_INPUT` | R/W | `0x00000000` | Bits `[7:0]`: `A_reg` (8-bit unsigned operand `A`, written when `WSTRB[0]=1`). Bits `[31:8]`: `0`. |
| `0x0C` | `0x4000000C` | `REG_B_INPUT` | R/W | `0x00000000` | Bits `[7:0]`: `B_reg` (8-bit unsigned operand `B`, written when `WSTRB[0]=1`). Bits `[31:8]`: `0`. |
| `0x10` | `0x40000010` | `REG_ACC_INPUT` | R/W | `0x00000000` | Bits `[15:0]`: `ACC_in_reg` (16-bit initial accumulator value, written on `wdata_reg[15:0]` when `WSTRB[0]=1`). Bits `[31:16]`: `0`. |
| `0x14` | `0x40000014` | `REG_PRODUCT` | R | `0x00000000` | Bits `[15:0]`: `Product` (`A_reg * B_reg`). Bits `[31:16]`: `0`. |
| `0x18` | `0x40000018` | `REG_MAC_RESULT` | R | `0x00000000` | Bits `[15:0]`: `MAC_Result` (16-bit registered `acc_reg`). Bits `[31:16]`: `0`. |
| `0x1C` | `0x4000001C` | *(not read in final `main.c`)* | R | `0x00000000` | Bits `[1:0]`: live combinational `operation_mode` (`2'b00` ZERO, `2'b01` ONE, `2'b10` NORMAL). **See limitation below.** |

---

## 3. AXI4-Lite Handshake Behavior

### Write Transaction
1. `S_AXI_AWREADY` is high when `!aw_pending && !bvalid_reg`; `S_AXI_WREADY` is high when `!w_pending && !bvalid_reg`.
2. `S_AXI_AWVALID && S_AXI_AWREADY` latches `awaddr_reg` and sets `aw_pending <= 1`.
3. `S_AXI_WVALID && S_AXI_WREADY` latches `wdata_reg`/`wstrb_reg` and sets `w_pending <= 1`.
4. On the clock edge when `aw_pending && w_pending && !bvalid_reg`, the decoded register (`awaddr_reg[5:2]`) updates, `aw_pending` and `w_pending` clear, and `bvalid_reg <= 1` (`S_AXI_BRESP = 2'b00` OKAY).
5. `bvalid_reg` clears when `bvalid_reg && S_AXI_BREADY`.

### Read Transaction
1. `S_AXI_ARREADY` is high when `!rvalid_reg`.
2. When `S_AXI_ARVALID && S_AXI_ARREADY`, `rdata_reg` captures the decoded register value (`S_AXI_ARADDR[5:2]`) and `rvalid_reg <= 1` (`S_AXI_RRESP = 2'b00` OKAY).
3. `rvalid_reg` clears when `rvalid_reg && S_AXI_RREADY`.

---

## 4. Hardware–Software Communication Flow

```mermaid
sequenceDiagram
    participant CPU as ARM Cortex-A9 (main.c)
    participant AXI as vedic_mac_axi (0x40000000)
    participant MAC as vedic_mac_accelerator

    CPU->>AXI: Xil_Out32(0x08, A)
    CPU->>AXI: Xil_Out32(0x0C, B)
    CPU->>AXI: Xil_Out32(0x10, ACC_in)
    CPU->>AXI: Xil_Out32(0x00, 0x1) [START_BIT]
    AXI->>MAC: start_reg = 1 (1 cycle), done_latched = 0
    Note over MAC: T0->T1: Latch A_reg, B_reg, acc_reg; FSM -> EXECUTE
    Note over MAC: T1->T2: Hybrid RCA-CLA accumulates acc_reg <= mac_sum; FSM -> DONE
    MAC-->>AXI: done = 1 (1 cycle) -> done_latched <= 1
    Note over MAC: T2->T3: FSM -> IDLE (operation_mode reverts to 2'b00)
    loop Poll REG_STATUS until (status & 0x02) != 0
        CPU->>AXI: Xil_In32(0x04)
        AXI-->>CPU: {30'd0, done_latched, busy}
    end
    CPU->>AXI: Xil_In32(0x14) [REG_PRODUCT]
    CPU->>AXI: Xil_In32(0x18) [REG_MAC_RESULT]
    Note over CPU: main.c infers ZERO/ONE/NORMAL mode from A and B
```

---

## 5. Known Implementation Limitation: `OPERATION` (`0x1C`) Readback
In `adaptive_control_fsm.v`, `operation_mode` is combinational and reverts to `2'b00` when the FSM transitions from `DONE` back to `IDLE` (one clock cycle after `done` asserts). Unlike `done_latched`, `vedic_mac_axi` does **not** latch `operation_mode` when `done` fires:
- In an earlier ZedBoard test ([zedboard_putty_uart_results.png](../images/zedboard/zedboard_putty_uart_results.png)), reading `0x1C` after polling `STATUS` printed `Mode = ZERO` for all test cases (`1×25`, `0×2`, `4×3`).
- In the final [main.c](../software/vitis/src/main.c), `mac_run()` infers `ZERO` (`A == 0 || B == 0`), `ONE` (`A == 1 || B == 1`), or `NORMAL` directly in C.
- `tb_vedic_mac_axi.v` verifies `PRODUCT` (`0x14`) and `MAC_RESULT` (`0x18`), and does not assert `OPERATION` (`0x1C`).
