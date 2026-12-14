# Verilog Behavioral Modeling Examples (Lecture 17)

Worked behavioral examples using `always` blocks: an 8-to-1 MUX, an up/down counter, a parameterized counter, designs with multiple clocks and clock edges, and a ring counter.

## Table of Contents

- [8-to-1 MUX](#8-to-1-mux)
- [Up/Down Counter with Synchronous Clear](#updown-counter-with-synchronous-clear)
- [Parameterized Design: N-bit Counter](#parameterized-design-n-bit-counter)
- [Using More Than One Clock in a Module](#using-more-than-one-clock-in-a-module)
- [Using Multiple Edges of the Same Clock](#using-multiple-edges-of-the-same-clock)
- [Ring Counter](#ring-counter)
- [Quick Reference](#quick-reference)

---

## 8-to-1 MUX

Behavioral description using `case`:

```verilog
// 8-to-1 mux: behavioral description
module mux_8to1 (in, sel, out);
  input  [7:0] in;
  input  [2:0] sel;
  output reg   out;

  always @(*)
  begin
    case (sel)
      3'b000:  out = in[0];
      3'b001:  out = in[1];
      3'b010:  out = in[2];
      3'b011:  out = in[3];
      3'b100:  out = in[4];
      3'b101:  out = in[5];
      3'b110:  out = in[6];
      3'b111:  out = in[7];
      default: out = 1'bx;
    endcase
  end
endmodule
```

```
          ┌───────┐
 input ──►│       │
 (8 bits) │  8x1  ├──► out
          │  MUX  │
          └───▲───┘
              │ sel (3 bits)
```

The same MUX in one line using data flow:

```verilog
assign out = in[sel];     // generates a mux
```

---

## Up/Down Counter with Synchronous Clear

```verilog
// up-down counter (synchronous clear)
module counter (mode, clr, ld, d_in, clk, count);
  input        mode, clr, ld, clk;
  input  [0:7] d_in;
  output reg [0:7] count;

  always @(posedge clk)
    if (ld)        count <= d_in;
    else if (clr)  count <= 0;
    else if (mode) count <= count + 1;
    else           count <= count - 1;
endmodule
```

```
            d_in (8 bits)
                 │
         ┌───────▼────────┐
 clr ───►│                │◄─── mode
 ld  ───►│ Up/Down counter│     0 : Down
 clk ───►│                │     1 : Up
         └───────┬────────┘
                 ▼
               count (8 bits)
```

| ld | clr | mode | Action on the rising clock edge |
|:--:|:---:|:----:|---------------------------------|
| 1 | x | x | Load `d_in` |
| 0 | 1 | x | Clear to 0 |
| 0 | 0 | 1 | Count up (`count + 1`) |
| 0 | 0 | 0 | Count down (`count - 1`) |

- The `if ... else if` chain gives **priority**: `ld` beats `clr`, which beats `mode`.
- Everything happens **synchronously** at `posedge clk`, with non-blocking assignments.

> [!WARNING]
> Your notes have `always @(posedge clk);` with a **semicolon** after the event control. That semicolon ends the statement, so the `always` block becomes empty and the `if` chain below it is a syntax error. I removed it in the code above.

---

## Parameterized Design: N-bit Counter

A **parameter** makes a design general for any number of bits.

```verilog
// an N-bit counter
module counter (clear, clock, count);
  parameter N = 7;

  input          clear, clock;
  output reg [0:N] count;

  always @(negedge clock)
    if (clear) count <= 0;
    else       count <= count + 1;
endmodule
```

- Parameter values are **substituted before simulation or synthesis**.
- The width is controlled by one number, so changing `N` changes the whole design.

**Overriding the parameter when instantiating**

```verilog
counter #(.N(15)) c16 (.clear(clr), .clock(clk), .count(cnt));   // 16-bit counter
counter           c8  (.clear(clr), .clock(clk), .count(cnt8));  // default N = 7
```

> [!NOTE]
> `reg [0:N]` has **N + 1 bits**, so `N = 7` gives an **8-bit** counter. If you want `N` to equal the width, declare `parameter N = 8;` and `output reg [N-1:0] count;`.

---

## Using More Than One Clock in a Module

```verilog
// using more than one clock in a module
module multiple_clk (clk1, clk2, a, b, c, f1, f2);
  input  clk1, clk2, a, b, c;
  output reg f1, f2;

  always @(posedge clk1)
    f1 <= a & b;

  always @(negedge clk2)
    f2 <= b ^ c;
endmodule
```

- Each `always` block is triggered by **its own clock edge**.
- `f1` updates on the rising edge of `clk1`; `f2` updates on the falling edge of `clk2`.
- The blocks run **concurrently** and independently.

> [!WARNING]
> Signals that cross between two unrelated clock domains need synchronizers or other clock domain crossing (CDC) techniques. This example keeps the two domains separate, so it is safe.

---

## Using Multiple Edges of the Same Clock

```verilog
// using multiple edges of the same clock
module multi_edge_clk (a, b, f, clk);
  input  a, b, clk;
  output reg f;
  reg    t;

  always @(posedge clk)
    f <= t & b;

  always @(negedge clk)
    t <= a | b;
endmodule
```

```
          start             end
            │◄───────────────►│
        ┌───────┐         ┌───────┐
 clk    │       │         │       │
  ──────┘       └─────────┘       └──────
        ↑       ↑         ↑
        │    t <= a | b;  │
        │   (calculate t  │
        │       here)     f <= t & b;
        │                 (use here)
```

- `t` is **calculated on the falling edge** and **used on the next rising edge**.
- That gives the logic **half a clock cycle** to compute `t` before `f` uses it.

### Another example: addition and subtraction

```verilog
// another example (addition or subtraction)
module multi_edge_addsub (a, b, c, d, f, clk);
  input        clk;
  input  [7:0] a, b, c, d;
  output reg [7:0] f;
  reg    [7:0] c_reg;     // see note below

  always @(posedge clk)
    c_reg <= a + b;

  always @(negedge clk)
    f <= c_reg - d;
endmodule
```

- **Two operations** are carried out every clock cycle.
- The sum is assigned at the **rising edge**.
- `f` is assigned at the **falling edge**.
- It is assumed that addition or subtraction can be **completed in half a clock cycle**.

> [!NOTE]
> In your notes `c` is both a port and the register assigned in the `always` block, so it needs to be declared `output reg [7:0] c;` as well. I used an internal register `c_reg` and removed `c` from the inputs to keep the ports clean. I also renamed the module so it does not clash with the previous `multi_edge_clk`.

---

## Ring Counter

Four D flip-flops with the last output fed back to the first input. A single `1` circulates through the register:

```
      ┌──────────────────────────────────────────┐
      │                                          │
      └─►┌──────┐   ┌──────┐   ┌──────┐   ┌──────┐
         │ D  Q ├──►│ D  Q ├──►│ D  Q ├──►│ D  Q ├─┘
         │  ▲   │ 1 │  ▲   │ 0 │  ▲   │ 0 │  ▲   │ 0
         └──┼───┘   └──┼───┘   └──┼───┘   └──┼───┘
 clk ───────┴──────────┴──────────┴──────────┘
```

| Clock | State |
|:-----:|:-----:|
| 0 (init) | `1000` |
| 1 | `0100` |
| 2 | `0010` |
| 3 | `0001` |
| 4 | `1000` (repeats) |

### Wrong solution: blocking assignments

```verilog
module ring_counter (clk, init, count);
  input  clk, init;
  output reg [7:0] count;

  always @(posedge clk)
  begin
    if (init)
      count = 8'b10000000;
    else
    begin
      count = count << 1;        // shift left by 1
      count[0] = count[7];       // WRONG
    end
  end
endmodule
```

**Why it fails:** the first statement shifts left and **overwrites `count[7]`** (the original MSB is lost). The second statement then copies the *new* `count[7]` into `count[0]`, so **rotation does not happen**.

```
count      = 1 0 0 0 0 0 0 0
count << 1 = 0 0 0 0 0 0 0 0     ← the original 1 is gone
count[0] = count[7] → 0          → 0 0 0 0 0 0 0 0
```

### Fix 1: non-blocking assignments

Replace blocking assignments with non-blocking ones. All RHS expressions are evaluated **simultaneously**, using the old value of `count`:

```verilog
always @(posedge clk)
begin
  if (init)
    count <= 8'b10000000;
  else
  begin
    count    <= count << 1;      // RHS = 00000000
    count[0] <= count[7];        // RHS = 1 (old count[7])
  end
end
```

The result is `00000001`: the second assignment to bit 0 overrides the first one.

### Fix 2: concatenation (cleanest)

```verilog
count <= {count[6:0], count[7]};      // rotate left by 1
```

```
count[7] count[6:0]
   1      0000000      →  {count[6:0], count[7]} = 0000000 1 = 00000001
```

> [!TIP]
> Use the concatenation form in real designs. It shows the rotation directly, uses a single assignment, and avoids the two-assignments-to-one-register overlap.

---

## Quick Reference

| Example | Key idea |
|---------|----------|
| 8-to-1 MUX | `always @(*)` with `case`; `default` handles unexpected select values |
| Up/down counter | `if ... else if` chain sets priority; non-blocking assignments on `posedge clk` |
| Parameterized counter | `parameter N` sets the width; substituted before simulation or synthesis |
| Multiple clocks | Separate `always` blocks, one per clock edge, all concurrent |
| Multiple edges of one clock | Compute on one edge, use on the other: half a cycle of logic time |
| Ring counter | Use non-blocking assignments or concatenation to rotate bits |
