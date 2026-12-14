# Lecture 31: Modeling a Register Bank (Register File)

A **register bank** (or **register file**) is a group of registers, any of which can be randomly accessed.
- Commonly used in processors to store user-accessible registers (for example, in the **MIPS32** processor, there are thirty-two 32-bit registers referred to as `R0`, `R1`, ..., `R31`).
- Can be implemented in Verilog either as **independent registers** or as a **two-dimensional array of registers** (similar to memory).
- Register banks often allow **concurrent accesses**: MIPS32 allows **2 register reads** and **1 register write** every clock cycle (assuming the same register is not read and written simultaneously).

---

## Register Bank Architecture ($32 \times 32$)

```text
   Read Port 1:
     Source Reg 1 (5 bits) ====>+------------------+
     Reg Data 1 (32 bits)  <====|                  |<==== Destination Reg (5 bits)
                                |  REGISTER BANK   |        (Write Port)
   Read Port 2:                 |     32 x 32      |
     Source Reg 2 (5 bits) ====>|                  |<==== Register Data (32 bits)
     Reg Data 2 (32 bits)  <====+------------------+        (Write Port)
```

- **Read Port 1 & Read Port 2:** Each takes a 5-bit register number (`sr1`, `sr2`) selecting which of the 32 registers to read, and outputs a 32-bit data word (`rdData1`, `rdData2`).
- **Write Port:** Takes a 5-bit destination register address (`dr`), a 32-bit input word (`wrData`), and a `write` enable synchronized to `clk`.

---

## Implementation 1: $4 \times 32$ Register File Using Discrete Registers

When the number of registers is small (e.g., 4 registers `R0`, `R1`, `R2`, `R3`, requiring 2-bit register addresses `sr1`, `sr2`, `dr`), discrete registers with `case` statements can be used.

### Version 1: Using `always @(*)` with `case` Statements (`regbank_v1`)

```verilog
// 4 x 32 register file
module regbank_v1 (rdData1, rdData2, wrData, sr1, sr2, dr, write, clk);
  input clk, write;
  input [31:0] wrData;
  input [1:0] sr1, sr2, dr; // 2-bit source and destination register addresses
  output reg [31:0] rdData1, rdData2;

  reg [31:0] R0, R1, R2, R3;

  // Read Port 1
  always @(*) begin
    case (sr1)
      0: rdData1 = R0;
      1: rdData1 = R1;
      2: rdData1 = R2;
      3: rdData1 = R3;
      default: rdData1 = 32'hxxxxxxxx;
    endcase
  end

  // Read Port 2
  always @(*) begin
    case (sr2)
      0: rdData2 = R0;
      1: rdData2 = R1;
      2: rdData2 = R2;
      3: rdData2 = R3;
      default: rdData2 = 32'hxxxxxxxx;
    endcase
  end

  // Synchronous Write Port
  always @(posedge clk) begin
    if (write) begin
      case (dr)
        0: R0 <= wrData;
        1: R1 <= wrData;
        2: R2 <= wrData;
        3: R3 <= wrData;
      endcase
    end
  end
endmodule
```

> **Note:** Modeling with discrete register variables (`R0`, `R1`, ...) is feasible only when the number of registers is small.

---

### Version 2: Using Continuous `assign` Statements for Read Ports (`regbank_v2`)

```verilog
module regbank_v2 (rdData1, rdData2, wrData, sr1, sr2, dr, write, clk);
  input clk, write;
  input [31:0] wrData;
  input [1:0] sr1, sr2, dr;
  output [31:0] rdData1, rdData2;

  reg [31:0] R0, R1, R2, R3;

  assign rdData1 = (sr1 == 0) ? R0 :
                   (sr1 == 1) ? R1 :
                   (sr1 == 2) ? R2 :
                   (sr1 == 3) ? R3 : 0;

  assign rdData2 = (sr2 == 0) ? R0 :
                   (sr2 == 1) ? R1 :
                   (sr2 == 2) ? R2 :
                   (sr2 == 3) ? R3 : 0;

  always @(posedge clk) begin
    if (write) begin
      case (dr)
        0: R0 <= wrData;
        1: R1 <= wrData;
        2: R2 <= wrData;
        3: R3 <= wrData;
      endcase
    end
  end
endmodule
```

---

## Implementation 2: $32 \times 32$ Register File Using a Register Array

For larger register banks (such as $32 \times 32$), declaring a memory-style array `reg [31:0] regfile [0:31];` is clean, scalable, and concise.

### Version 3: Without Reset (`regbank_v3`)

```verilog
// 32 x 32 Register file
module regbank_v3 (rdData1, rdData2, wrData, sr1, sr2, dr, write, clk);
  input clk, write;
  input [4:0] sr1, sr2, dr; // 5-bit source and destination register addresses
  input [31:0] wrData;
  output [31:0] rdData1, rdData2;

  reg [31:0] regfile;

  assign rdData1 = regfile[sr1];
  assign rdData2 = regfile[sr2];

  always @(posedge clk)
    if (write) regfile[dr] <= wrData;
endmodule
```

---

### Version 4: With Synchronous `reset` (`regbank_v4`)

Adding a synchronous `reset` clears all 32 registers to `0` on `posedge clk` using a `for` loop.

```verilog
// 32 x 32 Register file with synchronous reset
module regbank_v4 (rdData1, rdData2, wrData, sr1, sr2, dr, write, reset, clk);
  input clk, write, reset;
  input [4:0] sr1, sr2, dr;
  input [31:0] wrData;
  output [31:0] rdData1, rdData2;

  integer k;
  reg [31:0] regfile;

  assign rdData1 = regfile[sr1];
  assign rdData2 = regfile[sr2];

  always @(posedge clk) begin
    if (reset) begin
      for (k = 0; k < 32; k = k + 1) begin
        regfile[k] <= 0;
      end
    end
    else begin
      if (write)
        regfile[dr] <= wrData;
    end
  end
endmodule
```

---

## Testbench for $32 \times 32$ Register File (`regbank_v4`)

```verilog
module regfile_test;
  reg [4:0] sr1, sr2, dr;
  reg [31:0] wrData;
  reg write, reset, clk;
  wire [31:0] rdData1, rdData2;
  integer k;

  regbank_v4 REG (rdData1, rdData2, wrData, sr1, sr2, dr, write, reset, clk);

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile ("regfile.vcd");
    $dumpvars (0, regfile_test);
    #1 reset = 1; write = 0;
    #5 reset = 0;
  end

  initial begin
    #7
    for (k = 0; k < 32; k = k + 1) begin
      dr = k;
      wrData = 10 * k;
      write = 1;
      #10 write = 0;
    end

    #20
    for (k = 0; k < 32; k = k + 2) begin
      sr1 = k;
      sr2 = k + 1;
      #5;
      $display ("reg[%2d] = %d, reg[%2d] = %d", sr1, rdData1, sr2, rdData2);
    end

    #2000 $finish;
  end
endmodule
```
