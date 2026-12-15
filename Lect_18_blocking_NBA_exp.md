# Blocking vs Non-Blocking Assignments: Examples (Lecture 18)

Worked examples showing how blocking (`=`) and non-blocking (`<=`) assignments behave with delays, how they synthesize into flip-flops, and how to build shift registers correctly.

## Table of Contents

- [Example 1: Delays with Blocking and Non-Blocking](#example-1-delays-with-blocking-and-non-blocking)
- [Example 2: Blocking Assignments Give Parallel Flip-Flops](#example-2-blocking-assignments-give-parallel-flip-flops)
- [Example 3: Non-Blocking Assignments Give a Shift Register](#example-3-non-blocking-assignments-give-a-shift-register)
- [Example 4: Separate Blocks, Non-Blocking](#example-4-separate-blocks-non-blocking)
- [Example 5: Separate Blocks, Blocking](#example-5-separate-blocks-blocking)
- [Example 6: 4-bit Shift Register](#example-6-4-bit-shift-register)
- [Why the Order of Blocking Assignments Matters](#why-the-order-of-blocking-assignments-matters)
- [Summary](#summary)

---

## Example 1: Delays with Blocking and Non-Blocking

**Blocking**

```verilog
begin
  a = #5 b;
  c = #5 a;
end
```

- The value of `b` is assigned to `c` **10 time units** after the `begin ... end` block starts.
- Each statement waits 5 units, and the second one starts only after the first one finishes.

**Non-blocking**

```verilog
begin
  a <= #5 b;
  c <= #5 a;
end
```

- `a` is scheduled to get the value of `b` **5 time units into the future**.
- `c` is **also** scheduled to get the value of `a` **5 time units into the future**.
- Both right-hand sides are read **now** (at the start), so `c` gets the **old** value of `a`.

The value of `c` is **different** in the two cases.

**Worked numbers** (start with `a = 1`, `b = 2`, `c = 0`):

| Time | Blocking: `a` | Blocking: `c` | Non-blocking: `a` | Non-blocking: `c` |
|:----:|:-:|:-:|:-:|:-:|
| 0 | 1 | 0 | 1 | 0 |
| 5 | 2 | 0 | 2 | **1** (old `a`) |
| 10 | 2 | **2** (new `a`) | 2 | 1 |

---

## Example 2: Blocking Assignments Give Parallel Flip-Flops

```verilog
always @(posedge clk)
begin
  q1 = a;
  q2 = q1;
end
```

`q1` is updated **immediately**, so `q2 = q1` reads the **new** `q1`, which is just `a`. Both flip-flops end up with `a`.

```
 a ──┬─────────►[ D  Q ]──► q1
     │            ▲
     └─────────►[ D  Q ]──► q2       parallel FFs
                  ▲
 clk ─────────────┴─────
```

This is **not** a shift register: `q2` gets `a` on the same clock edge as `q1`.

---

## Example 3: Non-Blocking Assignments Give a Shift Register

```verilog
always @(posedge clk)
begin
  q1 <= a;
  q2 <= q1;
end
```

Both right-hand sides are read **before** either register updates, so `q2` receives the **old** `q1`.

```
 a ──►[ D  Q ]── q1 ──►[ D  Q ]──► q2
        ▲                 ▲
 clk ───┴─────────────────┘
```

**Trace** (both registers start at 0):

| Clock edge | `a` | `q1` | `q2` |
|:----------:|:---:|:----:|:----:|
| 1 | 1 | 1 | 0 |
| 2 | 0 | 0 | 1 |
| 3 | 1 | 1 | 0 |
| 4 | 1 | 1 | 1 |

### Blocking version with reversed order also works

```verilog
always @(posedge clk)
begin
  q2 = q1;     // read the old q1 first
  q1 = a;
end
```

This also gives a **2-bit shift register**, because `q2` reads `q1` **before** `q1` changes.

```
 a ──►( FF )── q1 ──►( FF )──► q2        2-bit shift register
```

> [!NOTE]
> This works, but it depends on the **order of statements**. With non-blocking assignments the order does not matter, which makes them safer.

---

## Example 4: Separate Blocks, Non-Blocking

```verilog
always @(posedge clock)
  q2 <= q1;

always @(posedge clock)
  q1 <= a;
```

```
 a ──►[ D  Q ]──────►[ D  Q ]──► q2
        ▲  q1           ▲
 clock ─┴───────────────┘            shift register
```

- Correct shift register, whatever order the simulator picks for the two blocks.

---

## Example 5: Separate Blocks, Blocking

```verilog
always @(posedge clock)
  q1 = a;

always @(posedge clock)
  q2 = q1;
```

- `q2` will be **indeterminate**.
- The two blocks trigger on the same edge, and the simulator can run them in **either order**:
  - `q1 = a` first, then `q2 = q1`: `q2` gets the **new** `q1`.
  - `q2 = q1` first, then `q1 = a`: `q2` gets the **old** `q1`.
- This is a **race condition**.

---

## Example 6: 4-bit Shift Register

With an **asynchronous, active-low clear**:

```verilog
module shiftreg_4bit (clock, clear, A, E);
  input  clock, clear, A;
  output reg E;
  reg    B, C, D;

  always @(posedge clock or negedge clear)
  begin
    if (!clear)
    begin
      B = 0; C = 0; D = 0; E = 0;
    end
    else
    begin
      E = D;     // D is assigned to E
      D = C;     // C is assigned to D
      C = B;     // B is assigned to C
      B = A;     // A is assigned to B
    end
  end
endmodule
```

**Recommended non-blocking version**

```verilog
always @(posedge clock or negedge clear)
begin
  if (!clear)
  begin
    B <= 0; C <= 0; D <= 0; E <= 0;
  end
  else
  begin
    E <= D;
    D <= C;
    C <= B;
    B <= A;
  end
end
```

**Hardware**

```
        B           C           D           E
 A ──►[ D  Q ]──►[ D  Q ]──►[ D  Q ]──►[ D  Q ]──► E
        ▲  ○        ▲  ○        ▲  ○        ▲  ○
 clr ───┴───────────┴───────────┴───────────┘
 clk ───────────────┴───────────┴───────────┘      (clk goes to every FF)
```

**One clock edge** (with `A = 0`):

| | A | B | C | D | E |
|---|:-:|:-:|:-:|:-:|:-:|
| Before | 0 | 0 | 1 | 0 | 1 |
| After | 0 | 0 | 0 | 1 | 0 |

Each register takes the value of the one before it: `B ← A`, `C ← B`, `D ← C`, `E ← D`.

**Simulation symbol**

```
        ┌─────────┐
  A ───►│ D     Q ├──► E
        │         │
 clk ──►│>        │
        │  clr    │
        └────▲────┘
           clear
```

---

## Why the Order of Blocking Assignments Matters

**Correct order** (last stage first):

```verilog
E = D;
D = C;
C = B;
B = A;
```

Each statement reads a register **before** the next statement changes it, so the data moves one stage per clock. This is a **shift register**.

**Reversed order:**

```verilog
B = A;
C = B;
D = C;
E = D;
```

If `A = x`, then `B = x`, `C = x`, `D = x`, `E = x` all in the same clock edge. This is **not like a shift register**.

**What happens in the reversed order**

- The effect of the first statement (`B = A`) is **immediate**.
- Thus `B` changes, and the **updated** value of `B` is used in the second statement `C = B`.
- The updated value of `C` is used in the third statement `D = C`.
- The updated value of `D` is used in the fourth statement `E = D`.
- The statements execute **sequentially**, but all within the **same simulator time step**.
- The four statements are therefore equivalent to a **single statement** that assigns **`A` to `E`**.

**Result:** the design collapses into a single flip-flop whose input is `A` and whose output is `E`.

---

## Summary

| Case | Result |
|------|--------|
| Blocking, `q1 = a; q2 = q1;` (same block) | `q2` gets `a`: parallel flip-flops |
| Blocking, `q2 = q1; q1 = a;` (reverse order) | Shift register, but order-dependent |
| Non-blocking, `q1 <= a; q2 <= q1;` | Shift register, order does not matter |
| Non-blocking in separate `always` blocks | Shift register |
| Blocking in separate `always` blocks | **Race condition**, `q2` indeterminate |
| Blocking chain in forward order (`B=A; C=B; ...`) | All stages get `A`: wrong |

> [!TIP]
> **Rule of thumb:** use **non-blocking** (`<=`) for registers in clocked `always` blocks, and **blocking** (`=`) for combinational `always @(*)` blocks. Do not mix the two in the same block.
