# Lecture-22: Verilog Test Bench Examples & Simulation

## 1. Full Adder (FA) & Test Bench Variations

### Full Adder Module
```verilog
module FA (s, co, a, b, c);
  input a, b, c;
  output s, co;

  assign s = a ^ b ^ c;
  assign co = (a & b) | (b & c) | (c & a);
endmodule
```

### Method 1: Using `$monitor`
```verilog
module testbench;
  reg a, b, c;
  wire sum, cout;

  full_adder FA (sum, cout, a, b, c); // note: module name in notes is FA / full_adder

  initial begin
    $monitor ($time, " a=%b, b=%b, c=%b, sum=%b, cout=%b", a, b, c, sum, cout);
    #5 a = 0; b = 0; c = 1;
    #5 b = 1;
    #5 a = 1;
    #5 a = 0; b = 0; c = 0;
    #5 $finish;
  end
endmodule
```

#### Expected Simulation Output
```text
T=5 , a=0, b=0, c=1, sum=1, cout=0
T=10, a=0, b=1, c=1, sum=0, cout=1
T=15, a=1, b=1, c=1, sum=1, cout=1
T=20, a=0, b=0, c=0, sum=0, cout=0
```

### Method 2: Using `$display`
```verilog
module testbench;
  reg a, b, c;
  wire sum, cout;

  full_adder FA (sum, cout, a, b, c);

  initial begin
    a = 0; b = 0; c = 1; #5;
    $display ("T=%2d, a=%b, b=%b, c=%b, sum=%b, cout=%b", $time, a, b, c, sum, cout);

    b = 1; #5;
    $display ("T=%2d, a=%b, b=%b, c=%b, sum=%b, cout=%b", $time, a, b, c, sum, cout);

    a = 1; #5;
    $display ("T=%2d, a=%b, b=%b, c=%b, sum=%b, cout=%b", $time, a, b, c, sum, cout);

    a = 0; b = 0; c = 0; #5;
    $display ("T=%2d, a=%b, b=%b, c=%b, sum=%b, cout=%b", $time, a, b, c, sum, cout);

    #5 $finish;
  end
endmodule
```

### Method 3: Exhaustive Testing with a `for` Loop & VCD Dump
```verilog
module testbench;
  reg a, b, c;
  wire sum, cout;
  integer i;

  full_adder FA (sum, cout, a, b, c);

  initial begin
    $dumpfile ("fulladder.vcd");
    $dumpvars (0, testbench);

    for (i = 0; i < 8; i = i + 1) begin
      {a, b, c} = i; #5;
      $display ("T=%2d, a=%b, b=%b, c=%b, sum=%b, cout=%b", $time, a, b, c, sum, cout);
    end

    #5 $finish;
  end
endmodule
```

### Running with Icarus Verilog (`iverilog`) & GTKWave
- Files: `fa.v`, `fa_test.v`
- Commands:
  ```bash
  iverilog -o adder fa.v fa_test.v   # 'adder' is the output executable filename
  vvp adder                          # runs simulation and generates VCD output
  gtkwave fulladder.vcd              # opens waveform viewer
  ```

---

## 2. Example: 4-Bit Shift Register

### Shift Register Module
```verilog
// Ex: 4-bit shift register
module shiftregister_4bit (clock, clear, A, E);
  input clock, clear, A;
  output reg E;
  reg B, C, D;

  always @(posedge clock or negedge clear) begin
    if (!clear) begin
      B <= 0; C <= 0; D <= 0; E <= 0;
    end
    else begin
      E <= D;
      D <= C;
      C <= B;
      B <= A;
    end
  end
endmodule
```

### Block & Timing Notes
```text
  A ---> [ B ] ---> [ C ] ---> [ D ] ---> [ E ]
(1100 ->)
```
- `A` must be stable / applied before the `clk` rising edge.

