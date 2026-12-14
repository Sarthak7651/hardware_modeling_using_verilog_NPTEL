# Verilog Blocking and Non-Blocking Assignments (Part 1)

How procedural assignments work in Verilog: blocking (`=`) vs non-blocking (`<=`), the register swapping example, and the rules for using them.

## Table of Contents

- [Procedural Assignment Basics](#procedural-assignment-basics)
- [Blocking Assignment](#blocking-assignment)
- [Non-Blocking Assignment](#non-blocking-assignment)
- [Synchronous Assignments on a Clock Edge](#synchronous-assignments-on-a-clock-edge)
- [Swapping Two Values](#swapping-two-values)
- [Rules](#rules)
- [Quick Comparison](#quick-comparison)

---

## Procedural Assignment Basics

- A procedural assignment statement can be used to update variables of type `reg`, `integer`, `real` and `time`.
- The value assigned to a variable **remains unchanged** until another procedural assignment assigns a new value to it.
- This is different from a **continuous assignment** (`assign`), where the expression on the RHS **continuously drives** the *net* type variable on the left.

```verilog
assign a = b + c;
```

Continuously driven means that if `b` or `c` changes, `a` changes immediately. A net like `a` has **no facility to store any value**.

### Two types of procedural assignment

| Type | Operator |
|------|:--------:|
| (a) Blocking | `=` |
| (b) Non-blocking | `<=` |

### What can be on the LHS

1. A register type variable (`reg`, `integer`, `real` or `time`)
2. A **bit select** of these variables, for example `sum[15]`
3. A **part select** of these variables, for example `IR[31:26]`
4. A **concatenation** of any of the above

```verilog
{a[5], b[5:2], c} = x + y;
```

### What can be on the RHS

- Any expression consisting of **net** and **register** type variables that evaluates to a value.

> [!IMPORTANT]
> Procedural assignment statements can **only appear within procedural blocks** (`initial` or `always`).

---

## Blocking Assignment

**Syntax**

```verilog
variable_name = [delay_or_event_control] expression;
```

- The `=` operator is used to specify a blocking assignment.
- Blocking assignments are executed **in the order they are specified** in a procedural block.
  - The target of an assignment is **updated before the next sequential statement** in the procedural block is executed.
  - They do **not** block execution of statements in **other** procedural blocks.
- This is the **recommended style for modeling combinational logic** (it can also be used in sequential logic).

### Example 1: order matters

```verilog
integer a, b, c;

initial
begin
  a = 10; b = 20; c = 15;
  a = b + c;
  b = a + 5;
  c = a - b;
end
```

| Step | Statement | a | b | c |
|------|-----------|:-:|:-:|:-:|
| Initially | | 10 | 20 | 15 |
| 1 | `a = b + c` | **35** | 20 | 15 |
| 2 | `b = a + 5` | 35 | **40** | 15 |
| 3 | `c = a - b` | 35 | 40 | **-5** |

Each statement sees the **updated** values from the statements before it.

### Example 2: bit and part selects, with delays

```verilog
module blocking_assignment;
  reg        x, y, z;
  reg [31:0] A, B;
  integer    sum;

  initial
  begin
    x = 1'b0; y = 1'b0; z = 1'b1;
    sum = 1;
    A = 32'b0; B = 32'habababab;     // all execute at time t = 0
    #5  A[5] = 1'b1;                 // at time = 5
    #10 B[31:29] = {x, y, z};        // at time = 15 (concatenation)
    sum = sum + 5;                   // at time = 15
  end
endmodule
```

> [!WARNING]
> Your notes have `A = 31'b0` and `B = 31'habababab`. Since `A` and `B` are **32-bit** regs, I changed these to `32'b0` and `32'habababab`. With `31'h...`, the 8-digit hex value (32 bits) does not fit in the 31-bit size and gets truncated.

| Time | Action | Result |
|:----:|--------|--------|
| 0 | `x=0, y=0, z=1`, `sum=1`, `A=0`, `B=32'habababab` | All execute at t = 0 |
| 5 | `A[5] = 1` | `A = 32'h00000020` |
| 15 | `B[31:29] = {x,y,z}` | Top 3 bits of `B` become `001` |
| 15 | `sum = sum + 5` | `sum = 6` |

### Example 3: blocking assignments with delays

```verilog
module blocking_assgn;
  integer a, b, c, d;

  always @(*)
    repeat (4)
    begin
      #5 a = b + c;
      #5 d = a - 3;
      #5 b = d + 10;
      #5 c = c + 1;
    end
endmodule
```

**Testbench**

```verilog
initial
begin
  $monitor($time, " a=%4d, b=%4d, c=%4d, d=%4d", a, b, c, d);
  a = 30; b = 20; c = 15; d = 5;
  #100 $finish;
end
```

**Expected trace** (the block runs 4 times, 20 time units per pass, with each statement waiting 5 units for the one before it):

| Time | Statement | a | b | c | d |
|:----:|-----------|:-:|:-:|:-:|:-:|
| 0 | initial values | 30 | 20 | 15 | 5 |
| 5 | `a = b + c` | 35 | 20 | 15 | 5 |
| 10 | `d = a - 3` | 35 | 20 | 15 | 32 |
| 15 | `b = d + 10` | 35 | 42 | 15 | 32 |
| 20 | `c = c + 1` | 35 | 42 | 16 | 32 |
| 25 | `a = b + c` | 58 | 42 | 16 | 32 |
| 30 | `d = a - 3` | 58 | 42 | 16 | 55 |
| 35 | `b = d + 10` | 58 | 65 | 16 | 55 |
| 40 | `c = c + 1` | 58 | 65 | 17 | 55 |
| ... | passes 3 and 4 continue the same way | | | | |
| 80 | last `c = c + 1` | 107 | 114 | 19 | 104 |

> [!NOTE]
> This trace assumes the `always @(*)` block is already waiting when the `initial` block assigns `a`, `b`, `c`, `d` at time 0. Both blocks start at time 0, so the order is a simulator race. Also, `@(*)` only waits again after the `repeat` finishes, so changes made by the block itself do not retrigger it.

---

## Non-Blocking Assignment

**Syntax**

```verilog
variable_name <= [delay_or_event_control] expression;
```

- The `<=` operator is used to specify a non-blocking assignment.
- Non-blocking assignment statements allow **scheduling of assignments without blocking execution** of the statements that follow within the procedural block.
  - The assignment to the target gets **scheduled for the end of the simulation cycle** (at the end of the procedural block).
  - Statements subsequent to the one under consideration are **not blocked** by it.
  - Allows **concurrent** procedural assignments, so it is suitable for **sequential logic**.
- This is the **recommended style for modeling sequential logic**.
- Several `reg` type variables can be assigned **synchronously** under the control of a common block.

### Example

```verilog
integer a, b, c;

initial
begin
  a = 10; b = 20; c = 15;
end

initial
begin
  a <= #5 b + c;
  b <= #5 a + 5;
  c <= #5 a - b;
end
```

| Variable | Value | When |
|:--------:|:-----:|:----:|
| `a` | 35 (`20 + 15`) | time = 5 |
| `b` | 15 (`10 + 5`) | time = 5 |
| `c` | -10 (`10 - 20`) | time = 5 |

All right-hand side expressions are **evaluated together** based on the **previous values** of `a`, `b` and `c`. They are **assigned together at time 5**.

> [!NOTE]
> The two `initial` blocks both start at time 0, so which one runs first is a simulator race. To make the example deterministic, put the initialization and the non-blocking assignments in the same block.

---

## Synchronous Assignments on a Clock Edge

```verilog
always @(posedge clk)
begin
  a <= b & c;
  b <= a ^ d;
  c <= a | b;
end
```

- All assignments take place **synchronously** at the rising edge of the clock.
- This is the **recommended style for modeling synchronous circuits**, where assignments take place in synchronism with the clock.

---

## Swapping Two Values

### 1. Blocking assignments in two separate always blocks

```verilog
always @(posedge clk)
  a = b;

always @(posedge clk)
  b = a;
```

- Either `a = b` executes before `b = a`, or vice versa, **depending on the simulator implementation**.
- Both registers get the **same value** (either `a` or `b`).
- This is a **race condition**.

### 2. Non-blocking assignments in two separate always blocks

```verilog
always @(posedge clk)
  a <= b;

always @(posedge clk)
  b <= a;
```

- The variables are **correctly swapped**.
- All RHS variables are **read first** and then assigned to the LHS variables at the positive clock edge.

### 3. Blocking assignments in one always block

```verilog
always @(posedge clk)
begin
  a = b;
  b = a;
end
```

- Both `a` and `b` end up with the value **previously stored in `b`**.

### 4. Blocking assignments with temporary variables

```verilog
always @(posedge clk)
begin
  ta = a;
  tb = b;
  a  = tb;
  b  = ta;
end
```

- Correct swapping occurs, but it needs temporary variables (`ta`, `tb`).

> [!TIP]
> One temporary is enough: `t = a; a = b; b = t;`. The two-temp version works but is longer than necessary. The non-blocking version in case 2 needs none, which is why it is the preferred style for registers.

---

## Rules

1. **Do not mix** blocking and non-blocking assignments in the same `always` block.
   - A simulator may allow it, but it is **not good design practice**.
2. The Verilog **synthesizer ignores the delays** specified in a procedural assignment statement (blocking and non-blocking).
   - This may lead to a **function mismatch** between the design model and the synthesized netlist.
3. A variable **cannot appear as the target of both** a blocking and a non-blocking assignment.
   - This is **not permissible**:

```verilog
x  = x + 5;
x <= 4;
```

---

## Quick Comparison

| | Blocking (`=`) | Non-blocking (`<=`) |
|---|----------------|---------------------|
| Execution | In order, each completes before the next starts | Scheduled, all RHS read first, updated at end of time step |
| Blocks later statements | Yes (within its own block) | No |
| Blocks other procedural blocks | No | No |
| Recommended for | Combinational logic (`always @(*)`) | Sequential logic (`always @(posedge clk)`) |
| Swap with two assignments | Wrong result or race | Correct |
