# Lecture 26: Controller Design Style & GCD Computation

## Controller Design Approach

In the previous example (Lecture 25), a single `always` block triggered by the clock edge handled both state transitions and next-state/output behavior.

### Recommended Two-Block / Three-Block Style
1. **State register update:** Trigger only the state transition in a clock-edge `always` block (`always @(posedge clk)`).
2. **Next-state logic:** Compute `next_state` in a separate combinational `always` block using blocking assignments (`=`) (or evaluate conditions inside the state machine as shown in the notes).
3. **Output / control signal generation:** Generate datapath control signals in a separate `always` block based on the state/conditions.

```mermaid
flowchart LR
    CLK["clk (posedge)"] --> STATE_REG["State Register<br/>(state <= next_state)"]
    STATE_REG --> NEXT_LOGIC["Next-State Logic<br/>(blocking =)"]
    NEXT_LOGIC --> STATE_REG
    STATE_REG --> CTRL_OUT["Control Signal Block<br/>(ldA, ldB, sel1, sel2, sel_in, done)"]
    CTRL_OUT --> DP["Datapath"]
    DP -- "lt, gt, eq" --> NEXT_LOGIC
```

---

## Example 2: GCD Computation (Greatest Common Divisor)

The **GCD** of two numbers is the largest positive integer that divides both numbers without a remainder.

### Numerical Walkthroughs (Repeated Subtraction)

- **Example A (`26` and `39`):** $\gcd(26, 39) = 13$.
- **Example B (`26` and `65`):** $\gcd(26, 65) = 13$.
  - Start with $A = 26$, $B = 65$.
  - Since $B > A$: $B - A = 65 - 26 = 39 \rightarrow B$.
  - Since $B > A$: $B - A = 39 - 26 = 13 \rightarrow B$.
  - Since $A > B$: $A - B = 26 - 13 = 13 \rightarrow A$.
  - Now $A = B = 13$—either $A$ or $B$ is the GCD (`13`).

### Algorithm Flowchart (Repeated Subtraction)

```mermaid
flowchart TD
    START(["Start"]) --> READ["Read A, B"]
    READ --> CMP{"Compare A and B"}
    CMP -- "A < B" --> SUB_BA["B = B - A"]
    CMP -- "A > B" --> SUB_AB["A = A - B"]
    SUB_BA --> CMP
    SUB_AB --> CMP
    CMP -- "A == B" --> OUT["output = A"]
    OUT --> STOP(["Stop"])
```

### Design Steps
1. Use a simple algorithm based on **repeated subtraction**.
2. Identify the functional blocks required in the **datapath** and their corresponding **control signals**.
3. Design the **FSM (controller)** to implement the GCD computation using the datapath.

---

## Hardware Partitioning: Datapath & Control Path

### Top-Level Block Diagram

```text
                 +-------------------+
                 |                   |
   data_in ----->|                   |---- lt, gt, eq --->+
   [15:0]        |     Datapath      |                    |
                 |                   |                    |
                 +-------------------+                    |
                   ^   ^    ^    ^    ^                     |
                   |   |    |    |    |                     v
                  ldA ldB  sel1 sel2 sel_in          +---------------+
                   |   |    |    |    |              |               |
                   +---+---+----+----+---------------| Control Path  |
                                                     |     (FSM)     |
   data_in ----------------------------------------->|               |
   start ------------------------------------------->|               |
                                                     +---------------+
                                                             |
   done <----------------------------------------------------+

   clk ---> (Connected to both Datapath and Control Path)
```

### Datapath Block Diagram

```text
                           BUS
       +--------------------+--------------------+
       |                                         |
       v                                         v
  +---------+  ldA                           +---------+  ldB
  |    A    |<---                            |    B    |<---
  +---------+                                +---------+
       | Aout                                     | Bout
       +---------+       +---------+       +------+
       |         |       |  Comp   |       |
       v         |       +---------+       v
   +-------+     |        |   |   |    +-------+
   |  mux  |<----+--------+---+---+--->|  mux  |<--- sel2
   +-------+     |       lt  gt  eq    +-------+
    ^ sel1       |        |   |   |        |
    |            |        +---+---+        |
    +-----+      |            |            +-----+
          |      |            v                  |
          v X    |       (to Controller)         v Y
        +----------+
        |Subtractor|
        +----------+
              |
              v Subout
        +----------+  sel_in
        |   mux    |<---
        +----------+
          ^ data_in
          |
          +---> (feeds back to BUS)
```

### Controller Algorithmic Flowchart & State Diagram

```mermaid
flowchart TD
    S0(["S0: Start"]) --> S1["S1: A = data_in"]
    S1 --> S2["S2: B = data_in"]
    S2 --> CMP{"Aout vs Bout<br/>(lt, gt, eq)?"}
    CMP -- "lt (Aout < Bout)" --> S3["S3: X = Bout, Y = Aout,<br/>B = Subout"]
    CMP -- "gt (Aout > Bout)" --> S4["S4: X = Aout, Y = Bout,<br/>A = Subout"]
    CMP -- "eq (Aout == Bout)" --> S5["S5: done = 1"]
    S3 --> CMP
    S4 --> CMP
    S5 --> S5
```

