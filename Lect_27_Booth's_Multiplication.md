# Lecture 27: Booth's Multiplication Algorithm

In conventional shift-and-add multiplication, for an $n$-bit multiplication we iterate $n$ times:
- Add either `0` or the multiplicand to the $2n$-bit partial product (depending on the next bit of the multiplier).
- Shift the $2n$-bit partial product to the right.
- Essentially, we need $n$ addition and $n$ shift operations.

**Booth's algorithm** is an improvement whereby we can avoid addition/subtraction whenever consecutive `0`s or `1`s are detected in the multiplier, making the process faster.

---

## How Booth's Algorithm Works

We inspect two bits of the multiplier $(Q_0, Q_{-1})$ at a time:
- **Same bits (`00` or `11`):** Only shift the partial product (arithmetic shift right).
- **`01`:** Perform an addition ($A = A + M$) and then shift.
- **`10`:** Perform a subtraction ($A = A - M$) and then shift.
- $Q_{-1}$ is initialized/assumed to be equal to `0`.
- Significantly reduces the number of addition/subtraction operations.

### Registers & Variables
- $M$: $n$-bit multiplicand
- $Q$: $n$-bit multiplier
- $A$: $n$-bit temporary (accumulator) register
- $Q_{-1}$: 1-bit flip-flop
- $\text{Count}$: counter initialized to $n$

### Algorithm Flowchart

```mermaid
flowchart TD
    START(["Start"]) --> INIT["A = 0; Q_-1 = 0<br/>Count = n<br/>M = multiplicand<br/>Q = multiplier"]
    INIT --> CHK_BITS{"Inspect (Q_0, Q_-1)"}
    CHK_BITS -- "01" --> ADD["A = A + M"]
    CHK_BITS -- "10" --> SUB["A = A - M"]
    CHK_BITS -- "00 or 11" --> SHIFT["Arithmetic Shift Right (A, Q, Q_-1)<br/>Count = Count - 1"]
    ADD --> SHIFT
    SUB --> SHIFT
    SHIFT --> CHK_CNT{"Count == 0?"}
    CHK_CNT -- "No" --> CHK_BITS
    CHK_CNT -- "Yes" --> STOP(["Stop"])
```

---

## Worked Numerical Examples