### Shift Register Test Bench (`shift_test`)
```verilog
module shift_test;
  reg clk, clr, in;
  wire out;
  integer i;

  shiftreg_4bit SR (clk, clr, in, out);

  initial begin
    clk = 1'b0;
    #2 clr = 0;
    #5 clr = 1;
  end

  always #5 clk = ~clk;

  initial begin
    #2;
    repeat (2) begin // Repeat below values 2 times
      #10 in = 0;
      #10 in = 0;
      #10 in = 1;
      #10 in = 1;
    end
  end

  initial begin
    $dumpfile ("shifter.vcd");
    $dumpvars (0, shift_test);
    #200 $finish;
  end
endmodule
```

#### Timing Sketch Reference
```text
clk : _/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_
      0  5 10 15 20 25 30
clr : xx\______________________ (clear asserted at t=2, released at t=7)
in  : -----[ 12 ][ 22 ][ 32 ][ 42 ] (input transitions at t=12, 22, 32, 42)
```

---

## 3. Example: 7-Bit Binary Counter

### Counter Module
```verilog
// 7-bit binary counter (note: N=7 gives [0:7], i.e., 8 bits)
module counter (clear, clock, count);
  parameter N = 7;
  input clear, clock;
  output reg [0:N] count;

  always @(negedge clock)
    if (clear)
      count <= 0;
    else
      count <= count + 1;
endmodule
```

### Counter Test Bench (`test_counter`)
```verilog
module test_counter;
  reg clk, clr;
  wire [7:0] out;

  counter CNT (clr, clk, out);

  initial clk = 1'b0;

  always #5 clk = ~clk;

  initial begin
    clr = 1'b1;
    #15 clr = 1'b0;
    #200 clr = 1'b1;
    #10 $finish;
  end

  initial begin
    $dumpfile ("counter.vcd");
    $dumpvars (0, test_counter);
    $monitor ($time, " count: %d", out);
  end
endmodule
```

---

## 4. Automatic Verification of Output

### Full Adder DUT
```verilog
module fulladder (a, b, c, s, cout);
  input a, b, c;
  output s, cout;

  assign s = a ^ b ^ c;
  assign cout = (a & b) | (c & (a ^ b));
endmodule
```

### Self-Checking Test Bench (`fulladder_test`)
```verilog
module fulladder_test;
  reg a, b, c;
  wire s, cout;
  integer correct;

  fulladder FA (a, b, c, s, cout);

  initial begin
    correct = 1;

    #5 a = 1; b = 1; c = 0; #5;
    if ((s != 0) || (cout != 1))
      correct = 0;

    #5 a = 1; b = 1; c = 1; #5;
    if ((s != 1) || (cout != 1))
      correct = 0;

    #5 a = 0; b = 1; c = 0; #5;
    if ((s != 1) || (cout != 0))
      correct = 0;

    #5 $display ("%d", correct);
    // Shall display 1 if outputs are correct, and display 0 otherwise.
  end
endmodule
```

---

## 5. Generating Random Test Vectors

### 8-Bit Adder Module
```verilog
module adder (out, cout, a, b);
  input [7:0] a, b;
  output [7:0] out;
  output cout;

  assign #5 {cout, out} = a + b;
endmodule
```

### Using `$random`
- The system task `$random` can be used to generate a random number.
- Syntax: `$random (<seed>)`
- The value of `<seed>` is optional and is used to ensure that the same sequence of random numbers is generated each time the test is run.

### Random Vector Test Bench (`test_adder`)
```verilog
module test_adder;
  reg [7:0] a, b;
  wire [7:0] sum;
  wire cout;
  integer myseed;

  adder ADD (sum, cout, a, b);

  initial myseed = 15;

  initial begin
    repeat (5) begin
      a = $random (myseed);
      b = $random (myseed);
      #10; // note: added for propagation delay (#5 in DUT) if needed before display
      $display ("T:\%3d, a:\%h, b:\%h, sum:\%h", $time, a, b, sum);
    end
  end
endmodule
```
````[cite: 5, 6, 7, 8, 9]

*(Note: I kept your handwritten module names and code structure intact while fixing small syntax slips like missing semicolons or module name mismatches in comments so the code is clean and readable[cite: 5, 6, 7, 8, 9].)*

Would you like me to combine Lect 21 and Lect 22 into a single structured Markdown file or fix any of the module instantiation names so every snippet compiles out-of-the-box?
