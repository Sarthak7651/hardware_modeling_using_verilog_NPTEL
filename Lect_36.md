# Lect-36: Bidirectional Switches, Transistor-Level Full Adder & Signal Strengths

## 1. Ex-5: 4:1 MUX Using `tran` Switches

### Architecture Sketch
```text
        +-------+
i0 ---->| 4x1   |
i1 ---->|  MUX  |----> out
i2 ---->|       |
i3 ---->+-------+
          ^   ^
          s0  s1  (mux / demux)

i0 --[tranifo(s0)]-- t0 --[tranifo(s1)]--+
                                         |
i1 --[tranif1(s0)]-- t1 --[tranifo(s1)]--+
                                         +----> out
i2 --[tranifo(s0)]-- t2 --[tranif1(s1)]--+
                                         |
i3 --[tranif1(s0)]-- t3 --[tranif1(s1)]--+
```

### Verilog Module (`mux_4to1`)
```verilog
module mux_4to1 (out, s0, s1, i0, i1, i2, i3);
  input s0, s1, i0, i1, i2, i3;
  output out;

  wire t0, t1, t2, t3;

  tranifo (i0, t0, s0);
  tranif1 (i1, t1, s0);
  tranifo (i2, t2, s0);
  tranif1 (i3, t3, s0);

  tranifo (t0, out, s1);
  tranifo (t1, out, s1);
  tranif1 (t2, out, s1);
  tranif1 (t3, out, s1);
endmodule
```

### Test Bench (`mux41_test`)
```verilog
module mux41_test;
  reg s0, s1, i0, i1, i2, i3;
  wire out;
  integer k;

  mux_4to1 mymux41 (out, s0, s1, i0, i1, i2, i3);

  initial begin
    for (k = 0; k < 64; k = k + 1) begin
      #5 {s0, s1, i0, i1, i2, i3} = k;
      $display ("sel: %2b, In: %4b, out: %b", {s0, s1}, {i0, i1, i2, i3}, out);
    end
  end
endmodule
```[cite: 23]

---

## 2. Ex-6: Full Adder Using Transistor Level

### Top-Level Full Adder (`fulladder`)
```verilog
module fulladder (sum, cout, a, b, cin);
  input a, b, cin;
  output sum, cout;

  fa_sum SUM (sum, a, b, cin);
  fa_carry CARRY (cout, a, b, cin);
endmodule
```

### CMOS NAND Primitive Module (`cmosnand`)
```verilog
module cmosnand (f, x, y);
  input x, y;
  output f;

  supply1 vdd;
  supply0 gnd;
  wire a;

  pmos p1 (f, vdd, x);
  pmos p2 (f, vdd, y);
  nmos n1 (f, a, x);
  nmos n2 (a, gnd, y);
endmodule
```

### Carry Logic (`fa_carry`)
- Boolean expression: $\text{Cout} = a \cdot b + a \cdot \text{cin} + b \cdot \text{cin}$ (implemented using 6 CMOS NAND gates)[cite: 24].

```verilog
module fa_carry (cout, a, b, cin);
  input a, b, cin;
  output cout;

  wire t1, t2, t3, t4, t5;

  cmosnand N1 (t1, a, b);
  cmosnand N2 (t2, a, cin);
  cmosnand N3 (t3, b, cin);
  cmosnand N4 (t4, t1, t2);
  cmosnand N5 (t5, t4, t4);
  cmosnand N6 (cout, t5, t3);
endmodule
```

### 2-Input XOR Using CMOS NAND (`myxor2`) & Sum Logic (`fa_sum`)
- Boolean expression: $\text{sum} = a \oplus b \oplus \text{cin}$ (with 2-input XOR $\overline{a}b + a\overline{b}$ built from 5 NAND gates)[cite: 24, 25].

```verilog
module myxor2 (out, a, b);
  input a, b;
  output out;

  wire t1, t2, t3, t4;

  cmosnand N1 (t1, a, a);
  cmosnand N2 (t2, b, b);
  cmosnand N3 (t3, a, t2);
  cmosnand N4 (t4, b, t1);
  cmosnand N5 (out, t3, t4);
endmodule

module fa_sum (sum, a, b, cin);
  input a, b, cin;
  output sum;

  wire t1;

  myxor2 X1 (t1, a, b);
  myxor2 X2 (sum, t1, cin);
endmodule
```[cite: 24, 25]

---

## 3. Signal Strengths in MOS / Switch-Level Modeling

```text
  strength s1                strength s2
 -------------> [ rnmos ] ------------->
                    ^
                    | (resistive switch: s2 < s1)
```

### Signal Strength Hierarchy
| Strength | Type |
| :---: | :---: |
| `supply` | Driving |
| `strong` | Driving |
| `pull` | Driving |
| `large` | Storage |
| `weak` | Driving |
| `medium` | Storage |
| `small` | Storage |
| `highz` | High impedance |
*(Ordered from strongest at top to weakest at bottom — strength increases upward)*[cite: 25].

### Key Rules & Notes
- If two signals of unequal strength get driven on a wire, the stronger signal will prevail.
- These are particularly useful for MOS-level circuits (e.g., dynamic MOS).
- When a signal passes through a resistive switch, for example, its strength reduces.
- There is a convention followed for signal strength computation in MOS-level circuits (details not discussed here)[cite: 25].
