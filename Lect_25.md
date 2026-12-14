# Lecture 25: Datapath and Controller Design

In a complex digital system, the hardware is typically partitioned into two parts:

1. **Datapath:** Consists of the functional units where all computations are carried out—typically registers, multiplexers, buses, adders, multipliers, counters, and other functional blocks.
2. **Controller (Control Path):** Implements a Finite State Machine (FSM) and provides control signals to the datapath in the proper sequence.
   - In response to control signals, various operations are carried out by the datapath.
   - The controller also takes status/condition inputs from the datapath (for example, zero flags or comparison outputs) to decide state transitions.

---

## General Concept: Datapath vs. Controller

```mermaid
flowchart LR
    subgraph Controller["Controller (Control Path - FSM)"]
        direction TB
        S1["State S1: enable ldA<br/>(A = B + C)"]
        S2["State S2: enable ldB<br/>(D = A - C)"]
        S1 --> S2
    end

    subgraph Datapath["Datapath"]
        direction TB
        B["B"]
        C["C"]
        ADD["+"]
        SUB["-"]
        A["A"]
        D["D"]

        B --> ADD
        C --> ADD
        ADD --> A
        A --> SUB
        C --> SUB
        SUB --> D
    end

    Controller -- "Control Signals (ldA, ldB, ...)" --> Datapath
    Datapath -- "Status / State Info" --> Controller
```

For a given 16-bit register set `reg [15:0] A, B, C, D;`:
- Operations such as `A = B + C;` and `D = A - C;` execute in the datapath.
- Based on the current FSM state, the controller asserts the appropriate control signals (for example, `State 1` enables `ldA` to perform addition of `B` and `C`; `State 2` enables `ldB` or loads `D` to perform subtraction).

---

## Example: Multiplication by Repeated Addition

Consider a simple multiplication algorithm using **repeated addition** (assuming `B` is non-zero initially, or checked via a zero flag):

1. Identify the functional blocks required in the datapath and their corresponding control signals.
2. Design the FSM (controller) to sequence the operations.

### Algorithm Flowchart

```mermaid
flowchart TD
    START(["Start"]) --> READ["Read A, B"]
    READ --> INIT["P = 0 (product)"]
    INIT --> ADD_P["P = P + A<br/>(adding A to product)"]
    ADD_P --> DEC_B["B = B - 1<br/>(decrementing B until B becomes 0)"]
    DEC_B --> CHK_B{"B == 0?"}
    CHK_B -- "No" --> ADD_P
    CHK_B -- "Yes" --> STOP(["Stop"])
```

---

## Hardware Partitioning: Datapath & Control Path

### Top-Level Block Diagram

```text
                +------------------+
                |                  |
   data_in ---->|     Datapath     |---- (16-bit / eqz) --->+
     [15:0]     |                  |                        |
                +------------------+                        |
                  ^  ^   ^   ^   ^                          |
                  |  |   |   |   |  (Only one op per        |
                  |  |   |   |   |   datapath cycle)        |
                  |  |   |   |   |                          v
                ldA ldB ldP clrP decB               +---------------+
                  |  |   |   |   |                  |               |
                  +--+---+---+---+------------------| Control Path  |
                                                    |     (FSM)     |
   start ------------------------------------------>|               |
                                                    +---------------+
                                                            |
   done <---------------------------------------------------+

   clk ---> (Connected to both Datapath and Control Path)
```

### Datapath Block Diagram

- `data_in` carries 16-bit operands (`A`, `B`).
- `ldP` / `clrP`: `P` is initialized/cleared to `0`, then `A` is added (`Z = P + X`) and loaded back into `P` via `BUS`.
- `comp`: Comparator circuit to check if `B == 0` (asserting `eqz`; e.g., a multi-input `NOR` gate outputs `1` when `B` is `0`).

```text
        ldA                       ldP, clrP
         |                          |
         v                          v
      +-----+                    +-----+
      |  A  |                    |  P  |
      +-----+                    +-----+
         |                          |
         +----+                +----+
              |                |
              v                v
            +-------------------+
            |       MPDER       |  (Mux / Operand select)
            +-------------------+
              |                |
              v X              v Y
            +-------------------+
            |    Z = X + Y      |  (Adder)
            +-------------------+
                      |
                      v Z
            +-------------------+
            |       BUS         |======> (feeds back to P / output)
            +-------------------+

      +-----------------------------------+
      |   B   <--- (ldB, decB)            |
      +-----------------------------------+
         |
         v
      +-------------------+
      |       Comp        |---> eqz (1 when B == 0)
      +-------------------+
```

### Controller FSM (State Diagram)

