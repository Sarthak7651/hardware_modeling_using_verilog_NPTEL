# Lect-23: Modeling FSM

## 1. Introduction to Finite State Machines (FSM)
- In a sequential circuit, the output depends not only on the applied input values but also on the internal state[cite: 10].
- The internal states also change with time[cite: 10].
- The number of states is **finite**, and hence a sequential circuit is also referred to as a **FSM**[cite: 10].
- Most practical circuits are sequential in nature[cite: 10].
- An FSM can be represented either in the form of a **state table** or in the form of a **state transition diagram**[cite: 10].
- Variations exist, e.g., **Algorithmic State Machine (ASM)** chart[cite: 10].

---

## 2. Example: Sequence Detector (3 or More Consecutive 1s)
- A circuit to detect **3 or more `1`s** in a serial bit stream[cite: 10].
- The bits are applied serially in synchronism with a clock[cite: 10].
- The output will become `1` whenever it detects 3 or more consecutive `1`s in the stream[cite: 10].
- States `A, B, C, D` -> Four states[cite: 10].
- If we get `1` as input, then only it will move forward; otherwise it will come back to initial position `A`[cite: 10].

### State Transition Diagram
```text
          0/0
         +---+
         |   v
reset -->(( A )) --1/0--> (( B )) --1/0--> (( C )) --1/1--> (( D )) <---+
           ^                 |               |                |  0/1  |
           |       0/0       |      0/0      |       0/0        +-------+
           +-----------------+---------------+------------------+
                                                                1/1 (loop on D)
```
*(Notation on edges: `input / output`)*[cite: 10]

### State Table
| Reset | PS | Input | NS | Output |
| :---: | :---: | :---: | :---: | :---: |
| 1 | - | - | A | 0 |
| 0 | A | 0 | A | 0 |
| 0 | A | 1 | B | 0 |
| 0 | B | 0 | A | 0 |
| 0 | B | 1 | C | 0 |
| 0 | C | 0 | A | 0 |
| 0 | C | 1 | D | 1 |
| 0 | D | 0 | A | 0 |
| 0 | D | 1 | D | 1 |

---

## 3. Mealy and Moore FSMs
- A deterministic FSM can be mathematically defined as a **6-tuple**:
  $$(\Sigma, \Gamma, S, s_0, \delta, \omega)$$
  - $\Sigma$ (Sigma): set of input combinations[cite: 10]
  - $\Gamma$ (Gamma): set of output combinations[cite: 10]
  - $S$: finite set of states[cite: 10]
  - $s_0 \in S$: initial state[cite: 11]
  - $\delta$ (Delta): state-transition function[cite: 10, 11]
  - $\omega$ (Omega): output function[cite: 10, 11]
- Here, $\delta : S \times \Sigma \rightarrow S$[cite: 11]:
  - Present state (`PS`) and present input determine the next state (`NS`)[cite: 11].
- **Mealy machine**: $\omega : S \times \Sigma \rightarrow \Gamma$ (output depends on **state + inputs**)[cite: 11].
- **Moore machine**: $\omega : S \rightarrow \Gamma$ (output depends **only on the state**)[cite: 11].

### Block Diagrams
```text
Mealy Machine:
         +----------+       +-----+       +-------------+
PI ----->| NS Logic |--NS-->| F/F |--PS-->| Output Logic|----> PO
         +----------+       +-----+       +-------------+
              ^                                  ^
              +--------------- PS ---------------+
                                                 ^
PI ----------------------------------------------+ (inputs affect output)

Moore Machine:
         +----------+       +-----+       +-------------+
PI ----->| NS Logic |--NS-->| F/F |--PS-->| Output Logic|----> PO
         +----------+       +-----+       +-------------+
              ^
              +--------------- PS ---------------+
```

---

## 4. Example 1: Cyclic Lamp Controller (Moore Machine)
- There are **3 lamps** — **Red**, **Green**, **Yellow** — that should glow cyclically with a fixed time interval (say, 1 second)[cite: 11].

