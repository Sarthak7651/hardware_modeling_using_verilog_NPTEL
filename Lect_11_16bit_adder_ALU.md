# 16-bit Adder with Status Flags (ALU) in Verilog

A 16-bit adder that also generates status flags, refined in three versions from a purely behavioral model down to a gate-level ripple carry adder, followed by the theory of the carry look-ahead adder (CLA).

## Table of Contents

- [Status Flags](#status-flags)
- [Version 1: Behavioral 16-bit Adder](#version-1-behavioral-16-bit-adder)
- [Testbench](#testbench)
- [16-bit Adder Architecture](#16-bit-adder-architecture)
- [Version 2: Structural 16-bit Adder from 4-bit Blocks](#version-2-structural-16-bit-adder-from-4-bit-blocks)
- [Version 3: 4-bit Ripple Carry Adder from Full Adders](#version-3-4-bit-ripple-carry-adder-from-full-adders)
- [Gate-Level Full Adder](#gate-level-full-adder)
- [Carry Look-Ahead Adder](#carry-look-ahead-adder)

---

## Status Flags

| Flag | Meaning |
|------|---------|
| **Sign** | Whether the sum is negative or positive (MSB of the sum) |
| **Zero** | Whether the sum is zero |
| **Carry** | Whether there is a carry out of the last stage |
| **Parity** | Whether the number of 1s in the sum is even or odd |
| **Overflow** | Whether the signed sum cannot fit in 16 bits |

```
     X         Y
     │         │
   ┌─▼─────────▼─┐
    \    ALU    /     (Addition)
     \_________/
          │
          ▼
          Z   ──► sign, zero, carry, parity, overflow
```

### Overflow condition

Overflow happens when the sign of the result is wrong:

- positive + positive = negative
- negative + negative = positive

```
        15
  X   [ 1 | 0 ... ]
  Y   [ 1 | 0 ... ]
  Z   [ 0 | 1 ... ]   ← two negatives gave a positive → overflow
```

```
overflow = X[15]·Y[15]·Z[15]'  +  X[15]'·Y[15]'·Z[15]
```

---

## Version 1: Behavioral 16-bit Adder

```verilog
module ALU (X, Y, Z, sign, zero, carry, parity, overflow);
  input  [15:0] X, Y;
  output [15:0] Z;
  output        sign, zero, carry, parity, overflow;

  assign {carry, Z} = X + Y;     // 16-bit addition

  assign sign     = Z[15];
  assign zero     = ~|Z;         // reduction NOR: 1 when all bits of Z are 0
  assign parity   = ~^Z;         // reduction XNOR: 1 when number of 1s is even
  assign overflow = (X[15] & Y[15] & ~Z[15]) | (~X[15] & ~Y[15] & Z[15]);
endmodule
```

---

## Testbench

```verilog
module alutest;
  reg  [15:0] X, Y;
  wire [15:0] Z;
  wire        S, ZR, CY, P, V;

  ALU DUT (X, Y, Z, S, ZR, CY, P, V);

  initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, alutest);
    $monitor($time, " X=%h, Y=%h, Z=%h, S=%b, ZR=%b, CY=%b, P=%b, V=%b",
             X, Y, Z, S, ZR, CY, P, V);

    #5 X = 16'h8fff; Y = 16'h8000;
    #5 X = 16'hfffe; Y = 16'h0002;
    #5 X = 16'haaaa; Y = 16'h5555;
    #5 $finish;
  end
endmodule
```

**Expected output**

| Time | X | Y | Z | S | ZR | CY | P | V |
|:----:|:----:|:----:|:----:|:-:|:--:|:--:|:-:|:-:|
| 0 | xxxx | xxxx | xxxx | x | x | x | x | x |
| 5 | 8fff | 8000 | 0fff | 0 | 0 | 1 | 1 | 1 |
| 10 | fffe | 0002 | 0000 | 0 | 1 | 1 | 1 | 0 |
| 15 | aaaa | 5555 | ffff | 1 | 0 | 0 | 1 | 0 |

**Why**

- `8fff + 8000 = 1_0fff` → carry out, and two negatives gave a positive, so **V = 1**. `0fff` has 12 ones (even), so **P = 1**.
- `fffe + 0002 = 1_0000` → Z is zero, carry out. Signs of X and Y differ, so no overflow.
- `aaaa + 5555 = ffff` → MSB is 1 (negative), 16 ones (even), no carry.

---

## 16-bit Adder Architecture

Four 4-bit adder blocks connected with a ripple carry between blocks:

```
        ↓↓              ↓↓              ↓↓              ↓↓
     ┌───────┐  c[3] ┌───────┐  c[2] ┌───────┐  c[1] ┌───────┐
 ◄───┤ 4-bit │◄──────┤ 4-bit │◄──────┤ 4-bit │◄──────┤ 4-bit │◄── 0
carry└───┬───┘       └───┬───┘       └───┬───┘       └───┬───┘
         ↓               ↓               ↓               ↓
     Z[15:12]         Z[11:8]          Z[7:4]          Z[3:0]
```

Each 4-bit block can be built as a **4-bit ripple carry adder**, or replaced by a **carry look-ahead adder** for speed:

```
       ↓↓       ↓↓       ↓↓       ↓↓
 ◄──[ FA ]◄──[ FA ]◄──[ FA ]◄──[ FA ]◄── cin
 cout  ↓        ↓        ↓        ↓
```

---

## Version 2: Structural 16-bit Adder from 4-bit Blocks

Structural description of the 16-bit adder using 4-bit adder blocks, with ripple carry between blocks.

```verilog
module ALU (X, Y, Z, sign, zero, carry, parity, overflow);
  input  [15:0] X, Y;
  output [15:0] Z;
  output        sign, zero, carry, parity, overflow;
  wire   [3:1]  c;

  assign sign     = Z[15];
  assign zero     = ~|Z;
  assign parity   = ~^Z;
  assign overflow = (X[15] & Y[15] & ~Z[15]) | (~X[15] & ~Y[15] & Z[15]);

  adder4 A0 (Z[3:0],   c[1],  X[3:0],   Y[3:0],   1'b0);
  adder4 A1 (Z[7:4],   c[2],  X[7:4],   Y[7:4],   c[1]);
  adder4 A2 (Z[11:8],  c[3],  X[11:8],  Y[11:8],  c[2]);
  adder4 A3 (Z[15:12], carry, X[15:12], Y[15:12], c[3]);
endmodule
```

**Behavioral description of the 4-bit adder**

```verilog
module adder4 (S, cout, A, B, cin);
  input  [3:0] A, B;
  input        cin;
  output [3:0] S;
  output       cout;

  assign {cout, S} = A + B + cin;   // behavioral modeling
endmodule
```

---

## Version 3: 4-bit Ripple Carry Adder from Full Adders

Structural modeling of the ripple carry adder.

```verilog
module adder4 (S, cout, A, B, cin);
  input  [3:0] A, B;
  input        cin;
  output [3:0] S;
  output       cout;
  wire         c1, c2, c3;

  fulladder FA0 (S[0], c1,   A[0], B[0], cin);
  fulladder FA1 (S[1], c2,   A[1], B[1], c1);
  fulladder FA2 (S[2], c3,   A[2], B[2], c2);
  fulladder FA3 (S[3], cout, A[3], B[3], c3);
endmodule
```

---

## Gate-Level Full Adder

```verilog
module fulladder (s, cout, a, b, c);
  input  a, b, c;
  output s, cout;
  wire   s1, c1, c2;

  xor G1 (s1, a, b),
      G2 (s, s1, c),
      G3 (cout, c2, c1);
  and G4 (c1, a, b),
      G5 (c2, s1, c);
endmodule
```

```
 a ──┬──[ XOR G1 ]── s1 ──┬──[ XOR G2 ]──────────────► s
 b ──┼──┬─┘               │      │
     │  │                 └──[ AND G5 ]── c2 ──┐
     └──┴──[ AND G4 ]── c1 ───────────┐        │
 c ──────────────────────────┘        └──[ XOR G3 ]──► cout
```

- `s = a ⊕ b ⊕ c`
- `cout = a·b + (a ⊕ b)·c`

> [!NOTE]
> `G3` can be an `xor` or an `or` gate. `c1 = a·b` and `c2 = (a⊕b)·c` can never both be 1, so XOR and OR give the same result. OR is the more common choice.

---

## Carry Look-Ahead Adder

### Why

- The propagation delay of an n-bit **ripple carry adder (RCA)** is proportional to **n**,
  because the carry ripples sequentially from one stage to the next.
- One way to speed up the addition:
  - Generate the carry signals for all stages **in parallel**.
  - Time complexity reduces from **O(n)** to **O(1)** (constant number of gate levels).
  - Hardware complexity increases rapidly with **n**.

> [!NOTE]
> In practice, large gates with many inputs are slow, so wide CLAs are built hierarchically (for example, 4-bit CLA blocks). The delay of such designs grows as O(log n).

### Generate and Propagate

```
      ┌──────┐
 Ai ─►│      ├──► Si
 Bi ─►│  FA  │
 ci ─►│      ├──► ci+1
      └──────┘
```

Consider the i-th stage in the addition process. Define the **carry generate** and **carry propagate** functions:

```
gi = Ai · Bi
pi = Ai ⊕ Bi
```

- `gi = 1`: a carry is **generated** in stage i, independent of the other stages.
- `pi = 1`: an input carry `ci` will be **propagated** to the output carry `ci+1`.

```
ci+1 = gi + pi · ci
```

### Carry equations

Expanding the recurrence removes the dependency on the previous stage's carry:

```
c1 = g0 + p0·c0

c2 = g1 + p1·c1
   = g1 + p1·(g0 + p0·c0)
   = g1 + p1·g0 + p1·p0·c0

c3 = g2 + p2·c2
   = g2 + p2·g1 + p2·p1·g0 + p2·p1·p0·c0

c4 = g3 + p3·g2 + p3·p2·g1 + p3·p2·p1·g0 + p3·p2·p1·p0·c0
```

Every carry depends only on the inputs (`g`, `p`) and `c0`, so all carries can be computed at the same time.

### 4-bit CLA in Verilog

```verilog
module cla4 (S, cout, A, B, cin);
  input  [3:0] A, B;
  input        cin;
  output [3:0] S;
  output       cout;

  wire [3:0] g = A & B;   // generate
  wire [3:0] p = A ^ B;   // propagate
  wire [4:0] c;

  assign c[0] = cin;
  assign c[1] = g[0] | (p[0] & c[0]);
  assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0]);
  assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0])
                     | (p[2] & p[1] & p[0] & c[0]);
  assign c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1])
                     | (p[3] & p[2] & p[1] & g[0])
                     | (p[3] & p[2] & p[1] & p[0] & c[0]);

  assign S    = p ^ c[3:0];
  assign cout = c[4];
endmodule
```

`cla4` has the same ports as `adder4`, so it can directly replace the 4-bit blocks in Version 2.
