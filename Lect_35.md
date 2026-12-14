# Lect-35: Switch Level Modeling

## 1. Overview of Switch-Level Modeling
- A switch-level circuit comprises a netlist of MOS transistors.
- It is not very common for a designer to design modules using transistors directly.
  - May be required in very specific cases, such as designing leaf-level modules in a hierarchical design.
- Verilog provides the ability to model digital circuits at the MOS transistor level.
- Transistors function as switches: they either conduct (ON) or are open (OFF).
- The four logic levels (`0`, `1`, `x`, `z`) and associated signal drive strengths help in modeling.
- Two types of switches are supported:
  - **Ideal**: low resistance when switch is closed.
  - **Resistive**: higher resistance when switch is closed.

### Transistor & Switch Sketches
```text
      Gate                Gate
       |                   |   o (bubble)
    +--+--+             +--+--+
    |     |             |     |
Source   Drain       Source   Drain
    N-MOS               P-MOS

      x ---/ --- y   (ideal/resistive switch symbol sketch)
```

### Switch Primitives in Verilog
- **Ideal MOS switches**: `nmos`, `pmos`, `cmos`
- **Resistive MOS switches**: `rnmos`, `rpmos`, `rcmos`
- **Ideal bidirectional switches**: `tran`, `tranifo`, `tranif1`
- **Resistive bidirectional switches**: `rtran`, `rtranifo`, `rtranif1`
- **Power and ground nets**: `supply1`, `supply0`
- **Pullup and pulldown**: `pullup`, `pulldown`[cite: 18]

---

## 2. `nmos` and `pmos` Switches
- Declared with the keywords `nmos` and `pmos`.
- Syntax / format for instantiation:
  ```verilog
  nmos [instance_name] (output, input, control);
  pmos [instance_name] (output, input, control);
  ```
  - Here, `instance_name` is optional.
- Known as **pass transistors**.

### Truth Tables (`nmos` and `pmos`)

#### `nmos` Switch
| `nmos` \ `control` | `0` | `1` | `x` | `z` |
| :---: | :---: | :---: | :---: | :---: |
| `0` | `z` | `0` | `L` | `L` |
| `1` | `z` | `1` | `H` | `H` |
| `x` | `z` | `x` | `x` | `x` |
| `z` | `z` | `z` | `z` | `z` |

#### `pmos` Switch
| `pmos` \ `control` | `0` | `1` | `x` | `z` |
| :---: | :---: | :---: | :---: | :---: |
| `0` | `0` | `z` | `L` | `L` |
| `1` | `1` | `z` | `H` | `H` |
| `x` | `x` | `z` | `x` | `x` |
| `z` | `z` | `z` | `z` | `z` |[cite: 18, 19]

---

## 3. `cmos` Switch (Transmission Gate)
- Declared with the keyword `cmos`.
- Format for instantiation:
  ```verilog
  cmos [instance_name] (output, input, n_control, p_control);
  ```
  - `instance_name` is optional.

### Ex-1: CMOS Inverter
```verilog
module cmosnot (x, f);
  input x;
  output f;

  supply1 Vdd;
  supply0 gnd;

  pmos p1 (f, Vdd, x);
  nmos n1 (f, gnd, x);
endmodule
```

### Ex-2: CMOS NAND Gate
```verilog
module cmosnand (x, y, f);
  input x, y;
  output f;

  supply1 Vdd;
  supply0 gnd;
  wire a;

  pmos p1 (f, Vdd, x);
  pmos p2 (f, Vdd, y);
  nmos n1 (f, a, x);
  nmos n2 (a, gnd, y);
endmodule
```

### Test Bench for CMOS NAND (`cmosnand_test`)
```verilog
module cmosnand_test;
  reg in1, in2;
  wire out;
  integer k;

  cmosnand myNAND2 (in1, in2, out);

  initial begin
    for (k = 0; k < 4; k = k + 1) begin
      #5 {in1, in2} = k;
      $display ("In1: %b, In2: %b, out: %b", in1, in2, out);
    end
  end
endmodule
```[cite: 19, 20]

---

## 4. `pullup` and `pulldown` Primitives
```verilog
pullup (n);
pulldown (n);
```
- When an input/line is `z` (high impedance), a `pullup` pulls/keeps it at `1` (e.g., `x = z` -> output is high impedance, but due to pullup it stays at `1`).[cite: 20]

---

## 5. Ex-3: Pseudo-NMOS NOR Gate

### Pseudo-NMOS NOR Module
```verilog
module pseudonor (x, y, f);
  input x, y;
  output f;

  supply0 gnd;

  nmos nx (f, gnd, y);
  nmos ny (f, gnd, x);
  pullup (f);
endmodule
```

### Test Bench (`pseudonor_test`)
```verilog
module pseudonor_test;
  reg in1, in2;
  wire out;
  integer k;

  pseudonor mynor2 (in1, in2, out);

  initial begin
    for (k = 0; k < 4; k = k + 1) begin
      #5 {in1, in2} = k;
      $display ("In1: %b, In2: %b, out: %b", in1, in2, out);
    end
  end
endmodule
```[cite: 20]

---

## 6. Ex-4: CMOS 2x1 MUX

### CMOS 2x1 MUX Module
```verilog
module mux_2to1 (out, s, i0, i1);
  input s, i0, i1;
  output out;

  wire sbar;
  not (sbar, s);

  cmos cmos_a (out, i0, sbar, s);
  cmos cmos_b (out, i1, s, sbar);
endmodule
```

### Test Bench (`cmosmux_test`)
```verilog
module cmosmux_test;
  reg sel, in0, in1;
  wire out;
  integer k;

  cmosmux mux21 (out, sel, in0, in1);

  initial begin
    for (k = 0; k < 8; k = k + 1) begin
      #5 {sel, in0, in1} = k;
      $display ("sel: %b, in0: %b, in1: %b, out: %b", sel, in0, in1, out);
    end
  end
endmodule
```[cite: 21]

---

## 7. Bidirectional Switches
- `nmos`, `pmos`, and `cmos` gates conduct in one direction (drain to source).
- When it is required for a device to conduct in **both directions**, we use **bidirectional switches**.
- Three types of bidirectional switches (and their resistive counterparts):
  - `tran` (`rtran`)
  - `tranif1` (`rtranif1`)
  - `tranifo` (`rtranifo`)

### Syntax
```verilog
tran [instance_name] (inout1, inout2);
tranif1 [instance_name] (inout1, inout2, cntrl);
tranifo [instance_name] (inout1, inout2, cntrl);
```[cite: 21, 22]
