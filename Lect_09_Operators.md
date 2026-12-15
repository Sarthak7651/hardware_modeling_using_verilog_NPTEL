# Verilog Operators

Notes on Verilog operators with examples: arithmetic, logical, relational, equality, bitwise, reduction, shift, conditional, concatenation and replication, plus operator precedence and signal strength.

## Table of Contents

- [Arithmetic Operators](#arithmetic-operators)
- [Logical Operators](#logical-operators)
- [Relational Operators](#relational-operators)
- [Equality Operators](#equality-operators)
- [Bitwise Operators](#bitwise-operators)
- [Reduction Operators](#reduction-operators)
- [Shift Operators](#shift-operators)
- [Conditional Operator](#conditional-operator)
- [Concatenation and Replication](#concatenation-and-replication)
- [Example Modules](#example-modules)
- [Operator Precedence](#operator-precedence)
- [Signal Strength](#signal-strength)

---

## Arithmetic Operators

| Operator | Description |
|:--------:|-------------|
| `+` | Unary (sign) plus |
| `-` | Unary (sign) minus |
| `+` | Binary plus (add) |
| `-` | Binary minus (subtract) |
| `*` | Multiply |
| `/` | Divide |
| `%` | Modulus |
| `**` | Exponentiation |

**Examples**

```verilog
-(b + c)
(a - b) + (c * d)
(a + b) / (a - b)
a % b
a ** 3        // a cubed
```

**Classification**

```
Arithmetic Operator
 ├── Unary
 │     +A
 │     -B
 │     -(A+B)
 └── Binary
       A+B
       A-B
       A*B
       ...
```

> [!NOTE]
> If any bit of an operand is `x` or `z`, the result of the whole arithmetic expression is `x`.

---

## Logical Operators

| Operator | Description |
|:--------:|-------------|
| `!` | Logical negation |
| `&&` | Logical AND |
| `\|\|` | Logical OR |

**Examples**

```verilog
(done && ack)
(a || b)
!(a && b)
((a > b) || (c == 0))
((a > b) && !(b > c))
```

**Truth tables**

| A | B | A && B | A \|\| B |
|:-:|:-:|:------:|:--------:|
| F | F | F | F |
| F | T | F | T |
| T | F | F | T |
| T | T | T | T |

| A | !A |
|:-:|:--:|
| T | F |
| F | T |

- The value `0` is treated as logical **false**; any non-zero value is treated as **true**.
- Logical operators return a 1-bit result: `0` (false), `1` (true), or `x` (ambiguous).
- Example: `4'b1011 && 4'b1111` → `1`, because both operands are non-zero.

---

## Relational Operators

| Operator | Description |
|:--------:|-------------|
| `>` | Greater than |
| `<` | Less than |
| `>=` | Greater than or equal |
| `<=` | Less than or equal |

**Examples**

```verilog
((a > b) && (c < d))
(count <= 0)
```

- Relational operators compare numbers and return a 1-bit Boolean result.
- If either operand contains `x` or `z`, the result is `x`.

---

## Equality Operators

| Operator | Description |
|:--------:|-------------|
| `==` | Logical equality |
| `!=` | Logical inequality |
| `===` | Case (exact) equality |
| `!==` | Case (exact) inequality |

**Examples**

```verilog
(a != b)
((a + b) == (c - d))
```

**`==` vs `===`**

| a | b | `a == b` | `a === b` |
|:----:|:----:|:--------:|:---------:|
| `101x` | `1010` | `x` | `0` |
| `101x` | `101x` | `x` | `1` |

- `==` / `!=` return `x` if any operand bit is `x` or `z`.
- `===` / `!==` compare `x` and `z` bit-for-bit and always return `0` or `1`. They are mainly used in testbenches.
- Boolean false is `1'b0`; Boolean true is `1'b1`.

---

## Bitwise Operators

| Operator | Description |
|:--------:|-------------|
| `~` | Bitwise NOT |
| `&` | Bitwise AND |
| `\|` | Bitwise OR |
| `^` | Bitwise XOR |
| `~^` or `^~` | Bitwise XNOR |

**Example**

```verilog
wire a, b, c, d, f1, f2, f3, f4;

assign f1 = ~a | b;
assign f2 = (a & b) | (b & c) | (c & a);
assign f3 = a ^ b ^ c;
assign f4 = (a & ~b) | (b & c & ~d);
```

- Bitwise operators work bit by bit, and the result has the width of the operands.

---

## Reduction Operators

A reduction operator is **unary**. It takes one multi-bit operand, applies the operation across all of its bits, and produces a **single bit**.

```
[ b3 | b2 | b1 | b0 ]
     \   |   |   /
       (   OP   )
           |
       single bit
```

| Operator | Description |
|:--------:|-------------|
| `&` | Reduction AND |
| `\|` | Reduction OR |
| `~&` | Reduction NAND |
| `~\|` | Reduction NOR |
| `^` | Reduction XOR |
| `~^` | Reduction XNOR |

**Example**

```verilog
wire [3:0] a, b, c;
wire f1, f2, f3;

assign a = 4'b0111;
assign b = 4'b1100;
assign c = 4'b0100;

assign f1 = ^a;          // 1 : XOR of all bits of a
assign f2 = &(a ^ b);    // 0
assign f3 = ^a & ~^b;    // 1
```

**Working**

```
a = 0111, b = 1100, c = 0100

f1 = 0 ^ 1 ^ 1 ^ 1 = 1

a ^ b = 1011
f2 = &(1011) = 0

^a  = 1
~^b = ~(1 ^ 1 ^ 0 ^ 0) = 1
f3 = 1 & 1 = 1
```

**Hardware view**

```verilog
wire [3:0] x;
wire y;

assign y = &x;   // 4-input AND gate: y = x[3] & x[2] & x[1] & x[0]
```

---

## Shift Operators

| Operator | Description |
|:--------:|-------------|
| `>>` | Logical shift right |
| `<<` | Logical shift left |
| `>>>` | Arithmetic shift right |
| `<<<` | Arithmetic shift left |

**Example**

```verilog
wire [15:0] data, target;

assign target = data >> 3;
assign target = data >>> 2;
```

- `>>` : bits move right, `0` fills in from the left.
- `<<` : bits move left, `0` fills in from the right.
- Shift right by 1 ≈ divide by 2; shift left by 1 ≈ multiply by 2.

**Arithmetic shift right (`>>>`)** is for 2's complement numbers. It fills in copies of the sign bit (MSB):

```
sign bit
   ↓
 [ 1 | 0 | 1 | 0 | 0 | 1 | 0 ]     MSB = 1 → negative, MSB = 0 → positive
```

- Negative numbers: `1` shifts in.
- Positive numbers: `0` shifts in.

> [!IMPORTANT]
> `>>>` only sign-extends when the operand is declared `signed` (for example `wire signed [15:0] data;`). On an unsigned operand, `>>>` behaves exactly like `>>`.

---

## Conditional Operator

```verilog
cond_expr ? true_expr : false_expr;
```

**Example**

```verilog
wire a, b, c;
wire [7:0] x, y, z;

assign a = (b > c) ? b : c;
assign z = (x == y) ? x + 2 : x - 2;
```

- Synthesizes to a 2:1 multiplexer.

---

## Concatenation and Replication

**Concatenation** `{ , , }` joins bits from two or more comma-separated expressions.

**Replication** `{n{m}}` joins `n` copies of expression `m`, where `n` must be a constant.

**Examples**

```verilog
assign f = {a, b};
assign f = {a, 3'b101, b};
assign f = {x[2], y[0], a};
assign f = {2'b10, {3{2'b01}}, x};   // 10 010101 x
```

> [!WARNING]
> A replication used inside a concatenation needs its own outer braces: `{3{2'b01}}`. Writing `{2'b10, 3{2'b01}, x}` is a syntax error.

---

## Example Modules

### Operator usage

```verilog
module operator_example (x, y, f1, f2);
  input  [9:0] x, y;
  output [4:0] f1;
  output       f2;

  assign f1 = x[4:0] & y[4:0];
  assign f2 = x[2] | ~f1[3];
endmodule
```

Other expressions from the notes that can be used in place of the ones above:

```verilog
assign f2 = ~&x;                       // reduction NAND of x
assign f1 = f2 ? x[9:5] : x[4:0];      // select upper or lower half of x
```

> [!NOTE]
> Use only one `assign` per output. Driving the same net from two `assign` statements creates multiple drivers.

### 8-bit adder

```verilog
// An 8-bit adder description
module parallel_adder (sum, cout, in1, in2, cin);
  input  [7:0] in1, in2;
  input        cin;
  output [7:0] sum;
  output       cout;

  assign #20 {cout, sum} = in1 + in2 + cin;
endmodule
```

- `{cout, sum}` is a 9-bit concatenation, so the carry out of the 8-bit addition lands in `cout`.
- `#20` is a simulation delay and is ignored by synthesis.

---

## Operator Precedence

- Operators on the same row have the same precedence.
- All operators associate **left to right**, except `?:`, which associates right to left.
- Use parentheses to change the order of evaluation.

| Precedence | Operators | Type |
|:----------:|-----------|------|
| Highest | `+` `-` `!` `~` `&` `~&` `\|` `~\|` `^` `~^` | Unary / reduction |
| | `**` | Exponent |
| | `*` `/` `%` | Multiplicative |
| | `+` `-` | Additive (binary) |
| | `<<` `>>` `<<<` `>>>` | Shift |
| | `<` `<=` `>` `>=` | Relational |
| | `==` `!=` `===` `!==` | Equality |
| | `&` | Bitwise AND |
| | `^` `~^` | Bitwise XOR / XNOR |
| | `\|` | Bitwise OR |
| | `&&` | Logical AND |
| | `\|\|` | Logical OR |
| Lowest | `?:` | Conditional |

---

## Signal Strength

| Rank | Strength | Meaning |
|:----:|----------|---------|
| 1 | `supply` | Strongest drive |
| 2 | `strong` | Strong drive (default for gates and `assign`) |
| 3 | `pull` | Pull drive |
| 4 | `weak` | Weak drive |
| 5 | `large` | Charge storage strength |
| 6 | `medium` | Charge storage strength |
| 7 | `small` | Charge storage strength |
| 8 | `highz` | Weakest / no drive |

When two drivers of different strength drive the same net, the stronger one wins.