### Example 1: $(-10) \times (13)$ (5-bit signed representation)
- $M = (10110)_2$ (represents $-10$ in 5-bit two's complement)
- $-M = (01010)_2$ (represents $+10$)
- $Q = (01101)_2$ (represents $+13$)
- Expected product: $-130 = (1101111110)_2$ (10-bit result: `A = 11011`, `Q = 11110`)

| Step / Operation | $A$ | $Q$ (with $Q_0$ underlined) | $Q_{-1}$ | Action |
| :--- | :--- | :--- | :--- | :--- |
| **Initialization** | `00000` | `0110`<u>`1`</u> | `0` | `(1, 0)` $\rightarrow$ `10` |
| **Step 1 (ALU)** | `01010` | `0110`<u>`1`</u> | `0` | $A = A - M$ (`00000 + 01010`) |
| **Step 1 (Shift)** | `00101` | `0011`<u>`0`</u> | `1` | Arithmetic shift right |
| **Step 2 (ALU)** | `11011` | `0011`<u>`0`</u> | `1` | `(0, 1)` $\rightarrow$ `01`: $A = A + M$ (`00101 + 10110`) |
| **Step 2 (Shift)** | `11101` | `1001`<u>`1`</u> | `0` | Arithmetic shift right |
| **Step 3 (ALU)** | `00111` | `1001`<u>`1`</u> | `0` | `(1, 0)` $\rightarrow$ `10`: $A = A - M$ (`11101 + 01010`) |
| **Step 3 (Shift)** | `00011` | `1100`<u>`1`</u> | `1` | Arithmetic shift right |
| **Step 4 (Shift)** | `00001` | `1110`<u>`0`</u> | `1` | `(1, 1)` $\rightarrow$ arithmetic shift right |
| **Step 5 (ALU)** | `10111` | `1110`<u>`0`</u> | `1` | `(0, 1)` $\rightarrow$ `01`: $A = A + M$ (`00001 + 10110`) |
| **Step 5 (Shift)** | **`11011`** | **`11110`** | `0` | Arithmetic shift right (**Result:** `11011 11110` = `-130`) |

---

### Example 2: $(-31) \times (28)$ (6-bit signed representation)
- $M = (100001)_2$ (represents $-31$ in 6-bit two's complement)
- $-M = (011111)_2$ (represents $+31$)
- $Q = (011100)_2$ (represents $+28$)
- Expected product: $-868 = (110010\ 011100)_2$ (12-bit result: `A = 110010`, `Q = 011100`)

| Step / Operation | $A$ | $Q$ (with $Q_0$ underlined) | $Q_{-1}$ | Action |
| :--- | :--- | :--- | :--- | :--- |
| **Initialization** | `000000` | `01110`<u>`0`</u> | `0` | `(0, 0)` $\rightarrow$ `00` |
| **Step 1 (Shift)** | `000000` | `00111`<u>`0`</u> | `0` | Arithmetic shift right |
| **Step 2 (Shift)** | `000000` | `00011`<u>`1`</u> | `0` | Arithmetic shift right |
| **Step 3 (ALU)** | `011111` | `00011`<u>`1`</u> | `0` | `(1, 0)` $\rightarrow$ `10`: $A = A - M$ (`000000 + 011111`) |
| **Step 3 (Shift)** | `001111` | `10001`<u>`1`</u> | `1` | Arithmetic shift right |
| **Step 4 (Shift)** | `000111` | `11000`<u>`1`</u> | `1` | `(1, 1)` $\rightarrow$ arithmetic shift right |
| **Step 5 (Shift)** | `000011` | `11100`<u>`0`</u> | `1` | `(1, 1)` $\rightarrow$ arithmetic shift right |
| **Step 6 (ALU)** | `100100` | `11100`<u>`0`</u> | `1` | `(0, 1)` $\rightarrow$ `01`: $A = A + M$ (`000011 + 100001`) |
| **Step 6 (Shift)** | **`110010`** | **`011100`** | `0` | Arithmetic shift right (**Result:** `110010 011100` = `-868`) |

---

## Hardware Partitioning: Datapath & Control Path

### Top-Level Block Diagram

```text
                    +-------------------+
                    |                   |
   data_in [15:0] --->|                   |--- Q[0] ------->+
                    |     Datapath      |--- qm1 ------->+
                    |                   |                 |
                    +-------------------+                 |
                      ^   ^    ^    ^    ^  ^  ^  ^  ^    v
                      |   |    |    |    |  |  |  |  |  +---------------+
                     ldA clrA sftA ldQ clrQ sftQ          |               |
                     ldM clrff addsub                     | Control Path  |
                      |   |    |    |    |  |  |  |  |  |     (FSM)     |
   data_in ---------------------------------------------->|               |
   start ------------------------------------------------>|               |
                                                          +---------------+
                                                                  |
   done <---------------------------------------------------------+

   clk ---> (Connected to both Datapath and Control Path)
```

### Datapath Block Diagram

```text
   ldA, clrA ---> +----------+  sftA
                  |    A     |<------ (shifts right, serial in = A[15])
                  +----------+
                    |      ^
                    |      | Z [15:0]
                    v      |
                  +----------+
                  |   ALU    |<--- addsub (1: add, 0: sub)
                  +----------+
                    ^      ^
                    |      | M [15:0] <--- ldM <--- data_in [15:0]
                    |      +----------+
                    |      |    M     |
                    |      +----------+
                    |
                    +-----------------------+
                                            |
   ldQ, clrQ ---> +----------+  sftQ        v
                  |    Q     |<------ (shifts right, serial in = A[0])
                  +----------+
                    | Q[0]
                    v
                  +----------+  clrff
                  |   Q-1    |<------ (1-bit D flip-flop)
                  +----------+
                    | qm1
                    v
              (to Controller)
```

### Controller Flowchart & State Diagram

```mermaid
flowchart TD
    S0(["S0: Start"]) --> S1["S1: A = 0, Q_-1 = 0,<br/>Count = 15, M = data_in"]
    S1 --> S2["S2: Q = data_in"]
    S2 --> CHK{"(Q[0], qm1)"<br/>in S2}
    CHK -- "01" --> S3["S3: A = A + M"]
    CHK -- "10" --> S4["S4: A = A - M"]
    CHK -- "00 or 11" --> S5["S5: Shift Right (A, Q, Q_-1),<br/>Count = Count - 1"]
    S3 --> S5
    S4 --> S5
    S5 --> CNT{"Count == 0<br/>(eqz)?"}
    CNT -- "No (01)" --> S3
    CNT -- "No (10)" --> S4
    CNT -- "No (00 or 11)" --> S5
    CNT -- "Yes (eqz)" --> S6["S6: done = 1 (Stop)"]
```

```mermaid
stateDiagram-v2
    [*] --> S0
    S0 --> S1 : start
    S1 --> S2
    S2 --> S3 : 01
    S2 --> S4 : 10
    S2 --> S5 : 00 / 11
    S3 --> S5
    S4 --> S5
    S5 --> S3 : 01 and !eqz
    S5 --> S4 : 10 and !eqz
    S5 --> S5 : (00/11) and !eqz
    S5 --> S6 : eqz
    S6 --> S6
```

---

## Verilog Implementation (16-bit Datapath)

### 1. Datapath & Submodules

```verilog
module BOOTH (ldA, ldQ, ldm, clrA, clrQ, clrff, sftA, sftQ, addsub, decr, ldcnt, data_in, clk, qm1, eqz);
  input ldA, ldQ, ldm, clrA, clrQ, clrff, sftA, sftQ, addsub, decr, ldcnt, clk;
  input [15:0] data_in;
  output qm1, eqz;
  wire [15:0] A, M, Q, Z;
  wire [4:0] count;

  assign eqz = ~|count; // NOR reduction: 1 when count == 0

  shiftreg AR (A, Z, A[15], clk, ldA, clrA, sftA);
  shiftreg QR (Q, data_in, A[0], clk, ldQ, clrQ, sftQ);
  dff QM1 (Q[0], qm1, clk, clrff);
  PIPO MR (data_in, M, clk, ldm);
  ALU AS (Z, A, M, addsub);
  counter CN (count, decr, ldcnt, clk);
endmodule
```

```verilog
module shiftreg (data_out, data_in, s_in, clk, ld, clr, sft);
  input s_in, clk, ld, clr, sft;
  input [15:0] data_in;
  output reg [15:0] data_out;

  always @(posedge clk) begin
    if (clr) data_out <= 16'b0;
    else if (ld) data_out <= data_in;
    else if (sft) data_out <= {s_in, data_out[15:1]};
  end
endmodule
```

```verilog
module PIPO (data_out, data_in, clk, load);
  input [15:0] data_in;
  input load, clk;
  output reg [15:0] data_out;

  always @(posedge clk)
    if (load) data_out <= data_in;
endmodule
```

```verilog
module dff (d, q, clk, clr);
  input d, clk, clr;
  output reg q;

  always @(posedge clk) begin
    if (clr) q <= 1'b0;
    else q <= d;
  end
endmodule
```

```verilog
module ALU (out, in1, in2, addsub);
  input [15:0] in1, in2;
  input addsub;
  output reg [15:0] out;

  always @(*) begin
    if (addsub == 0) out = in1 - in2;
    else out = in1 + in2;
  end
endmodule
```

```verilog
module counter (data_out, decr, ldcnt, clk);
  input decr, ldcnt, clk;
  output reg [4:0] data_out;

  always @(posedge clk) begin
    if (ldcnt) data_out <= 5'b10000; // 16
    else if (decr) data_out <= data_out - 1;
  end
endmodule
```

> **Note on `PIPO` port order in `BOOTH`:** In `PIPO`, the port list is `(data_out, data_in, clk, load)`. In `BOOTH`, `MR (data_in, M, clk, ldm)` connects `data_in` to `data_out` and `M` to `data_in`—be sure to verify port order `(M, data_in, clk, ldm)` when simulating so `M` captures `data_in` properly.

---

### 2. Controller Module

```verilog
module controller (ldA, clrA, sftA, ldQ, clrQ, sftQ, ldm, clrff, addsub, start, decr, ldcnt, done, clk, q0, qm1);
  input clk, q0, qm1, start;
  output reg ldA, clrA, sftA, ldQ, clrQ, sftQ, ldm, clrff, addsub, decr, ldcnt, done;

  reg [2:0] state;
  parameter S0 = 3'b000, S1 = 3'b001, S2 = 3'b010, S3 = 3'b011,
            S4 = 3'b100, S5 = 3'b101, S6 = 3'b110;

  wire eqz;
  // Note: connect eqz from datapath or drive appropriately in top-level integration

  always @(posedge clk) begin
    case (state)
      S0: if (start) state <= S1;
      S1: state <= S2;
      S2: #2 if ({q0, qm1} == 2'b01) state <= S3;
          else if ({q0, qm1} == 2'b10) state <= S4;
          else state <= S5;
      S3: state <= S5;
      S4: state <= S5;
      S5: #2 if (({q0, qm1} == 2'b01) && !eqz) state <= S3;
          else if (({q0, qm1} == 2'b10) && !eqz) state <= S4;
          else if (eqz) state <= S6;
      S6: state <= S6;
      default: state <= S0;
    endcase
  end

  always @(state) begin
    case (state)
      S0: begin
            clrA = 0; ldA = 0; sftA = 0; clrQ = 0; ldQ = 0; sftQ = 0;
            ldm = 0; clrff = 0; done = 0;
          end
      S1: begin clrA = 1; clrff = 1; ldcnt = 1; ldm = 1; end
      S2: begin clrA = 0; clrff = 0; ldcnt = 0; ldm = 0; ldQ = 1; end
      S3: begin ldA = 1; addsub = 1; ldQ = 0; sftA = 0; sftQ = 0; decr = 0; end
      S4: begin ldA = 1; addsub = 0; ldQ = 0; sftA = 0; sftQ = 0; decr = 0; end
      S5: begin sftA = 1; sftQ = 1; ldA = 0; ldQ = 0; decr = 1; end
      S6: begin done = 1; end
      default: begin clrA = 0; sftA = 0; ldQ = 0; sftQ = 0; end
    endcase
  end
endmodule
```
