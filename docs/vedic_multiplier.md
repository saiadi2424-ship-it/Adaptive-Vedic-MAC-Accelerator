# Hierarchical Vedic Multiplier Architecture

## 1. Mathematical Basis: Urdhva Tiryakbhyam Sutra
The multiplier implements **Urdhva Tiryakbhyam** (*Vertically and Crosswise*), an ancient Vedic multiplication algorithm that generates partial products concurrently and composes larger multipliers recursively from smaller blocks.

![Urdhva Tiryakbhyam Algorithm](../images/architecture/urdhva_tiryakbhyam_algorithm.png)

For two 2-bit unsigned numbers $A = a_1 a_0$ and $B = b_1 b_0$:
- **Vertical (LSB)**: $p_0 = a_0 \cdot b_0$
- **Crosswise**: $s_1 = (a_1 \cdot b_0) \oplus (a_0 \cdot b_1)$, carry $c_1 = (a_1 \cdot b_0) \cdot (a_0 \cdot b_1)$
- **Vertical (MSB)**: $p_2 = (a_1 \cdot b_1) \oplus c_1$, carry $c_2 = (a_1 \cdot b_1) \cdot c_1$
- **4-bit Product**: $P[3:0] = \{c_2, p_2, s_1, p_0\}$

---

## 2. Multiplier Hierarchy

![8x8 Vedic Multiplier Block Diagram](../images/architecture/vedic_8x8_block_diagram.png)

```mermaid
flowchart TD
    V8["vedic_8x8 (8x8 -> 16-bit P)"]
    V4_0["u0: vedic_4x4\nA[3:0] x B[3:0] -> p0[7:0]"]
    V4_1["u1: vedic_4x4\nA[7:4] x B[3:0] -> p1[7:0]"]
    V4_2["u2: vedic_4x4\nA[3:0] x B[7:4] -> p2[7:0]"]
    V4_3["u3: vedic_4x4\nA[7:4] x B[7:4] -> p3[7:0]"]
    COMB8["Shift & Add\nP = p0 + ((p1 + p2) << 4) + (p3 << 8)"]

    V8 --> V4_0
    V8 --> V4_1
    V8 --> V4_2
    V8 --> V4_3
    V4_0 --> COMB8
    V4_1 --> COMB8
    V4_2 --> COMB8
    V4_3 --> COMB8

    V4_0 -.->|"Each vedic_4x4 instantiates 4x"| V2["vedic_2x2 (4x4 = 16 instances total)"]
```

---

## 3. RTL Module Breakdown

### 3.1 `vedic_2x2` ([vedic_2x2.v](../rtl/multiplier/vedic_2x2.v))
- **Inputs**: `A[1:0]`, `B[1:0]`
- **Output**: `P[3:0]`
- **Gate-Level Equations (Exact RTL)**:
  ```verilog
  assign p0     = A[0] & B[0];
  assign x1     = A[1] & B[0];
  assign x2     = A[0] & B[1];
  assign sum1   = x1 ^ x2;
  assign carry1 = x1 & x2;
  assign p2     = (A[1] & B[1]) ^ carry1;
  assign carry2 = (A[1] & B[1]) & carry1;
  assign P      = {carry2, p2, sum1, p0};
  ```
- Consists purely of AND/XOR gates (two half-adder stages).

### 3.2 `vedic_4x4` ([vedic_4x4.v](../rtl/multiplier/vedic_4x4.v))
- **Inputs**: `A[3:0]`, `B[3:0]`
- **Output**: `P[7:0]`
- **Partial Products** (`[3:0]` each):
  - `u0`: `A[1:0] × B[1:0]` → `p0`
  - `u1`: `A[3:2] × B[1:0]` → `p1`
  - `u2`: `A[1:0] × B[3:2]` → `p2`
  - `u3`: `A[3:2] × B[3:2]` → `p3`
- **Partial Product Alignment**:
  ```verilog
  assign P = p0 + ((p1 + p2) << 2) + (p3 << 4);
  ```
- Total sub-blocks: $4 \times \text{vedic\_2x2}$.

### 3.3 `vedic_8x8` ([vedic_8x8.v](../rtl/multiplier/vedic_8x8.v))
- **Inputs**: `A[7:0]`, `B[7:0]`
- **Output**: `P[15:0]`
- **Partial Products** (`[7:0]` each):
  - `u0`: `A[3:0] × B[3:0]` → `p0` (weight $2^0$)
  - `u1`: `A[7:4] × B[3:0]` → `p1` (weight $2^4$)
  - `u2`: `A[3:0] × B[7:4]` → `p2` (weight $2^4$)
  - `u3`: `A[7:4] × B[7:4]` → `p3` (weight $2^8$)
- **Partial Product Alignment**:
  ```verilog
  assign P = p0 + ((p1 + p2) << 4) + (p3 << 8);
  ```
- Total leaf blocks: $4 \times \text{vedic\_4x4} = 16 \times \text{vedic\_2x2}$.

---

## 4. Implementation Characteristics
- Synthesized purely into FPGA LUTs and `CARRY4` fast carry chains (**0 DSP48E1 slices** used, confirmed by `vedic_mac_axi_utilization_synth.rpt`).
- Purely combinational (`0` pipeline registers inside `vedic_8x8`), completing within the 1-cycle `EXECUTE` window of `vedic_mac_accelerator` at `50 MHz`.
