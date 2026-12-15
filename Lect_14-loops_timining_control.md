# Verilog Loops and Timing Control

Loop constructs (`while`, `for`, `repeat`, `forever`) and timing controls (`#delay`, `@event`) used inside procedural blocks.

## Table of Contents

- [while Loop](#while-loop)
- [for Loop](#for-loop)
- [repeat Loop](#repeat-loop)
- [forever Loop](#forever-loop)
- [Timing Control: `#(time_value)`](#timing-control-time_value)
- [Timing Control: `@(event_expression)`](#timing-control-event_expression)
- [posedge and negedge](#posedge-and-negedge)
- [Event Expression Examples](#event-expression-examples)
- [Quick Reference](#quick-reference)

---

## while Loop

```verilog
while (<expression>)
  sequential_statement;
```

- The `while` loop executes until the expression is **not true**.
- The sequential statement can be a **single statement** or a **group of statements** within a `begin ... end` block.

**Example (testbench)**

```verilog
integer mycount;

initial
begin
  mycount = 0;
  while (mycount <= 255)
  begin
    $display("my count: %d", mycount);
    mycount = mycount + 1;
  end
end
```

---

## for Loop

```verilog
for (expr1; expr2; expr3)
  sequential_statement;
```

The `for` loop consists of **3 parts**:

| Part | Role |
|:----:|------|
| (a) `expr1` | An **initial condition** |
| (b) `expr2` | A check to see if the **terminating condition** is true |
| (c) `expr3` | A procedural assignment to **change the value of the control variable** |

- The `for` loop executes **as long as expression 2 is true**.
- The sequential statement can be a **single statement** or a **group** (`begin ... end`).
- The `for` loop can be conveniently used to **initialize an array or memory**.

**Examples**

```verilog
integer mycount;
reg [100:0] data;
integer i;

initial
  for (mycount = 0; mycount <= 255; mycount = mycount + 1)
    $display("my count: %d", mycount);

initial
  for (i = 1; i < 100; i = i + 1)     // initializes the vector
    data[i] = 1'b0;
```

> [!NOTE]
> The second loop runs `i = 1` to `99`, so `data[0]` and `data[100]` are **not** cleared. To clear the whole vector, use `for (i = 0; i <= 100; i = i + 1)`.

> [!TIP]
> Verilog-2001 has no `i++`. Always write `i = i + 1`.

---

## repeat Loop

```verilog
repeat (<expression>)
  sequential_statement;
```

- The expression in the `repeat` construct can be a **constant**, a **variable** or a **single value**.
  - If it is a variable or a signal value, it is evaluated **only when the loop starts**, and not during execution of the loop.
- The `repeat` construct executes the loop a **fixed number of times**.
- It **cannot** be used to loop on a general logical expression like `while`.

**Example: the count is sampled once**

```verilog
initial
  a = 10;

always
  a = 15;      // changes to 15 later

repeat (a)
begin
  ...
end
```

The loop executes **10 times**: the value of `a` was 10 when the loop started, and the later change to 15 has no effect on the running loop.

**Example: generating clock pulses**

```verilog
reg clock;

initial
begin
  clock = 1'b0;
  repeat (100)
    #5 clock = ~clock;
end
```

```
clock
  1 │      ┌────┐    ┌────┐    ┌────┐
    │      │    │    │    │    │    │
  0 ┼──────┘    └────┘    └────┘    └── ...
    └──┬───┬────┬────┬────┬────┬────┬──► time
       0   5   10   15   20   25   30
```

> [!NOTE]
> `repeat (100) #5 clock = ~clock;` toggles the clock **100 times**, which gives **50 full clock cycles** (one rising and one falling edge each). For 100 complete clock pulses, use `repeat (200)`.

---

## forever Loop

```verilog
forever
  sequential_statement;
```

- The construct does **not use any expression** and executes **forever**, until `$finish` is encountered in the testbench.
- It is equivalent to a `while` loop whose expression is always true:

```verilog
while (1 < 2)      // always true
begin
  ...
end                // equivalent to forever
```

- The `forever` loop is typically used **along with a timing specifier**.
  - If no delay is specified, the simulator executes the statement **indefinitely without advancing `$time`**.
  - The **rest of the design will not execute**.

**Example: clock generator**

```verilog
reg clk;

initial
begin
  clk = 1'b0;
  forever #5 clk = ~clk;      // clock period = 10 units
end
```

---

## Timing Control: `#(time_value)`

- Makes a block **suspend for `time_value` units of time**.
- The time unit can be specified using the `` `timescale `` directive.

```verilog
`timescale 1ns / 1ps      // time unit / time precision

initial
begin
  #10 a = 1;              // waits 10 ns
end
```

---

## Timing Control: `@(event_expression)`

- Makes a block **suspend until the `event_expression` triggers**.
- The event expression specifies the event that is required to **resume execution** of the procedural block.
- The event can be any one of the following:
  1. A **change of signal value**.
  2. A **positive or negative edge** occurring on a signal (`posedge` or `negedge`).
  3. A **list** of the above events, separated by `or` or a comma.

---

## posedge and negedge

| Edge | Transitions |
|------|-------------|
| `posedge` | Any transition from {0, x, z} to 1, and from 0 to {z, x} |
| `negedge` | Any transition from {1, x, z} to 0, and from 1 to {z, x} |

```
        1                      1
        ↑                      ↓
       x/z                    x/z
        ↑                      ↓
        0                      0
     posedge                negedge
```

```verilog
always @(posedge x)
begin
  ...
end
```

---

## Event Expression Examples

```verilog
@(in)                          // "in" changes
@(a or b or c)                 // any of a, b, c changes
@(a, b, c)                     // same as above
@(posedge clk)                 // positive edge of "clk"
@(posedge clk or negedge reset)  // positive edge of "clk" or negative edge of "reset"
@(*)                           // any variable changes
```

> [!TIP]
> `@(*)` is the safest choice for combinational `always` blocks, because the tool builds the sensitivity list automatically and you cannot forget a signal.

---

## Quick Reference

| Construct | Runs | Typical use |
|-----------|------|-------------|
| `while (expr)` | Until `expr` is false | Testbench loops with a general condition |
| `for (i = 0; i < N; i = i + 1)` | While the check is true | Initializing arrays and memories |
| `repeat (n)` | Exactly `n` times (`n` evaluated once at loop start) | Fixed-count stimulus |
| `forever` | Until `$finish` | Clock generation (always with a delay) |
| `#delay` | Suspends for a time | Simulation timing |
| `@(event)` | Suspends until the event triggers | Sequential and combinational logic |
