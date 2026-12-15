# Lecture 34: Complex 4-Stage Pipeline with Two-Phase Clocking

## Problem Specification

- **Inputs:** Three 4-bit register addresses (`rs1`, `rs2`, `rd`), a 4-bit ALU function code (`func`), an 8-bit memory address (`addr`), and two clock phases (`clk1`, `clk2`)[cite: 32, 33, 34].
- **Stage 1:** Read two 16-bit operands from the register bank at addresses `rs1` and `rs2` into `L12_A` and `L12_B` (forwarding `rd`, `func`, and `addr`)[cite: 32, 34].
- **Stage 2:** Perform an ALU operation on `L12_A` and `L12_B` according to `L12_func` and store the result in `L23_Z` (forwarding `rd` and `addr`)[cite: 32, 34].
- **Stage 3:** Write `L23_Z` into the register specified by `L23_rd`, and forward `L23_Z` and `L23_addr` to `L34_Z` and `L34_addr`[cite: 32, 34].
- **Stage 4:** Write `L34_Z` into memory at location `L34_addr`[cite: 32, 34].

### Architectural Assumptions
- **Register bank:** $16 \times 16$-bit registers (`0` to `15`), requiring 4-bit addresses (`rs1`, `rs2`, `rd`), supporting 2 reads and 1 write per cycle[cite: 32].
- **Memory:** Organized as $256 \times 16$ bits (`0` to `255`), requiring an 8-bit address (`addr`), with 16-bit data words[cite: 32, 33, 34].

```text
  rs1 (4-bit) --->+------------------+
  rs2 (4-bit) --->|  Register Bank   |---> 16-bit A, B ---> ALU ---> Z ---> Reg[rd]
  rd  (4-bit) --->|  (16 x 16-bit)   |                                      |
                  +------------------+                                      v
  addr (8-bit) -----------------------------------------------------> Memory (256 x 16)
```[cite: 32, 33, 34]

---

## ALU Function Encoding (`func`)

| `func` (4-bit) | Mnemonic | Operation |
| :---: | :---: | :--- |
| `0000` (`0`) | `ADD` | $Z = A + B$[cite: 33, 34] |
| `0001` (`1`) | `SUB` | $Z = A - B$[cite: 33, 34] |
| `0010` (`2`) | `MUL` | $Z = A \times B$[cite: 33, 34] |
| `0011` (`3`) | `SELA` | $Z = A$[cite: 33, 34] |
| `0100` (`4`) | `SELB` | $Z = B$[cite: 33, 34] |
| `0101` (`5`) | `AND` | $Z = A \ \& \ B$[cite: 33, 34] |
| `0110` (`6`) | `OR` | $Z = A \ \vert \ B$[cite: 33, 34] |
| `0111` (`7`) | `XOR` | $Z = A \ \hat{} \ B$[cite: 33, 34] |
| `1000` (`8`) | `NEGA` | $Z = -A$[cite: 33, 34] |
| `1001` (`9`) | `NEGB` | $Z = -B$[cite: 33, 34] |
| `1010` (`10`) | `SRA` | $Z = A \gg 1$ (shift right)[cite: 33, 34] |
| `1011` (`11`) | `SLA` | $Z = A \ll 1$ (shift left)[cite: 33, 34] |

---

## Clocking Issue & Two-Phase Clocking

To avoid race conditions between adjacent pipeline stages without relying on single-edge hazards:
- **Option A:** Use master-slave flip-flops in inter-stage latches[cite: 33].
- **Option B:** Use a **non-overlapping two-phase clock** (`clk1` and `clk2`) across consecutive stages[cite: 33]:
  - Stage 1 updates on `posedge clk1`[cite: 34].
  - Stage 2 updates on `negedge clk2`[cite: 34].
  - Stage 3 updates on `posedge clk1`[cite: 34].
  - Stage 4 updates on `negedge clk2`[cite: 34].

```text
  clk1:  _|-|_|-|_|-|_|-|_|-|_
  clk2:  ---_|-|_|-|_|-|_|-|_|-
         |<-- non-overlapping ->|
```[cite: 33]

---

## Verilog Implementation (`pipe_ex2`)

```verilog
module pipe_ex2 (zout, rs1, rs2, rd, func, addr, clk1, clk2);
  input [3:0] rs1, rs2, rd, func;
  input [7:0] addr;
  input clk1, clk2;
  output [15:0] zout;

  reg [15:0] L12_A, L12_B, L23_Z, L34_Z;
  reg [3:0]  L12_rd, L12_func, L23_rd;
  reg [7:0]  L12_addr, L23_addr, L34_addr;

  reg [15:0] regbank;
  reg [15:0] mem [0:255]; // 256 x 16 memory

  assign zout = L34_Z;

  // Stage 1
  always @(posedge clk1) begin
    L12_A    <= #2 regbank[rs1];
    L12_B    <= #2 regbank[rs2];
    L12_rd   <= #2 rd;
    L12_func <= #2 func;
    L12_addr <= #2 addr;
  end

  // Stage 2
  always @(negedge clk2) begin
    case (L12_func)
      0:  L23_Z <= #2 L12_A + L12_B;
      1:  L23_Z <= #2 L12_A - L12_B;
      2:  L23_Z <= #2 L12_A * L12_B;
      3:  L23_Z <= #2 L12_A;
      4:  L23_Z <= #2 L12_B;
      5:  L23_Z <= #2 L12_A & L12_B;
      6:  L23_Z <= #2 L12_A | L12_B;
      7:  L23_Z <= #2 L12_A ^ L12_B;
      8:  L23_Z <= #2 -L12_A;
      9:  L23_Z <= #2 -L12_B;
      10: L23_Z <= #2 L12_A >> 1;
      11: L23_Z <= #2 L12_A << 1;
      default: L23_Z <= #2 16'hxxxx;
    endcase
    L23_rd   <= #2 L12_rd;
    L23_addr <= #2 L12_addr;
  end

  // Stage 3
  always @(posedge clk1) begin
    regbank[L23_rd] <= #2 L23_Z;
    L34_Z           <= #2 L23_Z;
    L34_addr        <= #2 L23_addr;
  end

  // Stage 4
  always @(negedge clk2) begin
    mem[L34_addr] <= #2 L34_Z;
  end
endmodule
```[cite: 34]

---

## Testbench (`pipe2_test`)

```verilog
module pipe2_test;
  wire [15:0] zout;
  reg [3:0] rs1, rs2, rd, func;
  reg [7:0] addr;
  reg clk1, clk2;
  integer k;

  pipe_ex2 mypipe (zout, rs1, rs2, rd, func, addr, clk1, clk2);

  // Generating two-phase clock
  initial begin
    clk1 = 0;
    clk2 = 0;
    repeat (20) begin
      #5 clk1 = 1; #5 clk1 = 0;
      #5 clk2 = 1; #5 clk2 = 0;
    end
  end

  // Initialize register bank
  initial begin
    for (k = 0; k < 16; k = k + 1) begin
      mypipe.regbank[k] = k;
    end
  end

  // Apply test operation (ADD: func = 0) and inspect memory
  initial begin
    #5 rs1 = 3; rs2 = 5; rd = 10; func = 0; addr = 125; // ADD
    #60
    for (k = 125; k < 131; k = k + 1) begin
      $display ("mem[%3d] = %3d", k, mypipe.mem[k]);
    end
  end

  initial begin
    $dumpfile ("pipe2.vcd");
    $dumpvars (0, pipe2_test);
    $monitor ($time, " zout=%d", zout);
    #300 $finish;
  end
endmodule
```[cite: 35]
