# Mixed Assignments and Generate Blocks in Verilog (Lecture 19)

What happens when blocking and non-blocking assignments are mixed in one block, followed by the `generate` construct for building parameterized designs: a bitwise XOR and an N-bit ripple carry adder.

## Table of Contents

- [Mixing Blocking and Non-Blocking Assignments](#mixing-blocking-and-non-blocking-assignments)
- [Generate Blocks](#generate-blocks)
- [genvar](#genvar)
- [Example 1: N-bit Bitwise XOR](#example-1-n-bit-bitwise-xor)
- [Example 2: N-bit Ripple Carry Adder](#example-2-n-bit-ripple-carry-adder)
- [Quick Reference](#quick-reference)

---

## Mixing Blocking and Non-Blocking Assignments

- It is **possible** to combine both blocking and non-blocking assignments in the same procedural block (that is, `always`).
  - A simulator or synthesis tool supports this type of usage.
- However, interpreting the circuit behavior under such mixed usage is **not very straightforward**.
  - It is **not recommended** for designers.
  - The semantics are explained below using two simple examples.
- Such mixing should be **avoided** in a design.

### Example 1

Left: all blocking. Right: last assignment non-blocking.

```verilog
// Version A (all blocking)       // Version B (mixed)
always @(*)                       always @(*)
begin                             begin
  x = 10;                           x = 10;
  x = 20;                           x = 20;
  y = x;                            y <= x;
  #10;                              #10;
end                               end
```

**Same result for both versions:**

- `x` is assigned 10 and then 20, **both at time 0**.
- The value of `x` at that point (20) is assigned to `y`.

```
x = 20,  y = 20
```

### Example 2

```verilog
// Version A (all blocking)       // Version B (mixed)
always @(*)                       always @(*)
begin                             begin
  x = 10;                           x = 10;
  y = x;                            y <= x;
  x = 20;                           x = 20;
  #10;                              #10;
end                               end
```

**Same result for both versions:**

- `y` is assigned **10** at time 0 (`x` was 10 when `y` read it).
- The final value of `x` is **20**.

```
x = 20,  y = 10
```

**Why the two versions agree**

| Version | What happens to `y` |
|---------|---------------------|
| Blocking `y = x` | `y` takes the current `x` immediately |
| Non-blocking `y <= x` | The RHS (`x`) is **read at that moment** and the update to `y` is scheduled for the end of the time step |

In both examples, the value that `y` reads is the same, so the results match. The difference would show up if `y` were read again **later in the same block**: with `<=` it would still hold the old value.

> [!NOTE]
> A block written as `always @(*)` that only reads signals it assigns itself may never trigger by itself in a real simulator, because `@(*)` waits for a change in the signals it reads. To see this example run at time 0, put the statements in an `initial` block.

---

## Generate Blocks

- **Dynamically create copies of a design.**
- The `generate` statement allows Verilog code to be generated **dynamically before simulation or synthesis begins**.
  - Very convenient for creating **parameterized module descriptions**.
  - Example: an **N-bit RCA** for an arbitrary value of N.
- Requires the keywords **`generate`** and **`endgenerate`**.
- Generate instantiations can be carried out for various Verilog blocks:
  - modules, user-defined primitives, gates, continuous assignments, `initial` and `always` blocks, etc.
- Generate instances have a **unique identifier name** and can be **referenced hierarchically**.

> [!NOTE]
> Since Verilog-2005, the `generate` and `endgenerate` keywords are optional around a `for` loop. Writing them is still valid and makes the code easier to read.

---

## genvar

- The keyword **`genvar`** declares variables that are used **only in the evaluation of a generate block**.
- These variables **do not exist** during simulation or synthesis.
- The value of a `genvar` can be defined **only in a generate loop**.
- Every generate loop is **assigned a name**, so that the variables and instances inside it can be referenced hierarchically.

---

## Example 1: N-bit Bitwise XOR

For N = 4:

```
a : 0 1 0 1
b : 0 0 1 1
─────────────
f : 0 1 1 0
```

Written out by hand, this needs one XOR gate per bit:

```verilog
xor G0 (f[0], a[0], b[0]);
xor G1 (f[1], a[1], b[1]);
xor G2 (f[2], a[2], b[2]);
xor G3 (f[3], a[3], b[3]);
```

With a generate loop it works for any `N`:

```verilog
module xor_bitwise (f, a, b);
  parameter N = 16;
  input  [N-1:0] a, b;
  output [N-1:0] f;

  genvar p;

  generate
    for (p = 0; p < N; p = p + 1)
    begin : xorlp                    // name of the generate loop
      xor XG (f[p], a[p], b[p]);
    end
  endgenerate
endmodule
```

> [!WARNING]
> The loop label goes **after a colon**: `begin : xorlp`. Without the colon it is a syntax error.

- The name **`xorlp`** is given to the generate loop.
- The relative hierarchical names of the XOR gates are:

| Bit | Hierarchical name |
|:---:|-------------------|
| 0 | `xorlp[0].XG` |
| 1 | `xorlp[1].XG` |
| ... | ... |
| 15 | `xorlp[15].XG` |

### Testbench

```verilog
module generate_test;
  reg  [15:0] x, y;
  wire [15:0] out;

  xor_bitwise G1 (.f(out), .a(x), .b(y));

  initial
  begin
    $monitor("x: %b, y: %b, out: %b", x, y, out);
    x = 16'haaaa; y = 16'h00ff;
    #10 x = 16'h0f0f; y = 16'h3333;
    #20 $finish;
  end
endmodule
```

**Expected output**

| Time | x | y | out |
|:----:|:-:|:-:|:---:|
| 0 | `1010101010101010` | `0000000011111111` | `1010101001010101` |
| 10 | `0000111100001111` | `0011001100110011` | `0011110000111100` |

(`aaaa ^ 00ff = aa55` and `0f0f ^ 3333 = 3c3c`.)

---

## Example 2: N-bit Ripple Carry Adder

### Gate-level full adder

```verilog
// structural gate-level description of a full adder
module full_adder (a, b, c, sum, cout);
  input  a, b, c;
  output sum, cout;
  wire   t1, t2, t3;

  xor G1 (t1, a, b), G2 (sum, t1, c);
  and G3 (t2, a, b), G4 (t3, t1, c);
  or  G5 (cout, t2, t3);
endmodule
```

### N-bit RCA using a generate loop

The same gates are repeated once for each bit position:

```verilog
module RCA (carry_out, sum, a, b, carry_in);
  parameter N = 8;

  input  [N-1:0] a, b;
  input          carry_in;
  output [N-1:0] sum;
  output         carry_out;

  wire [N:0] carry;                 // carry[N] is the carry out

  assign carry[0]  = carry_in;
  assign carry_out = carry[N];

  genvar i;

  generate
    for (i = 0; i < N; i = i + 1)
    begin : fa_loop
      wire t1, t2, t3;

      xor G1 (t1, a[i], b[i]), G2 (sum[i], t1, carry[i]);
      and G3 (t2, a[i], b[i]), G4 (t3, t1, carry[i]);
      or  G5 (carry[i+1], t2, t3);
    end
  endgenerate
endmodule
```

```
        a[0],b[0]       a[1],b[1]            a[N-1],b[N-1]
           │               │                      │
carry_in ─►[ FA ]─carry[1]─►[ FA ]─carry[2]─ ... ─►[ FA ]─► carry_out
           │               │                      │
         sum[0]          sum[1]                sum[N-1]
```

- `wire t1, t2, t3;` is declared **inside** the named loop block, so every iteration gets its own copy of the three wires (`fa_loop[0].t1`, `fa_loop[1].t1`, and so on).
- `carry` is `N+1` bits wide because `carry[0]` is the carry in and `carry[N]` is the carry out.
- Changing `N` changes the adder width without touching the body.

**Alternative: instantiate the `full_adder` module in the loop**

```verilog
generate
  for (i = 0; i < N; i = i + 1)
  begin : fa_loop
    full_adder FA (a[i], b[i], carry[i], sum[i], carry[i+1]);
  end
endgenerate
```

**Instantiating with a different width**

```verilog
RCA #(.N(16)) add16 (.carry_out(co), .sum(s), .a(x), .b(y), .carry_in(1'b0));
```

> [!NOTE]
> Your notes have `wire [N=0] carry;` (read as `wire [N:0] carry;`) and use `i++` in the loop. The code above uses `[N:0]` and `i = i + 1`, since `i++` is not allowed in plain Verilog-2001 and only works in SystemVerilog.

---

## Quick Reference

| Topic | Key point |
|-------|-----------|
| Mixed `=` and `<=` | Legal, but hard to reason about, so avoid it |
| `generate` / `endgenerate` | Creates copies of hardware before simulation or synthesis |
| `genvar` | Loop variable that exists only while the generate block is expanded |
| Named generate loop (`begin : name`) | Lets you reference instances hierarchically, for example `xorlp[3].XG` |
| Generate loop in a parameterized module | Makes the design work for any value of `N` |
| Can be generated | Modules, gates, `assign`, `initial`, `always` |