```mermaid
stateDiagram-v2
    [*] --> S0
    S0 --> S0 : !start
    S0 --> S1 : start
    S1 --> S2
    S2 --> S3
    S3 --> S3 : !eqz (eqz != 0)
    S3 --> S4 : eqz (eqz == 0)
    S4 --> S0
```

### Controller Algorithmic Flowchart

```mermaid
flowchart TD
    S0(["S0: Start"]) --> S1["S1: A = data_in"]
    S1 --> S2["S2: B = data_in,<br/>P = 0"]
    S2 --> S3["S3: P = Z (P + A),<br/>B = B - 1"]
    S3 --> CHK{"Bout == 0<br/>(eqz)?"}
    CHK -- "No" --> S3
    CHK -- "Yes" --> S4["S4: done = 1"]
    S4 --> S0
```

---

## Verilog Implementation

### 1. Datapath Modules

```verilog
module mul_datapath (eqz, ldA, ldB, ldP, clrP, decB, data_in, clk);
  input ldA, ldB, ldP, clrP, decB, clk;
  input [15:0] data_in;
  output eqz;
  wire [15:0] X, Y, Z, Bout, Bus;

  PIPO1 A (X, Bus, ldA, clk);
  PIPO2 P (Y, Z, ldP, clrP, clk);
  CNTR B (Bout, Bus, ldB, decB, clk);
  ADD AD (Z, X, Y);
  EQZ Comp (eqz, Bout);
endmodule
```

```verilog
module PIPO1 (dout, din, ld, clk);
  input [15:0] din;
  input ld, clk;
  output reg [15:0] dout;

  always @(posedge clk)
    if (ld) dout <= din;
endmodule
```

```verilog
module PIPO2 (dout, din, ld, clr, clk);
  input [15:0] din;
  input ld, clr, clk;
  output reg [15:0] dout;

  always @(posedge clk)
    if (clr) dout <= 16'b0;
    else if (ld) dout <= din;
endmodule
```

```verilog
module ADD (out, in1, in2);
  input [15:0] in1, in2;
  output reg [15:0] out;

  always @(*)
    out = in1 + in2;
endmodule
```

```verilog
module CNTR (dout, din, ld, dec, clk);
  input [15:0] din;
  input ld, dec, clk;
  output reg [15:0] dout;

  always @(posedge clk)
    if (ld) dout <= din;
    else if (dec) dout <= dout - 1;
endmodule
```

```verilog
module EQZ (eqz, data);
  input [15:0] data;
  output eqz;

  assign eqz = (data == 0);
endmodule
```

> **Note on `Bus` in `mul_datapath`:** In the notes, `Bus` is connected to `PIPO1` (`din`) and `CNTR` (`din`), and `data_in` enters the top-level port list. Make sure `Bus` is driven by `data_in` (for example, `assign Bus = data_in;`) when simulating so `A` and `B` receive `data_in`.

---

### 2. Controller Module

```verilog
module controller (ldA, ldB, ldP, clrP, decB, done, clk, eqz, start);
  input clk, eqz, start;
  output reg ldA, ldB, ldP, clrP, decB, done;

  reg [2:0] state;
  parameter S0 = 3'b000, S1 = 3'b001, S2 = 3'b010, S3 = 3'b011, S4 = 3'b100;

  always @(posedge clk) begin
    case (state)
      S0: if (start) state <= S1;
      S1: state <= S2;
      S2: state <= S3;
      S3: #2 if (eqz) state <= S4;
      S4: state <= S0;
      default: state <= S0;
    endcase
  end

  always @(state) begin
    case (state)
      S0: begin #1 ldA = 0; ldB = 0; ldP = 0; clrP = 0; decB = 0; done = 0; end
      S1: begin #1 ldA = 1; end
      S2: begin #1 ldA = 0; ldB = 1; clrP = 1; end
      S3: begin #1 ldB = 0; ldP = 1; clrP = 0; decB = 1; end
      S4: begin #1 done = 1; ldB = 0; ldP = 0; clrP = 0; decB = 0; end
      default: begin #1 ldA = 0; ldB = 0; ldP = 0; clrP = 0; decB = 0; end
    endcase
  end
endmodule
```

---

### 3. Testbench

```verilog
module mul_test;
  reg [15:0] data_in;
  reg clk, start;
  wire done;

  mul_datapath DP (eqz, ldA, ldB, ldP, clrP, decB, data_in, clk);
  controller CON (ldA, ldB, ldP, clrP, decB, done, clk, eqz, start);

  initial begin
    clk = 1'b0;
    #3 start = 1'b1;
    #500 $finish;
  end

  always #5 clk = ~clk;

  initial begin
    #17 data_in = 17;
    #10 data_in = 5;
  end

  initial begin
    $monitor ($time, " %d %b", DP.Y, done);
    $dumpfile ("mul.vcd");
    $dumpvars (0, mul_test);
  end
endmodule
```