### Observations
1. The FSM will have **3 states**, corresponding to the glowing state of the lamps[cite: 11].
2. The input set is **null**; state transition will occur whenever a clock signal comes[cite: 11].
3. This is a **Moore machine**, since the lamp that will glow depends only on the state and not on the inputs (here null)[cite: 11].

### State Encoding & Diagram
- `00`: `S0` -> **RED**[cite: 12]
- `01`: `S1` -> **GREEN**[cite: 12]
- `10`: `S2` -> **YELLOW**[cite: 12]
- `11`: invalid state[cite: 12]

```text
          no input
        +----------+
        |          v
       (S0) ---- -/010 ----> (S1)
        ^                     |
        |                     |
      -/100                 -/001
        |                     |
        +------- (S2) <-------+
```

### Verilog Implementation (`cyclic_lamp`)
```verilog
module cyclic_lamp (clock, light);
  input clock;
  output reg [2:0] light;

  parameter S0 = 0, S1 = 1, S2 = 2;
  parameter RED = 3'b100, GREEN = 3'b010, YELLOW = 3'b001;

  reg [0:1] state;

  always @(posedge clock) begin
    case (state)
      S0: begin // S0 means RED
        light <= GREEN;
        state <= S1;
      end
      S1: begin // S1 means GREEN
        light <= YELLOW;
        state <= S2;
      end
      S2: begin // S2 means YELLOW
        light <= RED;
        state <= S0;
      end
      default: begin
        light <= RED;
        state <= S0;
      end
    endcase
  end
endmodule
```

### Test Bench (`test_cyclic_lamp`)
```verilog
module test_cyclic_lamp;
  reg clk;
  wire [0:2] light;

  cyclic_lamp LAMP (clk, light);

  always #5 clk = ~clk;

  initial begin
    clk = 1'b0;
    #100 $finish;
  end

  initial begin
    $dumpfile ("cyclic.vcd");
    $dumpvars (0, test_cyclic_lamp);
    $monitor ($time, " RGY: %b", light);
  end
endmodule
```

#### Sample Output Trace (`RGY`)
```text
 0  RGY: xxx
 5  RGY: 100
15  RGY: 010
25  RGY: 001
...
```

---

## 5. Hardware Optimization: Separating State & Output Logic
- In the single-block version above, the synthesis tool will generate **5 FFs**: **2** for `state` and **3** for `light`[cite: 13].
- The three output lines are also getting stored in FFs because we used non-blocking assignments triggered by the clock edge[cite: 13].
- However, we do **not** need separate FFs for the outputs, as the outputs can be directly generated from the state[cite: 13].

### How to Achieve This
1. Modify the Verilog code such that all assignments to `light` are made in a **separate `always` block**[cite: 13].
2. Use **blocking assignments** triggered by **state change**, and **not** by the clock[cite: 13].

### Split-Block Verilog Pattern
```verilog
// Block 1: Clock-triggered state register
always @(posedge clk) begin
  case (state)
    S0: state <= S1;
    S1: state <= S2;
    S2: state <= S0;
    default: state <= S0;
  endcase
end

// Block 2: State-triggered combinational output logic
always @(state) begin
  case (state)
    S0: light = RED;
    S1: light = GREEN;
    S2: light = YELLOW;
    default: light = RED;
  endcase
end
```
- The tool will generate only **2 FFs** corresponding to the first clock-triggered `always` block[cite: 13].
- The second `always` block will generate a **combinational circuit** that takes `state` as input and produces `light` as output[cite: 13].

### State-to-Output Truth Table & Logic
| State (`S1 S0`) | Light (`R G Y`) |
| :---: | :---: |
| `S0`: `00` | `100` |
| `S1`: `01` | `010` |
| `S2`: `10` | `001` |
| `S3` (`11`) | `xxx` |

#### Logical Expressions
- $R = \overline{S_0} \cdot \overline{S_1}$[cite: 13]
- $G = S_0$[cite: 13]
- $Y = S_1$[cite: 13]
