# Lecture 30: Memory Modeling in Verilog

In digital system design, memory is typically included in one of two ways:
1. **Library Instantiation:** Instantiating a pre-designed memory macro/module from a target design library.
2. **Two-Dimensional Array Modeling:** Modeling memories in Verilog as a two-dimensional array (an array of `reg` vectors).
   - Primarily used for **simulation** purposes.
   - Also used for **synthesis of small-size memories**.

---

## Memory Organization & Addressing

For a **$4\text{ Kbyte}$** memory ($4096 \times 8\text{ bits}$ or $1024 \times 8\text{ bits}$ depending on address width):
- With $12$ address lines ($2^{12} = 4096 = 4\text{K}$), we can uniquely address $4096$ memory words, each of size $8\text{ bits}$ ($1\text{ byte}$).

```text
                    +-------------------+
                    |  Word 0  (8-bit)  |
   12 Address       +-------------------+
   Lines    =======>|  Word 1  (8-bit)  |=======> 8 Data Lines
   (2^12 = 4K)      +-------------------+
                    |        ...        |
                    +-------------------+
                    | Word 4095 (8-bit) |
                    +-------------------+
```

### Typical Array Declaration ($1024 \times 8$-bit)

```verilog
module memory_model (...);
  reg [7:0] mem [0:1023]; // 1024 memory words (locations), each an 8-bit vector
  ...
endmodule
```

- Each memory word is of type `reg [7:0]` (8-bit vector).
- Individual memory words are accessed by index: `mem[0]`, `mem[1]`, ..., `mem[1023]`.

---

## Memory Initialization

### 1. Direct Element-by-Element Assignment

```verilog
module memory_model (...);
  reg [7:0] mem [0:1023];

  initial begin
    mem[0] = 8'b01001101;
    mem[4] = 8'b00000000;
  end
endmodule
```

### 2. Reading Memory Patterns from a Disk File (Simulation / Testbench)

Verilog provides two system tasks to load memory contents from an external text file:
- `$readmemb ("filename", memname, startaddr, stopaddr);` — reads data in **binary** format.
- `$readmemh ("filename", memname, startaddr, stopaddr);` — reads data in **hexadecimal** format.
- If `startaddr` and `stopaddr` are omitted, the entire memory array is loaded from the file.

#### Example 1: Initializing Memory from a File

```verilog
// Load entire memory in hexadecimal format
module memory_model (...);
  reg [7:0] mem [0:1023];

  initial begin
    $readmemh ("mem.dat", mem);
  end
endmodule
```

```verilog
// Load specific address range (200 down to 50) in binary format
module memory_model (...);
  reg [7:0] mem [0:1023];

  initial begin
    $readmemb ("mem.dat", mem, 200, 50);
  end
endmodule
```

---

## RAM and ROM Modeling Examples

### Example 2: Single-Port RAM with Synchronous Read/Write

```text
             +-----------+
   addr ====>|           |
   [9:0]     |    RAM    |<====> data [7:0] (bidirectional)
   clk  ---->| (1024x8)  |
             +-----------+
               ^   ^   ^
               |   |   |
              rd  wr  cs (Chip Select)
```

- When `cs` (Chip Select) and `rd` are both active (`cs && rd`), `data` is driven by `d_out`; otherwise, `data` is **tristated** (`8'bz`).
- Both write and read operations occur synchronously on the rising edge of `clk`.

```verilog
module ram_1 (addr, data, clk, rd, wr, cs);
  input [9:0] addr;
  input clk, rd, wr, cs;
  inout [7:0] data; // default net type is wire

  reg [7:0] mem [1023:0];
  reg [7:0] d_out;

  assign data = (cs && rd) ? d_out : 8'bz;

  always @(posedge clk)
    if (cs && wr && !rd) mem[addr] = data; // data is written into addr

  always @(posedge clk)
    if (cs && rd && !wr) d_out = mem[addr]; // data is read from addr
endmodule
```

---

### Example 3: Single-Port RAM with Asynchronous Read/Write

- Uses level-sensitive sensitivity lists instead of `@(posedge clk)`.

```verilog
module ram_2 (addr, data, rd, wr, cs);
  input [9:0] addr;
  input rd, wr, cs;
  inout [7:0] data;

  reg [7:0] mem [1023:0];
  reg [7:0] d_out;

  assign data = (cs && rd) ? d_out : 8'bz;

  always @(addr or data or rd or wr or cs)
    if (cs && wr && !rd) mem[addr] = data;

  always @(addr or rd or wr or cs)
    if (cs && rd && !wr) d_out = mem[addr];
endmodule
```

---

### Example 4: ROM / EPROM (Read-Only Memory)

```text
             +-----------+         +---+
   addr ====>|           |       0 |   |
   [2:0]     |    ROM    |       1 |   |
   rd_en --->| (8 x 8)   |====>  2 |   | 8 locations,
   cs    --->|           | data  3 |   | 8 bits each
             +-----------+ [7:0] ..|...|
                                 7 |   |
                                   +---+
```

- Supports reading only (no write control); typically modeled using a `case` statement over `addr`.

```verilog
module rom (addr, data, rd_en, cs);
  input [2:0] addr;
  input rd_en, cs;
  output reg [7:0] data;

  always @(addr or rd_en or cs)
    case (addr)
      0: data = 22;
      1: data = 45;
      // ...
      7: data = 12;
    endcase
endmodule
```

---

## Avoiding `inout` Ports: Separate Data Buses & Tristate Buffers

Some simulation and synthesis tools exhibit inconsistent behavior when using bidirectional `inout` ports.
- **Recommended practice:** Keep `data_in` and `data_out` as **separate unidirectional buses** inside the memory module, and add explicit tristate buffers externally if a bidirectional system bus is required.

```text
                       write
                         |
                         v
                  +-------------+   data_in
             +--->| Tristate Buf|------------->+------------+
             |    +-------------+              |            |
   Bidirect. |                                 |   Memory   |
     Bus <==>+                                 |   (ram_3)  |
             |    +-------------+   data_out   |            |
             +<---| Tristate Buf|<-------------+------------+
                  +-------------+
                         ^
                         |
                        read
```

### Example 5: Parameterized RAM with Separate Data Buses (`ram_3`)

```verilog
module ram_3 (data_out, data_in, addr, wr, cs);
  parameter addr_size = 10, word_size = 8, memory_size = 1024;

  input [addr_size-1:0] addr;
  input [word_size-1:0] data_in;
  input wr, cs;
  output [word_size-1:0] data_out;

  reg [word_size-1:0] mem [memory_size-1:0];

  assign data_out = mem[addr];

  always @(wr or cs)
    if (wr) mem[addr] = data_in;
endmodule
```

### Explicit External Tristate Buffer Connections

```verilog
tri [7:0] bus;
wire [7:0] data_out, data_in;

assign bus     = read  ? data_out : 8'hzz;
assign data_in = write ? bus      : 8'hzz;
```

### Simple Testbench for `ram_3`

```verilog
module RAM_test;
  reg [9:0] address;
  wire [7:0] data_out;
  reg [7:0] data_in;
  reg write, select;
  integer k, myseed;

  ram_3 RAM (data_out, data_in, address, write, select);

  initial begin
    for (k = 0; k <= 1023; k = k + 1) begin
      address = k;
      data_in = (k + k) % 256;
      write = 1;
      select = 1;
      #2 write = 0;
      select = 0;
    end

    repeat (20) begin
      #2 address = $random(myseed) % 1024;
      write = 0;
      select = 1;
      $display ("Address: %5d, Data: %4d", address, data_out);
    end
  end

  initial myseed = 35;
endmodule
```
