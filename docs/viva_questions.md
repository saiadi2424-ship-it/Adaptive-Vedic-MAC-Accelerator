# Project Viva & Technical Review Q&A

### Q1. Why use a Vedic multiplier instead of a standard array or Booth multiplier?
**Answer**: The Urdhva Tiryakbhyam (*vertically and crosswise*) sutra generates partial products in parallel and decomposes an $N \times N$ multiplication recursively into four $(N/2) \times (N/2)$ blocks (`vedic_8x8` → 4× `vedic_4x4` → 16× `vedic_2x2`). In this FPGA implementation, it synthesizes cleanly into LUTs and `CARRY4` chains with **0 DSP48E1 slices**.

### Q2. Explain the exact architecture of the Hybrid RCA–CLA adder in your RTL.
**Answer**: `hybrid_rca_cla_16bit` splits the 16-bit addition into two halves:
- **Lower 8 bits `[7:0]`**: One `rca_8bit` instance (8 cascaded `full_adder` stages) taking `A[7:0]`, `B[7:0]`, and `Cin`, producing `Sum[7:0]` and `carry_lower`.
- **Upper 8 bits `[15:8]`**: Two 4-bit Carry Look-Ahead blocks (`cla_4bit`)—`cla_upper_low` for `[11:8]` fed by `carry_lower`, and `cla_upper_high` for `[15:12]` fed by `carry_upper` to produce final `Cout`.
*(Note: It is NOT four cascaded CLA blocks; `cla_16bit.v` exists in `rtl/adder/` as an unused file.)*

### Q3. How does the Adaptive Control FSM save work on trivial operands, and what is its current RTL limitation?
**Answer**: `adaptive_control_fsm` inspects `A_latched` and `B_latched` during `EXECUTE` and `DONE`:
- `ZERO` (`2'b00`): When `A == 0` or `B == 0`, `bypass_multiplier = 1` selects `16'd0`.
- `ONE` (`2'b01`): When `A == 1` or `B == 1` (and neither is 0), `bypass_multiplier = 1` selects `{8'd0, B_reg}` or `{8'd0, A_reg}`.
- `NORMAL` (`2'b10`): Otherwise `bypass_multiplier = 0` selects `vedic_8x8` output.
**Limitation**: `vedic_8x8` is combinational and not operand-isolated/clock-gated by `multiplier_enable`, so `bypass_multiplier` bypasses the mux output rather than cutting switching power inside `vedic_8x8`. Also, `operation_mode` reverts to `2'b00` in `IDLE`.

### Q4. Why does reading register `0x1C` (`OPERATION`) from ARM software always return `0` after completion?
**Answer**: `operation_mode` is driven combinationally in `adaptive_control_fsm.v` and resets to `2'b00` in `IDLE`. The `DONE` state lasts only 1 clock cycle (20 ns at `50 MHz`). By the time the ARM Cortex-A9 polls `STATUS` (`0x04`) and reads `0x1C` over AXI4-Lite, the FSM has already returned to `IDLE`. Therefore, the software determines `ZERO`/`ONE`/`NORMAL` directly from `A` and `B`.

### Q5. How does the ARM Cortex-A9 communicate with the accelerator?
**Answer**: Through AXI4-Lite memory-mapped I/O at base address `0x40000000` (`M_AXI_GP0` → `axi_smc` → `vedic_mac_axi_0/S_AXI`). Software writes `A_INPUT` (`0x08`), `B_INPUT` (`0x0C`), `ACC_INPUT` (`0x10`), writes `1` to `CONTROL` (`0x00`), polls bit 1 (`done_latched`) of `STATUS` (`0x04`), and reads `PRODUCT` (`0x14`) and `MAC_RESULT` (`0x18`).

### Q6. How is chained accumulation (`ACC`) supported?
**Answer**: To chain MAC operations ($Y_k = A_k \cdot B_k + Y_{k-1}$), software reads `MAC_RESULT` (`0x18`) after operation $k-1$ and writes that value back to `ACC_INPUT` (`0x10`) before pulsing `START` (`0x00`) for operation $k$ (since `vedic_mac_accelerator` loads `acc_reg <= ACC_in` whenever `start && !busy`).

### Q7. How many clock cycles does one MAC operation take inside the hardware core?
**Answer**: Once `start_reg` is pulsed in `vedic_mac_axi`:
- Cycle 1: `vedic_mac_accelerator` latches `A_reg`, `B_reg`, `acc_reg`, and FSM enters `EXECUTE`.
- Cycle 2: `hybrid_rca_cla_16bit` result is written into `acc_reg` (`accumulator_enable = 1`), and FSM enters `DONE` (`done = 1`).
- Cycle 3: `vedic_mac_axi` latches `done_latched <= 1` and FSM returns to `IDLE`.

### Q8. What happens if `Product + ACC_in` exceeds `65535` (`0xFFFF`)?
**Answer**: `acc_reg` and `MAC_Result` are 16-bit unsigned values, and `.Cout()` of `hybrid_rca_cla_16bit` is left unconnected inside `vedic_mac_accelerator`. Any overflow wraps modulo $2^{16}$ (65,536).

### Q9. What is the difference between standalone `vedic_mac_axi` utilization (`200` LUTs) and full `design_1` resource usage?
**Answer**: `200` LUTs / `110` FFs is only the custom `vedic_mac_axi` core (`202` LUTs OOC). The full Zynq SoC block design also includes `axi_smc` (`521` LUTs, `632` FFs OOC), `rst_ps7_0_50M` (`19` LUTs, `40` FFs OOC), and `processing_system7_0` (`24` LUTs, `1` PS7 hard block).

### Q10. Why does the `.xpr` project list `zc702` while targeting ZedBoard?
**Answer**: Both ZedBoard and ZC702 use the exact same `xc7z020clg484-1` Zynq-7000 silicon and `MIO 48..49` for `UART1`, though board-level DDR3 timing/part parameters and MIO bank voltages differ; for production ZedBoard builds, the board part in Vivado should be switched to the ZedBoard board definition.
