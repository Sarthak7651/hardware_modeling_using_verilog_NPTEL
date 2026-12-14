# Lect-24: FSM Design Examples

## 1. Ex-2: Serial Parity Detector
- A continuous stream of bits is fed to a circuit in synchronism with a clock[cite: 14].
- The circuit will be generating a bit stream as output, where `0` will indicate **"even number of 1s seen so far"** and a `1` will indicate **"odd number of 1s seen so far"**[cite: 14].
- This is a **Moore machine**[cite: 14].

### State Diagram
```text
        0/0            1/1            0/1
       +---+          ---->          +---+
       |   v         /               |   v
     (( EVEN )) -----+               (( ODD ))
       ^             \               ^
       |              <----          |
       +---------------+ 1/0         +---+ 1/1 (self-loop on ODD)
      (initial state)
```

### Initial Verilog Implementation (with Latch Note)
```verilog
module parity_gen (x, clk, z);
  input x, clk;
  output reg z; // single bit

  reg even_odd; // machine state
  parameter EVEN = 0, ODD = 1;

  always @(posedge clk) begin
    case (even_odd)
      EVEN: begin
        z <= x ? 1 : 0;
        even_odd <= x ? ODD : EVEN;
      end
      ODD: begin
        z <= x ? 0 : 1;
        even_odd <= x ? EVEN : ODD;
      end
      default: even_odd <= EVEN;
    endcase
  end
endmodule
```
> **Note:** This initial design will cause the synthesis tool to generate a **latch** for the output `z` (and `even_odd`)[cite: 15].

### Improved Split-Block Verilog Implementation (Moore Style)
```verilog
module parity_gen_moore (x, clk, z);
  input x, clk;
  output reg z;

  reg even_odd;
  parameter EVEN = 0, ODD = 1;

  always @(posedge clk) begin
    case (even_odd)
      EVEN: even_odd <= x ? ODD : EVEN;
      ODD:  even_odd <= x ? EVEN : ODD;
      default: even_odd <= EVEN;
    endcase
  end

  always @(even_odd) begin
    case (even_odd)
      EVEN: z = 0;
      ODD:  z = 1;
    endcase
  end
endmodule
```

### Parity Test Bench (`test_parity`)
```verilog
module test_parity;
  reg clk, x;
  wire z;

  parity_gen PAR (x, clk, z);

  initial begin
    $dumpfile ("parity.vcd");
    $dumpvars (0, test_parity);
    clk = 1'b0;
  end

  always #5 clk = ~clk;

  initial begin
    #2  x = 0; #10 x = 1; #10 x = 1; #10 x = 1;
    #10 x = 0; #10 x = 1; #10 x = 1; #10 x = 0;
    #10 x = 0; #10 x = 1; #10 x = 1; #10 x = 0;
    #10 $finish;
  end
endmodule
```

---

## 2. Ex-3: Overlapping Sequence Detector (`0110`)
1. A circuit accepts a serial bit input `x` and produces output `z`[cite: 16].
2. When the bit pattern **`0110`** appears in the input, output `z = 1`; at all other times `z = 0`[cite: 16].
3. **Overlapping occurrences** of the pattern are also detected[cite: 16].
4. This is a **Mealy machine**[cite: 16].

### Sample Trace
```text
x : 0 1 1 0 1 1 0
z : 0 0 0 1 0 0 1
```

### State Diagram
```text
           1/0          1/0          0/1
  reset -> (S0) --0/0--> (S1) --1/0--> (S2) --1/0--> (S3)
            ^ ^           |            |            |
            | +--- 1/0 ---+            +--- 0/0 ----+
            +-------------- 0/0 -------------------+
```

### Block Diagram
```text
           +-------------+       +-----+
PI (x) --->| Next State  |--NS-->| F/F |--PS--+
           | Logic       |       +-----+      |
PS --------+-------------+         ^          |
                                  clk         |
PI (x) ---+                                   |
          v                                   |
        +-------------+                       |
        | Output      |                       |
        | Logic       |<----------------------+
        +-------------+
               |
               v
              PO (z)
```

### Sequence Detector Verilog Code (`seq_detector`)
```verilog
module seq_detector (x, clk, reset, z);
  input x, clk, reset;
  output reg z;

  parameter S0 = 0, S1 = 1, S2 = 2, S3 = 3;
  reg [0:1] PS, NS;

  always @(posedge clk or posedge reset) begin
    if (reset)
      PS <= S0;
    else
      PS <= NS;
  end

  always @(PS, x) begin
    case (PS)
      S0: begin
        z = x ? 0 : 0;
        NS = x ? S0 : S1;
      end
      S1: begin
        z = x ? 0 : 0;
        NS = x ? S2 : S1;
      end
      S2: begin
        z = x ? 0 : 0;
        NS = x ? S3 : S1;
      end
      S3: begin
        z = x ? 0 : 1;
        NS = x ? S0 : S1;
      end
    endcase
  end
endmodule
```

### Sequence Detector Test Bench (`test_sequence`)
```verilog
module test_sequence;
  reg clk, x, reset;
  wire z;

  seq_detector SEQ (x, clk, reset, z);

  initial begin
    $dumpfile ("sequence.vcd");
    $dumpvars (0, test_sequence);
    clk = 1'b0;
    reset = 1'b1;
    #15 reset = 1'b0;
  end

  always #5 clk = ~clk;

  initial begin
    #12 x = 0; #10 x = 0; #10 x = 1; #10 x = 1;
    #10 x = 0; #10 x = 1; #10 x = 1; #10 x = 0;
    #10 x = 0; #10 x = 1; #10 x = 1; #10 x = 0;
    #10 $finish;
  end
endmodule
```

---

## 3. Ex-4: Sequence Detector for `"101010"`
- Detect the sequence **`101010`** (`1 0 1 0 1 0`)[cite: 17].

### State Diagram Sketch
```text
(S0) --1/0--> (S1) --0/0--> (S2) --1/0--> (S3) --0/0--> (S4) --1/0--> (S5)
                                                           ^            |
                                                           +--- 0/1 ----+
```

---

## 4. Serial Adder Example
- Example addition (16-bit serial adder concept)[cite: 17]:
  ```text
  A : 0 1 1 0
  B : 0 0 1 0
  ---------
  S : 1 0 0 0
  ```
- Block: `SA` with serial inputs `A` and `B`, clock `clk`, and serial sum output `S`[cite: 17].
- State represents **CARRY** (`ZERO` and `ONE`)[cite: 17]:
  ```text
           00/0                 00/1
          +----+               ---->
  reset ->|ZERO| --------------+   (ZERO)
          +----+ <--------------
            ^ ^       11/0
            | |
         01/1 | 10/1
            | |
            + +--- (ONE) (self-loops on ONE: 01/0, 10/0, 11/1)
  ```
