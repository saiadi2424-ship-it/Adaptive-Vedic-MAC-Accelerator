# Adaptive Control FSM

## 1. Purpose & Operating Modes
The `adaptive_control_fsm` module ([adaptive_control_fsm.v](../rtl/control/adaptive_control_fsm.v)) inspects the latched 8-bit operands (`A_latched`, `B_latched`) to classify each MAC operation into one of three modes:

| Condition (`A_latched`, `B_latched`) | `operation_mode` | Mode Name | `bypass_multiplier` | `multiplier_enable` | `selected_product` in `vedic_mac_accelerator` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `(A_latched == 8'd0) \|\| (B_latched == 8'd0)` | `2'b00` | **ZERO** | `1` (in `EXECUTE`/`DONE`) | `0` | `16'd0` |
| `(A_latched == 8'd1) \|\| (B_latched == 8'd1)` *(and neither is 0)* | `2'b01` | **ONE** | `1` (in `EXECUTE`/`DONE`) | `0` | `{8'd0, B_reg}` if `A==1`, `{8'd0, A_reg}` if `B==1` |
| Otherwise | `2'b10` | **NORMAL** | `0` | `1` (in `EXECUTE`/`DONE`) | `vedic_product` (`vedic_8x8` output) |

Note the priority order in the `if / else if / else` chain: `special_zero` has higher priority than `special_one` (for example, `0 × 1` resolves to `ZERO` mode).

---

## 2. Conceptual Diagram vs. Actual RTL State Diagram

### Conceptual Architecture Diagram (from Project Presentation)
![Proposed Adaptive Control FSM Diagram](../images/architecture/adaptive_control_fsm_diagram.png)

> [!NOTE]
> The conceptual diagram above illustrates 4 conceptual stages (`IDLE`, `ANALYZE`, `MULTIPLY`, `ACCUMULATE`, `DONE`) and 4-way mux encoding (`00, 01, 10, 11`). In the **actual implemented Verilog** ([adaptive_control_fsm.v](../rtl/control/adaptive_control_fsm.v)), `ANALYZE`, `MULTIPLY`, and `ACCUMULATE` are consolidated into a single 1-cycle `EXECUTE` state, and `operation_mode[1:0]` uses 3 encodings (`2'b00` ZERO, `2'b01` ONE, `2'b10` NORMAL), while `vedic_mac_accelerator` selects `Product = B` vs `Product = A` inside its `bypass_multiplier` branch.

### Actual Implemented Verilog FSM
```mermaid
stateDiagram-v2
    [*] --> IDLE : reset = 1
    IDLE --> IDLE : start = 0\n(busy=0, done=0,\nacc_en=0, mult_en=0,\nbypass=0, mode=00)
    IDLE --> EXECUTE : start = 1
    EXECUTE --> DONE : Unconditional (1 cycle)\n(busy=1, done=0, acc_en=1,\nZERO: mode=00, bypass=1, mult_en=0;\nONE: mode=01, bypass=1, mult_en=0;\nNORMAL: mode=10, bypass=0, mult_en=1)
    DONE --> IDLE : Unconditional (1 cycle)\n(busy=0, done=1, acc_en=0,\nmode & bypass/mult_en held for 1 cycle)
```

*(Vivado synthesis encodes `state_reg` using one-hot encoding: `IDLE = 3'b001`, `EXECUTE = 3'b010`, `DONE = 3'b100`, as reported in `vedic_mac_axi_synth_runme.log`.)*

---

## 3. State & Output Truth Table

| `state` | `busy` | `done` | `accumulator_enable` | `operation_mode` | `bypass_multiplier` | `multiplier_enable` | Next State |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `IDLE` (`2'b00`) | `0` | `0` | `0` | `2'b00` | `0` | `0` | `EXECUTE` if `start`, else `IDLE` |
| `EXECUTE` (`2'b01`) | `1` | `0` | `1` | `2'b00` / `2'b01` / `2'b10` | `1` (Z/O), `0` (N) | `0` (Z/O), `1` (N) | `DONE` |
| `DONE` (`2'b10`) | `0` | `1` | `0` | `2'b00` / `2'b01` / `2'b10` | `1` (Z/O), `0` (N) | `0` (Z/O), `1` (N) | `IDLE` |

---

## 4. Implementation Caveats Observed in RTL
1. **Unlatched `operation_mode` in `IDLE`**: Because `operation_mode` defaults to `2'b00` inside `always @(*)` when `state == IDLE` and `DONE` lasts only 1 clock cycle (`50 MHz` = 20 ns), the AXI register `0x1C` (`OPERATION`) returns `2'b00` once the FSM transitions back to `IDLE`. Software (`main.c`) therefore infers `ZERO`/`ONE`/`NORMAL` from `A` and `B`.
2. **Bypass Scope**: `bypass_multiplier` switches the output multiplexer (`selected_product`) in `vedic_mac_accelerator` rather than gating the combinational `vedic_8x8` inputs.
3. **Accumulator Enable in `ZERO` Mode**: `accumulator_enable` is `1` during `EXECUTE` even in `ZERO` mode, computing `0 + acc_reg` through `hybrid_rca_cla_16bit` and writing `acc_reg` back unchanged (`tb_adaptive_control_fsm.v` reflects an earlier revision where `accumulator_enable` differed).
