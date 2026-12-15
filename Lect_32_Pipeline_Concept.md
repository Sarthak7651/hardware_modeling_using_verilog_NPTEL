# Lecture 32: Pipeline Concept

## What is Pipelining?

**Pipelining** is a mechanism for overlapped execution of several input sets by partitioning a computation into a set of $k$ sub-computations (or **stages**)[cite: 26].

- **Hardware cost:** Very nominal increase in implementation cost[cite: 26].
- **Speedup:** Very significant speedup—ideally up to $k$ (the number of partitions/stages)[cite: 26].

### Where is Pipelining Used in a Computer System?
- **Instruction execution:** Multiple instructions executed in sequence[cite: 26].
- **Arithmetic computation:** The same operation carried out on several data sets[cite: 26].
- **Memory access:** Multiple accesses to consecutive memory locations[cite: 26].

```text
  Input Sets -> [ Stage 1 ] -> [ Stage 2 ] -> ... -> [ Stage k ] -> Outputs
                   (sub-comp 1)   (sub-comp 2)         (sub-comp k)
```[cite: 26]

---

## Real-Life Example: Washing, Drying, and Ironing Clothes

Suppose a single machine $M$ washes ($W$), dries ($D$), and irons ($R$) clothes one item at a time, taking total time $T$ per item[cite: 26].
- For $N$ clothes without pipelining:
  $$T_1 = N \cdot T$$
[cite: 26]

Alternatively, split the task into three specialized machines ($M_W$, $M_D$, $M_R$) where each takes time $T/3$[cite: 26]:
- For $N$ clothes with 3-stage pipelining:
  $$T_3 = (2 + N) \cdot \frac{T}{3}$$
[cite: 26]
- For a large number of clothes (e.g., $N \approx 1000$):
  $$T_3 \approx \frac{1000 \cdot T}{3}$$
  which is roughly **one-third** of $T_1$[cite: 26].

```text
  Non-pipelined (1 machine):   [   W + D + R   ]  time = T per item
                               <------- T ------>

  Pipelined (3 stages):        [ W ] -> [ D ] -> [ R ]
                                T/3      T/3      T/3
```[cite: 26]

---

## Extending to Hardware Pipelines & Buffering

- To achieve a $k$-times speedup:
  - **Alternative 1 (Replicate hardware $k$ times):** Cost also increases by a factor of $k$[cite: 27].
  - **Alternative 2 (Split computation into $k$ stages):** Achieves overlapping execution with only a nominal cost increase[cite: 27].

### Need for Buffering (Inter-Stage Latches)
- Just as a tray between washing, drying, and ironing machines holds an item temporarily, a hardware pipeline uses **latches** (or registers) between successive stages to hold intermediate results[cite: 27].
- Latches are typically built from flip-flops to isolate stage inputs from outputs while pipeline stages are combinational circuits[cite: 27].
- When the clock edge arrives, all latches transfer data to the next stage simultaneously[cite: 27].

### Synchronous $k$-Stage Pipeline Model

```text
        Stage 1            Stage 2             Stage k
  +---+         +---+   +---+         +---+   +---+         +---+
->| L |-->[S1]-->| L |-->| L |-->[S2]-->| L |...| L |-->[Sk]-->| L |->
  +---+         +---+   +---+         +---+   +---+         +---+
    ^             ^       ^             ^       ^             ^
    +-------------+-------+-------------+-------+-------------+
                                 |
                                clk
```[cite: 27]

---

## Pipeline Structures: Linear vs. Non-Linear

- **Linear pipeline:** Stages execute strictly one after another in sequence (e.g., $A \rightarrow B \rightarrow C$)[cite: 27].
- **Non-linear pipeline:** Contains feedforward and/or feedback paths so stages may not execute in a strict left-to-right order, and a stage may be visited more than once for a data set (e.g., possible sequence $A, B, C, B, C, A, C, A$)[cite: 27].

```text
  Linear Pipeline:
  -> [ A ] -> [ B ] -> [ C ] ->

  Non-Linear Pipeline (with feedback/feedforward):
        +-----------------------+
        |                       v
  -> [ A ] -> [ B ] ---------> [ C ] ->
        ^       |               |
        |       +-------<-------+
        +---------------<-------+
```[cite: 27]

---

## Reservation Table

A **reservation table** is a space-time diagram representing stage utilization across clock/time steps in a synchronous pipeline[cite: 28]:
- **Horizontal axis ($x$):** Time steps (columns; total columns indicate evaluation time)[cite: 28].
- **Vertical axis ($y$):** Pipeline stages (rows)[cite: 28].

### 4-Stage Linear Pipeline Reservation Table

