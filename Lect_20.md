# Verilog User Defined Primitives (UDP) (Lecture 20)

User defined primitives let you create custom Verilog primitives using **lookup tables**. This note covers the rules, combinational UDPs (full adder, AND, OR, 4-to-1 MUX), and sequential UDPs (D latch, T flip-flop, ripple counter, JK flip-flop).

## Table of Contents

- [What is a UDP?](#what-is-a-udp)
- [Table Entry Format](#table-entry-format)
- [Rules](#rules)
- [Guidelines](#guidelines)
- [Table Symbols](#table-symbols)
- [Combinational UDPs](#combinational-udps)
  - [Full adder sum](#full-adder-sum)
  - [Full adder carry (using don't cares)](#full-adder-carry-using-dont-cares)
  - [Instantiating UDPs](#instantiating-udps)
  - [4-input AND](#4-input-and)
  - [4-input OR](#4-input-or)
  - [4-to-1 MUX](#4-to-1-mux)
- [Sequential UDPs](#sequential-udps)
  - [Level-sensitive D latch](#level-sensitive-d-latch)
  - [T flip-flop](#t-flip-flop)
  - [Ripple counter](#ripple-counter)
  - [Negative-edge JK flip-flop](#negative-edge-jk-flip-flop)

---

## What is a UDP?

- UDPs are used to define **custom Verilog primitives** by the use of **lookup tables**.
- They can specify:
  - **Truth table** for combinational functions.
  - **State table** for sequential functions.
  - Don't cares, rising and falling edges, and so on.

---

## Table Entry Format

**Combinational function** (truth table entries):

```
<input1> <input2> ... <inputN> : <output>;
```

**Sequential function** (state table entries):

```
<input1> <input2> ... <inputN> : <present_state> : <next_state>;
```

---

## Rules

1. **Input terminals** to a UDP can only be **scalar** variables.
   - Multiple input terminals can be used.
   - The input terminals are declared as `input`.
   - Input entries in the table **must be in the same order** as the `input` terminal list.
2. **Only one scalar output** terminal must be used.
   - The output terminal must appear at the **beginning** of the terminal list.
   - For a **combinational** UDP, the output terminal is declared as `output`.
   - For a **sequential** UDP, the output terminal is declared as `output reg`.
3. For a sequential UDP, the **state can be initialized** with an `initial` statement.
   - This is **optional**.

---

## Guidelines

1. UDPs model **functionality only**.
   - They do not model timing or process technology.
2. A functional block can be modeled as a UDP **only if it has exactly one output**.
   - If a block has more than one output, it has to be modeled as a **module**.
   - As an alternative, **multiple UDPs** can be used, one per output.
3. Inside the simulator, a UDP is typically implemented as a **lookup table in memory**.
4. The UDP state tables should be specified **as completely as possible**.
   - For unspecified cases, the output is set to **`x`**.

---

## Table Symbols

| Symbol | Meaning |
|:------:|---------|
| `?` | Don't care (any of 0, 1, x). **Cannot be used in the output field.** |
| `-` | No change. Used **only in the output** field. |
| `r` | Rising edge, same as `(01)` |
| `f` | Falling edge, same as `(10)` |
| `*` | Any value change in the signal |
| `(10)` | Transition from 1 to 0 (written explicitly) |
| `(01)` | Transition from 0 to 1 |
| `(0?)` | Transition from 0 to any value |

---

## Combinational UDPs

### Full adder sum

```verilog
// FA sum generation using UDP
primitive udp_sum (sum, a, b, c);
  output sum;               // output first
  input  a, b, c;

  table
  //  a  b  c  :  sum
      0  0  0  :  0;
      0  0  1  :  1;
      0  1  0  :  1;
      0  1  1  :  0;
      1  0  0  :  1;
      1  0  1  :  0;
      1  1  0  :  0;
      1  1  1  :  1;
  endtable
endprimitive
```

### Full adder carry (using don't cares)

```verilog
// FA carry generation using don't care (?)
primitive udp_cy (cout, a, b, c);
  output cout;
  input  a, b, c;

  table
  //  a  b  c  :  cout
      0  0  ?  :  0;
      0  ?  0  :  0;
      ?  0  0  :  0;
      1  1  ?  :  1;
      1  ?  1  :  1;
      ?  1  1  :  1;
  endtable
endprimitive
```

Six rows with `?` cover all eight input combinations: whenever **two inputs are 0** the carry is 0, and whenever **two inputs are 1** the carry is 1.

### Instantiating UDPs

```verilog
// A FA description
module full_adder (sum, cout, a, b, c);
  input  a, b, c;
  output sum, cout;

  udp_sum SUM   (sum,  a, b, c);
  udp_cy  CARRY (cout, a, b, c);
endmodule
```

A UDP is instantiated like a gate: **output first**, then the inputs in the order of the UDP's port list.

### 4-input AND

```verilog
// A 4-input AND function
primitive udp_and4 (f, a, b, c, d);
  output f;
  input  a, b, c, d;

  table
  //  a  b  c  d  :  f
      0  ?  ?  ?  :  0;
      ?  0  ?  ?  :  0;
      ?  ?  0  ?  :  0;
      ?  ?  ?  0  :  0;
      1  1  1  1  :  1;
  endtable
endprimitive
```

### 4-input OR

```verilog
// A 4-input OR function
primitive udp_or4 (f, a, b, c, d);
  output f;
  input  a, b, c, d;

  table
  //  a  b  c  d  :  f
      1  ?  ?  ?  :  1;
      ?  1  ?  ?  :  1;
      ?  ?  1  ?  :  1;
      ?  ?  ?  1  :  1;
      0  0  0  0  :  0;
  endtable
endprimitive
```

> [!WARNING]
> Your notes end this table with `1 1 1 1 : 1`, which is already covered by the first four rows. The case that is **missing** is `0 0 0 0 : 0`. Without it, the output for all-zero inputs would be `x`, so I replaced the last row.

### 4-to-1 MUX

```verilog
// A 4-to-1 mux
primitive udp_mux4 (f, s0, s1, i0, i1, i2, i3);
  output f;
  input  s0, s1, i0, i1, i2, i3;

  table
  //  s0 s1 i0 i1 i2 i3  :  f
      0  0  0  ?  ?  ?   :  0;
      0  0  1  ?  ?  ?   :  1;
      1  0  ?  0  ?  ?   :  0;
      1  0  ?  1  ?  ?   :  1;
      0  1  ?  ?  0  ?   :  0;
      0  1  ?  ?  1  ?   :  1;
      1  1  ?  ?  ?  0   :  0;
      1  1  ?  ?  ?  1   :  1;
  endtable
endprimitive
```

| s1 s0 | Selected input |
|:-----:|:--------------:|
| 00 | `i0` |
| 01 | `i1` |
| 10 | `i2` |
| 11 | `i3` |

(`s0` is the least significant select bit.)

---

## Sequential UDPs

### Level-sensitive D latch

```verilog
// A level-sensitive D type latch
primitive Dlatch (q, d, clk, clr);
  output reg q;
  input  d, clk, clr;

  initial
    q = 0;                    // this is optional

  table
  //  d  clk clr  :  q  :  q_new
  //                 (P.S.)  (N.S.)
      ?  ?   1    :  ?  :  0;   // cleared
      0  1   0    :  ?  :  0;   // reset
      1  1   0    :  ?  :  1;   // set
      ?  0   0    :  ?  :  -;   // retain previous state
  endtable
endprimitive
```

| clr | clk | d | Action |
|:---:|:---:|:-:|--------|
| 1 | x | x | Cleared (`q = 0`) |
| 0 | 1 | 0 | Reset (`q = 0`) |
| 0 | 1 | 1 | Set (`q = 1`) |
| 0 | 0 | x | Hold previous state |

### T flip-flop

```verilog
// A T FF
primitive TFF (q, clk, clr);
  output reg q;
  input  clk, clr;

  table
  //   clk   clr  :  q  :  q_new
  //                 (P.S.) (N.S.)
       ?     1    :  ?  :  0;   // cleared
       ?     (10) :  ?  :  -;   // ignore -ve edge of clr
       (10)  0    :  1  :  0;   // FF toggles at -ve edge of clk
       (10)  0    :  0  :  1;   // same
       (0?)  0    :  ?  :  -;   // ignore +ve edge of clk
  endtable
endprimitive
```

```
        ┌─────────┐
 clk ──►│>        ├──► q
        │         │
        └────▲────┘
             │
            clr
```

- `clr = 1` clears the flip-flop.
- The flip-flop **toggles on the falling edge** of `clk`.
- The rising edge of `clk` is ignored.
- A falling edge of `clr` is ignored (no change).

### Ripple counter

A ripple (asynchronous) counter: each flip-flop is clocked by the **output of the previous stage**.

```
 clk ──►[ TFF ]──q──►[ TFF ]──q──►[ TFF ]── ...
         LSB          clk          clk        MSB
```

```verilog
// constructing a 6-bit ripple counter using TFF
module ripple_counter (count, clk, clr);
  input        clk, clr;
  output [5:0] count;

  TFF F0 (count[0], clk,      clr);
  TFF F1 (count[1], count[0], clr);
  TFF F2 (count[2], count[1], clr);
  TFF F3 (count[3], count[2], clr);
  TFF F4 (count[4], count[3], clr);
  TFF F5 (count[5], count[4], clr);
endmodule
```

> [!NOTE]
> Your notes write `primitive ripple_counter ... endprimitive`, then correct it to `module ... endmodule` in red. The module version is the right one: a UDP can have only **one output**, but the counter has six.

Because each TFF toggles on a **falling edge**, `count[0]` toggles on every falling clock edge, `count[1]` on every falling edge of `count[0]`, and so on. The result is a binary up counter. The delay is cumulative because the clock ripples through the stages.

### Negative-edge JK flip-flop

```verilog
// A negative edge sensitive J-K FF
primitive JKFF (q, j, k, clk, clr);
  output reg q;
  input  j, k, clk, clr;

  table
  //  j  k  clk   clr  :  q  :  q_new
      ?  ?  ?     1    :  ?  :  0;   // clear
      ?  ?  ?     (10) :  ?  :  -;   // ignore
      0  0  (10)  0    :  ?  :  -;   // no change
      0  1  (10)  0    :  ?  :  0;   // reset
      1  0  (10)  0    :  ?  :  1;   // set
      1  1  (10)  0    :  1  :  0;   // toggle
      1  1  (10)  0    :  0  :  1;   // toggle
      ?  ?  (01)  0    :  ?  :  -;   // no change
  endtable
endprimitive
```

| j | k | Action on falling clock edge |
|:-:|:-:|------------------------------|
| 0 | 0 | No change |
| 0 | 1 | Reset (`q = 0`) |
| 1 | 0 | Set (`q = 1`) |
| 1 | 1 | Toggle |

> [!TIP]
> Edge-sensitive UDP tables must cover every input change you expect. Your table has no entry for `j` or `k` changing while `clk` stays steady, and an unspecified case gives `q = x`. These two rows fix that:
>
> ```verilog
>       *  ?  ?     0    :  ?  :  -;   // j changes, clk steady: no change
>       ?  *  ?     0    :  ?  :  -;   // k changes, clk steady: no change
> ```

---

## Summary

| Topic | Key point |
|-------|-----------|
| UDP | Custom primitive defined with a lookup table |
| Output | Exactly **one** scalar output, listed **first** |
| Combinational UDP | Truth table: `inputs : output;` |
| Sequential UDP | State table: `inputs : present_state : next_state;`, output declared `reg` |
| `?` / `-` | `?` is don't care in inputs; `-` is "no change" in the output only |
| Edges | `(10)` or `f` falling; `(01)` or `r` rising; `*` any change |
| Unspecified cases | Output becomes `x`, so make tables complete |
| More than one output | Use a module (or one UDP per output) |
