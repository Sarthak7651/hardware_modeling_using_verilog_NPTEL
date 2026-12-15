# Lect-21: Verilog Test Bench

## Overview of a Verilog Test Bench
- A Verilog procedural block that executes only once.
- Used for **simulation** (not for synthesis).
- A test bench (TB) generates clock, reset, and the required test vectors for a given Design Under Test (DUT).
- The TB can monitor the DUT output and present it in a way specified by the creator:
  - Print the value of signal lines.
  - Dump the values into a file from where the waveform can be viewed.
- The inputs of the DUT need to be connected to the TB.
- The outputs of the DUT need to also be connected to the TB.
- The TB uses the `initial` procedural block that executes only once.
- It can also use `always` for generating some test inputs, like a clock.

### Block Diagram
```text
              +---------+
  stimulus    |         |    monitor
  ----------->|   DUT   |------------->
              +---------+
```

---

## Example: DUT and Test Bench

### Design Under Test (DUT)
```verilog
module example (A, B, C, D, E, F, Y);
  input A, B, C, D, E, F;
  output Y;
  wire t1, t2, t3, Y;

  nand #1 G1 (t1, A, B);
  and  #2 G2 (t2, C, ~B, D);
  not  #1 G3 (t3, E, F);
  nand #1 G4 (Y, t1, t2, t3);
endmodule
```

### Test Bench (`tb_Example`)
```verilog
module TB; // tb_Example
  reg A, B, C, D, E, F; // because we are assigning some value to it
  wire Y;

  example DUT (A, B, C, D, E, F, Y); // instantiation

  initial begin
    $monitor ($time, " A=%b, B=%b, C=%b, D=%b, E=%b, F=%b, Y=%b", A, B, C, D, E, F, Y);
    #5 A = 1; B = 0; C = 0; D = 1; E = 0; F = 0;
    #5 A = 0; B = 0; C = 1; D = 1; E = 0; F = 0;
    #5 A = 1; C = 0;
    #5 F = 1;
    #5 $finish;
  end
endmodule
```

---

## Rules for Writing a Test Bench
- Create a dummy template.
- Declare inputs to the Design Under Test (DUT) as `reg` and the outputs as `wire`.
  - Because we have to initialize the DUT inputs inside a procedural block (typically `initial`), where only `reg`-type variables can be assigned.
- Instantiate the DUT.
- **Initialization and monitoring:**
  - Assign some known values to the DUT inputs.
  - Monitor the DUT outputs for function verification.
- **For a synchronous sequential circuit:**
  - We need some clock generation logic.
  - Various ways to specify a clock signal.
- A TB can include various simulator directives:
  - `$display`, `$monitor`, `$dumpfile`, `$dumpvars`, `$finish`, etc.

---

## Simulator Directives

### `$display("<format>", expr1, expr2, ...)`
- Used to print the immediate value of the text or variable to `stdout`.
- Syntax is very similar to `printf` in C.
- Additional format specifiers are supported, like:
  - `%b` -> binary
  - `%h` -> hexadecimal

#### Example
```verilog
reg a;
integer b;
reg [7:0] c; // hexadecimal

$display ("%b %d %h", a, b, c); // a + b, a * b, c
```

### `$monitor ("<format>", var1, var2, ...)`
- Similar in syntax to `$display`, but does not print immediately.
- It will print the value(s) whenever the value of **some variable(s)** in the given list changes (at least one variable value changes).
- Has the functionality of **event-driven print**.

#### Example
```verilog
$monitor ("%d %b %b", $time, a, b);
//                     ^-- simulation time
// Executes only once; whenever any variable changes, it prints output.
```

### `$finish`
- Terminates the simulation.
  - `#100 $finish;` (vs. `$stop`, which stops the simulation so it can resume).

### `$dumpfile (<filename>)`
- Specifies the file that will be used for storing values of the selected variables so that they can be graphically visualized later.
- The file typically has an extension `.vcd` (**Value Change Dump**) and contains information about any value change on the selected variables.

### `$dumpvars`
- Stops the dumping of variables. All variables are dumped with an `x` value, and the next change of a variable will not be dumped.

### `$dumpon`
- This directive starts previously stopped dumping of variables.

#### Example Timeline (`$dumpoff` and `$dumpon`)
```verilog
initial
  #100 $dumpoff;

initial
  #150 $dumpon;
```
```text
  x (dumpoff)     ✓ (dumpon)
  ------|---------------|---------> time
       100             150
```

### `$dumpvars (level, list_of_variables_or_modules)`
- Specifies which variables should be dumped to the `.vcd` file.
- Both parameters are optional. If both are omitted, all variables are dumped.
- If `level = 0`, then all variables within the modules from the list will be dumped. If any module from the list contains module instances, then all variables from those modules will also be dumped.
- If `level = 1`, then only listed variables and variables of listed modules will be dumped.

### `$dumpall`
- The current values of all variables will be written to the file, irrespective of whether there has been any change in their value or not.

### `$dumplimit (<filesize>)`
- Used to set the maximum size of the `.vcd` file.

#### `$dumpvars` Examples
- `$dumpvars (0, module1, module2)` -> all variables will dump.
- `$dumpvars (1, a, b, c, d)` -> only listed variables will dump.
- `$dumpvars (0, testbench)` -> dumps all variables under `testbench`.

---

## Complete Example: 2-Bit Inequality Checker

### Comparator Module
```verilog
// * 2-bit inequality checker
// * timescale instructions / loops
module comparator (x, y, z);
  input [1:0] x, y;
  output z;

  assign z = (x[0] & ~y[0] & ~x[1]) |
             (~x[0] & y[0] & ~x[1] & ~y[0]) | // check parentheses per circuit
             (~x[1] & ~y[0] & x[1] & ~y[0]) |
             (~x[0] & y[0] & ~x[1] & ~y[1]);
endmodule
```

### Comparator Test Bench
```verilog
module testbench;
  reg [1:0] x, y;
  wire z;

  comparator c2 (~x[x], ~y[y], ~z[z]); // check port connections for your instantiation

  initial begin
    $dumpfile ("comp.vcd");
    $dumpvars (0, testbench);

    x = 2'b01; y = 2'b00;
    #10 x = 2'b10; y = 2'b10;
    #10 x = 2'b01; y = 2'b11;
  end

  initial begin
    $monitor ("\%d x=\%2b y=\%2b z=\%2b", $time, x, y, z);
  end
endmodule
```
````[cite: 1, 2, 3, 4]

*(Note on the 2-bit inequality checker code[cite: 4]: the handwritten boolean expression and `c2` port connections contain a few handwriting/transcription quirks—let me know if you'd like me to verify or clean up the exact boolean logic and port mapping!)*

Would you like help refining the boolean expression in the comparator example, or organizing this into a `README.md` with a table of contents?
