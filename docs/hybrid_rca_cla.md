# Hybrid RCA–CLA 16-Bit Adder Architecture

## 1. Overview
The MAC accumulation stage uses a custom 16-bit **Hybrid Ripple Carry Adder – Carry Look-Ahead Adder** implemented in [hybrid_rca_cla_16bit.v](../rtl/adder/hybrid_rca_cla_16bit.v).

Rather than using four cascaded CLA blocks or a 16-bit pure RCA, the actual RTL partitions the 16-bit addition into:
- **Lower 8 bits `[7:0]`**: One 8-bit Ripple Carry Adder (`rca_8bit`).
- **Upper 8 bits `[15:8]`**: Two 4-bit Carry Look-Ahead Adders (`cla_4bit`), handling `[11:8]` and `[15:12]`.

---

## 2. Structural Architecture

```mermaid
flowchart LR
    subgraph LOWER["Lower 8 Bits [7:0]"]
        RCA["rca_lower: rca_8bit\n8x full_adder\nA[7:0], B[7:0], Cin"]
    end

    subgraph UPPER["Upper 8 Bits [15:8]"]
        CLA1["cla_upper_low: cla_4bit\nA[11:8], B[11:8]"]
        CLA2["cla_upper_high: cla_4bit\nA[15:12], B[15:12]"]
    end

    CIN["Cin"] --> RCA
    RCA -->|"Sum[7:0]"| OUT_L["Sum[7:0]"]
    RCA -->|"carry_lower"| CLA1
    CLA1 -->|"Sum[11:8]"| OUT_M["Sum[11:8]"]
    CLA1 -->|"carry_upper"| CLA2
    CLA2 -->|"Sum[15:12]"| OUT_H["Sum[15:12]"]
    CLA2 -->|"Cout"| COUT["Cout"]
```

---

## 3. Submodule Equations & Operation

### 3.1 Lower 8-Bit Ripple Carry Adder (`rca_8bit` + `full_adder`)
Implemented in [rca_8bit.v](../rtl/adder/rca_8bit.v) and [full_adder.v](../rtl/adder/full_adder.v) using a `generate` loop over `i = 0..7`:

$$\text{Sum}[i] = A[i] \oplus B[i] \oplus C[i]$$
$$C[i+1] = (A[i] \cdot B[i]) + (B[i] \cdot C[i]) + (A[i] \cdot C[i])$$

- `C[0] = Cin` (tied to `1'b0` in `vedic_mac_accelerator`).
- `carry_lower = C[8]` exits the RCA and feeds `cla_upper_low.Cin`.

### 3.2 Upper 8-Bit Carry Look-Ahead Blocks (`cla_4bit`)
Implemented in [cla_4bit.v](../rtl/adder/cla_4bit.v) for `[11:8]` (`cla_upper_low`) and `[15:12]` (`cla_upper_high`).

For each 4-bit slice ($k = 0,1,2,3$):
- **Propagate**: $P[k] = A[k] \oplus B[k]$
- **Generate**: $G[k] = A[k] \cdot B[k]$
- **Look-Ahead Carry Equations**:
  $$C[0] = C_{\text{in}}$$
  $$C[1] = G[0] + P[0] C[0]$$
  $$C[2] = G[1] + P[1] G[0] + P[1] P[0] C[0]$$
  $$C[3] = G[2] + P[2] G[1] + P[2] P[1] G[0] + P[2] P[1] P[0] C[0]$$
  $$C[4] = G[3] + P[3] G[2] + P[3] P[2] G[1] + P[3] P[2] P[1] G[0] + P[3] P[2] P[1] P[0] C[0]$$
- **Sum & Carry-Out**:
  $$\text{Sum}[k] = P[k] \oplus C[k], \quad C_{\text{out}} = C[4]$$

In `hybrid_rca_cla_16bit`:
1. `cla_upper_low` receives `Cin = carry_lower` and produces `Sum[11:8]` and `carry_upper`.
2. `cla_upper_high` receives `Cin = carry_upper` and produces `Sum[15:12]` and final `Cout`.

---

## 4. Design Rationale & Trade-Offs
- **Why Hybrid RCA–CLA?**
  - A pure 16-bit RCA has compact combinational structure (16 full adders) but requires carries to ripple serially through all 16 stages.
  - A pure 16-bit CLA (like the uninstantiated [cla_16bit.v](../rtl/adder/cla_16bit.v)) replicates look-ahead carry logic across all four 4-bit nibbles.
  - The hybrid topology uses a compact 8-bit RCA for the lower byte and accelerates upper-byte carry resolution (`[15:8]`) with two 4-bit CLA blocks once `carry_lower` arrives.
- **Timing Note**: No comparative post-implementation timing or power benchmarks between `hybrid_rca_cla_16bit`, `cla_16bit`, and a 16-bit RCA exist in the project reports; therefore, quantitative speed/area deltas are not claimed here.
