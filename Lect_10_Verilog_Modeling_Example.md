# Verilog Modeling Example

Behavioral vs. structural modeling in Verilog, shown by building a **16-to-1 multiplexer** through four levels of hierarchical refinement, from a one-line behavioral model down to gate level.

## Table of Contents

- [Modeling Styles](#modeling-styles)
- [Problem Statement](#problem-statement)
- [Version 1: Behavioral 16-to-1 MUX](#version-1-behavioral-16-to-1-mux)
- [Testbench](#testbench)
- [Version 2: 16-to-1 MUX from 4-to-1 MUXes](#version-2-16-to-1-mux-from-4-to-1-muxes)
- [Version 3: 4-to-1 MUX from 2-to-1 MUXes](#version-3-4-to-1-mux-from-2-to-1-muxes)
- [Version 4: Gate-Level 2-to-1 MUX](#version-4-gate-level-2-to-1-mux)
- [Points to Note](#points-to-note)

---

## Modeling Styles

```
                 Modeling
                    │
        ┌───────────┴───────────┐
        ▼                       ▼
   Behavioral              Structural
        │                       │
 How a system works      Hardware implementation
        │
 Starting point  ~~~~~~~~~~~~~~~~~~>  (refined into structure)
```

| Style | Describes | Typical use |
|-------|-----------|-------------|
| **Behavioral** | *What* the circuit does | Starting point of a design |
| **Structural** | *How* it is built from smaller blocks or gates | Hardware implementation |

**Example: carry out (Cy) using 4 NAND gates**

`Cy = ab + bc + ca` can be built entirely from NAND gates: three 2-input NANDs feed one 3-input NAND.

```
a ──┐
b ──┴─[NAND]──┐
b ──┐         │
c ──┴─[NAND]──┼──[3-input NAND]──► Cy
c ──┐         │
a ──┴─[NAND]──┘
```

```verilog
module carry_nand (a, b, c, cy);
  input  a, b, c;
  output cy;
  wire   n1, n2, n3;

  nand G1 (n1, a, b);
  nand G2 (n2, b, c);
  nand G3 (n3, c, a);
  nand G4 (cy, n1, n2, n3);
endmodule
```

---

## Problem Statement

Write the structural hierarchical description of a **16-to-1 multiplexer**:

1. Using pure behavioral modeling.
2. Structural modeling using a 4-to-1 multiplexer specified with a behavioral model.
3. Make structural modeling of the 4-to-1 MUX, using behavioral modeling of a 2-to-1 multiplexer.
4. Make structural gate-level modeling of the 2-to-1 multiplexer, to have a complete structural hierarchical description.

```
          ┌─────────┐
 in ──/16─►  16x1   ├──/1──► out
          │   MUX   │
          └────▲────┘
               │ /4
              sel
```

Number of select lines = log₂(number of input lines) = log₂(16) = **4**.

---

## Version 1: Behavioral 16-to-1 MUX

```verilog
module mux16to1 (in, sel, out);
  input  [15:0] in;
  input  [3:0]  sel;
  output        out;

  assign out = in[sel];   // behavior
endmodule
```

Selects one of the input bits depending on the value of `sel`.

---

## Testbench

```verilog
module muxtest;
  reg  [15:0] A;
  reg  [3:0]  S;
  wire        F;

  mux16to1 M (.in(A), .sel(S), .out(F));

  initial begin
    $dumpfile("mux16to1.vcd");
    $dumpvars(0, muxtest);
    $monitor($time, " A=%h, S=%h, F=%b", A, S, F);   // %h = hexadecimal

    #5 A = 16'h3f0a; S = 4'h0;
    #5 S = 4'h1;
    #5 S = 4'h6;
    #5 S = 4'hc;
    #5 $finish;
  end
endmodule
```

**Expected output**

| Time | A | S | F |
|:----:|:----:|:-:|:-:|
| 0 | xxxx | x | x |
| 5 | 3f0a | 0 | 0 |
| 10 | 3f0a | 1 | 1 |
| 15 | 3f0a | 6 | 0 |
| 20 | 3f0a | c | 1 |

**Why: bit pattern of `16'h3F0A`**

```
Hex:    3      F      0      A
Bits:  0011   1111   0000   1010
Index: 15-12  11-8   7-4    3-0
```

| S | Bit selected | F |
|:-:|:------------:|:-:|
| 0 | `in[0]` | 0 |
| 1 | `in[1]` | 1 |
| 6 | `in[6]` | 0 |
| c (12) | `in[12]` | 1 |

---

## Version 2: 16-to-1 MUX from 4-to-1 MUXes

Behavioral modeling of the 4-to-1 MUX, structural modeling of the 16-to-1 MUX.

```
 in[3:0]   ─►[ M0 ]─ t[0] ─┐
 in[7:4]   ─►[ M1 ]─ t[1] ─┤
 in[11:8]  ─►[ M2 ]─ t[2] ─┼─►[ M4 ]──► out
 in[15:12] ─►[ M3 ]─ t[3] ─┘     ▲
              ▲                  │
          sel[1:0]           sel[3:2]
```

- `sel[1:0]` picks one bit inside each group of four (M0–M3).
- `sel[3:2]` picks which group's result reaches the output (M4).

```verilog
module mux4to1 (in, sel, out);
  input  [3:0] in;
  input  [1:0] sel;
  output       out;

  assign out = in[sel];
endmodule
```

```verilog
module mux16to1 (in, sel, out);
  input  [15:0] in;
  input  [3:0]  sel;
  output        out;
  wire   [3:0]  t;

  mux4to1 M0 (in[3:0],   sel[1:0], t[0]);
  mux4to1 M1 (in[7:4],   sel[1:0], t[1]);
  mux4to1 M2 (in[11:8],  sel[1:0], t[2]);
  mux4to1 M3 (in[15:12], sel[1:0], t[3]);
  mux4to1 M4 (t,         sel[3:2], out);
endmodule
```

---

## Version 3: 4-to-1 MUX from 2-to-1 MUXes

Behavioral modeling of the 2-to-1 MUX, structural modeling of the 4-to-1 MUX.

```verilog
module mux2to1 (in, sel, out);
  input  [1:0] in;
  input        sel;
  output       out;

  assign out = in[sel];
endmodule
```

```verilog
module mux4to1 (in, sel, out);
  input  [3:0] in;
  input  [1:0] sel;
  output       out;
  wire   [1:0] t;

  mux2to1 M0 (in[1:0], sel[0], t[0]);
  mux2to1 M1 (in[3:2], sel[0], t[1]);
  mux2to1 M2 (t,       sel[1], out);
endmodule
```

---

## Version 4: Gate-Level 2-to-1 MUX

Structural modeling of the 2-to-1 MUX: `out = (in[0] & ~sel) | (in[1] & sel)`

```
          ┌─────────┐
 in[0] ──►│         │
          │  2x1    ├──► out
 in[1] ──►│  MUX    │
          └────▲────┘
              sel
```

```
 in[0] ─────────────┐
                    AND ── t2 ──┐
 sel ──[NOT]── t1 ──┘           │
                                OR ──► out
 in[1] ─────────────┐           │
                    AND ── t3 ──┘
 sel ───────────────┘
```

```verilog
module mux2to1 (in, sel, out);
  input  [1:0] in;
  input        sel;
  output       out;
  wire         t1, t2, t3;

  // Structure (how it is made)
  not G1 (t1, sel);
  and G2 (t2, in[0], t1);
  and G3 (t3, in[1], sel);
  or  G4 (out, t2, t3);
endmodule
```

---

## Points to Note

- The **same testbench** can be used for all the versions.
- The versions illustrate **hierarchical refinement** of a design: each step replaces a behavioral block with a structure built from smaller blocks.

```mermaid
graph TD
    A["mux16to1 (structural)"] --> B["4 x mux4to1 + 1 x mux4to1"]
    B --> C["mux4to1 (structural)"]
    C --> D["3 x mux2to1"]
    D --> E["mux2to1 (gate level)"]
    E --> F["not, and, and, or"]
```

> [!NOTE]
> Verilog gate primitives are lowercase: `not`, `and`, `or`, `nand`. Writing `NOT` or `AND` gives a compile error.

> [!TIP]
> Versions 1–4 reuse the module names `mux16to1`, `mux4to1` and `mux2to1`. Keep each version in its own folder or file set, because a simulator cannot compile two modules with the same name together. For the full gate-level design, compile Version 2's `mux16to1`, Version 3's `mux4to1` and Version 4's `mux2to1` together.