```text
         Time Steps
         1   2   3   4
       +---+---+---+---+
  S1   | X |   |   |   |
       +---+---+---+---+
  S2   |   | X |   |   |
       +---+---+---+---+
  S3   |   |   | X |   |
       +---+---+---+---+
  S4   |   |   |   | X |
       +---+---+---+---+
```[cite: 28]

### Multi-Function Pipeline Characteristics
A multi-function pipeline with feedforward and feedback connections can support different evaluation patterns (such as functions $X$ and $Y$):
- **Multiple `X`s in a row:** Repeated use of the same stage in different cycles[cite: 28].
- **Contiguous `X`s in a row:** Extended use of a stage across consecutive cycles[cite: 28].
- **Multiple `X`s in a column:** Multiple stages operating in parallel during the same cycle[cite: 28].

```text
  Function X Reservation Table:         Function Y Reservation Table:
         1  2  3  4  5  6  7                    1  2  3  4  5  6
       +--+--+--+--+--+--+--+                  +--+--+--+--+--+--+
  S1   |X |  |  |  |  |X |X |             S1   |Y |  |  |  |Y |  |
       +--+--+--+--+--+--+--+                  +--+--+--+--+--+--+
  S2   |  |X |  |X |  |  |  |             S2   |  |Y |  |  |  |  |
       +--+--+--+--+--+--+--+                  +--+--+--+--+--+--+
  S3   |  |  |X |  |X |  |X |             S3   |  |Y |  |Y |  |Y |
       +--+--+--+--+--+--+--+                  +--+--+--+--+--+--+
```[cite: 28]

---

## Speedup, Efficiency, Throughput, and Timing Constraints

### Key Definitions & Formulas
- $\tau$: Clock period of the pipeline[cite: 29]
- $t_i$: Logic delay of circuitry in stage $S_i$[cite: 29]
- $d_l$: Latch delay[cite: 29]
- **Maximum stage logic delay:**
  $$\tau_m = \max_i \{t_i\}$$[cite: 29]
- **Clock period:**
  $$\tau = \tau_m + d_l$$[cite: 29]
- **Pipeline frequency / maximum throughput (1 result per cycle):**
  $$f = \frac{1}{\tau}$$[cite: 29]

### Numerical Example
Given stage delays $10, 12, 8, 14\text{ ns}$ and latch delay $d_l = 1\text{ ns}$:
- $\tau = \tau_{\max} + d_l = 14 + 1 = 15\text{ ns}$[cite: 29]
- $f = \frac{1}{15}\text{ GHz}$ (or $\frac{1}{15\text{ ns}}$)[cite: 29]

### Total Time, Speedup, Efficiency, and Throughput for $N$ Data Sets
- **Total time for $k$-stage pipeline ($T_k$):** $(k - 1)\tau$ to fill the pipeline plus $N\tau$ to stream $N$ outputs[cite: 29]:
  $$T_k = [(k - 1) + N]\tau$$[cite: 29]
- **Total time for equivalent non-pipelined processor ($T_1$, ignoring latch overhead):**
  $$T_1 = N \cdot k \cdot \tau$$[cite: 29]
- **Speedup ($S_k$):**
  $$S_k = \frac{T_1}{T_k} = \frac{N \cdot k \cdot \tau}{[(k - 1) + N]\tau} = \frac{N \cdot k}{k + (N - 1)}$$
  As $N \to \infty$, $S_k \to k$[cite: 29].
- **Pipeline efficiency ($E_k$):**
  $$E_k = \frac{S_k}{k} = \frac{N}{k + (N - 1)}$$[cite: 29]
- **Pipeline throughput ($H_k$, operations completed per unit time):**
  $$H_k = \frac{N}{T_k} = \frac{N}{[(k - 1) + N]\tau}$$[cite: 30]

### Clock Skew, Jitter, Logic Delay, and Setup Time
To operate reliably, the minimum clock period $\tau$ must satisfy:
$$\tau \ge t_{\text{skew}} + t_{\text{jitter}} + t_{\text{logic}} + t_{\text{setup}}$$[cite: 30]
- **Skew ($t_{\text{skew}}$):** Maximum delay difference between clock arrival at stage latches[cite: 30].
- **Jitter ($t_{\text{jitter}}$):** Maximum cycle-to-cycle delay variation of the clock at the same latch[cite: 30].
- **Logic delay ($t_{\text{logic}}$):** Maximum combinational delay of the slowest pipeline stage[cite: 30].
- **Setup time ($t_{\text{setup}}$):** Minimum time data must remain stable at a latch input before the active clock edge[cite: 30].
