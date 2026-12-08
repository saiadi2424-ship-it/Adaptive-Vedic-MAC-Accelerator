# Hardware Architecture

This document details the RTL microarchitecture of `vedic_mac_accelerator` ([vedic_mac_accelerator.v](../rtl/mac/vedic_mac_accelerator.v)) and its submodule hierarchy.

---

## 1. RTL Module Hierarchy

```mermaid
flowchart TB
    TOP["vedic_mac_axi\n(rtl/interface/vedic_mac_axi.v)"]
    ACC["vedic_mac_accelerator\n(rtl/mac/vedic_mac_accelerator.v)"]
    FSM["u_fsm: adaptive_control_fsm\n(rtl/control/adaptive_control_fsm.v)"]
    V8["u_vedic: vedic_8x8\n(rtl/multiplier/vedic_8x8.v)"]
    V4["u0..u3: vedic_4x4 (4x)\n(rtl/multiplier/vedic_4x4.v)"]
    V2["u0..u3: vedic_2x2 (16x total)\n(rtl/multiplier/vedic_2x2.v)"]
    ADD["u_mac_adder: hybrid_rca_cla_16bit\n(rtl/adder/hybrid_rca_cla_16bit.v)"]
    RCA["rca_lower: rca_8bit\n(rtl/adder/rca_8bit.v)"]
    FA["RCA_STAGE[0..7].fa: full_adder (8x)\n(rtl/adder/full_adder.v)"]
    CLA_L["cla_upper_low: cla_4bit [11:8]\n(rtl/adder/cla_4bit.v)"]
    CLA_H["cla_upper_high: cla_4bit [15:12]\n(rtl/adder/cla_4bit.v)"]

    TOP --> ACC
    ACC --> FSM
    ACC --> V8
    V8 --> V4
    V4 --> V2
    ACC --> ADD
    ADD --> RCA
    RCA --> FA
    ADD --> CLA_L
    ADD --> CLA_H
```

### Unused / Developmental Modules in `rtl/`
Three additional Verilog modules exist in the repository from earlier standalone verification stages and are **not instantiated** by `vedic_mac_accelerator` or `vedic_mac_axi`:
- `vedic_mac_datapath` ([vedic_mac_datapath.v](../rtl/mac/vedic_mac_datapath.v)): Combinational `vedic_8x8` + `hybrid_rca_cla_16bit`.
- `vedic_mac_accumulator` ([vedic_mac_accumulator.v](../rtl/mac/vedic_mac_accumulator.v)): Sequential `vedic_8x8` + `hybrid_rca_cla_16bit` + `ACC` register.
- `cla_16bit` ([cla_16bit.v](../rtl/adder/cla_16bit.v)): Four cascaded `cla_4bit` blocks (unused reference design).

---

## 2. MAC Core Datapath (`vedic_mac_accelerator`)

![MAC Datapath Flow](../images/architecture/mac_datapath_flow.png)

```mermaid
flowchart LR
    A_IN["A [7:0]"] -->|"start && !busy"| AREG["A_reg [7:0]"]
    B_IN["B [7:0]"] -->|"start && !busy"| BREG["B_reg [7:0]"]
    ACC_IN["ACC_in [15:0]"] -->|"start && !busy"| ACCREG["acc_reg [15:0]"]

    AREG --> VEDIC["vedic_8x8\n(u_vedic)"]
    BREG --> VEDIC
    AREG --> FSM["adaptive_control_fsm\n(u_fsm)"]
    BREG --> FSM
    AREG --> BYPASS["Bypass Logic\n0 / {8'd0,B_reg} / {8'd0,A_reg}"]
    BREG --> BYPASS

    VEDIC -->|"vedic_product [15:0]"| MUX["Adaptive Mux\n(selected_product)"]
    BYPASS -->|"bypass value"| MUX
    FSM -->|"bypass_multiplier"| MUX

    MUX -->|"Product [15:0]"| POUT["Product Output"]
    MUX -->|"A [15:0]"| HADD["hybrid_rca_cla_16bit\n(u_mac_adder, Cin=0)"]
    ACCREG -->|"B [15:0]"| HADD
    HADD -->|"mac_sum [15:0]"| ACCREG
    FSM -->|"accumulator_enable"| ACCREG
    ACCREG -->|"MAC_Result [15:0]"| MOUT["MAC_Result Output"]
```

