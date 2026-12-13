# Verilog Procedural Assignment

Procedural blocks in Verilog: the `initial` and `always` blocks, how they execute, and the sequential statements (`if`, `case`, `casez`, `casex`) used inside them.

## Table of Contents

- [Procedural Blocks](#procedural-blocks)
- [The `initial` Block](#the-initial-block)
- [Shortcuts in Declarations](#shortcuts-in-declarations)
- [The `always` Block](#the-always-block)
- [Sequential Statements](#sequential-statements)
  - [begin ... end](#begin--end)
  - [if / else](#if--else)
  - [case](#case)
  - [casez and casex](#casez-and-casex)
- [Quick Reference](#quick-reference)

---

## Procedural Blocks

Two kinds of procedural blocks are supported in Verilog:

| Block | Behavior | Used in |
|-------|----------|---------|
| `initial` | Executed **once** at the beginning of simulation | Testbenches only, **cannot be used in synthesis** |
| `always` | A continuous loop that **never terminates** | Testbenches and synthesizable RTL |

A procedural block defines:

- A region of code containing **sequential** statements.
- The statements execute **in the order they are written**.

---

## The `initial` Block

- All statements inside an `initial` statement constitute an **initial block**.
- Multiple statements are grouped inside a `begin ... end` structure.
- The statements start at **time 0** and execute **only once**.
- If there are multiple `initial` blocks, all of them start to execute **concurrently** at time 0.

```
initial
begin
   statement 1;
   statement 2;
   ...
end
```

The `initial` block is typically used to write a **testbench** for simulation. It:

- Specifies the **stimulus** to be applied to the design under test (DUT).
- Specifies how the DUT **outputs are displayed or handled**.
- Specifies the **file where the waveform information is dumped**.

### Example

```verilog
module testbench_example;
  reg a, b, cin, sum, cout;

  initial
    cin = 1'b0;

  initial
  begin
    #5 a = 1'b1; b = 1'b1;
    #5 b = 1'b0;
  end

  initial
    #25 $finish;
endmodule
```

- Three `initial` blocks execute **concurrently**.
- The first block executes at **time 0**.
- The third block terminates the simulation at **25 time units**.

| Time | Event |
|:----:|-------|
| 0 | `cin = 0` |
| 5 | `a = 1`, `b = 1` |
| 10 | `b = 0` |
| 25 | `$finish`: simulation ends |

---

## Shortcuts in Declarations

**`output` and `reg` can be declared together** in the same statement:

```verilog
output reg [7:0] data;      // data is an output and a reg type variable
```

instead of:

```verilog
output [7:0] data;
reg    [7:0] data;
```

**A variable can be initialized when it is declared:**

```verilog
reg clock = 0;
```

instead of:

```verilog
reg clock;
initial clock = 0;
```

---

## The `always` Block

- All behavioral statements inside an `always` statement constitute an **always block**.
- Multiple statements are grouped using `begin ... end`.
- An `always` statement starts at time 0 and executes the statements inside the block **repeatedly, and never stops**.
  - It is used to model a **block of activity that is repeated indefinitely** in a digital circuit.
  - Example: a **clock signal** that is generated continuously.
  - We can specify delays for simulation. In a real circuit, however, the clock generator is active as long as there is power supply.

```
always
begin  ◄──┐
  ...     │   like a loop
  ...     │
end   ────┘
```

### Example: clock generator

```verilog
module generating_clock;
  output reg clk;

  initial
    clk = 1'b0;           // initialized to 0 at time 0

  always
    #5 clk = ~clk;        // toggle after 5 time units

  initial
    #500 $finish;
endmodule
```

```
clock
  1 │         ┌────┐    ┌────┐
    │         │    │    │    │
  0 ┼─────────┘    └────┘    └────  ...
    └─────┬────┬────┬────┬────────► time
         t=0   5   10   15  ... 500
```

- `initial` and `always` blocks can **coexist** within the same Verilog module.
- They all execute **concurrently**: `initial` only **once**, `always` **repeatedly**.
- A delay-driven `always` clock generator like this is for **testbenches only**.

> [!NOTE]
> `output reg clk;` inside a testbench module is only for illustration. A testbench normally has no ports, so `clk` would be declared as a plain `reg clk;`.

### Rules for `always`

- A module can contain **any number** of `always` blocks, all of which execute **concurrently**.
- The `@(event_expression)` part is required for both **combinational** and **sequential** circuit descriptions.

**Basic syntax**

```verilog
always @(event_expression)
begin
  sequential_statement_1;
  sequential_statement_2;
  sequential_statement_3;
  ...
  sequential_statement_n;
end
```

**Examples** (added for reference)

```verilog
// Sequential logic: triggered on the rising clock edge
always @(posedge clk)
  q <= d;

// Combinational logic: triggered when any input changes
always @(*)
  y = a & b;
```

> [!NOTE]
> A delay such as `always #5 clk = ~clk;` is the one case where no `@(...)` event is needed. The delay itself paces the loop, which is why it only works in simulation.

### Only `reg` type variables can be assigned in `initial` / `always`

**Reason**

1. A sequential `always` block executes **only when the event expression triggers**.
2. At other times the block is **doing nothing**.
3. An object being assigned to must therefore **remember the last value assigned** (it is not continuously driven).
4. So only **`reg`** type variables can be assigned within an `always` block.
5. Of course, **any kind of variable** may appear in the event expression.

> [!NOTE]
> In SystemVerilog the `logic` type can also be assigned in procedural blocks. The same reasoning applies: the variable holds its value between assignments.

---

## Sequential Statements

- In Verilog, **one or more** sequential statements can be present inside an `initial` or `always` block.
- The statements are executed **sequentially**.
- Multiple assignment statements inside a `begin ... end` block may execute **sequentially or concurrently**, depending on the type of assignment.

Two types of assignment statement:

| Type | Syntax |
|------|--------|
| Blocking | `a = b + c;` |
| Non-blocking | `a <= b + c;` |

*(Explained in the next lecture.)*

### begin ... end

```verilog
begin
  sequential_statement_1;
  ...
  sequential_statement_n;
end
```

- A number of sequential statements can be grouped together using `begin ... end`.
- If there is only **one** statement (n = 1), `begin ... end` is **not required**.

### if / else

**Simple `if`**

```verilog
if (<expression>)
  sequential_statement;
```

**`if ... else`**

```verilog
if (<expression>)
  sequential_statement;
else
  sequential_statement;
```

**`if ... else if ... else`**

```verilog
if (<expression>)
  seq_statement;
else if (<expression>)
  seq_statement;
else if (<expression>)
  seq_statement;
else
  default_statement;
```

### case

```verilog
case (<expression>)
  expr1:   seq_statement;
  expr2:   seq_statement;
  ...
  exprn:   seq_statement;
  default: default_statement;
endcase
```

- A `case` statement can **replace a complex if-else** statement.

### casez and casex

Two variations of `case`:

| Statement | Treated as "don't care" |
|-----------|-------------------------|
| `casez` | All **`z`** values in the case alternatives or the case expression |
| `casex` | All **`x` and `z`** values in the case item (and expression) |

**Example: `casex`**

```verilog
reg [3:0] state;
integer   next_state;

casex (state)
  4'b1xxx: next_state = 0;
  4'bx1xx: next_state = 1;
  4'bxx1x: next_state = 2;
  4'bxxx1: next_state = 3;
  default: next_state = 0;
endcase
```

**Matching example**

If `state` is `4'b01zx`:

- Item 1 (`1xxx`): MSB is `0`, which is not `1` → **no match**.
- Item 2 (`x1xx`): bit 2 is `1`, and all other bits are don't care → **match**.

So the second expression matches and `next_state = 1`.

> [!WARNING]
> `casex` also treats `x` bits in the **case expression** as don't cares. A stray `x` on a signal can therefore match the wrong item, and simulation can hide a bug that real hardware would show. For synthesizable code, prefer **`casez`** with `?` as the don't care:
>
> ```verilog
> casez (state)
>   4'b1???: next_state = 0;
>   4'b?1??: next_state = 1;
>   4'b??1?: next_state = 2;
>   4'b???1: next_state = 3;
>   default: next_state = 0;
> endcase
> ```
>
> Items are checked top to bottom, so the first match wins. This makes the code a **priority encoder**: if `state = 4'b1111`, the result is `0`.

---

## Quick Reference

| Topic | Key point |
|-------|-----------|
| `initial` | Runs once from time 0, testbench only, not synthesizable |
| `always` | Runs forever, repeats whenever its event triggers |
| Multiple blocks | All `initial` and `always` blocks run concurrently |
| Statements inside a block | Execute in written order |
| Assignment targets | Only `reg` (or `logic`) variables inside procedural blocks |
| `begin ... end` | Needed for more than one statement |
| `output reg` | Declares port and variable type together |
| `reg x = 0;` | Initializes at declaration |
| `case` | Cleaner replacement for long if-else chains |
| `casez` / `casex` | `z` / `x` and `z` act as don't cares |
