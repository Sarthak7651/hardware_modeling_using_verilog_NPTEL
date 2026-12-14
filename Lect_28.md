# Lecture 28: Synthesizable Verilog

The Verilog language has a large number of features, most of which are supported by simulation tools. However, several language constructs are **not supported by synthesis tools**.

- The language subset that can be mapped into hardware by synthesis tools is known as the **synthesizable Verilog subset**.
- Non-synthesizable constructs are best avoided if the objective is to map the design to physical hardware.
- For a **combinational logic circuit**, the output at time $t$ should depend *only* upon the inputs applied at time $t$ (final propagation delay depends on target hardware, so do not use `#` delay controls).

---

## Rules for Combinational Synthesis

1. **Avoid technology-dependent modeling:** Implement functionality rather than explicit timing (do not use `#`).
2. **No feedback loops:** There must not be any feedback path in a combinational circuit.
3. **Complete output specification:** For `if-else` or `case` constructs, the output of the combinational function must be specified for *all* possible input cases.
4. **Consequence of violating rules:** If these rules are not followed, the circuit may be synthesized as **sequential** (e.g., inferring unintended latches or oscillating feedback).

### Why Feedback Breaks Combinational Logic (Oscillation Example)

```text
         +---(Feedback F.B.)---+
         |                     |
         v                     |
    +---------+                |
    |  Gate 1 |---+            |
    +---------+   |            |
   1 ----^        v            |
             +---------+       |
             |  Gate 2 |---+   |
             +---------+   |   |
              0 ---^       v   |
                      +---------+
                      |  Gate 3 |---+---> Output (0 -> 1 -> 0 -> ...)
                      +---------+
```

- When feedback (`F.B.`) exists without clocked storage, transitions propagate continuously (`initial = 0 -> 1 -> 0`), causing **oscillation** where the output never stabilizes (or behaves as an unintended sequential element).

---

## Styles for Modeling Synthesizable Combinational Logic

Combinational logic can be modeled in Verilog using any of the following styles (or interconnected modules combining them):

1. Netlist of Verilog built-in primitives (gate instances such as `and`, `or`, `nand`, `xor`, etc.)
2. Combinational User-Defined Primitives (UDPs) *(not all synthesis tools support UDPs)*
3. Continuous assignments (`assign`)
4. Functions (`function ... endfunction`)
5. Behavioral statements (`always` block)
6. Tasks without event or delay control (`task ... endtask`)
7. Interconnected modules of one or more of the above

---

### (a) As a Gate Netlist

- Synthesized directly in terms of gates from a target technology library and typically optimized during synthesis.

```verilog
module example (x1, x2, x3, x4, y);
  input x1, x2, x3, x4;
  output y;
  wire w1, w2, w3;

  or   (w1, x1, x2);
  or   (w2, x3, x4);
  xor  (w3, x3, x4);
  nand (y, w1, w2, w3);
endmodule
```

### (b) Using Continuous Assignment

- Mapped to gates/cells from the target technology library, with Boolean equations optimized during synthesis.

```verilog
module carry (cout, a, b, c);
  input a, b, c;
  output cout;

  assign cout = (a & b) | (b & c) | (c & a);
endmodule
```

### (c) Using Procedural Blocking Assignment

- All inputs read inside the behavior (here `in0`, `in1`, `sel`) **must** be included in the sensitivity list; otherwise, a **latch will be inferred** at the output.

```verilog
module mux2to1 (f, in0, in1, sel);
  input in0, in1, sel;
  output reg f;

  always @(in0 or in1 or sel)
    if (sel) f = in1;
    else     f = in0;
endmodule
```

### (d) Using Functions in Verilog

- Intended to produce a single-bit or single-value output in Verilog to make code modular and readable.
- Typically called inside `assign` statements; input arguments must appear in the same order as declared.

```verilog
module fulladder (s, cout, a, b, cin);
  input a, b, cin;
  output s, cout;

  assign s    = sum(a, b, cin);
  assign cout = carry(a, b, cin);

  function sum;
    input x, y, z;
    begin
      sum = x ^ y ^ z; // assigned to function name
    end
  endfunction

  function carry;
    input x, y, z;
    begin
      carry = (x & y) | (y & z) | (z & x); // assigned to function name
    end
  endfunction
endmodule
```

### (e) Using Tasks

- Arguments must be specified in the exact order they appear in the `task` declaration.
- Unlike functions, a task can return **more than one output value**.

```verilog
module fulladder (s, cout, a, b, cin);
  input a, b, cin;
  output reg s, cout;

  always @(a or b or cin)
    FA(s, cout, a, b, cin); // task call with list of parameters

  task FA;
    output sum, carry;
    input A, B, C;
    begin
      #2 sum   = A ^ B ^ C; // delay can be specified in simulation tasks, but NOT in functions or synthesis
         carry = (A & B) | (B & C) | (C & A);
    end
  endtask
endmodule
```

---

## Functions vs. Tasks Comparison

| Feature | Function (`function`) | Task (`task`) |
| :--- | :--- | :--- |
| **Calling rules** | Can call another function, **not** a task | Can call both tasks and functions |
| **Simulation time** | Executes in **0 simulation time** | May execute in **non-zero simulation time** |
| **Timing controls** | **Cannot** contain delay (`#`), event (`@`), or timing control statements | **Can** contain delay, event, and timing control statements |
| **Return values** | Always returns a **single value** (via function name) | Can pass **multiple values** via `output` / `inout` arguments |
| **Arguments** | Must have **at least one** `input` argument | Can have **zero or more** `input`, `output`, or `inout` arguments |

---

## Construct Summary: Synthesizable vs. Non-Synthesizable

### Constructs to Avoid for Combinational Synthesis
- Edge-dependent event control (`posedge` / `negedge`)
- Combinational feedback loops
- Procedural or continuous assignments containing delay controls (`#`)
- Procedural loops with timing controls
- Data-dependent loops
- Sequential User-Defined Primitives (UDPs)
- Miscellaneous simulation constructs (`fork ... join`, `wait`, `disable`, etc.)

### Synthesizable Verilog Constructs
- `module ... endmodule`
- Instantiation of synthesizable modules
- `always` construct
- `assign` construct
- Built-in gate primitives (`and`, `or`, `nand`, `nor`, `xor`, `xnor`, `not`, `buf`)
- Combinational UDPs only
- `parameter` statements
- `function` and `task` (without timing/delay controls)
- `for` loops (with static/constant bounds)
- Blocking (`=`) and non-blocking (`<=`) assignments
- `if-else`, `case`, `casez`, `casex`
- Bit-select and part-select of vectors
- Almost all standard arithmetic, logical, bitwise, relational, and shift operators

### Non-Synthesizable Constructs
- `initial` construct
- Delays (`#`) in assignments and testbenches
- `time` construct
- `real` data type
- Case equality/inequality operators (`===` and `!==`)
- `fork ... join` construct
- `force ... release` construct
- Variable bounds in loop control