---

## 3. Port Interface of `vedic_mac_accelerator`

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `clk` | Input | 1 | System clock (`S_AXI_ACLK`, 50 MHz in BD) |
| `reset` | Input | 1 | Synchronous active-high reset (`~S_AXI_ARESETN`) |
| `start` | Input | 1 | 1-cycle start pulse initiating a MAC transaction |
| `A` | Input | 8 | Unsigned 8-bit multiplicand |
| `B` | Input | 8 | Unsigned 8-bit multiplier |
| `ACC_in` | Input | 16 | Initial 16-bit accumulator value |
| `Product` | Output | 16 | `selected_product` (`A_reg * B_reg` or bypass value) |
| `MAC_Result` | Output | 16 | Registered accumulator output (`acc_reg`) |
| `busy` | Output | 1 | High while `u_fsm` is in `EXECUTE` |
| `done` | Output | 1 | High for 1 clock cycle in `DONE` |
| `multiplier_enable` | Output | 1 | FSM status flag (`1` in `NORMAL` mode during `EXECUTE`/`DONE`) |
| `accumulator_enable` | Output | 1 | Enables `acc_reg <= mac_sum` during `EXECUTE` |
| `bypass_multiplier` | Output | 1 | Selects bypass path over `vedic_product` |
| `operation_mode` | Output | 2 | `2'b00` (ZERO), `2'b01` (ONE), `2'b10` (NORMAL) |

---

## 4. Cycle-by-Cycle Execution Timing
1. **Cycle $T_0$ (`IDLE`, `start == 1`, `busy == 0`)**:
   - `vedic_mac_accelerator` latches `A_reg <= A`, `B_reg <= B`, `acc_reg <= ACC_in`.
   - `u_fsm` sees `start == 1` and transitions `state <= EXECUTE`.
2. **Cycle $T_1$ (`EXECUTE`)**:
   - `busy = 1`, `done = 0`, `accumulator_enable = 1`.
   - `u_fsm` evaluates `A_reg` and `B_reg`, setting `bypass_multiplier`, `multiplier_enable`, and `operation_mode`.
   - `selected_product` feeds `u_mac_adder` (`mac_sum = selected_product + acc_reg`).
   - On the rising edge of $T_1 \to T_2$, `acc_reg <= mac_sum` and `u_fsm` transitions `state <= DONE`.
3. **Cycle $T_2$ (`DONE`)**:
   - `busy = 0`, `done = 1`, `accumulator_enable = 0`.
   - `MAC_Result` (`acc_reg`) holds the updated MAC value `Product + ACC_in`.
   - `vedic_mac_axi` latches `done_latched <= 1'b1`.
   - On the rising edge of $T_2 \to T_3$, `u_fsm` returns `state <= IDLE`.
4. **Cycle $T_3+$ (`IDLE`)**:
   - `done = 0`, `busy = 0`, `bypass_multiplier = 0`, `operation_mode = 2'b00`.
   - `MAC_Result` (`acc_reg`) retains the accumulated result until the next `start` or `reset`.
   - `Product` (`selected_product`) outputs `vedic_product` (`A_reg * B_reg`) because `bypass_multiplier` returns to `0` in `IDLE`.

---

## 5. Architecture & Implementation Notes
- **Unsigned Arithmetic**: Both `vedic_8x8` and `hybrid_rca_cla_16bit` operate on unsigned operands (`A[7:0]`, `B[7:0]`, `ACC_in[15:0]`).
- **Overflow Handling**: `hybrid_rca_cla_16bit` computes a 16-bit `Sum` (`mac_sum`) and leaves `.Cout()` unconnected in `vedic_mac_accelerator`; sums exceeding `65,535` (`0xFFFF`) wrap modulo $2^{16}$.
- **Multiplier Enable Flag**: `multiplier_enable` is driven by `u_fsm` as a control/observability output, while `vedic_8x8` itself is purely combinational and always evaluates `A_reg * B_reg`; `bypass_multiplier` selects the mux output.