```mermaid
stateDiagram-v2
    [*] --> S0
    S0 --> S1 : start
    S1 --> S2
    S2 --> S3 : lt
    S2 --> S4 : gt
    S2 --> S5 : eq
    S3 --> S3 : lt
    S3 --> S4 : gt
    S3 --> S5 : eq
    S4 --> S3 : lt
    S4 --> S4 : gt
    S4 --> S5 : eq
    S5 --> S5
```

---

## Verilog Implementation

### 1. Datapath & Building-Block Modules

```verilog
module GCD_datapath (gt, lt, eq, ldA, ldB, sel1, sel2, sel_in, data_in, clk);
  input ldA, ldB, sel1, sel2, sel_in, clk;
  input [15:0] data_in;
  output gt, lt, eq;
  wire [15:0] Aout, Bout, X, Y, Bus, Subout;

  PIPO A (Aout, Bus, ldA, clk);
  PIPO B (Bout, Bus, ldB, clk);
  mux mux_in1 (X, Aout, Bout, sel1);
  mux mux_in2 (Y, Aout, Bout, sel2);
  mux mux_load (Bus, Subout, data_in, sel_in);
  SUB SB (Subout, X, Y);
  COMPARE Comp (lt, gt, eq, Aout, Bout);
endmodule
```

```verilog
module PIPO (data_out, data_in, load, clk);
  input [15:0] data_in;
  input load, clk;
  output reg [15:0] data_out;

  always @(posedge clk)
    if (load) data_out <= data_in;
endmodule
```

```verilog
module COMPARE (lt, gt, eq, data1, data2);
  input [15:0] data1, data2;
  output lt, gt, eq;

  assign lt = data1 < data2;
  assign gt = data1 > data2;
  assign eq = data1 == data2;
endmodule
```

```verilog
module SUB (out, in1, in2);
  input [15:0] in1, in2;
  output reg [15:0] out;

  always @(*)
    out = in1 - in2;
endmodule
```

```verilog
module mux (out, in0, in1, sel);
  input [15:0] in0, in1;
  input sel;
  output [15:0] out;

  assign out = sel ? in1 : in0;
endmodule
```

---

### 2. Controller Module

```verilog
module controller (ldA, ldB, sel1, sel2, sel_in, done, clk, lt, gt, eq, start);
  input clk, lt, gt, eq, start;
  output reg ldA, ldB, sel1, sel2, sel_in, done;

  reg [2:0] state;
  parameter S0 = 3'b000, S1 = 3'b001, S2 = 3'b010, S3 = 3'b011, S4 = 3'b100, S5 = 3'b101;

  always @(posedge clk) begin
    case (state)
      S0: if (start) state <= S1;
      S1: state <= S2;
      S2: #2 if (eq) state <= S5;
          else if (lt) state <= S3;
          else if (gt) state <= S4;
      S3: #2 if (eq) state <= S5;
          else if (lt) state <= S3;
          else if (gt) state <= S4;
      S4: #2 if (eq) state <= S5;
          else if (lt) state <= S3;
          else if (gt) state <= S4;
      S5: state <= S5;
      default: state <= S0;
    endcase
  end

  always @(state) begin
    case (state)
      S0: begin sel_in = 1; ldA = 1; ldB = 0; done = 0; end
      S1: begin sel_in = 1; ldA = 0; ldB = 1; end
      S2: if (eq) done = 1;
          else if (lt) begin
            sel1 = 1; sel2 = 0; sel_in = 0;
            #1 ldA = 0; ldB = 1;
          end
          else if (gt) begin
            sel1 = 0; sel2 = 1; sel_in = 0;
            #1 ldA = 1; ldB = 0;
          end
      S3: if (eq) done = 1;
          else if (lt) begin
            sel1 = 1; sel2 = 0; sel_in = 0;
            #1 ldA = 0; ldB = 1;
          end
          else if (gt) begin
            sel1 = 0; sel2 = 1; sel_in = 0;
            #1 ldA = 1; ldB = 0;
          end
      S4: if (eq) done = 1;
          else if (lt) begin
            sel1 = 1; sel2 = 0; sel_in = 0;
            #1 ldA = 0; ldB = 1;
          end
          else if (gt) begin
            sel1 = 0; sel2 = 1; sel_in = 0;
            #1 ldA = 1; ldB = 0;
          end
      S5: begin
            done = 1; sel1 = 0; sel2 = 0; ldA = 0; ldB = 0;
          end
      default: begin ldA = 0; ldB = 0; end
    endcase
  end
endmodule
```

#### Alternate Controller State Register Style

```verilog
reg [2:0] state, next_state;
// parameters same as previous

always @(posedge clk) begin
  state <= next_state;
end
```

---

### 3. Testbench

```verilog
module GCD_test;
  reg [15:0] data_in;
  reg clk, start;
  wire done;
  reg [15:0] A, B;

  GCD_datapath DP (gt, lt, eq, ldA, ldB, sel1, sel2, sel_in, data_in, clk);
  controller CON (ldA, ldB, sel1, sel2, sel_in, done, clk, lt, gt, eq, start);

  initial begin
    clk = 1'b0;
    #3 start = 1'b1;
    #1000 $finish;
  end

  always #5 clk = ~clk;

  initial begin
    #12 data_in = 143;
    #10 data_in = 78;
  end

  initial begin
    $monitor ($time, " %d %b", DP.Aout, done);
    $dumpfile ("gcd.vcd");
    $dumpvars (0, GCD_test);
  end
endmodule
```
