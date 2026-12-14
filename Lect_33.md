# Lecture 33: Simple 3-Stage Pipeline Example

Consider a 3-stage pipeline operating on $N$-bit unsigned inputs $A, B, C,$ and $D$ to produce an $N$-bit unsigned output $F$[cite: 30].

## Stage Computations
- **Stage 1 ($S_1$):** $x_1 = A + B$; $\quad x_2 = C - D$[cite: 30]
- **Stage 2 ($S_2$):** $x_3 = x_1 + x_2$[cite: 30]
- **Stage 3 ($S_3$):** $F = x_3 \times D$[cite: 30]

> **Important Note on Operand Forwarding:** Input $D$ is needed in **Stage 1** and again in **Stage 3**. Therefore, $D$ must be latched and forwarded through **Stage 2** (`L12_D` $\rightarrow$ `L23_D`) so it arrives at Stage 3 aligned with $x_3$[cite: 30, 31]. All intermediate signals are stored in inter-stage pipeline registers (`L12`, `L23`, `L34`)[cite: 31].

---

## Pipeline Datapath Diagram

```text
  A ----+---> [ + ] ---- L12_x1 ----+---> [ + ] ---- L23_x3 ----+---> [ * ] ---- L34_F ---> F
  B ----+       S1                   |       S2                   |       S3
                                     +----------------------------+
  C ----+---> [ - ] ---- L12_x2 -----+
  D ----+       S1
        +--------------- L12_D ----------- L23_D -----------------+
```[cite: 30, 31]

---

## Verilog Implementation (`pipe_ex`)

```verilog
module pipe_ex (F, A, B, C, D, clk);
  parameter N = 10;
  input [N-1:0] A, B, C, D;
  input clk;
  output [N-1:0] F;

  reg [N-1:0] L12_x1, L12_x2, L12_D, L23_x3, L23_D, L34_F;

  assign F = L34_F;

  always @(posedge clk) begin
    // Stage 1
    L12_x1 <= #4 A + B;
    L12_x2 <= #4 C - D;
    L12_D  <= #4 D;

    // Stage 2
    L23_x3 <= #4 L12_x1 + L12_x2;
    L23_D  <= #4 L12_D;

    // Stage 3
    L34_F  <= #6 L23_x3 * L23_D;
  end
endmodule
```[cite: 31]

> **Tip:** You can also write each pipeline stage in a separate `always @(posedge clk)` block (one stage per `always` block) to improve readability[cite: 31].

---

## Testbench (`pipe1_test`)

```verilog
module pipe1_test;
  parameter N = 10;
  wire [N-1:0] F;
  reg [N-1:0] A, B, C, D;
  reg clk;

  pipe_ex myPIPE (F, A, B, C, D, clk);

  initial clk = 0;
  always #10 clk = ~clk;

  initial begin
    #5 A = 10; B = 12; C = 6; D = 3;
  end

  initial begin
    $dumpfile ("pipe1.vcd");
    $dumpvars (0, pipe1_test);
    $monitor ($time, " A=%d B=%d C=%d D=%d F=%d", A, B, C, D, F);
    #100 $finish;
  end
endmodule
```[cite: 31]

---

## Warning: Single-Clock Race Condition

- Using a **single clock** to load all inter-stage registers in a real hardware pipeline can lead to **race conditions**[cite: 32].
- **Possible solutions:**
  1. Use master-slave flip-flops in the inter-stage registers[cite: 32].
  2. Use a **two-phase clock** to clock alternate stages (illustrated in Lecture 34)[cite: 32].
