# Verilog Description Style

The two main ways to describe hardware in Verilog, with a focus on the **data flow style** (`assign`): what hardware it generates, and how it can even model sequential elements like latches.

## Table of Contents

- [Description Styles](#description-styles)
- [Data Flow Style: Continuous Assignment](#data-flow-style-continuous-assignment)
- [Points to Note](#points-to-note)
- [Variable Index on RHS: Multiplexer](#variable-index-on-rhs-multiplexer)
- [Conditional Operator: 2-to-1 MUX](#conditional-operator-2-to-1-mux)
- [Variable Index on LHS: Decoder](#variable-index-on-lhs-decoder)
- [Sequential Elements with `assign`](#sequential-elements-with-assign)
  - [Level-Sensitive D Latch](#level-sensitive-d-latch)
  - [SR Latch](#sr-latch)
- [Summary: What Hardware Gets Generated](#summary-what-hardware-gets-generated)

---

## Description Styles

| Style | Assignment type | How |
|-------|-----------------|-----|
| **1. Data flow** | Continuous assignment | Using the `assign` statement |
| **2. Behavioral** | Procedural assignment: blocking (`=`) and non-blocking (`<=`) | Using procedural statements, similar to a program in a high-level language |

---

## Data Flow Style: Continuous Assignment

- Identified by the keyword **`assign`**.
- Forms a **static binding** between:
  - the **net** being assigned on the left-hand side (LHS), and
  - the **expression** on the right-hand side (RHS), which may contain both **net** and **register** type variables.
- The assignment is **continuously active**.
  - Almost exclusively used to model **combinational circuits**.
  - It can also model some **sequential circuit elements** (see below).

```verilog
assign a    = b + c;
assign sign = Z[15];
```

```
   ┌───┐   ┌───┐
   │ b │   │ c │
   └─┬─┘   └─┬─┘
     └──┐ ┌──┘
      ┌─▼─▼─┐
      │  +  │
      └──┬──┘
         ▼
         a
```

- `a` is **not a reg**, it is a **net**.
- `a` changes as soon as `b` or `c` changes, after the delay of the adder.

---

## Points to Note

- A Verilog module can contain **any number** of `assign` statements.
- Typically, the `assign` statements are followed by procedural descriptions.
- The `assign` statement can also be used to model behavioral descriptions.
- The following examples show various uses of `assign` to model **combinational** and also **sequential** logic blocks.

**General module structure**

```verilog
module <name> (<ports>);
  // signal declarations
  // assign statements
  // ...
endmodule
```

---

## Variable Index on RHS: Multiplexer

```verilog
module generate_mux (data, select, out);
  input  [15:0] data;
  input  [3:0]  select;
  output        out;

  assign out = data[select];   // non-constant index on RHS → MUX
endmodule
```

- Whenever there is an **array reference on the RHS with a variable index**, the synthesis tool generates a **multiplexer**.
- If the index is a **constant**, just a **wire** is generated.

```verilog
assign out = data[2];   // no MUX generated, just wiring
```

---

## Conditional Operator: 2-to-1 MUX

```verilog
module generate_set_of_mux (a, b, f, sel);
  input  [0:3] a, b;   // two 4-bit vectors
  input        sel;    // one-bit select
  output [0:3] f;      // 4-bit vector output

  assign f = sel ? a : b;   // if sel is 1, f = a; else f = b
endmodule
```

```
 a[0] ─►┌───┐
 b[0] ─►│MUX├─► f[0]
        └─▲─┘
 a[1] ─►┌───┐
 b[1] ─►│MUX├─► f[1]
        └─▲─┘
 a[2] ─►┌───┐
 b[2] ─►│MUX├─► f[2]
        └─▲─┘
 a[3] ─►┌───┐
 b[3] ─►│MUX├─► f[3]
        └─▲─┘
         sel (shared)
```

- Whenever a **conditional** (`? :`) is encountered on the RHS of an expression, a **2-to-1 MUX** is generated.
- In this example, `a`, `b` and `f` are vectors, so an **array of 2-to-1 MUXes** is generated, one per bit.

### What hardware does this generate?

```verilog
assign f = (a == 0) ? (c + d) : (c - d);
```

```
 c ─►┌───┐  16
 d ─►│ + ├──/──►┌───────┐
     └───┘      │  2x1  │ 16
 c ─►┌───┐  16  │  MUX  ├──/──► f
 d ─►│ - ├──/──►│       │
     └───┘      └───▲───┘
                    │
              a ──►[ == ]◄── 0
                comparator
```

- One **adder** and one **subtractor**, both always active.
- One **comparator** that checks `a == 0` and drives the select line.
- A 16-bit 2-to-1 MUX, i.e. **16 (2:1) MUXes**, one per bit.

---

## Variable Index on LHS: Decoder

```verilog
module generate_decoder (out, in, select);
  input        in;
  input  [0:1] select;
  output [0:3] out;

  assign out[select] = in;   // non-constant index on LHS → decoder
endmodule
```

```
          ┌──────────┐
          │        ─►├─► out[0]
 in ─────►│ ─ ─ ─  ─►├─► out[1]
          │        ─►├─► out[2]
          │        ─►├─► out[3]
          └────▲─────┘
             select
```

- A **variable index on the LHS** generates a **decoder**: `in` is routed to the output selected by `select`.
- A **constant index on the LHS** does **not** generate a decoder.
  - Example: `assign out[5] = in;` (for an output wide enough) simply generates a **wire connection**.
- Rule of thumb: whenever the synthesis tool detects a **variable index on the LHS**, a decoder is generated.

> [!WARNING]
> The Verilog standard only allows a **constant** bit-select on the LHS of a continuous `assign`, so most simulators and synthesis tools reject `assign out[select] = in;`. A legal equivalent that builds the same decoder:
>
> ```verilog
> assign out = {in, 3'b000} >> select;   // out[select] = in, all other bits 0
> ```
>
> A variable LHS index is allowed inside an `always` block (procedural code).

---

## Sequential Elements with `assign`

### Level-Sensitive D Latch

```verilog
module level_sensitive_latch (D, Q, En);
  input  D, En;
  output Q;

  assign Q = En ? D : Q;
endmodule
```

- An example of describing a **sequential logic element** using `assign`.
- If enable is true, `D` goes to `Q`; otherwise `Q` keeps its previous value.

| En | D | Q |
|:--:|:-:|:-:|
| 0 | x | Q(n-1) (previous value of Q) |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

This generates a **D-type latch**.

> [!NOTE]
> `Q` feeding back into its own expression is a **combinational loop**. Synthesis tools infer a latch but usually warn about it. In real RTL, latches are normally written in an `always` block, and only when actually intended.

### SR Latch

Built from two cross-coupled NAND gates:

```
 R ────┐
       NAND ──┬──────► Q
   ┌───┘      │
   │     ╲   ╱
   │      ╲ ╱
   │       ╳
   │      ╱ ╲
   │     ╱   ╲
   └───┐      │
       NAND ──┴──────► Q̄
 S ────┘
```

| S | R | Q(n+1) |
|:-:|:-:|:------:|
| 1 | 1 | Q(n-1): hold previous value |
| 0 | 1 | 0 |
| 1 | 0 | 1 |
| 0 | 0 | xx: invalid (don't care) |

```verilog
module SR_latch (Q, Qbar, S, R);
  input  S, R;
  output Q, Qbar;

  assign Q    = ~(R & Qbar);
  assign Qbar = ~(S & Q);
endmodule
```

**Testbench**

```verilog
module latchtest;
  reg  S, R;
  wire Q, Qbar;

  SR_latch LAT (Q, Qbar, S, R);

  initial begin
    $monitor($time, " S=%b R=%b Q=%b Qbar=%b", S, R, Q, Qbar);

       S = 1'b0; R = 1'b1;
    #5 S = 1'b1; R = 1'b1;
    #5 S = 1'b1; R = 1'b0;
    #5 S = 1'b1; R = 1'b1;
    #5 S = 1'b0; R = 1'b0;
    #5 S = 1'b1; R = 1'b1;
  end
endmodule
```

**Simulation output**

| Time | S | R | Q | Q̄ | Note |
|:----:|:-:|:-:|:-:|:-:|------|
| 0 | 0 | 1 | 0 | 1 | |
| 5 | 1 | 1 | 0 | 1 | Hold |
| 10 | 1 | 0 | 1 | 0 | |
| 15 | 1 | 1 | 1 | 0 | Hold |
| 20 | 0 | 0 | 1 | 1 | **Invalid**: Q and Q̄ are equal |
| 25 | 1 | 1 | — | — | **Simulator hangs** (race condition) |

**Why the simulator hangs**

1. At time 20, `S = R = 0` forces both NAND outputs to 1. This is the invalid state.
2. At time 25, both inputs go to 1 **at the same instant**. Each NAND now depends on the other's output, which is 1, so both outputs flip to 0.
3. With both outputs 0, each NAND outputs 1 again, then 0 again, and so on.
4. The `assign` statements have **zero delay**, so this oscillation happens forever at the same simulation time, and simulation never moves forward.

> [!TIP]
> Adding a small delay to one gate, for example `assign #1 Q = ~(R & Qbar);`, breaks the tie, so the latch settles into one stable state. In real hardware, slightly different gate delays decide the final state, which is why that state is unpredictable.

---

## Summary: What Hardware Gets Generated

| Code pattern | Hardware |
|--------------|----------|
| `assign out = data[select];` (variable index on RHS) | Multiplexer |
| `assign out = data[2];` (constant index on RHS) | Wire |
| `assign f = sel ? a : b;` (conditional on RHS) | 2-to-1 MUX (one per bit for vectors) |
| `out[select] = in` (variable index on LHS) | Decoder |
| `assign out[5] = in;` (constant index on LHS) | Wire |
| `assign Q = En ? D : Q;` (output fed back to itself) | Latch |
