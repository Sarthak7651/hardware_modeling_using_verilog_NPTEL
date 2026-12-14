# Lecture 29: Some Recommended Verilog Practices

Following consistent naming, formatting, and coding conventions improves readability, prevents subtle synthesis mismatches (such as unintended latches or width bugs), and simplifies team collaboration.

---

## 1. Naming Conventions

### File Naming
- A file must contain **only one design unit**, enclosed within a single `module ... endmodule` construct.
- A Verilog source file must have the `.v` extension.

### Naming of Variables, Signals, and Other Objects
- Names must be composed only of **alphanumeric characters or underscores (`_`)**.
- Names must start with a **letter**, never a number or an underscore.
- All names must be **unique irrespective of case** (to avoid collisions in case-insensitive tools).
- **`parameter` and constant names:** Must be in **UPPERCASE** (e.g., `PI`, `DELAY`) and describe the purpose of the constant (e.g., `REG_ENABLE`).
- **Signal and variable names:** Must be in **lowercase** and be meaningful.
- **Construct names** (modules, functions, tasks): Must also be meaningful and descriptive.
- **Multi-word names:** Separate words using underscores (e.g., `load_input`).
- **Active-low signals:** Use the suffix `_b` (e.g., `clear_b`).
- **Clock signals:** Signals used for clocking that do not already include `clock` or `clk` in their name must use the suffix `_clk` (e.g., `bus_clk` indicates `bus` is a clock signal).
- **Bus grouping:** Unrelated signals must not be bundled into the same bus.

### Bus Concatenation Example (Instruction Word)

```text
  27      22 21    16 15                0
 +----------+--------+-------------------+
 |  OPCODE  |  REGIS |      OPERAND      |
 +----------+--------+-------------------+
    6 bits    6 bits        16 bits        = 28-bit INSTR
```

```verilog
reg  [5:0]  opcode;
reg  [0:5]  regis;
reg  [15:0] operand;
wire [27:0] instr;

assign instr = {opcode, regis, operand};
```

---

## 2. Comments

- Once your code is functioning properly, add clear comments explaining the design intent so both you and other engineers in the company can easily understand and maintain it.
- Prefer single-line comments (`// ...`) over multi-line block comments (`/* ... */`).

---

## 3. Coding Style

- Write code with proper indentation in a clean, tabular format.
- Use a **constant indentation of 2 to 4 spaces** for alignment; **do not use tab stops** (tab width interpretation varies across editors and systems).
- Use spaces and blank lines to improve code readability.
- **One statement per line:** A single line must not contain more than one Verilog statement.
- Keep line length under **80 characters** to prevent awkward line wraps.
- **Port declarations:** Declare **one port per line**, followed by a descriptive comment for each port.

### Statement Formatting Example

```verilog
// Avoid multiple statements on one line:
a = b + c;  x = a - 5;

// Recommended (one statement per line):
a = b + c;
x = a - 5;
```

---

## 4. Module Partitioning

- Partition complex designs into smaller, well-defined modules to **reduce complexity** and **minimize the chance of design errors**.

---

## 5. General Coding Techniques

1. **Use 1-bit boolean expressions in conditions:**
   - The expression inside an `if (...)` condition should evaluate to a **1-bit value**.
   - For example, if `status` is a multi-bit vector (`wire [1:0] status;`), `if (status)` treats any non-zero value (`01`, `10`, `11`) as true, which can obscure intent. Instead, write an explicit comparison such as `if (status > 0)` or `if (bus > 0)`.

   ```verilog
   // Avoid multi-bit implicit truth check:
   if (bus) data_avail = 1;

   // Recommended explicit 1-bit comparison:
   if (bus > 0) data_avail = 1;
   ```

2. **Do not assign signals to `'x`:**
   - Avoid assigning unknown (`'x`) values in RTL code intended for synthesis.

   ```verilog
   // Do NOT use:
   b = a || 'x;
   ```

3. **Do not infer latches in functions:**
   - A `function` is meant to synthesize purely **combinational logic**; ensure every execution path assigns a value to the function output.

4. **Match operand sizes:**
   - Ensure left-hand and right-hand operand bit widths match (e.g., avoid mismatched assignments between `wire [5:0] a;` and `reg [9:0] b;` without explicit sizing/extension).

5. **Use parentheses in complex expressions:**
   - Use explicit parentheses to clarify operator precedence and prevent unintended evaluation order.
